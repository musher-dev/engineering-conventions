# Consuming the conventions

How to check a repository against a release of these conventions. The short version is one line in the mise
configuration and one command, the same locally and in CI.

## Try it without adopting anything

```sh
mise exec github:musher-dev/engineering-conventions@0.11.10 -- conventions check  # x-release-please-version
```

mise downloads that release, verifies it and runs it against the repository you are in. Nothing is written to the
repository. The run reports ADOPT-09, because nothing pins a release yet, and REPO-14, because nothing says where
the repository's product lives.

Name a version rather than `@latest`. mise hides a release younger than its `minimum_release_age` setting, so for a
while after each release `@latest` resolves to an older one, and 0.1.0, the oldest, predates the `conventions`
launcher: mise then fails with `"conventions" couldn't exec process: Permission denied`. To see every release, run
`MISE_MINIMUM_RELEASE_AGE=0 mise ls-remote github:musher-dev/engineering-conventions`.

## Adopt it

Pin the release in the repository's one mise configuration, `.config/mise/config.toml`, where mise finds it without
being told ([EC-0017](../engineering-conventions/definitions/conventions/toolchain/tool-pins.md)):

```toml
min_version = "2026.9.12"   # the mise that CI and the dev container install

[tools]
"github:musher-dev/engineering-conventions" = "0.11.10"  # x-release-please-version
```

Then lock it, commit `.config/mise/mise.lock` beside the configuration, and run it:

```sh
mise lock
mise install --locked
conventions check                      # report findings; fail only on errors
conventions check --fail-on warning    # fail on every finding, as CI should in the 0.x series
conventions prose                      # lint Markdown with MusherConventions, and copy with MusherCopy
conventions openapi                    # lint OpenAPI interfaces with the repository's Spectral ruleset
conventions hadolint                   # lint every Dockerfile with .config/docker/hadolint.yaml
conventions env-contract SCHEMA        # print the environment contract derived from an env.schema.yaml
conventions env-file SCHEMA            # write a developer's local .env beside an env.schema.yaml
conventions waivers                    # list the waivers in .repo/conventions.toml with their expiry
conventions codeowners                 # ask GitHub whether every CODEOWNERS owner resolves (online)
conventions dependencies status        # compare each pin of a Musher release with its producer's releases (online)
conventions dependencies badges --out DIR  # render a currency badge per pin, with index.json and README.md (online)
conventions release changes --tag TAG --out FILE  # write the change manifest of the release TAG cut (online)
```

With the conventions declaration below, that is the whole adoption. What mise does with the line:

- It downloads the release's tarball and verifies its checksum and its GitHub build-provenance attestation, which
  proves this repository's release workflow built it. `mise lock` records both in
  `.config/mise/mise.lock`.
- It puts `conventions` on PATH. The command runs conftest and jq (and Vale for `prose`, Spectral for `openapi`,
  hadolint for `hadolint`)
  through `mise exec` at the versions the release was tested with, so the release pin is the only pin to maintain.
- Renovate's mise manager raises the version like any other tool.

`conventions check` runs from anywhere in the work tree, or against another directory with `-C DIR`. Besides the
tools mise installs, it needs only POSIX `sh`, `git`, and `sha256sum`, `shasum` or `openssl`.

| `--output` | For | Prints |
| --- | --- | --- |
| `text` (default) | A person at a terminal | The report below, in colour on a terminal unless `NO_COLOR` is set |
| `json` | A program, through a pipe | A JSON array of findings: `convention`, `enforced`, `id`, `message`, `path`, `severity`, `url` |
| `github`, `sarif`, `junit`, `tap`, `table` | CI tools | conftest's own format, passed through |

The report goes to stdout. The progress line, and mise's messages when it installs a tool, go to stderr, and the
progress line only to a terminal, so `conventions check --output json | jq …` receives JSON alone. The exit status is
the same for every format: `0` when no enforced finding is at or above `--fail-on`, `1` when one is, and `2` when the
check could not run. Every finding is enforced unless the repository is [adopting in stages](#adopt-in-stages).

A Taskfile needs no more than one task:

```yaml
tasks:
  conventions:
    desc: Check the repository against the pinned engineering conventions.
    cmds: [conventions check --fail-on warning]
```

## In CI

```yaml
- name: Install the pinned tools
  uses: jdx/mise-action@2d8d4cafcbd33be2ea37d2b6f5ad595363d1f1ca  # v5.1.1
  with:
    version: 2026.9.12   # the min_version in .config/mise/config.toml (TOOL-04)
- name: Check the repository against its conventions
  env:
    # The CLI installs its engines through `mise exec`, and mise-action keeps
    # its token to its own step (GHA-55).
    MISE_GITHUB_TOKEN: ${{ github.token }}
  run: conventions check --fail-on warning
```

[`examples/consumer`](../engineering-conventions/examples/consumer/) is a complete, conforming repository: the mise
configuration and its lockfile, a `Validate` workflow that runs the step above as its `Conventions` job, a
and a pull-request-title workflow.

## Keep dependencies current

`musher-dev/.github-private` protects every default branch and release tag with organization rulesets
([decision 0050](decisions/0050-identity-and-protection-are-governed-where-created.md)), so a repository commits no
`.github/rulesets/*.json`. Keep a `.github/CODEOWNERS` (COMM-08): the organization's rulesets ask for a code owner's
review.

Let Renovate, or a Dependabot update per ecosystem, propose every update: the actions in the workflows and each
composite action, and the product's manifest in the product directory (DEPS-11 and
DEPS-13, [EC-0042](../engineering-conventions/definitions/conventions/dependencies/automated-updates.md)). Keep
Dependabot quiet: each version update monthly, with one group whose `patterns` are `["*"]`, so it opens at most one
pull request per ecosystem a month (DEPS-17). Security updates ignore the schedule; enable them in the repository's
settings.

