# Execution report: TestForge UI regression suite

## Summary

This run checked the live TestForge web application with 297 automated Robot Framework tests across 13 areas. Every test is
read-only: nothing was created, edited, deleted, started or sent. **295 passed and 2 failed.** The 2 failures are tests
that fail on purpose because they describe application behaviour that is wrong today (TF-AUTH-016 and TF-WS-017, see "Known issues").
No test was skipped. Areas that could not be tested at all are listed in [MODULE_COVERAGE.md](MODULE_COVERAGE.md) and
repeated under "Not run and blocked" below.

| Item | Value |
|---|---|
| Execution date | 2026-12-18 |
| Application URL | https://testforge.dhinex.cloud/ |
| Environment | Live TestForge, one signed-in account (workspace role Member, project role QA Lead), project AuditTrail |
| Robot Framework | 7.4.2 (Python 3.14.5, Windows 11) |
| Browser | headless Chromium 151.0.7922.34 through robotframework-browser 20.3.0 |
| Other dependencies | none beyond the above (`requirements.txt` lists nothing extra) |
| Run time | 10 minutes 47 seconds for all 297 tests in one run |

## Totals

| Status | Count |
|---|---|
| Total tests | 297 |
| PASS | 295 |
| FAIL | 2 (both intentional, known application defects) |
| BLOCKED (tests stopped by something outside them) | 0 |
| NOT RUN (skipped) | 0 |

How the 297 were run, so nothing is hidden:

1. **Validation run after integration (these are the numbers above):** all 297 tests in one run, 295 passed and 2 failed.
   The two failures are TF-AUTH-016 and TF-WS-017, for the documented reasons, not because of a locator.
2. **Earlier, while building:** a first full run of 291 tests gave 288 passed and 3 failed. The third failure, TF-AUTH-017,
   was an error in my check (after sign-out TestForge opens `/auth?next=...` and the check demanded exactly `/auth`). It was
   corrected. TF-RUN-032 to TF-RUN-037 (the Log a defect form) were added afterwards and run separately. The validation run in
   point 1 covers all of them together.
3. **Worker check:** the suite was also loaded with a dry run on the exact library versions of the TestForge workers
   (Robot Framework 7.4.2, Browser library 20.0.0, SeleniumLibrary 6.9.0, Selenium 4.52.0, Pabot 5.2.2): 297 tests found, no import or keyword errors.

`docs/evidence/results.csv` has one row per test from the validation run.

## Results by area

| Area | Tests | Passed | Failed |
|---|---|---|---|
| Authentication | 17 | 16 | 1 |
| Workspace | 31 | 30 | 1 |
| Projects | 40 | 40 | 0 |
| Planning (iterations, plans, versions) | 30 | 30 | 0 |
| Test cases | 31 | 31 | 0 |
| Execution and runs | 37 | 37 | 0 |
| Defects | 11 | 11 | 0 |
| Release readiness | 14 | 14 | 0 |
| API testing | 12 | 12 | 0 |
| Studio | 11 | 11 | 0 |
| GitHub | 19 | 19 | 0 |
| Settings | 19 | 19 | 0 |
| Cross-cutting | 25 | 25 | 0 |
| **Total** | **297** | **295** | **2** |

## Known issues

| Test | Failure | Classification |
|---|---|---|
| TF-AUTH-016 | Signing in from `/auth?next=%2Fsettings` opens the workspace Overview. The `next` return link is added by the redirect and then ignored. Confirmed by sampling the address for 8 seconds after sign-in, so it is not a timing problem. | Application defect |
| TF-WS-017 | Settings says "Only the workspace owner can do this." and the account's role is Member, yet Edit workspace name and Delete workspace are enabled and open their dialogs. The dialogs were cancelled and nothing was saved. Whether the server rejects a real rename or delete is **not verified**. | Application defect (UI). Server behaviour not verified |

Other things seen and recorded but not treated as failures are in MODULE_COVERAGE.md section 3. The most important:
signing out in one browser ended the account's session in another browser.

## Problems found in the suite itself while building it

These were automation errors, not application defects. Each was fixed and re-run, and none of the assertions was loosened to make a test pass.

- The browser library only retried an assertion for 1 second, but TestForge sets page titles 1 to 2 seconds after load. Retry time is now 20 seconds.
- Several filters I assumed were buttons are lists on desktop (Iteration view, Plan view, Case view, Run view, Defect view).
- The Test cases list shows placeholder rows first, so "rows are visible" was true too early. The tests now wait for real rows.
- A regular expression written `\d` in a Robot file is read as plain `d`. It must be `\\d`.
- The full-run sign-out test ended the shared session for every later module. The suite now signs in again, with a warning in the log, if a page lands on the sign-in screen.
- One run was interrupted by a short DNS failure on the test machine (environment issue). It was repeated; the final run had none.

## Not run and blocked

See MODULE_COVERAGE.md section 2 for the full list with reasons. In short:

- **Blocked by missing data:** defect detail, status changes, retest and reopen (0 defects); API requests, assertions and history (0 endpoints); plan and iteration content (0 cases and 0 changes in the only plan and iteration).
- **Deliberately not run (would write, send or start something):** all create, save, delete, invite, start, abort, complete, rerun, import and download actions.
- **Not verified:** other roles, server-side permission checks, other workspaces, password reset, session expiry by time, network failures, GitHub connection failures, tablet layouts.

## Evidence

- `docs/evidence/results.csv`: every test, with status, time, source run and failure message.
- `docs/evidence/summary.json`: totals per status and per area.
- `docs/evidence/run_meta.json`: date, versions and run time.
- Robot's own `report.html`, `log.html`, `output.xml` and failure screenshots were produced locally but are **not committed**: the pages contain colleagues' names and e-mail addresses. They are listed in `.gitignore`.
