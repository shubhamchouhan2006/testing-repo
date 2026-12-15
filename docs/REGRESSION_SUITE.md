# DHINEX website: Robot Framework regression suite

The DHINEX regression suite (Browser library, Playwright) lives in this repository next to the original end-to-end
suite. Both are under `suites/`, the folder TestForge runs. The root `README.md` describes the original suite and was
left unchanged; this document describes the regression suite and the shared layout.

* Source of truth: `dhinex-io/dhinex-website`, branch `develop`, commit `8603627540ae51a1a73689c750e2eb4d64a481a2`.
* **Status: migrated to the TestForge layout and checked statically. Not executed yet** (see
  [EXECUTION_GUIDE.md](EXECUTION_GUIDE.md)).

## What it covers

155 designed test cases in 13 categories: smoke, UI, navigation, functional, forms, negative, regression journeys,
responsive (8 window sizes), accessibility (including an axe-core scan), SEO and metadata, blog, browser and console
checks, and basic browser-level performance. See [TEST_COVERAGE_MATRIX.md](TEST_COVERAGE_MATRIX.md) and
[FEATURE_INVENTORY.md](FEATURE_INVENTORY.md). Not covered: load or stress testing, anything that needs a login, and the
items listed under "Features not automated" in the execution guide. The 30 original end-to-end tests
(`suites/e2e/`, `TC-0001` to `TC-0030`) are described in the root `README.md`.

## Safety rules built into the suite

1. `BASE_URL` is mandatory and never defaulted. With it empty or missing, the run stops with a clear message before
   any browser starts.
2. Production is read-only. No test submits a form: the contact form has no server endpoint, and tests only type into it
   locally. The three tests that make it compose an email draft live in their own file, which is skipped before any browser starts unless `allow_draft_tests` is true.
3. "Accept" on the analytics banner is never pressed; the Gmail, Outlook and Email app links are never opened.
4. If the staging IP screen blocks the machine, tests are reported as BLOCKED. The suite never bypasses it.
5. Test data is made up (reserved `example.invalid` address); no real people, customers or credentials. No secrets are
   committed or needed.

## Layout

```
suites/                      TestForge Tests folder (`robot suites`)
  __init__.robot             run-wide: BASE_URL check before any browser starts; tag `regression`
  e2e/                       original end-to-end suite, 9 files, 30 tests (TC-0001 to TC-0030)
  smoke/ ui/ navigation/ functional/ forms/ negative/ regression/
  responsive/ accessibility/ seo/ blog/ console/ performance/      the 155 regression tests, 18 files
resources/
  common.resource, pages/    original suite's resources (unchanged)
  regression/                the regression suite's resources: common, browser, navigation, assertions,
                             test_data, and pages/ (about, blog, contact, deliver, footer, header, home, products, services)
variables/config.robot       BASE_URL and the lowercase TestForge settings, with defaults
libraries/                   DhinexHelpers.py (standard library only), vendor/axe.min.js (axe-core 4.10.2, MPL-2.0)
docs/                        this document, FEATURE_INVENTORY, TEST_COVERAGE_MATRIX, EXECUTION_GUIDE,
                             TEST_CASES.csv, TESTFORGE_COMPATIBILITY
```

Every suite file imports `resources/regression/common.resource` (or, for `e2e/`, the original `resources/common.resource`),
opens one browser, gives each test a fresh context, and can be run on its own. Every regression test has a unique ID, a
feature tag, a category, a priority, and a documentation block with preconditions, steps and expected result.