Show the conventions pin's currency, and each vendored dependency's, as a README badge (DEPS-15), rendered by a
`maintain-dependency-badges.yml` that calls the reusable `reusable-maintain-dependency-badges.yml` on a schedule, on a
`dependency-released` dispatch (DEPS-16), and on a push to `main` that changes a pin. The caller and the README
snippet are in
[EC-0033](../engineering-conventions/definitions/conventions/dependencies/keeping-dependencies-current.md#currency-badges).

To have the pins move by themselves, call `reusable-maintain-dependencies.yml` from a `maintain-dependencies.yml`. It
keeps one pull request that merges itself
([EC-0033](../engineering-conventions/definitions/conventions/dependencies/keeping-dependencies-current.md#moving-the-pins)).
Otherwise, when a badge turns yellow or orange, run `task deps:sync` and open the pull request yourself. Move the
conventions pin by hand either way.

## Let the release pull request merge itself

A release pull request holds nothing a reviewer has not already seen: the version, the changelog, and copies of the
version. `reusable-release-auto-merge.yml` turns auto-merge on for it, so it merges once its required checks pass
([decision 0054](decisions/0054-a-release-pull-request-merges-itself.md)). The two callers are in the workflow's
header. Before adding them:

- Make at least one check required on the default branch. The workflow fails without one.
- Turn on "Allow auto-merge" in the repository's settings.
- Leave the release-please manifest, `version.txt` and `CHANGELOG.md` without an owner in `CODEOWNERS`. A path with an
  owner still waits for that owner's review.
- Create the `release-hold` label. Adding it to a release pull request stops the merge.

Do not add it where merging the release changes a live system and nothing has checked what it will change.

## Name the profile and the product

`musher-dev/.github-private` creates every repository and holds its identity, its name, system, component, kind,
owner, lifecycle, audience and tier, as desired state
([decision 0050](decisions/0050-identity-and-protection-are-governed-where-created.md)). What the checks still need
is in `.repo/conventions.toml`:

```toml
profile = "service"
waivers = []

[layout]
product = "platform-api"
```

`profile` names the convention profile for the repository's kind, so a service is checked as a service; leave it out
only for `base-repo`. `component`, `audience` and `visibility` are optional: `component` defaults to the repository's
name after its system, and a `private` or `internal` `visibility` tells REL-18 that GitHub cannot attest the
repository's release assets. The format is
[EC-0001](../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md).

The `[layout]` table says where the product lives: `product` is the directory, named after the repository, that holds
the product's build manifest, or `""` for a repository with no product directory. The root then holds no manifest,
lockfile or source tree, and Dependabot and the Taskfile's `PRODUCT_DIR` name the same directory. The rules are
[EC-0018](../engineering-conventions/definitions/conventions/repository/layout.md); a repository with several products
under one workspace root declares `product = ""` and waives REPO-18 until it is split. A repository that holds data
rather than a build, such as documents, schemas or configuration, also declares `product = ""`: it has no build
manifest for a product directory to hold, and its tooling, if any, lives in a directory of its own.

### How the checks learn the repository's name

REPO-16, the outputs' repository URL and the OpenTofu state keys use the repository's name and owner.
`conventions check` learns them, in order, from:

1. `--repository [OWNER/]NAME`, or the `CONVENTIONS_REPOSITORY` environment variable;
2. `GITHUB_REPOSITORY` in GitHub Actions, only when the directory checked is `GITHUB_WORKSPACE`;
3. the last two segments of the `origin` remote's URL, only when the directory checked is the root of a git work tree.

A directory checked with `-C` inside another work tree, or a copy with no remote, has no name: the checks that need
one are not run. Pass `--repository` when the remote does not carry the repository's name, such as a mirror.

## Define the standard tasks

Every repository has a root `Taskfile.yml` that defines `setup`, `check` and `lint` (TASK-10). The kind adds to that:
a `library`, `tool`, `service` or `website` also defines `build` and `test` (TASK-11), and a `service` defines `dev`
(TASK-12). An alias or an included task counts, so a repository whose verbs have other names adds `aliases:` rather
than renaming. The interface is
[EC-0016](../engineering-conventions/definitions/conventions/tasks/task-interface.md), and how each Taskfile is
written is [EC-0015](../engineering-conventions/definitions/conventions/tasks/taskfile-style.md).

## Declare a service's environment

A repository whose kind is `service` declares every variable its product reads in `<product>/env.schema.yaml`, beside
the build manifest (ENVS-01). The variables a developer's own tasks and tools read, if the repository
declares them, go in `env.schema.yaml` at the root, or in `.devcontainer/env.schema.yaml` where the repository keeps a
dev container. No other location is allowed (ENVS-02).

```yaml
service: platform-api
runtime: python
naming:
  components: [API, DATABASE]
bindings:
  API_PORT:
    type: integer
    default: 8080
    sensitivity: internal
    description: TCP port the HTTP server listens on inside the container.
```

`conventions check` validates every schema against the published format and checks the naming grammar, retired
names, committed secrets and shared variables. The deployment environment reaches the process only as
`MUSHER_ENVIRONMENT`, holding `production`, `staging`, `development` or `test` (ENVS-28); a name under `OTEL_` or
`GITHUB_` is one the vendor defines (ENVS-29); no name says which environment it is for (ENVS-30); and a `_LOG_LEVEL`
or `_LOG_FORMAT` keeps the shared values (ENVS-31). A tool that needs the grammar itself, the units, prefixes,
reserved vendor names and shared stems, reads `env_grammar` and `vocabulary` from the pinned release's
`checks/data/index.json` rather than keeping a copy. The format is
[EC-0020](../engineering-conventions/definitions/conventions/environment/env-schema.md); the location is
[EC-0019](../engineering-conventions/definitions/conventions/environment/env-contract.md).

The schema is the only copy anyone writes. What other repositories and developers read is generated from it by the
release. `conventions check` compares the committed contract with what the schema derives, and reports any
environment file committed beside the schema (ENVS-26):

```sh
# The environment contract, JSON Schema 2020-12, when the service offers an env-schema interface (ENVS-20)
conventions env-contract platform-api/env.schema.yaml > platform-api/contracts/env/platform-api.env.schema.json
# A developer's local .env, ready to run, with secrets minted on this machine; never committed
conventions env-file platform-api/env.schema.yaml
```

Run the first in the task that writes your generated files, and, if you like, the second in `setup`. `env-file` never
replaces an existing `.env` on its own: it lists the variables the schema has gained. `--update` merges them in,
keeping every value and minted secret the file already holds and any variable the schema no longer declares;
`--force` writes the file again and mints every secret afresh; `--backup` keeps the replaced file as `.env.bak`. Ignore
both files in `.gitignore` (ENVS-27):

```gitignore
/platform-api/.env
/platform-api/.env.bak
```

The interface names the contract, not the schema:

```toml
[[interfaces]]
id = "runtime-config"
format = "env-schema"
definitions = ["platform-api/contracts/env/platform-api.env.schema.json"]
delivered_by = "contracts"
compatibility = "gated"
```

A consumer validates an environment against the contract with any JSON Schema validator that coerces strings, such
as Ajv with `coerceTypes`. A generated settings module stays your own tooling.

A runtime the code needs at a version, such as a database or a cache, is declared once under `requires`, with the
range of versions the code works with, and each binding that reaches it names it:

```yaml
requires:
  cache: {capability: valkey, version: ">=9, <10", description: Rate-limit counters and short-lived sessions.}
bindings:
  CACHE_URL: {type: string, format: url, sensitivity: secret, requires: cache, description: "…"}
```

The range is not a pin: whoever provisions the runtime picks the exact version inside it, and
`.repo/dependencies.toml` keeps exact pins for vendored releases only. A compose service opts in to being
compared with the range by labelling itself `dev.musher.capability` and `dev.musher.capability-version` (IMAGE-15).

To name every variable after the program that reads it, set `naming.consumer_prefix` to `MUSHER_` and your
repository's component (`MUSHER_API` for `platform-api`, ENVS-24); every binding then starts with it (ENVS-25), and
the rest of the grammar applies after it. List the names that were unprefixed when you adopted it in `naming.legacy`,
and shrink the list as you rename them: a renamed binding's old name moves to `retired` with its `replacement`.
Reserved organization-wide names such as `MUSHER_ENVIRONMENT`, and names a library you do not own reads, need no
prefix. Map a supplier's variable to yours where the value is injected, with a secret-store reference, never in code.

## Declare only what differs

A repository that holds no waivers, and whose kind selects the profile it needs, needs no other file. Add
`.repo/conventions.toml` when it needs a different profile, its own display forms, or a waiver:

```toml
profile = "base-repo"         # overrides the profile the kind selects
```

The declarations under `.repo/` are TOML.

The full format is [EC-0001](../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md). ADOPT-02
checks the file against its schema as part of `conventions check`; no separate validator is needed.

## Declare what you publish

A repository with a `publish` workflow lists what it publishes in `.repo/outputs.toml`, one entry per container image,
library, command-line tool, bundle, site or machine image:

```toml
schema_version = 2

[[outputs]]
id = "api-image"
kind = "image"
source = "api/"
publish_workflow = "publish-api.yml"
location = "ghcr.io/your-org/api"
docs = "api/README.md#run-the-image"
```

`conventions check` reports OUT-01 on a publish workflow until the file exists, and checks that each kind is known and
each path and workflow it names exists. The format is
[EC-0007](../engineering-conventions/definitions/conventions/outputs/outputs-declaration.md); what a published output
promises its consumers is [EC-0008](../engineering-conventions/definitions/conventions/outputs/publishing-and-consuming.md).

## Where to see what you published and where it runs

The declaration says what a repository means to publish. What it did publish, and where each release runs, is on the
organization's [linked artifacts](https://docs.github.com/en/code-security/concepts/supply-chain-security/linked-artifacts)
page: one list, for every repository, of each artifact by name and digest, the registry that stores it, the repository
that built it with its attestations, and the environments it is deployed to
([decision 0035](decisions/0035-published-and-deployed-artifacts-are-recorded.md)). Two kinds of record put it there:

- **A storage record**, written when an image is published. `actions/attest` with `push-to-registry: true` writes it
  when the job has `artifact-metadata: write`; a private repository, which cannot attest, posts it to
  `orgs/<org>/artifacts/metadata/storage-record`
  ([OUT-14](../engineering-conventions/definitions/conventions/outputs/publishing-and-consuming.md#out-14)).
- **A deployment record**, posted by the deploy job to `orgs/<org>/artifacts/metadata/deployment-record`, with
  `logical_environment` set to the deployment environment's name (`production`, never `prod`), and posted again with
  `status: decommissioned` when the deployment is torn down
  ([GHA-53](../engineering-conventions/definitions/conventions/github-actions/releases-and-deployments.md#gha-53)).

```yaml
- name: Record the deployment
  env:
    GH_TOKEN: ${{ github.token }}   # the job grants artifact-metadata: write
    DIGEST: ${{ needs.publish.outputs.digest }}
  run: >-
    gh api -X POST "orgs/${GITHUB_REPOSITORY_OWNER}/artifacts/metadata/deployment-record"
    -f name=ghcr.io/your-org/api -f digest="${DIGEST}" -f version="${GITHUB_REF_NAME}"
    -f status=deployed -f logical_environment=production -f deployment_name=api
```

## Declare the interfaces you offer

When other repositories build or run against something yours defines, such as an OpenAPI document, event schemas or
a protobuf package, declare each surface as its own interface in the same file, with the output that delivers it, and
keep its files in `<product>/contracts/`:

```toml
[[outputs]]
id = "contracts"
kind = "bundle"
source = "api/contracts/"
publish_workflow = "release.yml"
location = "https://github.com/your-org/your-repo/releases"
docs = "api/contracts/README.md"

[[interfaces]]
id = "public-http"
format = "openapi"
definitions = ["api/contracts/openapi/public.json"]
delivered_by = "contracts"
compatibility = "gated"
```

Define `contracts:check`, `contracts:breaking` and `contracts:bundle` (and `contracts:generate` when code writes the
definitions), run the first two in your validate workflow, and build the bundle with its `release.json` in the
workflow that publishes it. The rules are the [interfaces](../engineering-conventions/definitions/conventions/interfaces/README.md)
topic.

## Record what each release carries

A release whose artifact another repository deploys carries a change manifest, `changes.json`, in its contracts
bundle ([decision 0045](decisions/0045-a-deployed-release-carries-its-change-manifest.md)). It lists every pull request
the release carries: when its first commit was written, when it opened and merged, whether the release notes list
it, and when the release pull request first carried it. The repository that deploys the release joins that with when
production finished, to measure each change's lead time. Write it in the release job while the release is still a
draft, before the bundle and its `release.json` are built:

```yaml
- name: Record the changes the release carries
  env:
    GH_TOKEN: ${{ steps.app_token.outputs.token }}   # reads the repository's contents and pull requests
    TAG: ${{ needs.release-please.outputs.tag_name }}
  run: conventions release changes --tag "$TAG" --out api/contracts/changes/changes.json
```

It reads the release from GitHub at its tag, through the GitHub CLI, and needs no clone: the release-please
configuration, for the package the tag releases; the package's previous tag; the commits between the two, and the
pull request each merged as; and the version's section of the package's changelog. A commit belongs to the package as
release-please decides it, by its pull request's files, or by its own when no pull request merged as it. So the
deploying repository can write the manifest of an older release with `--repository OWNER/NAME`, and gets what the
release job would have written. It asks GitHub once per commit, and tries a call that fails for a reason that can pass
(a network error, a 5xx, a 429 or a secondary rate limit) up to three more times, after 2, 4 and 8 seconds. The
repository is `--repository`, else `GITHUB_REPOSITORY`, else the origin remote.
The manifest goes to `--out`, relative to where the command runs, or to standard output, and its format is
`checks/schemas/change-manifest.schema.json`. Who opened each pull request is recorded by kind only: `agent` for a
coding agent's App, `dependency-bot` for Dependabot and Renovate, `automation` for any other App, `human` otherwise.
A tag that no release-please package releases, a changelog without the version's section, or a tagged commit that
merged no pull request stops it with exit status 2.

## Declare the interfaces you vendor

When your repository builds against another repository's interfaces, vendor the release into
`<product>/contracts/vendor/<repository>/<output>/`, with its `release.json` unchanged, and pin it in
`.repo/dependencies.toml`:

```toml
[[dependencies]]
repository = "platform-api"
output = "contracts"
interfaces = ["public-http"]
version = "0.36.1"
```

That file is the only place the pin lives: no `config/<repository>.ref`, no hand-kept lock. Packages and tools keep
their pins in their own manifests, at exact versions. Define `deps:check` and `deps:sync`, run `deps:check` in your
validate workflow, and run `deps:sync` yourself when the dependency's currency badge says it is behind. At runtime,
name what each environment binding reaches: `target = "platform-api#public-http"` for another service, or a
registered `capability` such as `postgresql`. The rules are the [dependencies](../engineering-conventions/definitions/conventions/dependencies/README.md)
topic and [EC-0020](../engineering-conventions/definitions/conventions/environment/env-schema.md).

## Read the requirement index

A tool that shows or links the requirements, such as an organization's architecture site, reads them from the
requirement index, `engineering-conventions/checks/data/index.json`, rather than parsing the convention documents. It
is the interface `engineering-conventions#requirements-index` ([decision
0049](decisions/0049-an-interface-names-the-standards-it-follows.md)): under `conventions.index`, each requirement by
its ID with its title, status, severity, `since`, convention, document path and anchor; each convention by its ID; the
profiles; and the vocabulary lists the checks read. A requirement's page is its document's path on the release's tag,
with the anchor: `https://github.com/musher-dev/engineering-conventions/blob/v<version>/engineering-conventions/<path>#<anchor>`.

The index is `gated`. A change that breaks a reader of it, a requirement ID removed or a term renamed, ships only in a
release marked breaking, and every release's bundle carries `release.json`, the release record that lists the index
with its SHA-256. Vendor it like any interface, at `<product>/contracts/vendor/engineering-conventions/engineering-conventions/`
with that record unchanged and the index at `checks/data/index.json`, and pin it:

```toml
[[dependencies]]
repository = "engineering-conventions"
output = "engineering-conventions"
interfaces = ["requirements-index"]
version = "0.9.13"
```

## Lint a site's copy

A repository that publishes a site, or whose kind is `website` or `documentation`, lints the site's copy with Vale
([EC-0038](../engineering-conventions/definitions/conventions/copy/public-copy.md)). Each release attaches a Vale
config package, `MusherProse.zip`, that installs the copy rules: the `MusherCopy` style, and `proselint`,
`write-good`, `Microsoft.Wordiness` and `Google.ExcessiveClaims`, each pinned to one release. Name it at the release
your mise configuration pins, and apply the styles to the site's sources:

```ini
# .config/prose/vale.ini
StylesPath = ../../.vale
MinAlertLevel = warning
# x-release-please-start-version
Packages = https://github.com/musher-dev/engineering-conventions/releases/download/v0.11.10/MusherProse.zip
# x-release-please-end

[formats]
svelte = html

[apps/site/src/**/*.{md,svelte}]
BasedOnStyles = MusherCopy, proselint, write-good
```

Vale installs the packages under `StylesPath`, relative to the config. Point it outside `.config/`, which holds
configuration and nothing downloaded, at a directory the repository ignores (`.vale/` here) and create it before
`vale sync` runs: without it, Vale syncs into a directory in your home instead. Vale matches a section's glob against
the path it is given, so run it from the repository root:

```yaml
lint:copy:
  desc: Lint the site's copy with Vale.
  cmds:
    - mkdir -p .vale
    - vale --config .config/prose/vale.ini sync
    - vale --config .config/prose/vale.ini apps/site/src
```

`conventions check` reports COPY-01 to COPY-03 on the config, and `conventions prose` runs `MusherCopy` from the
bundle, offline, over the sections that apply it.

The package checks general writing problems and placeholders, not a voice. Banned words, claims, tone and sentence
length are the site owner's to decide: write them as a Vale style in the site's repository, and add it to the same
`BasedOnStyles`.

## Without mise

Download the release tarball, verify it, and run its launcher with conftest and jq on PATH (and Vale for `prose`,
Spectral for `openapi`, hadolint for `hadolint`):

```sh
version=0.11.10  # x-release-please-version
gh release download "v${version}" -R musher-dev/engineering-conventions -p "engineering-conventions-${version}.tar.gz"
gh attestation verify "engineering-conventions-${version}.tar.gz" -R musher-dev/engineering-conventions \
  --signer-workflow musher-dev/engineering-conventions/.github/workflows/release.yml \
  --source-ref refs/heads/main
tar -xzf "engineering-conventions-${version}.tar.gz"
CONVENTIONS_NO_MISE=1 engineering-conventions/bin/conventions check
```

Releases up to 0.6.1 were attested by `publish.yml` from their tag: verify one of those with
`--signer-workflow musher-dev/engineering-conventions/.github/workflows/publish.yml --source-ref "refs/tags/v${version}"`.
Later releases are attested by `release.yml` in the run that cut them, on the default branch
([decision 0017](decisions/0017-releases-from-drafts.md)).

With no mise pin, the pin is `conventions.version` in the declaration; ADOPT-08 reports a declaration that names a
different release from the one being run. The release also attaches the Vale style alone, as `MusherConventions.zip`,
for a repository that runs Vale itself, and the copy rules' Vale config package, `MusherProse.zip`.

## Delegated checks

GHA-33 is delegated to actionlint and zizmor, and COMM-06 to OpenSSF Scorecard, which `conventions check` does not
run. Pin them in `.config/mise/config.toml` beside the conventions and run them in the repository's own validation:

```sh
actionlint
zizmor --min-severity medium --persona regular .github/
scorecard --local . --checks Security-Policy --format json   # COMM-06 passes at a score of 10
```

IMAGE-06 is delegated to hadolint. A repository with a Dockerfile, a dev container's included, pins
`aqua:hadolint/hadolint`, keeps its configuration in `.config/docker/hadolint.yaml`, and lints every Dockerfile with it
in its pre-commit hook and in validation (IMAGE-07 to IMAGE-10):

```sh
conventions hadolint      # every Dockerfile, with .config/docker/hadolint.yaml
```

Each image's files live in a `docker/` directory beside what it builds, with BuildKit's `<Dockerfile>.dockerignore`
beside the Dockerfile ([EC-0039](../engineering-conventions/definitions/conventions/container-images/image-layout.md)),
so the build names the Dockerfile: `docker build -f platform-api/docker/Dockerfile platform-api`.

OAS-01 is delegated to Spectral. A repository that declares an `openapi` interface keeps its own ruleset in
`.config/openapi/spectral.yaml`, extending Spectral's `spectral:oas` and the OWASP API security ruleset at an exact
release, and lints its documents with it in validation (OAS-02, OAS-03):

```yaml
# .config/openapi/spectral.yaml
extends:
  - spectral:oas
  - https://unpkg.com/@stoplight/spectral-owasp-ruleset@2.0.1/dist/ruleset.mjs
```

```sh
conventions openapi --ruleset .config/openapi/spectral.yaml
```

With no files named, it lints every document the `openapi` interfaces in `.repo/outputs.toml` cover; running
`spectral lint --ruleset .config/openapi/spectral.yaml` directly is as good. Add the repository's own API-design rules
to the same ruleset, and turn a rule off there, or for one place in its `overrides`, with the reason beside it
([EC-0037](../engineering-conventions/definitions/conventions/openapi/openapi-documents.md)).

COMM-11 is delegated to GitHub. Whether a CODEOWNERS owner exists and has write access depends on the organization,
not the repository, so `conventions check` cannot see it. `conventions codeowners` asks GitHub's CODEOWNERS errors
API through the GitHub CLI and prints each error as a COMM-11 finding, in the same report, `--output json` and
`--fail-on` as `conventions check`
([decision 0041](decisions/0041-github-judges-codeowners-owners.md)). Run it in validation against the pull request's
head, with the job's token; `contents: read` is all it needs, and the runner images include `gh`:

```yaml
- name: Check every CODEOWNERS owner resolves on GitHub
  env:
    GH_TOKEN: ${{ github.token }}
    REF: ${{ github.event.pull_request.head.sha || github.sha }}
  run: conventions codeowners --ref "$REF" --fail-on warning
```

It reads the repository from `GITHUB_REPOSITORY`, or from `--repository OWNER/NAME`, and checks the default branch
when no `--ref` is given. Run it in a job that a cache never skips: a team renamed in the organization breaks the file
without any commit.

## Reading the report

The report has one block per requirement, errors first, then a summary:

```text
GHA-07  warning  1 finding
A workflow's name is its filename stem in Title Case
https://github.com/musher-dev/engineering-conventions/blob/vX.Y.Z/engineering-conventions/definitions/conventions/github-actions/workflow-files.md#gha-07
  .github/workflows/validate.yml
    name "CI" should be "Validate": a workflow's name is its filename stem in Title Case

1 warning, 0 errors in 1 requirement.
Warnings do not fail the check; --fail-on warning makes them fail.
```

| Part | Meaning |
| --- | --- |
| `GHA-07` | The requirement ID; search for it, or waive it by this ID |
| `warning` | The effective severity under the repository's profile |
| The title | What the requirement asks for |
| The URL | The requirement's section in the pinned release, with the reasoning and examples |
| An indented path | A file to change, relative to the repository root |
| A message under it | What to change in that file. It is enough to act on without the link |

With `--output json`, each finding is one object with the same parts.

**A file that does not parse.** A workflow, action, ruleset, declaration or mise configuration that is not valid YAML,
JSON or TOML cannot be checked at all: conftest stops with a parse error naming the file. Fix the syntax and run
again. A `devcontainer.json` or Dockerfile is parsed before the check ([decision 0015](decisions/0015-the-runner-reads-what-conftest-cannot-select.md)),
so one that does not parse is reported as a `PARSE` error and the rest of the repository is still checked.

**Fixtures.** Directories of test fixtures, such as sample repositories or files that are invalid on purpose, are
declared so the checks do not read them as the repository's own. This is for fixtures only. It does not expire, and a
finding in code you ship needs a waiver:

```toml
[paths]
fixtures = ["tests/fixtures/**"]
```

**Decision records elsewhere.** The DEC checks read decision records from `docs/decisions/`, one `NNNN-slug.md`
file each, and stay silent in a repository without them. A repository that keeps them in another directory, or as one
directory per record for a documentation site, declares where
([EC-0021](../engineering-conventions/definitions/conventions/decisions/decision-records.md#where-the-records-are)):

```toml
[decisions]
path = "docs/site/adrs"
form = "directory"
page = "+page.md"
```

**Decision records that keep another form.** Two differences last, so they are declared rather than waived: records
accepted before the required sections, which are not edited, and metadata in a form other than frontmatter that a check
of the repository's own holds
([EC-0021](../engineering-conventions/definitions/conventions/decisions/decision-records.md#records-that-keep-another-form)):

```toml
[decisions]
sections_since = "0088"                  # DEC-05 and DEC-06 apply from this record on
metadata_checked_by = "task check:adr"   # holds what DEC-02 and DEC-04 would
```

**Fix filenames before names.** A workflow's `name:` (GHA-07), the workflow prefix of a required-check job (GHA-12) and
an action's `name:` (GHA-22) are derived from a filename or directory. While GHA-01, GHA-05, GHA-20 or GHA-21 asks for a
file to be renamed, the derived-name checks wait, so a first run can show fewer name findings than the second. Rename
files first, then fix the names the next run reports.

**No rulesets, no required-check findings.** GHA-15, GHA-16 and GHA-32 compare the workflows with the required
status checks in `.github/rulesets/*.json` when a repository still commits one. The organization's rulesets in
`musher-dev/.github-private` require each repository's `Validate / Required`, and are checked there.

## Waivers

When a repository cannot meet a requirement yet, it records a waiver in its declaration rather than ignoring the
finding:

```toml
[[waivers]]
requirement = "GHA-32"
paths = [".github/workflows/validate-docs.yml"]
reason = "The docs workflow keeps its paths filter until its jobs move into validate-repository.yml."
tracking = "https://github.com/your-org/your-repo/issues/1"
expires = "2026-12-31"
```

Quote the date. An unquoted `expires = 2026-12-31` is a TOML date rather than a string, and ADOPT-02 reports it.

A waiver needs a reason of at least 20 characters, a tracking issue URL and an expiry at most 180 days away. It
suppresses matching findings until the expiry date; after that, the findings return along with an ADOPT-03 finding.
Waivers may share a tracking issue. Point them at the one follow-up issue of the pull request that added them, with
each waived requirement on its checklist, or at an open issue that already covers the work, rather than opening an
issue per waiver.
A waiver that matches nothing is reported as stale (ADOPT-06). `ADOPT` requirements cannot be waived, and neither can
a requirement whose section says `Waivable: no`, such as COMM-09; ADOPT-06 reports a waiver that names one. The full
rules are in [EC-0001](../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md).

To review them, `conventions waivers` lists each waiver with its expiry, how many days remain, its tracking URL and
the paths it covers. With `--check-tracking` it also asks the GitHub CLI (`gh`, signed in) for the state of each
tracking issue or pull request, and exits 1 when any is closed or merged: the work the waiver waits on is done or
dropped, so remove the waiver or track what remains. A tracking URL that is not a GitHub issue or pull request is
listed but not checked.

```sh
conventions waivers                    # offline: the declaration and today's date only
conventions waivers --check-tracking   # also reads each tracking issue's state with gh
```

Only `--check-tracking` reaches the network. `conventions check` never does, so its findings depend on the
repository and the date alone.

## Adopt in stages

An established repository usually meets some families of requirements long before others. To make CI block on the
families it has cleaned up, while it still sees everything else, list those families in an `[adoption]` table:

```toml
[adoption]
enforce = ["ADOPT", "REPO", "OUT", "GHA"]
tracking = "https://github.com/your-org/your-repo/issues/2"
expires = "2027-01-31"
```

Until `expires`, only findings in the listed families count toward `--fail-on`. `ADOPT` findings and files that do not
parse always count. Every other finding is still printed, marked `not enforced`: the text report says
`warning (not enforced)` on the requirement's block and counts those findings in its summary, `--output json` sets
`"enforced": false`, and conftest's formats carry the mark in each message. So CI can run
`conventions check --fail-on warning` from the first day.

Adopting another family is one line: add it to `enforce` in the pull request that fixes its findings, or that retires
the local check it replaces. Delete the table once every family is enforced. Like a waiver, a staged adoption lasts
at most 180 days. When it expires, every family is enforced again and ADOPT-11 reports it. A family a later release
adds is not enforced until you list it. The rules are in
[EC-0001](../engineering-conventions/definitions/conventions/adoption/conventions-declaration.md#staged-adoption), and
[`examples/staged-consumer`](../engineering-conventions/examples/staged-consumer/) is a worked example.

## Upgrading

When the `engineering-conventions` badge says a release is out, change the version in `.config/mise/config.toml` and
run `mise lock`, or accept Renovate's pull request that does. Read
the release notes first: what each kind of release can change is in [versioning](versioning.md).

### Upgrading past 0.11.10

A waiver of DEC-02, DEC-04, DEC-05 or DEC-06 for a difference that will never be fixed can go: declare it with
`sections_since` or `metadata_checked_by` in `[decisions]`
([EC-0021](../engineering-conventions/definitions/conventions/decisions/decision-records.md#records-that-keep-another-form)).
Remove the waiver in the same pull request, or ADOPT-06 reports it. Nothing new is reported otherwise.

### Upgrading past 0.11.5

Decision records in `docs/adr/` are now checked when `docs/decisions/` holds none
([EC-0021](../engineering-conventions/definitions/conventions/decisions/decision-records.md#where-the-records-are)).
They were skipped silently, so a repository that keeps them there can see DEC-01 to DEC-07 for the first time, as
warnings. In the pull request that upgrades, fix what they report. Declare a difference that lasts
([above](#upgrading-past-01110)), and waive one that will be fixed, with `paths = ["docs/adr/**"]`.

### Upgrading to 0.11.0

0.11.0 retires the dev container requirements and reads every compose file
([decision 0051](decisions/0051-dev-containers-are-governed-in-one-repository.md)). In one pull request:

1. Bind each port a compose file publishes to `127.0.0.1` (IMAGE-14), or waive it for a file that runs on a server. The
   `infrastructure` profile does not check it.
2. Give each compose service's image a fixed tag or a digest (IMAGE-13).
3. Rename a waiver of DEVC-11, DEVC-12 or DEVC-16 to IMAGE-13, IMAGE-14 or IMAGE-15. Delete a waiver of any other DEVC
   requirement, TOOL-08 or ENVS-15; it suppresses nothing.

A specification can now declare its text as an interface with `format = "document"`.

### Upgrading to 0.10.0

0.10.0 moves a repository's GitHub identity and protection to `musher-dev/.github-private`
([decision 0050](decisions/0050-identity-and-protection-are-governed-where-created.md)). In one pull request:

1. Set `profile` in `.repo/conventions.toml` to the `kind` that `.repo/repository.toml` declares, unless it is
   `base-repo`. Move its `[layout]` table there too, and `visibility` or `component` if it sets them.
2. Delete `.repo/repository.toml`. Until it is gone, its `kind`, `[layout]`, `visibility` and `component` are still
   read, and ADOPT-12 reports it.
3. Delete `.github/rulesets/*.json`: the organization's rulesets protect the default branch and release tags. Keep
   `.github/CODEOWNERS`.
4. Delete any waiver of REPO-01 to REPO-13, BRANCH-01 to BRANCH-04, REL-12 or REL-13. Those requirements are retired;
   a waiver of one suppresses nothing and is not reported, so removing it is tidying, not a fix.
