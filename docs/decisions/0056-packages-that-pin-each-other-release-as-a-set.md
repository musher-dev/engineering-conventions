---
title: Packages release from their own pull requests, and those that pin each other release as a set
date: 2026-12-28
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0017"]
---

# 0056 — Packages release from their own pull requests, and those that pin each other release as a set

## Context

[Decision 0017](0017-releases-from-drafts.md) says a repository with several packages opens one grouped release pull
request, and rejects one per package. [REL-06](../../engineering-conventions/definitions/conventions/releases/release-configuration.md#rel-06),
which shipped the same day, asks for the opposite: `separate-pull-requests: true`. Every repository with several
independent packages follows REL-06, so the record and the practice have disagreed since.

REL-06's reason is that a change to one package should not wait for another's review. It fails where packages pin each
other's exact versions. In `musher-dev/specifications` a release of the core family has to be followed by a release of
every family built on it. With one pull request each, those merge in dependency order, and they race once release pull
requests merge themselves ([decision 0054](0054-a-release-pull-request-merges-itself.md)). That repository releases
the set from one pull request, and waives REL-06 to do it
([#223](https://github.com/musher-dev/engineering-conventions/issues/223)).

## Decision

**We will keep one release pull request per package as the default, and accept one for packages the config declares as a
release set.**

- **Independent packages** set `separate-pull-requests: true`. This replaces decision 0017's grouped default.
- **A release set** sets `separate-pull-requests: false` and `group-pull-request-title-pattern`. The pattern is the
  declaration: `false` alone is release-please's default, so it cannot say the grouping was meant.
- **The pattern** starts with `chore(release):` and includes `${branch}`. release-please finds the merged pull request
  by matching its title against the pattern. With no placeholder it never matches, and nothing is tagged.

Each package in a set keeps its own version, tag and release. The rest of decision 0017 stands.

## Consequences

### Positive

- A repository whose packages pin each other releases them without a waiver.
- A title pattern that would leave a merged release untagged is reported before the release.

### Negative

- A set waits together: holding its pull request holds every package in it.
- A repository can declare a set for packages that are independent, and the check cannot tell.

### Neutral

- No configuration that passed before is reported now.

## Enforcement

REL-06 reports several packages with neither setting, and a set whose title pattern release-please cannot read back.
Whether the packages do pin each other is `review-only`.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Require one per package | REL-06 as it was | rejected: it forces dependent packages through an ordered chain of merges |
| Require one grouped pull request | Decision 0017 as written | rejected: independent packages wait for each other, and every repository that has them does otherwise |
| Accept `separate-pull-requests: false` alone | No declaration | rejected: it is the default, so an oversight would pass |
| Accept a set declared by its title pattern | This decision | **chosen** |

## References

- [Decision 0017: Repositories release with release-please from a draft](0017-releases-from-drafts.md)
- [`musher-dev/specifications` ADR 0082](https://github.com/musher-dev/specifications/blob/main/docs/adr/0082-the-families-that-changed-release-as-one-set.md)
- [release-please manifest releaser](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md)
