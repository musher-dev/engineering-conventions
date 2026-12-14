import json
import os
import shutil
import subprocess
import time
from dataclasses import replace
from pathlib import Path

import pytest

from conventions_tools import run
from conventions_tools.cli import main
from conventions_tools.loading import as_list, as_map, get_str, read_json, yaml_problem
from conventions_tools.paths import HOME_ENV
from conventions_tools.run import Finding, RunnerError

NOW = "2026-09-23T00:00:00Z"
BASE_URL = "https://github.com/musher-dev/engineering-conventions/blob"

STUB = """#!/bin/sh
printf '%s\\n' "$@" > "$STUB_DIR/args"
pwd > "$STUB_DIR/cwd"
for argument in "$@"; do
  case "$argument" in
    */runtime.json) cp "$argument" "$STUB_DIR/runtime.json" ;;
    */inventory.json) cp "$argument" "$STUB_DIR/inventory.json" ;;
  esac
done
cat "$STUB_DIR/output.json"
exit "${STUB_EXIT:-0}"
"""

WARNING = Finding(
    id="GHA-07",
    path=".github/workflows/ci.yml",
    message='name "CI" should be "Validate": a name is its filename stem in Title Case.',
    severity="warning",
    url=f"{BASE_URL}/main/engineering-conventions/definitions/conventions/github-actions/"
    "workflow-files.md#gha-07",
    convention="EC-0002",
)


def _result(finding: Finding) -> dict[str, object]:
    metadata = {
        "id": finding.id,
        "path": finding.path,
        "message": finding.message,
        "severity": finding.severity,
        "url": finding.url,
        "convention": finding.convention,
        "msg": finding.line(),
    }
    return {"msg": finding.line(), "metadata": metadata}


