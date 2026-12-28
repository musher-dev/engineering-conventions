# Engineering conventions

`musher-dev/engineering-conventions` is the authoritative home for Musher's shared engineering language, repository
structures and implementation expectations. It defines the conventions, publishes the checks that validate them, and
releases both as a versioned bundle that other repositories pin. It does not run application code, and it does not
host CI for other repositories.

> **Status: v0, draft.** Every requirement is `proposed` at severity `warning`: a finding is advice, not a failure.
> The GitHub Actions conventions are derived from checks owned by `musher-dev/platform`, which stays their authority
> until a single handoff moves them here; where they differ from the platform, the difference is a proposal it adopts
> then ([decision 0002](docs/decisions/0002-authority-and-migration.md)).

## What a convention is

> **A convention is a published, versioned decision about how one part of a repository is named, structured or
> configured, written as requirements with permanent IDs that tools can check and people can cite.**

Each piece has one job:

| Piece | Example | What it is |
| --- | --- | --- |
| Topic | `github-actions` | The part of a repository the conventions govern, named for its files or tool |
| Convention | `EC-0002` Workflow files | A document that states related requirements and explains why |
| Requirement | `GHA-07` | One normative statement, with an ID that never changes or gets reused |
| Check | a Rego policy | Code that finds violations of a requirement |
| Diagnostic | `warning [GHA-07] …` | A finding in your repository, linking back to the requirement's heading |

For example, GHA-07 says *a workflow's name is its filename stem in Title Case*. A repository whose
`.github/workflows/validate.yml` says `name: CI` gets:

```text
GHA-07  warning  1 finding
A workflow's name is its filename stem in Title Case
https://github.com/musher-dev/engineering-conventions/blob/vX.Y.Z/engineering-conventions/definitions/conventions/github-actions/workflow-files.md#gha-07
  .github/workflows/validate.yml
    name "CI" should be "Validate": a workflow's name is its filename stem in Title Case
```

If it helps, think of a **building code**:

| Building code | Here |
| --- | --- |
| The code book | The conventions |
| A numbered section of the code | A requirement, such as `GHA-07` |
| The inspector's checklist | The checks |
| The class of building (house, warehouse) | A convention profile, such as `base-repo` |
| The edition a permit cites | The release a repository pins |
| A granted variance, with an end date | A waiver in `.repo/conventions.toml` |

A convention is **not** a template you copy (nothing here is applied to your repository), not a matter of taste (each
requirement names the failure it prevents), and not a definition of a word that another repository owns.

## How it fits together

What is decided lives in `definitions/`. What checks it lives in `checks/`. Both ship as one release, and each
repository pins a release and checks itself against it.

```mermaid
flowchart LR
  subgraph defined["Defined here: definitions/"]
    conventions["Conventions and requirements<br/>EC-0002, GHA-07"]
    terminology["Terminology"]
    profiles["Profiles"]
  end
  subgraph checked["Checked here: checks/"]
    rego["Rego policies"]
    schemas["JSON Schemas"]
    generated["index.json, Vale style<br/>(generated)"]
  end
  release[["Release vX.Y.Z<br/>bundle, checksums, attestation"]]
  subgraph yours["Your repository"]
    pin[".config/mise/config.toml pin"]
    declarations[".repo/conventions.toml<br/>.repo/outputs.toml"]
    check["conventions check"]
  end
  upstream["Defined elsewhere<br/>platform, pelorus, specifications,<br/>observability-schema-registry"]

  defined -- "task generate" --> generated
  generated --> rego
  defined --> release
  checked --> release
  release -- "pinned by" --> pin
  pin --> check
  declarations --> check
  check -. "diagnostic links to ### GHA-07" .-> conventions
  upstream -. "authority pointer" .-> conventions
```

Inside the product directory, [`engineering-conventions/`](engineering-conventions/README.md), the layers are
directories: `definitions/` is decided, `checks/` validates, `examples/` shows a conforming repository, and `bin/` and
`src/` are the tooling that runs the checks. [How this repository is organized](docs/repository.md) says where every
file goes.

## Find a convention by what it governs

Start from the part of your repository you are working on:

