# METADATA
# title: Conventions declaration
# description: >-
#   A repository pins the release it is checked against (ADOPT-09), and its
#   optional .repo/conventions.toml is valid (ADOPT-02) with every waiver
#   known, time-boxed, in force and still needed, and any staged adoption
#   naming real families and time-boxed too (ADOPT-10, ADOPT-11), and no
#   obsolete identity declaration is left (ADOPT-12).
# scope: package
# custom:
#   convention: EC-0001
package conventions.checks.adoption.declaration

import data.conventions.lib.dates
import data.conventions.lib.enforcement
import data.conventions.lib.files
import data.conventions.lib.findings as lib
import data.conventions.lib.names
import data.conventions.lib.profile
import data.conventions.lib.waivers

# ADOPT-02. One finding per declaration: the first problem, and how many more.
findings contains lib.finding("ADOPT-02", files.declaration_path, message) if {
	count(problems) > 0
	first := problems[0]
	rest := count(problems) - 1
	message := summary(first, rest)
}

# ADOPT-09. The pin is a mise tool entry or, for a repository without mise,
# the declared version; "latest" pins nothing.
findings contains lib.finding("ADOPT-09", ".config/mise/config.toml", message) if {
	not pinned
	message := sprintf(
		concat(" ", [
			"nothing pins the conventions release this repository is checked against; add",
			"%q = \"<release>\" under [tools] in .config/mise/config.toml, or conventions.version to %s",
		]),
		[files.conventions_tool, files.declaration_path],
	)
}

# ADOPT-03. The router already stops honouring the waiver, so its finding is
# reported again; this names the waiver that has to be renewed or removed.
findings contains lib.finding("ADOPT-03", files.declaration_path, message) if {
	some index, waiver in waivers.declared
	known(waiver.requirement)
	waivers.expired(waiver)
	message := sprintf(
		concat(" ", [
			"%s expired on %s and no longer suppresses its finding; fix the finding and delete the",
			"waiver, or renew it with a new expires date and a tracking link",
		]),
		[waivers.label(index, waiver), waiver.expires],
	)
}

# ADOPT-04
findings contains lib.finding("ADOPT-04", files.declaration_path, message) if {
	some index, waiver in waivers.declared
	not requirements[waiver.requirement]
	message := sprintf(
		"%s names a requirement that does not exist; %s",
		[waivers.label(index, waiver), unknown_hint(waiver.requirement)],
	)
}

# A requirement retired in favour of another: the waiver belongs on that one.
# One retired with no replacement here, because another repository now
# governs what it held, suppresses nothing and is left alone: retiring a
# requirement never makes a repository fail (decision 0050).
findings contains lib.finding("ADOPT-04", files.declaration_path, message) if {
	some index, waiver in waivers.declared
	requirements[waiver.requirement].status == "retired"
	replacements := object.get(requirements[waiver.requirement], "replaced_by", [])
	count(replacements) > 0
	message := sprintf(
		"%s names %s, which is retired and never reported; move the waiver to %s if it still applies, or delete it",
		[waivers.label(index, waiver), waiver.requirement, concat(" or ", replacements)],
	)
}

# ADOPT-12. The identity declaration is obsolete: GitHub identity is
# governed where the repository is created (decision 0050).
findings contains lib.finding("ADOPT-12", files.repository_path, message) if {
	files.repository_declared
	message := concat(" ", [
		"the identity declaration is obsolete, because musher-dev/.github-private governs a repository's",
		"identity; set profile (from its kind) and any [layout], visibility or component it states in",
		".repo/conventions.toml, then delete .repo/repository.toml",
	])
}

# ADOPT-05
findings contains lib.finding("ADOPT-05", files.declaration_path, message) if {
	some index, waiver in waivers.declared
	known(waiver.requirement)
	waivers.too_long(waiver)
	message := sprintf(
		concat(" ", [
			"%s expires on %s, more than %d days away; set expires to %s or earlier and renew it if",
			"the work is still open then",
		]),
		[waivers.label(index, waiver), waiver.expires, dates.max_term_days, dates.latest_allowed_date],
	)
}

