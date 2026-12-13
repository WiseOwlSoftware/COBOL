#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — the orchestrator loop is Windows-hosted: these cases drive Windows Terminal (a fake wt.exe), Win32_Process, USERPROFILE and directory junctions
# Self-test for orchestrate.ps1 (prompt), driven by a fake -ClaudeExe (testdata/fake-claude.ps1); no Pester, no real
# session. Proves: the owner's grant (quota-grants.json) reaches the wave unit's budget, which no argument carries
# (-BorrowDays is no parameter), and the session's tasks directory reaches the wave unit's prompt.
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_prompt.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

# 4c. the owner's grant reaches the wave unit's plan_wave call (the supervisor's gate alone is not enough): the grant is
#     a record in the coordination directory, so the unit's own budget.py reading (what plan_wave.py --from-budget runs)
#     borrows its days with no argument threaded through the prompt
$words = 'the owner''s words of this case'
$grant = {
    param($coord)
    $fmt = "yyyy'-'MM'-'dd'T'HH':'mm':'ss'+00:00'"
    $ci = [Globalization.CultureInfo]::InvariantCulture
    $now = [DateTime]::UtcNow
    $entry = [ordered]@{ account = 'account1'; days = 2; expires_at = $now.AddDays(1).ToString($fmt, $ci)
        set_at = $now.AddMinutes(-1).ToString($fmt, $ci); set_by = 'the self-test'; owner_words = $words }
    Set-Content -Path (Join-Path $coord 'quota-grants.json') -Value (ConvertTo-Json -InputObject @($entry) -Depth 3) -Encoding utf8
}
$r = Run-Orch 'grant' 'budget' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0') $grant
$inv = Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw
$said = [regex]::Escape("borrowing 2 days by the owner's grant until ") + '.*' + [regex]::Escape(": ""$words""; the plan's line is ")
Check 'the supervisor''s budget line names the owner''s grant' ($r.out -match $said) $true
$ub = try { Get-Content (Join-Path $r.coord 'unit-budget.json') -Raw | ConvertFrom-Json } catch { $null }
Check 'the wave unit''s own budget reading borrows the grant''s days' $ub.borrow_days 2
Check 'the wave unit''s own budget reading carries the owner''s words' $ub.grant.owner_words $words
Check 'the wave unit plans from its budget with no borrowed days in its prompt' ($inv -match 'plan_wave\.py --from-budget --scratch') $true
Check 'no borrow flag or placeholder in the unit prompt' ($inv -match '--borrow-days|\{BORROW_DAYS\}') $false
Check 'the wave unit plans with the loop''s own fleet stop' ($inv -match 'scratch[\\/]+STOP-loop''` plans the wave') $true
Check 'no stop placeholder left in the prompt' ($inv -match '\{(FLEET|GLOBAL)_STOP\}') $false

# 4c'. borrowed days are no argument of the supervisor: the record is their one statement
$r = Run-Orch 'noborrow' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-BorrowDays', '2')
Check '-BorrowDays is refused as an unknown parameter' (($r.code -ne 0) -and ($r.out -match "parameter name 'BorrowDays'")) $true
Check '-BorrowDays starts no unit' $r.runs 0

# 4d. the wave unit's prompt names the Workflow task-output directory of ITS session, so it can block on the result
$r = Run-Orch 'tasksdir' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0')
$inv = Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw
$sid = [regex]::Match($inv, '--session-id \| ([0-9a-f-]{36})').Groups[1].Value
Check 'tasks dir names the unit session' ($inv -match [regex]::Escape("claude/E--COBOL/$sid/tasks")) $true
Check 'no placeholder left in the prompt' ($inv -match '\{TASKS_DIR\}') $false

Complete-OrchTest 'prompt'
