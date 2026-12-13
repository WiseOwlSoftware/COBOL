#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — the orchestrator loop is Windows-hosted: these cases drive Windows Terminal (a fake wt.exe), Win32_Process, USERPROFILE and directory junctions
# Self-test for orchestrate.ps1 (campaign), driven by a fake -ClaudeExe (testdata/fake-claude.ps1); no Pester, no real
# session. Proves: the campaign lane (-Cluster); one campaign rule decides every wave-type choice, a handoff's `wave`
# included, several leads take turns and a starved lead is reported and logged; an enqueue unit starts
# for agent work (a branch waiting for review, a stopped landing) or a handoff naming `enqueue`, and finished branches
# alone start one only while the landing lane has no current survey (the lane lands them);
# open-watchers.ps1.
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_campaign.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

# 8b. THE CAMPAIGN LANE (-Cluster). A fixture register: cluster CAMP has a ready note and one it blocks;
# cluster DONE is landed. A coordination directory with no landing-lane survey reads no DECISION row, so next_unit.py
# reaches its last rule, where the lane decides.
$fx = Join-Path $Root 'campaign'
$fxWork = Join-Path $fx 'Work'
$fxRepo = Join-Path $fx 'repo'   # the supervisor's -RepoDir: not a git tree
New-Item -ItemType Directory -Force -Path $fxWork, $fxRepo | Out-Null
function New-FxNote([string]$id, [string]$status, [string]$cluster, [string]$blockedBy) {
    Set-Content -Path (Join-Path $fxWork "$id.md") -Encoding utf8 -Value @(
        '---', "title: `"$id - a campaign step`"", "id: $id", 'kind: defect', "status: $status", 'area: build/ci',
        'process_only: true', "blocked_by: [$blockedBy]", "cluster: [$cluster]", '---', '', "# $id")
}
New-FxNote 'PB901' 'open' 'CAMP' ''
New-FxNote 'PB902' 'open' 'CAMP' 'PB901'
New-FxNote 'PB903' 'landed' 'DONE' ''
# A reading belongs to an account: the fresh one is THIS process's account's, as account.py resolves it.
$Me = (& python (Join-Path $Here 'account.py') --field name)
$fresh = { param($c) Set-Content -Path (Join-Path $c 'readings.json') -Encoding utf8 -Value (ConvertTo-Json -Compress @(@{
    noted_at = (Get-Date).ToUniversalTime().ToString('o'); account = $Me; weekly_pct = 1; session_pct = 1; session_reset = (Get-Date).AddHours(4).ToUniversalTime().ToString('o') })) }
$NextUnit = Join-Path $Here 'next_unit.py'
function Next-Unit([string]$coord, [string[]]$extra) {
    return (& python $NextUnit --coord $coord @extra) -join ''
}
# A landing-lane survey written now, as the lane of this process (mythos here) writes it (land_lane.survey_path).
function Set-Survey([string]$coord, [object[]]$rows) {
    New-Item -ItemType Directory -Force -Path (Join-Path $coord 'land-lane') | Out-Null
    Set-Content -Path (Join-Path $coord 'land-lane/survey-mythos.json') -Encoding utf8 -Value (@{ at = (Get-Date).ToUniversalTime().ToString('o'); rows = @($rows); landing_order = @() } | ConvertTo-Json -Depth 5 -Compress)
}
$decisionRow = @{ name = 'w7a'; state = 'DECISION'; tip = 'abc123'; worktree = 'wt'; conflicts = $false; finisher = $false; parked = $true }
$nc = Join-Path $Root 'nextunit'
New-Item -ItemType Directory -Force -Path $nc | Out-Null
& $fresh $nc
Check 'the fix lane''s choice without -Cluster (byte for byte)' (Next-Unit $nc @()) '{"unit": "wave", "reason": "nothing pending", "housekeeping": {}, "survey": "the landing lane has no survey: no DECISION row read, no housekeeping"}'
# no reading at all chooses no meter unit (the status line's cached rate_limits are the meter)
$other = Join-Path $Root 'nextunit-other'
New-Item -ItemType Directory -Force -Path $other | Out-Null
Check 'a coordination directory with no reading still chooses the work''s unit' ((Next-Unit $other @()) | ConvertFrom-Json).unit 'wave'
$c1 = Next-Unit $nc @('--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a cluster with a ready note gets a campaign wave' "$($c1.unit) $($c1.campaign)" 'campaign run'
Check 'the campaign reason names the ready note' ($c1.reason -match 'PB901') $true
Set-Content -Path (Join-Path $nc 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign"}', '{"unit":"decide"}'
$c2 = Next-Unit $nc @('--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'after a campaign wave, a fix-lane wave' "$($c2.unit) $($c2.campaign)" 'wave between'
Add-Content -Path (Join-Path $nc 'units.jsonl') -Encoding utf8 -Value '{"unit":"wave"}'
$c3 = Next-Unit $nc @('--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'after a fix-lane wave, the campaign again' $c3.unit 'campaign'
$c4 = Next-Unit $nc @('--cluster', 'DONE', '--work', $fxWork) | ConvertFrom-Json
Check 'a landed cluster ends the lane' "$($c4.unit) $($c4.campaign)" 'wave landed'
New-FxNote 'PB904' 'open' 'HELD' 'PB901'
$c5 = Next-Unit $nc @('--cluster', 'HELD', '--work', $fxWork) | ConvertFrom-Json
Check 'a cluster with no ready note waits and runs the fix lane' "$($c5.unit) $($c5.campaign)" 'wave waiting'

# 8c. THE ALTERNATION IS THE SUPERVISOR'S, NOT THE MODEL'S: a handoff that names a generic `wave` decided
# the unit FIRST, so the campaign rule was unreachable while handoffs named a unit.
# A handoff's `wave` yields `campaign` when the lane says so; `enqueue`, a DECISION row of the survey and an owner
# question still outrank it.
$hc = Join-Path $Root 'nextunit-handoff'
New-Item -ItemType Directory -Force -Path $hc | Out-Null
& $fresh $hc
function Set-Handoff([string]$coord, [string]$name, [hashtable]$fields) {
    $h = [ordered]@{ schema_version = 1; unit = 'wave'; outcome = 'done'; summary = 'fixture' }
    foreach ($k in $fields.Keys) { $h[$k] = $fields[$k] }
    $p = Join-Path $coord "handoff-$name.json"
    Set-Content -Path $p -Encoding utf8 -Value ($h | ConvertTo-Json -Compress -Depth 5)
    return $p
}
Set-Content -Path (Join-Path $hc 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP"}', '{"unit":"wave"}'
$hw = Set-Handoff $hc 'wave' @{ next_unit = 'wave'; next_unit_reason = 'a wave should run the finishers' }
$h1 = Next-Unit $hc @('--handoff', $hw, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a handoff naming wave after a fix-lane wave, with a ready campaign note: campaign' "$($h1.unit) $($h1.campaign) $($h1.cluster)" 'campaign run CAMP'
Check 'the campaign choice keeps the handoff''s reason' ($h1.reason -match 'the handoff named wave: a wave should run the finishers') $true
Add-Content -Path (Join-Path $hc 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP"}'
$h2 = Next-Unit $hc @('--handoff', $hw, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a handoff naming wave after a campaign wave: the fix-lane wave' "$($h2.unit) $($h2.campaign)" 'wave between'
Check 'the fix-lane choice keeps the handoff''s reason' ($h2.reason -match 'a wave should run the finishers') $true
$hcm = Set-Handoff $hc 'campaign' @{ next_unit = 'campaign'; next_unit_reason = 'the campaign again' }
Check 'a handoff naming campaign right after a campaign wave: the fix-lane wave' ((Next-Unit $hc @('--handoff', $hcm, '--cluster', 'CAMP', '--work', $fxWork)) | ConvertFrom-Json).unit 'wave'
Add-Content -Path (Join-Path $hc 'units.jsonl') -Encoding utf8 -Value '{"unit":"wave"}'
$hl = Set-Handoff $hc 'enqueue' @{ next_unit = 'enqueue'; next_unit_reason = 'three branches are DONE'; branches_pending = @(@{ branch = 'w9a'; status = 'DONE' }) }
Check 'a handoff naming enqueue for agent work (a DONE branch, no lane survey) outranks the campaign' ((Next-Unit $hc @('--handoff', $hl, '--cluster', 'CAMP', '--work', $fxWork)) | ConvertFrom-Json).unit 'enqueue'
# A handoff naming enqueue with no agent work to do is declined, and the campaign rule decides
$hq = Set-Handoff $hc 'enqueue-wait' @{ next_unit = 'enqueue'; next_unit_reason = 'f7f-29 lands once #811 merges' }
$q1 = Next-Unit $hc @('--handoff', $hq, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a handoff naming enqueue to wait for a merge is declined: the campaign lane decides' "$($q1.unit) $($q1.campaign)" 'campaign run'
$hdc = Join-Path $Root 'nextunit-decide'
New-Item -ItemType Directory -Force -Path $hdc | Out-Null
Set-Survey $hdc @($decisionRow)
$hdw = Set-Handoff $hdc 'wave' @{ next_unit = 'wave'; next_unit_reason = 'more fixes' }
$d1 = Next-Unit $hdc @('--handoff', $hdw, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a DECISION row of the survey outranks the campaign and the handoff, named at its tip' "$($d1.unit) $($d1.decision_rows)" 'decide w7a@abc123'
$ho = Set-Handoff $hc 'owner' @{ outcome = 'owner-question'; next_unit = 'wave'; owner_question = @{ question = 'A or B?'; context = 'fixture' } }
Check 'an owner question outranks the campaign' ((Next-Unit $hc @('--handoff', $ho, '--cluster', 'CAMP', '--work', $fxWork)) | ConvertFrom-Json).unit 'owner-question'
Check 'without -Cluster a handoff''s wave is unchanged (byte for byte)' (Next-Unit $hc @('--handoff', $hw)) '{"unit": "wave", "reason": "named by the last handoff: a wave should run the finishers", "housekeeping": {}, "survey": "the landing lane has no survey: no DECISION row read, no housekeeping"}'

# 8d. MORE THAN ONE CAMPAIGN (-Cluster A,B): the ready clusters take campaign turns round-robin, least recently run first,
# still alternating with fix-lane waves; a landed cluster leaves the list and the others go on.
New-FxNote 'PB905' 'open' 'CAMP2' ''
$rr = Join-Path $Root 'nextunit-rr'
New-Item -ItemType Directory -Force -Path $rr | Out-Null
& $fresh $rr
Set-Content -Path (Join-Path $rr 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP"}', '{"unit":"wave"}'
$m1 = Next-Unit $rr @('--cluster', 'CAMP', '--cluster', 'CAMP2', '--work', $fxWork) | ConvertFrom-Json
Check 'two campaigns: the one that has not run goes next' "$($m1.unit) $($m1.cluster)" 'campaign CAMP2'
Add-Content -Path (Join-Path $rr 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP2"}'
Check 'two campaigns: a fix-lane wave between them' ((Next-Unit $rr @('--cluster', 'CAMP', '--cluster', 'CAMP2', '--work', $fxWork)) | ConvertFrom-Json).unit 'wave'
Add-Content -Path (Join-Path $rr 'units.jsonl') -Encoding utf8 -Value '{"unit":"wave"}'
$m3 = Next-Unit $rr @('--cluster', 'CAMP', '--cluster', 'CAMP2', '--work', $fxWork) | ConvertFrom-Json
Check 'two campaigns: then the least recently run one' "$($m3.unit) $($m3.cluster)" 'campaign CAMP'
$m4 = Next-Unit $rr @('--cluster', 'DONE', '--cluster', 'CAMP2', '--work', $fxWork) | ConvertFrom-Json
Check 'a landed cluster among two: reported landed, the other runs' "$($m4.campaigns.DONE) $($m4.unit) $($m4.cluster)" 'landed campaign CAMP2'

# 8e. STARVATION IS VISIBLE: units.jsonl records each choice's per-cluster state, so the choice reports a cluster that has
# had a ready note through more than one wave-type unit without a campaign wave of its own.
$sv = Join-Path $Root 'nextunit-starved'
New-Item -ItemType Directory -Force -Path $sv | Out-Null
& $fresh $sv
$t0 = (Get-Date).ToUniversalTime()
Set-Content -Path (Join-Path $sv 'units.jsonl') -Encoding utf8 -Value @(
    (@{ unit = 'campaign'; cluster = 'CAMP'; started_at = $t0.AddHours(-12).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
    (@{ unit = 'decide'; started_at = $t0.AddHours(-9).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
    (@{ unit = 'wave'; started_at = $t0.AddHours(-9).AddMinutes(2).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
    (@{ unit = 'enqueue'; started_at = $t0.AddHours(-6).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
    (@{ unit = 'wave'; started_at = $t0.AddHours(-5).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress))
$hs = Set-Handoff $sv 'starved' @{ next_unit = 'enqueue'; next_unit_reason = 'a train is ready'; branches_pending = @(@{ branch = 'w9a'; status = 'DONE' }) }
$s1 = Next-Unit $sv @('--handoff', $hs, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
$st1 = @($s1.starved | Where-Object { $_ })   # absent before the change: an empty list, never an error
Check 'a starved campaign is reported even when another unit is chosen' "$($s1.unit) $($st1.Count) $(if ($st1) { "$($st1[0].cluster) $($st1[0].waves)" })" 'enqueue 1 CAMP 2'
Check 'the starvation is measured from the first choice that saw it ready' $(if ($st1) { [Math]::Round([double]$st1[0].hours) }) 9
# (ConvertFrom-Json turns the ISO string into a DateTime)
Check 'the starvation names the last campaign wave' $(if ($st1) { ([datetime]$st1[0].last_campaign_at).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm') }) $t0.AddHours(-12).ToString('yyyy-MM-ddTHH:mm')
Set-Content -Path (Join-Path $sv 'units.jsonl') -Encoding utf8 -Value @(
    (@{ unit = 'campaign'; cluster = 'CAMP'; started_at = $t0.AddHours(-3).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
    (@{ unit = 'wave'; started_at = $t0.AddHours(-2).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress))
$s2 = Next-Unit $sv @('--handoff', $hs, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'a cluster that waited through one wave only is not starved' @($s2.starved | Where-Object { $_ }).Count 0
# a line written before the supervisor recorded the lane's state proves nothing: the walk stops there (never over-reports)
Set-Content -Path (Join-Path $sv 'units.jsonl') -Encoding utf8 -Value '{"unit":"wave"}', '{"unit":"wave"}', '{"unit":"wave"}'
Check 'unrecorded lines are not counted as waiting' @((Next-Unit $sv @('--handoff', $hs, '--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json).starved | Where-Object { $_ }).Count 0

# 8f. THE ENQUEUE UNIT IS FOR AGENT WORK; THE LANDING LANE LANDS (kb/Work PB3023). The supervisor's
# landing lane (land_lane.py) lands every branch WAITING TO LAND beside whatever unit runs, so finished branches alone
# start no enqueue unit while the lane has a current survey; review, a stopped landing or an ENQUEUED one to collect
# does, and so do finished branches while the lane has no survey (it is not ticking: the enqueue unit ticks it).
$lc = Join-Path $Root 'enqueueunit'
New-Item -ItemType Directory -Force -Path $lc | Out-Null
& $fresh $lc
$doneHandoff = Join-Path $lc 'handoff-done.json'
Set-Content -Path $doneHandoff -Encoding utf8 -Value '{"outcome": "done", "branches_pending": [{"branch": "w9a", "status": "DONE"}]}'
$namedDone = Join-Path $lc 'handoff-named-done.json'
Set-Content -Path $namedDone -Encoding utf8 -Value '{"outcome": "done", "next_unit": "enqueue", "next_unit_reason": "branches ready", "branches_pending": [{"branch": "w9a", "status": "DONE"}]}'
$landHandoff = Join-Path $lc 'handoff-land.json'
Set-Content -Path $landHandoff -Encoding utf8 -Value '{"outcome": "done", "next_unit": "enqueue", "next_unit_reason": "branches ready"}'
$l1 = (Next-Unit $lc @('--handoff', $doneHandoff)) | ConvertFrom-Json
Check 'finished branches and no lane survey: an enqueue unit, which ticks the lane' "$($l1.unit) $($l1.reason -match '^finished branches waiting: w9a; the landing lane has no survey')" 'enqueue True'
Check 'a handoff naming enqueue with no agent work to do starts none (kb/Work PB4180)' ((Next-Unit $lc @('--handoff', $landHandoff)) | ConvertFrom-Json).unit 'wave'
Check 'a handoff naming enqueue for a DONE branch while the lane has no survey starts one' ((Next-Unit $lc @('--handoff', $namedDone)) | ConvertFrom-Json).unit 'enqueue'
Check 'finished branches in the campaign lane, no lane survey: the enqueue runs first' ((Next-Unit $lc @('--handoff', $doneHandoff, '--cluster', 'CAMP', '--work', $fxWork)) | ConvertFrom-Json).unit 'enqueue'
$laneDir = Join-Path $lc 'land-lane'
New-Item -ItemType Directory -Force -Path (Join-Path $laneDir 'attempts') | Out-Null
function Set-LaneSurvey([object[]]$rows) { Set-Survey $lc $rows }
Set-LaneSurvey @(@{ name = 'w9a'; state = 'WAITING TO LAND'; tip = 'a1'; worktree = 'x' })
$l2 = (Next-Unit $lc @('--handoff', $doneHandoff)) | ConvertFrom-Json
Check 'finished branches with a current lane survey: no enqueue unit (the lane lands them)' "$($l2.unit) $($l2.reason)" 'wave nothing pending'
Set-LaneSurvey @(@{ name = 'w9a'; state = 'WAITING TO LAND'; tip = 'a1'; worktree = 'x' }, @{ name = 'w9b'; state = 'WAITING FOR REVIEW'; tip = 'b1'; worktree = 'y' })
$l3 = (Next-Unit $lc @('--handoff', $doneHandoff)) | ConvertFrom-Json
Check 'a branch WAITING FOR REVIEW while the review lane is not ticking: an enqueue unit, which ticks the lane once (kb/Work PB3608)' "$($l3.unit) $($l3.reason -match 'review lane is not ticking and branches wait for it: w9b')" 'enqueue True'
$reviewDir = Join-Path $lc 'review-lane'
New-Item -ItemType Directory -Force -Path $reviewDir | Out-Null
Set-Content -Path (Join-Path $reviewDir 'last-tick.json') -Encoding utf8 -Value (@{ at = (Get-Date).ToUniversalTime().ToString('o') } | ConvertTo-Json -Compress)
$l3b = (Next-Unit $lc @('--handoff', $doneHandoff)) | ConvertFrom-Json
Check 'a branch WAITING FOR REVIEW while the review lane ticks is the lane''s, not an enqueue unit''s' "$($l3b.unit) $($l3b.reason)" 'wave nothing pending'
Remove-Item -Recurse -Force $reviewDir
Set-LaneSurvey @()
Set-Content -Path (Join-Path $laneDir 'attempts/20261012T120000000000Z-w9c.json') -Encoding utf8 -Value (@{ id = '20261012T120000000000Z-w9c'; branch = 'w9c'; head = 'c1'; end_head = 'c2'; log = 'x.log'; rc = 5; verdict = 'MERGE NOT COMPLETED, BRANCH-CARRIED (before the queue) on c2'; collected = $false } | ConvertTo-Json -Compress)
$l4 = (Next-Unit $lc @()) | ConvertFrom-Json
Check 'a stopped landing not yet collected is agent work: an enqueue unit (its finisher)' "$($l4.unit) $($l4.reason -match 'stopped landings: w9c \(exit 5\)')" 'enqueue True'

$camp = @('-RepoDir', $fxRepo, '-WorkDir', $fxWork)
$r = Run-Orch 'campdry' 'good' (@('-DryRun', '-Cluster', 'CAMP') + $camp) $fresh
Check 'campaign dry run: the supervisor names the lane' ($r.out -match 'campaign lane: cluster CAMP, 2 open note\(s\), 1 ready') $true
Check 'campaign dry run: would run the campaign unit' ($r.out -match "would run unit 'campaign'") $true
Check 'campaign dry run: from the wave prompt, with --cluster' ($r.out -match 'units/wave\.md with --cluster CAMP') $true
$r = Run-Orch 'campdone' 'good' (@('-DryRun', '-Cluster', 'DONE') + $camp) $fresh
Check 'a landed cluster: the supervisor says the lane ends' ($r.out -match 'campaign DONE: every note is landed or retired; the campaign lane ends') $true
Check 'a landed cluster: the fix lane runs' ($r.out -match "would run unit 'wave'") $true
$r = Run-Orch 'campbad' 'good' (@('-DryRun', '-Cluster', 'NOSUCH') + $camp)
Check 'an unknown cluster refuses to start' "$($r.code) $($r.runs)" '2 0'
$r = Run-Orch 'campnolead' 'good' @('-DryRun', '-Unit', 'campaign')
Check '-Unit campaign without -Cluster refuses to start' $r.code 2
$r = Run-Orch 'camprun' 'good' (@('-Unit', 'campaign', '-Cluster', 'CAMP', '-MaxUnits', '1', '-FastFailSeconds', '0') + $camp)
$inv = Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw
Check 'the campaign unit''s plan_wave call carries --cluster' ($inv -match 'STOP-loop'' --cluster CAMP` plans the wave') $true
Check 'the campaign unit is recorded as such' $r.units[0].unit 'campaign'
Check 'the campaign unit runs on opus' ($inv -match '--model \| opus') $true
Check 'the campaign unit''s units.jsonl line names its cluster' $r.units[0].cluster 'CAMP'
# two campaign leads: each is validated and named at start, and the chosen one's lead reaches the prompt and units.jsonl
$r = Run-Orch 'camptwo' 'good' (@('-Cluster', 'CAMP,CAMP2', '-MaxUnits', '1', '-FastFailSeconds', '0') + $camp) {
    param($c) & $fresh $c; Set-Content -Path (Join-Path $c 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP"}', '{"unit":"wave"}' }
$inv = if ($r.runs) { Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw } else { '' }
Check 'two leads: the supervisor names both lanes' (($r.out -match 'campaign lane: cluster CAMP, 2 open') -and ($r.out -match 'campaign lane: cluster CAMP2, 1 open')) $true
Check 'two leads: the least recently run lead''s campaign runs' "$($r.units[-1].unit) $($r.units[-1].cluster)" 'campaign CAMP2'
Check 'two leads: its plan_wave call carries that lead' ($inv -match 'STOP-loop'' --cluster CAMP2` plans the wave') $true
Check 'the choice''s per-cluster state is recorded in units.jsonl' "$($r.units[-1].campaigns.CAMP) $($r.units[-1].campaigns.CAMP2)" 'ready ready'
$r = Run-Orch 'camponeleft' 'good' (@('-DryRun', '-Cluster', 'DONE,CAMP') + $camp) $fresh
Check 'two leads, one landed: its lane ends and the other goes on' (($r.out -match 'campaign DONE: every note is landed or retired; the campaign lane ends \(campaigns CAMP go on\)') -and ($r.out -match "would run unit 'campaign' .*\n.*with --cluster CAMP>")) $true
# a ready note that waited through more than one wave-type unit is announced by the supervisor
$r = Run-Orch 'campstarved' 'good' (@('-DryRun', '-Cluster', 'CAMP') + $camp) {
    param($c) & $fresh $c
    $t = (Get-Date).ToUniversalTime()
    Set-Content -Path (Join-Path $c 'units.jsonl') -Encoding utf8 -Value @(
        (@{ unit = 'campaign'; cluster = 'CAMP'; started_at = $t.AddHours(-10).ToString('o') } | ConvertTo-Json -Compress),
        (@{ unit = 'wave'; started_at = $t.AddHours(-9).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
        (@{ unit = 'enqueue'; started_at = $t.AddHours(-6).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress),
        (@{ unit = 'wave'; started_at = $t.AddHours(-5).ToString('o'); campaigns = @{ CAMP = 'ready' } } | ConvertTo-Json -Compress)) }
Check 'a starved campaign is announced' ($r.out -match 'campaign CAMP ready for 9\.\d h \(2 wave-type unit\(s\)\), last campaign wave at \d{4}-\d\d-\d\d \d\d:\d\d') $true
# 8f. THE CAMPAIGN-ONLY STEER (steer.ps1 -CampaignOnly): an owner priority freezes the fix lane. While
# <coord>/campaign-only.json exists no fix-lane wave runs between campaign waves, a campaign with no ready note idles, a
# loop with no campaign lane idles too, and a DECISION row, enqueue and an owner question still outrank it. A malformed steer
# fails loudly; ending it restores the alternation. The steer is written and ended through steer.ps1 itself.
$Steer = Join-Path $Here 'steer.ps1'
$co = Join-Path $Root 'nextunit-only'
New-Item -ItemType Directory -Force -Path $co | Out-Null
& $fresh $co
& pwsh -NoProfile -File $Steer -CampaignOnly 'the owner: suite 85 Stage 2 first' -CoordDir $co | Out-Null
Check 'steer.ps1 -CampaignOnly writes the steer with its reason' ((Get-Content (Join-Path $co 'campaign-only.json') -Raw | ConvertFrom-Json).reason) 'the owner: suite 85 Stage 2 first'
Set-Content -Path (Join-Path $co 'units.jsonl') -Encoding utf8 -Value '{"unit":"campaign","cluster":"CAMP"}'
$o1 = Next-Unit $co @('--cluster', 'CAMP', '--work', $fxWork) | ConvertFrom-Json
Check 'campaign only: after a campaign wave, the campaign again (no fix-lane wave)' "$($o1.unit) $($o1.campaign) $($o1.cluster)" 'campaign run CAMP'
$o2 = Next-Unit $co @('--cluster', 'HELD', '--work', $fxWork) | ConvertFrom-Json
Check 'campaign only: no ready note idles, naming the steer' "$($o2.unit) $($o2.campaign) $($o2.reason -match 'campaign only \(the owner: suite 85 Stage 2 first\)')" 'idle waiting True'
$o3 = Next-Unit $co @('--cluster', 'DONE', '--work', $fxWork) | ConvertFrom-Json
Check 'campaign only: a landed cluster idles (never the fix lane)' "$($o3.unit) $($o3.campaign)" 'idle landed'
$o4 = Next-Unit $co @() | ConvertFrom-Json
Check 'campaign only with no campaign lane: idle, saying how to end it' "$($o4.unit) $($o4.reason -match 'steer.ps1 -EndCampaignOnly')" 'idle True'
$cod = Join-Path $Root 'nextunit-only-decide'
New-Item -ItemType Directory -Force -Path $cod | Out-Null
Copy-Item (Join-Path $co 'campaign-only.json') $cod
Set-Survey $cod @($decisionRow)
Check 'campaign only: a DECISION row still outranks it' ((Next-Unit $cod @('--cluster', 'HELD', '--work', $fxWork)) | ConvertFrom-Json).unit 'decide'
$oq = Set-Handoff $co 'owner' @{ outcome = 'owner-question'; next_unit = 'wave'; owner_question = @{ question = 'A or B?'; context = 'fixture' } }
Check 'campaign only: an owner question still outranks it' ((Next-Unit $co @('--handoff', $oq, '--cluster', 'HELD', '--work', $fxWork)) | ConvertFrom-Json).unit 'owner-question'
Check 'steer.ps1 -Show names the campaign-only steer' ((& pwsh -NoProfile -File $Steer -Show -CoordDir $co) -join ' ' -match 'campaign only: \{') $true
$r = Run-Orch 'camponly' 'good' (@('-DryRun', '-Cluster', 'HELD') + $camp) { param($c) & $fresh $c
    & pwsh -NoProfile -File $Steer -CampaignOnly 'the owner: suite 85 Stage 2 first' -CoordDir $c | Out-Null }
Check 'campaign only, supervisor: no ready note idles and starts no unit' "$($r.out -match 'idle: .*campaign only \(the owner: suite 85 Stage 2 first\).*choosing again in 600 s') $($r.runs)" 'True 0'
# The last lead landed, an operator steer naming campaign pending: the rewrite to a fix-lane wave
# idles instead, and the lane's end says the fix lane stays frozen
$r = Run-Orch 'camponlylanded' 'good' (@('-DryRun', '-Cluster', 'DONE') + $camp) { param($c) & $fresh $c
    & pwsh -NoProfile -File $Steer -CampaignOnly 'the owner: suite 85 Stage 2 first' -CoordDir $c | Out-Null
    & pwsh -NoProfile -File $Steer -Unit campaign -Reason 'run the campaign' -CoordDir $c | Out-Null }
Check 'campaign only, last lead landed: the lane end says the fix lane stays frozen' ($r.out -match 'the campaign lane ends and the loop idles: the campaign-only steer keeps the fix lane frozen') $true
Check 'campaign only, a campaign steer with no lane: idle, never a fix-lane wave' "$($r.out -match 'idle: a campaign was named but no campaign lane runs, and the campaign-only steer froze the fix lane') $($r.out -match "would run unit 'wave'") $($r.runs)" 'True False 0'
Check 'stop.ps1 -Status says the fix lane is frozen' ((& pwsh -NoProfile -File (Join-Path $Here 'stop.ps1') -Status -RepoDir $FxRepo -CoordDir $co) -join ' ' -match 'campaign only: ON since \S+ \(the owner: suite 85 Stage 2 first\); the fix lane is frozen') $true
Set-Content -Path (Join-Path $co 'campaign-only.json') -Encoding utf8 -Value '[1]'
& python $NextUnit --coord $co 2>$null | Out-Null
Check 'a malformed campaign-only steer fails loudly' ($LASTEXITCODE -ne 0) $true
& pwsh -NoProfile -File $Steer -EndCampaignOnly -CoordDir $co | Out-Null
Check 'steer.ps1 -EndCampaignOnly removes it' (Test-Path (Join-Path $co 'campaign-only.json')) $false
Check 'ended: after a campaign wave, the fix-lane wave again' ((Next-Unit $co @('--cluster', 'CAMP', '--work', $fxWork)) | ConvertFrom-Json).unit 'wave'

$r = Run-Orch 'wavedefault' 'good' @('-Unit', 'wave', '-MaxUnits', '1', '-FastFailSeconds', '0')
$inv = Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw
Check 'the fix lane''s wave prompt is unchanged (no --cluster, no placeholder)' (($inv -match 'STOP-loop''` plans the wave') -and ($inv -notmatch '--cluster') -and ($inv -notmatch 'CLUSTER_ARG')) $true

# 9. open-watchers.ps1: one tab per agent whose meta.json exists, titled and coloured by model
$wf = Join-Path $Root 'session/subagents/workflows/wf_test-1'
New-Item -ItemType Directory -Force -Path $wf | Out-Null
'{}' | Set-Content (Join-Path $wf 'agent-a1.jsonl'); '{"description":"impl-X-PB1407","model":"sonnet"}' | Set-Content (Join-Path $wf 'agent-a1.meta.json')
'{}' | Set-Content (Join-Path $wf 'agent-a2.jsonl'); '{"description":"impl-Z2-PB988","model":"opus"}' | Set-Content (Join-Path $wf 'agent-a2.meta.json')
'{}' | Set-Content (Join-Path $wf 'agent-a3.jsonl')     # no meta.json yet: waits for the next scan
$env:FAKE_WT_MARK = Join-Path $Root 'wt.txt'
$Watchers = Join-Path $Here 'open-watchers.ps1'
& pwsh -NoProfile -File $Watchers -SessionDir (Join-Path $Root 'session') -WtExe (Join-Path $Here 'testdata/fake-wt.ps1') -Once | Out-Null
$tabs = @(Get-Content $env:FAKE_WT_MARK)
Check 'watchers: one tab per agent with a meta.json' $tabs.Count 2
Check 'watchers: sonnet tab' ($tabs[0] -match '^-w \| cobol-agents \| new-tab \| --title \| X PB1407 \| --tabColor \| #1E66F5 \| pwsh .*watch-agent\.ps1 \| .*agent-a1\.jsonl$') $true
Check 'watchers: opus tab' ($tabs[1] -match '--title \| Z2 PB988 \| --tabColor \| #FE640B') $true
& python (Join-Path $Here 'watch_agent.py') (Join-Path $wf 'agent-a1.jsonl') --once | Out-Null
Check 'watchers: the renderer reads a transcript' $LASTEXITCODE 0

# THE DECIDE UNIT AND THE HOUSEKEEPING, through the supervisor (no landing driver, so nothing rewrites the planted
# survey): a DECISION row starts a decide unit on sonnet whose units.jsonl line names the rows it was given; a LANDED
# row makes the housekeeping run, and one that cannot run (this scratch checkout has no prune_worktrees.py) is said
# and the unit still starts.
$landedRow = @{ name = 'w7b'; state = 'LANDED'; tip = 'def456'; worktree = 'wt' }
$r = Run-Orch 'decideunit' 'good' @('-MaxUnits', '1', '-FastFailSeconds', '0', '-LandLaneSeconds', '0') { param($c) Set-Survey $c @($decisionRow, $landedRow) }
Check 'a DECISION row starts the decide unit, its rows recorded' "$($r.units[0].unit) $($r.units[0].decision_rows)" 'decide w7a@abc123'
Check 'the decide unit runs on sonnet' ((Get-Content (Join-Path $r.coord 'fake-invocations.txt') -Raw) -match '--model \| sonnet') $true
Check 'a housekeeping that cannot run is said, and the unit still starts' ($r.out -match 'housekeeping failed \(the loop continues') $true
$r = Run-Orch 'decidedry' 'good' @('-DryRun', '-LandLaneSeconds', '0') { param($c) Set-Survey $c @($landedRow) }
Check 'a dry run says the housekeeping it would run' ($r.out -match 'DRY RUN: would run the housekeeping \{"landed":1,"shelved":0,"abandon":\[\]\}') $true
$r = Run-Orch 'decideheld' 'good' @('-DryRun', '-LandLaneSeconds', '0') {
    param($c) Set-Survey $c @($decisionRow)
    Set-Content -Path (Join-Path $c 'units.jsonl') -Encoding utf8 -Value '{"unit":"decide","handoff_outcome":"done","decision_rows":["w7a@abc123"]}' }
Check 'a row a done decide unit answered and that is still DECISION is said as held, and no decide unit runs' "$($r.out -match 'still DECISION, held for the operator: w7a@abc123') $($r.out -match "would run unit 'decide'")" 'True False'

Complete-OrchTest 'campaign'
