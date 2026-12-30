# Changelog

## [0.11.11](https://github.com/musher-dev/engineering-conventions/compare/v0.11.10...v0.11.11) (2026-12-30)


### Features

* **conventions:** declare lasting differences in decision records ([#239](https://github.com/musher-dev/engineering-conventions/issues/239)) ([c1630b8](https://github.com/musher-dev/engineering-conventions/commit/c1630b8d7714dd416076a93d7f08eaf8c2466b4b))

## [0.11.10](https://github.com/musher-dev/engineering-conventions/compare/v0.11.9...v0.11.10) (2026-12-28)


### Features

* **ci:** close a pin pull request that has nothing left to move ([#236](https://github.com/musher-dev/engineering-conventions/issues/236)) ([e1c8a11](https://github.com/musher-dev/engineering-conventions/commit/e1c8a116679297e6721f27c7d7269da97b2830ae))

## [0.11.9](https://github.com/musher-dev/engineering-conventions/compare/v0.11.8...v0.11.9) (2026-12-28)


### Bug Fixes

* **ci:** let the undeclared pins' command read its producers ([#234](https://github.com/musher-dev/engineering-conventions/issues/234)) ([1b6d27e](https://github.com/musher-dev/engineering-conventions/commit/1b6d27edd496b36b555a84c3adb3886a379e2bba))

## [0.11.8](https://github.com/musher-dev/engineering-conventions/compare/v0.11.7...v0.11.8) (2026-12-28)


### Features

* **ci:** let a pin's sync install [@musher-dev](https://github.com/musher-dev) packages ([#232](https://github.com/musher-dev/engineering-conventions/issues/232)) ([ad27dde](https://github.com/musher-dev/engineering-conventions/commit/ad27dde8a40269dddb6917bee92c1ff65ab07485))

## [0.11.7](https://github.com/musher-dev/engineering-conventions/compare/v0.11.6...v0.11.7) (2026-12-28)


### Features

* **ci:** move the pins a declaration cannot hold, too ([#230](https://github.com/musher-dev/engineering-conventions/issues/230)) ([22e9f95](https://github.com/musher-dev/engineering-conventions/commit/22e9f954ede6ba9a8bd5fb04a651615a7c8bc601))

## [0.11.6](https://github.com/musher-dev/engineering-conventions/compare/v0.11.5...v0.11.6) (2026-12-28)


### Features

* **conventions:** check decision records kept in docs/adr ([#226](https://github.com/musher-dev/engineering-conventions/issues/226)) ([977fa4e](https://github.com/musher-dev/engineering-conventions/commit/977fa4e0aace1a112532678730b090c45c4f5d42))


### Bug Fixes

* **conventions:** accept packages that release as one set, REL-06 ([#224](https://github.com/musher-dev/engineering-conventions/issues/224)) ([9459d12](https://github.com/musher-dev/engineering-conventions/commit/9459d120eb2fbe9c69ad8986f0f16b3866314ac4))
* **conventions:** accept the required title job by name, GHA-12 ([#225](https://github.com/musher-dev/engineering-conventions/issues/225)) ([727d507](https://github.com/musher-dev/engineering-conventions/commit/727d5074101f666d2177a5b4f3225027098ad868))
* **conventions:** retire the stack rules, ENVS-32 to ENVS-34 ([#227](https://github.com/musher-dev/engineering-conventions/issues/227)) ([0f9850b](https://github.com/musher-dev/engineering-conventions/commit/0f9850b51a39a9961ae3a79f4df4fb02010c6bb4))

## [0.11.5](https://github.com/musher-dev/engineering-conventions/compare/v0.11.4...v0.11.5) (2026-12-27)


### Features

* **ci:** move pins in one pull request that merges itself ([#220](https://github.com/musher-dev/engineering-conventions/issues/220)) ([02278b2](https://github.com/musher-dev/engineering-conventions/commit/02278b295d6987a7abe68625781ffad59392ac6a))

## [0.11.4](https://github.com/musher-dev/engineering-conventions/compare/v0.11.3...v0.11.4) (2026-12-27)


### Features

* **ci:** let a release pull request merge itself ([#219](https://github.com/musher-dev/engineering-conventions/issues/219)) ([6ad0b44](https://github.com/musher-dev/engineering-conventions/commit/6ad0b44eb95f897872ea5d898a7b65e991179668))

## [0.11.3](https://github.com/musher-dev/engineering-conventions/compare/v0.11.2...v0.11.3) (2026-12-26)


### Bug Fixes

* **conventions:** retire the Dockerfile updater rule, DEPS-12 ([#216](https://github.com/musher-dev/engineering-conventions/issues/216)) ([ca783b1](https://github.com/musher-dev/engineering-conventions/commit/ca783b154e5eb5d49921c07c9c06221ac880016f))

## [0.11.2](https://github.com/musher-dev/engineering-conventions/compare/v0.11.1...v0.11.2) (2026-12-23)


### Features

* **terminology:** register the chat-messaging runtime capability ([#208](https://github.com/musher-dev/engineering-conventions/issues/208)) ([5d2895a](https://github.com/musher-dev/engineering-conventions/commit/5d2895ac0f8c3937e997b4c71a627f781814648b)), closes [#207](https://github.com/musher-dev/engineering-conventions/issues/207)

## [0.11.1](https://github.com/musher-dev/engineering-conventions/compare/v0.11.0...v0.11.1) (2026-12-22)


### Features

* **conventions:** allow the developer's environment schema at the root ([#213](https://github.com/musher-dev/engineering-conventions/issues/213)) ([295e6f2](https://github.com/musher-dev/engineering-conventions/commit/295e6f233f3f46812cb18eb6a972f9d850d0a88a))

## [0.11.0](https://github.com/musher-dev/engineering-conventions/compare/v0.10.1...v0.11.0) (2026-12-22)


### ⚠ BREAKING CHANGES

* **conventions:** the DEVC requirements, TOOL-08 and ENVS-15 are retired. Rename waivers of DEVC-11, DEVC-12 and DEVC-16 to IMAGE-13, IMAGE-14 and IMAGE-15 (docs/consuming.md, "Upgrading to 0.11.0").

### Features

* **conventions:** retire dev container rules, check compose files ([#209](https://github.com/musher-dev/engineering-conventions/issues/209)) ([f5298dd](https://github.com/musher-dev/engineering-conventions/commit/f5298ddce985d079e9f0d39bbd28994f4d62158d))

## [0.10.1](https://github.com/musher-dev/engineering-conventions/compare/v0.10.0...v0.10.1) (2026-12-16)


### Features

* **terminology:** register the bot-detection runtime capability ([#204](https://github.com/musher-dev/engineering-conventions/issues/204)) ([1c412fd](https://github.com/musher-dev/engineering-conventions/commit/1c412fd7f165b9ac1d424f3194401377405ebb6d))

## [0.10.0](https://github.com/musher-dev/engineering-conventions/compare/v0.9.13...v0.10.0) (2026-12-14)


### ⚠ BREAKING CHANGES

* **conventions:** requirements are retired, the identity declaration's schema is removed and REPO-14 now reads [layout] from .repo/conventions.toml. Set profile and [layout] there, then delete .repo/repository.toml and .github/rulesets/*.json (docs/consuming.md, "Upgrading to 0.10.0").

### Features

* **conventions:** govern GitHub identity and protection where they are created ([#198](https://github.com/musher-dev/engineering-conventions/issues/198)) ([c070851](https://github.com/musher-dev/engineering-conventions/commit/c07085117158fa1f055da02b815433ca9770a4d2))

## [0.9.13](https://github.com/musher-dev/engineering-conventions/compare/v0.9.12...v0.9.13) (2026-12-14)


### Features

* **conventions:** name APIs and the standards an interface follows ([#196](https://github.com/musher-dev/engineering-conventions/issues/196)) ([4e43c70](https://github.com/musher-dev/engineering-conventions/commit/4e43c707b2a74ac76cd02a05fd53bb0f47a900d8))

## [0.9.12](https://github.com/musher-dev/engineering-conventions/compare/v0.9.11...v0.9.12) (2026-12-12)


### Features

* **conventions:** report hosts under a domain that are not declared ([#188](https://github.com/musher-dev/engineering-conventions/issues/188)) ([59f6303](https://github.com/musher-dev/engineering-conventions/commit/59f63039a1c3e99e1d0e173af124c7807a1a50c0))


### Bug Fixes

* **conventions:** mark the hostname requirements as since 0.9.12 ([#194](https://github.com/musher-dev/engineering-conventions/issues/194)) ([e62c3b3](https://github.com/musher-dev/engineering-conventions/commit/e62c3b35bfad6a0662ee263498d62168ab1a5864))

## [0.9.11](https://github.com/musher-dev/engineering-conventions/compare/v0.9.10...v0.9.11) (2026-12-12)


### Features

* **conventions:** let the badges workflow run in a key's environment ([#190](https://github.com/musher-dev/engineering-conventions/issues/190)) ([437a959](https://github.com/musher-dev/engineering-conventions/commit/437a9598395ed36c793dfc429b1620c6822c7987))

## [0.9.10](https://github.com/musher-dev/engineering-conventions/compare/v0.9.9...v0.9.10) (2026-12-07)


### Features

* **conventions:** name every step with a verb that carries its phase ([#185](https://github.com/musher-dev/engineering-conventions/issues/185)) ([5a8ebbe](https://github.com/musher-dev/engineering-conventions/commit/5a8ebbe8b916e0cdbf0f79f4afb35ba5c6968faf))

## [0.9.9](https://github.com/musher-dev/engineering-conventions/compare/v0.9.8...v0.9.9) (2026-12-03)


### Features

* **conventions:** accept a gcs state prefix in TOFU-01 ([#180](https://github.com/musher-dev/engineering-conventions/issues/180)) ([0781bd4](https://github.com/musher-dev/engineering-conventions/commit/0781bd4b24fc8415735e23f7bb11e1bdc156a8e5)), closes [#179](https://github.com/musher-dev/engineering-conventions/issues/179) [#178](https://github.com/musher-dev/engineering-conventions/issues/178)
* **conventions:** check what each Dependabot directory holds (DEPS-18, DEPS-19) ([#157](https://github.com/musher-dev/engineering-conventions/issues/157)) ([5181802](https://github.com/musher-dev/engineering-conventions/commit/5181802e7ce03b2c57fc2ab6e8cf3b389b4529f7))
* **conventions:** give each closed issue its own keyword (COMMIT-07) ([#165](https://github.com/musher-dev/engineering-conventions/issues/165)) ([bdf5973](https://github.com/musher-dev/engineering-conventions/commit/bdf597344c7cf0b5857910df79bb996e7354e218))
* **conventions:** say whether each site may be indexed (SITE family) ([#176](https://github.com/musher-dev/engineering-conventions/issues/176)) ([36ccfef](https://github.com/musher-dev/engineering-conventions/commit/36ccfeff0a89049bc17a64091324f75d4a3721a1)), closes [#175](https://github.com/musher-dev/engineering-conventions/issues/175)


### Bug Fixes

* **conventions:** accept a reviewed list of kept names in REPO-08 ([#133](https://github.com/musher-dev/engineering-conventions/issues/133)) ([157a8a3](https://github.com/musher-dev/engineering-conventions/commit/157a8a37f04e703a12a2455e451f1abd97d8e4ff)), closes [#132](https://github.com/musher-dev/engineering-conventions/issues/132)
* **release:** rebuild the release pull request after every merge ([#181](https://github.com/musher-dev/engineering-conventions/issues/181)) ([845d7d0](https://github.com/musher-dev/engineering-conventions/commit/845d7d0f1ce6d781e194315379366696c430dc15))

## [0.9.8](https://github.com/musher-dev/engineering-conventions/compare/v0.9.7...v0.9.8) (2026-11-25)


### Features

* **conventions:** write a release's change manifest for lead time ([#159](https://github.com/musher-dev/engineering-conventions/issues/159)) ([0a96d4d](https://github.com/musher-dev/engineering-conventions/commit/0a96d4d3fdbe0be7a0d2fb7af7d879442b92aa4f))

## [0.9.7](https://github.com/musher-dev/engineering-conventions/compare/v0.9.6...v0.9.7) (2026-11-18)


### Features

* **conventions:** give mise a token after jdx/mise-action (GHA-55) ([#149](https://github.com/musher-dev/engineering-conventions/issues/149)) ([8eb52c0](https://github.com/musher-dev/engineering-conventions/commit/8eb52c03494afcafe2966a0c214874afcaa31f11))

## [0.9.6](https://github.com/musher-dev/engineering-conventions/compare/v0.9.5...v0.9.6) (2026-11-18)


### Features

* **conventions:** add the source-code topic: status, retries, trust ([#147](https://github.com/musher-dev/engineering-conventions/issues/147)) ([c223235](https://github.com/musher-dev/engineering-conventions/commit/c223235ef90ba0102be62bca54930e5ab2ab77e2))

## [0.9.5](https://github.com/musher-dev/engineering-conventions/compare/v0.9.4...v0.9.5) (2026-11-15)


### Features

* **conventions:** show a newer major on badges and read with either app ([#141](https://github.com/musher-dev/engineering-conventions/issues/141)) ([8c48aea](https://github.com/musher-dev/engineering-conventions/commit/8c48aea86633a4ebbb048070f44b2277a5019366))

## [0.9.4](https://github.com/musher-dev/engineering-conventions/compare/v0.9.3...v0.9.4) (2026-11-15)


### Features

* **conventions:** show dependency currency as badges, not bump PRs ([#138](https://github.com/musher-dev/engineering-conventions/issues/138)) ([a2998ab](https://github.com/musher-dev/engineering-conventions/commit/a2998abc8916e25de50cb2e377defc6d7f3f29f4))

## [0.9.3](https://github.com/musher-dev/engineering-conventions/compare/v0.9.2...v0.9.3) (2026-10-24)


### Features

* **conventions:** ask GitHub whether CODEOWNERS owners resolve (COMM-11) ([641b3bf](https://github.com/musher-dev/engineering-conventions/commit/641b3bf41c04133f798abb145111c40b4cf9f755))
* **conventions:** ban the CODEOWNERS catch-all; no waiver lifts COMM-09 ([641b3bf](https://github.com/musher-dev/engineering-conventions/commit/641b3bf41c04133f798abb145111c40b4cf9f755))
* **conventions:** register terraform as a .config/ concern ([641b3bf](https://github.com/musher-dev/engineering-conventions/commit/641b3bf41c04133f798abb145111c40b4cf9f755))

## [0.9.2](https://github.com/musher-dev/engineering-conventions/compare/v0.9.1...v0.9.2) (2026-10-24)


### Features

* **checks:** read the Taskfiles in taskfiles/tools/ ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))
* **conventions:** add TASK-25 to TASK-28 and HOOKS-15 for tool wrappers ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))
* **conventions:** forbid a CODEOWNERS catch-all and dead paths ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))
* **conventions:** key .config/ concerns on the files a tool reads ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))
* **conventions:** set a strictness floor for tool configuration ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))


### Bug Fixes

* **checks:** let a tool wrapper's include set internal under TASK-20 ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))
* **conventions:** judge only stack ports in DEVC-21; date to 0.9.1 ([#115](https://github.com/musher-dev/engineering-conventions/issues/115)) ([479e047](https://github.com/musher-dev/engineering-conventions/commit/479e047c1c084e16ea56eea1916650f3457e8b34))
* **conventions:** name .config/prose/vale.ini in the COPY message ([4265dfe](https://github.com/musher-dev/engineering-conventions/commit/4265dfe0a478417b497c00b41ec59a34ac9c0b18))

## [0.9.1](https://github.com/musher-dev/engineering-conventions/compare/v0.9.0...v0.9.1) (2026-10-15)


### Features

* **conventions:** move the scaffold's general rules here ([#113](https://github.com/musher-dev/engineering-conventions/issues/113)) ([e922c37](https://github.com/musher-dev/engineering-conventions/commit/e922c37a81e7188bfa165719c2887abef84e99dc))

## [0.9.0](https://github.com/musher-dev/engineering-conventions/compare/v0.8.1...v0.9.0) (2026-10-13)


### ⚠ BREAKING CHANGES

* **conventions:** a repository named company-* or declaring system = "company" is now a REPO-09 or REPO-03 finding.

### Features

* **conventions:** name deployment environments once, record artifacts ([#101](https://github.com/musher-dev/engineering-conventions/issues/101)) ([92f36da](https://github.com/musher-dev/engineering-conventions/commit/92f36da31b07b7e990bed832506a5fedfbd09d60))

## [0.8.1](https://github.com/musher-dev/engineering-conventions/compare/v0.8.0...v0.8.1) (2026-10-03)


### Bug Fixes

* **conventions:** judge an IMAGE-09 glob by the Dockerfiles it misses ([#88](https://github.com/musher-dev/engineering-conventions/issues/88)) ([ad4965c](https://github.com/musher-dev/engineering-conventions/commit/ad4965c9376667b4b49081cde9636632b6e180f4))

## [0.8.0](https://github.com/musher-dev/engineering-conventions/compare/v0.7.1...v0.8.0) (2026-10-03)


### ⚠ BREAKING CHANGES

* **conventions:** make AGENTS.md the memory and generate the .env

### Features

* **conventions:** keep images in docker/ and lint them with hadolint ([6289e62](https://github.com/musher-dev/engineering-conventions/commit/6289e62abd8869db8913cc0ca0fc31fa7d6f9de1))
* **conventions:** make AGENTS.md the memory and generate the .env ([6289e62](https://github.com/musher-dev/engineering-conventions/commit/6289e62abd8869db8913cc0ca0fc31fa7d6f9de1))
* **conventions:** protect the default branch and update every pin ([6289e62](https://github.com/musher-dev/engineering-conventions/commit/6289e62abd8869db8913cc0ca0fc31fa7d6f9de1))

## [0.7.1](https://github.com/musher-dev/engineering-conventions/compare/v0.7.0...v0.7.1) (2026-10-01)


### Features

* **conventions:** add conventions for agent skills, commits and copy ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** add interface formats and fetched dependencies ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** check devcontainer.json schema and variables ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** check Taskfile fragments, silent and prefixed tasks ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** check that copy, OpenAPI and community tooling is wired ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** declare runtime requirements with version ranges ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** derive the env contract and .env.example from the schema ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** name bindings after the program that reads them ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** require a GHCR image to name its source repository ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))
* **conventions:** skip vendored env schemas and register five runtime capabilities ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))


### Bug Fixes

* **conventions:** name the breaking mark as the signal for a gated break ([387ce19](https://github.com/musher-dev/engineering-conventions/commit/387ce194b54f01fca32259934354ede15ff6d7e8))

## [0.7.0](https://github.com/musher-dev/engineering-conventions/compare/v0.6.4...v0.7.0) (2026-09-30)


### ⚠ BREAKING CHANGES

* **conventions:** declare interfaces and vendored dependencies, and what each binding reaches

### Features

* **conventions:** add the OpenTofu state key convention (TOFU-01, EC-0029) ([21d71d8](https://github.com/musher-dev/engineering-conventions/commit/21d71d8ffe7e18eccaa8a9412f634f96dbb83175))
* **conventions:** declare interfaces and vendored dependencies, and what each binding reaches ([cc6d5a4](https://github.com/musher-dev/engineering-conventions/commit/cc6d5a4d90710abd67f57e93747f31418f1a5df9))
* **conventions:** forbid fixed dev container names and foreign home volumes (DEVC-14, DEVC-15) ([cc6d5a4](https://github.com/musher-dev/engineering-conventions/commit/cc6d5a4d90710abd67f57e93747f31418f1a5df9))
* **terminology:** add the notify workflow and sync action tokens, and keep action synonyms as data ([21d71d8](https://github.com/musher-dev/engineering-conventions/commit/21d71d8ffe7e18eccaa8a9412f634f96dbb83175))


### Bug Fixes

* **checks:** accept an OpenTofu root as REPO-17's build manifest ([cc6d5a4](https://github.com/musher-dev/engineering-conventions/commit/cc6d5a4d90710abd67f57e93747f31418f1a5df9))
* **checks:** resolve Taskfile paths under dir: and map-form includes as go-task does (TASK-08) ([21d71d8](https://github.com/musher-dev/engineering-conventions/commit/21d71d8ffe7e18eccaa8a9412f634f96dbb83175))
* **checks:** tell URL-shaped identifiers to leave format unset (ENVS-12) ([21d71d8](https://github.com/musher-dev/engineering-conventions/commit/21d71d8ffe7e18eccaa8a9412f634f96dbb83175))

## [0.6.4](https://github.com/musher-dev/engineering-conventions/compare/v0.6.3...v0.6.4) (2026-09-30)


### Features

* **conventions:** attest release assets only where attestations exist (REL-18) ([#62](https://github.com/musher-dev/engineering-conventions/issues/62)) ([068c1f6](https://github.com/musher-dev/engineering-conventions/commit/068c1f626bbd1c5c6fd8d0e267d238a51a65af49)), closes [#61](https://github.com/musher-dev/engineering-conventions/issues/61)

## [0.6.3](https://github.com/musher-dev/engineering-conventions/compare/v0.6.2...v0.6.3) (2026-09-29)


### Features

* **conventions:** add dev container conventions (DEVC) and decision 0020 ([#59](https://github.com/musher-dev/engineering-conventions/issues/59)) ([99907a2](https://github.com/musher-dev/engineering-conventions/commit/99907a29d72c53c8051da4a38287b9d3a5d9be76))

## [0.6.2](https://github.com/musher-dev/engineering-conventions/compare/v0.6.1...v0.6.2) (2026-09-29)


### Features

* **conventions:** add the release conventions (EC-0024 to EC-0026) ([d94523b](https://github.com/musher-dev/engineering-conventions/commit/d94523be9e4cf2e7b7ce2845449791c645a8c3d3))
* **conventions:** add the site and machine image output kinds ([d94523b](https://github.com/musher-dev/engineering-conventions/commit/d94523be9e4cf2e7b7ce2845449791c645a8c3d3))
* **schemas:** let a repository adopt the conventions one family at a time ([d94523b](https://github.com/musher-dev/engineering-conventions/commit/d94523be9e4cf2e7b7ce2845449791c645a8c3d3))


### Bug Fixes

* **checks:** leave a malformed repository name to REPO-08 ([#46](https://github.com/musher-dev/engineering-conventions/issues/46)) ([43b94d1](https://github.com/musher-dev/engineering-conventions/commit/43b94d12449c927726db069538c88a58eddc0e7d))
* **checks:** stop reporting advice text, config-named files and build output ([#44](https://github.com/musher-dev/engineering-conventions/issues/44)) ([293d25c](https://github.com/musher-dev/engineering-conventions/commit/293d25ccf6e89a30abd5588c5a6295367eb4cd5c))
* **rulesets:** make the musher-release App the release-tag bypass actor ([f266320](https://github.com/musher-dev/engineering-conventions/commit/f2663204a68f6d4d0d1348f7c3c6e00ea087239a))

## [0.6.1](https://github.com/musher-dev/engineering-conventions/compare/v0.6.0...v0.6.1) (2026-09-28)


### Bug Fixes

* **checks:** stop parsing Dockerfile ignore files and reading handles as imports ([#38](https://github.com/musher-dev/engineering-conventions/issues/38)) ([bff02ec](https://github.com/musher-dev/engineering-conventions/commit/bff02ecebcdafe15cfc81a152e4d69efa1743fde))

## [0.6.0](https://github.com/musher-dev/engineering-conventions/compare/v0.5.0...v0.6.0) (2026-09-28)


### Features

* **cli:** read JSONC, any Dockerfile and agent-context text into the check ([#27](https://github.com/musher-dev/engineering-conventions/issues/27)) ([0700ea0](https://github.com/musher-dev/engineering-conventions/commit/0700ea0d53ab0aab36e19922c9ba5b72e6a9c607))
* **conventions:** adopt general governance from the platform and development-container ([#37](https://github.com/musher-dev/engineering-conventions/issues/37)) ([baa1dfa](https://github.com/musher-dev/engineering-conventions/commit/baa1dfa2fbe2248e02d77c6e11e3b52540f4554c))


### Bug Fixes

* **conventions:** let a release workflow publish what it releases ([#25](https://github.com/musher-dev/engineering-conventions/issues/25)) ([75fae34](https://github.com/musher-dev/engineering-conventions/commit/75fae349e320e55261df8a75a2dafc3c4fea8c68))

## [0.5.0](https://github.com/musher-dev/engineering-conventions/compare/v0.4.0...v0.5.0) (2026-09-27)


### ⚠ BREAKING CHANGES

* **conventions:** a YAML declaration is no longer read. A repository that has .repo/conventions.yaml or .repo/outputs.yaml renames it to .toml, rewrites it in TOML, and quotes every date: an unquoted `expires = 2026-12-01` is a TOML date, which conftest renders as 2026-12-01T00:00:00Z, and ADOPT-02 now reports it with a message that asks for the quotes. The ADOPT-05 message says "set expires to" instead of the YAML "set expires: to". OUT-01's title names .repo/outputs.toml.

### Features

* **conventions:** name repositories, declare their identity, and move .repo/ to TOML ([#23](https://github.com/musher-dev/engineering-conventions/issues/23)) ([de17c9b](https://github.com/musher-dev/engineering-conventions/commit/de17c9ba9b13bd858211906884a45b56cdac713c))

## [0.4.0](https://github.com/musher-dev/engineering-conventions/compare/v0.3.0...v0.4.0) (2026-09-24)


### ⚠ BREAKING CHANGES

* **cli:** --output json no longer prints conftest's result shape; read the findings from the top-level array instead of .[].warnings[].metadata.

### Features

* **cli:** print a readable report by default, and our own JSON ([#20](https://github.com/musher-dev/engineering-conventions/issues/20)) ([330567d](https://github.com/musher-dev/engineering-conventions/commit/330567db4be4e522288a2ebcc406ff1e8e842ce3))


### Bug Fixes

* **checks:** give GHA-38 advice for secrets that GitHub can follow ([#19](https://github.com/musher-dev/engineering-conventions/issues/19)) ([7c41702](https://github.com/musher-dev/engineering-conventions/commit/7c41702f66a6e1155198891b8be39a4391d7a21b))

## [0.3.0](https://github.com/musher-dev/engineering-conventions/compare/v0.2.0...v0.3.0) (2026-09-24)


### Features

* **conventions:** declare repository outputs, and separate definitions from checks ([#16](https://github.com/musher-dev/engineering-conventions/issues/16)) ([ad376ad](https://github.com/musher-dev/engineering-conventions/commit/ad376ad2c580921a5e5f60d60094a52874c8fd3d))

## [0.2.0](https://github.com/musher-dev/engineering-conventions/compare/v0.1.0...v0.2.0) (2026-09-24)


### ⚠ BREAKING CHANGES

* **repo:** a conventions declaration that sets `area:` no longer validates (ADOPT-02). Remove the field; it had no effect.

### Features

* **repo:** clean starting point, and consume a release as one mise pin ([#14](https://github.com/musher-dev/engineering-conventions/issues/14)) ([769305c](https://github.com/musher-dev/engineering-conventions/commit/769305c7d3bc60cb1ddec2b54b3492f158906f8b))

## 0.1.0 (2026-09-23)


### Features

* **repo:** scaffold engineering-conventions ([60dd437](https://github.com/musher-dev/engineering-conventions/commit/60dd4371bcb0e9e03696aaa5a32f0791a2186d20))