| Topic | Governs in your repository | Conventions | Requirements |
| --- | --- | --- | --- |
| [Adoption](engineering-conventions/definitions/conventions/adoption/README.md) | The release pin in `.config/mise/config.toml`, `.repo/conventions.toml` | EC-0001 | ADOPT-01 – ADOPT-12 |
| [Agents](engineering-conventions/definitions/conventions/agents/README.md) | `AGENTS.md`, `.claude/rules/`, `.claude/skills/`, `.claude/agents/` | EC-0013, EC-0034 | AGENT-01 – AGENT-19 |
| [Branch protection](engineering-conventions/definitions/conventions/branch-protection/README.md) | Retired: organization rulesets protect the default branch | EC-0041 | BRANCH-01 – BRANCH-04 |
| [Commits](engineering-conventions/definitions/conventions/commits/README.md) | `.config/commits/committed.toml`, the commit-msg hook, the pull request title | EC-0035 | COMMIT-01 – COMMIT-07 |
| [Community files](engineering-conventions/definitions/conventions/community-files/README.md) | `.github/ISSUE_TEMPLATE/`, `.github/DISCUSSION_TEMPLATE/`, `CODEOWNERS`, `SECURITY.md` | EC-0036 | COMM-01 – COMM-11 |
| [Configuration](engineering-conventions/definitions/conventions/configuration/README.md) | `.config/`, tool configuration at the root, scanner ignore files, how strict each tool's configuration is | EC-0011, EC-0012, EC-0044 | CONF-01 – CONF-23 |
| [Container images](engineering-conventions/definitions/conventions/container-images/README.md) | Dockerfiles, their ignore files and compose files in `docker/` directories, `.config/docker/hadolint.yaml` | EC-0039, EC-0040, EC-0043, EC-0050 | IMAGE-01 – IMAGE-15 |
| [Copy](engineering-conventions/definitions/conventions/copy/README.md) | A site's copy and the Vale config that lints it: `.config/**/vale.ini` | EC-0038 | COPY-01 – COPY-04 |
| [Decisions](engineering-conventions/definitions/conventions/decisions/README.md) | `docs/decisions/`, the decision records | EC-0021 | DEC-01 – DEC-07 |
| [Dependencies](engineering-conventions/definitions/conventions/dependencies/README.md) | `.repo/dependencies.toml`, vendored copies under `<product>/contracts/vendor/`, `.github/dependabot.yml` or Renovate, the README's currency badges | EC-0032, EC-0033, EC-0042 | DEPS-01 – DEPS-19 |
| [Dev containers](engineering-conventions/definitions/conventions/dev-containers/README.md) | Retired: `musher-dev/development-container` checks the one dev container | EC-0027, EC-0028 | DEVC-01 – DEVC-23 |
| [Environment](engineering-conventions/definitions/conventions/environment/README.md) | `<product>/env.schema.yaml`, `.devcontainer/env.schema.yaml`, what each binding reaches, the contract derived from them, and the local `.env` that is never committed | EC-0019, EC-0020 | ENVS-01 – ENVS-34 |
| [Git hooks](engineering-conventions/definitions/conventions/git-hooks/README.md) | `.config/lefthook.yml` | EC-0014 | HOOKS-01 – HOOKS-15 |
| [GitHub Actions](engineering-conventions/definitions/conventions/github-actions/README.md) | `.github/workflows/`, `.github/actions/` | EC-0002 – EC-0006, EC-0022, EC-0023 | GHA-01 – GHA-57 |
| [Interfaces](engineering-conventions/definitions/conventions/interfaces/README.md) | `[[interfaces]]` in `.repo/outputs.toml`, `<product>/contracts/` | EC-0030, EC-0031 | IFACE-01 – IFACE-14 |
| [OpenAPI](engineering-conventions/definitions/conventions/openapi/README.md) | OpenAPI interface documents, `.config/openapi/spectral.yaml` | EC-0037 | OAS-01 – OAS-03 |
| [OpenTofu](engineering-conventions/definitions/conventions/opentofu/README.md) | Each OpenTofu root's state key or prefix, stated in its Taskfile | EC-0029 | TOFU-01 |
| [Outputs](engineering-conventions/definitions/conventions/outputs/README.md) | `.repo/outputs.toml`, publish workflows | EC-0007, EC-0008 | OUT-01 – OUT-14 |
| [Releases](engineering-conventions/definitions/conventions/releases/README.md) | `.github/release-please/`, immutable releases, `release.yml` | EC-0024 – EC-0026 | REL-01 – REL-20 |
| [Repository](engineering-conventions/definitions/conventions/repository/README.md) | Where the product lives, the hosts its files mention; the retired identity declaration and name rules | EC-0009, EC-0010, EC-0018, EC-0049 | REPO-01 – REPO-24 |
| [Sites](engineering-conventions/definitions/conventions/sites/README.md) | Whether each site in `.repo/outputs.toml` may be indexed, its `robots.txt`, sitemap, canonical links and `X-Robots-Tag` | EC-0048 | SITE-01 – SITE-07 |
| [Source code](engineering-conventions/definitions/conventions/source-code/README.md) | Code that reports a resource's health, readiness or status, retries, waits, overrides a hold or receives untrusted input; pyright's `reportMatchNotExhaustive` | EC-0045 – EC-0047 | RETRY-01 – RETRY-05, STATUS-01 – STATUS-08, TRUST-01 |
| [Tasks](engineering-conventions/definitions/conventions/tasks/README.md) | `Taskfile.yml`, `taskfiles/` | EC-0015, EC-0016 | TASK-01 – TASK-28 |
| [Toolchain](engineering-conventions/definitions/conventions/toolchain/README.md) | `.config/mise/config.toml` and every version pinned outside it | EC-0017 | TOOL-01 – TOOL-11 |

