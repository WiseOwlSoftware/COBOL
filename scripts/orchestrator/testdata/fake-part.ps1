# A part of the orchestrate.ps1 self-test that leaves landing_driver.py processes behind, for test_orchestrate_harness.ps1, which
# runs it and reads what it prints and how it ends. It plants three stand-ins, each started detached by detached.spawn_detached
# as `ensure` starts a driver, with the command line of a driver, `landing_driver.py --coord <case directory> <verb> --repo
# <checkout>`: a driver under this part's root on a case directory named bigstart, the shape of the leftovers the host's process
# list recorded (one `drive` per run of the startup part's big-start case, on `--coord <temp>/orch-test-<id>/bigstart`; the end
# check ends it and fails the part), a short-lived `ensure` under the root (the end check waits for it and says nothing), and a
# driver on a directory of the caller's root, which stands for another part's or the host's own driver (the end check leaves it
# running). Then it ends through Complete-OrchTest, as every part does. It is not a self-test (it is not named test_*): the
# runner never runs it alone.
param([Parameter(Mandatory)][string]$Park)
$ErrorActionPreference = 'Stop'
$Here = Split-Path $PSScriptRoot -Parent
. (Join-Path $Here 'testdata/orchestrate_test_lib.ps1')

# The stand-ins' script sleeps: a few seconds for an `ensure`, minutes for a driver (a hang guard, never a verdict).
$StandIn = Join-Path $Root 'stand-in/landing_driver.py'
New-Item -ItemType Directory -Force -Path (Split-Path $StandIn) | Out-Null
Set-Content -Path $StandIn -Encoding ascii -Value "import sys, time`ntime.sleep(3 if 'ensure' in sys.argv else 300)"
$Launch = "import sys, pathlib; sys.path.insert(0, sys.argv[1]); from detached import spawn_detached; print(spawn_detached([sys.executable, sys.argv[2], '--coord', sys.argv[3], sys.argv[4], '--repo', sys.argv[5]], pathlib.Path(sys.argv[6])))"

function Start-StandIn([string]$verb, [string]$coord) {
    $out = & python -c $Launch (Split-Path $Here -Parent) $StandIn $coord $verb $Root (Join-Path $Park 'stand-ins.log') 2>&1
    if ($LASTEXITCODE -ne 0) { throw "a stand-in did not start: $out" }
    return [int]("$out".Trim())
}

New-Item -ItemType Directory -Force -Path $Park | Out-Null
$leftover = Join-Path $Root 'bigstart'
$passing = Join-Path $Root 'ensure-case'
$bystander = Join-Path $Park 'bystander-case'
"planted leftover pid=$(Start-StandIn 'drive' $leftover) coord=$leftover"
"planted ensure pid=$(Start-StandIn 'ensure' $passing) coord=$passing"
"planted bystander pid=$(Start-StandIn 'drive' $bystander) coord=$bystander"

Complete-OrchTest 'fake'
