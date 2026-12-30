# Decisions

Architecture decision records for this repository: why it exists, how it checks conventions, how it is released and
consumed, and why the vocabulary is what it is. Each record follows [MADR](https://adr.github.io/madr/) and the
decision-record convention this repository publishes,
[EC-0021](../../engineering-conventions/definitions/conventions/decisions/decision-records.md), with YAML
frontmatter validated by [`decision.schema.json`](../../engineering-conventions/checks/schemas/decision.schema.json).

These records govern this repository. The conventions it publishes are in
[`engineering-conventions/definitions/conventions/`](../../engineering-conventions/definitions/conventions/);
decisions about why Musher exists and what it designs are in `musher-dev/pelorus`.

| ID | Decision | Status |
| --- | --- | --- |
| [0000](0000-charter.md) | Charter: the home of shared engineering conventions, and what it does not own | accepted |
| [0001](0001-validation-engines.md) | Conventions are checked with Conftest and Rego, JSON Schema and Vale | accepted |
| [0002](0002-authority-and-migration.md) | A convention names its authority, and ownership moves in one change | accepted |
| [0003](0003-public-visibility-and-consumption.md) | The repository is public, and consumers vendor a verified, tagged bundle | accepted |
| [0004](0004-identifiers-and-diagnostic-urls.md) | Conventions and requirements have permanent IDs, and every diagnostic links to one | accepted |
| [0005](0005-status-severity-and-versioning.md) | Requirements start as warnings, and a release's version says what it can break | accepted |
| [0006](0006-github-actions-naming-vocabulary.md) | GitHub Actions units are named for responsibility, result and capability | accepted |
| [0007](0007-terminology-and-generated-artifacts.md) | Terminology is structured data, and generated artifacts are committed | accepted |
| [0008](0008-repository-layout.md) | The product lives in a nested directory, and that directory is the bundle | superseded by 0009 |
| [0009](0009-definitions-and-checks.md) | The product separates what is defined from what checks it | accepted |
| [0010](0010-outputs-declaration.md) | A repository declares the outputs it publishes in .repo/outputs.yaml (TOML since 0011) | accepted |
| [0011](0011-declarations-are-toml.md) | The .repo/ declarations are TOML | accepted |
| [0012](0012-repository-names.md) | A repository is named `<system>-<component>`, from a registered system | accepted |
| [0013](0013-identity-declaration.md) | A repository declares its identity in .repo/repository.toml, and its kind selects its profile | accepted |
| [0014](0014-release-workflows-may-publish.md) | A release workflow may publish what it releases | accepted |
| [0015](0015-the-runner-reads-what-conftest-cannot-select.md) | The runner reads what conftest cannot select | accepted |
| [0016](0016-adopted-rules-get-new-families.md) | Rules adopted from other repositories get new families, and keep their old IDs as aliases | accepted |
| [0017](0017-releases-from-drafts.md) | Repositories release with release-please from a draft, and tag vX.Y.Z or \<component\>/vX.Y.Z | accepted |
| [0018](0018-a-site-is-an-output.md) | A site is an output, and a deploy workflow may publish it | accepted |
| [0019](0019-staged-adoption.md) | A repository may adopt the conventions one family at a time, for a limited time | accepted |
| [0020](0020-dev-container-files-get-their-own-family.md) | Dev container files get their own family, and the scaffold is consumed by pinning an image | superseded by 0051 |
| [0021](0021-notify-and-sync-join-the-token-sets.md) | A notification workflow is notify, a syncing action is sync, and action synonyms are terminology | accepted |
| [0022](0022-interfaces-and-dependencies.md) | A repository declares the interfaces it offers and the dependencies it vendors, and a binding names what it reaches | accepted |
| [0023](0023-openapi-documents-delegate-to-spectral.md) | OpenAPI documents are linted by Spectral's own OpenAPI and OWASP rulesets, from each repository's ruleset | accepted |
| [0024](0024-copy-rules-adopt-vale-packages.md) | Copy rules adopt published Vale packages, leave voice to the site's owner, and ship as a Vale config package | accepted |
| [0025](0025-commit-messages-delegate-to-committed.md) | Commit messages are checked by committed, against one configuration in .config/commits/ | accepted |
| [0026](0026-the-environment-contract-is-derived.md) | The environment contract is derived from env.schema.yaml, declares runtime ranges, and names bindings after their reader | accepted |
| [0027](0027-data-units-and-fetched-dependencies.md) | Data documents and systemd units are interface formats, a dependency may be fetched, and a gated break is marked, not numbered | accepted |
| [0028](0028-agents-md-is-the-project-memory.md) | AGENTS.md is the project memory, and no CLAUDE.md is committed | accepted |
| [0029](0029-the-local-environment-file-is-generated.md) | A developer's local .env is generated from the environment schema and never committed | accepted |
| [0030](0030-container-images-live-in-docker-directories.md) | Container images live in docker/ directories with their own ignore files, and hadolint lints every Dockerfile | accepted |
| [0031](0031-the-default-branch-is-protected.md) | The default branch is protected by a committed ruleset with a review gate, and every repository has a CODEOWNERS | accepted |
| [0032](0032-every-dependency-ecosystem-has-an-updater.md) | Every dependency ecosystem a repository pins has Renovate or Dependabot proposing its updates | accepted |
| [0033](0033-a-declaration-is-versioned-by-its-reader.md) | A declaration carries a format version only when a reader outside its release reads it, and contracts stay with the product | accepted |
| [0034](0034-deployment-environments-have-one-name.md) | Deployment environments have one name, and reach a process only as MUSHER_ENVIRONMENT | accepted |
| [0035](0035-published-and-deployed-artifacts-are-recorded.md) | What a repository publishes and deploys is recorded in GitHub's linked artifacts | accepted |
| [0036](0036-ownership-moves-out-of-company-and-platform.md) | musher-dev/company's ownership moves to the repositories that hold it, the governance words are defined here, and the org graph is assembled in musher-dev/pelorus | accepted |
| [0037](0037-the-scaffolds-general-rules-move-here.md) | The dev container scaffold's general rules move here, and a stack is named by its directory | accepted |
| [0038](0038-config-concerns-and-tool-strictness.md) | A .config/ concern names the files its tool reads, and every tool's configuration starts from its preset | accepted |
| [0039](0039-each-tool-runs-from-one-wrapper.md) | Each tool runs from one internal wrapper task, and a cached task lists every input it has | accepted |
| [0040](0040-a-job-skips-on-proof-of-an-identical-passing-run.md) | A job skips on proof of an identical passing run, behind a kill switch | accepted |
| [0041](0041-github-judges-codeowners-owners.md) | GitHub judges whether CODEOWNERS owners resolve, through its own command | accepted |
| [0042](0042-dependency-currency-is-shown-not-proposed.md) | Dependency currency is shown as README badges, not proposed as a pull request per release | accepted |
| [0043](0043-a-newer-major-always-shows-on-a-currency-badge.md) | A newer major always shows on a currency badge, and the badge workflow reads with either App | accepted |
| [0044](0044-source-code-behaviour-is-a-topic-of-its-own.md) | Conventions about what source code does live in a source-code topic, with a family per concern | accepted |
| [0045](0045-a-deployed-release-carries-its-change-manifest.md) | A release another repository deploys carries its change manifest, written while it is a draft | proposed |
| [0046](0046-kept-repository-names.md) | A few organization-wide repositories keep a single-token name, from a reviewed list in EC-0010 | accepted |
| [0047](0047-a-steps-name-carries-its-phase.md) | A step's name carries its phase, through a closed dictionary of verbs | proposed |
| [0048](0048-the-runner-finds-hosts-under-a-declared-domain.md) | The runner finds the hosts under a declared domain in every text file | proposed |
| [0049](0049-an-interface-names-the-standards-it-follows.md) | An interface names the standards it follows, the requirement index is an interface, and an API is named apart from its surface | proposed |
| [0050](0050-identity-and-protection-are-governed-where-created.md) | GitHub identity and protection are governed where they are created | accepted |
| [0051](0051-dev-containers-are-governed-in-one-repository.md) | Dev containers are governed in the one repository that keeps one | accepted |
| [0052](0052-the-developers-schema-may-live-at-the-root.md) | The developer's environment schema may live at the root | accepted |
| [0053](0053-a-dockerfile-needs-no-updater.md) | A Dockerfile needs no automatic updater | accepted |
| [0054](0054-a-release-pull-request-merges-itself.md) | A release pull request merges itself once its checks pass, unless someone holds it | accepted |
| [0055](0055-pins-move-in-one-pull-request-that-merges-itself.md) | A repository's pins move in one pull request that merges itself | accepted |
| [0056](0056-packages-that-pin-each-other-release-as-a-set.md) | Packages release from their own pull requests, and those that pin each other release as a set | accepted |
| [0057](0057-lasting-differences-in-decision-records-are-declared.md) | Lasting differences in a repository's decision records are declared, not waived | accepted |

## Writing a decision

Copy [`template.md`](template.md) to the next unused number, fill it in, and add a row above. Numbers are never
reused. A decision that changes an earlier one supersedes it: the new record lists the old one in `supersedes`, and
the old record's status becomes `superseded` with `superseded_by` set. The old file is kept. A decision that changes
only part of an earlier one lists it in `amends`, and the earlier record gains `amended_by`.

A decision needs an `## Enforcement` section that names the check which holds it, or says `review-only` and what a
reviewer looks for.
