*** Settings ***
Documentation       Central configuration for the DHINEX regression suite (resources/regression/).
...
...                 HOW VALUES ARRIVE
...                 TestForge passes each setting of the environment a run uses as a Robot variable (Settings >
...                 Environments), and sets BASE_URL from the environment's base URL. A value set there always wins
...                 over the default in this file, so the same tests run locally and on TestForge. Nothing here reads
...                 operating-system environment variables, and nothing here is a secret.
...
...                 SETTINGS (all optional except BASE_URL)
...                 BASE_URL            Address of the deployment under test. MANDATORY and never defaulted: with it
...                 empty or missing, the run stops with a clear message before any
...                 browser starts. Run locally with: robot --variable BASE_URL:<address> suites
...                 env_name            staging, local or production. Empty: derived from the BASE_URL host.
...                 browser             chromium (default). TestForge workers have Chromium only.
...                 headless            true (default).
...                 blog_visible        true or false. Empty: false on production, true elsewhere.
...                 perf_factor         Multiplier for the performance limits, default 1.0.
...                 allow_draft_tests   true enables the three tests that make the contact form compose a local email
...                 draft (nothing is sent). Default false: they skip themselves.
...
...                 The derived values further down are computed from these settings. They are not settings.


*** Variables ***
# ---- Settings (TestForge environment values replace these defaults) -----------------------------------
${BASE_URL}                 ${EMPTY}
${env_name}                 ${EMPTY}
${browser}                  chromium
${headless}                 true
${blog_visible}             ${EMPTY}
${perf_factor}              1.0
${allow_draft_tests}        false

# ---- Derived from the settings above (not settings themselves) ----------------------------------------
# The address without a trailing slash, so that "${SITE_URL}/path" is always well formed.
${SITE_URL}                 ${{ $BASE_URL.strip().rstrip('/') }}
${SITE_HOST}                ${{ __import__('urllib.parse').parse.urlparse($SITE_URL).hostname or '' }}
# env_name when given; otherwise production for the live hosts (content/site.ts ANALYTICS_HOSTS), local for localhost, else staging.
${ENV_RESOLVED}             ${{ $env_name.strip().lower() or ('production' if $SITE_HOST in ('dhinex.io', 'www.dhinex.io') else 'local' if $SITE_HOST in ('localhost', '127.0.0.1') else 'staging') }}
# The blog is off on the live site and on in develop and staging builds, unless blog_visible says otherwise.
${BLOG_EXPECTED}            ${{ ($blog_visible.strip().lower() in ('true', '1', 'yes', 'on')) if $blog_visible.strip() else ($ENV_RESOLVED != 'production') }}
# Analytics and the consent banner exist on the live hosts only.
${ANALYTICS_EXPECTED}       ${{ $ENV_RESOLVED == 'production' }}
${DRAFT_TESTS_ENABLED}      ${{ $allow_draft_tests.strip().lower() in ('true', '1', 'yes', 'on') }}

# ---- Facts about the site (content/site.ts in dhinex-website) -----------------------------------------
${CANONICAL_URL}            https://dhinex.io
${CONTACT_EMAIL}            contact@dhinex.io
${LINKEDIN_URL}             https://www.linkedin.com/company/dhinex
${CONSENT_KEY}              dhinex-analytics-consent
${EXPECTED_TITLE}           DHINEX — Platform and AI engineering, cloud to on-prem
${EXPECTED_DESCRIPTION_START}    Most estates grow faster than anyone can explain them.
${NOT_FOUND_TITLE}          Page not found — DHINEX
${BLOG_TITLE}               Blog — DHINEX

# ---- Browser behaviour --------------------------------------------------------------------------------
${BROWSER_TIMEOUT}          20s
${ASSERTION_RETRY}          5s
&{DESKTOP_VIEWPORT}         width=1280    height=800
&{PHONE_VIEWPORT}           width=390     height=844

# ---- Browser-level performance limits (web.dev "good" thresholds, scaled by perf_factor) --------------
${PERF_TTFB_MS}             ${{ 800 * float($perf_factor) }}
${PERF_FCP_MS}              ${{ 1800 * float($perf_factor) }}
${PERF_LCP_MS}              ${{ 2500 * float($perf_factor) }}
${PERF_LOAD_MS}             ${{ 5000 * float($perf_factor) }}
${PERF_CLS}                 0.1
${PERF_MAX_RESOURCES}       80
${PERF_MAX_TRANSFER_KB}     1500

# ---- Hosts the staging IP screen may call (lib/ip-gate.ts); any other third-party host is unexpected ----
@{STAGING_GATE_HOSTS}       api64.ipify.org    firestore.googleapis.com
