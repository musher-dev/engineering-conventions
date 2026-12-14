---
id: EC-0048
title: Search indexing
summary: >-
  Each site a repository publishes says in its outputs declaration whether
  search engines may index it. An indexable site names its sitemap in
  robots.txt, lists its pages in that sitemap and gives each page one
  canonical link; a site that is not indexable, and every API host, disallows
  every path in robots.txt and sends X-Robots-Tag noindex. No served page
  carries an internal identifier such as a source file path.
status: draft
topic: sites
applies_to:
  paths:
    - .repo/outputs.toml
    - .repo/conventions.toml
    - "**/robots.txt"
created: 2026-12-02
owners:
  - "@justinmerrell"
authority: self
migration: authoritative
references:
  - title: "RFC 9309: Robots Exclusion Protocol"
    url: https://www.rfc-editor.org/rfc/rfc9309
  - title: "Sitemaps XML format"
    url: https://www.sitemaps.org/protocol.html
  - title: "RFC 6596: The Canonical Link Relation"
    url: https://www.rfc-editor.org/rfc/rfc6596
  - title: "Google Search Central: Robots meta tag and X-Robots-Tag HTTP header"
    url: https://developers.google.com/search/docs/crawling-indexing/robots-meta-tag
requirements:
  - id: SITE-01
    title: Each site a repository publishes declares whether search engines may index it
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: conftest
      package: conventions.checks.sites.search_indexing
  - id: SITE-02
    title: A committed robots.txt of an indexable site names the site's sitemap
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: conftest
      package: conventions.checks.sites.search_indexing
  - id: SITE-03
    title: An indexable site serves a robots.txt with a Sitemap line and a sitemap that lists each of its pages
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: review
  - id: SITE-04
    title: Each page of an indexable site carries exactly one canonical link
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: review
  - id: SITE-05
    title: A committed robots.txt of a site that is not indexable disallows every path
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: conftest
      package: conventions.checks.sites.search_indexing
  - id: SITE-06
    title: A site that is not indexable, and every API host, sends X-Robots-Tag noindex and serves a disallow-all robots.txt
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: review
  - id: SITE-07
    title: A served page carries no internal identifier, such as a source file path
    status: proposed
    severity: warning
    since: 0.9.9
    validation:
      engine: review
---

# Search indexing

A site nobody decided about ends up in whatever state its framework's defaults leave it. A public site then ships with
no sitemap, so search engines find its pages slowly or not at all, and with no canonical links, so a page reachable at
two URLs is indexed at the one nobody chose. A signed-in application or an API host, meant for no search engine, gets
crawled instead, and its sign-in page and error responses are indexed as though they were content. This convention
makes each site say which it is, and then asks for what that answer requires.

## Scope

