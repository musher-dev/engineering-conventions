---
title: GitHub identity and protection are governed where they are created
date: 2026-12-14
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0000", "0012", "0013", "0031", "0036"]
---

# 0050 — GitHub identity and protection are governed where they are created

## Context

Five decisions gave each repository a copy of facts that only the GitHub organization makes true.
[Decision 0013](0013-identity-declaration.md) had every repository declare its name, system, component, kind, owner,
lifecycle, audience and tier in `.repo/repository.toml`, for a sync to copy into custom properties.
[Decision 0012](0012-repository-names.md) checked the name from inside the repository.
[Decision 0031](0031-the-default-branch-is-protected.md) and the release-tag requirements (REL-12, REL-13) had each
repository commit the rulesets that protect its default branch and its release tags.

Each copy drifted from what was applied. Repositories committed ruleset JSON that was never applied, so some release
tags were unprotected while their checks passed. Others carried hand-applied repository rulesets that duplicated the
organization's and, because the strictest rule wins, quietly overrode them. The organization repository kept its own
hand-copied list of the naming requirements, which drifted from the published one, and pulled identity back from each
repository on a schedule. A requirement checked in the repository can only report a name or a ruleset after it
already exists, which is too late to prevent it.

`musher-dev/.github-private` creates and configures every repository in the organization. It holds the organization's
**desired state**: every repository with its identity, its team access and its custom properties, and the organization
rulesets that protect branches and tags. Its own requirements check that desired state before anything is applied.

## Decision

**We will govern a repository's GitHub identity and protection where they are created, in
`musher-dev/.github-private`, and retire the per-repository checks of them.** Every repository is downstream of it.

- **Identity.** The name, system, component, kind, owner, lifecycle, audience and tier are desired state in
  `musher-dev/.github-private`, applied as the repository's name and custom properties. `.repo/repository.toml` is
  obsolete. [EC-0009](../../engineering-conventions/definitions/conventions/repository/identity-declaration.md)
  (REPO-01 to REPO-06) and
  [EC-0010](../../engineering-conventions/definitions/conventions/repository/repository-names.md) (REPO-07 to
  REPO-13) are retired, with `authority` pointing there. The registered systems, kinds, lifecycles and audiences stay
  terms here, as words the conventions use.
- **Protection.** Organization rulesets protect every default branch and every release tag. A repository commits no
  `.github/rulesets/*.json`.
  [EC-0041](../../engineering-conventions/definitions/conventions/branch-protection/default-branch-protection.md)
  (BRANCH-01 to BRANCH-04) is retired, and so are REL-12 and REL-13 of
  [EC-0025](../../engineering-conventions/definitions/conventions/releases/release-tags.md); REL-14, immutable
  releases, stays.
- **What the checks still need is declared in `.repo/conventions.toml`**
  ([EC-0001](../../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md)): `profile`,
  required unless `base-repo` is wanted, named for the repository's kind; an optional `component`, `audience` and
  `visibility`; and `[layout]`
  ([EC-0018](../../engineering-conventions/definitions/conventions/repository/layout.md)). The repository's name and
  owner come from the runner, which reads them from `--repository`, `GITHUB_REPOSITORY` or the origin remote.
- **The migration is one minor release.** A repository that still has `.repo/repository.toml` keeps passing: its
  `kind` selects the profile, and its `[layout]`, `visibility` and `component` are read where
  `.repo/conventions.toml` does not state them. ADOPT-12 reports the file until it is deleted.
- **A waiver of a requirement retired with no replacement is ignored.** It suppresses nothing, and ADOPT-04 reports
  it only when the tombstone names a replacement to move it to, so upgrading past a retirement never fails a build.

The term **desired state** is proposed, in the governance words, for what such a repository declares should exist.

This amends the charter ([decision 0000](0000-charter.md)) and [decision 0036](0036-ownership-moves-out-of-company-and-platform.md):
teams and their membership, repository names and identity, custom properties and rulesets are owned by
`musher-dev/.github-private`. It amends [decision 0012](0012-repository-names.md),
[decision 0013](0013-identity-declaration.md) and [decision 0031](0031-the-default-branch-is-protected.md) as above.
The reasoning of 0012 for the name grammar still holds; only where it is checked moves.

## Consequences

### Positive

- One source of truth for identity and protection, checked before it is applied rather than after.
- A repository loses a file and a directory of JSON it had to keep in step by hand.
- What a repository's own pull requests must pass, its validate aggregate and its CODEOWNERS, stays in the repository
  and is still checked here.

### Negative

- A repository can no longer read its own identity from a file. A check that needs the name or owner reads the git
  remote, and is not run when the runner cannot tell.
- The conventions no longer report a non-conforming name or a missing ruleset in a repository that
  `musher-dev/.github-private` does not manage.

### Neutral

- The release that carries this is a minor release in the 0.x series: requirements are retired, the identity
  declaration's schema and its term are removed, and ADOPT-12 is new.
- The GitHub Actions requirements that read a committed ruleset for the required contexts (GHA-15, GHA-16) still read
  one when it is present.

## Enforcement

- `conventions invariants` keeps the retired IDs as tombstones, fails when a retired ID is emitted by a check, and
  holds the new ADOPT-12 to a fixture and a near-miss.
- ADOPT-12 (EC-0001) is a conftest check: `.repo/repository.toml` is reported until it is deleted.
- ADOPT-04's unit tests cover a waiver of a retired requirement with a replacement (reported) and without one (not).
- `musher-dev/.github-private` enforces the identity and protection requirements against its desired state; that is
  `review-only` from here: a reviewer checks that no requirement here restates one of them.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Keep the per-repository copies | Each repository declares its identity and commits its rulesets, and the organization repository syncs from them | rejected: the copies drifted, and a check in the repository runs too late to prevent a bad name or an unprotected tag |
| Keep the checks, reading the organization repository's data | Fetch the desired state in every repository's check | rejected: `check` never reaches the network, and the same requirement would be judged in two places |
| Govern identity and protection where they are created, and retire the copies | This decision | **chosen** |

## References

- [Decision 0013: Identity declaration](0013-identity-declaration.md)
- [Decision 0031: The default branch is protected](0031-the-default-branch-is-protected.md)
- [EC-0001 Conventions declaration](../../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md)
- [Consuming the conventions: upgrading to 0.10.0](../consuming.md#upgrading-to-0100)
- [GitHub: About rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
