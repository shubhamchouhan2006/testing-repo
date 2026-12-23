*** Settings ***
Documentation     TestForge UI regression suite (read-only). Signs in once for the whole run and shares that session.
...
...               Run the whole folder (robot suites) or a sub-folder. Running a single .robot file on its own skips
...               this set-up, so the signed-in tests will report that no workspace was found.
Resource          ../resources/keywords/common.resource
Suite Setup       Start Browser And Sign In
Suite Teardown    Close Browser Session
Test Tags         readonly    ui
