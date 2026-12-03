# METADATA
# title: OpenTofu state
# description: >-
#   An OpenTofu root's state key is tfstate/<repository>/<root>/terraform.tfstate
#   on the s3 backend, and its state prefix tfstate/<repository>/<root> on the
#   gcs backend, with the environment after the root for a root split by
#   environment (TOFU-01). Keys and prefixes are read from the Taskfile
#   variables that pass them to `tofu init -backend-config="key=..."` or
#   `-backend-config="prefix=..."`.
# scope: package
# custom:
#   convention: EC-0029
package conventions.checks.opentofu.state

import data.conventions.lib.files
import data.conventions.lib.findings as lib
import data.conventions.lib.repository
import data.conventions.lib.taskfiles

# A Taskfile at any depth; the runner passes one up to two directories deep,
# and at any depth under an OpenTofu directory.
taskfile_pattern := `(^|/)([Tt]askfile(\.dist)?\.ya?ml|taskfiles/[^/]+\.ya?ml)$`

# A variable that holds an s3 state key or a gcs state prefix: TOFU_STATE_KEY
# or TOFU_STATE_PREFIX, or <ROOT>_STATE_KEY or <ROOT>_STATE_PREFIX beside
# <ROOT>_DIR in a Taskfile that drives several roots.
key_variable := `(^|_)STATE_KEY$`

prefix_variable := `(^|_)STATE_PREFIX$`

form(name) := "key" if regex.match(key_variable, name)

form(name) := "prefix" if regex.match(prefix_variable, name)

documents contains doc if {
	some doc in files.own_documents
	regex.match(taskfile_pattern, doc.path)
	is_object(doc.contents)
	some key in ["version", "tasks", "includes"]
	key in object.keys(doc.contents)
}

# Each block of variables a Taskfile sets: its own, and each include's.
blocks contains {"path": doc.path, "vars": doc.contents.vars} if {
	some doc in documents
	is_object(doc.contents.vars)
}

blocks contains {"path": doc.path, "vars": spec.vars} if {
	some doc in documents
	is_object(doc.contents.includes)
	some spec in doc.contents.includes
	is_object(spec)
	is_object(spec.vars)
}

# Every state key and prefix a Taskfile states. A value that starts with a
# template is built at run time, and is not judged.
keys contains {"path": block.path, "variable": name, "value": value, "form": kind, "root": root_name(block, name)} if {
	some block in blocks
	some name, value in block.vars
	kind := form(name)
	literal_key(value)
}

keys contains {"path": block.path, "variable": name, "value": value, "form": kind, "root": ""} if {
	some block in blocks
	some name, value in block.vars
	kind := form(name)
	literal_key(value)
	not root_name(block, name)
}

literal_key(value) if {
	is_string(value)
	value != ""
	not templated(substring(value, 0, 2))
}

templated(text) if contains(text, "{{")

templated(text) if contains(text, "${")

# The key's segments, with each template reduced to a marker first, so a
# slash inside a template does not split it.
segments(value) := split(regex.replace(regex.replace(value, `\{\{.*?\}\}`, "{{}}"), `\$\{[^}]*\}`, "${}"), "/")

# The root's directory name, where the Taskfile says which directory the key
# belongs to: <PREFIX>DIR beside <PREFIX>STATE_KEY or <PREFIX>STATE_PREFIX
# names it, and `.` names
# the directory of a Taskfile kept in the root itself.
root_name(block, name) := last if {
	directory := directory_of(block, name)
	last := regex.replace(directory, `^.*/`, "")
	not last in {"", ".", ".."}
}

root_name(block, name) := regex.replace(taskfiles.dir(block.path), `^.*/`, "") if {
	directory_of(block, name) == "."
	not contains(block.path, "taskfiles/")
	taskfiles.dir(block.path) != ""
}

directory_of(block, name) := directory if {
	value := block.vars[regex.replace(name, `STATE_(KEY|PREFIX)$`, "DIR")]
	taskfiles.literal(value)
	directory := plain(value)
}

plain(value) := "." if {
	value in {".", "./"}
} else := trim_suffix(regex.replace(value, `^(\./)+`, ""), "/")

# A segment matches what it should hold, or is built at run time.
matches(segment, _) if templated(segment)

matches(segment, want) if segment == want

file := "terraform.tfstate"

# How many segments name the place: tfstate, the repository, the root and
# the environment. A key adds the file after them; a prefix does not, as the
# gcs backend adds default.tfstate itself.
depth(key) := count(segments(key.value)) - 1 if key.form == "key"

depth(key) := count(segments(key.value)) if key.form == "prefix"

# What is wrong with a key or prefix, the first thing only.
problem(key) := "is outside tfstate/, so retention rules and tools that scan tfstate/ miss it" if {
	not startswith(key.value, "tfstate/")
} else := shape(key) if {
	shape(key)
} else := "names no repository after tfstate/, so it is unique only by luck and says nothing of its owner" if {
	name := repository.judged_name
	not matches(segments(key.value)[1], name)
} else := "names no root, so a second root in the repository has nowhere to go" if {
	depth(key) < 3
} else := "has more segments than a root and an environment" if {
	depth(key) > 4
} else := sprintf("names the root %s, but the root's directory is %s", [segments(key.value)[2], key.root]) if {
	key.root != ""
	not root_matches(key)
}

# What is wrong with how the value ends: a key names the file, and a prefix
# names the directory the backend puts default.tfstate in.
shape(key) := sprintf("does not end in /%s", [file]) if {
	key.form == "key"
	not endswith(key.value, concat("/", ["", file]))
}

shape(key) := "ends in /, but a prefix names a directory and the backend adds /default.tfstate itself" if {
	key.form == "prefix"
	endswith(key.value, "/")
}

shape(key) := "names a file, but a prefix names a directory and the backend adds /default.tfstate itself" if {
	key.form == "prefix"
	not endswith(key.value, "/")
	endswith(regex.replace(key.value, `^.*/`, ""), ".tfstate")
}

root_matches(key) if matches(segments(key.value)[2], key.root)

# A variable naming the environment's own directory, for a root split into
# one directory per environment.
root_matches(key) if {
	depth(key) == 4
	matches(segments(key.value)[3], key.root)
}

default repository_segment := "<repository>"

repository_segment := repository.judged_name

root_segment(key) := key.root if key.root != ""

root_segment(key) := "<root>" if key.root == ""

# TOFU-01
findings contains lib.finding("TOFU-01", key.path, message) if {
	some key in keys
	reason := problem(key)
	base := concat("/", ["tfstate", repository_segment, root_segment(key)])
	message := sprintf(
		concat("", [
			"%s %q %s; name the state %s %s, or %s for a root split by environment, ",
			"and migrate a used %s rather than edit it",
		]),
		[key.variable, key.value, reason, key.form, place(key, base), place(key, concat("/", [base, "<env>"])), key.form],
	)
}

# Where the state goes, as the key or prefix that names it.
place(key, base) := concat("/", [base, file]) if key.form == "key"

place(key, base) := base if key.form == "prefix"
