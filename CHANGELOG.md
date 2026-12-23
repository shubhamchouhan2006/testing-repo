# Changelog

Format: one entry per deployment cycle, with the test cases Added and Deprecated (ID and short reason).
The version number is bumped only when a deployment cycle is confirmed. This first entry is therefore
marked "initial, not yet released".

## v0.1 — 2026-12-18 (initial, not yet released)

### Added
- TF-AUTH-001 to TF-AUTH-017 : sign-in form, required-field and wrong-account messages, show password, forgot password, sign-out, redirects when signed out (TF-AUTH-016 fails on purpose: known defect, sign-in ignores the `?next=` return link)
- TF-WS-001 to TF-WS-031 : workspace Overview, Members, Roles, Settings, command palette, theme, sidebar, not-found page (TF-WS-017 fails on purpose: known defect, a Member is offered owner-only Edit and Delete workspace controls)
- TF-PRJ-001 to TF-PRJ-040 : Projects list, project Overview and sidebar, project Settings > General, Members, Roles, not-found handling
- TF-PLAN-001 to TF-PLAN-030 : Iterations, iteration details, Test plans, plan details, Versions
- TF-CASE-001 to TF-CASE-031 : Test cases list, search, view list, filters panel, paging, case detail, New test case form (never saved), CSV import page
- TF-RUN-001 to TF-RUN-037 : Run overview, Runs, manual-run dialogs, run details, automated runs and details, the Log a defect form (never submitted), Schedules, Automatic runs
- TF-DEF-001 to TF-DEF-011 : Defects list and views, Log defect dialog (never submitted), Defect overview
- TF-REL-001 to TF-REL-014 : Release readiness page, blockers, targets, Change targets dialog
- TF-API-001 to TF-API-012 : API catalog, Import dialog, Workbench
- TF-STU-001 to TF-STU-011 : Studio preview screens and New scan form (never started)
- TF-GH-001 to TF-GH-019 : GitHub connection, test discovery and linking, Test code browser, Repository changes
- TF-SET-001 to TF-SET-019 : Environments, Alerts, Schedules, Automatic runs, Settings menu
- TF-X-001 to TF-X-025 : reload, back and forward, cleared session, phone layout, numbers that must agree between pages

### Deprecated
- None. No earlier Robot test cases existed in this repository to deprecate (see "Files" below).

### Files
- **Replaced:** none. The only Robot Framework file already in the repository, `tests/long_selection.robot`, is the synthetic check-run fixture (200 passing tests and one failing sentinel) that TestForge uses for its own runs. It is not outdated automation, so it was kept unchanged.
- **Created:** the whole `suites/` tree, `resources/`, `variables/`, `scripts/`, `docs/`, `requirements.txt`, this changelog.
- **Changed:** `README.md` (filled in purpose, run steps, layout; the fixture section is kept), `.gitignore` (run output, browser artefacts, signed-in sessions).
- **Preserved:** `.github/` workflows and CODEOWNERS, `.gitleaks.toml`, `.pre-commit-config.yaml`, `SECURITY.md`, `dhinex.yml`, `.editorconfig`, `tests/long_selection.robot`.
- **k6:** this repository contains no k6 files. Nothing to preserve or change.

### Framework
- Robot Framework 7.4 with the Browser library (Playwright), as preinstalled on TestForge workers.
- One sign-in per run (`suites/__init__.robot`), shared by every test; sign-in tests use a fresh browser context.
- Locators are central (`resources/locators/`). Assertions retry for up to 20 seconds instead of the library default of 1 second.
- Credentials come from `testforge_username` and `testforge_password` (TestForge environment) or, locally, from environment variables. The password is passed with `Fill Secret` and is never logged.
