# The shared harness of the orchestrate.ps1 self-tests (scripts/orchestrator/test_orchestrate_*.ps1), dot-sourced by
# each part with `$Here` set to scripts/orchestrator. The cases are split into parts so the
# self-test runner (scripts/self_tests.py) runs them in parallel: one file would take 3-6 minutes, longer than every other
# self-test together. It is not a self-test itself (it is not named test_*), so the runner never runs it alone.
# Each part ends with `Complete-OrchTest '<part>'`, which prints its count and exits 0 only when every check passed, and
# fails the part for any landing driver still running on a coordination directory under the part's root (Stop-OrchDrivers).
$Orch = Join-Path $Here 'orchestrate.ps1'
# A part that builds a scratch repository runs git through the one door to git (DESIGN-pipeline.md 5.7), its command
# line run by the one interpreter the scripts run ($PY).
. (Join-Path $Here '../python-resolve.ps1')
$GitDoor = Join-Path $Here '../pipeline/git.py'
$Fake = Join-Path $Here 'testdata/fake-claude.ps1'
$Root = Join-Path ([IO.Path]::GetTempPath()) "orch-test-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
$Tele = Join-Path $Root 'telemetry'
New-Item -ItemType Directory -Force -Path $Tele | Out-Null
# The repository the supervisor under test reads (-RepoDir): a scratch directory that is not a git tree
# (clean, nothing unpushed, no worktrees, as the campaign part's), so no case's timing or unit choice depends on this
# machine's real repository. Its 30-odd worktrees made every checkpoint probe take minutes on a loaded host, and the
# startup watchdog's case went red. A case that needs a git history (the ledger stamp) builds its own scratch repository
# and passes it as -RepoDir (test_orchestrate_ledger.ps1).
$FxRepo = Join-Path $Root 'repo'
New-Item -ItemType Directory -Force -Path $FxRepo | Out-Null
$FakePython = Join-Path $Here 'testdata/fake-python.ps1'
# THE SELF-TESTS NEVER REACH GITHUB: a `gh` that fails at once comes first on every supervisor run's PATH,
# as on CI, whose step has no token. On a developer's host the real, authenticated gh made the lane tick's GitHub reads
# (queue_facts) take 1-3 s, and that delay alone let the adoption win a race that CI's fast-failing gh lost: the self-test
# passed locally and failed in CI. A case that needs GitHub's answers passes its own fake (-GhExe for adopt_main.py).
$NoGh = Join-Path $Root 'no-gh'
New-Item -ItemType Directory -Force -Path $NoGh | Out-Null
Set-Content -Path (Join-Path $NoGh 'gh.cmd') -Encoding ascii -Value '@echo gh: the orchestrate self-tests never reach GitHub (kb/Work PB4046) 1>&2& exit /b 1'
# NO SUPERVISOR UNDER TEST READS A REAL ACCOUNT'S LIVE METER. budget.py takes the account's reading from
# `<config dir>/rate-limits.json`, which the status line of the developer's own sessions writes, and the default config
# dir is `~/.claude`. So with the developer's account over its daily allowance and that reading fresh, budget.py answers
# hold-day and EVERY case's supervisor waits for tomorrow: the self-tests hang, and pass again whenever the reading is
# stale or under the allowance. So the WHOLE test process, from the moment a part
# loads this library, runs in a fixture HOME that holds no reading, and the developer's own account selection
# (CLAUDE_CONFIG_DIR) is dropped: every supervisor a case starts inherits that, through Run-Orch or by its own launch (the
# lane and startup parts start theirs themselves, and a per-launch isolation would miss both). A
# case that needs another HOME or an account selection sets it itself (the account part), and its checks can still fail.
# git reads its global configuration from HOME, so the developer's is named explicitly unless the runner already gave one.
$script:RealHome = $env:USERPROFILE
$FxHome = Join-Path $Root 'home'
New-Item -ItemType Directory -Force -Path (Join-Path $FxHome '.claude') | Out-Null
if (-not $env:GIT_CONFIG_GLOBAL) { $env:GIT_CONFIG_GLOBAL = Join-Path $script:RealHome '.gitconfig' }
$env:USERPROFILE = $FxHome
Remove-Item Env:CLAUDE_CONFIG_DIR -ErrorAction SilentlyContinue
$script:fails = @()
$script:checked = 0
# A failed check quotes the lines of the newest run's output that say WHY (the adopt part's restart
# scenario failed in CI twice with only "got 'False', want 'True'", and adopt_main's own reason, on its `adopt main:`
# line, was dropped with the rest of the output). A part names those lines with `$script:Evidence`, a regex.
$script:Evidence = ''
$script:lastRun = $null

