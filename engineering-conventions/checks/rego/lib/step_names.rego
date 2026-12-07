# METADATA
# title: Step names and their verbs
# description: >-
#   Whether a step's name starts with a verb from the step verb dictionary
#   (GHA-57, decision 0047), what to tell its author when it does not, and
#   the phase of the job a name says the step belongs to.
package conventions.lib.step_names

# The step verb dictionary (definitions/github-actions/step-verbs.yml).
dictionary := data.conventions.index.step_verbs

# A name starts with a verb when the verb is the whole name, or is followed
# by a space or a comma ("Check, lint and test the rules").
starts_with_verb(name, verb) if name == verb

starts_with_verb(name, verb) if startswith(name, concat("", [verb, " "]))

starts_with_verb(name, verb) if startswith(name, concat("", [verb, ","]))

admitted(name) if {
	some verb, _ in dictionary.verbs
	starts_with_verb(name, verb)
}

# The phase a name says its step belongs to: that of the longest verb it
# starts with, so "Check out the repository" is setup, not check. A report
# reading step names applies the same rule.
phase(name) := dictionary.verbs[matches[count(matches) - 1][1]] if {
	matches := sort([[count(verb), verb] |
		some verb, _ in dictionary.verbs
		starts_with_verb(name, verb)
	])
	count(matches) > 0
}

first_word(name) := trim_right(split(name, " ")[0], ",")

rejected(name) if lower(first_word(name)) in {lower(verb) | some verb in dictionary.rejected}

# The verbs a name starts with when case is ignored, as [length, verb], so
# the longest sorts last and "check out" is read as "Check out".
case_matches(name) := sort([[count(verb), verb] |
	some verb, _ in dictionary.verbs
	starts_with_verb(lower(name), lower(verb))
])

advice(name) := sprintf(
	"which starts with %q in place of %q; write it in sentence case, as %q",
	[substring(name, 0, count(verb)), verb, concat("", [verb, substring(name, count(verb), -1)])],
) if {
	matches := case_matches(name)
	count(matches) > 0
	verb := matches[count(matches) - 1][1]
}

advice(name) := sprintf(
	concat(" ", [
		"but %q says nothing about what the step does, so no phase can be read from it; start the name",
		"with the verb for what it does, such as %q",
	]),
	[first_word(name), "Test the shard under branch coverage"],
) if {
	count(case_matches(name)) == 0
	rejected(name)
}

advice(name) := sprintf(
	"which does not start with a step verb, so no phase can be read from it; start it with one of %s",
	[concat(", ", sort(object.keys(dictionary.verbs)))],
) if {
	count(case_matches(name)) == 0
	not rejected(name)
}

# A name for the actions nearly every job uses; any other gets none.
examples := {
	"actions/checkout": "Check out the repository",
	"jdx/mise-action": "Install the pinned tools",
	"./.github/actions/setup-tools": "Install the pinned tools",
	"actions/upload-artifact": "Upload the test results",
	"actions/download-artifact": "Download the test results",
	"actions/cache": "Restore the dependency cache",
	"docker/login-action": "Log in to the registry",
}

default example(_) := ""

example(reference) := sprintf(", e.g. %q", [examples[reference]])
