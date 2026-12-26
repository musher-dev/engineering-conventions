---
title: A Dockerfile needs no automatic updater
date: 2026-12-26
status: accepted
deciders: ["@justinmerrell"]
supersedes: []
amends: ["0032"]
---

# 0053 — A Dockerfile needs no automatic updater

## Context

[Decision 0032](0032-every-dependency-ecosystem-has-an-updater.md) asked for a Dependabot `docker` update, or Renovate,
for every directory that holds a Dockerfile (DEPS-12). The check counts every Dockerfile outside test input, so it also
reports one a repository copied from another repository's release. An updater there is wrong: its pull request edits a
copy that has to match the release, while the original has an updater of its own.

## Decision

**DEPS-12 is retired, and nothing replaces it.** Whether a repository has an updater for its base images is its own
choice. DEPS-11 and DEPS-13 still ask for one for actions and for the product's manifest, and a `docker` update that
exists is still held to DEPS-17 and DEPS-18.

## Consequences

### Positive

- A Dockerfile copied from a release needs no waiver.

### Negative

- Nothing reports a base image that no updater watches, so it can fall behind unseen.

### Neutral

- The `docker` updates repositories already have keep working.

## Enforcement

- None. DEPS-12 stays in [EC-0042](../../engineering-conventions/definitions/conventions/dependencies/automated-updates.md)
  as a retired requirement, and its ID is never reused.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| A waiver in each repository | Keep DEPS-12 and waive the copied directories | rejected: a waiver per copy |
| Skip vendored directories | Keep DEPS-12 for Dockerfiles a repository wrote | rejected: the rule is removed instead |
| Retire DEPS-12 | This decision | **chosen** |