function Check([string]$name, $got, $want) {
    $script:checked++
    if ("$got" -ne "$want") {
        $why = if ($script:Evidence -and $script:lastRun) {
            @($script:lastRun.out -split "`n" | Where-Object { $_ -match $script:Evidence } | ForEach-Object { $_.Trim() }) -join ' | '
        } else { '' }
        $script:fails += "${name}: got '$got', want '$want'" + $(if ($why) { " [run '$($script:lastRun.case)': $why]" } else { '' })
    }
}

# THE ONE PLACE A SUPERVISOR UNDER TEST IS CONFIGURED. A part starts orchestrate.ps1 with the arguments of Get-OrchArgs, inside
# Invoke-OrchEnv: Run-Orch is the launch that waits for the supervisor, and a case that must bound a hang (the startup part's
# big-start case) starts its own process with the same two. A rule kept in one caller is missed by every other launch, and
# test_orchestrate_harness.ps1 holds that no part builds a supervisor command line of its own.
# Each argument is passed unless the case names it itself:
#  -LandLaneSeconds 0: no real landing driver. With the real python the supervisor's lane step runs `landing_driver.py
#    ensure`, which starts a detached `drive` that no supervisor owns and that runs until something ends it; its lane tick
#    fetches the case checkout's shared remote-tracking ref, so on a loaded host it lands in a LATER case that shares the
#    checkout and moves the ref that case reads. A case that asks for a driver names -LandLaneSeconds and ends the driver.
#  -RepoDir the scratch repository above, -BackoffBaseSeconds 0 (no failure backoff), -IdleCloseSeconds 1.
function Get-OrchArgs([string]$coord, [string[]]$extra) {
    $defaults = [ordered]@{ '-ClaudeExe' = $Fake; '-CoordDir' = $coord; '-TelemetryDir' = $Tele; '-RepoDir' = $FxRepo
        '-BackoffBaseSeconds' = '0'; '-IdleCloseSeconds' = '1'; '-LandLaneSeconds' = '0' }
    $list = @('-NoProfile', '-File', $Orch)
    foreach ($name in $defaults.Keys) { if ($extra -notcontains $name) { $list += @($name, [string]$defaults[$name]) } }
    if ($extra) { $list += $extra }
    return $list
}

# What a supervisor under test inherits from its launch: a `gh` that fails at once comes first on PATH ($NoGh above). The
# fixture HOME and the dropped account selection are the whole test process's, set when this library loads.
function Invoke-OrchEnv([scriptblock]$launch) {
    $saved = $env:PATH
    $env:PATH = "$NoGh$([IO.Path]::PathSeparator)$saved"
    try { & $launch } finally { $env:PATH = $saved }
}

function Run-Orch([string]$case, [string]$mode, [string[]]$extra, [scriptblock]$before) {
    $coord = Join-Path $Root $case
    New-Item -ItemType Directory -Force -Path $coord | Out-Null
    $mark = Join-Path $coord 'fake-invocations.txt'
    if ($before) { & $before $coord }
    $env:FAKE_CLAUDE_MODE = $mode
    $env:FAKE_CLAUDE_MARK = $mark
    $orchArgs = Get-OrchArgs $coord $extra
    $out = Invoke-OrchEnv { & pwsh @orchArgs 2>&1 }
    $code = $LASTEXITCODE
    $runs = if (Test-Path $mark) { @(Get-Content $mark).Count } else { 0 }
    $units = if (Test-Path (Join-Path $coord 'units.jsonl')) { @(Get-Content (Join-Path $coord 'units.jsonl') | ForEach-Object { $_ | ConvertFrom-Json }) } else { @() }
    $script:lastRun = [pscustomobject]@{ case = $case; code = $code; out = ($out -join "`n"); runs = $runs; units = $units; coord = $coord }
    return $script:lastRun
}