# ADOPT-06. Expired and unknown waivers are already reported above, and a
# waiver of an ADOPT requirement is a schema error, reported as ADOPT-02.
findings contains lib.finding("ADOPT-06", files.declaration_path, message) if {
	some index, waiver in waivers.declared
	known(waiver.requirement)
	not startswith(waiver.requirement, "ADOPT-")
	waivers.active(waiver)
	not covers_a_finding(waiver)
	message := sprintf("%s %s; delete it", [waivers.label(index, waiver), stale_reason(waiver)])
}

# ADOPT-07. The router still applies the default profile, so a typo never
# switches every check off; this is what names the typo.
findings contains lib.finding("ADOPT-07", files.declaration_path, message) if {
	files.declared
	name := files.declaration.profile
	is_string(name)
	not profile.catalog[name]
	message := sprintf(
		"profile %q is not defined by this release, so %s applies instead; use one of %s",
		[name, profile.name, names.quoted_list(object.keys(profile.catalog))],
	)
}

# ADOPT-08. Only a released bundle knows its version; a checkout of the
# source carries no release data and reports nothing.
findings contains lib.finding("ADOPT-08", files.declaration_path, message) if {
	running := data.conventions.release.version
	is_string(running)
	declared := files.declaration.conventions.version
	is_string(declared)
	declared != running
	message := sprintf(
		concat(" ", [
			"conventions.version is %q but this is release %s, so the findings are this release's;",
			"set conventions.version to %q, or run the %s bundle",
		]),
		[declared, running, running, declared],
	)
}

# ADOPT-10
findings contains lib.finding("ADOPT-10", files.declaration_path, message) if {
	some family in enforcement.declared_families
	not family in enforcement.known_families
	message := sprintf(
		"[adoption] enforce names %q, which is not a family this release defines; use one of %s",
		[family, names.quoted_list(enforcement.known_families)],
	)
}

# ADOPT-11. The router already enforces every family once the adoption has
# expired; this names the table to finish or renew.
findings contains lib.finding("ADOPT-11", files.declaration_path, message) if {
	enforcement.expired
	message := sprintf(
		concat(" ", [
			"the staged adoption expired on %s, so every family is enforced again; enforce the",
			"remaining families and delete the [adoption] table, or renew it with a new expires date",
		]),
		[enforcement.adoption.expires],
	)
}

findings contains lib.finding("ADOPT-11", files.declaration_path, message) if {
	enforcement.too_long
	message := sprintf(
		concat(" ", [
			"the staged adoption expires on %s, more than %d days away; set expires to %s or earlier",
			"and renew it if families are still left to adopt then",
		]),
		[enforcement.adoption.expires, dates.max_term_days, dates.latest_allowed_date],
	)
}

