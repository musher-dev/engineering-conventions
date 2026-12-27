---
title: A release pull request merges itself once its checks pass, unless someone holds it
date: 2026-12-26
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0017"]
---

# 0054 — A release pull request merges itself once its checks pass, unless someone holds it

## Context

[Decision 0017](0017-releases-from-drafts.md) gives every repository one release pull request and leaves its merge to
a person. That pull request holds the version, the changelog and copies of the version. Every change it releases was
reviewed and tested when it merged, so there is nothing left in it to review, and a merged fix waits until someone
remembers the release.

Some repositories already let theirs merge itself, each with its own copy of the code, and the copies differ in what
stops the merge.

## Decision

**We will let a release pull request merge itself once its required checks pass, through one reusable workflow.**

- `reusable-release-auto-merge.yml` turns auto-merge on for every open release pull request. The job that calls it
  runs in `release.yml`, after release-please.
- The `release-hold` label, or making the pull request a draft, stops it. Adding the label turns auto-merge off at
  once. Removing it lets the next run of `release.yml` turn auto-merge on again.
- An App turns auto-merge on, with the token [GHA-47](../../engineering-conventions/definitions/conventions/github-actions/releases-and-deployments.md#gha-47)
  already asks for. It bypasses no ruleset. A default branch that requires no check is refused.
- A repository whose release changes a live system adds this only when something checks what the release will change
  and holds it when a person should look.

## Consequences

### Positive

- A merged fix is released without anyone remembering it.
- One place defines what holds a release.

### Negative

- A wrong commit type is released before anyone reads the version it chose. A published release is immutable, so the
  next version corrects it.
- Releases are more frequent and smaller, unless someone holds them.

### Neutral

- A repository can keep merging its release pull request by hand. Nothing reports it.

## Enforcement

`review-only`. The workflow itself fails when the default branch requires no check. A reviewer looks for a check of
what the release changes before a repository that deploys adds it.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| A person merges each release | Decision 0017 as it was | rejected: nothing in the pull request is new, and releases wait |
| Release on every merge, with no pull request | The version is cut from `main` directly | rejected: nothing to hold, and no place to read what is pending |
| A `workflow_run` or `pull_request_target` workflow | One caller for turning it on and holding it | rejected: both triggers are easy to misuse, and each repository would need an exception from its workflow audit |
| A job in `release.yml`, and a label that stops it | This decision | **chosen** |

## References

- [Decision 0017: Repositories release with release-please from a draft](0017-releases-from-drafts.md)
- [GitHub Docs: Automatically merging a pull request](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/incorporating-changes-from-a-pull-request/automatically-merging-a-pull-request)
- [GitHub Docs: Triggering a workflow from a workflow](https://docs.github.com/en/actions/concepts/security/github_token)
