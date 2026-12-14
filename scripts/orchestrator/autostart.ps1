#Requires -Version 7.0

<#
.SYNOPSIS
Start the orchestrator loop after logon (the reboot path). Launched in a Windows Terminal tab by the Startup entry that
install-autostart.ps1 writes. Design: docs/rearchitecture/DESIGN-orchestrator-loop.md, section "Starting at logon".

.DESCRIPTION
Replaces an older launcher under %LOCALAPPDATA% (an interactive `claude` session whose prompt had to re-create a
session-only cron job). The supervisor needs no cron: it owns its own timing (budget.py holds until the session reset or until
the next pacing day, the weekly reset time plus 5 minutes) and every unit is a fresh session chained by a handoff file, so a reboot loses at most the unit that was running.

Order: wait for the desktop, ensure the landing driver (`landing_driver.py ensure`, whatever stop stands: the driver serves
every account lane and observes a lane a stop addresses; DESIGN-landing-pipeline.md section 9.4), honour the STOP file,
fast-forward the checkout when it is clean, run orchestrate.ps1 in THIS window (so the owner can watch it), and print what
its exit code means. -DryRun prints each step and starts nothing.
#>
[CmdletBinding()]
param(
    [int]$DelaySeconds = 25,
    [string]$CoordDir = $(if ($env:COBOL_COORD_DIR) { $env:COBOL_COORD_DIR } else { 'E:\COBOL-coord' }),
    [string]$RepoDir = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent),
    [switch]$DryRun,
    # Extra arguments for orchestrate.ps1 (for example -MaxUnits 1); the Startup entry passes none.
    [string[]]$SupervisorArgs = @()
)
$ErrorActionPreference = 'Stop'

function Say([string]$m) { Write-Host "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $m" }

$Stop = Join-Path $CoordDir 'STOP'
$Questions = Join-Path $CoordDir 'OWNER-QUESTIONS.md'
$Supervisor = Join-Path (Join-Path $RepoDir 'scripts') 'orchestrator/orchestrate.ps1'

if ($DelaySeconds -gt 0 -and -not $DryRun) {
    Say "waiting $DelaySeconds s for the desktop, network and WSL to come up"
    Start-Sleep -Seconds $DelaySeconds
}
New-Item -ItemType Directory -Force -Path $CoordDir | Out-Null

# THE LANDING DRIVER, by its one starter (`ensure`: a running driver is left as it is). Before the STOP check: a loop's
# STOP addresses only its own lane, and the driver observes that lane rather than leave every lane undriven.
$Driver = Join-Path (Join-Path $RepoDir 'scripts') 'orchestrator/landing_driver.py'
if ($DryRun) { Say "DRY RUN: python $Driver --coord $CoordDir ensure --repo $RepoDir" }
else {
    $out = & python $Driver --coord $CoordDir ensure --repo $RepoDir 2>&1
    Say "$(($out | Select-Object -Last 1))"
}

if (Test-Path $Stop) {
    Say "STOP is present ($Stop): not starting. Delete it to let the loop run."
    return
}
if (Test-Path $Questions) {
    Say "an owner question is waiting in $Questions; read and answer it, delete the file, then start the loop."
    Get-Content $Questions -TotalCount 30
    return
}

# Bring the checkout up to date by the ONE routine that does it (adopt_main.py): origin/main once CI's run on
# it has succeeded, only when nothing tracked but the always-dirty settings file is modified (never stash, never reset).
# The supervisor runs the same routine between its units, so a landing after this start is adopted too.
$Adopt = Join-Path (Join-Path $RepoDir 'scripts') 'orchestrator/adopt_main.py'
if ($DryRun) { Say "DRY RUN: python $Adopt adopt --repo $RepoDir --coord $CoordDir" }
else {
    $out = & python $Adopt adopt --repo $RepoDir --coord $CoordDir 2>&1
    Say "$(($out | Select-Object -Last 1))"
}

$argsList = @('-NoProfile', '-File', $Supervisor, '-Watch') + $SupervisorArgs
if ($DryRun) {
    Say "DRY RUN: pwsh $($argsList -join ' ')"
    return
}
Say "starting the supervisor: pwsh $($argsList -join ' ')"
& pwsh @argsList
$code = $LASTEXITCODE
$meaning = switch ($code) {
    0 { 'stopped normally (STOP file, -MaxUnits, stop-week budget)' }
    3 { 'another supervisor instance is already running' }
    4 { 'the circuit breaker tripped (three failed units); read the newest log in the coordination directory' }
    5 { "an owner question is waiting in $Questions" }
    default { 'unexpected exit code' }
}
Say "supervisor exited with ${code}: $meaning"
if ($code -eq 5 -and (Test-Path $Questions)) { Get-Content $Questions -TotalCount 40 }
