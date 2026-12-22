# METADATA
# title: Compose files
# description: >-
#   A compose file's services run fixed images (IMAGE-13), publish their
#   ports on the loopback address only (IMAGE-14), and run a version of the
#   capability they label that every environment schema's range accepts
#   (IMAGE-15). Files under a tests/ or fixtures/ directory are test input
#   and are not judged.
# scope: package
# custom:
#   convention: EC-0050
package conventions.checks.container_images.compose

import data.conventions.lib.env
import data.conventions.lib.files
import data.conventions.lib.findings as lib
import data.conventions.lib.images
import data.conventions.lib.mise
import data.conventions.lib.versions

file_pattern := `^(docker-)?compose(\.[^/]+)?\.ya?ml$`

services contains {"path": doc.path, "name": name, "service": service} if {
	some doc in files.own_documents
	regex.match(file_pattern, files.basename(doc.path))
	not images.fixture_path(doc.path)
	is_object(doc.contents.services)
	some name, service in doc.contents.services
	is_object(service)
}

# IMAGE-13. With a build, the image is the name of what is built here.
findings contains lib.finding("IMAGE-13", entry.path, message) if {
	some entry in services
	not "build" in object.keys(entry.service)
	image := entry.service.image
	is_string(image)
	mise.floating_image(image)
	message := sprintf(
		"the service %s runs %s, which moves without a commit; name a fixed tag such as a version, or add a digest",
		[entry.name, image],
	)
}

# IMAGE-14
findings contains lib.finding("IMAGE-14", port.path, message) if {
	some port in published
	not loopback(port.host_ip)
	message := sprintf(
		"the service %s publishes %s on every network interface; bind it to 127.0.0.1, as in \"127.0.0.1:%s\"",
		[port.service, port.spec, loopback_example(port)],
	)
}

# IMAGE-15. A version outside a range a schema requires.
findings contains lib.finding("IMAGE-15", entry.path, message) if {
	some entry in labelled
	versions.parse(entry.version)
	some required in requirements
	required.capability == entry.capability
	not versions.satisfies(entry.version, required.version)
	message := sprintf(
		concat(" ", [
			"the service %s runs %s %s, but %s requires %s for %s; run a version in the range,",
			"and set %s to match",
		]),
		[entry.name, entry.capability, entry.version, required.path, required.version, required.id, version_label],
	)
}

# IMAGE-15. A capability without its version.
findings contains lib.finding("IMAGE-15", entry.path, message) if {
	some entry in labelled
	entry.version == ""
	some required in requirements
	required.capability == entry.capability
	message := sprintf(
		"the service %s labels %s %s but no %s; label the version of the engine it runs",
		[entry.name, capability_label, entry.capability, version_label],
	)
}

# IMAGE-15. A version that cannot be compared.
findings contains lib.finding("IMAGE-15", entry.path, message) if {
	some entry in labelled
	entry.version != ""
	not versions.parse(entry.version)
	some required in requirements
	required.capability == entry.capability
	message := sprintf(
		"the service %s labels %s %q, which is not a version; write the engine's version as integers separated by dots",
		[entry.name, version_label, entry.version],
	)
}

capability_label := "dev.musher.capability"

version_label := "dev.musher.capability-version"

# A service's labels as a map, from either form compose accepts: a mapping,
# or a list of KEY=VALUE strings.
labels(service) := {key: sprintf("%v", [value]) | some key, value in service.labels} if is_object(service.labels)

labels(service) := {parts[0]: concat("=", array.slice(parts, 1, count(parts))) |
	some item in service.labels
	is_string(item)
	parts := split(item, "=")
	count(parts) > 1
} if {
	is_array(service.labels)
}

# Every service that labels the capability it provides, with the version it
# labels, or "" when it labels none.
labelled contains {"path": entry.path, "name": entry.name, "capability": capability, "version": version} if {
	some entry in services
	service_labels := labels(entry.service)
	capability := service_labels[capability_label]
	version := object.get(service_labels, version_label, "")
}

# Every runtime instance an environment schema requires, with its range.
requirements contains {"path": path, "id": id, "capability": instance.capability, "version": instance.version} if {
	some path, contents in env.documents
	is_object(contents.requires)
	some id, instance in contents.requires
	is_string(instance.capability)
	versions.valid_range(instance.version)
}

loopback(ip) if ip in {"127.0.0.1", "::1", "[::1]", "localhost"}

# The same port bound to the loopback address; a port with no host side
# gets a placeholder for the one to choose.
loopback_example(port) := trim_prefix(port.spec, concat("", [port.host_ip, ":"])) if port.host_ip != ""

loopback_example(port) := port.spec if {
	port.host_ip == ""
	contains(port.spec, ":")
}

loopback_example(port) := sprintf("<host port>:%s", [port.spec]) if {
	port.host_ip == ""
	not contains(port.spec, ":")
}

# Every port a service publishes, as {path, service, spec, host_ip}. A port written with a variable is left alone: the
# environment decides it.
published contains port if {
	some entry in services
	some value in object.get(entry.service, "ports", [])
	port := object.union(
		{"path": entry.path, "service": entry.name},
		parse(value),
	)
}

# The short syntax: [HOST_IP:][HOST:]CONTAINER[/PROTOCOL], as a string or a
# bare number.
parse(value) := {"spec": sprintf("%d", [value]), "host_ip": ""} if is_number(value)

parse(value) := short(spec) if {
	is_string(value)
	not contains(value, "$")
	spec := regex.replace(value, `/[a-z]+$`, "")
}

# The long syntax.
parse(value) := {"spec": spec, "host_ip": host_ip} if {
	is_object(value)
	not contains(sprintf("%v", [value]), "$")
	host_ip := object.get(value, "host_ip", "")
	spec := sprintf("%v:%v", [object.get(value, "published", ""), object.get(value, "target", "")])
}

# An IPv6 address is bracketed; its colons are not separators.
short(spec) := {"spec": spec, "host_ip": ip} if {
	startswith(spec, "[")
	ip := concat("", [split(spec, "]")[0], "]"])
}

short(spec) := {"spec": spec, "host_ip": parts[0]} if {
	not startswith(spec, "[")
	parts := split(spec, ":")
	count(parts) == 3
}

short(spec) := {"spec": spec, "host_ip": ""} if {
	not startswith(spec, "[")
	parts := split(spec, ":")
	count(parts) == 2
}

short(spec) := {"spec": spec, "host_ip": ""} if {
	not startswith(spec, "[")
	not contains(spec, ":")
}