# Waiver checks judge the findings a waiver could cover, before any waiver is
# applied. They are read from each family's check packages by name: reading
# all of data.conventions.checks would include this package and recurse. A
# new family is added here with its checks (`conventions invariants` fails
# until it is).
raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.configuration[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.github_actions[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.outputs[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.repository[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.releases[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.environment[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.dev_containers[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.container_images[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.agents[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.tasks[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.git_hooks[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.decisions[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.toolchain[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.opentofu[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.interfaces[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.dependencies[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.community_files[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.openapi[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.commits[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.copy[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.source_code[convention].findings
	some finding in package_findings
}

raw_findings contains finding if {
	some convention
	package_findings := data.conventions.checks.sites[convention].findings
	some finding in package_findings
}

requirements := object.get(data.conventions.index, "requirements", {})

known(id) if requirements[id].status != "retired"

# A waiver copied from a repo-local rule often carries the legacy ID the
# requirement records as an alias (`platform:CI-14` or bare `CI-14`). One
# legacy rule may have been split into several requirements.
alias_targets(name) := {id |
	some id, requirement in requirements
	some alias in object.get(requirement, "aliases", [])
	name in {alias, regex.replace(alias, `^[^:]*:`, "")}
}

unknown_hint(name) := sprintf("it is an alias of %s; name that instead", [targets[0]]) if {
	targets := sort(alias_targets(name))
	count(targets) == 1
}

unknown_hint(name) := sprintf("it is an alias of %s; name one of those", [concat(", ", targets)]) if {
	targets := sort(alias_targets(name))
	count(targets) > 1
}

unknown_hint(name) := "use a requirement ID from the conventions catalog, such as GHA-07" if {
	count(alias_targets(name)) == 0
}

covers_a_finding(waiver) if {
	waivers.waivable(waiver.requirement)
	some finding in raw_findings
	waivers.matches(waiver, finding)
}

stale_reason(waiver) := "names a requirement that cannot be waived" if not waivers.waivable(waiver.requirement)

stale_reason(waiver) := "matches no finding, so it suppresses nothing" if waivers.waivable(waiver.requirement)

# Helpers for ADOPT-02 and ADOPT-09.
summary(first, 0) := first

summary(first, rest) := sprintf("%s (%d more problem%s in the declaration)", [first, rest, plural(rest)]) if rest > 0

plural(1) := ""

plural(n) := "s" if n != 1

problems := array.concat(schema_problems, override_problems)

# A waiver of an ADOPT requirement fails the schema's `not` clause, whose
# generic wording says nothing useful; it gets its own message instead. So
# does an unquoted TOML date, which conftest renders as a timestamp at
# midnight UTC and the schema's date pattern rejects. A field that fails
# several keywords with the same message is one problem, not several.
schema_problems := [problem |
	some index, problem in schema_messages
	not problem in array.slice(schema_messages, 0, index)
]

schema_messages := [problem |
	some contents in files.declaration_documents
	[_, errors] := json.match_schema(contents, data.conventions.index.declaration_schema)
	some error in sort_errors(errors)
	problem := schema_message(error, contents)
]

sort_errors(errors) := [error |
	some key in sort({sprintf("%s\u0000%s", [e.field, e.desc]) | some e in errors})
	some error in errors
	sprintf("%s\u0000%s", [error.field, error.desc]) == key
]

schema_message(error, contents) := sprintf(
	"`%s` names %s; ADOPT requirements cannot be waived.",
	[error.field, name],
) if {
	regex.match(`^waivers\.[0-9]+\.requirement$`, error.field)
	name := object.get(contents, field_path(error.field), "")
	startswith(name, "ADOPT-")
}

else := sprintf(
	"`%s` is the bare TOML date %s; quote it as \"%s\", because the declaration's dates are strings.",
	[error.field, value, substring(value, 0, 10)],
) if {
	regex.match(`^(waivers\.[0-9]+|adoption)\.expires$`, error.field)
	value := object.get(contents, field_path(error.field), "")
	is_string(value)
	regex.match(`^[0-9]{4}-[0-9]{2}-[0-9]{2}T00:00:00Z$`, value)
}

else := sprintf("the declaration: %s.", [trim_suffix(error.desc, ".")]) if error.field == "(Root)"

else := sprintf("`%s`: %s.", [error.field, trim_suffix(error.desc, ".")])

# The release's display forms win over a declaration's, so a declared form
# that contradicts one is a mistake to report, not a silent no-op.
override_problems := [sprintf(
	"declares display form %q for token %q, which the release defines as %q; a declaration may only add forms",
	[form, token, shipped],
) |
	some token, form in declared_display_forms
	shipped := data.conventions.index.vocabulary.display_forms[token]
	form != shipped
]

default declared_display_forms := {}

declared_display_forms := forms if {
	forms := files.declaration.vocabulary.display_forms
	is_object(forms)
}

pinned if {
	some version in files.mise_pins
	pinned_version(version)
}

pinned if is_string(files.declaration.conventions.version)

pinned_version(version) if {
	is_string(version)
	version != "latest"
}

# A table entry: `"github:…" = { version = "0.2.0" }`.
pinned_version(version) if {
	is_string(version.version)
	version.version != "latest"
}

# gojsonschema names a field as dotted segments, array indices included.
field_path(field) := [segment(part) | some part in split(field, ".")]

segment(part) := to_number(part) if regex.match(`^[0-9]+$`, part)

else := part
