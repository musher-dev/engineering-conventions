---
title: The runner finds the hosts under a declared domain in every text file
date: 2026-12-12
status: proposed
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0015"]
---

# 0048 — The runner finds the hosts under a declared domain in every text file

## Context

A find-and-replace that moved an analytics host from `e.<domain>` to `v.<domain>` also turned every
`console.<domain>` into `consolv.<domain>`, in source, environment schemas, tests, a vendored OpenAPI document and
published copy, in several repositories at once. The tests passed because the replace rewrote them too, and no check
knew that `consolv` is not a host. [EC-0049](../../engineering-conventions/definitions/conventions/repository/hostnames.md)
lets a repository declare the hosts under its domain and reports any other one (REPO-23).

That check has to read every text file a repository holds, and the runner gives the checks only what
[decision 0015](0015-the-runner-reads-what-conftest-cannot-select.md) selects: the files conftest parses, and the
text of a fixed set of small files, up to 256 KiB each. Embedding every file's text would put a whole repository,
lockfiles and minified bundles included, into the input of one conftest process, and a file over the limit, the file
most likely to be generated or vendored, would be silently skipped. Decision 0001 keeps consumers to conftest, jq and
Vale, and `bin/conventions` already needs git.

## Decision

The runner searches for the hosts itself, and adds only what it finds to the inventory:

| Field | Holds | How the runner makes it |
| --- | --- | --- |
| `hostnames` | For each domain the conventions declaration lists under `[[hostnames]]`, every match in a text file as `{path, line, text}` | `git grep -a -n -o -i -E -z`, with `--untracked` in a work tree's root and `--no-index` elsewhere, in the C locale |

- **The search finds candidates; Rego decides.** The pattern, defined once in `bin/conventions` as `HOSTNAME_LABELS`
  and `HOSTNAME_TAIL`, matches one character before a host, the host's labels, the domain, and any host characters
  after it. `lib/hostnames.rego` then decides what a person would: that `console.example.devops` is not under
  `example.dev`, that `%2F` before `auth` is an escape, and that `{name}.apps`, `%s.apps` and `$APP.apps` are
  placeholders, while `$APP-consolv` keeps its literal part. The rules live in one
  place, are covered by `opa test`, and change without touching either runner.
- **The domain is the consumer's.** The runner searches only domains the declaration lists, of the shape
  `DOMAIN_PATTERN` allows, matched against the whole value, so that a domain ending in a newline is not searched, and
  the pattern built from one is never more than escaped dots. A repository that declares none runs no search; the
  declaration's schema (ADOPT-02) reports a domain of another shape.
- **Every text file is searched**, as the runner lists files: in a work tree's root, tracked and untracked but not
  ignored; with `-C` on a directory below it, every file, ignored ones included, as `find` lists them there. Vendored
  and generated files are included: the incident above rewrote a vendored OpenAPI document. The checks leave out the
  fixture directories, as every check does, and the declaration itself.
- **`.gitattributes` hides nothing.** `git grep -I` honours a `binary` or `-diff` attribute, so a lockfile or a
  minified bundle marked that way would never be read. The search runs with `-a` instead, and the runner drops the
  matches in a file with a NUL in its first 8000 bytes (`BINARY_PROBE`), git's own test for a binary file, made
  without the attributes. To keep that test cheap, a second `git grep -I -l -F` for the domain lists the files git
  reads as text, and only the other files with matches, usually none or a few, are read for a NUL
  (`bin/binary-candidates.jq`). An attribute can therefore make a file with a NUL read as text, never hide a text
  file. This needs no `--attr-source`, so any git that has `git grep --untracked` and `--no-index` will do.
- **The search is bounded, not the lines.** The pattern reads at most eight labels of at most 63 characters before the
  domain and 64 host characters after it, so the work per character of a file is bounded and a line of any length is
  searched in full: a megabyte of dotted or hex text takes a fraction of a second, where an unbounded pattern took
  minutes. No line is skipped, so the bound hides no host of eight labels or fewer.
- **A search that cannot run stops the check.** If git grep exits with anything but 0 (found) or 1 (none), as it does
  when git refuses a repository it does not trust, both runners stop with exit status 2 and name the domain and git's
  message, rather than report nothing. A broken search must never pass REPO-23, nor make REPO-24 read every declared
  host as unmentioned.
- **Both runners run the same command.** `src/conventions_tools/run.py` reads the pattern from the launcher, as it
  reads the other selections, and parses git's output as `bin/inventory.jq` does.

## Consequences

### Positive

- A mistyped or mangled host under the organization's domain is reported in the pull request that introduced it, in
  every text file it reached, with the declared host it most resembles.
- The inventory grows by the matches alone, never by the text of the files searched, and no file is too large to
  search.

### Negative

- The check sees only what one pattern finds. A host split across lines, or built at run time from parts, an escaped
  or percent-encoded dot, and a submodule's files are not read; EC-0049 lists them under "Not handled".
- A repository whose git refuses the search, such as a checkout owned by another user without `safe.directory`, now
  fails `conventions check` until that is fixed, where it would otherwise have passed in silence.
- The runner reads the declaration before the check, with `conftest parse`, as `conventions waivers` does.

### Neutral

- A repository that declares no `[[hostnames]]` sees no change.

## Enforcement

- `tests/test_launcher.py` runs both runners on the fixture repositories, the REPO-23 and REPO-24 cases among them,
  and requires the same findings.
- `tests/test_run.py::test_selection_is_read_from_the_launcher` fails if the launcher stops defining a pattern.
- `lib/hostnames_test.rego` covers how a match is read: escapes, placeholders, printf verbs and variables, emphasis,
  case, a longer name and an address.
- Both test suites hold each runner to stopping on a search git refuses, to searching a file `.gitattributes` marks
  binary, to leaving out a domain with a newline, and the runner to a bounded time on a megabyte line.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Embed every text file | Add every file to `texts` and match in Rego | rejected: the inventory would hold the whole repository, and the size limit would skip exactly the large generated and vendored files the incident reached |
| A Vale rule | Vale already reads every prose file | rejected: Vale reads prose and markup and the comments of code, not a string in source, a schema or a JSON document |
| A list of full hostnames | `hosts = ["console.example.dev"]` | rejected: the replace that corrupts the code rewrites the list too, and the check then agrees with it |
| git grep in the runner, rules in Rego | This decision | **chosen** |

## References

- [Decision 0001: Validation engines](0001-validation-engines.md)
- [Decision 0015: The runner reads what conftest cannot select](0015-the-runner-reads-what-conftest-cannot-select.md)
- [EC-0049 Hostnames](../../engineering-conventions/definitions/conventions/repository/hostnames.md)
- [git grep](https://git-scm.com/docs/git-grep)
