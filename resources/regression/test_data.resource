*** Settings ***
Documentation       Reusable test data. Every value here is taken from the website source (content/*.ts in
...                 dhinex-website) or is a made-up, non-personal value. There are no real people, real
...                 companies or real mailboxes: the only address used in a form is a reserved ".invalid" one.


*** Variables ***
# ---- Navigation ------------------------------------------------------------------------------------
@{TOP_LEVEL_MENUS}          What we engineer    Our platforms    How we work
${DELIVER_NAV_LABEL}        Plan to handover
@{SECTION_IDS}              top    deliver    services    products    about    contact

# ---- Services (content/services.ts, content/site.ts) -----------------------------------------------
@{SERVICES}                 Platform Engineering    Cloud Modernisation    Data Platforms    Product Engineering
...                         AI Engineering    Security & Compliance    Quality Engineering    Cloud FinOps
...                         Architecture Advisory
@{SERVICE_ANCHORS}          service-platform-engineering    service-cloud-modernisation    service-data-platforms
...                         service-product-engineering    service-ai-engineering    service-security-compliance
...                         service-quality-engineering    service-cloud-finops    service-architecture-advisory
@{SERVICE_GROUPS}           Build and modernise    Secure and optimise    Review and advise
@{SERVICE_PHASE_TABS}       Overview    Build and modernise    Secure and optimise    Review and advise

# ---- Delivery model --------------------------------------------------------------------------------
@{DELIVERY_PHASES}          Plan    Build    Run    Handover
@{SITUATIONS}               A product needs building    We are moving between data centre and cloud
...                         Releases keep breaking    The AI pilot will not reach production
...                         The cloud bill keeps climbing    An audit is on the calendar

# ---- Products --------------------------------------------------------------------------------------
@{PRODUCTS}                 CloudLens    TestForge
@{CLOUDLENS_STEP_TITLES}    Your bills in one place    One total, checked nightly    Spend matched to its owner
...                         Reports finance can use
@{TESTFORGE_STEP_TITLES}    Your application, mapped    Tests that live with the code
...                         Parallel runs, fewer false alarms    One report, one decision

# ---- About -----------------------------------------------------------------------------------------
${ABOUT_STATEMENT}          DHINEX is an engineering firm
@{PRINCIPLES}               Golden paths instead of ticket queues    AI-native delivery    Handover on the plan

# ---- Contact form ----------------------------------------------------------------------------------
${HERO_HEADLINE}            Where complexity meets clarity.
${FORM_LABEL}               Book a working session
@{FORM_FIELD_LABELS}        Name    Work email    Company    Where you are starting    What's in the way?
@{TOPIC_OPTION_GROUPS}      Situations    Service areas
${EMAIL_ERROR_TEXT}         Enter a work email address.
${FORM_IDLE_STATUS}         We write the email for you, addressed to contact@dhinex.io.
${NAME_MAX}                 100
${NOTE_MAX}                 1000
# Reserved ".invalid" domain: can never be a real mailbox.
${SAFE_TEST_EMAIL}          qa.robot@example.invalid
${SAFE_TEST_NAME}           QA Robot
${SAFE_TEST_COMPANY}        Example Test Company
@{INVALID_EMAILS}           plainaddress    missing-at.example.invalid    user@nodot    user@@example.invalid
...                         user name@example.invalid

# ---- Blog (content/blog.ts) ------------------------------------------------------------------------
@{BLOG_CATEGORIES}          Cloud & DevOps    Engineering    Testing    AI    FinOps    Build in public
${BLOG_RSS_PATH}            /blogs/rss.xml

# ---- Footer / legal --------------------------------------------------------------------------------
${CLOSING_LINE}             Bring us the complex part.
${LEGAL_NAME}               DHINEX. All rights reserved.
