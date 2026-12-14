package conventions.lib.repository_test

import data.conventions.lib.repository
import data.conventions.lib.testdata_test as td

legacy(contents) := [td.repository(object.union(td.identity, contents))]

named(name) := [td.named_inventory([], name)]

owned(owner, name) := [td.file("/tmp/inventory.json", {"conventions_inventory": {
	"files": [],
	"repository": {"name": name, "owner": owner},
}})]

test_name_comes_from_the_runner_then_an_obsolete_declaration if {
	repository.name == "platform-web" with input as array.concat(legacy({}), named("platform-web"))
	repository.name == "platform-api" with input as legacy({})
	not repository.name with input as [td.inventory([])]
	not repository.name with input as legacy({"name": ""})
}

test_owner_comes_from_the_runner_then_the_declared_team if {
	repository.owner == "acme" with input as array.concat(legacy({}), owned("acme", "platform-api"))
	repository.owner == "musher-dev" with input as legacy({})
	not repository.owner with input as named("platform-api")
}

test_component_is_declared_or_follows_the_system if {
	docs := array.concat(legacy({"component": "web"}), [td.declaration({"component": "operator-api"})])
	repository.component == "operator-api" with input as docs
	repository.component == "web" with input as legacy({"component": "web"})
	repository.component == "operator-console" with input as named("platform-operator-console")
	not repository.component with input as named("pelorus")
}

test_audience_is_declared if {
	repository.audience == "public" with input as [td.declaration({"audience": "public"})]
	repository.audience == "internal" with input as legacy({})
	not repository.audience with input as []
}

test_attestations_unavailable_only_when_private_or_internal if {
	repository.attestations_unavailable with input as [td.declaration({"visibility": "private"})]
	repository.attestations_unavailable with input as legacy({"visibility": "internal"})
	not repository.attestations_unavailable with input as [td.declaration({"visibility": "public"})]
	not repository.attestations_unavailable with input as legacy({})
	not repository.attestations_unavailable with input as [td.inventory([])]
}

test_layout_and_the_file_that_declares_it if {
	repository.layout == {"product": "a"} with input as [td.declaration({"layout": {"product": "a"}})]
	repository.layout_path == ".repo/conventions.toml" with input as [td.declaration({"layout": {"product": "a"}})]
	repository.layout == {"product": "b"} with input as legacy({"layout": {"product": "b"}})
	repository.layout_path == ".repo/repository.toml" with input as legacy({"layout": {"product": "b"}})
	repository.layout_path == ".repo/conventions.toml" with input as []
}
