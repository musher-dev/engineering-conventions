"""The `conventions` command line."""

import argparse
import sys
from collections.abc import Sequence
from pathlib import Path

from conventions_tools import classify, generate, invariants, run
from conventions_tools.content import load_content
from conventions_tools.fixtures import case_dirs, read_snapshot, run_case, write_snapshot
from conventions_tools.loading import ContentError
from conventions_tools.paths import product_dir
from conventions_tools.profiles import ProfileError

EXIT_OK = 0
EXIT_FINDINGS = 1
EXIT_ERROR = 2


def _generate(arguments: argparse.Namespace) -> int:
    product = product_dir()
    outputs = generate.build_outputs(load_content(product))
    if arguments.check:
        diffs = generate.drift(outputs, product)
        for diff in diffs:
            sys.stdout.write(diff)
        if diffs:
            print("generated files are out of date; run `conventions generate`", file=sys.stderr)
            return EXIT_FINDINGS
        return EXIT_OK
    for path in generate.write(outputs, product):
        print(f"wrote {path.relative_to(product)}")
    return EXIT_OK


def _invariants(arguments: argparse.Namespace) -> int:
    problems = invariants.check_all(product_dir(), arguments.baseline)
    for problem in problems:
        print(problem)
    if problems:
        print(f"{len(problems)} invariant problem(s)", file=sys.stderr)
        return EXIT_FINDINGS
    print("invariants hold")
    return EXIT_OK


def _classify(arguments: argparse.Namespace) -> int:
    verdict = classify.classify(product_dir(), arguments.baseline, arguments.title)
    sys.stdout.write(verdict.report())
    return EXIT_OK if verdict.passed else EXIT_FINDINGS


def _check(arguments: argparse.Namespace) -> int:
    now = run.validate_now(arguments.now) if arguments.now else run.utc_now()
    repo = Path(arguments.repo_dir)
    repository = run.repository_name(repo.resolve(), arguments.repository)
    report = run.check(product_dir(), repo, now, repository=repository)
    if arguments.format == "json":
        sys.stdout.write(run.render_json(report))
    else:
        titles = run.requirement_titles(product_dir())
        sys.stdout.write(run.render_text(report, titles, arguments.fail_on))
    if report.errors:
        return EXIT_ERROR
    return EXIT_FINDINGS if run.fails(report.findings, arguments.fail_on) else EXIT_OK


