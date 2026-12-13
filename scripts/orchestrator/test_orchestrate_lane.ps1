# SELF-TEST-PLATFORM: windows — the orchestrator loop is Windows-hosted: these cases drive Windows Terminal (a fake wt.exe), Win32_Process, USERPROFILE and directory junctions
# Self-test for orchestrate.ps1 (lane), driven by a fake -ClaudeExe (testdata/fake-claude.ps1) and a fake -Python
# (testdata/fake-python.ps1, which records every `landing_driver.py ensure`); no Pester, no real session. Proves: the
# supervisor ensures the landing driver for as long as it lives, unit or no unit: through a failure
# backoff (the same Wait-Until a budget hold sleeps in), on its own -LandLaneSeconds period, never once STOP exists, and
# never at -LandLaneSeconds 0; and it ticks no lane itself (the driver runs them).
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_lane.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

function Run-Lane([string]$case, [string[]]$extra) {
    # Run-Orch fixes -BackoffBaseSeconds, which these cases set themselves, so the supervisor is started here.
    $coord = Join-Path $Root $case
    New-Item -ItemType Directory -Force -Path $coord | Out-Null
    $env:FAKE_CLAUDE_MODE = 'fastfail'
    $env:FAKE_CLAUDE_MARK = Join-Path $coord 'fake-invocations.txt'
    $out = & pwsh -NoProfile -File $Orch -ClaudeExe $Fake -CoordDir $coord -RepoDir $FxRepo -TelemetryDir $Tele -IdleCloseSeconds 1 `
        -FastFailSeconds 120 -Unit wave -Python $FakePython @extra 2>&1
    $code = $LASTEXITCODE
    $calls = Join-Path $coord 'fake-python-driver-calls.txt'
    return [pscustomobject]@{ code = $code; out = ($out -join "`n"); coord = $coord
        runs = $(if (Test-Path $env:FAKE_CLAUDE_MARK) { @(Get-Content $env:FAKE_CLAUDE_MARK).Count } else { 0 })
        calls = $(if (Test-Path $calls) { @(Get-Content $calls) } else { @() }) }
}

# 1. THE DRIVER IS ENSURED IN A BACKOFF, AND NOT ONCE STOP EXISTS. One unit fails at once and the supervisor backs off 600 s:
# no unit runs. The supervisor calls `landing_driver.py ensure` every second of it (the unit's own are few: the loop's top and
# its start, and a period of 1 s if it lasts that long), until the fake python's 8th call creates STOP: the wait ends at once
# ('STOP during the backoff') and no 9th call starts, so the count is exactly 8. Without the fix the backoff never calls it,
# STOP never appears and the supervisor runs a second unit after 600 s (-MaxUnits 2 ends the run there, so the regression
# fails instead of looping on). A driver that died during a budget hold or a backoff is so resumed within one period.
# The backoff is long enough that only STOP can end it: a fixed time limit must never decide the verdict. At 30 s it
# raced the 8th call, one `pwsh` start of the fake python per second, so a host where a call took over about 5 s ran a second unit.
$env:FAKE_PYTHON_CHECKPOINT_SECONDS = '0'   # the fake's slow first checkpoint (PB2590) would keep the unit, and its calls, alive for 40 s
$env:FAKE_PYTHON_STOP_AFTER_CALLS = '8'
$r = Run-Lane 'lanebackoff' @('-BackoffBaseSeconds', '600', '-LandLaneSeconds', '1', '-MaxUnits', '2')
Remove-Item Env:\FAKE_PYTHON_STOP_AFTER_CALLS
Check 'backoff: the driver was ensured until STOP appeared, then never again' $r.calls.Count 8
Check 'backoff: only the one unit ran (the 600 s backoff ended on STOP, not on its timer)' $r.runs 1
Check 'backoff: the wait ended on STOP' ($r.out -match 'STOP during the backoff') $true
Check 'backoff: a clean stop' $r.code 0
# THE SUPERVISOR CONFIGURES ITS LANE: every call names the supervisor (`ensure` records the settings for its lane while it
# holds the loop's lock) and carries its cap, its permission mode and the resolved launch of -ClaudeExe.
Check 'driver: the call carries the cap, the permission mode and the resolved claude launch' ($r.calls[0] -match ' --max-agents 3 ' -and $r.calls[0] -match ' --permission-mode bypassPermissions ' -and $r.calls[0] -match ' --claude=-File ' -and $r.calls[0] -match 'fake-claude\.ps1') $true   # (this fake ps1 sees `--claude=C:\...` split at the colon; the real python gets each piece whole)
Check 'driver: every call names the supervisor whose settings it passes' (@($r.calls | Where-Object { $_ -notmatch ' --supervisor-pid \d+ ' }).Count) 0

# 2. -LandLaneSeconds 0 starts no driver anywhere, a backoff included.
$r = Run-Lane 'lanezero' @('-BackoffBaseSeconds', '2', '-LandLaneSeconds', '0', '-MaxUnits', '2')
Check 'no driver at -LandLaneSeconds 0: two units ran' $r.runs 2
Check 'no driver at -LandLaneSeconds 0: not one call' $r.calls.Count 0

# 3. -ReviewAgents 0 still ensures the driver, with no agents (landing_driver.py then runs no review step).
$r = Run-Lane 'reviewzero' @('-BackoffBaseSeconds', '2', '-LandLaneSeconds', '1', '-ReviewAgents', '0', '-MaxUnits', '2')
Check 'review lane off at -ReviewAgents 0: the driver was still ensured' ($r.calls.Count -ge 1) $true
Check 'review lane off at -ReviewAgents 0: with --max-agents 0' (@($r.calls | Where-Object { $_ -notmatch ' --max-agents 0 ' }).Count) 0

Complete-OrchTest 'lane'
