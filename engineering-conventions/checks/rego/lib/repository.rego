# METADATA
# title: Repository identity
# description: >-
#   What the checks know about the repository they check. Its name and owner
#   come from the runner, which reads them from --repository,
#   GITHUB_REPOSITORY or the origin remote; its component, audience,
#   visibility and layout from .repo/conventions.toml. Identity itself is
#   governed where the repository is created (decision 0050). An obsolete
#   .repo/repository.toml still supplies what the conventions declaration
#   does not, until it is deleted (ADOPT-12).
package conventions.lib.repository

import data.conventions.lib.files

# The obsolete identity declaration, read only as a fallback.
legacy := files.repository_declaration

declared := files.declaration

# The repository's name on GitHub, without the organization.
name := actual if {
	actual := files.actual_repository_name
} else := legacy.name if {
	nonempty(legacy.name)
}

# The organization that holds the repository: the runner's owner, else the
# organization of the team an obsolete identity declaration names.
owner := actual if {
	actual := files.actual_repository_owner
} else := org if {
	is_string(legacy.owner)
	some match in regex.find_all_string_submatch_n(`^@([A-Za-z0-9-]+)/`, legacy.owner, 1)
	org := match[1]
}

# What the repository holds within its system: the declared component, else
# its name after the system's token, as api in platform-api.
component := declared.component if {
	nonempty(declared.component)
} else := legacy.component if {
	nonempty(legacy.component)
} else := concat("-", array.slice(parts, 1, count(parts))) if {
	parts := split(name, "-")
	count(parts) > 1
}

# Who the repository's outputs are for: internal or public.
audience := declared.audience if {
	nonempty(declared.audience)
} else := legacy.audience if {
	nonempty(legacy.audience)
}

# The repository's visibility on GitHub, when it is stated.
visibility := declared.visibility if {
	is_string(declared.visibility)
} else := legacy.visibility if {
	is_string(legacy.visibility)
}

# GitHub attests artifacts only in public repositories unless the
# organization is on Enterprise Cloud, so a repository that declares itself
# private or internal is not asked to (REL-18). One that declares nothing is.
attestations_unavailable if visibility in {"private", "internal"}

# Where the product lives (EC-0018): the conventions declaration's [layout],
# else the obsolete identity declaration's.
layout := declared.layout if {
	is_object(declared.layout)
} else := legacy.layout if {
	is_object(legacy.layout)
}

# The file a layout finding points at: the one that declares the layout.
default layout_path := ".repo/conventions.toml"

layout_path := files.repository_path if {
	not declares_layout
	is_object(legacy.layout)
}

declares_layout if is_object(declared.layout)

nonempty(value) if {
	is_string(value)
	value != ""
}
