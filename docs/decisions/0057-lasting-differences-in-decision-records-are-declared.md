---
title: Lasting differences in a repository's decision records are declared, not waived
date: 2026-12-30
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
---

# 0057 — Lasting differences in a repository's decision records are declared, not waived

## Context

`musher-dev/specifications` keeps 89 decision records and never edits an accepted one; a check of its own fails a
change to one. Two facts about them cannot change:

- Records 0001 to 0087 have no Enforcement section, and record 0052 has no Consequences section. They were accepted
  before DEC-05 and DEC-06 applied there.
- Each record states its status, date and relations in a list under its title, and that check validates them.
  Frontmatter is not open to new records either: DEC-04 asks the older record to link back, which would edit it, and a
  frontmatter link cannot name one section of a record, as these do.

EC-0021 told such a repository to waive the requirement for the older records by path. A waiver is a promise to fix
something, so it expires within 180 days (ADOPT-05), and these would be renewed for ever. ADOPT-05 says a requirement a
repository will never meet is a case for changing the requirement
([specifications#425](https://github.com/musher-dev/specifications/issues/425)).

[Decision 0046](0046-kept-repository-names.md) met the same problem and rejected a waiver that a consumer marks as
permanent, because any repository could then excuse itself from any requirement. That still holds, so what is declared
here has to be narrow.

## Decision

**We will let a repository declare the two facts in the `[decisions]` table of `.repo/conventions.toml`.** Both keys are
optional, and a repository that sets neither is judged as before.

- **`sections_since`** is the number of the first record held to DEC-05 and DEC-06, such as `"0088"`. It is at most the
  next record's number, so it leaves out only records that exist. DEC-05 reports a later number.
- **`metadata_checked_by`** names the repository's own check that holds each record's status, date and links, such as
  `"task check:adr"`. DEC-02 and DEC-04 both read frontmatter, so neither applies while it is set. There is no way to
  opt out without naming a check: a blank name is reported by ADOPT-02 and changes nothing.

DEC-01, DEC-03 and DEC-07, the names, the numbers and the index, apply to every record either way.

## Consequences

### Positive

- A repository with immutable records conforms without a waiver, and each new record is still held to the sections.
- The declaration says what is true of the records, and a reviewer sees any change to it.

### Negative

- That the named check exists, runs in CI and holds what DEC-02 and DEC-04 would is not checked here.
- A tool that reads decision records across repositories cannot rely on frontmatter in one that sets
  `metadata_checked_by`.

### Neutral

- A waiver these keys make unnecessary matches nothing, so ADOPT-06 reports it until it is removed.

## Enforcement

The Rego tests of `conventions.checks.decisions.records` and the fixtures `dec-02-own-metadata-unchecked`,
`dec-05-sections-since-unwritten` and `dec-06-sections-since` prove what is still reported, and
`dec-02-passes-own-metadata` and `dec-06-passes-sections-since` what no longer is. That the named check does its job is
`review-only`: a reviewer of the declaration follows the name to the check.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Waivers renewed every 180 days | Keep the waiver by path | rejected: nothing will be fixed, so the date means nothing |
| A waiver without an expiry | Let a declaration mark a waiver as permanent | rejected, as in decision 0046: it would excuse any requirement |
| Frontmatter from a given record on | Hold only new records to DEC-02 | rejected: DEC-04 would still ask for edits to older records, and links to a section would be lost |
| Two keys for the metadata | `metadata = "own"` with a required `metadata_check` | rejected: one key says both, and cannot be set without naming the check |
| Two facts declared in `[decisions]` | This decision | **chosen** |

## References

- [EC-0021 Decision records](../../engineering-conventions/definitions/conventions/decisions/decision-records.md)
- [EC-0001 Conventions declaration, ADOPT-05](../../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md#adopt-05)
- [Decision 0046: Kept repository names](0046-kept-repository-names.md)
