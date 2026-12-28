"""Which pins reusable-maintain-dependencies.yml moves, leaves or puts back (decision 0055)."""

import json
import os
import subprocess
from pathlib import Path

import pytest
import yaml

from conventions_tools.paths import product_dir

WORKFLOW = product_dir().parent / ".github" / "workflows" / "reusable-maintain-dependencies.yml"

# Vendors the release: a.json follows the major for `changes`, never for `same`.
SYNC = """
[ "$REPOSITORY" != broken ] || { echo partial > stray; exit 3; }
[ "$REPOSITORY" != stuck ] || exit 0
python3 - << 'PY'
import os, pathlib, re
r, v = os.environ["REPOSITORY"], os.environ["VERSION"]
p = pathlib.Path(".repo/dependencies.toml")
old = rf'(repository = "{r}"\\noutput = "contracts"\\nversion = )"[^"]+"'
p.write_text(re.sub(old, rf'\\1"{v}"', p.read_text()))
d = pathlib.Path(f"app/contracts/vendor/{r.removeprefix('.')}/contracts")
if d.is_dir():
    (d / "release.json").write_text(v)
    if r == "changes": (d / "a.json").write_text(v.split(".")[0])
PY
"""


def _run(
    tmp_path: Path, pins: list[tuple[str, str, str, str]], extra: str = "", others: str = ""
) -> tuple[str, str, str]:
    """Run the step over (repository, pinned, latest in major, latest) pins."""
    steps = yaml.safe_load(WORKFLOW.read_text())["jobs"]["sync"]["steps"]
    script = next(s["run"] for s in steps if s["name"] == "Fetch the newer releases")
    repo, bin_dir, out = tmp_path / "repo", tmp_path / "bin", tmp_path / "out"
    for directory in (repo / ".repo", bin_dir):
        directory.mkdir(parents=True)
    declaration = ""
    status: list[dict[str, str]] = []
    for name, pinned, in_major, latest in pins:
        declaration += f'[[dependencies]]\nrepository = "{name}"\noutput = "contracts"\n'
        declaration += f'version = "{pinned}"\n{extra}\n'
        state = "current" if latest == pinned else "behind-major"
        status.append(
            {
                "repository": name,
                "output": "contracts",
                "pinned": pinned,
                "latest": latest,
                "latestInMajor": in_major,
                "state": state,
            }
        )
        if name != "fetched":
            vendor = repo / f"app/contracts/vendor/{name.removeprefix('.')}/contracts"
            vendor.mkdir(parents=True)
            (vendor / "a.json").write_text(pinned.split(".", maxsplit=1)[0])
            (vendor / "release.json").write_text(pinned)
    (repo / ".repo/dependencies.toml").write_text(declaration)
    lock = repo / "mise.lock"
    lock.write_text("as committed")
    (tmp_path / "status.json").write_text(json.dumps(status))
    for tool, body in (("conventions", f"cat {tmp_path}/status.json"), ("task", "exit 0")):
        (bin_dir / tool).write_text(f"#!/bin/sh\n{body}\n")
        (bin_dir / tool).chmod(0o755)
    identity = ["-c", "user.name=t", "-c", "user.email=t@example.com"]
    for args in (["init", "-q"], ["add", "-A"], [*identity, "commit", "-q", "-m", "base"]):
        subprocess.run(["git", *args], cwd=repo, check=True)
    lock.write_text("as installing the tools left it")
    env = {
        **os.environ,
        "PATH": f"{bin_dir}:{os.environ['PATH']}",
        "OUT": str(out),
        "RUNNER_TEMP": str(tmp_path),
        "SYNC_COMMAND": SYNC,
        "OTHER_PINS_COMMAND": others,
        "GITHUB_OUTPUT": str(tmp_path / "output"),
        "GITHUB_STEP_SUMMARY": str(tmp_path / "summary"),
    }
    subprocess.run(["bash", "-c", script], cwd=repo, env=env, check=True)
    clean = subprocess.run(
        ["git", "status", "--porcelain"], cwd=repo, check=True, capture_output=True, text=True
    )
    assert clean.stdout == ""
    body, patch = (out / "body.md").read_text(), (out / "pins.patch").read_text()
    assert "mise.lock" not in patch
    assert (tmp_path / "output").read_text() == f"moved={'true' if patch else 'false'}\n"
    return body, patch, (out / "failed").read_text()


@pytest.mark.parametrize(
    ("pin", "says"),
    [
        (("same", "1.0.0", "1.2.0", "1.2.0"), "same contracts: 1.0.0 to 1.2.0"),
        (("same", "1.0.0", "1.2.0", "3.0.0"), "same contracts: 1.0.0 to 3.0.0"),
        ((".same", "1.0.0", "1.2.0", "3.0.0"), ".same contracts: 1.0.0 to 3.0.0"),
        (("changes", "1.0.0", "1.2.0", "3.0.0"), "changes contracts: 1.0.0 to 1.2.0"),
        (("fetched", "1.0.0", "1.2.0", "3.0.0"), "fetched contracts: 1.0.0 to 1.2.0"),
    ],
)
def test_a_pin_moves_as_far_as_it_may(
    tmp_path: Path, pin: tuple[str, str, str, str], says: str
) -> None:
    body, patch, failed = _run(tmp_path, [pin])
    assert says in body
    assert patch
    assert not failed


