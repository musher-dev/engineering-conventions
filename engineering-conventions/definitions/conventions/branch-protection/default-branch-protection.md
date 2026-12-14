---
id: EC-0041
title: Default-branch protection
summary: >-
  Retired in 0.10.0. The default branch of every repository is protected by
  the organization rulesets musher-dev/.github-private applies, so a
  repository commits no ruleset of its own.
status: retired
topic: branch-protection
applies_to:
  paths:
    - .github/rulesets/*.json
    - .github/CODEOWNERS
    - .github/workflows/*.yml
    - .github/workflows/*.yaml
created: 2026-10-03
owners:
  - "@justinmerrell"
authority:
  repo: musher-dev/.github-private
  ref: docs/governance/README.md
migration: proposed
references:
  - title: "GitHub Docs: About rulesets"
    url: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets
  - title: "GitHub Docs: Available rules for rulesets"
    url: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
  - title: "OpenSSF Scorecard: Branch-Protection"
    url: https://github.com/ossf/scorecard/blob/main/docs/checks.md#branch-protection
requirements:
  - id: BRANCH-01
    title: An active branch ruleset committed under .github/rulesets/ covers the default branch
    status: retired
    severity: warning
    since: 0.8.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.branch_protection.rulesets
  - id: BRANCH-02
    title: The default branch's rulesets block deletion and force pushes, and require a pull request and status checks
    status: retired
    severity: warning
    since: 0.8.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.branch_protection.rulesets
  - id: BRANCH-03
    title: A pull request to the default branch needs an approval or a code owner's review
    status: retired
    severity: warning
    since: 0.8.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.branch_protection.rulesets
  - id: BRANCH-04
    title: The default branch requires a check that a validate workflow reports
    status: retired
    severity: warning
    since: 0.8.0
    replaced_by: []
    validation:
      engine: conftest
      package: conventions.checks.branch_protection.rulesets
---

# Default-branch protection

**Retired in 0.10.0.** Every requirement below is a tombstone: its ID stays so that a waiver or a diagnostic that
names it still resolves, and nothing checks it.

This convention asked each repository to commit, under `.github/rulesets/`, a branch ruleset that kept its default
branch from being deleted or rewritten and let a change in only through a reviewed pull request whose validation
passed. A committed JSON file protects nothing until someone applies it by hand, and an applied repository ruleset
stacks on the organization's, where the strictest rule wins. `musher-dev/.github-private` now applies organization
rulesets to every repository: deletion and force pushes are blocked, a pull request is required, a path CODEOWNERS
owns waits for its code owner, and `Validate / Required` and `Validate Pull Request / Title` must pass
([decision 0050](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0050-identity-and-protection-are-governed-where-created.md)).

A repository deletes its `.github/rulesets/*.json`. What its own pull requests must pass is still its own: the
aggregate check of its validate workflow ([GHA-14](../github-actions/jobs-and-steps.md#gha-14)) and its CODEOWNERS
([EC-0036](../community-files/community-files.md)).

## Requirements

### BRANCH-01

**An active branch ruleset committed under `.github/rulesets/` covers the default branch.**

Retired in 0.10.0 with nothing to replace it here: the organization rulesets of `musher-dev/.github-private` protect
every default branch.

Checked by: nothing (retired) · Severity: warning · Since: 0.8.0

### BRANCH-02

**The default branch's rulesets block deletion and force pushes, and require a pull request and status checks.**

Retired in 0.10.0 with nothing to replace it here: the organization rulesets of `musher-dev/.github-private` protect
every default branch.

Checked by: nothing (retired) · Severity: warning · Since: 0.8.0

### BRANCH-03

**A pull request to the default branch needs an approval or a code owner's review.**

Retired in 0.10.0 with nothing to replace it here: the organization rulesets of `musher-dev/.github-private` protect
every default branch.

Checked by: nothing (retired) · Severity: warning · Since: 0.8.0

### BRANCH-04

**The default branch requires a check that a validate workflow reports.**

Retired in 0.10.0 with nothing to replace it here: the organization rulesets of `musher-dev/.github-private` protect
every default branch.

Checked by: nothing (retired) · Severity: warning · Since: 0.8.0
