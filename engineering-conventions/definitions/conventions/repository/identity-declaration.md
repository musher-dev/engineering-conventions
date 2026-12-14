---
id: EC-0009
title: Identity declaration
summary: >-
  Retired in 0.10.0. A repository's identity (its name, system, component,
  kind, owner, lifecycle, audience and tier) is governed where the repository
  is created, in musher-dev/.github-private, and .repo/repository.toml is
  obsolete. The profile a repository's kind selected is now named in
  .repo/conventions.toml.
status: retired
topic: repository
applies_to:
  paths:
    - .repo/repository.toml
created: 2026-09-27
owners:
  - "@justinmerrell"
authority:
  repo: musher-dev/.github-private
  ref: docs/governance/README.md
migration: proposed
references:
  - title: "Backstage: System model"
    url: https://backstage.io/docs/features/software-catalog/system-model/
  - title: "Backstage: Descriptor format of catalog entities"
    url: https://backstage.io/docs/features/software-catalog/descriptor-format/
  - title: "GitHub: Managing custom properties for repositories in your organization"
    url: https://docs.github.com/en/organizations/managing-organization-settings/managing-custom-properties-for-repositories-in-your-organization
requirements:
  - id: REPO-01
    title: A repository declares its identity in .repo/repository.toml
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.identity
  - id: REPO-02
    title: The identity declaration is valid against its schema
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.identity
  - id: REPO-03
    title: The declared system, kind, lifecycle and audience are registered values
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.identity
  - id: REPO-04
    title: The declared name is the system and the component joined by a hyphen
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.identity
  - id: REPO-05
    title: One team owns every repository of a system
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: review
  - id: REPO-06
    title: The identity declaration is the only source of a repository's catalog entry and organization properties
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: review
---

# Identity declaration

**Retired in 0.10.0.** Every requirement below is a tombstone: its ID stays so that a waiver or a diagnostic that
names it still resolves, and nothing checks it.

This convention asked every repository to say what it is in `.repo/repository.toml`: its name, system, component,
kind, owner, lifecycle, audience and tier. Those values are GitHub identity: they become the repository's custom
properties, decide which organization rulesets cover it and who owns it, and are set when the repository is created.
`musher-dev/.github-private` creates and configures every repository, so it holds them as desired state and its own
requirements check them there, before anything is applied
([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).
A copy in each repository could only drift from it.

## What replaced it

| What the declaration said | Where it is now |
| --- | --- |
| `name`, `system`, `component`, `kind`, `owner`, `lifecycle`, `audience`, `tier` | The desired state in `musher-dev/.github-private`, applied as the repository's name and custom properties |
| `kind`, to select the convention profile | `profile` in `.repo/conventions.toml` ([EC-0001](../adoption/conventions-declaration.md)); every kind has a profile of the same name |
| `component`, where a check needs it (ENVS-24) | Optional `component` in `.repo/conventions.toml`; without it, the name after the system's token |
| `audience`, `visibility` | Optional `audience` and `visibility` in `.repo/conventions.toml` |
| `[layout]` | `[layout]` in `.repo/conventions.toml` ([EC-0018](layout.md)) |
| The repository's name and owner, where a check needs them | The runner, from `--repository`, `GITHUB_REPOSITORY` or the origin remote |

A repository that still has the file is reported by [ADOPT-12](../adoption/conventions-declaration.md#adopt-12)
until it is deleted. Until then the checks read the profile from its `kind`, and the layout, visibility and component
from it when `.repo/conventions.toml` does not state them, so the move can be made in one pull request after the
upgrade.

## Requirements

### REPO-01

**A repository declares its identity in `.repo/repository.toml`.**

Retired in 0.10.0 with nothing to replace it here: `.repo/repository.toml` is obsolete, and
[ADOPT-12](../adoption/conventions-declaration.md#adopt-12) asks for it to be deleted.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-02

**The identity declaration is valid against its schema.**

Retired in 0.10.0 with nothing to replace it here. The fields that move to `.repo/conventions.toml` are checked by its
schema ([ADOPT-02](../adoption/conventions-declaration.md#adopt-02)).

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-03

**The declared system, kind, lifecycle and audience are registered values.**

Retired in 0.10.0 with nothing to replace it here. The allowed property values are requirements of
`musher-dev/.github-private`, checked against its desired state; an unknown profile is
[ADOPT-07](../adoption/conventions-declaration.md#adopt-07).

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-04

**The declared name is the system and the component joined by a hyphen.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` holds the system, the component and
the name together.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-05

**One team owns every repository of a system.**

Retired in 0.10.0 with nothing to replace it here: ownership is granted in `musher-dev/.github-private`, beside the
teams it creates.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-06

**The identity declaration is the only source of a repository's catalog entry and organization properties.**

Retired in 0.10.0 with nothing to replace it here: the desired state in `musher-dev/.github-private` is that source
now.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0
