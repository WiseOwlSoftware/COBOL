# build-local.ps1 - the local gate as one command (the pwsh twin of build-local.sh; docs/rearchitecture/
# DESIGN-test-build-ci.md §3.14). It sets the process priority and runs scripts/gate.py, which takes this worktree's gate
# lock, decides the change's lane, runs the audits beside the build, takes a gate slot, builds the solution, runs every
# test target (scripts/build_targets.json) not up to date at its key, checks each population by name and prints
# `=== BUILD-LOCAL GATE: ... ===`.
# The gate runs detached in its run directory (`TestResults/build-local/<run>/`: gate.log, gate.pid, verdict.json), so
# it reaches its verdict even if this command is killed; `python scripts/gate.py --await <run>` reads it. A re-gate of an
# unchanged tree answers from the recorded GREEN (`... GREEN - REUSED: ...`).
# Usage:  pwsh scripts/build-local.ps1 [-Priority BelowNormal|Idle]
# -Priority: Windows passes BelowNormal and Idle down to child processes, so the build, dotnet test, every testhost and
# every compiled COBOL program run at that priority.
param([ValidateSet('Normal', 'BelowNormal', 'Idle')][string]$Priority = 'Normal')
$ErrorActionPreference = 'Continue'
if ($Priority -ne 'Normal') {
    [System.Diagnostics.Process]::GetCurrentProcess().PriorityClass = [System.Diagnostics.ProcessPriorityClass]::$Priority
    Write-Host "build-local: running at $Priority priority (inherited by build, test hosts and compiled programs)"
}
Set-Location (Split-Path -Parent $PSScriptRoot)
# THE ONE INTERPRETER (scripts/python-resolve.ps1, the twin of python-resolve.sh): a host with no
# runnable Python ends on the gate's own verdict line, NOT RUN [interpreter] (an ENVIRONMENT cause in
# gate_verdict.NOT_RUN_CAUSES) with exit 2 as the driver's NOT RUN does.
try {
    . (Join-Path $PSScriptRoot 'python-resolve.ps1')
} catch {
    Write-Host "=== BUILD-LOCAL GATE: NOT RUN [interpreter] — $($_.Exception.Message) ==="
    exit 2
}
& $PY scripts/gate.py
exit $LASTEXITCODE
