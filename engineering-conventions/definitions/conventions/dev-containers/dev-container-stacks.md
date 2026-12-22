---
id: EC-0028
title: Dev container stacks
summary: >-
  Retired in 0.11.0. What keeps a compose stack reproducible and off the
  network applies wherever the compose file lives, and moved to EC-0050. The
  reserved port range and the comparison with forwardPorts are gone.
status: retired
topic: dev-containers
applies_to:
  paths:
    - .devcontainer/**/compose.yaml
    - .devcontainer/**/compose.yml
    - .devcontainer/**/docker-compose.yaml
    - .devcontainer/**/docker-compose.yml
    - .devcontainer/devcontainer.json
    - .devcontainer/*/devcontainer.json
created: 2026-09-29
owners:
  - "@justinmerrell"
authority: self
migration: authoritative
references:
  - title: "Compose file reference: ports"
    url: https://docs.docker.com/reference/compose-file/services/#ports
  - title: "Compose file reference: labels"
    url: https://docs.docker.com/reference/compose-file/services/#labels
  - title: "Compose file reference: image"
    url: https://docs.docker.com/reference/compose-file/services/#image
  - title: "Dev Container metadata reference: forwardPorts and portsAttributes"
    url: https://containers.dev/implementors/json_reference/
requirements:
  - id: DEVC-11
    title: A dev container stack's service runs an image with a fixed tag or a digest
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: [IMAGE-13]
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
  - id: DEVC-12
    title: A dev container stack publishes its ports on the loopback address only
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: [IMAGE-14]
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
  - id: DEVC-13
    title: A dev container stack publishes its host ports from the reserved range 15432-15460
    status: retired
    severity: warning
    since: 0.6.3
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
    aliases: ["development-container:PORT-05a"]
  - id: DEVC-16
    title: A dev container stack that labels the capability it provides runs a version every environment schema accepts
    status: retired
    severity: warning
    since: 0.7.1
    replaced_by: [IMAGE-15]
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
  - id: DEVC-19
    title: A dev container configuration's forwardPorts and portsAttributes name the same ports
    status: retired
    severity: warning
    since: 0.9.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
    aliases: ["development-container:PORT-01"]
  - id: DEVC-20
    title: A dev container forwards every host port its stacks publish
    status: retired
    severity: warning
    since: 0.9.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
    aliases: ["development-container:PORT-02"]
  - id: DEVC-21
    title: A dev container forwards a stack's ports from the reserved range 15432-15460 only
    status: retired
    severity: warning
    since: 0.9.1
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.dev_containers.stacks
    aliases: ["development-container:PORT-05b"]
---

# Dev container stacks

**Retired in 0.11.0.** Every requirement below is a tombstone: its ID stays so that a waiver or a diagnostic that
names it still resolves, and nothing checks it.

These requirements read compose files under `.devcontainer/` only, so a repository that moved its stacks to `docker/`
lost them without a word. Three moved to [EC-0050](../container-images/compose-files.md), which reads every compose
file: a fixed image, ports on the loopback address, and a labelled capability's version
([decision 0051](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0051-dev-containers-are-governed-in-one-repository.md)).

## Requirements

### DEVC-11

**A dev container stack's service runs an image with a fixed tag or a digest.**

Retired in 0.11.0 for [IMAGE-13](../container-images/compose-files.md#image-13), which reads every compose file.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-12

**A dev container stack publishes its ports on the loopback address only.**

Retired in 0.11.0 for [IMAGE-14](../container-images/compose-files.md#image-14), which reads every compose file.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3

### DEVC-13

**A dev container stack publishes its host ports from the reserved range 15432-15460.**

Retired in 0.11.0 with nothing to replace it here: two repositories that both publish from one small range collide in
the container they now share, so the range keeps nothing apart.

Checked by: nothing (retired) · Severity: warning · Since: 0.6.3 · Formerly: development-container PORT-05 (in part)

### DEVC-16

**A dev container stack that labels the capability it provides runs a version every environment schema accepts.**

Retired in 0.11.0 for [IMAGE-15](../container-images/compose-files.md#image-15), which reads every compose file.

Checked by: nothing (retired) · Severity: warning · Since: 0.7.1

### DEVC-19

**A dev container configuration's forwardPorts and portsAttributes name the same ports.**

Retired in 0.11.0 with nothing to replace it here: `musher-dev/development-container` holds the organization's one dev
container, and checks it.

Checked by: nothing (retired) · Severity: warning · Since: 0.9.1 · Formerly: development-container PORT-01

### DEVC-20

**A dev container forwards every host port its stacks publish.**

Retired in 0.11.0 with nothing to replace it here: stacks run beside the organization's one dev container, which
forwards ports for all of them.

Checked by: nothing (retired) · Severity: warning · Since: 0.9.1 · Formerly: development-container PORT-02

### DEVC-21

**A dev container forwards a stack's ports from the reserved range 15432-15460 only.**

Retired in 0.11.0 with nothing to replace it here: stacks run beside the organization's one dev container, which
forwards ports for all of them.

Checked by: nothing (retired) · Severity: warning · Since: 0.9.1 · Formerly: development-container PORT-05 (in part)
