#!/usr/bin/env bash
# Runs the TestForge UI regression suite locally (macOS, Linux, Git Bash).
#
#   export TESTFORGE_USERNAME="you@company.com"
#   export TESTFORGE_PASSWORD="..."        # never commit this
#   ./scripts/run_suite.sh                 # whole suite
#   ./scripts/run_suite.sh projects        # one module (folder name under suites/)
#   ./scripts/run_suite.sh all smoke       # only tests tagged smoke
#   DRYRUN=1 ./scripts/run_suite.sh        # check syntax only, no browser
set -euo pipefail
cd "$(dirname "$0")/.."

module="${1:-all}"
tag="${2:-}"
outdir="${OUTPUT_DIR:-reports}"

if [[ -z "${DRYRUN:-}" && ( -z "${TESTFORGE_USERNAME:-}" || -z "${TESTFORGE_PASSWORD:-}" ) ]]; then
  echo "Set TESTFORGE_USERNAME and TESTFORGE_PASSWORD first (see README)." >&2
  exit 2
fi

args=(-m robot --variablefile variables/env_credentials.py --outputdir "$outdir")
[[ -n "${DRYRUN:-}" ]] && args+=(--dryrun)
[[ -n "$tag" ]] && args+=(--include "$tag")
if [[ "$module" != "all" ]]; then
  # The sign-in set-up lives in suites/__init__.robot, so a module is chosen by suite name.
  suite_name="$(echo "$module" | tr '_' ' ' | python -c 'import sys; print(sys.stdin.read().strip().title())')"
  args+=(--suite "$suite_name")
fi
args+=(suites)

python "${args[@]}"
