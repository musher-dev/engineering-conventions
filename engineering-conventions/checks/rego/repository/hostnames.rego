# METADATA
# title: Hostnames
# description: >-
#   Every host a file mentions under a domain the conventions declaration
#   lists in [[hostnames]] is one it declares (REPO-23), and every host it
#   declares is still mentioned (REPO-24). The runner finds the mentions in
#   every text file (decision 0048); lib/hostnames.rego reads them.
# scope: package
# custom:
#   convention: EC-0049
package conventions.checks.repository.hostnames

import data.conventions.lib.files
import data.conventions.lib.findings as lib
import data.conventions.lib.hostnames

# REPO-23. One finding for each unknown host in each file, naming every line.
findings contains lib.finding("REPO-23", path, message) if {
	some mention in hostnames.mentions
	not hostnames.declares(mention.domain, mention.host)
	path := mention.path
	domain := mention.domain
	host := mention.host
	lines := sort({entry.line |
		some entry in hostnames.mentions
		entry.path == path
		entry.domain == domain
		entry.host == host
	})
	message := sprintf("%s %s, which [[hostnames]] in %s does not declare under %s; %s", [
		where(lines),
		hostnames.full(host, domain),
		files.declaration_path,
		domain,
		advice(domain, host),
	])
}

# REPO-24. Only under a domain the runner searched.
findings contains lib.finding("REPO-24", files.declaration_path, message) if {
	some domain in hostnames.searched
	some declared_host in hostnames.declared[domain]
	not mentioned(domain, declared_host)
	message := unmentioned(domain, declared_host)
}

mentioned(domain, declared_host) if {
	some mention in hostnames.mentions
	mention.domain == domain
	hostnames.covers(declared_host, mention.host)
}

where(lines) := sprintf("line %d mentions", [lines[0]]) if count(lines) == 1

where(lines) := sprintf("lines %s mention", [listed([sprintf("%d", [line]) | some line in lines])]) if count(lines) > 1

listed(items) := concat(" and ", [concat(", ", array.slice(items, 0, count(items) - 1)), items[count(items) - 1]])

advice(domain, host) := sprintf(
	"if it is a typo of %s, correct it; if it is a real host, add %q to hosts",
	[hostnames.full(hostnames.nearest(domain, host), domain), host],
)

advice(domain, host) := sprintf("if it is a real host, add %q to hosts; otherwise correct it", [host]) if {
	not hostnames.nearest(domain, host)
}

unmentioned(domain, declared_host) := sprintf(
	"hosts under %s lists %q, which already ends in the domain; list the host's labels alone, %q",
	[domain, declared_host, trim_suffix(declared_host, concat("", [".", domain]))],
) if {
	endswith(declared_host, concat("", [".", domain]))
}

unmentioned(domain, declared_host) := sprintf(
	"hosts under %s lists %q, but no file mentions %s; remove it, so the list holds only hosts in use",
	[domain, declared_host, hostnames.full(declared_host, domain)],
) if {
	not endswith(declared_host, concat("", [".", domain]))
}
