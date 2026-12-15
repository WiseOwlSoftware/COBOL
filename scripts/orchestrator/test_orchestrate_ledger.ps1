#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — the orchestrator loop is Windows-hosted: these cases drive Windows Terminal (a fake wt.exe), Win32_Process, USERPROFILE and directory junctions
# Self-test for orchestrate.ps1 (ledger), driven by a fake -ClaudeExe (testdata/fake-claude.ps1); no Pester, no real
# session. Proves: the owed ledger publish is announced and posted to the running account's mailbox once per stamp, and a
# landing pushed from ANOTHER clone while the supervisor's checkout stays behind is announced (the stamp
# is main's, fetched). The repository is a scratch clone of a scratch bare origin, never this machine's real one.
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_ledger.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

# git in a scratch repository: a leading `-C <dir>` stays first, where the door and the self-test tracer read it.
function G {
    $at = @(); $rest = @($args)
    if ($rest.Count -ge 2 -and $rest[0] -eq '-C') { $at = $rest[0..1]; $rest = @($rest | Select-Object -Skip 2) }
    & $PY $GitDoor @at -c user.email=t@t -c user.name=t @rest 2>&1 | Out-Null
    if ($LASTEXITCODE) { throw "git $args failed" }
}
function Land([string]$clone, [string]$file, [string]$text) {
    New-Item -ItemType Directory -Force -Path (Split-Path (Join-Path $clone $file)) | Out-Null
    Set-Content -Path (Join-Path $clone $file) -Value $text -Encoding utf8
    G -C $clone add -A; G -C $clone commit -q -m "land $file"; G -C $clone push -q origin main
}
$Origin = Join-Path $Root 'origin.git'
$LedgerRepo = Join-Path $Root 'checkout'
$Lander = Join-Path $Root 'lander'
G -C $Root init -q --bare -b main $Origin
G -C $Root init -q -b main $LedgerRepo
G -C $LedgerRepo remote add origin $Origin
Land $LedgerRepo 'kb/Work/PB1.md' (Note 'PB1' 'a ledger input')
G -C $Root clone -q $Origin $Lander

# 4i. PUBLISH THE LEDGER EACH TIME: a headless unit cannot publish, so the supervisor announces an owed publish after every unit
# (and says nothing once the current stamp is marked published)
$r = Run-Orch 'ledgerowed' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-RepoDir', $LedgerRepo)
Check 'an owed ledger publish is announced after a unit' ($r.out -match 'LEDGER PUBLISH OWED') $true
# ... and posted to the mailbox of the account running the loop (`send --to account`), as a
# well-formed `publish` from the loop, and nothing in the other lane's inbox
$lane = & python -c "import sys, pathlib; sys.path[:0] = [sys.argv[1], sys.argv[2]]; import mailbox; print(mailbox.account_lane(pathlib.Path(sys.argv[3])))" (Split-Path (Split-Path $Orch)) (Split-Path $Orch) $r.coord
$other = if ($lane -eq 'operator') { 'mythos' } else { 'operator' }
$mb = @(Get-ChildItem (Join-Path $r.coord "mailbox/to-$lane") -Filter '*.json' -ErrorAction SilentlyContinue)
Check "the owed publish is one message in the running account's inbox" $mb.Count 1
Check "the other lane's inbox holds nothing" @(Get-ChildItem (Join-Path $r.coord "mailbox/to-$other") -Filter '*.json' -ErrorAction SilentlyContinue).Count 0
if ($mb.Count) {
    $m = Get-Content $mb[0].FullName -Raw | ConvertFrom-Json
    Check 'the publish message: from the loop, kind publish, a ref to the unit log' "$($m.from) $($m.kind) $([bool](Test-Path $m.refs[0]))" 'loop publish True'
}
$r2 = Run-Orch 'ledgerowed' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-RepoDir', $LedgerRepo)
Check 'a second owed unit adds no second message for the same stamp' @(Get-ChildItem (Join-Path $r.coord "mailbox/to-$lane") -Filter '*.json').Count 1
$r = Run-Orch 'ledgercurrent' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-RepoDir', $LedgerRepo) {
    param($c) & python (Join-Path (Split-Path $Orch) 'ledger_state.py') mark-published --repo $LedgerRepo --coord $c --url 'https://claude.ai/artifact/test' | Out-Null }
Check 'a published ledger is not announced again' ($r.out -match 'LEDGER PUBLISH OWED') $false
# A landing from a lander's worktree leaves the supervisor's checkout behind, and no publish would be
# announced. A landing pushed from another clone is owed at the next unit, and the line names the stale checkout.
Land $Lander 'kb/Work/PB2.md' (Note 'PB2' 'landed elsewhere')
# A fetch that fails (here a held lock on the ref ledger_state.py fetches into, its own,
# so only another ledger check could hold it) reads main's stamp from the stale ref, "current" although a
# landing is owed: the supervisor says the failed fetch, never a silent "current".
$lock = Join-Path $LedgerRepo '.git/refs/ledger-state/origin/main.lock'
New-Item -ItemType Directory -Force -Path (Split-Path $lock) | Out-Null
Set-Content -Path $lock -Value 'held by another fetch' -Encoding ascii
try { $r = Run-Orch 'ledgercurrent' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-RepoDir', $LedgerRepo) }
finally { Remove-Item $lock -Force -ErrorAction SilentlyContinue }
Check 'a lost fetch is said, not read as a silent current' ($r.out -match 'ledger check: current .*fetch failed') $true
$r = Run-Orch 'ledgercurrent' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0', '-RepoDir', $LedgerRepo)
Check 'a landing pushed from another clone is announced owed (main, not the checkout)' ($r.out -match 'LEDGER PUBLISH OWED') $true
Check '... naming the stale checkout and its fast-forward to the ref it read main from' ($r.out -match 'merge --ff-only refs/ledger-state/origin/main') $true

Complete-OrchTest 'ledger'
