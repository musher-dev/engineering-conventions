---
id: EC-0010
title: Repository names
summary: >-
  Retired in 0.10.0. A repository's name is governed where the repository is
  created, in musher-dev/.github-private, which checks the
  <system>-<component> grammar, the registered systems, the banned tokens,
  the length and the kept names against its desired state before any name
  is applied.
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
  - title: "GitHub: Renaming a repository"
    url: https://docs.github.com/en/repositories/creating-and-managing-repositories/renaming-a-repository
requirements:
  - id: REPO-07
    title: The declared name is the repository's actual name
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.names
  - id: REPO-08
    title: A repository name is a system and a component in lowercase kebab-case, at most 63 characters
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.names
  - id: REPO-09
    title: A repository name starts with a registered system
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.names
  - id: REPO-10
    title: A repository name holds no banned token and no version
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.names
  - id: REPO-11
    title: A repository name is at most 40 characters
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.repository.names
  - id: REPO-12
    title: The component names what the repository holds
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: review
  - id: REPO-13
    title: A rename changes everything that names the repository in one change, and the old name is never reused
    status: retired
    severity: warning
    since: 0.5.0
    replaced_by: []
    validation:
      engine: review
---

# Repository names

**Retired in 0.10.0.** Every requirement below is a tombstone: its ID stays so that a waiver or a diagnostic that
names it still resolves, and nothing checks it.

This convention named every repository `<system>-<component>`: a registered system, then what the repository holds, in
lowercase kebab-case of at most 40 characters, with no banned token, and checked the declared name against the actual
one. A name is set when a repository is created or renamed, and `musher-dev/.github-private` does both: its desired
state holds every repository's name, system and component, and its own requirements check the grammar, the registered
systems, the banned tokens, the length and the kept names before anything is applied
([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).
Checking a name from inside the repository, after it already exists, could only report what is too late to prevent.

A name that does not yet follow the grammar is recorded there, as a waiver with the rename it is waiting for. The
reasoning behind the grammar is
[decision 0012](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0012-repository-names.md),
and behind the kept names
[decision 0046](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0046-kept-repository-names.md).

## The registered systems

This section is informative. The systems are terms in [`definitions/terminology/global.yml`](../../terminology/global.yml),
tagged `repository.system`, and that file is where their words are defined. Which repository belongs to which system,
and the renames still to come, are organization data in `musher-dev/.github-private`.

| System | Holds |
| --- | --- |
| `platform` | The hosted Musher product: the API and the applications, sites and contracts that serve its users and operators |
| `host` | The software that runs on Musher compute, gateway and storage hosts: the agent, its configuration and the images that carry them |
| `sdk` | The client libraries and command-line tool developers use to reach the platform from their own code and terminals |
| `infra` | The infrastructure-as-code that provisions and governs the estate: the landing zone, the platform's infrastructure and the GitHub organization |
| `observability` | How the estate is observed: the registry of telemetry names and the stack that collects and shows the telemetry |
| `engineering` | How Musher builds software: the conventions, contributor documentation, the development container and engineering tools |
| `brand` | Musher's public presence and visual identity: the website and the design system |
| `catalog` | The curated content the platform offers its users: catalog items, example applications, and the templates behind hosted agents, model engines and computers |

## Requirements

### REPO-07

**The declared name is the repository's actual name.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-08

**A repository name is a system and a component in lowercase kebab-case, at most 63 characters.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-09

**A repository name starts with a registered system.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-10

**A repository name holds no banned token and no version.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-11

**A repository name is at most 40 characters.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-12

**The component names what the repository holds.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0

### REPO-13

**A rename changes everything that names the repository in one change, and the old name is never reused.**

Retired in 0.10.0 with nothing to replace it here: `musher-dev/.github-private` checks repository names where it
creates and renames repositories.

Checked by: nothing (retired) · Severity: warning · Since: 0.5.0
