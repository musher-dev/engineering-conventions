# 0001 — Use one queue for background work

- **Status:** Accepted
- **Date:** 2026-01-15
- **Supersedes:** 0000 §2, where background work is recorded

## Context

Background work runs in three places.

## Decision

We run it from one queue.

## Consequences

One place to watch, and one place to fail.

## Enforcement

review-only: a reviewer rejects a second queue.
