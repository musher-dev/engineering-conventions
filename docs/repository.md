# How this repository is organized

Where a file goes, and why. The reasoning behind the layout is
[decision 0009](decisions/0009-definitions-and-checks.md); this page is the working reference.

## Two levels

The repository root holds what *acts on* the product: the dev environment, tool configuration, CI, release
automation, contributor documentation and the decisions. One directory, `engineering-conventions/`, holds the product
itself, which is what a consumer pins.

```text
engineering-conventions/               repository level: acts on the product
├── .devcontainer/  .github/           integration homes whose location the tool mandates
├── .config/                           tool configuration (linters, hooks, mise), indexed in its README
├── .claude/  AGENTS.md                agent contract and path-scoped rules
├── .repo/                             this repository's own declarations (conventions, outputs, repository)
├── Taskfile.yml  taskfiles/           orchestration; reaches the product through PRODUCT_DIR
├── docs/                              contributor documentation and decisions
├── README.md  CONTRIBUTING.md  SECURITY.md  CHANGELOG.md  version.txt
└── engineering-conventions/           product level: what a consumer pins
    ├── definitions/                   DEFINED: what is decided, the source of truth
    │   ├── conventions/               EC-NNNN documents by topic, families.yml
    │   ├── terminology/               global.yml
    │   ├── profiles/                  convention profiles
    │   ├── copy/                      style.yml: the MusherCopy style and the adopted Vale packages
    │   ├── environment/               grammar.yml: the naming grammar of environment schemas
    │   └── github-actions/            step-verbs.yml: the verbs a step's name starts with, and their phases
    ├── checks/                        CHECKED: rego/, schemas/, data/ (index.json generated), vale/ (generated)
    ├── examples/                      SHOWN: a worked, conforming consumer
    ├── bin/conventions                TOOLING: the launcher a consumer runs (mise puts bin/ on PATH)
    ├── src/  tests/                   TOOLING: the authoring CLI and its tests (not shipped)
    └── pyproject.toml  uv.lock  .python-version
```

`.repo/` holds declarations *about* the repository, which tooling reads and the governance owners review. A product's
interface files are product content: they go in `<product>/contracts/` (IFACE-08), where the product's owners review
them, never in `.repo/` ([decision 0033](decisions/0033-a-declaration-is-versioned-by-its-reader.md)). This
repository offers no interfaces, so it has no `contracts/`.

This is the layout every repository follows ([EC-0018](../engineering-conventions/definitions/conventions/repository/layout.md)):
`.repo/conventions.toml` declares `[layout] product = "engineering-conventions"`, and `task conventions:self` checks
that the root holds no product content and that the Taskfile and Dependabot name the same directory.

The product directory is a native uv project root: with the working directory set to it, `uv run pytest` or
`ruff check .` behave as they would in a single-purpose repository.

## The placement test

Ask in order and stop at the first "yes":

| # | Question | Level |
| --- | --- | --- |
| 1 | Does a consumer need it to run the checks, or read it through a diagnostic link? | Product |
| 2 | Does the authoring CLI's tooling (uv, ruff, basedpyright, pytest) find it by walking up from the product? | Product |
| 3 | Does it act on the repository: dev environment, CI, release, review policy, contributor docs? | Repository |

When the answer is genuinely both, the file goes up a level and points down. Repository machinery may name product
paths, but the product never references a path above `engineering-conventions/`, so a consumer can vendor the
directory on its own.

Within the product, one more question places a file:

| Question | Home |
| --- | --- |
| Does it state what is decided: a requirement, a term, a profile? | `definitions/` |
| Does it find violations of a definition: a Rego policy, a schema, generated check data? | `checks/` |
| Does it show a conforming repository? | `examples/` |
| Does it run the checks or build the generated files? | `bin/` (shipped) or `src/` (not shipped) |

`bin/` and `src/` stay where their tools look for them: mise puts a released tool's `bin/` on PATH, and `src/` is the
standard Python layout that uv and pytest expect beside `pyproject.toml`.

## Where configuration goes

Within the repository level:

| Need | Home |
| --- | --- |
| A tool that loads only from the root (Task, git) | The root: `Taskfile.yml`, `.gitattributes`, `.gitignore` |
| A linter, formatter, scanner or rule tool that judges the whole repository | `.config/<concern>/<tool>.<ext>` |
| The git hooks | `.config/lefthook.yml`, the one flat file, where lefthook's search stops |
| The product's language toolchain: ruff, basedpyright, pytest | The product's `pyproject.toml`, beside the code it checks |
| A CLI version | `.config/mise/config.toml`, locked by `.config/mise/mise.lock` |
| The container: Features, mounts, editor settings, environment | `.devcontainer/devcontainer.json` |
| GitHub's own configuration | `.github/`: workflows, rulesets, Dependabot, release-please |
| Agent permissions and path-scoped policy | `.claude/` |

Five rules keep `.config/` predictable:

