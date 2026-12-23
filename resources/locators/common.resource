*** Variables ***
# Central locators. Prefer data-testid, aria-label, id and form names over visible wording.
${SHELL}                  [data-testid="shell-content-column"]
${WORKSPACE_CRUMB}        [data-testid="workspace-crumb"]
${AUTH_EMAIL}             \#auth-email
${AUTH_PASSWORD}          \#auth-password
${AUTH_SUBMIT}            button[type="submit"]
${AUTH_SHOW_PASSWORD}     button[aria-label="Show password"]
${AUTH_HIDE_PASSWORD}     button[aria-label="Hide password"]
# The user menu button holds the signed-in e-mail address, so it is found by the configured username.
${USER_MENU_BUTTON}       button:has-text("${testforge_username}")
${SIGN_OUT}               [role="menuitem"]:has-text("Sign out"), button:has-text("Sign out")
${PALETTE_OPEN}           button:has-text("Search or jump to")
${PALETTE_DIALOG}         [aria-label="Command palette"]
${PALETTE_INPUT}          input[aria-label="Type a command or search"]
${PALETTE_OPTION}         [role="option"]
${SIDEBAR_COLLAPSE}       button[aria-label="Collapse sidebar"]
${SIDEBAR_OPEN}           button[aria-label="Open navigation"]
${THEME_TO_LIGHT}         button[aria-label="Switch to light theme"]
${THEME_TO_DARK}          button[aria-label="Switch to dark theme"]
${INVITATIONS_BUTTON}     button[aria-label="Invitations"], button:has-text("Invitations")
${ROWS}                   tbody tr
${NEXT_PAGE}              button[aria-label="Next page"]
${PREVIOUS_PAGE}          button[aria-label="Previous page"]
