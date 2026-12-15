# Execution guide

**Status when this was written: the suite is migrated to the TestForge layout and checked statically only. No test
has been executed, and no dry run of the new layout has been done yet.** Every test status in `TEST_CASES.csv` is
`NOT RUN`.

TestForge runs `robot suites` from the repository root. `suites/` therefore holds every test TestForge can run: the 30
original end-to-end tests (`suites/e2e/`, tags `TC-0001` to `TC-0030`) and the 155 DHINEX regression tests (the other
folders, IDs `DHINEX-<CATEGORY>-nnn`). Set **Automation > GitHub connection > Advanced settings > Tests folder** to
`suites`. See [TESTFORGE_COMPATIBILITY.md](TESTFORGE_COMPATIBILITY.md) for the rule-by-rule check and the open items.

## 1. Requirements

* The libraries TestForge workers already have: Robot Framework 7.4.2 and the Browser library (the workers have 20.0.0;
  see the compatibility notes). Nothing else is needed: the helper library uses the Python standard library only, so
  there is no extra requirements file.
* For local runs: the same two packages, plus the Browser library's browsers (`rfbrowser init chromium`, once).

## 2. Configuration

Settings are Robot variables with lowercase names, read from the environment a TestForge run uses (**Settings >
Environments**). Defaults live in `variables/config.robot` and are replaced by any value TestForge passes. There are
no secrets, and nothing reads operating-system environment variables.

| Variable | Meaning | Default |
|---|---|---|
| `BASE_URL` | Address of the deployment under test. **Mandatory.** TestForge sets it from the environment's base URL. | none: empty or missing stops the run before any browser starts |
| `env_name` | `staging`, `local` or `production` | empty: derived from the `BASE_URL` host (`dhinex.io` is production, `localhost` is local, anything else is staging) |
| `browser` | `chromium` (the workers have Chromium only) | `chromium` |
| `headless` | `true` or `false` | `true` |
| `blog_visible` | Does this deployment show the blog? | empty: false on production, true elsewhere |
| `perf_factor` | Multiplier for the performance limits | `1.0` |
| `allow_draft_tests` | `true` enables the three tests that make the contact form compose a local email draft | `false` (they skip themselves) |

Locally, pass them on the command line: `robot --variable BASE_URL:https://staging.example suites`.

## 3. Running

All commands run from the repository root.

```bash
# Everything (185 tests: the 155 regression tests and the 30 end-to-end tests)
robot --outputdir results --variable BASE_URL:<address> suites

# Only the DHINEX regression tests
robot --outputdir results --variable BASE_URL:<address> suites/smoke suites/ui suites/navigation \
      suites/functional suites/forms suites/negative suites/regression suites/responsive \
      suites/accessibility suites/seo suites/blog suites/console suites/performance

# Only the original end-to-end tests
robot --outputdir results --variable BASE_URL:<address> suites/e2e

# One file, one test, one tag
robot --outputdir results --variable BASE_URL:<address> suites/forms/contact_form.robot
robot --outputdir results --variable BASE_URL:<address> --include DHINEX-NAV-007 suites
robot --outputdir results --variable BASE_URL:<address> --include smoke suites
robot --outputdir results --variable BASE_URL:<address> --include TC-0003 suites

# Watch it run
robot --outputdir results --variable BASE_URL:<address> --variable headless:false suites/smoke
```

On **production**, every test is read-only. The three draft-building tests (FORM-010 to FORM-012, in `suites/forms/contact_form_drafts.robot`) stay skipped unless
`allow_draft_tests` is true: the whole file is skipped before any browser starts. No test presses "Accept" on the analytics banner or opens the Gmail, Outlook or Email app
links.

### Tags

| Tag | Meaning |
|---|---|
| `TC-0001` to `TC-0030` | Existing TestForge case codes of the end-to-end tests. No code is assigned to the DHINEX tests yet (see compatibility notes). |
| `DHINEX-<CAT>-nnn` | The unique ID of a regression test |
| `F-xx` | The feature(s) covered (FEATURE_INVENTORY.md) |
| `category-*` | smoke, ui, navigation, functional, forms, negative, regression, responsive, accessibility, seo, blog, console, performance |
| `smoke`, `regression`, `ui`, `functional`, `seo`, `accessibility` and so on | Plain category tags TestForge can select by |
| `priority-critical/high/medium/low` | Priority |
| `readonly` | Reads the site only |
| `needs-approval` | Composes a local email draft; skips itself unless `allow_draft_tests` is true |
| `unverified-selector` | Selectors come from the source, not yet from a rendered page |
| `develop-only`, `env-live-only`, `env-nonlive-only` | Only meaningful on some deployments |

## 4. Reports

TestForge writes its own output, log and report; the suite sets no output options. For a local run, Robot writes
`results/report.html`, `results/log.html` and `results/output.xml`, which the repository's root `.gitignore` ignores.

## 5. How to read the statuses

| Status | Meaning here |
|---|---|
| PASS | The test ran and every check held. |
| FAIL | The test ran and a check failed. Look at the log before calling it a site defect: rule out a timing or selector problem. |
| SKIP | The test chose not to run because it does not apply (for example blog tests when the blog is off, or a draft-building test that is not enabled). The message says why. |
| BLOCKED | Something outside the suite stopped the test (for example the staging IP screen). Robot Framework has no BLOCKED status, so it is a SKIP whose message starts with `BLOCKED:`. |
| NOT RUN | Designed but not executed. `TEST_CASES.csv` ships with every test as NOT RUN. |

Never count SKIP or BLOCKED as a pass.

## 6. Known limitations

* **Not executed.** The files were parsed statically (syntax, imports, keyword names, unique IDs, required tags). That
  shows they are well formed, not that they pass.
* **Source-derived selectors.** 16 tests (`unverified-selector`) rely on elements read from the `develop` source that
  the live site does not have yet.
* **Blog tests** can only be confirmed on a deployment that shows the blog.
* **Scroll-driven sections** (delivery, services, products) are the most likely to need tuning.
* **The footer year** is baked in at build time, so `DHINEX-UI-006` fails in a new year until the site is rebuilt.
* **Chromium only** on TestForge: request status, LCP and CLS are Chromium measurements, and cross-browser checks
  cannot run there.
* **axe-core** runs as an inline script; if a deployment's Content-Security-Policy drops `'unsafe-inline'` the two axe
  tests fail with a message saying so. Automated accessibility checks find only part of the issues.
* **Performance numbers** come from one cold load; use `perf_factor` on slow networks.
* **Staging IP screen.** If it blocks the machine running the tests, tests are reported as BLOCKED. Whether TestForge's
  workers can be allowlisted is unresolved.

## 7. Features not automated, and why

| Feature | Reason |
|---|---|
| F-05 Header hairline and progress bar | Purely visual, no stable text or ARIA to assert. |
| F-25 Staging IP screen | A gate in front of the tests, handled as BLOCKED. Testing it would mean changing the allowlist, which the suite never does. |
| F-14 "Copy note" and "copy address" buttons | They write to the system clipboard. |
| Gmail, Outlook and Email app links | Never opened; only their `href` is read, in the draft tests that are off by default. |
| Accepting analytics | Would send visit data to the analytics provider. |
| Visual design (colours, spacing, illustrations) | Needs visual comparison; only layout limits are asserted. |
| Real Safari and non-Chromium browsers on TestForge | The workers have Chromium only. |
