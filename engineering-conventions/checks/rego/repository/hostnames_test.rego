package conventions.checks.repository.hostnames_test

import data.conventions.checks.repository.hostnames
import data.conventions.lib.testdata_test as td

declared(hosts) := td.declaration({"hostnames": [{"domain": "example.dev", "hosts": hosts}]})

searched(found) := td.file("/tmp/inventory.json", {"conventions_inventory": {
	"files": [],
	"hostnames": {"example.dev": found},
}})

mention(path, line, text) := {"path": path, "line": line, "text": text}

messages(found, id) := {f.message | some f in found; f.id == id}

test_declared_hosts_in_use if {
	found := hostnames.findings with input as [
		declared(["console", "*.apps"]),
		searched([mention("a.md", 1, " console.example.dev"), mention("a.md", 2, ".apps.example.dev")]),
	]
		with data.conventions.index as td.index
	count(found) == 0
}

test_a_wildcard_mention_is_declared_by_a_host_under_its_zone if {
	found := hostnames.findings with input as [
		declared(["api.staging"]),
		searched([mention("a.md", 1, ".staging.example.dev"), mention("a.md", 2, " api.staging.example.dev")]),
	]
		with data.conventions.index as td.index
	count(found) == 0
}

test_repo_23_wildcard_mention_with_nothing_under_its_zone if {
	found := hostnames.findings with input as [
		declared(["api", "api.staging.eu"]),
		searched([mention("a.md", 1, ".staging.example.dev"), mention("a.md", 2, " api.example.dev")]),
	]
		with data.conventions.index as td.index
	td.pairs(found) == {["REPO-23", "a.md"], ["REPO-24", ".repo/conventions.toml"]}
}

test_repo_23_unknown_host_names_every_line_and_the_nearest if {
	found := hostnames.findings with input as [
		declared(["console", "docs"]),
		searched([
			mention("src/links.ts", 3, `"consolv.example.dev`),
			mention("src/links.ts", 12, "/consolv.example.dev"),
			mention("src/links.ts", 40, " consolv.example.dev"),
			mention("README.md", 1, " console.example.dev"),
			mention("README.md", 2, " docs.example.dev"),
		]),
	]
		with data.conventions.index as td.index
	td.pairs(found) == {["REPO-23", "src/links.ts"]}
	messages(found, "REPO-23") == {concat("", [
		"lines 3, 12 and 40 mention consolv.example.dev, which [[hostnames]] in .repo/conventions.toml ",
		"does not declare under example.dev; if it is a typo of console.example.dev, correct it; ",
		`if it is a real host, add "consolv" to hosts`,
	])}
}

test_repo_23_two_lines if {
	found := hostnames.findings with input as [
		declared(["console"]),
		searched([
			mention("a.md", 1, " console.example.dev"),
			mention("b.md", 7, " consolv.example.dev"),
			mention("b.md", 9, " consolv.example.dev"),
		]),
	]
		with data.conventions.index as td.index
	startswith(messages(found, "REPO-23")[_], "lines 7 and 9 mention consolv.example.dev")
}

test_repo_23_unknown_host_like_nothing_declared if {
	found := hostnames.findings with input as [
		declared(["console"]),
		searched([mention("a.md", 1, " console.example.dev"), mention("a.md", 2, " q.example.dev")]),
	]
		with data.conventions.index as td.index
	messages(found, "REPO-23") == {concat("", [
		"line 2 mentions q.example.dev, which [[hostnames]] in .repo/conventions.toml does not declare ",
		`under example.dev; if it is a real host, add "q" to hosts; otherwise correct it`,
	])}
}

test_repo_23_empty_hosts if {
	found := hostnames.findings with input as [declared([]), searched([mention("a.md", 1, " api.example.dev")])]
		with data.conventions.index as td.index
	td.pairs(found) == {["REPO-23", "a.md"]}
}

test_repo_24_unmentioned_and_suffixed_hosts if {
	found := hostnames.findings with input as [
		declared(["console", "legacy", "docs.example.dev"]),
		searched([mention("a.md", 1, " console.example.dev")]),
	]
		with data.conventions.index as td.index
	td.pairs(found) == {["REPO-24", ".repo/conventions.toml"]}
	messages(found, "REPO-24") == {
		concat("", [
			`hosts under example.dev lists "legacy", but no file mentions legacy.example.dev; `,
			"remove it, so the list holds only hosts in use",
		]),
		concat("", [
			`hosts under example.dev lists "docs.example.dev", which already ends in the domain; `,
			`list the host's labels alone, "docs"`,
		]),
	}
}

test_repo_24_needs_a_search if {
	count(hostnames.findings) == 0 with input as [declared(["console"]), td.inventory([])]
		with data.conventions.index as td.index
}

test_nothing_without_a_declaration if {
	count(hostnames.findings) == 0 with input as [searched([mention("a.md", 1, " consolv.example.dev")])]
		with data.conventions.index as td.index
}

test_repo_23_a_placeholder_under_the_domain_needs_its_own_entry if {
	found := hostnames.findings with input as [
		declared(["console"]),
		searched([
			mention("a.sh", 1, "$consolv.example.dev"),
			mention("a.sh", 2, " -consolv.example.dev"),
			mention("a.sh", 3, "%d-consolv.example.dev"),
			mention("a.sh", 4, " console.example.dev"),
		]),
	]
		with data.conventions.index as td.index
	messages(found, "REPO-23") == {
		concat("", [
			"line 1 mentions *.example.dev, which [[hostnames]] in .repo/conventions.toml does not declare under ",
			"example.dev; a placeholder for any host directly under the domain, such as a variable; if the files ",
			`may name a host that way, add "*" to hosts, which covers no real host; otherwise name the host`,
		]),
		concat("", [
			"lines 2 and 3 mention *-consolv.example.dev, which [[hostnames]] in .repo/conventions.toml does not ",
			`declare under example.dev; if it is a typo of console.example.dev, correct it; if it is a real host, `,
			`add "*-consolv" to hosts`,
		]),
	}
}

test_a_placeholder_under_the_domain_declared_by_star if {
	found := hostnames.findings with input as [
		declared(["*", "console"]),
		searched([mention("a.sh", 1, "$APP.example.dev"), mention("a.sh", 2, " console.example.dev")]),
	]
		with data.conventions.index as td.index
	count(found) == 0
}
