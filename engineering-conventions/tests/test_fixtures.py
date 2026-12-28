from collections.abc import Callable
from pathlib import Path

import pytest

from conventions_tools.fixtures import (
    FIXTURE_NOW,
    RELEASE_FILE,
    REMOVED_FILE,
    SNAPSHOT_FILE,
    CaseResult,
    SnapshotEntry,
    case_dirs,
    finding_problems,
    materialize,
    read_snapshot,
    run_case,
    run_cases,
)
from conventions_tools.paths import product_dir
from conventions_tools.run import PARSE_ID, Finding, RunnerError, check, check_together, fails

CASES = case_dirs(product_dir())


def test_fixture_repositories_exist() -> None:
    assert CASES, "tests/fixtures/repos/ must hold at least one case"
    assert "clean" in {case.name for case in CASES}


@pytest.fixture(scope="session")
def recorded(product: Path) -> dict[str, list[SnapshotEntry]]:
    return read_snapshot(product)


# How many cases share one conftest run. A larger batch compiles the policies
# fewer times, but leaves more to repeat when another worker takes over part of it.
BATCH = 16


@pytest.fixture(scope="session")
def result_of(
    request: pytest.FixtureRequest, product: Path, recorded: dict[str, list[SnapshotEntry]]
) -> Callable[[Path], CaseResult]:
    """Run a case with its neighbours, of those selected, and keep all their results."""
    nodes = {item.name for item in request.session.items}
    selected = [case for case in CASES if f"test_fixture_repository[{case.name}]" in nodes]
    results: dict[Path, CaseResult] = {}

    def result(case: Path) -> CaseResult:
        if case not in results:
            start = selected.index(case) // BATCH * BATCH
            batch = selected[start : start + BATCH]
            try:
                results.update(zip(batch, run_cases(product, batch, recorded), strict=True))
            except (RunnerError, OSError):
                # A case that stops the run fails by itself, not its neighbours.
                results[case] = run_case(product, case, recorded)
        return results[case]

    return result


@pytest.mark.parametrize("case", CASES, ids=lambda case: case.name)
def test_fixture_repository(case: Path, result_of: Callable[[Path], CaseResult]) -> None:
    result = result_of(case)
    assert result.passed, result.report()


def test_cases_run_together_match_cases_run_alone(
    product: Path, recorded: dict[str, list[SnapshotEntry]]
) -> None:
    # One with findings, one with none, one whose declaration is invalid and
    # one with release data of its own.
    names = {"clean", "gha-07-display-name", "adopt-02-invalid-declaration"}
    cases = [case for case in CASES if case.name in names or (case / RELEASE_FILE).is_file()]
    assert len(cases) > len(names)
    alone = [run_case(product, case, recorded) for case in cases]
    assert run_cases(product, cases, recorded) == alone


def test_a_file_only_conftest_refuses_leaves_the_other_repositories_checked(
    product: Path, tmp_path: Path
) -> None:
    clean = product / "tests" / "fixtures" / "repos" / "clean"
    refused = materialize(clean, tmp_path / "refused")
    # The runner's own YAML parser accepts a null key.
    (refused / ".github" / "workflows" / "validate.yml").write_text("{a: 1, ~: 2}\n")
    repositories = {refused: None, materialize(clean, tmp_path / "clean"): None}
    alone = [check(product, repo, FIXTURE_NOW) for repo in repositories]
    assert [[error.path for error in report.errors] for report in alone] == [
        [".github/workflows/validate.yml"],
        [],
    ]
    assert check_together(product, repositories, FIXTURE_NOW) == alone


def test_the_snapshot_names_only_cases_that_exist(
    recorded: dict[str, list[SnapshotEntry]],
) -> None:
    stale = sorted(set(recorded) - {case.name for case in CASES})
    assert not stale, f"{SNAPSHOT_FILE} records deleted cases {stale}; run --update-snapshot"


def test_a_reworded_message_fails_against_the_snapshot(product: Path) -> None:
    case = product / "tests" / "fixtures" / "repos" / "gha-07-display-name"
    result = run_case(product, case, {})
    ((path, rid, severity, _, enforced),) = result.snapshot
    reworded = {case.name: [(path, rid, severity, "something else", enforced)]}
    changed = run_case(product, case, reworded)
    assert not changed.passed
    assert "--update-snapshot" in changed.report()


def test_a_finding_that_links_elsewhere_is_a_problem(product: Path) -> None:
    finding = Finding("GHA-07", "a.yml", "wrong", "warning", "https://example.com/x", "EC-0002")
    (problem,) = finding_problems(product, [finding], "main")
    assert "workflow-files.md#gha-07" in problem


@pytest.mark.parametrize("message", ["", "two\nlines", "name %!v(MISSING)", "left %s here"])
def test_a_malformed_message_is_a_problem(product: Path, message: str) -> None:
    # PARSE carries no URL, so only the message is judged.
    finding = Finding(PARSE_ID, "a.yml", message, "error", "", "")
    assert finding_problems(product, [finding], "main")


def _case(tmp_path: Path, name: str, files: dict[str, str]) -> Path:
    for relative, text in files.items():
        path = tmp_path / name / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
    return tmp_path / name


def test_a_case_overlays_clean_and_removes_what_it_lists(tmp_path: Path) -> None:
    _case(tmp_path, "clean", {"a.yml": "base\n", "b.yml": "base\n", "expected.json": "[]\n"})
    case = _case(
        tmp_path,
        "gha-99-example",
        {"a.yml": "changed\n", "c.yml": "added\n", REMOVED_FILE: "b.yml\n", "expected.json": "[]"},
    )
    repo = materialize(case, tmp_path / "out")
    files = {p.relative_to(repo).as_posix(): p.read_text() for p in repo.rglob("*")}
    assert files == {"a.yml": "changed\n", "c.yml": "added\n"}


def test_removing_a_file_clean_does_not_have_fails(tmp_path: Path) -> None:
    _case(tmp_path, "clean", {"a.yml": "base\n"})
    case = _case(tmp_path, "gha-99-example", {REMOVED_FILE: "typo.yml\n"})
    with pytest.raises(FileNotFoundError, match=r"typo\.yml"):
        materialize(case, tmp_path / "out")


def test_the_example_consumer_meets_every_check(product: Path) -> None:
    report = check(product, product / "examples" / "consumer", FIXTURE_NOW)
    assert [*report.findings, *report.errors] == []


# The example passes the output and release checks only by holding the files
# they read; without them those checks have nothing to report, and the example
# would stop showing adopters how to declare and release an output.
EXAMPLE_RELEASE_FILES = (
    ".repo/outputs.toml",
    ".github/release-please/config.json",
    ".github/release-please/manifest.json",
    ".github/workflows/release.yml",
)


@pytest.mark.parametrize("relative", EXAMPLE_RELEASE_FILES)
def test_the_example_consumer_declares_and_releases_an_output(product: Path, relative: str) -> None:
    assert (product / "examples" / "consumer" / relative).is_file()


def test_the_staged_example_reports_what_it_does_not_enforce(product: Path) -> None:
    # A staged adoption: the waiver is used (no ADOPT-06), and the one finding
    # left is in a family the build does not enforce yet, so it cannot fail.
    report = check(product, product / "examples" / "staged-consumer", FIXTURE_NOW)
    assert report.errors == []
    assert [(f.id, f.path, f.enforced) for f in report.findings] == [
        ("TASK-05", "Taskfile.yml", False)
    ]
    assert not fails(report.findings, "warning")
