# METADATA
# title: Hostnames
# description: >-
#   Reads the hosts the conventions declaration lists under [[hostnames]],
#   and the mentions of hosts under each declared domain the runner found
#   in the repository's text files (EC-0049, decision 0048).
package conventions.lib.hostnames

import data.conventions.lib.files

# A domain the runner searches for: lowercase labels joined by dots, so it is
# safe in the pattern the runner builds from it. bin/conventions and run.py
# select the same.
domain_pattern := `^[a-z0-9-]+(\.[a-z0-9-]+)+$`

default entries := []

entries := [entry |
	some entry in files.declaration.hostnames
	is_object(entry)
] if {
	is_array(files.declaration.hostnames)
}

domains contains lower(entry.domain) if {
	some entry in entries
	is_string(entry.domain)
	regex.match(domain_pattern, lower(entry.domain))
}

# The hosts declared under each domain, as labels without the domain, in
# lower case. Two entries for one domain add up.
declared[domain] := {lower(host) |
	some entry in entries
	is_string(entry.domain)
	lower(entry.domain) == domain
	is_array(entry.hosts)
	some host in entry.hosts
	is_string(host)
} if {
	some domain in domains
}

# The domains the runner searched, which are the only ones a declared host
# can be reported as unmentioned under: a domain it did not search says
# nothing about what the files mention.
searched contains domain if {
	some doc in files.inventory_documents
	some domain, _ in doc.contents.conventions_inventory.hostnames
	domain in domains
}

# Every mention of a host under a declared domain, outside the fixtures and
# the declaration itself, as {domain, path, line, host}.
mentions contains {"domain": domain, "path": path, "line": entry.line, "host": name} if {
	some doc in files.inventory_documents
	some domain, found in doc.contents.conventions_inventory.hostnames
	domain in domains
	some entry in found
	is_string(entry.path)
	is_number(entry.line)
	is_string(entry.text)
	path := files.normalise(entry.path)
	not files.fixture(path)
	path != files.declaration_path
	name := host(entry.text, domain)
}

# The host a match names under the domain, as labels without the domain, or
# undefined when the match is not a host under it. The runner's match is one
# character before the host (or none at the start of a line), the host, and
# any host characters after the domain, so this decides what the pattern
# cannot:
#
#   - after the domain, only dots and underscores may follow (a full stop,
#     Markdown emphasis): in console.example.dev.example.com or
#     console.example.devops the domain is part of a longer name;
#   - an escape before the host is not part of it: a percent-escape of a
#     separator, such as %2F, in a URL-encoded value, and a backslash escape
#     (u002F or x2F after the backslash, or n, r, t or b) in a string or a
#     regular expression;
#   - a placeholder stands for a label or the start of one, read as *, and
#     only the placeholder is replaced, so a literal fused to it stays in
#     view: a dot before the host, as in *.apps or {name}.apps; a variable
#     after $ ($APP, but $APP-consolv is *-consolv); a printf verb (%s, but
#     %d-consolv is *-consolv); and a hyphen that starts the first label, as
#     in {name}-preview.apps (*-preview.apps) or -consolv (*-consolv).
host(text, domain) := name if {
	suffix := concat("", [".", domain])
	some match in regex.find_all_string_submatch_n(`^([^a-z0-9_-]?)([a-z0-9_.-]+)$`, lower(text), 1)
	core := trim_right(match[2], "._")
	endswith(core, suffix)
	labels := emphasis(match[2], read(match[1], trim_suffix(core, suffix)))
	labels != ""
	not startswith(labels, ".")
	name := regex.replace(labels, `^-`, "*-")
}

# Markdown emphasis around a host, _consolv.example.dev_: an underscore after
# the domain closes one before the host.
emphasis(match, labels) := trim_left(labels, "_") if endswith(trim_right(match, "."), "_")

emphasis(match, labels) := labels if not endswith(trim_right(match, "."), "_")

read("$", labels) := regex.replace(labels, `^[a-z0-9_]+`, "*")

read("%", labels) := regex.replace(labels, `^[0-9]*[a-z]`, "*") if printf_verb(labels)

read("%", labels) := substring(labels, 2, -1) if percent_escape(labels)

read("%", labels) := labels if {
	not printf_verb(labels)
	not percent_escape(labels)
}

read(`\`, labels) := regex.replace(labels, `^(u[0-9a-f]{4}|x[0-9a-f]{2}|[nrtb])`, "")

read(".", labels) := concat(".", ["*", labels])

read(prefix, labels) := labels if not prefix in {"$", "%", `\`, "."}

# %s, %d, %2d or %s-preview: a printf verb, not a percent-escape.
printf_verb(labels) if regex.match(`^[0-9]*[a-z]([._-]|$)`, labels)

# %2F before a label: two hex digits that encode a separator, then the host.
# %deploy is not one: \xde is no separator.
percent_escape(labels) if {
	regex.match(`^[0-9a-f]{2}[a-z0-9_-]`, labels)
	substring(labels, 0, 2) in separator_codes
}

# The printable ASCII characters that cannot be part of a host, in hex.
separator_codes := {
	"20", "21", "22", "23", "24", "25", "26", "27", "28", "29", "2a", "2b", "2c", "2f",
	"3a", "3b", "3c", "3d", "3e", "3f", "40", "5b", "5c", "5d", "5e", "60", "7b", "7c",
	"7d", "7e",
}

# Whether a pattern covers a host: the same host, or a wildcard (*.apps,
# *-preview.apps) and a host with one label, or the start of one, in place of
# the *. A bare * covers only itself: as a wildcard it would let every host
# directly under the domain through, consolv included.
covers(pattern, host) if pattern == host

covers(pattern, host) if {
	pattern != "*"
	startswith(pattern, "*")
	zone := substring(pattern, 1, -1)
	endswith(host, zone)
	label := substring(host, 0, count(host) - count(zone))
	label != ""
	not contains(label, ".")
}

declares(domain, host) if {
	some declared_host in declared[domain]
	covers(declared_host, host)
}

# A wildcard or placeholder mention, *.staging, stands for the hosts one label
# under its zone, so any of them declared covers it: a repository that names
# api.staging and console.staging one by one may mention *.staging without
# declaring a wildcard that would let consolv.staging through. Not directly
# under the domain: * or *-consolv there is declared only by its own entry.
declares(domain, host) if {
	startswith(host, "*")
	contains(host, ".")
	some declared_host in declared[domain]
	covers(host, declared_host)
}

# The declared host most like an unknown one, by the share of two-letter
# pieces they have in common (the Sorensen-Dice coefficient), the first in
# order of a tie; undefined when none shares a piece.
nearest(domain, host) := min({candidate |
	some candidate in declared[domain]
	similarity(candidate, host) == best
}) if {
	best := max({similarity(candidate, host) | some candidate in declared[domain]})
	best > 0
}

similarity(a, b) := (2 * count(bigrams(a) & bigrams(b))) / (count(bigrams(a)) + count(bigrams(b))) if {
	count(bigrams(a)) + count(bigrams(b)) > 0
} else := 0

bigrams(text) := {substring(text, i, 2) | some i in numbers.range(0, count(text) - 2)} if count(text) > 1

bigrams(text) := set() if count(text) <= 1

# The full name of a host under its domain.
full(host, domain) := concat(".", [host, domain])
