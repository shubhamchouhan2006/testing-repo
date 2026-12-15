# DHINEX website: feature inventory

Source of truth: `https://github.com/dhinex-io/dhinex-website`, branch **`develop`**, commit
**`8603627540ae51a1a73689c750e2eb4d64a481a2`** (2026-11-30, "Bump content to latest main; add staging:allow-ip script").
Blog content: submodule `dhinex-content` at `4a8d0b9da1f776564d323e4a166894a0b2851441`.

The inventory was read from the source code. Where a feature could also be seen on the live site
(`https://dhinex.io`, built from `main`) with read-only page loads, it is marked **verified on live**. Everything
else is **source-derived**: the tests exist but their selectors have not been confirmed against a rendered page, and
those tests carry the tag `unverified-selector`.

## Differences between `develop` (staging) and `main` (live)

`develop` is 136 commits ahead of `main`. A read-only probe of the live site on 2026-12-03 showed:

| Area | Live (`main`) | `develop` (source) |
|---|---|---|
| Blog | `/blogs` shows the not-found page; no sitemap entry; no "Field notes" menu link | Enabled (`PREVIEW.blog = true`); 9 posts, all `draft: true`, shown on develop/staging builds only |
| Delivery section | Phase strip only (labels "Plan: Assessment", "Build: Delivery", "Run: Managed operations", "Handover") | Adds a situation picker (6 buttons, `aria-pressed`) |
| Footer "Cookie settings" button | Not present | Present on live hosts |
| `/.well-known/security.txt` | 404 | File exists in `public/` |
| Staging IP screen | n/a | Staging builds only; fails closed unless the visitor's IP is allowlisted |

The suite is written for `develop`/staging and tolerates the live site where it can (environment flags in
`variables/config.robot`).

## Features

Feature IDs are used as `F-xx` tags on the tests (see [TEST_COVERAGE_MATRIX.md](TEST_COVERAGE_MATRIX.md)).

| ID | Feature | Where in the source | Status |
|---|---|---|---|
| F-01 | Home page `/`: sections `#top`, `#deliver`, `#services`, `#products`, `#about`, `#blog` (only when posts exist), `#contact` | `components/home/sections.tsx` | Verified on live (blog section: source-derived) |
| F-02 | Header: skip link, wordmark `/#top`, desktop menus "What we engineer", "Our platforms", "How we work", link "Plan to handover", LinkedIn | `components/layout/Header.tsx`, `nav/*` | Verified on live |
| F-03 | Header button "Book a working session", hidden until the page is scrolled past 60% of a screen | `Header.tsx` | Verified on live |
| F-04 | Phone menu (below 1024 px): accordion, Escape, backdrop, closes on a link | `Header.tsx`, `nav/MobileMenu.tsx` | Verified on live |
| F-05 | Header hairline and reading-progress bar | `Header.tsx` | Source-derived; **not automated** (visual only) |
| F-06 | Hero: H1 "Where complexity meets clarity.", statement, buttons "Book a working session" and "See services" | `components/sections/Hero.tsx` | Verified on live |
| F-07 | Delivery model: Plan, Build, Run, Handover; Previous/Next; situation picker (6) | `Deliver.tsx`, `deliver/SituationLifecycle.tsx` | Phase strip verified on live; Previous/Next and situations source-derived |
| F-08 | Services: overview and three families, nine services, `#service-*` anchors, bundled products | `services/ServicesStage*.tsx`, `content/services.ts` | Verified on live |
| F-09 | Products: CloudLens and TestForge, switcher, overview plus four steps each | `ProductsStory.tsx`, `content/products.ts` | Switcher verified on live; step buttons source-derived |
| F-10 | About: "Who we are", three principles | `About.tsx` | Verified on live |
| F-11 | Contact section: "What happens next", form | `Contact.tsx` | Verified on live |
| F-12 | Contact form: Name, Work email (required), Company, optional "Where you are starting" (6 situations + 9 services), note (counter) | `contact/ContactForm.tsx`, `brief.ts` | Verified on live |
| F-13 | Validation: "Enter a work email address." (`role="alert"`, `aria-invalid`, focus) | `ContactForm.tsx` | Source-derived (read-only probe did not submit) |
| F-14 | Email draft: Gmail, Outlook, Email app links; copy note; copy address | `ContactForm.tsx`, `brief.ts` | Source-derived; tests need approval |
| F-15 | Footer: closing line, mailto, link columns, LinkedIn, legal bar, "Back to top" | `Footer.tsx` | Verified on live |
| F-16 | Analytics consent banner (Decline/Accept), "Cookie settings" reopen. Live hosts only | `components/analytics/Analytics.tsx` | Banner verified on live; reopen button source-derived |
| F-17 | Blog index `/blogs`: breadcrumb, RSS link, category filter (6 categories), post cards, empty state | `app/blogs/page.tsx`, `components/blog/*` | Source-derived |
| F-18 | Blog post `/blogs/[slug]`: facts, cover, table of contents, newer/older, related, call to action | `app/blogs/[slug]/page.tsx` | Source-derived |
| F-19 | RSS feed `/blogs/rss.xml` | `app/blogs/rss.xml/route.ts` | Endpoint verified on live (live feed is empty or unlisted) |
| F-20 | 404 page "This page drifted out of orbit." | `app/not-found.tsx` | Verified on live |
| F-21 | Metadata: title, description, canonical, Open Graph, Twitter, JSON-LD (Organization, BlogPosting) | `app/layout.tsx`, `content/site.ts` | Verified on live (BlogPosting: source-derived) |
| F-22 | `robots.txt` and `sitemap.xml` | `app/robots.ts`, `app/sitemap.ts` | Verified on live |
| F-23 | Images, icons, share image 1200 x 630 | `public/`, `app/icon.svg`, `app/opengraph-image.tsx` | Verified on live |
| F-24 | Security headers: CSP, X-Frame-Options, nosniff, Referrer-Policy, Permissions-Policy, HSTS | `firebase.json` | Verified on live |
| F-25 | Staging IP screen | `lib/ip-gate.ts`, `components/ui/IpGateNotice.tsx` | Source-derived; **not automated as a test** (see below) |
| F-26 | Reduced-motion support | `components/providers/MotionProvider.tsx` | Source-derived |

## Requires configuration

* **Staging IP screen (F-25).** A staging build hides the page until the visitor's public IP (hashed) is found in an
  allowlist kept in the staging project. If this machine is not on it, every test is reported as **BLOCKED**
  (`Skip` with a message starting "BLOCKED"). The suite never bypasses the screen and never edits the allowlist.
  Someone with staging access has to allowlist the machine, or tests must run against a local build.
* **Private blog content.** Posts live in the private `dhinex-content` repository. Blog tests read whatever the
  deployment under test shows; they do not need repository access.
* **Analytics.** Only the live hosts show the consent banner. Tests only ever press "Decline".

## Not present on the site (so not tested)

Login or accounts, search, payments, file upload, a form endpoint (the contact form only writes an email draft),
Careers page (switched off in the source), `/samples/*` and the review UI (develop review builds only; stripped from
staging and live).
