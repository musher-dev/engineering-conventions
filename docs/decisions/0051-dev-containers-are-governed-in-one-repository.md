---
title: Dev containers are governed in the one repository that keeps one
date: 2026-12-22
status: accepted
deciders: ["@justinmerrell"]
supersedes: ["0020"]
---

# 0051 — Dev containers are governed in the one repository that keeps one

## Context

[Decision 0020](0020-dev-container-files-get-their-own-family.md) gave dev container files a family of their own, DEVC,
because every repository kept a dev container. The organization now works in one,
`musher-dev/development-container`, and the other repositories delete theirs as they are retired. Sixteen
requirements about `devcontainer.json`, with a vendored schema and about forty fixtures, now govern one file in one
repository, and each change to them needs a release here before it reaches that file.

The stack requirements in the same family have the opposite problem. Stacks still live in many repositories, but the
checks read only compose files under `.devcontainer/`. `platform-console` and `platform-backstage` moved theirs to
`docker/`, where IMAGE-05 also allows them, and lost the checks silently.

[Decision 0050](0050-identity-and-protection-are-governed-where-created.md) set the pattern for the first problem:
govern a thing where it is made.

## Decision

**We will retire the DEVC family, TOOL-08 and ENVS-15, and check compose files wherever they live.**

- **Configuration.** EC-0027, TOOL-08 and ENVS-15 become tombstones. `musher-dev/development-container` checks its own
  configuration, and did so before this release.
- **Compose files.** DEVC-11, DEVC-12 and DEVC-16 become IMAGE-13, IMAGE-14 and IMAGE-15 in EC-0050, which reads every
  compose file outside test input.
- **Servers.** The `infrastructure` profile excludes IMAGE-14, because a server listens on the network on purpose.
- **Ports.** The reserved range (DEVC-13, DEVC-21) and the comparison with `forwardPorts` (DEVC-19, DEVC-20) go. Every
  stack now shares one container, so two repositories that keep to one range of 29 ports collide in it.

## Consequences

### Positive

- A repository is checked only for files it keeps, and a stack keeps its checks when it moves.
- The specification's schema and the lockfile parsing leave the bundle.

### Negative

- A repository that has not yet deleted its dev container is no longer checked for it.
- A product's compose file that publishes on every interface gains a warning. The repositories that hold one bind the
  port to `127.0.0.1`, or waive IMAGE-14 with a reason.

### Neutral

- The runner still reads `devcontainer.json`, whose editor settings can name a configuration in `.config/` (CONF-04,
  CONF-09).
- `.devcontainer/env.schema.yaml` keeps its rules (ENVS-02, ENVS-32 to ENVS-34) while stacks still read it.
- No requirement reports a repository for still having a dev container. With `--fail-on warning` it would hold back
  every other upgrade until the removal was done.

## Enforcement

IMAGE-13, IMAGE-14 and IMAGE-15. `conventions invariants` keeps the retired IDs.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| Keep the family | No change | rejected: it governs one repository from another, and misses the stacks that moved |
| Retire the whole family | Simplest | rejected: the stack rules still matter, and in more places |
| Retire the configuration rules and move the stack rules | Each rule sits with what it governs | **chosen** |

## References

- [EC-0050 Compose files](../../engineering-conventions/definitions/conventions/container-images/compose-files.md)
