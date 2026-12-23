<#
.SYNOPSIS
  Runs the TestForge UI regression suite locally (Windows PowerShell / pwsh).

.DESCRIPTION
  Reads the account from environment variables so that nothing secret is written to a file:
    TESTFORGE_USERNAME   e-mail used to sign in
    TESTFORGE_PASSWORD   its password
    TESTFORGE_URL        optional, default https://testforge.dhinex.cloud

.EXAMPLE
  $env:TESTFORGE_USERNAME = "you@company.com"
  $env:TESTFORGE_PASSWORD = Read-Host -AsSecureString | ConvertFrom-SecureString -AsPlainText
  ./scripts/run_suite.ps1                       # whole suite
  ./scripts/run_suite.ps1 -Module projects      # one module (folder name under suites/)
  ./scripts/run_suite.ps1 -Tag smoke            # only tests tagged smoke
  ./scripts/run_suite.ps1 -DryRun               # check syntax only, no browser
#>
param(
  [string]$Module = "",
  [string]$Tag = "",
  [switch]$DryRun,
  [string]$OutputDir = "reports"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not $DryRun -and (-not $env:TESTFORGE_USERNAME -or -not $env:TESTFORGE_PASSWORD)) {
  throw "Set TESTFORGE_USERNAME and TESTFORGE_PASSWORD first (see README)."
}

$robotArgs = @("-m", "robot", "--variablefile", "variables/env_credentials.py", "--outputdir", $OutputDir)
if ($DryRun) { $robotArgs += "--dryrun" }
if ($Tag) { $robotArgs += @("--include", $Tag) }
if ($Module) {
  # The folder-level set-up (sign-in) lives in suites/__init__.robot, so a module is chosen by suite name.
  $suiteName = ($Module -split "_" | ForEach-Object { (Get-Culture).TextInfo.ToTitleCase($_) }) -join " "
  $robotArgs += @("--suite", $suiteName)
}
$robotArgs += "suites"

python @robotArgs
exit $LASTEXITCODE