This convention covers every site a repository publishes: a `site` output in `.repo/outputs.toml`
([EC-0007](../outputs/outputs-declaration.md)), or a repository whose conventions declaration names the `website` or
`documentation` profile ([EC-0001](../adoption/conventions-declaration.md)), the same trigger as
[COPY-01](../copy/public-copy.md#copy-01). SITE-06 also covers every host that serves an API, whether or not the
repository declares it as a site.

A site is **indexable** when search engines are meant to list its pages: a marketing site or public documentation. A
signed-in application, a preview deployment, an internal tool and an API host are not.

## Status and authority

This convention is a **draft** owned by this repository (`authority: self`), and every requirement is `proposed` at
severity `warning`, like every requirement in the 0.x series.

Only part of it can be checked from a repository. The declaration (SITE-01) and a `robots.txt` committed under a
site's `source` (SITE-02, SITE-05) are in the files, and conftest reads them. A `robots.txt` a framework generates at
build time, the sitemap, each page's canonical link, the response headers and what a built page serializes exist only
on the served site, so SITE-03, SITE-04, SITE-06 and SITE-07 are judged in review. A site can verify them itself, in
the end-to-end tests that already fetch its pages.

## Requirements

### SITE-01

**Each site a repository publishes declares whether search engines may index it.**

Every other requirement here depends on the answer, and a site that never gives one is the failure this convention
exists to prevent. The answer is `indexable = true` or `indexable = false` on the site's output in
`.repo/outputs.toml`, beside the `location` it is served from. A repository whose profile is `website` or `documentation`
and that declares no `site` output is reported on its conventions declaration: it declares the site, with the key.

**Correct:**

```toml
[[outputs]]
id = "docs-site"
kind = "site"
source = "docs/"
publish_workflow = "deploy-docs.yml"
location = "https://docs.example.com"
docs = "docs/README.md"
indexable = true
```

**Incorrect:**

```toml
[[outputs]]
id = "docs-site"
kind = "site"
source = "docs/"
publish_workflow = "deploy-docs.yml"
location = "https://docs.example.com"
docs = "docs/README.md"
# Nothing says whether search engines should list it.
```

Checked by: conftest · Severity: warning · Since: 0.9.9

### SITE-02

**A committed robots.txt of an indexable site names the site's sitemap.**

A search engine reads `robots.txt` before anything else on a host, and its `Sitemap:` line is how it finds the sitemap
without being told by hand. A `robots.txt` that allows crawling but names no sitemap leaves the engine to discover
pages one link at a time.

The check reads every file named `robots.txt` under an indexable site's `source` and needs a `Sitemap:` line with an
absolute URL; field names are case-insensitive ([RFC 9309](https://www.rfc-editor.org/rfc/rfc9309)). A `robots.txt`
the site generates at build time is not in the repository, so SITE-03 covers it in review.

**Correct:**

```text
User-agent: *
Allow: /
Sitemap: https://docs.example.com/sitemap.xml
```

**Incorrect:**

```text
User-agent: *
Allow: /
```

Checked by: conftest · Severity: warning · Since: 0.9.9

### SITE-03

**An indexable site serves a robots.txt with a Sitemap line and a sitemap that lists each of its pages.**

This is SITE-02 as served, wherever the files come from. `/robots.txt` answers 200 with a `Sitemap:` line, the
sitemap it names answers 200 in the [sitemaps.org format](https://www.sitemaps.org/protocol.html), and every page a
visitor can reach from the site's navigation is in it, at the URL its canonical link gives (SITE-04). A sitemap that
lists a URL answering 404 or redirecting is as wrong as one that leaves a page out.

**Correct:** `/robots.txt` names `https://docs.example.com/sitemap.xml`, which lists every page at its canonical URL.

**Incorrect:** `/sitemap.xml` answers 404, or lists `/guide` while the page's canonical URL is `/guide/`.

Checked by: review · Severity: warning · Since: 0.9.9

### SITE-04

**Each page of an indexable site carries exactly one canonical link.**

A page reachable at more than one URL, with and without a trailing slash, with a query string, or at an old path that
still answers, is indexed at whichever URL the search engine picks. `<link rel="canonical">` names the one URL that
counts ([RFC 6596](https://www.rfc-editor.org/rfc/rfc6596)). It is absolute, it points at a URL that answers 200, and
there is only one: an engine that finds two ignores both.

**Correct:**

```html
<link rel="canonical" href="https://docs.example.com/guide/">
```

**Incorrect:**

```html
<!-- No canonical link, or two from a layout and a page that each add one. -->
<link rel="canonical" href="/guide">
<link rel="canonical" href="https://docs.example.com/guide/">
```

Checked by: review · Severity: warning · Since: 0.9.9

### SITE-05

**A committed robots.txt of a site that is not indexable disallows every path.**

A site that is not meant to be found and serves a `robots.txt` that allows crawling invites the crawl it should turn
away. The check reads every file named `robots.txt` under the `source` of a site declared `indexable = false`, and needs
a `User-agent: *` line and a `Disallow: /` line. It does not parse groups: a file that also allows a path for some
agent is judged in review under SITE-06.

**Correct:**

```text
User-agent: *
Disallow: /
```

**Incorrect:**

```text
User-agent: *
Allow: /
```

Checked by: conftest · Severity: warning · Since: 0.9.9

### SITE-06

**A site that is not indexable, and every API host, sends X-Robots-Tag noindex and serves a disallow-all robots.txt.**

`robots.txt` stops a crawl, but a search engine still lists a URL it found linked elsewhere, with no content, unless
the response itself says not to. `X-Robots-Tag: noindex` on every response does that for any content type, an API's
JSON and error pages included, where a `<meta name="robots">` tag cannot be put. Both are needed: the header keeps
what is found out of the index, and `robots.txt` keeps the crawler from spending requests on the host at all. An API
host is covered whether or not the repository declares it as a site.

**Correct:**

```text
GET https://app.example.com/sign-in
X-Robots-Tag: noindex

GET https://api.example.com/robots.txt
User-agent: *
Disallow: /
```

**Incorrect:** `https://api.example.com/robots.txt` answers 404, and its responses carry no `X-Robots-Tag`.

Checked by: review · Severity: warning · Since: 0.9.9

### SITE-07

**A served page carries no internal identifier, such as a source file path.**

A static site generator knows which file each page came from, and a template that serializes the whole page object
into a data attribute or an inline script ships that knowledge too. Source file paths, repository-relative paths,
internal hostnames and build-machine paths then show up in search snippets and in what an agent reads from the page.
They tell a reader nothing and tell everyone how the site is built. A page serializes only the fields it renders.

**Correct:**

```html
<article data-slug="2026-10-01-release">
```

**Incorrect:**

```html
<article data-source="content/changelog/2026-10-01-release.md">
```

Checked by: review · Severity: warning · Since: 0.9.9

## References

- [RFC 9309: Robots Exclusion Protocol](https://www.rfc-editor.org/rfc/rfc9309)
- [Sitemaps XML format](https://www.sitemaps.org/protocol.html)
- [RFC 6596: The Canonical Link Relation](https://www.rfc-editor.org/rfc/rfc6596)
- [Google Search Central: Robots meta tag and X-Robots-Tag HTTP header](https://developers.google.com/search/docs/crawling-indexing/robots-meta-tag)