@pytest.fixture
def stub(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    """A fake conftest on PATH that records its invocation and prints output.json."""
    directory = tmp_path / "stub"
    directory.mkdir()
    executable = directory / "conftest"
    executable.write_text(STUB, encoding="utf-8")
    executable.chmod(0o755)
    (directory / "output.json").write_text("[]", encoding="utf-8")
    monkeypatch.setenv("STUB_DIR", str(directory))
    monkeypatch.setenv("PATH", f"{directory}:/usr/bin:/bin")
    return directory


def _set_output(stub: Path, warnings: list[Finding], failures: list[Finding]) -> None:
    output = [
        {
            "filename": "Combined",
            "namespace": "main",
            "successes": 0,
            "warnings": [_result(finding) for finding in warnings],
            "failures": [_result(finding) for finding in failures],
        }
    ]
    (stub / "output.json").write_text(json.dumps(output), encoding="utf-8")


@pytest.fixture
def home(product: Path, tmp_path: Path) -> Path:
    """A product directory with the real index and schemas and an empty rule directory."""
    copy = tmp_path / "home"
    shutil.copytree(product / "checks" / "schemas", copy / "checks" / "schemas")
    shutil.copytree(product / "checks" / "data", copy / "checks" / "data")
    shutil.copytree(product / "bin", copy / "bin")
    (copy / "checks" / "rego").mkdir()
    return copy


@pytest.fixture
def repo(tmp_path: Path) -> Path:
    root = tmp_path / "repo"
    (root / ".github" / "workflows").mkdir(parents=True)
    (root / ".github" / "workflows" / "validate.yml").write_text("name: Validate\n")
    return root


def _write_declaration(repo: Path, text: str) -> None:
    (repo / ".repo").mkdir(exist_ok=True)
    (repo / ".repo" / "conventions.toml").write_text(text, encoding="utf-8")


def test_diagnostic_line_format() -> None:
    assert WARNING.line() == (
        "warning [GHA-07] .github/workflows/ci.yml — "
        'name "CI" should be "Validate": a name is its filename stem in Title Case. '
        f"{WARNING.url}"
    )


@pytest.mark.parametrize(
    ("severities", "fail_on", "fails"),
    [
        ([], "warning", False),
        (["warning"], "error", False),
        (["warning"], "warning", True),
        (["error"], "error", True),
        (["warning", "error"], "error", True),
    ],
)
def test_fail_on_threshold(severities: list[str], fail_on: str, *, fails: bool) -> None:
    findings = [Finding("GHA-07", "a", "m", severity, "u", "EC-0002") for severity in severities]
    assert run.fails(findings, fail_on) is fails


@pytest.mark.parametrize("severity", ["warning", "error"])
def test_an_unenforced_finding_never_fails(severity: str) -> None:
    # A staged adoption reports a family it does not enforce yet, but its
    # findings do not count toward --fail-on (lib/enforcement.rego).
    unenforced = Finding("GHA-07", "a", "m", severity, "u", "EC-0002", enforced=False)
    assert not run.fails([unenforced], "warning")
    enforced = replace(unenforced, id="OUT-06", enforced=True)
    assert run.fails([unenforced, enforced], "warning")


def test_enforced_is_read_from_the_result() -> None:
    metadata = {
        "id": "GHA-07",
        "path": "a",
        "message": "m",
        "severity": "warning",
        "url": "u",
        "convention": "EC-0002",
    }
    stdout = json.dumps(
        [{"warnings": [{"metadata": metadata}, {"metadata": metadata | {"enforced": False}}]}]
    )
    assert [finding.enforced for finding in run.parse_conftest_output(stdout)] == [True, False]


def test_findings_sort_by_path_then_id() -> None:
    findings = [
        Finding("GHA-10", "b.yml", "m", "warning", "u", "c"),
        Finding("GHA-07", "b.yml", "m", "warning", "u", "c"),
        Finding("GHA-20", "a.yml", "m", "warning", "u", "c"),
    ]
    ordered = run.sort_findings(findings)
    assert [(f.path, f.id) for f in ordered] == [
        ("a.yml", "GHA-20"),
        ("b.yml", "GHA-07"),
        ("b.yml", "GHA-10"),
    ]


def test_render_json_is_an_array_of_findings() -> None:
    parse_error = run.ParseError(".github/workflows/bad.yml", "not valid YAML: line 1, column 1: x")
    rendered = json.loads(run.render_json(run.Report([WARNING], [parse_error])))
    assert rendered == [
        {
            "convention": "EC-0002",
            "enforced": True,
            "id": "GHA-07",
            "message": WARNING.message,
            "path": WARNING.path,
            "severity": "warning",
            "url": WARNING.url,
        },
        {
            "convention": "",
            "enforced": True,
            "id": "PARSE",
            "message": "not valid YAML: line 1, column 1: x",
            "path": ".github/workflows/bad.yml",
            "severity": "error",
            "url": "",
        },
    ]
    assert run.render_json(run.Report([], [])) == "[]\n"


def test_input_files(tmp_path: Path) -> None:
    for name in (
        ".github/workflows/validate.yml",
        ".github/workflows/release.yaml",
        ".github/workflows/deploy.YML",
        ".github/workflows/notes.md",
        ".github/actions/setup-tools/action.yml",
        ".github/actions/nested/deeper/action.yaml",
        ".github/rulesets/main-branch.json",
        ".github/release-please/config.json",
        ".github/release-please/manifest.json",
        ".github/release-please/notes.json",
        ".github/conventional-commits.yaml",
        ".config/commits/committed.toml",
        "committed.toml",
        "release-please-config.json",
        ".repo/conventions.toml",
        ".repo/outputs.toml",
        ".repo/repository.toml",
        "mise.toml",
        ".devcontainer/mise.toml",
        "nested/mise.toml",
        "README.md",
        "Taskfile.yml",
        "services/api/Taskfile.yml",
        "services/api/taskfiles/lint.Taskfile.yml",
        "a/b/c/Taskfile.yml",
        "terraform/stacks/network/Taskfile.yml",
        "ops/terraform/dns/Taskfile.yml",
        "a/b/terraform/c/Taskfile.yml",
        ".config/lefthook.yml",
        "api/env.schema.yaml",
        "package.json",
        ".github/dependabot.yml",
        ".config/security/trivyignore.yaml",
        ".devcontainer/devcontainer.json",
        ".devcontainer/devcontainer-lock.json",
        ".devcontainer/python/devcontainer-lock.json",
        ".devcontainer-lock.json",
        ".devcontainer/stacks/postgres/compose.yaml",
        ".devcontainer/docker-compose.override.yml",
        ".devcontainer/stacks/observability/config/tempo-config.yaml",
        "platform-api/compose.yaml",
        "CLAUDE.md",
    ):
        (tmp_path / name).parent.mkdir(parents=True, exist_ok=True)
        (tmp_path / name).write_text("{}\n")
    assert run.input_files(tmp_path) == [
        ".config/commits/committed.toml",
        ".config/lefthook.yml",
        ".config/security/trivyignore.yaml",
        ".devcontainer-lock.json",
        ".devcontainer/devcontainer-lock.json",
        ".devcontainer/docker-compose.override.yml",
        ".devcontainer/mise.toml",
        ".devcontainer/python/devcontainer-lock.json",
        ".devcontainer/stacks/postgres/compose.yaml",
        ".github/actions/nested/deeper/action.yaml",
        ".github/actions/setup-tools/action.yml",
        ".github/dependabot.yml",
        ".github/release-please/config.json",
        ".github/release-please/manifest.json",
        ".github/rulesets/main-branch.json",
        ".github/workflows/deploy.YML",
        ".github/workflows/release.yaml",
        ".github/workflows/validate.yml",
        ".repo/conventions.toml",
        ".repo/outputs.toml",
        ".repo/repository.toml",
        "Taskfile.yml",
        "api/env.schema.yaml",
        "mise.toml",
        "ops/terraform/dns/Taskfile.yml",
        "package.json",
        "services/api/Taskfile.yml",
        "services/api/taskfiles/lint.Taskfile.yml",
        "terraform/stacks/network/Taskfile.yml",
    ]


def test_selection_reads_the_tool_configurations_strictness_judges(product: Path) -> None:
    """EC-0044: YAML and TOML by name; JSON with comments through jsonnet."""
    chosen = run.selection(product)
    for name in (
        ".config/yaml/yamllint.yaml",
        ".yamllint.yml",
        ".config/markdown/markdownlint-cli2.yaml",
        ".config/security/gitleaks.toml",
        ".gitleaks.toml",
        "pyproject.toml",
        "platform-api/pyproject.toml",
        "services/api/pyproject.toml",
    ):
        assert chosen.inputs.search(name), name
    for name in (
        ".config/markdown/markdownlint.jsonc",
        ".markdownlint-cli2.jsonc",
        "tsconfig.json",
        "apps/web/tsconfig.json",
        "platform-api/scripts/pyrightconfig.json",
        "biome.json",
        "apps/site/biome.jsonc",
    ):
        assert chosen.jsonnet.search(name), name
    for name in (
        ".config/mise/locks/pipx-yamllint/1.38.0/pyproject.toml",
        "a/b/c/pyproject.toml",
        "docs/yamllint.yaml",
    ):
        assert not chosen.inputs.search(name), name
    for name in ("a/b/c/d/tsconfig.json", "tsconfig.build.json", "docs/markdownlint.jsonc"):
        assert not chosen.jsonnet.search(name), name


def test_selection_is_read_from_the_launcher(product: Path) -> None:
    chosen = run.selection(product)
    assert chosen.jsonnet.search(".devcontainer/devcontainer.json")
    assert chosen.jsonnet.search(".devcontainer/python/devcontainer.json")
    assert not chosen.jsonnet.search("devcontainer.json")
    for name in ("Dockerfile", "docker/build.Dockerfile", "Containerfile", "Dockerfile.dev"):
        assert chosen.dockerfiles.search(name), name
    assert not chosen.dockerfiles.search(".dockerignore")
    assert chosen.env_schemas.search("api/env.schema.yaml")
    assert not chosen.env_schemas.search("api/contracts/vendor/x/y/env.schema.yaml")
    assert chosen.derivation == product / "bin" / "env-contract.jq"
    assert chosen.not_dockerfiles.search("docker/build.Dockerfile.dockerignore")
    assert not chosen.not_dockerfiles.search("docker/build.Dockerfile")
    for name in (
        "CLAUDE.md",
        "api/CLAUDE.md",
        ".claude/rules/a/b.md",
        ".claude/skills/writing-commits/SKILL.md",
        "apps/web/.claude/skills/deploy/SKILL.md",
        ".claude/agents/reviewer.md",
        ".claude/agents/review/security.md",
        "docs/decisions/0001-x.md",
        "docs/adrs/0001-x/+page.md",
        ".nvmrc",
        "api/.python-version",
        ".config/README.md",
        ".trivyignore",
        ".config/security/trivyignore",
        ".config/security/gitleaksignore",
        # The root README, for its currency badges (DEPS-15).
        "README.md",
    ):
        assert chosen.texts.search(name), name
    assert not chosen.texts.search("docs/README.md")
    assert not chosen.texts.search(".claude/skills/writing-commits/references/guide.md")
    assert not chosen.texts.search("docs/trivyignore")
    assert chosen.sizes.search("docs/guide.md")
    assert chosen.digests.search("web/contracts/vendor/platform-api/contracts/openapi/public.json")
    assert chosen.digests.search("contracts/vendor/platform-api/contracts/release.json")
    assert not chosen.digests.search("web/contracts/openapi/public.json")
    assert chosen.inputs.search("web/contracts/vendor/platform-api/contracts/release.json")
    assert chosen.inputs.search(".repo/dependencies.toml")
    assert not chosen.inputs.search(
        "web/contracts/vendor/platform-api/contracts/openapi/release.json"
    )
    assert chosen.text_limit > 0
    assert chosen.domain_pattern.search("example.dev")
    assert not chosen.domain_pattern.search("example")
    assert not chosen.domain_pattern.search("ex(ample.dev")
    assert chosen.hostname_labels.startswith("(^|")
    assert chosen.hostname_tail


def test_selection_needs_the_launcher_patterns(tmp_path: Path) -> None:
    (tmp_path / "bin").mkdir()
    (tmp_path / "bin" / "conventions").write_text("INPUTS='x'\nTEXT_LIMIT=1\n")
    with pytest.raises(RunnerError, match="no JSONNET pattern"):
        run.selection(tmp_path)


def test_conftest_reason_is_one_line() -> None:
    error = "Error: parse configurations: parser unmarshal: bad token\n\n\n, path: x.json\n"
    assert run.conftest_reason(error) == "conftest cannot parse it: parser unmarshal: bad token"


def test_inventory_document_embeds_text_sizes_and_parses(product: Path, tmp_path: Path) -> None:
    (tmp_path / ".devcontainer").mkdir()
    (tmp_path / ".devcontainer" / "devcontainer.json").write_text('// c\n{"name": "x",}\n')
    (tmp_path / "Dockerfile").write_text("ARG X=1\nFROM scratch\n")
    (tmp_path / "broken.Dockerfile").write_text("")
    (tmp_path / "CLAUDE.md").write_text("@README.md\n")
    vendored = tmp_path / "contracts" / "vendor" / "platform-api" / "contracts"
    vendored.mkdir(parents=True)
    (vendored / "public.json").write_text("")
    (tmp_path / "big").mkdir()
    (tmp_path / "big" / "CLAUDE.md").write_text("x" * (run.selection(product).text_limit + 1))
    files = run.inventory(tmp_path)
    document = run.inventory_document(tmp_path, files, "sdk-cli", run.selection(product))
    listing = as_map(document["conventions_inventory"])
    assert listing["files"] == files
    assert listing["repository"] == {"name": "sdk-cli"}
    assert listing["texts"] == {"CLAUDE.md": "@README.md\n"}
    assert listing["sizes"] == {"CLAUDE.md": 11, "big/CLAUDE.md": 262145}
    assert listing["digests"] == {
        "contracts/vendor/platform-api/contracts/public.json": (
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        )
    }
    parsed = {
        get_str(entry, "path"): entry.get("contents")
        for entry in map(as_map, as_list(listing["parsed"]))
    }
    assert parsed[".devcontainer/devcontainer.json"] == {"name": "x"}
    assert as_map(as_list(parsed["Dockerfile"])[1])["Cmd"] == "from"


def test_inventory_document_derives_from_each_environment_schema(
    product: Path, tmp_path: Path
) -> None:
    # What bin/env-contract.jq derives, keyed by the schema's path; a schema
    # that does not parse, or is not a mapping, derives nothing.
    (tmp_path / "api").mkdir()
    (tmp_path / "api" / "env.schema.yaml").write_text(
        "service: api\nruntime: go\nbindings:\n"
        "  API_PORT: {type: integer, default: 8080, sensitivity: internal, description: x}\n"
    )
    (tmp_path / "env.schema.yaml").write_text("- a list\n")
    (tmp_path / "web").mkdir()
    (tmp_path / "web" / "env.schema.yaml").write_text("service: [\n")
    files = run.inventory(tmp_path)
    listing = as_map(
        run.inventory_document(tmp_path, files, None, run.selection(product))[
            "conventions_inventory"
        ]
    )
    derived = as_map(listing["derived"])
    assert list(derived) == ["api/env.schema.yaml"]
    contract = as_map(as_map(derived["api/env.schema.yaml"])["contract"])
    assert contract["title"] == "api"
    assert as_map(contract["properties"])["API_PORT"] == {
        "default": 8080,
        "description": "x",
        "type": "integer",
        "x-musher-sensitivity": "internal",
    }
    assert list(as_map(derived["api/env.schema.yaml"])) == ["contract"]


def test_inventory_document_embeds_mirrored_files(product: Path, tmp_path: Path) -> None:
    # The text of each file a binding is mirrored_in, resolved against the
    # schema's directory (ENVS-34); a path outside it, a file the repository
    # does not hold, and one over the size limit are left out.
    chosen = run.selection(product)
    (tmp_path / ".devcontainer" / "stacks").mkdir(parents=True)
    (tmp_path / ".devcontainer" / "env.schema.yaml").write_text(
        "service: devcontainer\nruntime: docker-compose\nbindings:\n"
        "  A:\n    local_default: x\n    mirrored_in:\n"
        "      - ./stacks//a.conf\n      - ../outside.conf\n      - /etc/hosts\n"
        "      - stacks/missing.conf\n      - stacks/big.conf\n"
    )
    (tmp_path / ".devcontainer" / "stacks" / "a.conf").write_text("a = x\n")
    (tmp_path / ".devcontainer" / "stacks" / "big.conf").write_text("x" * (chosen.text_limit + 1))
    (tmp_path / "outside.conf").write_text("x\n")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert as_map(listing["texts"]) == {".devcontainer/stacks/a.conf": "a = x\n"}


def test_inventory_document_finds_hosts_under_each_declared_domain(
    product: Path, tmp_path: Path
) -> None:
    # git grep's matches for each domain [[hostnames]] lists (EC-0049,
    # decision 0048), with the character before each host for Rego to read;
    # binary files and undeclared domains are not searched.
    chosen = run.selection(product)
    (tmp_path / ".repo").mkdir()
    (tmp_path / ".repo" / "conventions.toml").write_text(
        '[[hostnames]]\ndomain = "Example.dev"\nhosts = ["console"]\n\n'
        '[[hostnames]]\ndomain = "not a domain"\nhosts = []\n'
    )
    (tmp_path / "docs").mkdir()
    (tmp_path / "docs" / "a.md").write_text(
        "Sign in at https://Consolv.example.dev.\nredirect=https%3A%2F%2Fauth.example.dev\n"
        "Not other.example.com or team@example.dev.\n"
    )
    (tmp_path / "logo.bin").write_bytes(b"\0console.example.dev")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert listing["hostnames"] == {
        "example.dev": [
            {"path": "docs/a.md", "line": 1, "text": "/Consolv.example.dev."},
            {"path": "docs/a.md", "line": 2, "text": "%2Fauth.example.dev"},
        ]
    }


def test_inventory_document_searches_nothing_without_hostnames(
    product: Path, tmp_path: Path
) -> None:
    chosen = run.selection(product)
    (tmp_path / "a.md").write_text("console.example.dev\n")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert listing["hostnames"] == {}
    (tmp_path / ".repo").mkdir()
    (tmp_path / ".repo" / "conventions.toml").write_text("hostnames = [\n")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert listing["hostnames"] == {}


def _declare_example(repo: Path, domain: str = "example.dev") -> None:
    (repo / ".repo").mkdir()
    (repo / ".repo" / "conventions.toml").write_text(
        f'[[hostnames]]\ndomain = "{domain}"\nhosts = ["console"]\n'
    )


def test_inventory_document_ignores_gitattributes(product: Path, tmp_path: Path) -> None:
    # A file marked binary or -diff is still searched; only a NUL in its first
    # bytes makes a file binary (decision 0048).
    chosen = run.selection(product)
    _declare_example(tmp_path)
    (tmp_path / ".gitattributes").write_text("*.min.js binary\nlock.yaml -diff\n")
    (tmp_path / "app.min.js").write_text("a='consolv.example.dev'\n")
    (tmp_path / "lock.yaml").write_text("url: consolv.example.dev\n")
    (tmp_path / "logo.bin").write_bytes(b"PNG\0 consolv.example.dev")
    # A NUL past the first 8000 bytes leaves a file text, as git reads it.
    (tmp_path / "late.txt").write_bytes(b"consolv.example.dev\n" + b"x" * 9000 + b"\0")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    found = as_list(as_map(listing["hostnames"])["example.dev"])
    assert sorted(found, key=str) == sorted(
        [
            {"path": "app.min.js", "line": 1, "text": "'consolv.example.dev"},
            {"path": "late.txt", "line": 1, "text": "consolv.example.dev"},
            {"path": "lock.yaml", "line": 1, "text": " consolv.example.dev"},
        ],
        key=str,
    )


def test_a_search_that_cannot_run_stops_the_check(
    product: Path, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    # A git that refuses the search (dubious ownership, exit 128) must never
    # pass REPO-23 with no findings.
    chosen = run.selection(product)
    _declare_example(tmp_path)
    (tmp_path / "a.md").write_text("consolv.example.dev\n")
    fake = tmp_path / "bin"
    fake.mkdir()
    (fake / "git").write_text("#!/bin/sh\necho 'fatal: detected dubious ownership' >&2\nexit 128\n")
    (fake / "git").chmod(0o755)
    monkeypatch.setenv("PATH", f"{fake}{os.pathsep}{os.environ['PATH']}")
    files = run.inventory(tmp_path)
    with pytest.raises(run.RunnerError, match="dubious ownership"):
        run.inventory_document(tmp_path, files, None, chosen)


def test_a_domain_with_a_newline_is_not_searched(product: Path, tmp_path: Path) -> None:
    chosen = run.selection(product)
    _declare_example(tmp_path, domain="example.dev\\n")
    (tmp_path / "a.md").write_text("consolv.example.dev\n")
    files = run.inventory(tmp_path)
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert listing["hostnames"] == {}


def test_a_long_line_is_searched_in_bounded_time(product: Path, tmp_path: Path) -> None:
    # The pattern reads at most eight labels of 63 characters before the
    # domain, so a megabyte of dotted text costs no more than a second or so.
    chosen = run.selection(product)
    _declare_example(tmp_path)
    (tmp_path / "long.txt").write_text("a." * 500_000 + " consolv.example.dev\n")
    files = run.inventory(tmp_path)
    started = time.monotonic()
    listing = as_map(run.inventory_document(tmp_path, files, None, chosen)["conventions_inventory"])
    assert time.monotonic() - started < 30
    found = as_list(as_map(listing["hostnames"])["example.dev"])
    assert [as_map(entry)["text"] for entry in found][-1] == " consolv.example.dev"


def test_the_contract_carries_runtime_requirements(product: Path) -> None:
    # A deploy preflight compares x-musher-requires with what infrastructure
    # reports (decision 0026).
    schema = product / "tests" / "fixtures" / "env-schema" / "valid" / "runtime-requirements.yaml"
    derived = as_map(run.derive(schema.parent, schema.name, run.selection(product).derivation))
    contract = as_map(derived["contract"])
    assert as_map(contract["x-musher-requires"])["cache"] == {
        "capability": "valkey",
        "description": "Rate-limit counters and short-lived sessions.",
        "version": ">=9, <10",
    }
    assert as_map(as_map(contract["properties"])["CACHE_URL"])["x-musher-requires"] == "cache"


def test_derive_needs_jq(product: Path, tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    (tmp_path / "env.schema.yaml").write_text("service: api\nruntime: go\nbindings: {}\n")
    which = shutil.which

    def without_jq(name: str) -> str | None:
        return None if name == "jq" else which(name)

    monkeypatch.setattr(run.shutil, "which", without_jq)
    with pytest.raises(RunnerError, match="jq is not on PATH"):
        run.derive(tmp_path, "env.schema.yaml", run.selection(product).derivation)


def test_inventory_walks_a_plain_directory(tmp_path: Path) -> None:
    (tmp_path / ".git").mkdir()
    (tmp_path / ".git" / "HEAD").write_text("ref")
    (tmp_path / "a" / "b").mkdir(parents=True)
    (tmp_path / "a" / "b" / "c.txt").write_text("c")
    assert run.inventory(tmp_path) == ["a/b/c.txt"]


def test_inventory_uses_git_at_a_work_tree_root(tmp_path: Path) -> None:
    git = shutil.which("git")
    assert git
    subprocess.run([git, "init", "-q", str(tmp_path)], check=True)
    (tmp_path / ".gitignore").write_text("ignored.txt\n")
    (tmp_path / "ignored.txt").write_text("x")
    (tmp_path / "kept.txt").write_text("x")
    (tmp_path / "deleted.txt").write_text("x")
    subprocess.run([git, "-C", str(tmp_path), "add", "deleted.txt"], check=True)
    (tmp_path / "deleted.txt").unlink()
    assert run.inventory(tmp_path) == [".gitignore", "kept.txt"]


def test_conftest_loads_the_policy_files_and_not_their_tests(stub: Path, home: Path) -> None:
    rego = home / "checks" / "rego"
    (rego / "lib").mkdir()
    for name in ("b.rego", "b_test.rego", "lib/a.rego", "lib/a_test.rego"):
        (rego / name).write_text("package x\n")

    command = run.conftest_command(home, Path("/scratch"), [])

    assert command[1:7] == [
        "test",
        "--combine",
        "-p",
        str(rego / "b.rego"),
        "-p",
        str(rego / "lib" / "a.rego"),
    ]
    assert str(stub / "conftest") == command[0]


def test_check_plumbs_runtime_inventory_and_release(stub: Path, home: Path, repo: Path) -> None:
    (home / "checks" / "data" / "release.json").write_text(
        json.dumps({"conventions": {"release": {"version": "1.2.3"}}})
    )
    error = Finding("GHA-26", ".github/workflows/validate.yml", "m", "error", "u", "EC-0005")
    _set_output(stub, warnings=[WARNING], failures=[error])

    report = run.check(home, repo, NOW)

    assert report.findings == [WARNING, error]
    assert report.errors == []
    args = (stub / "args").read_text().splitlines()
    # The rule directory holds no policy file, so it is passed whole.
    assert args[:4] == ["test", "--combine", "-p", str(home / "checks" / "rego")]
    data = [args[i + 1] for i, arg in enumerate(args) if arg == "-d"]
    assert data[0] == str(home / "checks" / "data" / "index.json")
    assert data[1].endswith("runtime.json")
    assert data[2] == str(home / "checks" / "data" / "release.json")
    assert args[args.index("-o") + 1] == "json"
    assert "--no-color" in args
    assert ".github/workflows/validate.yml" in args
    assert args[-1].endswith("inventory.json")
    assert Path((stub / "cwd").read_text().strip()) == repo.resolve()
    assert read_json(stub / "runtime.json") == {"conventions": {"runtime": {"now": NOW}}}
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert inventory["files"] == [".github/workflows/validate.yml"]


def test_the_inventory_carries_a_known_repository_name(stub: Path, home: Path, repo: Path) -> None:
    run.check(home, repo, NOW)
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert "repository" not in inventory
    run.check(home, repo, NOW, repository="platform-api")
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert inventory["repository"] == {"name": "platform-api"}
    run.check(home, repo, NOW, repository="musher-dev/platform-api")
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert inventory["repository"] == {"name": "platform-api", "owner": "musher-dev"}
    # A name the launcher would not pass on is treated as unknown here too.
    run.check(home, repo, NOW, repository="not a name")
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert "repository" not in inventory


@pytest.mark.parametrize(
    ("url", "expected"),
    [
        ("https://github.com/musher-dev/platform-api.git", "musher-dev/platform-api"),
        ("https://github.com/musher-dev/platform-api", "musher-dev/platform-api"),
        ("git@github.com:musher-dev/platform-api.git", "musher-dev/platform-api"),
        ("ssh://git@github.com/musher-dev/platform-api.git/", "musher-dev/platform-api"),
        ("git@example.com:platform-api.git\n", "platform-api"),
    ],
)
def test_remote_name(url: str, expected: str) -> None:
    assert run.remote_name(url) == expected


def test_repository_name_sources_in_order(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    for variable in ("CONVENTIONS_REPOSITORY", "GITHUB_REPOSITORY", "GITHUB_WORKSPACE"):
        monkeypatch.delenv(variable, raising=False)
    assert run.repository_name(tmp_path) is None
    monkeypatch.setenv("GITHUB_REPOSITORY", "musher-dev/sdk-python")
    monkeypatch.setenv("GITHUB_WORKSPACE", str(tmp_path / "elsewhere"))
    assert run.repository_name(tmp_path) is None
    monkeypatch.setenv("GITHUB_WORKSPACE", str(tmp_path))
    assert run.repository_name(tmp_path) == "musher-dev/sdk-python"
    monkeypatch.setenv("CONVENTIONS_REPOSITORY", "sdk-typescript")
    assert run.repository_name(tmp_path) == "sdk-typescript"
    assert run.repository_name(tmp_path, "sdk-cli") == "sdk-cli"
    assert run.repository_name(tmp_path, "..") is None
    assert run.repository_name(tmp_path, "musher-dev/..") is None
    assert run.repository_name(tmp_path, "a/b/c") is None


def test_cli_check_passes_the_repository_name(
    stub: Path, home: Path, repo: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setenv(HOME_ENV, str(home))
    monkeypatch.delenv("CONVENTIONS_REPOSITORY", raising=False)
    assert main(["check", str(repo), "--now", NOW, "--repository", "platform-api"]) == 0
    inventory = as_map(as_map(read_json(stub / "inventory.json"))["conventions_inventory"])
    assert inventory["repository"] == {"name": "platform-api"}


def test_release_data_is_optional(stub: Path, home: Path, repo: Path) -> None:
    run.check(home, repo, NOW)
    args = (stub / "args").read_text().splitlines()
    assert args.count("-d") == 2


def test_declaration_is_passed_to_conftest(stub: Path, home: Path, repo: Path) -> None:
    # ADOPT-02 is decided in Rego like every other requirement.
    _write_declaration(repo, 'profile = "no-such-profile"\n')
    assert run.check(home, repo, NOW).findings == []
    assert ".repo/conventions.toml" in (stub / "args").read_text().splitlines()


def test_unparsable_declaration_is_a_parse_error(stub: Path, home: Path, repo: Path) -> None:
    _write_declaration(repo, "profile = [unterminated\n")
    report = run.check(home, repo, NOW)
    assert [error.path for error in report.errors] == [".repo/conventions.toml"]
    assert ".repo/conventions.toml" not in (stub / "args").read_text().splitlines()


def test_unparsable_mise_config_is_a_parse_error(stub: Path, home: Path, repo: Path) -> None:
    (repo / "mise.toml").write_text("[tools\n")
    report = run.check(home, repo, NOW)
    assert [(error.path, error.reason[:15]) for error in report.errors] == [
        ("mise.toml", "not valid TOML:")
    ]
    assert stub.is_dir()


def test_missing_conftest_is_a_clear_error(
    home: Path, repo: Path, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setenv("PATH", str(tmp_path / "empty"))
    with pytest.raises(RunnerError, match="conftest is not on PATH"):
        run.check(home, repo, NOW)


def test_conftest_crash_is_reported(
    stub: Path, home: Path, repo: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setenv("STUB_EXIT", "2")
    with pytest.raises(RunnerError, match="conftest exited 2"):
        run.check(home, repo, NOW)
    assert stub.is_dir()


def test_conftest_error_without_results_is_reported(
    stub: Path, home: Path, repo: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (stub / "output.json").write_text("")
    monkeypatch.setenv("STUB_EXIT", "1")
    with pytest.raises(RunnerError, match="conftest exited 1"):
        run.check(home, repo, NOW)


def test_result_without_metadata_is_rejected() -> None:
    output = json.dumps([{"warnings": [{"msg": "bare"}], "failures": []}])
    with pytest.raises(RunnerError, match="without id, path, message, url, convention"):
        run.parse_conftest_output(output)


def test_non_json_output_is_rejected() -> None:
    with pytest.raises(RunnerError, match="not JSON"):
        run.parse_conftest_output("Error: rego_parse_error")


@pytest.mark.parametrize("value", ["2026-09-23", "yesterday", "2026-09-23T00:00:00"])
def test_now_must_be_rfc3339_with_offset(value: str) -> None:
    with pytest.raises(RunnerError):
        run.validate_now(value)


def test_now_accepts_utc() -> None:
    assert run.validate_now(NOW) == NOW
    assert run.utc_now().endswith("Z")


def test_cli_check_exit_codes_and_formats(
    stub: Path,
    home: Path,
    repo: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    monkeypatch.setenv(HOME_ENV, str(home))
    _set_output(stub, warnings=[WARNING], failures=[])

    assert main(["check", str(repo), "--now", NOW]) == 0
    text = capsys.readouterr().out
    assert text.startswith("GHA-07  warning  1 finding\n")
    assert f"  {WARNING.path}\n    {WARNING.message}\n" in text

    assert main(["check", str(repo), "--now", NOW, "--fail-on", "warning"]) == 1
    capsys.readouterr()

    for flag in ("--format", "--output"):
        assert main(["check", str(repo), "--now", NOW, flag, "json"]) == 0
        assert as_map(json.loads(capsys.readouterr().out)[0])["id"] == "GHA-07"

    assert main(["check", str(repo), "--now", "not-a-time"]) == 2
    assert "not an RFC 3339 timestamp" in capsys.readouterr().err


def test_unparsable_files_are_left_out_and_reported(
    stub: Path,
    home: Path,
    repo: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    workflows = repo / ".github" / "workflows"
    (workflows / "broken.yml").write_text("name: [unterminated\n")
    (repo / ".github" / "rulesets").mkdir()
    (repo / ".github" / "rulesets" / "main.json").write_text('{"rules": [}')
    (repo / ".github" / "actions" / "setup-x").mkdir(parents=True)
    (repo / ".github" / "actions" / "setup-x" / "action.yml").write_bytes(b"name: \xff\n")
    _set_output(stub, warnings=[WARNING], failures=[])

    report = run.check(home, repo, NOW)

    assert report.findings == [WARNING]
    assert report.errors == [
        run.ParseError(
            ".github/actions/setup-x/action.yml", "not UTF-8 text: invalid start byte at byte 6"
        ),
        run.ParseError(
            ".github/rulesets/main.json",
            "not valid JSON: line 1, column 12: Expecting value",
        ),
        run.ParseError(
            ".github/workflows/broken.yml",
            "not valid YAML: line 2, column 1: expected ',' or ']', but got '<stream end>'",
        ),
    ]
    args = (stub / "args").read_text().splitlines()
    assert ".github/workflows/validate.yml" in args
    assert ".github/workflows/broken.yml" not in args

    monkeypatch.setenv(HOME_ENV, str(home))
    assert main(["check", str(repo), "--now", NOW]) == 2
    out = capsys.readouterr().out.splitlines()
    assert out[0] == "PARSE  error  3 findings"
    assert "  .github/workflows/broken.yml" in out
    assert "GHA-07  warning  1 finding" in out


def test_yaml_errors_without_a_mark_are_one_line() -> None:
    assert yaml_problem("a: !!python/name:os.system x\n") == (
        "not valid YAML: line 1, column 4: could not determine a constructor for the tag "
        "'tag:yaml.org,2002:python/name:os.system'"
    )
    assert yaml_problem("---\na: 1\n---\nb: 2\n") is None


PICKY_STUB = """#!/bin/sh
for argument in "$@"; do
  if [ "$argument" = "$PICKY_PATH" ]; then
    echo "Error: running test: parse configurations: parser unmarshal: yaml: bad thing, \\
path: $PICKY_PATH" >&2
    exit 1
  fi
done
printf '%s\\n' "$@" > "$STUB_DIR/args"
cat "$STUB_DIR/output.json"
"""


def test_a_file_conftest_cannot_parse_is_left_out(
    stub: Path, home: Path, repo: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (stub / "conftest").write_text(PICKY_STUB, encoding="utf-8")
    monkeypatch.setenv("PICKY_PATH", ".github/workflows/validate.yml")
    _set_output(stub, warnings=[WARNING], failures=[])

    report = run.check(home, repo, NOW)

    assert report.findings == [WARNING]
    assert report.errors == [
        run.ParseError(
            ".github/workflows/validate.yml",
            "conftest cannot parse it: parser unmarshal: yaml: bad thing",
        )
    ]
    assert ".github/workflows/validate.yml" not in (stub / "args").read_text().splitlines()


def test_render_text_groups_findings_by_requirement() -> None:
    parse_error = run.ParseError(".github/workflows/bad.yml", "not valid YAML: line 1, column 1: x")
    second = replace(WARNING, path=".github/workflows/a.yml")
    titles = {"GHA-07": "A workflow's name is its filename stem in Title Case"}
    assert run.render_text(run.Report([WARNING, second], [parse_error]), titles) == (
        "PARSE  error  1 finding\n"
        f"{run.PARSE_TITLE}\n"
        "  .github/workflows/bad.yml\n"
        "    not valid YAML: line 1, column 1: x\n"
        "\n"
        "GHA-07  warning  2 findings\n"
        f"{titles['GHA-07']}\n"
        f"{WARNING.url}\n"
        "  .github/workflows/a.yml\n"
        f"    {WARNING.message}\n"
        "  .github/workflows/ci.yml\n"
        f"    {WARNING.message}\n"
        "\n"
        "2 warnings, 1 error in 2 requirements.\n"
    )


def test_render_text_summary() -> None:
    assert run.render_text(run.Report([], []), {}) == "No findings.\n"
    only_warnings = run.render_text(run.Report([WARNING], []), {})
    assert only_warnings.endswith(
        "1 warning, 0 errors in 1 requirement.\n"
        "Warnings do not fail the check; --fail-on warning makes them fail.\n"
    )
    assert "Warnings do not fail" not in run.render_text(run.Report([WARNING], []), {}, "warning")


def test_render_text_marks_unenforced_families() -> None:
    unenforced = replace(WARNING, enforced=False)
    other = replace(WARNING, id="HOOKS-01", path=".config/lefthook.yml", enforced=False)
    rendered = run.render_text(run.Report([unenforced, other], []), {}, "warning")
    assert rendered.startswith("GHA-07  warning (not enforced)  1 finding\n")
    assert "HOOKS-01  warning (not enforced)  1 finding\n" in rendered
    assert rendered.endswith(
        "2 warnings, 0 errors in 2 requirements.\n"
        "2 of them are in families this repository does not enforce yet (GHA, HOOKS), "
        "so they do not fail the check.\n"
    )
    assert unenforced.line().startswith("warning (not enforced) [GHA-07] ")
