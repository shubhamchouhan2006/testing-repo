# Module coverage

What the suite covers, what it does not, and why. Written from the live application on 2026-12-18 with one account
(workspace role Member, project role QA Lead). Nothing here is copied from an older document.

**How this was discovered.** A read-only crawl signed in and opened every address reachable from the sidebar, the
project menus and the links on those pages: **58 pages, 45 distinct screens**, plus the signed-out screens (sign-in,
forgot password, not found) and about ten dialogs, menus and panels. All write calls were blocked at the network layer
during the crawl, and none was attempted.

**Result of the latest run:** 297 tests, 295 passed, 2 failed on purpose (known application defects), 0 skipped.
Details are in [EXECUTION_REPORT.md](EXECUTION_REPORT.md).

## 1. Coverage by module

| # | Module | Screens covered (address pattern after the project or workspace) | Automation file | Tests | Status |
|---|---|---|---|---|---|
| A | Authentication and access | `/auth`, `/forgot-password`, redirects with `?next=`, `/dashboard`, not-found pages | file `suites/authentication/auth_ui.robot` | 17 | Covered. 1 known defect |
| B | Workspace | `/w/<id>/overview`, `/w/<id>/projects`, `/w/<id>/members` (Members and Roles tabs), `/settings`, command palette, theme, sidebar | `suites/workspace/workspace_ui.robot` | 31 | Covered. 1 known defect |
| C | Projects | `/w/<id>/projects`, `/p/<id>`, `/needs-me`, `/members`, `/members/roles`, `/settings`, project not-found | `suites/projects/projects_ui.robot` | 40 | Covered (view only) |
| D | Project planning | `/iterations`, `/iterations/<id>`, `/iterations/<id>/plan`, `/plans`, `/plans/<n>`, `/plan`, `/versions` | `suites/planning/planning_ui.robot` | 30 | Covered (view only) |
| E | Test cases | `/cases`, `/cases/<n>`, `/cases/new`, `/cases/import-csv`, `/tests` | `suites/test_cases/test_cases_ui.robot` | 31 | Covered (view only) |
| F | Test plans | `/plans`, `/plans/<n>` (counted under D) | `suites/planning/planning_ui.robot` | (in D) | Covered (view only) |
| G | Execution and runs | `/run`, `/runs`, `/runs/<id>`, `/runs?start=manual`, `/api/runs/new`, `/automation/runs`, `/automation/runs/<id>`, `/automation/runs/<id>/defect/<n>`, `/automation/schedules`, `/automation/rules` | `suites/execution/execution_ui.robot`, `execution_defect_form_ui.robot` | 37 | Covered (view only) |
| H | Defects | `/defects`, `/defects-overview`, Log defect dialog | `suites/defects/defects_ui.robot` | 11 | Partly covered. No defect exists to open |
| I | Release readiness | `/readiness`, Change targets dialog | `suites/release_readiness/release_readiness_ui.robot` | 14 | Covered (view only) |
| J | API testing | `/api/catalog`, `/api/workbench`, Import dialog | `suites/api_testing/api_testing_ui.robot` | 12 | Partly covered. Catalog is empty |
| K | Studio and automation | `/studio`, `/studio/new`, `/studio/scans/<id>` (preview), `/automation/code` | `suites/studio/studio_ui.robot`, `suites/github/github_ui.robot` | 11 | Covered. Studio is a preview in the app |
| L | GitHub integration | `/automation/github`, `/automation/code`, `/automation/changes`, Cases tabs | `suites/github/github_ui.robot` | 19 | Covered (view only) |
| M | Other project settings | `/environments`, `/alerts`, `/automation/schedules`, `/automation/rules`, Settings menu | `suites/settings/settings_ui.robot` | 19 | Covered (view only) |
| - | Cross-cutting (reload, back, cleared session, phone layout, numbers that agree) | several | `suites/cross_cutting/cross_cutting_ui.robot` | 25 | Covered |

"View only" means every page, tab, list, filter, search, dialog and form is opened and checked, but nothing is saved.

## 2. Not accessible or not verified (and why)

These are stated plainly so nobody reads a green run as proof of them. **BLOCKED** = something outside the suite stops
it. **NOT RUN** = reachable, but deliberately not automated. **NOT VERIFIED** = not checked at all.

