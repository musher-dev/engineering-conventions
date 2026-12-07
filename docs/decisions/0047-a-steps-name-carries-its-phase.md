---
title: A step's name carries its phase, through a closed dictionary of verbs
date: 2026-12-07
status: proposed
deciders: ["@justinmerrell"]
supersedes: []
---

# 0047: A step's name carries its phase, through a closed dictionary of verbs

## Context

A per-pull-request CI timing report (tracked in
[musher-dev/platform-api#2137](https://github.com/musher-dev/platform-api/issues/2137)) answers "where did this run
spend its time?" by grouping each job's steps into phases: setting up, downloading, building, checking, testing,
publishing, reporting and tearing down. It reads a run through GitHub's REST API, and for a job that API returns the
job's name and each step's name, number, status and timestamps. Nothing else from the workflow file reaches it: a YAML
comment, an `env:` value or a step's `id` is not returned. Whatever says which phase a step belongs to has to be in its
name.

Names do not say it today. GHA-17 asks a name only of a `run:` step, so a step that only `uses:` an action, such as
the checkout and tool setup in almost every job, is listed under its action reference. GHA-18 asks for an imperative
verb phrase, but by review, because "recognizing an imperative verb reliably needs a dictionary this repository does
not ship yet". In platform-api's workflows and actions 105 of 310 steps have no name, and ten of the named ones start
with `Run`, which names no phase. A report that guessed phases from free text would be wrong in ways nobody notices.

The mapping from verb to phase has to live in one place. If the report kept its own table, the next consumer would keep
another, and a verb added to one would be missing from the other.

## Decision

We will publish a **step verb dictionary**, `definitions/github-actions/step-verbs.yml`, and require a step's name to
start with one of its verbs:

- **The phases** are, in the order a job runs them: setup, download, build, check, test, publish, report and teardown.
  The schema closes this set; changing it needs a new decision.
- **Each verb belongs to exactly one phase.** A verb is written as a sentence-case name starts with it, and may carry its
  particle (`Check out`, `Set up`, `Log in`) or a hyphen (`Type-check`). A name's phase is the phase of the **longest**
  verb it starts with, so `Check out the repository` is setup although `Check` is check. `conventions generate` refuses
  a verb listed under two phases.
- **The list is small, closed and seeded from real names**: the step names in platform-api's and this repository's
  workflows and composite actions. A verb joins only when a real step needs it, under one phase.
- **Ambiguous verbs are rejected**, not mapped: `Run`, `Do`, `Execute` and `Perform` say that a step does something,
  not what. The step names what it does instead: `Test the shard under branch coverage`, not `Run the shard`. Verbs
  whose phase depends on the rest of the sentence, such as `Ask`, `Tell`, `Plan` and `Copy`, are left out for the same
  reason.
- **The release publishes it** as `step_verbs` in `checks/data/index.json`: `phases` (each phase and its description,
  in order), `verbs` (each verb mapped to its phase) and `rejected`. A consumer reads it from the release it pins, at
  `checks/data/index.json` under `.conventions.index.step_verbs`, rather than keeping a copy.

Two requirements in EC-0003 hold names to it: **GHA-56**, every step has a name, a step that uses an action too (a
`run:` step without one stays GHA-17's, so no step gets two findings), and **GHA-57**, a step's name starts with a
verb from the dictionary. GHA-18 stays a review requirement: GHA-57 checks the first word, not whether the whole name
is a good imperative phrase.

The phases follow the questions a timing report asks of a run. Three placements needed a choice:

- **Restoring a cache is download, and saving one is teardown.** Both move bytes, but a restore feeds this job's work,
  and a save runs after the work for the benefit of a later run.
- **Uploading an artifact is publish.** It makes something outside the job available, as a release does, even when the
  reader is the next job.
- **Opening an issue or pull request, commenting and recording are report.** They tell a person or another system what
  happened; none of them ships what the job built.

## Consequences

### Positive

- A report reads each step's phase from the run's own API response, with no copy of the workflow, and every consumer
  reads the same table from the release it pins.
- A step's name says what it did in the log too: no more `Run actions/checkout@08c6903…` or `Run the suite`.
- GHA-18's missing dictionary now exists, for its first word.

### Negative

- Every repository renames steps: names on its `uses:` steps, and a verb from the list on the rest. platform-api
  alone has 105 unnamed steps, and 33 of its 205 named ones start with a verb outside the list.
- A closed list will refuse a good verb now and then, and adding it takes a release of this repository.
- The first word decides the phase of the whole step, so `Build and push the image` is build, although it also
  publishes. A step that does two phases' work is better split, which also times each.

### Neutral

- A name built from an expression (`${{ matrix.step }}`) is not judged: only the run renders it.
- The verbs are English and sentence case, like every name these conventions ask for.

## Enforcement

GHA-56 and GHA-57 (conftest, `conventions.checks.github_actions.jobs_and_steps`), each with a fixture that fires and a
near-miss that does not. `task schemas:validate` holds `step-verbs.yml` to `checks/schemas/step-verbs.schema.json`,
which closes the set of phases; `conventions generate` refuses a verb under two phases or both admitted and rejected,
and `task generate:check` fails when the published `step_verbs` is stale. A unit test fails when the table in GHA-57's
section differs from the dictionary.

## Considered options

| Option | Summary | Outcome |
| --- | --- | --- |
| A | Mark each step's phase in a YAML comment or an `env:` key | rejected: neither reaches the REST API, so the report would need the workflow file at the run's commit |
| B | Encode the phase in the step `id` | rejected: the API does not return step IDs, and an ID is an expression identifier, not a label |
| C | Let each report keep its own verb table | rejected: every consumer drifts from the others, and no check holds names to any of them |
| D | Prefix every name with its phase (`[test] Run the shard`) | rejected: noisy in every log line, and it repeats what a verb already says |
| E | A closed verb dictionary, one phase per verb, published in the index and checked by GHA-57 | **chosen** |

## References

- [musher-dev/platform-api#2137](https://github.com/musher-dev/platform-api/issues/2137): the CI timing report
- [EC-0003 Jobs and steps](../../engineering-conventions/definitions/conventions/github-actions/jobs-and-steps.md):
  GHA-17, GHA-18, GHA-56 and GHA-57
- [Decision 0006](0006-github-actions-naming-vocabulary.md): the GitHub Actions naming vocabulary
- [GitHub REST API: workflow jobs](https://docs.github.com/en/rest/actions/workflow-jobs)
