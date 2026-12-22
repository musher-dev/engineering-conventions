---
id: EC-0027
title: Dev container configuration
summary: >-
  Retired in 0.11.0. The organization keeps one dev container, in
  musher-dev/development-container, which checks its own configuration: the
  lockfile, the image, the user, the lifecycle scripts, secrets, volumes and
  the specification's schema.
status: retired
topic: dev-containers
applies_to:
  paths:
    - .devcontainer.json
    - .devcontainer-lock.json
    - .devcontainer/**/devcontainer.json
    - .devcontainer/**/devcontainer-lock.json
    - .devcontainer/**/Dockerfile
    - .github/dependabot.yml
    - .github/workflows/*.yml
    - .repo/conventions.toml
created: 2026-09-29
owners:
  - "@justinmerrell"
authority:
  repo: musher-dev/development-container
  ref: .repo/README.md
migration: proposed
references:
  - title: "Dev Container specification: devcontainer.json reference"
    url: https://containers.dev/implementors/json_reference/
  - title: "Dev Container specification: devContainer.base.schema.json"
    url: https://github.com/devcontainers/spec/blob/main/schemas/devContainer.base.schema.json
  - title: "Dev Container specification: Lockfile"
    url: https://github.com/devcontainers/spec/blob/main/docs/specs/devcontainer-lockfile.md
  - title: "Dev Container specification: Prebuilding images"
    url: https://containers.dev/guide/prebuild
  - title: "GitHub Docs: Dependabot's devcontainers ecosystem"
    url: https://docs.github.com/en/code-security/dependabot/ecosystems-supported-by-dependabot/supported-ecosystems-and-repositories
  - title: "Renovate: devcontainer manager"
    url: https://docs.renovatebot.com/modules/manager/devcontainer/
requirements:
  - id: DEVC-01
    title: A dev container's configuration lives at .devcontainer/devcontainer.json or .devcontainer/<name>/devcontainer.json
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-02
    title: A dev container that uses Features commits its lockfile beside its configuration
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-03
    title: The lockfile records exactly the Features the configuration uses
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-04
    title: A dev container's base image names a fixed tag or a digest
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-05
    title: A dev container sets remoteUser, and neither remoteUser nor containerUser is root
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-06
    title: Every script a lifecycle command runs is a file the repository holds
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-07
    title: A dev container commits no value for a variable an environment schema marks secret
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-08
    title: A named volume a dev container mounts is musher-${devcontainerId}-<purpose>
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-09
    title: Dependabot's devcontainers ecosystem or Renovate keeps a dev container's image and Features current
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-10
    title: A workflow builds the dev container, with --frozen-lockfile when it has a lockfile
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-14
    title: A dev container does not give its container a fixed name
    status: retired
    severity: warning
    since: 0.7.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-15
    title: A volume mounted under /home belongs to remoteUser
    status: retired
    severity: warning
    since: 0.7.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.configuration
  - id: DEVC-17
    title: devcontainer.json is valid against the Dev Container specification's schema
    status: retired
    severity: warning
    since: 0.7.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.specification
  - id: DEVC-18
    title: Every variable in devcontainer.json is one the specification defines, used where it resolves
    status: retired
    severity: warning
    since: 0.7.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.specification
  - id: DEVC-22
    title: A mount into the workspace lands inside a declared product directory
    status: retired
    severity: warning
    since: 0.9.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.workspace
    aliases: ["development-container:LAYOUT-07a"]
  - id: DEVC-23
    title: rust-analyzer.linkedProjects lists the Cargo.toml of each product directory that has one
    status: retired
    severity: warning
    since: 0.9.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.workspace
    aliases: ["development-container:LAYOUT-07b"]
---

# Dev container configuration

**Retired in 0.11.0.** Every requirement below is a tombstone: its ID stays so that a waiver or a diagnostic that
names it still resolves, and nothing checks it.

These requirements held every repository's `devcontainer.json` to one bar, when every repository kept one. The
organization now works in one dev container, `musher-dev/development-container`, and each other repository deletes its
own. Rules about one file belong beside it, so that repository checks them
([decision 0051](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0051-dev-containers-are-governed-in-one-repository.md)).

## Requirements

### DEVC-01

**A dev container's configuration lives at `.devcontainer/devcontainer.json` or `.devcontainer/<name>/devcontainer.json`.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-02

**A dev container that uses Features commits its lockfile beside its configuration.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-03

**The lockfile records exactly the Features the configuration uses.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-04

**A dev container's base image names a fixed tag or a digest.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-05

**A dev container sets remoteUser, and neither remoteUser nor containerUser is root.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-06

**Every script a lifecycle command runs is a file the repository holds.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-07

**A dev container commits no value for a variable an environment schema marks secret.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-08

**A named volume a dev container mounts is `musher-${devcontainerId}-<purpose>`.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-09

**Dependabot's devcontainers ecosystem or Renovate keeps a dev container's image and Features current.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-10

**A workflow builds the dev container, with --frozen-lockfile when it has a lockfile.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-14

**A dev container does not give its container a fixed name.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.7.0

### DEVC-15

**A volume mounted under /home belongs to remoteUser.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.7.0

### DEVC-17

**`devcontainer.json` is valid against the Dev Container specification's schema.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.7.1

### DEVC-18

**Every variable in `devcontainer.json` is one the specification defines, used where it resolves.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.7.1

### DEVC-22

**A mount into the workspace lands inside a declared product directory.**

Retired in 0.11.0 with nothing to replace it here: the organization's one dev container has no product to mount into.

Checked by: nothing (retired) · Severity: warning · Since: 0.9.1 · Formerly: development-container LAYOUT-07 (in part)

### DEVC-23

**rust-analyzer.linkedProjects lists the Cargo.toml of each product directory that has one.**

Retired in 0.11.0 with nothing to replace it here: the organization's one dev container has no product to link.

Checked by: nothing (retired) · Severity: warning · Since: 0.9.1 · Formerly: development-container LAYOUT-07 (in part)
