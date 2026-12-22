package conventions.checks.container_images.compose_test

import data.conventions.checks.container_images.compose
import data.conventions.lib.testdata_test as td

path := ".devcontainer/stacks/postgres/compose.yaml"

document(services) := [td.file(path, {"services": services}), td.inventory([path])]

postgres(ports) := {"postgres": {"image": "pgvector/pgvector:0.8.5-pg17", "ports": ports}}

messages(found, id) := {f.message | some f in found; f.id == id}

test_a_conforming_compose_file if {
	count(compose.findings) == 0 with input as document(postgres(["127.0.0.1:15432:5432"]))
}

test_the_product_directory_is_checked_too if {
	docs := [td.file("platform-api/docker/compose.yaml", {"services": postgres(["5432:5432"])})]
	td.pairs(compose.findings) == {["IMAGE-14", "platform-api/docker/compose.yaml"]} with input as docs
}

test_test_input_is_ignored if {
	docs := [td.file("tests/fixtures/x/compose.yaml", {"services": postgres(["5432:5432"])})]
	count(compose.findings) == 0 with input as docs
}

test_image_13_a_built_image_has_no_tag_to_fix if {
	services := {"api": {"build": {"context": ".."}, "image": "platform-api"}}
	count(compose.findings) == 0 with input as document(services)
}

test_image_13_floating_images if {
	services := {
		"a": {"image": "redis"},
		"b": {"image": "pgvector/pgvector:latest"},
		"c": {"image": "ghcr.io/azimuttapp/azimutt:main@sha256:f5a8"},
		"d": {"image": "${IMAGE:-redis:7}"},
		"e": {"build": "./e"},
	}
	found := compose.findings with input as document(services)
	td.pairs(found) == {["IMAGE-13", path]}
	count(messages(found, "IMAGE-13")) == 2
}

test_image_14_every_interface if {
	found := compose.findings with input as document(postgres([
		"15432:5432", 5433, "5434", "0.0.0.0:15435:5435",
		{"target": 5436, "published": 15436},
	]))
	messages(found, "IMAGE-14") == {
		every_interface("15432:5432", "127.0.0.1:15432:5432"),
		every_interface("5433", "127.0.0.1:<host port>:5433"),
		every_interface("5434", "127.0.0.1:<host port>:5434"),
		every_interface("0.0.0.0:15435:5435", "127.0.0.1:15435:5435"),
		every_interface("15436:5436", "127.0.0.1:15436:5436"),
	}
}

every_interface(spec, example) := sprintf(
	"the service postgres publishes %s on every network interface; bind it to 127.0.0.1, as in %q",
	[spec, example],
)

test_image_14_loopback_forms_pass if {
	docs := document(postgres([
		"127.0.0.1:15432:5432/tcp",
		"[::1]:15433:6379",
		{"target": 5434, "published": "15434", "host_ip": "127.0.0.1"},
		"${PORT:-15435}:5435",
	]))
	count(compose.findings) == 0 with input as docs
}

schema_path := "platform-api/env.schema.yaml"

requiring(capability, range) := td.file(schema_path, {
	"service": "platform-api",
	"bindings": {},
	"requires": {"cache": {"capability": capability, "version": range, "description": "Counters."}},
})

stack(labels) := [
	requiring("valkey", ">=9, <10"),
	td.file(path, {"services": {"valkey": {"image": "valkey/valkey:9.0.1", "labels": labels}}}),
	td.inventory([path, schema_path]),
]

test_image_15_a_version_in_range if {
	labels := {"dev.musher.capability": "valkey", "dev.musher.capability-version": "9.0.1"}
	count(compose.findings) == 0 with input as stack(labels)
	listed := ["dev.musher.capability=valkey", "dev.musher.capability-version=9", "other"]
	count(compose.findings) == 0 with input as stack(listed)
}

test_image_15_unlabelled_and_unrequired_services_are_silent if {
	count(compose.findings) == 0 with input as stack({"maintainer": "x"})
	labels := {"dev.musher.capability": "postgresql", "dev.musher.capability-version": "17"}
	count(compose.findings) == 0 with input as stack(labels)
}

test_image_15_a_version_outside_the_range if {
	found := compose.findings with input as stack(["dev.musher.capability=valkey", "dev.musher.capability-version=8.1.3"])
	messages(found, "IMAGE-15") == {concat(" ", [
		"the service valkey runs valkey 8.1.3, but platform-api/env.schema.yaml requires >=9, <10 for cache;",
		"run a version in the range, and set dev.musher.capability-version to match",
	])}
	td.pairs(found) == {["IMAGE-15", path]}
	above := {"dev.musher.capability": "valkey", "dev.musher.capability-version": "10.0"}
	count(compose.findings) == 1 with input as stack(above)
}

test_image_15_a_number_label if {
	labels := {"dev.musher.capability": "valkey", "dev.musher.capability-version": 9}
	count(compose.findings) == 0 with input as stack(labels)
}

test_image_15_no_version if {
	found := compose.findings with input as stack({"dev.musher.capability": "valkey"})
	messages(found, "IMAGE-15") == {concat(" ", [
		"the service valkey labels dev.musher.capability valkey but no dev.musher.capability-version;",
		"label the version of the engine it runs",
	])}
}

test_image_15_not_a_version if {
	labels := {"dev.musher.capability": "valkey", "dev.musher.capability-version": "9-alpine"}
	found := compose.findings with input as stack(labels)
	messages(found, "IMAGE-15") == {concat(" ", [
		`the service valkey labels dev.musher.capability-version "9-alpine", which is not a version;`,
		"write the engine's version as integers separated by dots",
	])}
}
