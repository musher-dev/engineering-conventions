# Sites

These conventions govern how the sites a repository publishes present themselves to search engines and crawlers: the
declaration of whether each site may be indexed, and the `robots.txt`, sitemap, canonical links and response headers
that answer follows from.

The governing rule, in one sentence:

> **Say whether each site may be indexed, then serve exactly what that answer requires.**

A repository with no site meets every requirement; they apply once it publishes one.

## Status

The convention is a **draft**, owned by this repository, and every requirement is `proposed` at severity `warning`.

## Who is checked

`base-repo` selects the family, so every profile does. SITE-01, SITE-02 and SITE-05 apply to a repository that
declares a `site` output in `.repo/outputs.toml` or whose kind is `website` or `documentation`, the same trigger as
COPY-01, and conftest checks them. SITE-03, SITE-04, SITE-06 and SITE-07 are about the served site, which no check of
the repository can see, and are judged in review; SITE-06 covers every API host as well.

## Reading order

| Convention | Requirements | Covers |
| --- | --- | --- |
| [EC-0048 Search indexing](search-indexing.md) | SITE-01 – SITE-07 | The indexable declaration, robots.txt, the sitemap, canonical links, X-Robots-Tag and what a page serializes |

## Quick reference

| Write | Not |
| --- | --- |
| `indexable = true` or `indexable = false` on each `site` output | A `site` output that says neither |
| `Sitemap: https://docs.example.com/sitemap.xml` in an indexable site's `robots.txt` | A `robots.txt` that names no sitemap |
| One absolute `<link rel="canonical">` per page | None, or two |
| `Disallow: /` and `X-Robots-Tag: noindex` on a site that is not indexable and on an API host | A signed-in app or API host open to crawling |
| A page that serializes only the fields it renders | A source file path in a data attribute |