def test_a_changed_major_waits_for_a_person(tmp_path: Path) -> None:
    body, patch, failed = _run(tmp_path, [("changes", "1.2.0", "1.2.0", "2.0.0")])
    assert "## Waiting for a person\n\n- changes contracts 2.0.0 is a new major" in body
    assert (patch, failed) == ("", "")


def test_a_failing_pin_is_put_back_and_the_others_move(tmp_path: Path) -> None:
    pins = [(name, "1.0.0", "1.1.0", "1.1.0") for name in ("broken", "stuck", "same")]
    body, patch, failed = _run(tmp_path, pins)
    assert "- same contracts: 1.0.0 to 1.1.0" in body
    assert "stray" not in patch
    assert [line.split(" ", 1)[0] for line in failed.splitlines()] == ["broken", "stuck"]


def test_a_held_pin_stays_and_says_why(tmp_path: Path) -> None:
    body, patch, failed = _run(
        tmp_path, [("same", "1.0.0", "1.1.0", "1.1.0")], 'held = "breaks sign-in"'
    )
    assert "same contracts stays at 1.0.0, held: breaks sign-in" in body
    assert (patch, failed) == ("", "")


def test_the_undeclared_pins_move_too(tmp_path: Path) -> None:
    pins = [("same", "1.0.0", "1.0.0", "1.0.0")]
    body, patch, failed = _run(tmp_path, pins, others="echo 2.0.0 > agent.ref")
    assert "- the undeclared pins, in `agent.ref`" in body
    assert "+2.0.0" in patch
    assert not failed


def test_undeclared_pins_that_fail_are_put_back(tmp_path: Path) -> None:
    pins = [("same", "1.0.0", "1.1.0", "1.1.0")]
    body, patch, failed = _run(tmp_path, pins, others="echo 2.0.0 > agent.ref; exit 1")
    assert "- same contracts: 1.0.0 to 1.1.0" in body
    assert "agent.ref" not in patch
    assert failed == "the undeclared pins: the sync failed (1)"


def test_nothing_to_move(tmp_path: Path) -> None:
    assert _run(tmp_path, [("same", "1.0.0", "1.0.0", "1.0.0")]) == (
        "Every pin is current.\n",
        "",
        "",
    )


def test_the_token_reads_the_producers_and_the_other_pins_repositories(tmp_path: Path) -> None:
    steps = yaml.safe_load(WORKFLOW.read_text())["jobs"]["sync"]["steps"]
    script = next(s["run"] for s in steps if s.get("id") == "producers")
    (tmp_path / ".repo").mkdir()
    (tmp_path / ".repo/dependencies.toml").write_text(
        '[[dependencies]]\nrepository = "platform-api"\noutput = "contracts"\nversion = "1.0.0"\n'
    )
    for others, expected in (
        ("", "engineering-conventions,platform-api"),
        ("host-config, host-agent", "engineering-conventions,host-agent,host-config,platform-api"),
    ):
        output = tmp_path / "output"
        output.unlink(missing_ok=True)
        env = {**os.environ, "OTHER_PINS_REPOSITORIES": others, "GITHUB_OUTPUT": str(output)}
        subprocess.run(["bash", "-c", script], cwd=tmp_path, env=env, check=True)
        assert output.read_text() == f"repositories={expected}\n"


@pytest.mark.parametrize(
    ("pulls", "closed"),
    [
        ([], None),
        ([{"number": 7, "isCrossRepository": False, "isDraft": False}], "7"),
        ([{"number": 7, "isCrossRepository": False, "isDraft": True}], None),
        ([{"number": 7, "isCrossRepository": True, "isDraft": False}], None),
    ],
)
def test_a_pull_request_with_nothing_left_to_move_is_closed(
    tmp_path: Path, pulls: list[dict[str, object]], closed: str | None
) -> None:
    job = yaml.safe_load(WORKFLOW.read_text())["jobs"]["close"]
    # A failed sync says nothing about the pins, so it closes nothing.
    assert "needs.sync.result == 'success'" in job["if"]
    assert "needs.sync.outputs.moved == 'false'" in job["if"]
    (tmp_path / "pulls.json").write_text(json.dumps(pulls))
    gh = tmp_path / "gh"
    gh.write_text(
        """#!/usr/bin/env bash
if [[ "$2" == list ]]; then jq -r "${@: -1}" "$PULLS"; else echo "$2 $3" >> "$CALLS"; fi
"""
    )
    gh.chmod(0o755)
    env = {
        "PATH": f"{tmp_path}:{os.environ['PATH']}",
        "PULLS": str(tmp_path / "pulls.json"),
        "CALLS": str(tmp_path / "calls"),
        "GITHUB_REPOSITORY": "musher-dev/example",
        "BASE_BRANCH": "main",
        "BRANCH": "maintain-dependencies",
        "COMMENT": "done",
    }
    subprocess.run(["bash", "-c", job["steps"][-1]["run"]], env=env, check=True)
    calls = tmp_path / "calls"
    made = calls.read_text().split() if calls.exists() else []
    assert made == (["close", closed] if closed else [])
