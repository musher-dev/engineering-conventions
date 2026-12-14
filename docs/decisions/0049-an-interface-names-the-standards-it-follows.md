---
title: An interface names the standards it follows, the requirement index is an interface, and an API is named apart from its surface
date: 2026-12-13
status: proposed
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0022"]
---

# 0049 — An interface names the standards it follows, the requirement index is an interface, and an API is named apart from its surface

## Context

An organization's architecture site shows each API a product serves and how it is governed: the document it keeps
to, the standards it follows, the requirements that hold it and where each is checked. Three gaps stop it from
reading that from the repositories that own it.

The standards an interface follows beyond its format, such as an RFC its tokens or errors follow or a protocol
specification at a dated revision, are written only in prose and tests. `[[interfaces]]` ([decision
0022](0022-interfaces-and-dependencies.md)) has no field for them, so a reader cannot list them, nor see which version
is followed.

The requirements are read from `checks/data/index.json`, which this repository publishes in every bundle but never
declared. A reader that vendors it has no release record to prove its copy and no promise about what a change may
break, and this repository has no check that a change to it is released as what it is.

The words differ by repository. The served thing has been called an "API surface", which fuses the thing at a base
path with the set of operations it answers; "contract" is taken by the retired output kind; "rule" means prose files
here and a checkable statement elsewhere.

## Decision

- **`[[interfaces]]` gains an optional `standards`**: a list of `{ title, url, version }`, `version` omitted for a
  standard that has none, in `outputs.schema.json` and [EC-0030](../../engineering-conventions/definitions/conventions/interfaces/interfaces-declaration.md#standards).
  It is information, not a requirement: no requirement asks for it, and OUT-02 checks its shape. Whether the
  interface keeps to a standard stays the producer's tests' work.
- **The requirement index is an interface**, `engineering-conventions#requirements-index`: `format = "data"`,
  `compatibility = "gated"`, generated, delivered by the `engineering-conventions` bundle. Its contracts tasks
  run what this repository already had: `contracts:generate` is `generate`, `contracts:check` is `generate:check`,
  `contracts:bundle` is `bundle:build`, and `contracts:breaking` runs `conventions classify` against the last release
  tag, so a change decision 0005 ranks as breaking fails unless a commit since that release is marked breaking. The
  bundle carries `release.json`, the release record of the index, at its root, `engineering-conventions/`.
- **The terminology names the parts apart**: API, operation, surface and definition (tagged `interfaces`), and
  standard and enforcement (tagged `governance`). A checkable statement taken from a standard or a convention is a
  requirement; "rule" is not added as a second word for it.

## Consequences

### Positive

- A repository can say which standards each interface follows, at which version, where a tool reads it.
- A reader can vendor the requirement index under EC-0032 and prove its copy offline, and a break in it now needs a
  release marked breaking, as for any gated interface.
- One set of words for the API, its operations and its definition, across repositories.

### Negative

- `contracts:breaking` needs the release tags in the clone. A clone without them fails the task rather than passing.
- `release.json` at the bundle's root is a new top-level entry, listed in `BUNDLE_ENTRIES`.

### Neutral

- `standards` is optional and no check reads it beyond its shape, so no declaration changes.
- `surface` keeps its ordinary sense in a phrase such as "a topic's file surface"; the term is the set of an API's
  operations.

## Enforcement

- OUT-02 validates `standards` against `outputs.schema.json`.
- `task conventions:self` holds this repository's declaration to IFACE-01 to IFACE-13, so the contracts tasks, the
  validate workflow's `contracts:check` and `contracts:breaking`, and the release workflow's `contracts:bundle` cannot
  be dropped.
- `bundle:verify` fails when `release.json` is missing or does not record the version and the index's SHA-256.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| A requirement that asks for `standards` | Report an interface without one | rejected: most interfaces follow only their format, and an empty list proves nothing |
| `standards` in the release record too | Carry it to consumers' vendored copies | rejected for now: the record proves bytes; a reader reads the declaration |
| Leave the index undeclared | Readers fetch it from the bundle | rejected: no proof, no promise, and no check on a break |
| A `rule` term | Match the word other repositories use | rejected: one statement, one word; `rule` already means `.claude/rules/` prose here |
| As above | Optional field, declared index, separate words | **chosen** |

## References

- [Decision 0022: Interfaces and dependencies](0022-interfaces-and-dependencies.md)
- [Decision 0027: Data documents, systemd units, fetched dependencies](0027-data-units-and-fetched-dependencies.md)
- [Decision 0005: Status, severity and versioning](0005-status-severity-and-versioning.md#change-classification)
- [Backstage: Descriptor format of catalog entities (API)](https://backstage.io/docs/features/software-catalog/descriptor-format/#kind-api)