### Needs data the project does not have (BLOCKED)

| Area | What is missing | Why |
|---|---|---|
| Defects | Defect detail, status changes, assignment, severity and priority edits, history, Waiting for retest, retest, reopen | The project has 0 defects. Creating one would write to a shared project. |
| API testing | Request setup, headers, parameters, body, response, assertions, authentication, execution history | The API catalog has 0 endpoints. |
| Test plans | Plan with cases, results per case | The only plan has 0 cases. |
| Iterations | Changes list, Send to QA, per-tester view with data | The only iteration has 0 changes. |
| Pull requests and Not linked tabs | Rows | Both are empty (Not linked is 0). |
| Alerts, Schedules, Sessions | Existing channels, schedules and sessions | None exist. |

### Changes data or has outside effects (NOT RUN, on purpose)

The only project reachable is a shared, real one, so anything that writes, sends or starts something was left out:
creating or saving cases, plans, iterations, versions, defects, environments and variables; saving project or
workspace settings; renaming or deleting the workspace; inviting people or changing roles; starting, aborting,
completing or rerunning a run; recording a result; importing endpoints or CSV files; Read tests now, Change
repositories, Run check, New branch and Edit in private draft on GitHub pages; adding a Slack channel (it can send
a message); downloading reports and exports; Create defect.

Dialogs and forms for these actions **are** opened and checked, then cancelled.

### Not verified

- **Other roles.** Only one account was available (workspace Member, project QA Lead), so what a Tester, Developer,
  Stakeholder or Viewer can see or do was not tested. The Roles screens were read and show the five built-in roles.
- **Server-side permission checks.** TF-WS-017 shows the Delete workspace and Edit workspace name controls are
  offered to a Member. Whether the server refuses the action was not tested because that needs a real rename or delete.
- **Other workspaces.** The command palette lists four more workspaces. Access to them was not tested.
- **Password reset.** Completing it needs a code sent by email.
- **Session expiry by time.** Only a cleared session (cookies deleted) was tested.
- **Failed network requests and server errors.** Not simulated.
- **Duplicate submission prevention.** Needs a write.
- **GitHub connection failures and repository access errors.** Needs the connection to be broken.
- **Tablet and other screen sizes.** Only 1440 and 390 pixels wide.
- **Robot report and log pages.** Not opened by the suite. The crawl saw the report page include Robot's own
  "Opening Robot Framework report failed" fallback text next to a rendered report; whether users ever see it was not checked.
- **k6 load tests.** Out of scope for this suite. This repository has none.

## 3. Things the application does today that the suite records

| ID | What | Treated as |
|---|---|---|
| TF-AUTH-016 | After signing in from `/auth?next=%2Fsettings` the app opens the workspace Overview, not Settings. The return link is ignored. | Known application defect. Test fails on purpose. |
| TF-WS-017 | A workspace Member sees enabled Edit workspace name and Delete workspace controls on a page that says "Only the workspace owner can do this." | Known application defect (UI). Server enforcement not verified. Test fails on purpose. |
| Observation | Signing out in one browser ended the account's session in a different browser context. | Not asserted (may be intended). The suite signs in again when it happens. |
| Observation | After sign-out the address is `/auth?next=<last page>` rather than `/auth`. | Not a defect. TF-AUTH-017 accepts both. |
| Observation | The Test cases list (2,222 cases) shows grey placeholder rows first and took about 4 to 7 seconds to finish loading. | Performance note. The suite waits up to 45 seconds. |
| Observation | The Revision column header of the cases table was seen in one browser and not in the Robot browser. | Not asserted. |

## 4. Differences from the repository guide

- The guide says the tests are read from the default branch, written as `main`. This repository's default branch is
  `develop` (see `dhinex.yml`); `main` also exists.
- The guide says TestForge picks `tests/` when no tests folder is set. In this repository `tests/` holds the synthetic
  check-run fixture, so the connection must be set to `suites` (Automation, GitHub connection, Advanced settings, Tests folder).
- The one project this account can see is connected to a different repository (`dhinex-io/audittrail-tests`), so this
  suite was run locally and not yet through TestForge's own cloud workers.
