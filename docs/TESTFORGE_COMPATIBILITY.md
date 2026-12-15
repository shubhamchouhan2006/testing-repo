# TestForge compatibility

How this repository follows TestForge's "Test repository format" (draft dated 2026-12-02), what changed in the
migration, and what is still open. Rules the format marks **planned** (the `depends:` tag, the run options "This test
only / Whole suite / This test and its dependencies", dependency checks in the run preview) are not relied on anywhere.

## 1. Rule-by-rule

| Rule | Status |
|---|---|
| Every test under one tests folder | All 185 tests are under `suites/`. Set **Tests folder** to `suites` in Advanced settings (a TestForge setting, not changed from here). |
| `robot <tests folder>` from the repository root | `robot suites`. All imports are relative to the importing file, so the layout resolves the same on a worker. |
| Keywords and locators outside the tests folder | `resources/` (original suite) and `resources/regression/` (regression suite); `libraries/`; `variables/`. |
| `.robot` for tests, `.robot` or `.resource` for resources | Yes. |
| No file or folder name starting with `_` or `.` | Only `__init__.robot`, which Robot reads as the folder's initialisation file by design. |
| Helper suites kept out of the tests folder or tagged `helper` | There are none. |
| Unique full names | 185 unique full names (folder, file, test name). The 155 regression names also begin with a unique `DHINEX-<CATEGORY>-nnn` ID. |
| `TC-####` tags only for real TestForge cases | The 30 original tests keep `TC-0001` to `TC-0030`. The 155 regression tests carry **no** `TC-` tag; no real case codes exist for them yet. None was invented. |
| Own tags freely | Category tags (`smoke`, `ui`, `navigation`, `functional`, `forms`, `negative`, `regression`, `responsive`, `accessibility`, `seo`, `blog`, `performance`), plus `DHINEX-*`, `F-xx`, `feature-*`, `priority-*`, `readonly`, `needs-approval`, `unverified-selector`, `develop-only`, `env-live-only`, `env-nonlive-only`. None matches `TC-` plus four digits. |
| Settings read as lowercase Robot variables, never `%{NAME}` | `env_name`, `browser`, `headless`, `blog_visible`, `perf_factor`, `allow_draft_tests`. No `%{...}` and no operating-system environment read anywhere in `suites/`, `resources/regression/`, `variables/` or `libraries/`. |
| Application address from `${BASE_URL}`, no variable named `base_url` | `${BASE_URL}` is the only address variable; there is no `base_url` variable. It is **mandatory**: empty or missing, the run stops with a clear message before any browser starts (`suites/__init__.robot`, and again in each regression suite file's setup for single-file runs). It is never defaulted. `${SITE_URL}` is derived from it with any trailing slash removed. |
| Defaults only in a variable file | `variables/config.robot`. A value TestForge passes replaces the default. |
| No real secrets committed | None are used or needed. |
| `requirements.txt` lists only libraries the workers lack | The regression suite needs no extra library: Robot Framework and the Browser library are already on the workers, and `DhinexHelpers.py` uses the Python standard library only. The root `requirements.txt` is unchanged. |
| Database tests excluded or self-skipping | There are none. |
| No runner scripts or custom Robot output settings | None. |
| Independent tests | Every test opens its own browser context and shares no state with another: no `Set Suite/Global/Test Variable`, no `depends:`. |

## 2. Browser library 20.3.0 (local) versus 20.0.0 (workers)

* The regression suite uses 31 Browser keywords. 28 are also used by the original end-to-end suite, which the root `requirements.txt` pins to 20.0.0.
  The other three, `Get BoundingBox`, `Get Property` and `Type Text` (with `delay`), are long-standing keywords.
* Three named arguments are new to this suite on keywords both suites use: `reducedMotion` on `New Context`, and
  `timeout` on `Wait For Elements State` and `Wait For Function`. All three are long-standing.
* The 20.1.0, 20.2.0 and 20.3.0 release notes add only Playwright credential keywords (unused here), packaging fixes
  and a Node update. No keyword used here is added, renamed or changed.
* Browser 20.0.0 has a `Get Text` regression for `<option>` elements (fixed in 20.1.0). None of the suite's `Get Text`
  calls targets an option, select or input, and the changed `matches` operator is not used.
* **Not proven by a run.** This comes from release notes and a comparison with the original suite, not from running on
  20.0.0. The workers' Playwright engine (1.60) also differs from the local one (1.62).

## 3. Python helper

`libraries/DhinexHelpers.py` imports only `json`, `pathlib` and `xml.etree.ElementTree`. It needs nothing the workers
lack. Its vendored `libraries/vendor/axe.min.js` (axe-core 4.10.2, MPL-2.0) is read from disk by relative path.

## 4. Settings to create in a TestForge environment

Only the base URL is required, and TestForge sets it from the environment. Everything else is optional and Plain (no
Secret variable is needed): `env_name`, `browser`, `headless`, `blog_visible`, `perf_factor`, `allow_draft_tests`.
See `variables/config.robot` and EXECUTION_GUIDE.md for meanings and defaults.

## 5. Test IDs and case codes

* The `DHINEX-*` IDs, `F-xx` feature tags and `priority-*` tags are preserved exactly.
* The regression tests are **unmapped** to TestForge cases. When real case codes exist, add each as an extra tag
  (`TC-####`) beside the existing ones; nothing needs to be renamed.
* Whether TestForge can be configured with a case-code pattern that accepts `DHINEX-*` IDs is unresolved (section 8).

## 6. Draft-building tests

`DHINEX-FORM-010`, `011` and `012` compose a local email draft (nothing is sent). They live in their own file,
`suites/forms/contact_form_drafts.robot`, whose suite setup (`Open Suite Browser For Draft Tests`) skips the whole file
unless `allow_draft_tests` is true (default false, also when missing). It skips before `Require Base Url`,
`New Browser` or any browser process starts. Each test repeats the check in its own setup
(`Open Fresh Page For Draft Test`). They never submit a form or create data. The other nine contact-form tests stay
in `suites/forms/contact_form.robot` and are unchanged.

## 7. File move log

The 30 original tests moved without any change to their test logic, assertions, names or tags; only their `Resource`
import lines changed (`../resources/` became `../../resources/`, 37 lines in 9 files). In the regression suite only
import paths, setting names and wording changed, plus the draft tests' own file and skip setup; test names, IDs, tags and assertions were
not changed. The 9 original resource files, the root `README.md`, `requirements.txt` and `.gitignore` are untouched.

Moved (47):

| Old path | New path |
|---|---|
| `tests/about.robot` | `suites/e2e/about.robot` |
| `tests/blog.robot` | `suites/e2e/blog.robot` |
| `tests/contact.robot` | `suites/e2e/contact.robot` |
| `tests/home.robot` | `suites/e2e/home.robot` |
| `tests/links.robot` | `suites/e2e/links.robot` |
| `tests/navigation.robot` | `suites/e2e/navigation.robot` |
| `tests/responsive.robot` | `suites/e2e/responsive.robot` |
| `tests/seo.robot` | `suites/e2e/seo.robot` |
| `tests/services.robot` | `suites/e2e/services.robot` |
| `regression/tests/accessibility/accessibility.robot` | `suites/accessibility/accessibility.robot` |
| `regression/tests/blog/blog.robot` | `suites/blog/blog.robot` |
| `regression/tests/browser/console_and_requests.robot` | `suites/console/console_and_requests.robot` |
| `regression/tests/forms/contact_form.robot` | `suites/forms/contact_form.robot` |
| `regression/tests/functional/about.robot` | `suites/functional/about.robot` |
| `regression/tests/functional/deliver.robot` | `suites/functional/deliver.robot` |
| `regression/tests/functional/products.robot` | `suites/functional/products.robot` |
| `regression/tests/functional/services.robot` | `suites/functional/services.robot` |
| `regression/tests/navigation/navigation.robot` | `suites/navigation/navigation.robot` |
| `regression/tests/negative/contact_form_negative.robot` | `suites/negative/contact_form_negative.robot` |
| `regression/tests/performance/page_timing.robot` | `suites/performance/page_timing.robot` |
| `regression/tests/regression/critical_journeys.robot` | `suites/regression/critical_journeys.robot` |
| `regression/tests/responsive/responsive.robot` | `suites/responsive/responsive.robot` |
| `regression/tests/seo/seo_metadata.robot` | `suites/seo/seo_metadata.robot` |
| `regression/tests/smoke/smoke.robot` | `suites/smoke/smoke.robot` |
| `regression/tests/ui/header_footer.robot` | `suites/ui/header_footer.robot` |
| `regression/tests/ui/layout_and_assets.robot` | `suites/ui/layout_and_assets.robot` |
| `regression/resources/assertions.resource` | `resources/regression/assertions.resource` |
| `regression/resources/browser.resource` | `resources/regression/browser.resource` |
| `regression/resources/common.resource` | `resources/regression/common.resource` |
| `regression/resources/navigation.resource` | `resources/regression/navigation.resource` |
| `regression/resources/pages/about.resource` | `resources/regression/pages/about.resource` |
| `regression/resources/pages/blog.resource` | `resources/regression/pages/blog.resource` |
| `regression/resources/pages/contact.resource` | `resources/regression/pages/contact.resource` |
| `regression/resources/pages/deliver.resource` | `resources/regression/pages/deliver.resource` |
| `regression/resources/pages/footer.resource` | `resources/regression/pages/footer.resource` |
| `regression/resources/pages/header.resource` | `resources/regression/pages/header.resource` |
| `regression/resources/pages/home.resource` | `resources/regression/pages/home.resource` |
| `regression/resources/pages/products.resource` | `resources/regression/pages/products.resource` |
| `regression/resources/pages/services.resource` | `resources/regression/pages/services.resource` |
| `regression/resources/test_data.resource` | `resources/regression/test_data.resource` |
| `regression/libraries/DhinexHelpers.py` | `libraries/DhinexHelpers.py` |
| `regression/libraries/vendor/axe.min.js` | `libraries/vendor/axe.min.js` |
| `regression/docs/EXECUTION_GUIDE.md` | `docs/EXECUTION_GUIDE.md` |
| `regression/docs/FEATURE_INVENTORY.md` | `docs/FEATURE_INVENTORY.md` |
| `regression/docs/TEST_COVERAGE_MATRIX.md` | `docs/TEST_COVERAGE_MATRIX.md` |
| `regression/docs/TEST_CASES.csv` | `docs/TEST_CASES.csv` |
| `regression/README.md` | `docs/REGRESSION_SUITE.md` |

Created (4): `suites/__init__.robot`, `variables/config.robot`, `docs/TESTFORGE_COMPATIBILITY.md` and
`suites/forms/contact_form_drafts.robot` (the three draft tests, moved out of `contact_form.robot` unchanged).

Deleted as superseded (5): `regression/variables/config.py` (replaced by `variables/config.robot`),
`regression/requirements.txt` (no extra library is needed), `regression/.env.example` (settings come from TestForge
environments, not an .env file), `regression/.gitignore` (the root `.gitignore` covers results and caches) and
`regression/results/.gitkeep`.

Full names of the original tests changed with their folder: `Tests.<File>.<Test>` became `Suites.E2E.<File>.<Test>`.
Their `TC-` tags are unchanged, so case links by tag still work; anything stored by full name needs refreshing.

The three draft tests' full names changed with their file: `Suites.Forms.Contact Form.<Test>` became
`Suites.Forms.Contact Form Drafts.<Test>`. Their IDs, names and tags are unchanged.

## 8. Unresolved

These are open questions. No assumption was made about any of them.

1. **Staging URL and worker allowlisting.** Which staging address TestForge will use, and whether the workers' public
   addresses can be allowlisted on the staging IP screen. Until then a staging run from a worker would be reported as
   BLOCKED.
2. **Trailing slash in `BASE_URL`.** Whether TestForge sends the base URL with or without one. The suite removes a
   trailing slash defensively (`${SITE_URL}`) and does not depend on either.
3. **Quoted test names.** How TestForge selects a test whose name contains quotes or colons. 22 regression test names do
   (the original 30 do not). No name was changed.
4. **Workers' Python version.** Not known. Browser library 20.0.0 needs Python 3.10 or later.
5. **Case-code configuration.** Which real TestForge cases exist for the regression tests, and whether a custom
   case-code pattern is accepted.
6. **Execution.** No test has been run on any deployment or on TestForge.

## 9. Other notes

* The root `README.md` still describes the original suite's old layout (`tests/`); it was left unchanged on purpose.
* TestForge reads the default branch, so this layout is visible to it only once merged to `main`.
* The regression tests' `Automation File` paths in `TEST_CASES.csv` are the new `suites/...` paths.
