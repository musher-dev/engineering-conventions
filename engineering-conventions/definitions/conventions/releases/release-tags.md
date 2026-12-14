---
id: EC-0025
title: Release tags
summary: >-
  Published releases are immutable. Release tags are protected by the
  organization rulesets musher-dev/.github-private applies, which block
  creating, moving and deleting them and let only the release App bypass
  them; REL-12 and REL-13, which asked for a committed tag ruleset, are
  retired.
status: draft
topic: releases
applies_to:
  paths:
    - .github/release-please/config.json
created: 2026-09-29
owners:
  - "@justinmerrell"
authority: self
migration: authoritative
references:
  - title: "GitHub Docs: About rulesets"
    url: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets
  - title: "GitHub Docs: Creating rulesets for a repository (fnmatch syntax)"
    url: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository
  - title: "GitHub Docs: Immutable releases"
    url: https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/immutable-releases
requirements:
  - id: REL-12
    title: An active tag ruleset covers every release tag
    status: retired
    severity: warning
    since: 0.6.2
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.releases.tags
  - id: REL-13
    title: The ruleset blocks creating, moving and deleting a release tag, and only an App may bypass it
    status: retired
    severity: warning
    since: 0.6.2
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.releases.tags
  - id: REL-14
    title: Published releases are immutable
    status: proposed
    severity: warning
    since: 0.6.2
    validation:
      engine: review
---

# Release tags

A consumer pins a tag and verifies what it downloads. Both are worth something only if the tag cannot move and the
bytes cannot change: a tag someone re-pointed, or an asset someone replaced, turns every verification made before it
into a false statement. These requirements make a release tag something only the release process creates, and a
published release something nobody changes.

## Scope

This convention governs a repository that has a release-please config ([EC-0024](release-configuration.md)), and its
immutable-releases setting. Its release tags are protected by the `release-tags` organization ruleset that
`musher-dev/.github-private` applies to every repository that releases, which blocks creating, updating, deleting and
force-pushing a release tag and lets only the release App bypass it
([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).
A repository commits no tag ruleset of its own.

## Status and authority

This convention is a **draft** owned by this repository (`authority: self`), and REL-14 is `proposed` at severity
`warning`. REL-12 and REL-13 are retired.
[Decision 0017](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0017-releases-from-drafts.md)
records the choices.

## Requirements

### REL-12

**An active tag ruleset covers every release tag.**

Retired in 0.10.0 with nothing to replace it here: the organization's `release-tags` ruleset covers every release
tag, and a repository deletes its `.github/rulesets/*.json`.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.2

### REL-13

**The ruleset blocks creating, moving and deleting a release tag, and only an App may bypass it.**

Retired in 0.10.0 with nothing to replace it here: the organization's `release-tags` ruleset holds those rules, and
only the release App bypasses it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.2

### REL-14

**Published releases are immutable.**

GitHub's immutable releases lock a release when it is published: its tag cannot move, its assets cannot be added,
replaced or deleted, and GitHub attests the release. A consumer who verified a release once can trust it later. Turn
it on for the organization, or for the repository, before the first release made with a draft
([REL-07](release-configuration.md#rel-07)). The setting is in no file, so the release workflow proves it: after
publishing, it reads the release back and fails unless `immutable` is `true`. A reviewer looks for that step.

**Correct:**

```yaml
- name: Check the published release is immutable
  env:
    GH_TOKEN: ${{ steps.app_token.outputs.token }}
  run: |
    immutable="$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$TAG" --jq .immutable)"
    [[ "$immutable" == "true" ]] || { echo "::error::release $TAG is not immutable"; exit 1; }
```

**Incorrect:** a release workflow that publishes and stops there, in a repository where the setting is off.

Checked by: review · Severity: warning · Since: 0.6.2

## References

- [GitHub Docs: About rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
- [GitHub Docs: Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository)
- [GitHub Docs: Immutable releases](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/immutable-releases)
- [EC-0024 Release configuration](release-configuration.md)
- [EC-0026 Release workflows](release-workflows.md)