def _fixtures(arguments: argparse.Namespace) -> int:
    product = product_dir()
    cases = case_dirs(product)
    if not cases:
        print("no fixture repositories found under tests/fixtures/repos/", file=sys.stderr)
        return EXIT_FINDINGS
    if arguments.update_snapshot:
        results = [run_case(product, case) for case in cases]
        path = write_snapshot(product, results)
        print(f"wrote {path.relative_to(product)}")
    else:
        recorded = read_snapshot(product)
        results = [run_case(product, case, recorded) for case in cases]
    for result in results:
        print(result.report())
    failed = [result.name for result in results if not result.passed]
    if failed:
        print(f"{len(failed)} of {len(results)} fixture(s) failed", file=sys.stderr)
        return EXIT_FINDINGS
    return EXIT_OK


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="conventions",
        description="Generate, verify and run musher-dev/engineering-conventions.",
    )
    commands = parser.add_subparsers(dest="command", required=True)

    generate_parser = commands.add_parser(
        "generate",
        help="write checks/data/index.json, the Vale styles and definitions/conventions/README.md",
    )
    generate_parser.add_argument(
        "--check",
        action="store_true",
        help="print a diff against the committed files instead of writing; exit 1 on drift",
    )
    generate_parser.set_defaults(handler=_generate)

    invariants_parser = commands.add_parser(
        "invariants", help="check the content, Rego checks and fixtures against each other"
    )
    invariants_parser.add_argument(
        "--baseline",
        default="HEAD",
        metavar="REF",
        help=(
            "git ref whose index.json IDs must survive (append-only check); default HEAD. "
            "A ref that does not resolve fails; an empty or all-zero value (a branch's first "
            "push) skips the check with a notice"
        ),
    )
    invariants_parser.set_defaults(handler=_invariants)

    classify_parser = commands.add_parser(
        "classify",
        help="fail a pull request whose title's type is below the change class of its index diff",
        description=(
            "Diff checks/data/index.json against the one published at --baseline, rank each "
            "change by decision 0005's change classification, and compare the strongest with "
            "the Conventional Commit type of --title."
        ),
        epilog=(
            "It is a lower bound only. A diagnostic message lives in Rego and a check's logic "
            "in its code, and neither is in the index, so a change there needs a type this "
            "command cannot see; choose it from "
            f"{classify.CLASSIFICATION_URL}. A higher type than the minimum always passes, and a "
            "release pull request (chore(release): ...) is skipped. Exit status: 0 when the "
            "type meets the minimum, 1 when it is below it, 2 when the title is not a "
            "Conventional Commit or the baseline does not resolve."
        ),
    )
    classify_parser.add_argument(
        "--baseline",
        required=True,
        metavar="REF",
        help=(
            "git ref whose published index.json the change builds on, such as the pull "
            "request's base commit. A ref that does not resolve fails; an empty or all-zero "
            "value, or a ref that predates the index, skips the check with a notice"
        ),
    )
    classify_parser.add_argument(
        "--title",
        required=True,
        help="the pull request title, which becomes the squash commit release-please reads",
    )
    classify_parser.set_defaults(handler=_classify)

    check_parser = commands.add_parser(
        "check",
        help="check a repository against the conventions",
        description="Check a repository against the conventions and print one line per finding.",
        epilog=(
            f"A workflow, action or ruleset that is not valid YAML or JSON is left out of the "
            f"check and reported as `error [{run.PARSE_ID}] <path> — <reason>`; {run.PARSE_ID} "
            "is a diagnostic, not a requirement, and cannot be waived. Every other finding is "
            "still printed. Exit status: 0 when nothing at or above --fail-on is found, 1 when "
            f"something is, 2 when the check could not run or any file was reported as "
            f"{run.PARSE_ID}."
        ),
    )
    check_parser.add_argument("repo_dir", help="root of the repository to check")
    check_parser.add_argument(
        "--output",
        "--format",
        "-o",
        dest="format",
        choices=("text", "json"),
        default="text",
        help="text for a person (default), json for a program; the same as bin/conventions",
    )
    check_parser.add_argument(
        "--fail-on",
        choices=("warning", "error"),
        default="error",
        help="lowest severity that makes the command exit 1 (default: error)",
    )
    check_parser.add_argument(
        "--now",
        metavar="RFC3339",
        help="evaluate waiver expiry at this time instead of the current time",
    )
    check_parser.add_argument(
        "--repository",
        metavar="[OWNER/]NAME",
        help=(
            "the repository's owner and name, which the layout and release checks read; "
            "default CONVENTIONS_REPOSITORY, else GITHUB_REPOSITORY when REPO_DIR is "
            "GITHUB_WORKSPACE, else the origin remote when REPO_DIR is a work-tree root"
        ),
    )
    check_parser.set_defaults(handler=_check)

    fixtures_parser = commands.add_parser(
        "fixtures",
        help=(
            "run every tests/fixtures/repos case and compare with expected.json and "
            "tests/fixtures/findings.snapshot.json"
        ),
    )
    fixtures_parser.add_argument(
        "--update-snapshot",
        action="store_true",
        help="rewrite findings.snapshot.json from what the checks report now, then compare",
    )
    fixtures_parser.set_defaults(handler=_fixtures)
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    arguments = build_parser().parse_args(argv)
    handler = arguments.handler
    try:
        return handler(arguments)
    except (ContentError, ProfileError, run.RunnerError) as error:
        print(f"conventions {arguments.command}: {error}", file=sys.stderr)
        return EXIT_ERROR
