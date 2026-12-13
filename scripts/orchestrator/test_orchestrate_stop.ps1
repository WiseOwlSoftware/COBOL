#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — the orchestrator loop is Windows-hosted: these cases drive Windows Terminal (a fake wt.exe), Win32_Process, USERPROFILE and directory junctions
# Self-test for orchestrate.ps1 (stop), driven by a fake -ClaudeExe (testdata/fake-claude.ps1); no Pester, no real
# session. Proves: stop.ps1, a second instance refused, the hard and soft context caps (the soft cap never stops a
# running fleet and a loop unit cannot launch one after STOP-UNIT) and a subagent's context, the time
# soft cap and the progress line (kb/Work PB3638), an owner question.
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_stop.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

# 4g. stop.ps1: creates STOP, reports status, and -Clear removes STOP, STOP-UNIT and the fleet STOP
$sc = Join-Path $Root 'stopscript'
New-Item -ItemType Directory -Force -Path (Join-Path $sc 'scratch') | Out-Null
$StopPs = Join-Path (Split-Path $Orch) 'stop.ps1'
& pwsh -NoProfile -File $StopPs -CoordDir $sc | Out-Null
Check 'stop.ps1 creates STOP' (Test-Path (Join-Path $sc 'STOP')) $true
Check 'stop.ps1 -Status reports it' ((& pwsh -NoProfile -File $StopPs -Status -RepoDir $FxRepo -CoordDir $sc) -join ' ' -match 'STOP pending: True') $true
Check 'stop.ps1 does not create the global stop' (Test-Path (Join-Path $sc 'scratch/STOP')) $false
Set-Content -Path (Join-Path $sc 'STOP-UNIT') -Value 'x'; Set-Content -Path (Join-Path $sc 'scratch/STOP-loop') -Value 'x'
& pwsh -NoProfile -File $StopPs -Clear -CoordDir $sc | Out-Null
Check 'stop.ps1 -Clear removes all three' (@('STOP', 'STOP-UNIT', 'scratch/STOP-loop') | Where-Object { Test-Path (Join-Path $sc $_) }).Count 0
& pwsh -NoProfile -File $StopPs -Global -CoordDir $sc | Out-Null
Check 'stop.ps1 -Global creates the loop and the global stop' "$(Test-Path (Join-Path $sc 'STOP')) $(Test-Path (Join-Path $sc 'scratch/STOP'))" 'True True'
Check 'stop.ps1 -Status names the global stop' ((& pwsh -NoProfile -File $StopPs -Status -RepoDir $FxRepo -CoordDir $sc) -join ' ' -match 'GLOBAL stop \(scratch/STOP\): True') $true
& pwsh -NoProfile -File $StopPs -Clear -CoordDir $sc | Out-Null
Check 'stop.ps1 -Clear leaves the global stop' (Test-Path (Join-Path $sc 'scratch/STOP')) $true
& pwsh -NoProfile -File $StopPs -Clear -Global -CoordDir $sc | Out-Null
Check 'stop.ps1 -Clear -Global removes it' (Test-Path (Join-Path $sc 'scratch/STOP')) $false

# 6. a second instance is refused while the first one's PID is alive (this test's own PID stands in for it)
$r = Run-Orch 'second' 'good' @('-Unit', 'wave') {
    param($c) Set-Content -Path (Join-Path $c 'orchestrate.lock') -Value (@{ pid = $PID; started_at = (Get-Date).ToString('o') } | ConvertTo-Json -Compress) }
Check 'second instance exit' $r.code 3
Check 'second instance started nothing' $r.runs 0
Check 'live lock kept' (Test-Path (Join-Path $r.coord 'orchestrate.lock')) $true
# ...and a lock left by a dead process is stale and taken over. The dead PID is one no process can hold: this host's
# live PIDs pass 1,000,000, and Windows ignores a PID's two low bits, so the 999999 this case once used named the live
# process 999996 whenever one existed (a red that passed alone, wave 1074 A2). Int32.MaxValue - 3 is above any PID
# Windows or Linux (pid_max <= 2^22) assigns.
$r = Run-Orch 'stale' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0') {
    param($c) Set-Content -Path (Join-Path $c 'orchestrate.lock') -Value (@{ pid = [int]::MaxValue - 3; started_at = 'long ago' } | ConvertTo-Json -Compress) }
Check 'stale lock taken over' $r.runs 1
# ...and so is a lock whose PID is alive but now names a process that started AFTER the lock was written: Windows reuses
# an exited supervisor's id (an unrelated bash can hold the dead loop's PID, and the restart must not refuse)
$r = Run-Orch 'reused' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0') {
    param($c) Set-Content -Path (Join-Path $c 'orchestrate.lock') -Value (@{ pid = $PID; started_at = (Get-Process -Id $PID).StartTime.AddDays(-30).ToString('o') } | ConvertTo-Json -Compress) }
Check 'reused-PID lock taken over' $r.runs 1
# ...and the holder test reads started_at the same under every culture: ConvertFrom-Json
# makes the ISO text a DateTime, and a round trip through the current culture's text would read the first of December as 12 January
# (en-GB) or fail to parse at all (de-DE). Each lock is read as the readers read it (ConvertFrom-Json) and as a string.
Import-Module (Join-Path $PSScriptRoot 'LoopLock.psm1') -Force
$born = [DateTimeOffset](Get-Process -Id $PID).StartTime
$saved = [Globalization.CultureInfo]::CurrentCulture
try {
    foreach ($culture in 'en-GB', 'de-DE', 'en-US') {
        [Globalization.CultureInfo]::CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo($culture)
        $got = foreach ($at in $born.AddSeconds(1), $born.AddHours(-1)) {
            $json = @{ pid = $PID; started_at = $at.ToString('o', [Globalization.CultureInfo]::InvariantCulture) } | ConvertTo-Json -Compress
            Test-LoopLockHeld ($json | ConvertFrom-Json)
            Test-LoopLockHeld ($json | ConvertFrom-Json -DateKind String)
        }
        Check "lock holder under $culture`: live held, reused not (as DateTime and as string)" ($got -join ' ') 'True True False False'
    }
} finally { [Globalization.CultureInfo]::CurrentCulture = $saved }

