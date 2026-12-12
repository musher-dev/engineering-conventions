---
id: EC-0049
title: Hostnames
summary: >-
  A repository that declares its organization's domain in [[hostnames]] in
  .repo/conventions.toml lists every host under it its files may mention, as
  labels without the domain, so a find-and-replace cannot rewrite the list
  with the code. Any other host under the domain in a text file is reported,
  with the declared host nearest to it, and so is a declared host no file
  mentions.
status: draft
topic: repository
applies_to:
  paths:
    - .repo/conventions.toml
created: 2026-12-12
owners:
  - "@justinmerrell"
authority: self
migration: authoritative
references:
  - title: "RFC 1035: Domain names, implementation and specification"
    url: https://www.rfc-editor.org/rfc/rfc1035
  - title: "RFC 4592: The role of wildcards in the Domain Name System"
    url: https://www.rfc-editor.org/rfc/rfc4592
  - title: "git grep"
    url: https://git-scm.com/docs/git-grep
requirements:
  - id: REPO-23
    title: Every host a file mentions under a declared domain is a declared host
    status: proposed
    severity: warning
    since: 0.9.11
    validation:
      engine: conftest
      package: conventions.checks.repository.hostnames
  - id: REPO-24
    title: Every declared host is mentioned by a file
    status: proposed
    severity: warning
    since: 0.9.11
    validation:
      engine: conftest
      package: conventions.checks.repository.hostnames
---

# Hostnames

A hostname is a string nothing type-checks. Code, configuration, tests, documentation and vendored API descriptions
all spell it out, and a mistyped one fails only when something tries to reach it, often in production, often for a
user. These requirements let a repository say which hosts under its organization's domain are real, and report every
other one in a text file before it merges.

The failure they exist for is a find-and-replace that goes too far. Moving an analytics host from `e.<domain>` to
`v.<domain>` with an unanchored replace also turns every `console.<domain>` into `consolv.<domain>`: in source,
environment schemas, tests, a vendored OpenAPI document and published copy, in every repository the replace ran in.
The tests pass, because the replace rewrote them too. Nothing knew that `consolv` is not a host; one reader of one diff
noticed.

## Scope

This convention covers every text file a repository holds, tracked or untracked but not ignored, vendored and
generated files included, under each domain its conventions declaration lists. The runner searches the files with
`git grep`, which skips binary files
([decision 0048](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0048-the-runner-finds-hosts-under-a-declared-domain.md)).
The fixture directories under `[paths] fixtures` are not searched, as no check reads them, and neither is the
declaration itself.

A repository that declares no `[[hostnames]]` is not checked, and a domain it does not declare is not searched: which
domain is the organization's is the repository's to say, not this release's.

## Status and authority

This convention is a **draft** owned by this repository (`authority: self`). Its requirements are `proposed` at
severity `warning`, so a repository sees their findings first, and only once it declares a domain
([decision 0005](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0005-status-severity-and-versioning.md)).

## Declaring the hosts

One `[[hostnames]]` table per domain, in the conventions declaration ([EC-0001](../adoption/conventions-declaration.md)):

```toml
# .repo/conventions.toml

# The hosts under example.dev this repository's files may mention, as labels
# without the domain, so a find-and-replace on a hostname cannot rewrite them.
[[hostnames]]
domain = "example.dev"
hosts = ["api", "api.staging", "auth", "console", "docs", "*.apps"]
```

| Field | Meaning |
| --- | --- |
| `domain` | The domain, in lower case. Its own name, with no host before it, is never reported, and neither is an email address at it. |
| `hosts` | Every host under the domain the files may mention, as its labels without the domain: `console` for `console.example.dev`, `api.staging` for `api.staging.example.dev`. `*.apps` stands for any one label under `apps.example.dev`, as a DNS wildcard does. `*` declares a placeholder directly under the domain, such as `$APP.example.dev`, and covers no real host. Empty when the files may mention no host under the domain. |

**The hosts are labels, not hostnames, on purpose.** The replace that corrupts a host matches the host as it is
written, with its domain: `e.example.dev`. A list of full names would hold `console.example.dev`, the replace would
rewrite it to `consolv.example.dev` with everything else, and the check would agree with the code it was meant to
judge. `console` alone does not contain `e.example.dev`, so the same replace leaves the list as it was, and the check
then sees the code disagree with it.

### How a host is read

A mention is a host under the domain, followed by anything but another host character: `consolv.example.dev` in
`https://consolv.example.dev/login`, in `"consolv.example.dev"` or at the end of a sentence. The check reads it the
way a person would:

- **Case does not matter.** `Console.Example.DEV` is `console`.
- **The domain ends the name.** In `console.example.dev.example.com` and `console.example.devops` the domain is part of
  a longer name, so neither is a host under it.
- **Emphasis is not part of the host.** In `_consolv.example.dev_` the host is `consolv`.
- **An escape is not part of the host.** In `redirect_uri=https%3A%2F%2Fauth.example.dev`, the host is `auth`, not
  `2fauth`; `\u002F`, `\x2F`, `\n`, `\r`, `\t` and `\b` before a host are read the same way. A percent sign is
  an escape only when its two hex digits encode a separator and a label follows: `%deploy.example.dev` names
  `deploy`.
