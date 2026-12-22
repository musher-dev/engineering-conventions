# METADATA
# title: Environment contract
# description: >-
#   A service declares its runtime environment at <product>/env.schema.yaml
#   (ENVS-01), and environment schemas live only there (or in each product a
#   multi-product repository lists), at the root and in .devcontainer/, apart
#   from vendored copies (ENVS-02).
# scope: package
# custom:
#   convention: EC-0019
package conventions.checks.environment.env_contract

import data.conventions.lib.env
import data.conventions.lib.files
import data.conventions.lib.findings as lib
import data.conventions.lib.layout

# The developer's own schema: at the root, or beside the dev container in a
# repository that keeps one (decision 0052).
root_schema := "env.schema.yaml"

container_schema := ".devcontainer/env.schema.yaml"

# ENVS-01. The service profile selects it; without a product directory
# there is nowhere to put the contract, and REPO-14 or REPO-15 says so.
findings contains lib.finding("ENVS-01", product_schema, message) if {
	not product_schema in files.all_files
	message := sprintf(
		"the service declares no environment contract; add %s with every variable the product reads",
		[product_schema],
	)
}

# ENVS-02
findings contains lib.finding("ENVS-02", path, message) if {
	layout.declared
	some path in files.repository_files
	regex.match(`^env\.schema\.ya?ml$`, files.basename(path))
	not path in allowed
	not env.vendored(path)
	message := sprintf(
		"an environment schema lives at %s, %s at the root or %s, nowhere else; move this one to %s",
		[home, root_schema, container_schema, destination(path)],
	)
}

# ENVS-02. A repository has one developer's schema, not one in each place.
findings contains lib.finding("ENVS-02", container_schema, message) if {
	layout.declared
	root_schema in files.repository_files
	container_schema in files.repository_files
	message := sprintf(
		"the root's %s already declares the developer's environment; merge this one into it",
		[root_schema],
	)
}

product_schema := sprintf("%s/env.schema.yaml", [layout.product_dir])

allowed contains root_schema

allowed contains container_schema

allowed contains product_schema

# Each product of a multi-product repository (EC-0018) keeps its own.
allowed contains sprintf("%s/env.schema.yaml", [dir]) if some dir in layout.product_dirs

default home := "<product>/env.schema.yaml"

home := sprintf("%s/env.schema.yaml", [layout.product_dir])

destination(path) := container_schema if startswith(path, ".devcontainer/")

destination(path) := home if {
	not startswith(path, ".devcontainer/")
	count(layout.products) == 0
}

destination(path) := "the directory of the product it belongs to, listed in [layout] products" if {
	not startswith(path, ".devcontainer/")
	count(layout.products) > 0
}