# 7. the HARD context cap sends STOP-UNIT and the loop's fleet stop, and the unit hands off gracefully (no kill)
$r = Run-Orch 'cap' 'bigcontext' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-MaxContextTokens', '1000')
Check 'cap: STOP-UNIT sent' $r.units[0].stop_unit_sent $true
Check 'cap: past the hard cap the fleet stop is sent too' "$($r.units[0].wind_down) $($r.units[0].fleet_stop_sent)" 'context-hard True'
Check 'cap: not killed' $r.units[0].killed $false
Check 'cap: handoff split' $r.units[0].handoff_outcome 'split'
Check 'cap: the fleet stop the supervisor wrote for its own wind-down ended with it (-MaxUnits 1 ended the loop)' (Test-Path (Join-Path $r.coord 'scratch/STOP-loop')) $false

# 7c. THE SOFT CAP NEVER THROWS A FLEET AWAY: past -MaxContextTokens with a Workflow running, the unit gets
# STOP-UNIT only: no fleet stop (its fleet finishes), no kill; and the dispatch guard refuses a SECOND fleet launch from this
# loop unit (the supervisor marks the session with COBOL_LOOP_UNIT; wave 1038 launched eight implementers after the signal)
$r = Run-Orch 'softcap' 'softcap' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-MaxContextTokens', '1000', '-HardContextTokens', '100000')
Check 'soft cap: STOP-UNIT sent, recorded as the soft wind-down with a fleet running' "$($r.units[0].stop_unit_sent) $($r.units[0].wind_down) $($r.units[0].fleet_at_wind_down)" 'True context-soft True'
Check 'soft cap: no fleet stop, so the running fleet is not thrown away' "$($r.units[0].fleet_stop_sent) $((Get-Content (Join-Path $r.coord 'soft-fleet-stop-seen.txt') -Raw).Trim())" 'False False'
Check 'soft cap: the unit is marked as a loop unit' ((Get-Content (Join-Path $r.coord 'loop-unit-env.txt') -Raw).Trim()) 'wave'
Check 'soft cap: a fleet launch after STOP-UNIT is refused by the dispatch guard' ((Get-Content (Join-Path $r.coord 'guard-exit.txt') -Raw).Trim()) '2'
Check 'soft cap: the fleet finished and the unit handed off done, not killed' "$($r.units[0].handoff_outcome) $($r.units[0].killed)" 'done False'
Check 'soft cap: the supervisor says the fleet finishes first' ($r.out -match 'soft cap 1000: STOP-UNIT .*its running fleet finishes and lands first') $true
Check 'the shipped soft and hard caps (measured, design 4.3)' ((Get-Content $Orch -Raw) -match '\[int\]\$MaxContextTokens = 200000,' -and (Get-Content $Orch -Raw) -match '\[int\]\$HardContextTokens = 500000,') $true

# 7d. THE OWNER'S HAND-OFF AT ABOUT 60 MINUTES AND THE PROGRESS LINE (kb/Work PB3638): past -UnitSoftMinutes the unit gets
# STOP-UNIT exactly as at the context soft cap (no fleet stop, its running fleet finishes), recorded as `time-soft`; and
# the supervisor logs a PROGRESS line every -ProgressSeconds while the unit runs
$r = Run-Orch 'timecap' 'softcap' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-UnitSoftMinutes', '0.01', '-ProgressSeconds', '1')
Check 'time cap: STOP-UNIT sent, recorded as the time soft wind-down, no fleet stop' "$($r.units[0].stop_unit_sent) $($r.units[0].wind_down) $($r.units[0].fleet_stop_sent)" 'True time-soft False'
Check 'time cap: the fleet finished and the unit handed off done, not killed' "$($r.units[0].handoff_outcome) $($r.units[0].killed)" 'done False'
Check 'progress: the supervisor logs the PROGRESS line while the unit runs' ($r.out -match 'PROGRESS wave at \d+ min: groups running 0') $true
Check 'the shipped hand-off and progress period (the owner''s bar, design 4.3)' ((Get-Content $Orch -Raw) -match '\[double\]\$UnitSoftMinutes = 60,' -and (Get-Content $Orch -Raw) -match '\[int\]\$ProgressSeconds = 600,') $true

# 7b. a SUBAGENT's context past the cap is not the unit's context: the unit is not wound down
$r = Run-Orch 'capsub' 'bigsubagent' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-MaxContextTokens', '50000')
Check 'capsub: no STOP-UNIT' $r.units[0].stop_unit_sent $false
Check 'capsub: handoff done' $r.units[0].handoff_outcome 'done'
Check 'capsub: subagent peak recorded' ($r.units[0].peak_subagent_context -gt 900000) $true

# 8. an owner question stops the loop and is written down
$r = Run-Orch 'owner' 'owner' @('-Unit', 'decide', '-FastFailSeconds', '0')
Check 'owner exit' $r.code 5
Check 'owner ran once' $r.runs 1
Check 'owner question written' ((Get-Content (Join-Path $r.coord 'OWNER-QUESTIONS.md') -Raw) -match 'reading A or reading B') $true

Complete-OrchTest 'stop'
