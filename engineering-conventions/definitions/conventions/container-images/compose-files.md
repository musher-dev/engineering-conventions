---
id: EC-0050
title: Compose files
summary: >-
  A compose file runs images that move only with a commit, publishes its
  ports on the loopback address unless it runs on a server, and, when a
  service labels the capability it provides, runs a version every
  environment schema accepts.
status: draft
topic: container-images
applies_to:
  paths:
    - "**/compose*.yaml"
    - "**/compose*.yml"
    - "**/docker-compose*.yaml"
    - "**/docker-compose*.yml"
created: 2026-12-22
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
requirements:
  - id: IMAGE-13
    title: A compose service runs an image with a fixed tag or a digest
    status: proposed
    severity: warning
    since: 0.11.0
    validation:
      engine: conftest
      package: conventions.checks.container_images.compose
  - id: IMAGE-14
    title: A compose file publishes its ports on the loopback address only
    status: proposed
    severity: warning
    since: 0.11.0
    validation:
      engine: conftest
      package: conventions.checks.container_images.compose
  - id: IMAGE-15
    title: A compose service that labels the capability it provides runs a version every environment schema accepts
    status: proposed
    severity: warning
    since: 0.11.0
    validation:
      engine: conftest
      package: conventions.checks.container_images.compose
---

# Compose files

A compose file starts services: a product's own image, or the database and cache it is developed against. It runs on
whatever machine someone types `docker compose up` on, often one shared by several repositories. These requirements
keep what it starts reproducible, and keep it off the network.

## Scope

Every compose file a repository holds, at any depth, named `compose.yaml`, `docker-compose.yaml`, or either with a
variant such as `compose.override.yaml`, except test input under a `tests/` or `fixtures/` directory. Where the file
lives is IMAGE-05's. A value written with a variable is left alone: the environment decides it.

The `infrastructure` profile leaves out IMAGE-14, because its compose files run on servers that other machines must
reach. IMAGE-15 also reads the `requires` of every environment schema the repository holds
([EC-0020](../environment/env-schema.md#runtime-requirements)).

## Status and authority

This convention is a **draft** owned by this repository (`authority: self`), and every requirement is `proposed` at
severity `warning`. It replaces DEVC-11, DEVC-12 and DEVC-16, which read only the compose files under
`.devcontainer/` ([decision 0051](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0051-dev-containers-are-governed-in-one-repository.md)).

## Requirements

### IMAGE-13

**A compose service runs an image with a fixed tag or a digest.**

A service image without a tag, or tagged `latest`, `main` or another moving name, is a different database or
collector on each machine that pulls it, and what worked yesterday fails today with no change to review. A digest
fixes any tag, including a moving one. A service with a `build` is not judged: its `image` names what is built here.

**Correct:**

```yaml
services:
  postgres:
    image: pgvector/pgvector:0.8.5-pg17
```

**Incorrect:**

```yaml
services:
  postgres:
    image: pgvector/pgvector:latest
```

Checked by: conftest · Severity: warning · Since: 0.11.0

### IMAGE-14

**A compose file publishes its ports on the loopback address only.**

Compose publishes a port on every network interface unless it names an address. A development database with its
default password, published on `0.0.0.0`, is open to everyone on the same café or office network. Binding to
`127.0.0.1` keeps it reachable from the machine, and nowhere else. A port with only a container side (`"5432"`) is
published on a random host port on every interface, and is reported too. A repository outside the `infrastructure`
profile whose compose file does run on a server waives this for that file.

**Correct:**

```yaml
ports:
  - "127.0.0.1:15432:5432"
```

**Incorrect:**

```yaml
ports:
  - "15432:5432"
```

Checked by: conftest · Severity: warning · Since: 0.11.0

### IMAGE-15

**A compose service that labels the capability it provides runs a version every environment schema accepts.**

A product's environment schema declares the range of versions its code works with for each runtime it needs
([EC-0020](../environment/env-schema.md#runtime-requirements)). A stack that runs an older engine than that range
lets code pass locally that fails in every environment, or fails locally for a reason nobody can see. A compose
service says what it provides with two labels: `dev.musher.capability`, a registered runtime capability, and
`dev.musher.capability-version`, the version of the engine its image runs. The check compares that version with the
range of every `requires` entry with the same capability, in every environment schema the repository holds, and
reports a version outside a range, or one that is not dot-separated integers. Labels may be written as a map or a
list. A service without the labels is not compared: adding them is how a stack opts in. The version label repeats
the image's tag, so the two move in the same commit.

**Correct:**

```yaml
# docker/compose.valkey.yaml; platform-api/env.schema.yaml requires valkey ">=9, <10"
services:
  valkey:
    image: valkey/valkey:9.0.1
    labels:
      dev.musher.capability: valkey
      dev.musher.capability-version: "9.0.1"
```

**Incorrect:**

```yaml
services:
  valkey:
    image: valkey/valkey:8.1.3
    labels:
      - dev.musher.capability=valkey
      - dev.musher.capability-version=8.1.3   # outside >=9, <10
```

Checked by: conftest · Severity: warning · Since: 0.11.0
