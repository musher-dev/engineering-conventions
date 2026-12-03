package conventions.checks.sites.search_indexing_test

import data.conventions.checks.sites.search_indexing
import data.conventions.lib.testdata_test as td

site(extra) := object.union(
	{
		"id": "docs-site",
		"kind": "site",
		"source": "docs/",
		"location": "https://docs.example.com",
	},
	extra,
)

# The inventory, with the text of each robots.txt the runner embeds.
texts(robots) := td.file("/tmp/inventory.json", {"conventions_inventory": {
	"files": [path | some path, _ in robots],
	"texts": robots,
}})

repo(output, robots) := [td.outputs([output]), texts(robots)]

with_sitemap := "User-agent: *\nAllow: /\nSitemap: https://docs.example.com/sitemap.xml\n"

without_sitemap := "User-agent: *\nAllow: /\n"

disallow_all := "User-agent: *\nDisallow: /\n"

test_a_declared_site_passes if {
	count(search_indexing.findings) == 0 with input as repo(site({"indexable": true}), {})
	count(search_indexing.findings) == 0 with input as repo(site({"indexable": false}), {})
}

test_a_site_that_does_not_say_is_reported_on_its_outputs_declaration if {
	found := search_indexing.findings with input as repo(site({}), {})
	td.pairs(found) == {["SITE-01", ".repo/outputs.toml"]}
}

test_a_string_is_not_an_answer if {
	found := search_indexing.findings with input as repo(site({"indexable": "yes"}), {})
	td.pairs(found) == {["SITE-01", ".repo/outputs.toml"]}
}

test_a_website_kind_without_a_site_output_is_reported_on_its_identity if {
	website := td.repository(object.union(td.identity, {"kind": "website"}))
	found := search_indexing.findings with input as [website, texts({})]
	td.pairs(found) == {["SITE-01", ".repo/repository.toml"]}
}

test_a_repository_without_a_site_is_not_checked if {
	count(search_indexing.findings) == 0 with input as [td.outputs([td.image_output]), texts({})]
}

test_an_indexable_robots_without_a_sitemap_is_reported if {
	found := search_indexing.findings with input as repo(
		site({"indexable": true}),
		{"docs/static/robots.txt": without_sitemap},
	)
	td.pairs(found) == {["SITE-02", "docs/static/robots.txt"]}
}

test_the_sitemap_field_is_case_insensitive if {
	count(search_indexing.findings) == 0 with input as repo(
		site({"indexable": true}),
		{"docs/static/robots.txt": "user-agent: *\r\nsitemap: https://docs.example.com/sitemap.xml\r\n"},
	)
}

test_a_relative_sitemap_is_not_enough if {
	found := search_indexing.findings with input as repo(
		site({"indexable": true}),
		{"docs/static/robots.txt": "User-agent: *\nSitemap: /sitemap.xml\n"},
	)
	td.pairs(found) == {["SITE-02", "docs/static/robots.txt"]}
}

test_a_robots_outside_the_source_is_not_read if {
	count(search_indexing.findings) == 0 with input as repo(
		site({"indexable": true}),
		{"other/robots.txt": without_sitemap, "docs-old/robots.txt": without_sitemap},
	)
}

test_a_root_source_holds_every_robots if {
	found := search_indexing.findings with input as repo(
		site({"indexable": true, "source": "."}),
		{"public/robots.txt": without_sitemap},
	)
	td.pairs(found) == {["SITE-02", "public/robots.txt"]}
}

test_a_file_source_without_a_slash_is_a_directory_prefix if {
	found := search_indexing.findings with input as repo(
		site({"indexable": true, "source": "docs"}),
		{"docs/robots.txt": with_sitemap, "docs/public/robots.txt": without_sitemap},
	)
	td.pairs(found) == {["SITE-02", "docs/public/robots.txt"]}
}

test_a_non_indexable_robots_that_disallows_all_passes if {
	count(search_indexing.findings) == 0 with input as repo(
		site({"indexable": false}),
		{"docs/static/robots.txt": disallow_all},
	)
}

test_a_non_indexable_robots_that_allows_crawling_is_reported if {
	found := search_indexing.findings with input as repo(
		site({"indexable": false}),
		{"docs/static/robots.txt": with_sitemap},
	)
	td.pairs(found) == {["SITE-05", "docs/static/robots.txt"]}
}

test_disallowing_a_subpath_is_not_disallowing_all if {
	found := search_indexing.findings with input as repo(
		site({"indexable": false}),
		{"docs/static/robots.txt": "User-agent: *\nDisallow: /admin\n"},
	)
	td.pairs(found) == {["SITE-05", "docs/static/robots.txt"]}
}

test_the_sitemap_message_names_the_site_origin if {
	found := search_indexing.findings with input as repo(
		site({"indexable": true}),
		{"docs/static/robots.txt": without_sitemap},
	)
	some f in found
	contains(f.message, "Sitemap: https://docs.example.com/sitemap.xml")
}
