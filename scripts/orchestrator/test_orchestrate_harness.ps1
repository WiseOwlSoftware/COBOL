#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — it reads Win32_Process by command line and ends the detached processes it plants
# Self-test for the harness of the orchestrate.ps1 self-tests (testdata/orchestrate_test_lib.ps1), driven by no supervisor.
# Proves: a supervisor under test is configured in ONE place (Get-OrchArgs, Invoke-OrchEnv) and no part starts one another way;
# every part ends through Complete-OrchTest; and that end ends a landing driver left running under the part's root and fails
# the part for it, whatever started it, and leaves every other process alone.
# One of the parallel parts of the orchestrate.ps1 self-test (testdata/orchestrate_test_lib.ps1 is their harness).
# Run: pwsh -NoProfile -File scripts/orchestrator/test_orchestrate_harness.ps1, or every
# self-test at once: python scripts/self_tests.py
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

function Get-ArgValues([string[]]$list, [string]$name) { for ($i = 0; $i -lt $list.Count - 1; $i++) { if ($list[$i] -eq $name) { $list[$i + 1] } } }

# 1. THE SUPERVISOR'S ARGUMENTS: no real landing driver unless the case asks for one, the scratch repository, no failure
# backoff, each unless the case names it; and the environment a launch inherits.
$coord = Join-Path $Root 'argcase'
$a = @(Get-OrchArgs $coord $null)
Check 'the supervisor under test is orchestrate.ps1 run by pwsh -NoProfile -File' ($a[0..2] -join ' ') "-NoProfile -File $Orch"
Check 'by default it asks for no landing driver (-LandLaneSeconds 0)' ((Get-ArgValues $a '-LandLaneSeconds') -join ',') '0'
Check 'by default it reads the scratch repository' ((Get-ArgValues $a '-RepoDir') -join ',') $FxRepo
Check 'by default it has no failure backoff' ((Get-ArgValues $a '-BackoffBaseSeconds') -join ',') '0'
Check 'it runs in the case directory it is given' ((Get-ArgValues $a '-CoordDir') -join ',') $coord
$a = @(Get-OrchArgs $coord @('-LandLaneSeconds', '1', '-BackoffBaseSeconds', '600', '-RepoDir', 'elsewhere', '-Unit', 'wave'))
Check 'a case that names -LandLaneSeconds gets exactly that: it asks for a driver' ((Get-ArgValues $a '-LandLaneSeconds') -join ',') '1'
Check 'a case that names -BackoffBaseSeconds gets exactly that' ((Get-ArgValues $a '-BackoffBaseSeconds') -join ',') '600'
Check 'a case that names -RepoDir gets exactly that' ((Get-ArgValues $a '-RepoDir') -join ',') 'elsewhere'
Check 'what a case passes beyond the defaults reaches the supervisor' ($a[-2..-1] -join ' ') '-Unit wave'
$first = Invoke-OrchEnv { ($env:PATH -split [IO.Path]::PathSeparator)[0] }
Check 'a launch finds a gh that fails at once first on PATH' $first $NoGh
Check 'and the caller''s own PATH is put back' ($env:PATH.StartsWith($NoGh)) $false

# 2. WHAT EVERY PART DOES: it takes its supervisor's command line from Get-OrchArgs, and it ends through Complete-OrchTest.
# This part is left out of the first reading: its own text names the pattern.
$parts = @(Get-ChildItem $Here -Filter 'test_orchestrate_*.ps1')
$me = Split-Path $PSCommandPath -Leaf
Check 'the parts are found, this one among them' ($parts.Name -contains $me) $true
$own = @($parts | Where-Object { $_.Name -ne $me -and (Get-Content $_.FullName -Raw) -match '(-File[''",\s]+|&\s*)\$Orch\b' } | ForEach-Object Name)
Check 'no part starts the supervisor with a command line of its own' ($own -join ',') ''
$open = @($parts | Where-Object {
    $name = $_.BaseName -replace '^test_orchestrate_', ''
    (Get-Content $_.FullName -Raw).TrimEnd() -notmatch "Complete-OrchTest '$([regex]::Escape($name))'$" } | ForEach-Object Name)
Check 'every part ends with Complete-OrchTest, which holds the end check' ($open -join ',') ''

# 3. THE END CHECK ITSELF, replaying the leftovers the host's process list recorded: a `landing_driver.py ... drive` on the case
# directory bigstart of a self-test run's root. testdata/fake-part.ps1 is a part that plants such a driver under its root, a
# short-lived `ensure` under it and a driver on a directory of this part's root, then ends as every part does. Its end must
# fail it for the first, with a line naming the case directory and the pid, and leave the ensure (waited for) and the other
# driver (not its own) unnamed.
function Find-StandIn([int]$id, [string]$where) {
    if (-not (Get-OrchLive $id)) { return $false }
    $p = Get-CimInstance Win32_Process -Filter "ProcessId=$id"
    return [bool]($p -and $p.CommandLine.Contains('landing_driver.py') -and $p.CommandLine.Contains($where))
}
$park = Join-Path $Root 'park'
New-Item -ItemType Directory -Force -Path $park | Out-Null
$planted = @{}
try {
    $run = @(& pwsh -NoProfile -File (Join-Path $Here 'testdata/fake-part.ps1') -Park $park 2>&1)
    $code = $LASTEXITCODE
    $text = $run -join "`n"
    foreach ($line in $run) { if ("$line" -match '^planted (\w+) pid=(\d+) coord=(.+)$') { $planted[$Matches[1]] = [pscustomobject]@{ id = [int]$Matches[2]; coord = $Matches[3].Trim() } } }
    Check 'the fake part planted its three stand-ins' (($planted.Keys | Sort-Object) -join ',') 'bystander,ensure,leftover'
    if ($planted.Count -eq 3) {
        Check 'a part that leaves a landing driver on its bigstart case directory, as the host recorded at 21:35Z, is RED' $code 1
        Check 'its failure line names the bigstart case directory and the pid, and says the harness ended it' ($text -match
            ("FAIL: a landing_driver\.py process was still running when the part ended: pid $($planted.leftover.id), case directory $([regex]::Escape($planted.leftover.coord)) \(the harness ended it\)")) $true
        Check 'it fails once, for that one driver' ($text -match 'orchestrate self-test \(fake\): 0/1 checks OK') $true
        Check 'the driver is gone' (Find-StandIn $planted.leftover.id $planted.leftover.coord) $false
        Check 'a call still starting a driver (ensure) is waited for, not named' ($text -match "pid $($planted.ensure.id)\b") $false
        Check 'a driver on a directory outside the part''s root is not named' ($text -match "pid $($planted.bystander.id)\b") $false
        Check 'and it still runs: only this part''s own driver is ended' (Find-StandIn $planted.bystander.id $planted.bystander.coord) $true
    }
} finally {
    foreach ($s in $planted.Values) {
        $live = Get-OrchLive $s.id
        if ($live -and (Find-StandIn $s.id $s.coord)) { Stop-Process -InputObject $live -Force -ErrorAction SilentlyContinue; [void]$live.WaitForExit(10000) }
    }
}

Complete-OrchTest 'harness'
