# OpenTofu

These conventions govern a repository's OpenTofu roots: for now, the key (`s3` backend) or prefix (`gcs` backend)
each root keeps its state under in the bucket it shares with other roots.

The governing rule, in one sentence:

> **A root's state key or prefix names its repository and its root, under `tfstate/`, and once used it is migrated,
> never edited.**

## Status

The convention is a **draft**, owned by this repository, and its requirement is `proposed` at severity `warning`. It
extends `musher-dev/foundation-bootstrap`'s state-key rule with the repository's name; the way a key or prefix moves is
each repository's own migration runbook.

## Who is checked

The `infrastructure` profile selects the family, so a repository whose identity declaration says
`kind = "infrastructure"`, or whose conventions declaration names that profile, is checked. Only a repository whose
Taskfiles state a state key or prefix has anything to find.

## Reading order

| Convention | Requirements | Covers |
| --- | --- | --- |
| [EC-0029 OpenTofu state keys](state-keys.md) | TOFU-01 | The form of a root's state key or prefix, where it is stated, and how a frozen one is waived until it is migrated |

## Quick reference

| Root | `s3` key (`*_STATE_KEY`) | `gcs` prefix (`*_STATE_PREFIX`) |
| --- | --- | --- |
| `terraform/<root>/` | `tfstate/<repository>/<root>/terraform.tfstate` | `tfstate/<repository>/<root>` |
| `terraform/<root>/`, split by environment | `tfstate/<repository>/<root>/<env>/terraform.tfstate` | `tfstate/<repository>/<root>/<env>` |
| A key or prefix already in use in another form | Unchanged until migrated; a waiver on TOFU-01 meanwhile | The same |
