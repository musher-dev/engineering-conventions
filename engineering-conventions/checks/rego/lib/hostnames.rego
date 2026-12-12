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
#   - after the domain, only dots may follow (a sentence's full stop): in
#     console.example.dev.example.com or console.example.devops the domain is
#     part of a longer name;
#   - an escape before the host is not part of it: %2F in a URL-encoded
#     value, and /, \x2F, \n, \r or \t in a string;
#   - a dot before the host, as in *.apps or {name}.apps, and a first label
#     that starts with a hyphen, as in {name}-preview.apps, stand for a label
#     written as a wildcard or a placeholder, read as *.
host(text, domain) := name if {
	suffix := concat("", [".", domain])
	some match in regex.find_all_string_submatch_n(`^([^a-z0-9_-]?)([a-z0-9_.-]+)$`, lower(text), 1)
	core := trim_right(match[2], ".")
	endswith(core, suffix)
	labels := decoded(match[1], trim_suffix(core, suffix))
	labels != ""
	not startswith(labels, ".")
	name := placeholder(match[1], labels)
}

decoded(prefix, labels) := substring(labels, 2, -1) if {
	prefix == "%"
	regex.match(`^[0-9a-f]{2}`, labels)
} else := regex.replace(labels, `^(u[0-9a-f]{4}|x[0-9a-f]{2}|[nrt])`, "") if {
	prefix == `\`
} else := labels

placeholder(".", labels) := concat(".", ["*", labels])

placeholder(prefix, labels) := regex.replace(labels, `^-[^.]*`, "*") if prefix != "."

# Whether a declared host covers a mentioned one: the same host, or a
# wildcard *.zone and one label under the zone.
covers(declared_host, host) if declared_host == host

covers(declared_host, host) if {
	startswith(declared_host, "*.")
	zone := concat("", [".", substring(declared_host, 2, -1)])
	endswith(host, zone)
	not contains(trim_suffix(host, zone), ".")
}

declares(domain, host) if {
	some declared_host in declared[domain]
	covers(declared_host, host)
}

# A wildcard or placeholder mention, *.staging, stands for the hosts one label
# under its zone, so any of them declared covers it: a repository that names
# api.staging and console.staging one by one may mention *.staging without
# declaring a wildcard that would let consolv.staging through.
declares(domain, host) if {
	startswith(host, "*.")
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
