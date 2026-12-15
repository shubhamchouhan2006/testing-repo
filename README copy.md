# company-website-tests

End-to-end tests for the public DHINEX website, [dhinex.io](https://dhinex.io), written in
[Robot Framework](https://robotframework.org) with the [Browser library](https://robotframework-browser.org)
(Playwright, headless Chromium).

The suite checks what a visitor sees and does: the header menus, the opening screen and its calls to action,
the services and platforms, the About section and delivery model, the contact form's own checks, the phone
layout, search and share metadata, and broken links. It is the first repository TestForge connects and runs.

## What is covered

| Area tag   | File                       | Tests | What it checks                                                                 |
|------------|----------------------------|-------|--------------------------------------------------------------------------------|
| `nav`      | `tests/navigation.robot`   | 4     | Header menus and panels, Escape and focus, the header call to action, the 404 page |
| `home`     | `tests/home.robot`         | 4     | Headline, no script errors, hero calls to action, analytics consent, footer    |
| `services` | `tests/services.robot`     | 4     | The nine services, menu deep links, family tabs, the CloudLens/TestForge section |
| `about`    | `tests/about.robot`        | 2     | "Who we are" and its principles, the Plan-Build-Run-Handover delivery model     |
| `blog`     | `tests/blog.robot`         | 3     | The blog stays unlisted and unindexed while no post is published               |
| `contact`  | `tests/contact.robot`      | 3     | Contact form fields, the in-browser email check, the "Where you are starting" list |
| `mobile`   | `tests/responsive.robot`   | 4     | Phone menu (Pixel 7 profile), menu navigation, no sideways scrolling at 360/412/768 px |
| `seo`      | `tests/seo.robot`          | 3     | Title, description, canonical, JSON-LD, Open Graph/Twitter cards, robots.txt, sitemap |
| `links`    | `tests/links.robot`        | 3     | In-page anchors resolve, same-site pages and assets answer 200, outbound and mailto links |

30 tests in total. Every test has:

- a TestForge case id tag, `TC-0001` to `TC-0030` (unique, sequential, never reused),
- one area tag from the table above,
- `regression` (every test) and `smoke` (the 8 most important: TC-0001, 0005, 0006, 0010, 0018, 0021, 0025, 0028),
- `known-issue` when it fails because of a real defect on the live site (see [Known issues](#known-issues)).

## Layout

```
company-website-tests/
├── README.md
├── requirements.txt            # pinned to the TestForge worker image
├── resources/
│   ├── common.resource         # Browser import, suite/test setup, shared helpers, variables
│   └── pages/                  # page objects: selectors and keywords per area
│       ├── header.resource     # desktop menus, phone menu, header call to action
│       ├── home.resource       # hero, consent banner, footer
│       ├── services.resource   # services stage and products
│       ├── about.resource      # "Who we are" and the delivery model
│       ├── contact.resource    # the working-session form
│       ├── not_found.resource  # the 404 page
│       ├── page_head.resource  # title, meta, canonical, JSON-LD
│       └── page_links.resource # link and asset collection for the link checks
└── tests/                      # one suite file per area
```

Each suite file opens its own headless Chromium (desktop 1280x800, or the Pixel 7 profile for
`responsive.robot`), and each test gets a fresh page. Any single file can be run on its own.

## Running locally

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
rfbrowser init chromium          # downloads Playwright's Chromium once

robot --outputdir results tests                          # everything
robot --outputdir results --include smoke tests          # the smoke set
robot --outputdir results --include mobile tests         # one area
robot --outputdir results --variable HEADLESS:False tests/navigation.robot   # watch it run
```

Open `results/log.html` for the step-by-step log; failing steps carry a screenshot
(`results/browser/screenshot/`). `results/` is git-ignored.

### In the TestForge worker image

This is exactly how the TestForge worker runs it (no extra packages are installed):

```bash
docker run --rm --platform linux/amd64 -v "$PWD":/suite -w /suite <tf-worker-image> \
  /opt/testops-worker-venv/bin/python -m robot \
  --outputdir /suite/results --variable BASE_URL:https://dhinex.io tests
```

## Running in TestForge

- **Suite path:** `tests` (or a single file, e.g. `tests/seo.robot`).
- **Variables:**

  | Variable           | Default              | Use                                                              |
  |--------------------|----------------------|------------------------------------------------------------------|
  | `BASE_URL`         | `https://dhinex.io`  | Deployment under test, no trailing slash (e.g. a staging URL)     |
  | `CANONICAL_URL`    | `https://dhinex.io`  | The address the site declares as canonical (same on every deployment) |
  | `HEADLESS`         | `True`               | `False` to watch the browser locally                              |
  | `BROWSER_TIMEOUT`  | `20s`                | Wait for elements, navigations and page loads                     |
  | `ASSERTION_RETRY`  | `5s`                 | How long an assertion keeps retrying before failing               |
  | `PHONE_DEVICE`     | `Pixel 7`            | Playwright device profile for `responsive.robot`                  |

- **Suggested runs:**
  - Release gate / every deploy: `--include smoke --exclude known-issue` (8 tests, about 35 s in the worker).
  - Nightly: `--exclude known-issue` (29 tests, about 90 s for the full suite in the worker).
  - Defect tracking: everything (known-issue tests stay red until the site is fixed).
- **Case ids:** map test cases by their `TC-xxxx` tag; names may be reworded, ids never change.
- **Parallel:** tests are independent, so `pabot --testlevelsplit` (in the worker image) works if speed matters.

Against a staging `BASE_URL`: the analytics consent test (TC-0007) is skipped, because the site only asks for
consent on its live host. Robots and sitemap checks expect the live values.

## Ground rules

- **The contact form is never sent.** It has no server endpoint: its button checks the work email and, if it looks
  valid, composes an email for the visitor to send from their own mail app. The tests only use an invalid address,
  so nothing is composed, sent or stored.
- **Analytics stays off.** Each browser context answers the site's consent question with "Decline" before any
  test runs, so test traffic is never counted. The one consent test uses a fresh context and also declines.
- **Polite traffic.** About 45 page loads per full run (9 of them the tiny robots.txt used to store the consent
  answer). Link checks request each unique path once. No crawling and no load testing.

## Writing a new test

1. Take the next free id (`TC-0031`, ...); never reuse or renumber ids.
2. Tag it: `[Tags]    TC-00NN    <area>    regression` (add `smoke` only for a must-pass journey).
3. Put selectors and multi-step actions in a page object under `resources/pages/`; keep the test readable as
   steps a visitor takes.
4. Prefer landmarks, roles, labels and ARIA relationships (`nav[aria-label="Main"]`, `aria-controls`,
   `Get Element By Role`, `Get Element By  Label`) over classes.
5. No `Sleep`. Use Browser's auto-waiting, `Wait For Elements State`, assertions with retry
   (`Get Text  ...  ==  ...`), or `Element Should Be In Viewport` after anything that scrolls.
6. Start each test with `Open Home Page` or `Open Site Page`. They wait until React has hydrated and the
   browser is idle, so clicks are not lost.
7. If a real site defect makes the test fail, keep the assertion, tag it `known-issue` and add it below.

## Known issues

| Test     | Defect                                                                                       |
|----------|----------------------------------------------------------------------------------------------|
| TC-0017  | `/blogs` answers **HTTP 200** while showing the "Page not found" page (a soft 404). Other unknown addresses, and `/blogs/<missing-post>`, correctly answer 404. The page also ends up titled "Blog — DHINEX" in the browser tab, over a "Page not found" body. Cause: with the blog switched off, `app/blogs/page.tsx` calls `notFound()` in a static export, which writes `blogs.html`, and the host serves it with 200. |
| (none)   | **Intermittent: the services stage can stay blank.** If a visitor jumps into "What we engineer" in the first moments after the page loads, the stage sometimes shows only the family tabs, with no scene and no service cards, and stays blank while the visitor remains in the section. Cause: `useNear` in `lib/lazy-drawing.ts` reads only the first entry of each IntersectionObserver callback (`([entry]) => ...`). When the stale "not intersecting" entry and the fresh "intersecting" entry arrive in one batch, the newer one is ignored, and no further callback comes. Fix: use the last entry (or `entries.some(e => e.isIntersecting)`). The tests act at a visitor's pace (`Wait Until Page Is Settled`) so they are not flaky because of this; it is not reproducible deterministically from Robot. |
