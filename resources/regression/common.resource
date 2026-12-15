*** Settings ***
Documentation       The single entry point every suite file imports.
...
...                 It loads the Browser library, the helper library, the central configuration
...                 (variables/config.robot: BASE_URL and lowercase TestForge settings) and the shared
...                 resources: test data, browser set-up, navigation and assertions.
...
...                 Page objects (resources/regression/pages/*.resource) import this file, never the other way round.
...
...                 SAFETY RULES BUILT INTO THE SUITE
...                 1. BASE_URL has no default and is mandatory: empty or missing, the run stops before any browser starts.
...                 2. No test sends a form. The contact form has no server endpoint, and tests only
...                 type into it locally; the three draft-building tests skip themselves unless allow_draft_tests is true.
...                 3. No test clicks "Accept" on the analytics banner, so no analytics data is ever sent.
Resource            ${CURDIR}/../../variables/config.robot
Library             Browser    timeout=${BROWSER_TIMEOUT}    retry_assertions_for=${ASSERTION_RETRY}
Library             Collections
Library             String
Library             ${CURDIR}/../../libraries/DhinexHelpers.py
Resource            test_data.resource
Resource            browser.resource
Resource            navigation.resource
Resource            assertions.resource
