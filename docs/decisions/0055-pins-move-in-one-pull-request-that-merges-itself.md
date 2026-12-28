---
title: A repository's pins move in one pull request that merges itself
date: 2026-12-27
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0042"]
---

# 0055 — A repository's pins move in one pull request that merges itself

## Context

[Decision 0042](0042-dependency-currency-is-shown-not-proposed.md) replaced a pull request per upstream release with a
README badge, and left moving the pin to a person. It named the risk: a repository whose badges nobody reads falls
behind silently. That happened. Pins fall several majors behind, and a fix reaches its consumers only when someone
remembers it.

0042 rejected two designs. A pull request per release buried the ones that mattered, and a batched one still waited
for someone and let one bad pin block the rest. Both assumed a person merges it.

## Decision

**We will offer a reusable workflow that keeps one pull request per repository, moves every pin it can, and merges
itself once the required checks pass.**

- `reusable-maintain-dependencies.yml` runs the repository's own `deps:sync` for each pin, then `deps:check`, on a
  schedule and on a `dependency-released` dispatch.
- A new major moves by itself only when every file the repository vendors from it is unchanged. Otherwise it waits for
  a person and the pin still moves within its major. A fetched dependency vendors nothing to compare, so its majors
  always wait.
- A pin that fails is put back and the others move. An entry's `held` field, a reason, keeps a pin where it is.
- The sync runs with read access. A second job, which runs nothing from the repository, holds the write token.
- When nothing is left to move, the workflow closes the pull request an earlier run left open, unless it is a draft.
- The badges stay. So does the person who moves the conventions pin, because that pin changes what the checks ask for.

## Consequences

### Positive

- A producer's fix reaches a consumer without anyone remembering it, and there is never more than one pull request.
- A major that changes nothing a repository reads costs nobody any time.

### Negative

- A release is taken because the checks pass, not because someone read it. A repository with weak tests takes a bad
  release quietly.
- A new major can change behaviour that no vendored file describes. The consumer's own tests are what catches that.
- A pin that syncs but breaks a later check blocks the pull request until someone sets `held`.

### Neutral

- A repository can keep moving its pins by hand. Nothing reports it.

## Enforcement

`dependencies.schema.json` validates `held`, and `tests/test_maintain_dependencies.py` holds the workflow to the rules
above. That two repositories that pin each other do not both release on a new pin is `review-only`: a reviewer looks
for a `fix(deps)` title in the caller.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Badges, and a person moves the pin | Decision 0042 as it was | rejected: pins fall behind |
| Every new major waits for a person | Only minors and patches move | rejected: a producer whose majors rarely touch what a consumer reads would still be followed by hand |
| Every new major moves | The checks alone decide | rejected: a changed interface deserves a reader |
| One pull request that merges itself, and unchanged majors move | This decision | **chosen** |

## References

- [EC-0033 Keeping dependencies current](../../engineering-conventions/definitions/conventions/dependencies/keeping-dependencies-current.md)
- [Decision 0054: A release pull request merges itself](0054-a-release-pull-request-merges-itself.md)
