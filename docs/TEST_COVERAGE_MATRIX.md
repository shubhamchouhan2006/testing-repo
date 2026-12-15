# Test coverage matrix

Generated from the `F-xx` feature tags of the 155 DHINEX regression tests (`DHINEX-*` IDs). Every status is **NOT RUN**: no test has been executed yet.
The 30 original end-to-end tests (`suites/e2e/`, tags `TC-0001` to `TC-0030`) are not part of this matrix; they carry their own TestForge case links.
Feature numbers refer to [FEATURE_INVENTORY.md](FEATURE_INVENTORY.md). Regenerate this table whenever tests are added or retagged.

| Feature | Name | Automated tests | Count | Coverage note |
|---|---|---|---|---|
| F-01 | Home page structure and page-wide checks | DHINEX-A11Y-001, DHINEX-A11Y-003, DHINEX-A11Y-009, DHINEX-A11Y-010, DHINEX-A11Y-011, DHINEX-A11Y-012, DHINEX-CONS-001, DHINEX-CONS-002, DHINEX-PERF-001, DHINEX-PERF-002, DHINEX-PERF-003, DHINEX-PERF-004, DHINEX-PERF-005, DHINEX-PERF-006, DHINEX-REG-009, DHINEX-RESP-001, DHINEX-RESP-002, DHINEX-RESP-003, DHINEX-RESP-004, DHINEX-RESP-005, DHINEX-RESP-006, DHINEX-RESP-007, DHINEX-RESP-008, DHINEX-SEO-014, DHINEX-SMOKE-001, DHINEX-SMOKE-003, DHINEX-SMOKE-008, DHINEX-UI-009, DHINEX-UI-013 | 29 | Sections, links, errors, performance, responsive layout |
| F-02 | Header and desktop navigation | DHINEX-A11Y-006, DHINEX-A11Y-007, DHINEX-FUNC-020, DHINEX-NAV-001, DHINEX-NAV-002, DHINEX-NAV-003, DHINEX-NAV-004, DHINEX-NAV-005, DHINEX-NAV-006, DHINEX-NAV-007, DHINEX-NAV-013, DHINEX-REG-002, DHINEX-REG-003, DHINEX-RESP-010, DHINEX-SMOKE-004, DHINEX-UI-001, DHINEX-UI-002, DHINEX-UI-003 | 18 | Menus, deep links, keyboard; scroll-progress bar not asserted |
| F-03 | Header call to action (appears after the hero) | DHINEX-REG-007, DHINEX-UI-004 | 2 | Hidden state, appearance, target |
| F-04 | Phone menu | DHINEX-A11Y-008, DHINEX-NAV-008, DHINEX-NAV-009, DHINEX-REG-006, DHINEX-RESP-009, DHINEX-RESP-011 | 6 | Open/close, navigation, ARIA, touch size |
| F-05 | Header scroll hairline and reading-progress bar | none | 0 | NOT AUTOMATED: purely visual (see EXECUTION_GUIDE) |
| F-06 | Hero | DHINEX-A11Y-002, DHINEX-NAV-010, DHINEX-REG-001, DHINEX-REG-004, DHINEX-SEO-011, DHINEX-SMOKE-002, DHINEX-UI-008 | 7 | Headline, statement, both buttons |
| F-07 | Delivery model (Plan to handover) | DHINEX-FUNC-001, DHINEX-FUNC-002, DHINEX-FUNC-003, DHINEX-FUNC-004, DHINEX-FUNC-005, DHINEX-FUNC-006, DHINEX-REG-003 | 7 | Phases, Previous/Next, situations (develop only) |
| F-08 | Services stage (nine services) | DHINEX-FUNC-007, DHINEX-FUNC-008, DHINEX-FUNC-009, DHINEX-FUNC-010, DHINEX-FUNC-011, DHINEX-FUNC-012, DHINEX-REG-001 | 7 | Tabs, anchors, deep links, bundled products |
| F-09 | Products story (CloudLens, TestForge) | DHINEX-FUNC-013, DHINEX-FUNC-014, DHINEX-FUNC-015, DHINEX-FUNC-016, DHINEX-FUNC-017, DHINEX-REG-002 | 6 | Switcher, story steps |
| F-10 | About and principles | DHINEX-FUNC-018, DHINEX-FUNC-019 | 2 | Statement and three principles |
| F-11 | Contact section | DHINEX-UI-014 | 1 | Heading, steps, form present |
| F-12 | Contact form fields | DHINEX-A11Y-005, DHINEX-FORM-001, DHINEX-FORM-002, DHINEX-FORM-003, DHINEX-FORM-004, DHINEX-FORM-005, DHINEX-FORM-006, DHINEX-FORM-007, DHINEX-FORM-008, DHINEX-FORM-009, DHINEX-NEG-010, DHINEX-NEG-011, DHINEX-NEG-012, DHINEX-REG-004, DHINEX-REG-006, DHINEX-REG-010, DHINEX-RESP-012, DHINEX-RESP-013 | 18 | Labels, attributes, limits, counter, no endpoint, responsive |
| F-13 | Contact form validation | DHINEX-NEG-001, DHINEX-NEG-002, DHINEX-NEG-003, DHINEX-NEG-004, DHINEX-NEG-005, DHINEX-NEG-006, DHINEX-NEG-007, DHINEX-NEG-008, DHINEX-NEG-009 | 9 | Email error, focus, ARIA, clearing |
| F-14 | Email draft (Gmail, Outlook, Email app, copy) | DHINEX-FORM-010, DHINEX-FORM-011, DHINEX-FORM-012 | 3 | Needs approval; links read, never opened; copy buttons not clicked (clipboard) |
| F-15 | Footer | DHINEX-FUNC-021, DHINEX-NAV-011, DHINEX-NAV-012, DHINEX-REG-005, DHINEX-SMOKE-005, DHINEX-UI-005, DHINEX-UI-006, DHINEX-UI-007 | 8 | Closing line, links, mailto, legal, back to top |
| F-16 | Analytics consent banner | DHINEX-CONS-004, DHINEX-FUNC-022, DHINEX-FUNC-023 | 3 | Live host only; only Decline is ever pressed |
| F-17 | Blog index and category filter | DHINEX-BLOG-001, DHINEX-BLOG-002, DHINEX-BLOG-003, DHINEX-BLOG-004, DHINEX-BLOG-005, DHINEX-BLOG-009 | 6 | Environment-aware; source-derived |
| F-18 | Blog post page | DHINEX-BLOG-006, DHINEX-BLOG-007 | 2 | Source-derived; related/adjacent posts and table of contents not asserted |
| F-19 | RSS feed | DHINEX-BLOG-008 | 1 | Source-derived |
| F-20 | 404 page | DHINEX-CONS-005, DHINEX-REG-008, DHINEX-SEO-012, DHINEX-SMOKE-006 | 4 | Status, content, title, layout |
| F-21 | Metadata (title, description, canonical, Open Graph, Twitter, JSON-LD) | DHINEX-SEO-001, DHINEX-SEO-002, DHINEX-SEO-003, DHINEX-SEO-004, DHINEX-SEO-005, DHINEX-SEO-007, DHINEX-SEO-008, DHINEX-SEO-013 | 8 | Home and blog post |
| F-22 | robots.txt and sitemap.xml | DHINEX-SEO-009, DHINEX-SEO-010, DHINEX-SEO-015, DHINEX-SMOKE-007 | 4 | Content and blog-dependent entries |
| F-23 | Images, icons and share image | DHINEX-A11Y-004, DHINEX-CONS-003, DHINEX-SEO-006, DHINEX-UI-010, DHINEX-UI-011, DHINEX-UI-012 | 6 | Loading, alt text, served |
| F-24 | Security headers and secure transport | DHINEX-CONS-006, DHINEX-CONS-007 | 2 | Hosting-layer headers; not applicable to a local server |
| F-25 | Staging IP screen | none | 0 | NOT AUTOMATED as a test: handled by the BLOCKED rule in Open Site Page; the suite never changes the allowlist |
| F-26 | Reduced motion | DHINEX-UI-015 | 1 | One content-visible check |

## Tests by category

| Category | ID prefix | Tests | Folder |
|---|---|---|---|
| accessibility | `DHINEX-A11Y-nnn` | 12 | `suites/accessibility/` |
| blog | `DHINEX-BLOG-nnn` | 9 | `suites/blog/` |
| console | `DHINEX-CONS-nnn` | 7 | `suites/console/` |
| forms | `DHINEX-FORM-nnn` | 12 | `suites/forms/` |
| functional | `DHINEX-FUNC-nnn` | 23 | `suites/functional/` |
| navigation | `DHINEX-NAV-nnn` | 13 | `suites/navigation/` |
| negative | `DHINEX-NEG-nnn` | 12 | `suites/negative/` |
| performance | `DHINEX-PERF-nnn` | 6 | `suites/performance/` |
| regression | `DHINEX-REG-nnn` | 10 | `suites/regression/` |
| responsive | `DHINEX-RESP-nnn` | 13 | `suites/responsive/` |
| seo | `DHINEX-SEO-nnn` | 15 | `suites/seo/` |
| smoke | `DHINEX-SMOKE-nnn` | 8 | `suites/smoke/` |
| ui | `DHINEX-UI-nnn` | 15 | `suites/ui/` |
| **Total** | | **155** | |