- **Bucket by concern.** Use `.config/<concern>/<tool>.<ext>`, with no leading dot on the filename. A concern names
  the files its tool reads (`yaml`, `actions`, `rego`), or, for a tool that reads every file, what it looks for
  (`prose`, `security`, `spelling`); the registered list is in EC-0011. Two files sit where their tool's own search
  looks instead: `lefthook.yml` at the top level, because lefthook's search stops at `.config/lefthook.*`, and
  `mise/config.toml` with its `mise.lock`, the path mise reads without being told.
- **Pass the path explicitly.** Every caller names its config with the tool's flag (`--config`, `-c`); only lefthook
  and mise discover their files, and each from inside `.config/`. Relying on a tool's search of the root is what
  scatters dotfiles across it.
- **Index every file.** [`.config/README.md`](../.config/README.md) has one row per file: the tool, what it
  configures and its caller.
- **Every config has a caller**: its tool's wrapper in `taskfiles/tools/`, the one place the tool is run. The
  git hooks and CI reach it through the same tasks.
- **Every ignore has a reason** beside it, as does every rule turned off or relaxed from the tool's preset. Nothing
  is suppressed inline in the code it concerns.

These are the published conventions [EC-0011 Tool configuration](../engineering-conventions/definitions/conventions/configuration/tool-configuration.md)
and [EC-0012 Suppressions](../engineering-conventions/definitions/conventions/configuration/suppressions.md), with
the floor each tool's configuration keeps in
[EC-0044 Tool strictness](../engineering-conventions/definitions/conventions/configuration/tool-strictness.md), and
`task conventions:self` checks this repository against them.

There is no `.editorconfig`. Editor settings live once, in `devcontainer.json` → `customizations.vscode.settings`.
`.gitattributes` enforces LF endings, and the lint gates fail on anything an editor gets wrong.

## Toolchain

| Tier | Home | Holds |
| --- | --- | --- |
| Baked into the image | `.devcontainer/Dockerfile` → `ARG MISE_VERSION` | mise, and only mise, because mise cannot pin itself |
| Pinned by mise | `.config/mise/config.toml` | Every CLI the gates run and their runtimes, plus Codex, the coding agent the dev container offers beside Claude Code |
| Container Features | `devcontainer.json` → `features` | `gh`, git and zsh, which configure the container itself |

The dev container (post-create), `task setup` and CI (through `.github/actions/setup-tools`) all install from
`.config/mise/config.toml`, so a version lives in one place and a local run and CI cannot disagree. mise finds the
file itself; nothing points at it. `.config/mise/mise.lock`, with the per-tool locks under `.config/mise/locks/`,
records each tool's download URL and checksum, and every install runs with `--locked`. The file's `min_version` and
the few pins mise cannot express move in lockstep; they are listed in
[`.claude/rules/toolchain-pins.md`](../.claude/rules/toolchain-pins.md).

To add a tool, add one line under `[tools]` with a fully qualified backend (`aqua:owner/repo`, `pipx:`, `npm:`), then
run `task tools:lock`, `task tools:install` and `task tools:doctor`.

Two tools are installed outside mise, and only these two:

| Tool | Where | Why not mise |
| --- | --- | --- |
| The Dev Containers CLI, `@devcontainers/cli` | `npx -y @devcontainers/cli@<version>` in the `Dev Container` job of `.github/workflows/validate.yml` | It builds the container from outside; pinned in mise, every container and every CI job would install a tool only that job runs. The version is exact, and its three uses move together. |
| Claude Code | `base_install_claude` in `.devcontainer/scripts/lib/base-setup.sh` | A developer convenience no gate runs, from its own native installer. It is best-effort and skipped in CI. |

## Generated files and the bundle

Some product files are written by `task generate` from `definitions/`: the conventions' frontmatter, `families.yml`,
the profiles, the terminology, the copy style and the environment grammar, which embeds the vendors' variable lists
under `checks/data/vendor/`. They are committed, so a consumer never needs the authoring CLI,
and are never edited by hand: `task generate:check` fails when one is stale. [`.gitattributes`](../.gitattributes)
lists them, marked `linguist-generated`.

A release is the product directory as a consumer runs it. `task bundle:build` writes it to `dist/`: the tarball
without the authoring side (`src/`, `tests/`, the Python project files) or the Rego unit tests, which conftest would
load as policy. It also writes the two Vale packages, `MusherConventions.zip` and the config package
`MusherProse.zip`, then `manifest.json` and `SHA256SUMS`. The build is reproducible, and `task bundle:verify` fails on
any entry outside the allowed set. The exact contents are defined in
[`taskfiles/bundle.Taskfile.yml`](../taskfiles/bundle.Taskfile.yml).

## Comments

A comment earns its line by stating *why*, not *what*. Write a rationale once, in this page, a decision or a
`.claude/rules/` file, and leave a one-line pointer at the call site.