A topic's README gives the reading order. Two other ways in:

- **By ID.** A diagnostic names its requirement and links to the `### <ID>` heading, its permanent address. The
  generated [index of every ID](engineering-conventions/definitions/conventions/README.md) lists every one ever
  issued, retired ones included.
- **By machine.** `engineering-conventions/checks/data/index.json` holds every requirement with its title, status,
  severity, convention, path and anchor, plus the profiles and the vocabulary.

## What this repository owns, and what it doesn't

The rule of thumb: **it owns the rules about things, not the things.** Something can live here when many repositories
need the same answer and a check can cite it by ID. One repository's own rule stays in that repository, and a word
or format another repository defines gets a pointer, not a copy.

| Owned here | Not owned here |
| --- | --- |
| That a workflow that publishes is named `publish[-<scope>].yml` (GHA-02) | Your publish workflow, what it builds, when it runs |
| The format of `.repo/outputs.toml` and what each output states (EC-0007) | The image, its registry, or a catalog that collects declarations |
| The registered systems and kinds as words, and the profile each kind names in `.repo/conventions.toml` (EC-0001) | A repository's name and identity, which teams exist and who is in them, and the rulesets that protect branches and tags |
| `validate` as a workflow token, and its banned synonyms `ci` and `checks` | Platform domain nouns, telemetry names, the customer glossary |
| The checks, and the release that ships them | Running them: your CI runs `conventions check` |
| What a waiver must state and how long it may last | Whether your repository needs one |

Where the rest lives:

| Not owned here | Owned by |
| --- | --- |
| Why Musher exists and what it decides, designs and ships: its purpose, its vocabulary, the design model and the org graph assembled from every repository's declarations | `musher-dev/pelorus` |
| Telemetry names: spans, metrics, attributes, events | `musher-dev/observability-schema-registry` |
| Document specifications: the component, blueprint and catalog formats | `musher-dev/specifications` |
| Positioning, product vocabulary, the customer glossary, platform domain nouns | `musher-dev/platform` and `musher-dev/pelorus` |
| The development-container scaffold: the container, its toolchain setup, its stacks | `musher-dev/development-container` |
| The roster: who is in the organization | `musher-dev/foundation-bootstrap` |
| Repository names and identity, teams and their membership, custom properties and rulesets: the organization's desired state | `musher-dev/.github-private` |
| Rules local to one repository | That repository |

A repository's own rule may be stricter than a convention here, never contradictory. The
[charter](docs/decisions/0000-charter.md), as amended by [decision 0036](docs/decisions/0036-ownership-moves-out-of-company-and-platform.md),
is the authority for this boundary.

## Using the conventions in another repository

Pin a release in `.config/mise/config.toml` and run one command, the same locally and in CI:

```toml
min_version = "2026.9.12"

[tools]
"github:musher-dev/engineering-conventions" = "0.11.10"  # x-release-please-version
```

```sh
conventions check
```

It prints a report grouped by requirement; `--output json` prints the findings for a program to read. mise verifies
the release's checksum and build provenance, and Renovate raises the pin. To try it without changing anything:

```sh
mise exec github:musher-dev/engineering-conventions@0.11.10 -- conventions check  # x-release-please-version
```

The details, and the path without mise, are in [Consuming the conventions](docs/consuming.md).

## Documentation

| Read | When you want to |
| --- | --- |
| [Consuming the conventions](docs/consuming.md) | adopt a release, declare outputs, read a diagnostic, add a waiver |
| [Authoring conventions](docs/authoring.md) | propose or change a requirement or a term |
| [Versioning](docs/versioning.md) | know what a release number promises |
| [How this repository is organized](docs/repository.md) | know where a file goes |
| [Decisions](docs/decisions/README.md) | understand why the repository works the way it does |

## Working on this repository

You need git and [mise](https://mise.jdx.dev), on Linux or macOS. This repository has no dev container of its own:
Musher's team works on it in the organization's one, `musher-dev/development-container`, which has both. At the
repository root, trust the configuration and install the tools it pins:

```sh
mise trust
mise install --locked
```

Then, in a shell where [mise is activated](https://mise.jdx.dev/getting-started.html#activate-mise):

```sh
task setup     # install the pinned toolchain, the authoring CLI and the git hooks
task check     # every gate CI runs
```

To add or change a requirement, read [Authoring conventions](docs/authoring.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

## Releases

Releases are cut by release-please from Conventional Commit titles. Each `vX.Y.Z` release attaches the bundle
tarball, the `MusherConventions` Vale package, the `MusherProse` Vale config package that lints a site's copy, a
manifest, `SHA256SUMS`, and a build-provenance attestation. The
version number says what an upgrade can break; see [Versioning](docs/versioning.md).

## Security

See [SECURITY.md](SECURITY.md) to report a vulnerability.