# A register note for a case's scratch checkout (kb/Work/<id>.md) that the landing lane's tick can read: the tick surveys
# the CHECKOUT's own kb/Work (prune_worktrees.live_survey), and a file named like a note without
# frontmatter stops work.load, so the tick of every unit in that checkout would fail.
function Note([string]$id, [string]$what) { "---`nid: $id`nstatus: open`n---`n`n$what" }

# THE END CHECK. A landing driver is a detached process that no supervisor owns and that runs until something ends it, so a
# part that starts one leaves it running after the part, holding the scratch directory open. Get-OrchDrivers lists every
# process running `landing_driver.py` on a `--coord` under this part's root: a path component named like $Root, in whatever
# spelling the path comes (the runner hands every part an aliased temp directory). Stop-OrchDrivers waits for the calls
# that are still starting a driver (`ensure`, a fake python's included) to end, then ends each process left, by pid after
# reading its command line again, and returns one line per process naming its pid and its case directory. Complete-OrchTest,
# which every part ends through, fails the part for each line. A case that asks for a real driver ends it with
# Stop-OrchDrivers before the part ends and checks the lines it returns. No process outside the part's root is ended, the
# host's live driver included.
# Whether a process runs is read from its handle, never from a listing: after Stop-Process, Win32_Process can still name the
# process while its exit completes on a busy host, and Wait-Process, which looks the process up by id, can find none to wait for.
function Get-OrchLive([int]$id) {
    $p = Get-Process -Id $id -ErrorAction SilentlyContinue
    if ($p) { try { if (-not $p.HasExited) { return $p } } catch { return $p } }
}

function Get-OrchDrivers {
    $leaf = Split-Path $Root -Leaf
    foreach ($p in @(Get-CimInstance Win32_Process -Filter "CommandLine LIKE '%landing_driver.py%'")) {
        if ($p.CommandLine -match '--coord\s+(?:"([^"]+)"|(\S+))') {
            $coord = if ($Matches[1]) { $Matches[1] } else { $Matches[2] }
            if (($coord -split '[\\/]') -contains $leaf -and (Get-OrchLive $p.ProcessId)) {
                [pscustomobject]@{ Pid = [int]$p.ProcessId; Coord = $coord; Command = $p.CommandLine
                    Verb = $(if ($p.CommandLine -match '\sdrive(\s|$)') { 'drive' } else { 'other' }) }
            }
        }
    }
}

function Stop-OrchDrivers {
    # A hang guard, never a speed bound: a call that outlives it is a process left behind like any other.
    $until = [datetime]::UtcNow.AddSeconds(600)
    $left = @(Get-OrchDrivers)
    while (@($left | Where-Object { $_.Verb -ne 'drive' }).Count -and [datetime]::UtcNow -lt $until) { Start-Sleep -Milliseconds 500; $left = @(Get-OrchDrivers) }
    foreach ($d in $left) {
        $proc = Get-OrchLive $d.Pid
        $now = Get-CimInstance Win32_Process -Filter "ProcessId=$($d.Pid)"
        if (-not $proc -or -not $now -or $now.CommandLine -ne $d.Command) { continue }   # it has ended, or its pid belongs to another process
        Stop-Process -InputObject $proc -Force -ErrorAction SilentlyContinue
        $ended = $proc.WaitForExit(10000)
        $proc.Dispose()
        "pid $($d.Pid), case directory $($d.Coord) ($(if ($ended) { 'the harness ended it' } else { 'still running: the harness could not end it' }))"
    }
}

function Complete-OrchTest([string]$part) {
    $left = @(Stop-OrchDrivers | ForEach-Object { "a landing_driver.py process was still running when the part ended: $_" })
    $script:checked += [Math]::Max(1, $left.Count)
    $script:fails += $left
    Remove-Item $Root -Recurse -Force -ErrorAction SilentlyContinue
    foreach ($f in $script:fails) { Write-Host "FAIL: $f" }
    Write-Host "orchestrate self-test ($part): $($script:checked - $script:fails.Count)/$($script:checked) checks OK"
    exit $(if ($script:fails.Count) { 1 } else { 0 })
}
