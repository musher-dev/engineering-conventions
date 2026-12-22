# Dev containers

**Retired in 0.11.0.** The organization keeps one dev container, in `musher-dev/development-container`, and that
repository checks it. No other repository needs one, and a repository that still has one deletes it
([decision 0051](https://github.com/musher-dev/engineering-conventions/blob/main/docs/decisions/0051-dev-containers-are-governed-in-one-repository.md)).

What still applies to every repository lives with its own topic:

- A compose file's images, published ports and labelled capabilities: [EC-0050](../container-images/compose-files.md).
- The dev environment's schema, `.devcontainer/env.schema.yaml`: [environment](../environment/README.md).
- The tools a repository pins: [toolchain](../toolchain/README.md).

## Reading order

| Convention | Requirements | Covers |
| --- | --- | --- |
| [EC-0027 Dev container configuration](dev-container-configuration.md) | DEVC-01 – DEVC-10, DEVC-14, DEVC-15, DEVC-17, DEVC-18, DEVC-22, DEVC-23 | Retired: checked in `musher-dev/development-container` |
| [EC-0028 Dev container stacks](dev-container-stacks.md) | DEVC-11 – DEVC-13, DEVC-16, DEVC-19 – DEVC-21 | Retired: DEVC-11, DEVC-12 and DEVC-16 are IMAGE-13 to IMAGE-15 |