- **A placeholder is a wildcard.** `*.apps.example.dev`, `{name}.apps.example.dev`, `<name>.apps.example.dev`,
  `%s.apps.example.dev`, `$APP.apps.example.dev` and `${APP}.apps.example.dev` each stand for one label under `apps`,
  read as `*.apps`. `*.apps` declares them, and so does any host declared one label under `apps`: a repository that
  lists `api.staging` and `console.staging` may mention `*.staging.example.dev` without declaring `*.staging`, which
  would let `consolv.staging` through.
- **A placeholder replaces only itself.** Text fused to a placeholder stays in view: `{name}-preview.apps.example.dev`
  is `*-preview.apps`, which `*.apps` declares, and `$APP-consolv.example.dev`, `%d-consolv.example.dev` and
  `-consolv.example.dev` are `*-consolv`, reported with `console` as the nearest host.
- **Directly under the domain, a placeholder is declared only by its own entry.** `$APP.example.dev` and
  `%s.example.dev` are `*`, which only `*` in `hosts` declares, and `*` covers no real host, so `consolv` is still
  reported. A variable is read as one, so `$consolv.example.dev` is `*` too: declare `*` only if the files name a
  host by a variable directly under the domain.
- **An address is not a host.** `team@example.dev` is at the domain itself. An address at a host under the domain,
  `team@mail.example.dev`, names the host `mail`, which is declared like any other.

### Not handled

The check reads what one search finds, so some mentions escape it:

- **An escaped or encoded dot.** `consolv\.example\.dev` in a regular expression or a server configuration, and
  `consolv%2Eexample%2Edev` in a URL-encoded value, are not read as hosts.
- **A split string.** A host built from parts, `"https://" + name + ".example.dev"`, or wrapped across lines, is read
  only as far as its last part.
- **A submodule.** Its files belong to another repository, which declares its own hosts.
- **A declared wildcard waives the check under its zone.** With `*.apps` declared, `consolv.apps.example.dev` passes,
  and so does `-consolv.apps.example.dev`, which reads as `*-consolv.apps`. Declare a wildcard only for a zone whose
  hosts are made at run time, and list the fixed hosts under it one by one.
- **A placeholder in braces directly under the domain.** `{name}.example.dev` and `${NAME}.example.dev` name no host
  before the domain, so the search does not find them, and they need no entry.
- **A very long name.** The search reads at most eight labels before the domain, so a longer name is read as a
  placeholder for the labels before its last eight, and a label over 63 characters, which DNS does not allow, is not
  read at all. The bound keeps the search fast on minified and generated files.

## Requirements

### REPO-23

**Every host a file mentions under a declared domain is a declared host.**

A host under the domain that `hosts` does not list is either new or wrong, and the check cannot tell which. A new host
costs one line in the declaration, reviewed with the change that first mentions it; a wrong one, like `consolv`, is
caught in the pull request that introduced it, in every file it reached. The finding names each line that mentions the
host, and the declared host most like it, by the share of two-letter pieces the two names have in common, so a typo
points at what was meant.

**Correct:**

```toml
[[hostnames]]
domain = "example.dev"
hosts = ["console", "v"]
```

```ts
export const consoleUrl = "https://console.example.dev";
export const analyticsHost = "https://v.example.dev";
```

**Incorrect:**

```ts
// line 1 mentions consolv.example.dev, which [[hostnames]] does not declare:
// if it is a typo of console.example.dev, correct it
export const consoleUrl = "https://consolv.example.dev";
export const analyticsHost = "https://v.example.dev";
```

A host that is real and should be mentioned goes in `hosts`. A file that must keep an unknown host for a while, such
as a changelog that records a mistake, takes a waiver scoped to its path.

Checked by: conftest · Severity: warning · Since: 0.9.11

### REPO-24

**Every declared host is mentioned by a file.**

The declaration is only as useful as it is current. A host left in `hosts` after the last file stopped mentioning it
makes the list longer to review and lets that name come back unnoticed, perhaps for a host that no longer exists. A
declared host that no file mentions is reported on the declaration, so the list holds only hosts in use, as a waiver
that matches nothing is reported (ADOPT-06). After a replace like the one above, this is the other half of the
signal: the code stopped mentioning `console`, and the declaration still lists it.

A wildcard is mentioned by any one label under its zone. A host written with its domain, `console.example.dev`, is
reported with the labels to write instead.

**Correct:**

```toml
[[hostnames]]
domain = "example.dev"
hosts = ["console", "docs"] # both mentioned somewhere in the repository
```

**Incorrect:**

```toml
[[hostnames]]
domain = "example.dev"
# legacy is mentioned nowhere any more, and the domain belongs in domain, not
# in each host
hosts = ["console", "docs.example.dev", "legacy"]
```

Checked by: conftest · Severity: warning · Since: 0.9.11

## Adopting

1. Add a `[[hostnames]]` table for the organization's domain to `.repo/conventions.toml`, creating the file if the
   repository has none, with `hosts = []`.
2. Run `conventions check`. Every host the files mention is reported under REPO-23: add each real one to `hosts`, and
   correct the rest.
3. Run it again until REPO-23 and REPO-24 report nothing.

## References

- [EC-0001 Conventions declaration](../adoption/conventions-declaration.md)
- [Decision 0048: The runner finds the hosts under a declared domain in every text file](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0048-the-runner-finds-hosts-under-a-declared-domain.md)
- [RFC 4592: The role of wildcards in the Domain Name System](https://www.rfc-editor.org/rfc/rfc4592)
- [`git grep`](https://git-scm.com/docs/git-grep)
