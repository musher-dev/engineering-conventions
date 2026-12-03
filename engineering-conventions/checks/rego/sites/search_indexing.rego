# METADATA
# title: Search indexing
# description: >-
#   Each site a repository publishes says whether search engines may index
#   it (SITE-01). A robots.txt committed under an indexable site's source
#   names the sitemap (SITE-02), and one under a site that is not indexable
#   disallows every path (SITE-05). The served robots.txt, the sitemap,
#   canonical links and response headers are judged in review.
# scope: package
# custom:
#   convention: EC-0048
package conventions.checks.sites.search_indexing

import data.conventions.lib.files
import data.conventions.lib.findings as lib

# SITE-01. A declared site that does not say.
findings contains lib.finding("SITE-01", files.outputs_path, message) if {
	some output in site_outputs
	not answered(output)
	message := sprintf(
		"site output %q does not say whether search engines may index it; %s",
		[output.id, answer],
	)
}

# SITE-01. A site by kind, with no site output to say it on.
findings contains lib.finding("SITE-01", files.repository_path, message) if {
	files.repository_declaration.kind in site_kinds
	count(site_outputs) == 0
	message := sprintf(
		"the repository's kind is %s but %s declares no site output; declare the site there and %s",
		[files.repository_declaration.kind, files.outputs_path, answer],
	)
}

# SITE-02
findings contains lib.finding("SITE-02", path, message) if {
	some output in site_outputs
	output.indexable == true
	some path, text in robots
	under(path, output.source)
	not has_line(text, sitemap_line)
	message := sprintf(
		"site %q is indexable but this robots.txt names no sitemap; add a line such as Sitemap: %s/sitemap.xml",
		[output.id, origin(output)],
	)
}

# SITE-05
findings contains lib.finding("SITE-05", path, message) if {
	some output in site_outputs
	output.indexable == false
	some path, text in robots
	under(path, output.source)
	not disallows_all(text)
	message := sprintf(
		"site %q is not indexable but this robots.txt does not disallow every path; %s",
		[output.id, disallow_all],
	)
}

answer := "add indexable = true or indexable = false"

disallow_all := "make it User-agent: * and Disallow: /"

# true or false, and nothing else, answers SITE-01.
answered(output) if is_boolean(output.indexable)

site_kinds := {"website", "documentation"}

site_outputs contains output if {
	some output in files.outputs_declaration.outputs
	is_object(output)
	output.kind == "site"
	is_string(output.id)
}

# Every committed robots.txt the runner embeds.
robots[path] := text if {
	some path, text in files.texts
	regex.match(`(^|/)robots\.txt$`, path)
}

# A path within an output's source: a directory ending in "/", or a file or
# directory named without one. A source of "." or "./" holds everything.
under(_, source) if source in {".", "./"}

under(path, source) if {
	endswith(source, "/")
	source != "./"
	startswith(path, source)
}

under(path, source) if {
	not endswith(source, "/")
	startswith(path, concat("", [source, "/"]))
}

# robots.txt field names are case-insensitive (RFC 9309), and a comment runs
# from # to the end of the line.
sitemap_line := `^\s*(?i:sitemap)\s*:\s*https?://\S+\s*(#.*)?$`

any_agent_line := `^\s*(?i:user-agent)\s*:\s*\*\s*(#.*)?$`

disallow_root_line := `^\s*(?i:disallow)\s*:\s*/\s*(#.*)?$`

has_line(text, pattern) if {
	some line in split(text, "\n")
	regex.match(pattern, trim_suffix(line, "\r"))
}

disallows_all(text) if {
	has_line(text, any_agent_line)
	has_line(text, disallow_root_line)
}

origin(output) := trim_suffix(output.location, "/") if {
	is_string(output.location)
	startswith(output.location, "https://")
} else := "https://<host>"
