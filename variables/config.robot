*** Variables ***
# Defaults for local runs. TestForge environment values (Settings > Environments) replace these.
# Names are lower case because TestForge passes environment variables to Robot in lower case.
# BASE_URL is set by TestForge from the environment's base URL. Do not create a variable named base_url.
${BASE_URL}                 https://testforge.dhinex.cloud
${testforge_username}       ${EMPTY}
${testforge_password}       ${EMPTY}
# Name of the project the suite works in. IDs are discovered from the Projects page at run time.
${testforge_project_name}   AuditTrail
${headless}                 true
${ui_timeout}               20s
# Reserved for future write tests. Every test in this suite is read-only today.
${allow_writes}             false
# Fixture names the suite expects to find in the project (change them if your project uses other names).
${known_iteration_name}     Sprint 1
${known_plan_name}          Staging Testing
${known_case_key}           TC-0001
${known_run_key}            R-1
${known_automated_run_key}   R-31
