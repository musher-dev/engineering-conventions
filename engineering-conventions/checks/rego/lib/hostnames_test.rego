package conventions.lib.hostnames_test

import data.conventions.lib.hostnames

test_plain_and_multi_label_hosts if {
	hostnames.host(" console.example.dev", "example.dev") == "console"
	hostnames.host("api.staging.example.dev", "example.dev") == "api.staging"
	hostnames.host("/mesh.dev.example.dev", "example.dev") == "mesh.dev"
}

test_case_does_not_matter if {
	hostnames.host(`/Console.Example.DEV`, "example.dev") == "console"
}

test_a_full_stop_after_the_domain if {
	hostnames.host(" docs.example.dev.", "example.dev") == "docs"
}

test_a_longer_name_is_not_under_the_domain if {
	not hostnames.host(" console.example.devops", "example.dev")
	not hostnames.host(" console.example.dev.example.com", "example.dev")
	not hostnames.host(" console.example.dev-old", "example.dev")
}

test_url_encoding_before_a_host if {
	hostnames.host("%2Fauth.example.dev", "example.dev") == "auth"
	hostnames.host("%2fauth.example.dev", "example.dev") == "auth"
}

test_an_escape_with_no_host_after_it_is_a_placeholder if {
	hostnames.host("%2F.example.dev", "example.dev") == "*"
}

test_a_percent_sign_before_a_label_that_is_no_escape if {
	hostnames.host("%deploy.example.dev", "example.dev") == "deploy"
	hostnames.host("%2e2.example.dev", "example.dev") == "2e2"
}

test_printf_verbs_and_variables_are_placeholders if {
	hostnames.host("%s.example.dev", "example.dev") == "*"
	hostnames.host("%d.apps.example.dev", "example.dev") == "*.apps"
	hostnames.host("%s-preview.apps.example.dev", "example.dev") == "*-preview.apps"
	hostnames.host("$APP.example.dev", "example.dev") == "*"
	hostnames.host("$consolv.example.dev", "example.dev") == "*"
	hostnames.host("$app.staging.example.dev", "example.dev") == "*.staging"
}

test_a_placeholder_keeps_the_literal_fused_to_it if {
	hostnames.host(" -consolv.example.dev", "example.dev") == "*-consolv"
	hostnames.host("%d-consolv.example.dev", "example.dev") == "*-consolv"
	hostnames.host("$APP-consolv.example.dev", "example.dev") == "*-consolv"
	hostnames.host("}-consolv.example.dev", "example.dev") == "*-consolv"
	hostnames.host("%sconsolv.example.dev", "example.dev") == "sconsolv"
}

test_markdown_emphasis if {
	hostnames.host(" _consolv.example.dev_", "example.dev") == "consolv"
	hostnames.host(" __console.example.dev__", "example.dev") == "console"
	hostnames.host(" _console.example.dev_.", "example.dev") == "console"
	hostnames.host(" _dmarc.example.dev", "example.dev") == "_dmarc"
	not hostnames.host(" console.example.dev_x", "example.dev")
}

test_string_escapes_before_a_host if {
	hostnames.host(`/api.example.dev`, "example.dev") == "api"
	hostnames.host(`\x2Fapi.example.dev`, "example.dev") == "api"
	hostnames.host(`\nconsole.example.dev`, "example.dev") == "console"
	hostnames.host(`\tconsole.example.dev`, "example.dev") == "console"
	hostnames.host(`\bconsole.example.dev`, "example.dev") == "console"
}

test_placeholders_are_wildcards if {
	hostnames.host(".apps.example.dev", "example.dev") == "*.apps"
	hostnames.host("}-preview.apps.example.dev", "example.dev") == "*-preview.apps"
}

test_an_address_names_its_host if {
	hostnames.host("@mail.example.dev", "example.dev") == "mail"
}

test_covers if {
	hostnames.covers("console", "console")
	hostnames.covers("*.apps", "my-app.apps")
	hostnames.covers("*.apps", "*.apps")
	not hostnames.covers("*.apps", "a.b.apps")
	not hostnames.covers("*.apps", "apps")
	not hostnames.covers("console", "consolv")
	hostnames.covers("*.apps", "*-preview.apps")
	hostnames.covers("*", "*")
	not hostnames.covers("*", "console")
	not hostnames.covers("*", "*-consolv")
	not hostnames.covers("*", "api.staging")
}

test_a_placeholder_under_the_domain_needs_its_own_entry if {
	one := [{"domain": "example.dev", "hosts": ["console", "api.staging"]}]
	not hostnames.declares("example.dev", "*") with input as [declaration(one)]
	not hostnames.declares("example.dev", "*-consolv") with input as [declaration(one)]
	hostnames.declares("example.dev", "*.staging") with input as [declaration(one)]
	star := [{"domain": "example.dev", "hosts": ["*"]}]
	hostnames.declares("example.dev", "*") with input as [declaration(star)]
	not hostnames.declares("example.dev", "consolv") with input as [declaration(star)]
	apps := [{"domain": "example.dev", "hosts": ["*.apps"]}]
	hostnames.declares("example.dev", "*-preview.apps") with input as [declaration(apps)]
}

declaration(hostnames_entries) := {"path": ".repo/conventions.toml", "contents": {"hostnames": hostnames_entries}}

inventory(found) := {"path": "/tmp/inventory.json", "contents": {"conventions_inventory": {
	"files": [],
	"hostnames": found,
}}}

test_declared_hosts_add_up_and_lower if {
	entries := [
		{"domain": "Example.dev", "hosts": ["Console"]},
		{"domain": "example.dev", "hosts": ["docs", 3]},
		{"domain": "not a domain", "hosts": ["x"]},
		"not a table",
	]
	hostnames.declared == {"example.dev": {"console", "docs"}} with input as [declaration(entries)]
}

test_no_declaration_declares_nothing if {
	count(hostnames.domains) == 0 with input as []
	count(hostnames.domains) == 0 with input as [declaration("not a list")]
}

test_mentions_leave_out_the_declaration_and_fixtures if {
	entries := [{"domain": "example.dev", "hosts": ["console"]}]
	found := {"example.dev": [
		{"path": "docs/a.md", "line": 1, "text": " console.example.dev"},
		{"path": ".repo/conventions.toml", "line": 2, "text": " consolv.example.dev"},
		{"path": "./docs/b.md", "line": 3, "text": " console.example.devops"},
		{"path": "docs/c.md", "line": "4", "text": " docs.example.dev"},
	]}
	hostnames.mentions == {{"domain": "example.dev", "path": "docs/a.md", "line": 1, "host": "console"}} with input as [
		declaration(entries),
		inventory(found),
	]
	hostnames.searched == {"example.dev"} with input as [declaration(entries), inventory(found)]
}

test_nearest if {
	entries := [{"domain": "example.dev", "hosts": ["console", "docs", "api", "api.staging", "*.apps"]}]
	hostnames.nearest("example.dev", "consolv") == "console" with input as [declaration(entries)]
	hostnames.nearest("example.dev", "api.stagin") == "api.staging" with input as [declaration(entries)]
	not hostnames.nearest("example.dev", "q") with input as [declaration(entries)]
}

test_similarity if {
	hostnames.similarity("", "") == 0
	hostnames.similarity("ab", "ab") == 1
}
