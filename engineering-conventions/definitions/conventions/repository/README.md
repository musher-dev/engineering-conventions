# Repository

These conventions govern a repository as a whole: where it keeps its product, and which hosts under its organization's
domain it may mention. A repository's identity and name are no longer among them: `musher-dev/.github-private` creates
every repository and governs its name, system, component, kind, owner, lifecycle, audience and tier where it creates
it ([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).

The governing rule, in one sentence:

> **Keep the product in one directory named after the repository, declared in `[layout]` in `.repo/conventions.toml`,
> and keep the root for what acts on it.**

## Status

EC-0018 and EC-0049 are **drafts**, owned by this repository, and their requirements are `proposed` at severity
`warning`. EC-0009 and EC-0010 are **retired**: their requirements are tombstones that nothing checks.

## Reading order

| Convention | Requirements | Covers |
| --- | --- | --- |
| [EC-0009 Identity declaration](identity-declaration.md) | REPO-01 – REPO-06 | Retired: the `.repo/repository.toml` file, and where each of its fields went |
| [EC-0010 Repository names](repository-names.md) | REPO-07 – REPO-13 | Retired: the name's grammar, now checked where repositories are created; the registered systems |
| [EC-0018 Repository layout](layout.md) | REPO-14 – REPO-22 | The product directory named after the repository, a root without product content, and Dependabot and the Taskfile naming the same directory |
| [EC-0049 Hostnames](hostnames.md) | REPO-23 – REPO-24 | The hosts under the organization's domain the files may mention, declared as labels in `.repo/conventions.toml` |

The reasoning is recorded in
[decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)
(identity and names, governed where repositories are created) and
[decision 0048](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0048-the-runner-finds-hosts-under-a-declared-domain.md)
(the hostname search).

## Quick reference

| In `.repo/conventions.toml` | Example | Values |
| --- | --- | --- |
| `profile` | `service` | The profile for the repository's kind; omitted, `base-repo` |
| `[layout] product` | `platform-api` | The repository's name, or `""` when it has no product directory |
| `component` | `api` | Optional: what the repository holds within its system; omitted, its name after the system's token |
