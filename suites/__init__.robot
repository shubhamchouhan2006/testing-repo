*** Settings ***
Documentation       DHINEX website tests, run by TestForge from this folder (`robot suites`).
...
...                 e2e/    The original end-to-end suite, 30 tests tagged TC-0001 to TC-0030.
...                 others  The DHINEX regression suite, 155 tests with DHINEX-* IDs (docs/REGRESSION_SUITE.md).
...
...                 BASE_URL is mandatory for the whole run. The suite setup below stops the run before any browser
...                 starts when it is empty or missing, so no test can fall back to a default address.
...                 TestForge sets BASE_URL from the environment's base URL; locally pass
...                 --variable BASE_URL:<address>. The settings and their defaults are in variables/config.robot.
Resource            ../resources/regression/common.resource
Suite Setup         Require Base Url
Test Tags           regression
