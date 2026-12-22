---
title: The developer's environment schema may live at the root
date: 2026-12-22
status: accepted
deciders: ["@justinmerrell"]
---

# 0052 — The developer's environment schema may live at the root

## Context

ENVS-02 allows an environment schema in the product directory and in `.devcontainer/`. The second place holds what a
developer's tasks and tools read, such as the credentials a deploy task signs in with.

Since [decision 0051](0051-dev-containers-are-governed-in-one-repository.md), a repository no longer keeps a dev
container, and it still has those variables. The product's schema is the wrong home: it is what the shipped product
reads, and often an interface other repositories consume. So a repository that retired its container had to keep a
`.devcontainer/` directory for one file that has nothing to do with a container.

## Decision

**We will allow the developer's schema at the root, as `env.schema.yaml`, beside the `.env` it describes.**

- `conventions env-file env.schema.yaml` writes `/.env`, and ENVS-27 asks that git ignores it.
- `.devcontainer/env.schema.yaml` stays allowed, for a repository that keeps a dev container.
- A repository has one of the two. ENVS-02 reports the second.

## Consequences

### Positive

- `.devcontainer/` can go entirely.
- Nothing that passed before is reported, except a repository with a schema in both places.

### Negative

- A schema meant for the product but put at the root now passes ENVS-02. ENVS-01 still reports a service without one.
- ENVS-32 and ENVS-33 compare only `.devcontainer/env.schema.yaml` with the compose files under `.devcontainer/`. A
  repository whose schema and stacks both moved is not compared.

## Alternatives considered

| Alternative | Why not |
| --- | --- |
| Put the variables in the product's schema | It would declare to every consumer that the product reads them |
| A waiver in each repository | At least ten repositories need it, and a waiver expires |
| Keep a one-file `.devcontainer/` | Editors and tools take the directory to mean the repository has a dev container |

## Enforcement

ENVS-02 (conftest) and ENVS-27 (conftest).
