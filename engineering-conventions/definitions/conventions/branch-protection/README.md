# Branch protection

These conventions governed the rulesets a repository committed under `.github/rulesets/` to protect its default
branch. They are retired: the organization rulesets that `musher-dev/.github-private` applies protect every default
branch ([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).

The governing rule, in one sentence:

> **Commit no ruleset: the organization's rulesets protect the default branch, and a repository keeps only its own
> required checks and CODEOWNERS.**

## Status

The convention is **retired**, and every requirement is a tombstone that nothing checks.

## Who is checked

Nobody: no profile selects a retired requirement.

## Reading order

| Convention | Requirements | Covers |
| --- | --- | --- |
| [EC-0041 Default-branch protection](default-branch-protection.md) | BRANCH-01 – BRANCH-04 | Retired: the ruleset a repository once committed, and where its rules went |
