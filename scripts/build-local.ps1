# build-local.ps1 - the whole test population, locally, to reproduce a red merge group (not a step of landing): build the solution, run the three test projects CI runs (Unit,
# Characterization, Conformance), and the two checks CI's merge queue does not run (the document audits and the work
# register). CI's merge group is the full check.
#
# Usage:  pwsh scripts/build-local.ps1 [-Priority BelowNormal|Idle] [-NoConformance]
param(
    [ValidateSet('Normal', 'BelowNormal', 'Idle')][string]$Priority = 'Normal',
    [switch]$NoConformance
)
$ErrorActionPreference = 'Continue'
if ($Priority -ne 'Normal') {
    [System.Diagnostics.Process]::GetCurrentProcess().PriorityClass = [System.Diagnostics.ProcessPriorityClass]::$Priority
}
Set-Location (Split-Path -Parent $PSScriptRoot)
. (Join-Path $PSScriptRoot 'python-resolve.ps1')

$steps = [System.Collections.Generic.List[object]]::new()
function Invoke-Step([string]$Name, [scriptblock]$Body) {
    Write-Host "--- $Name"
    & $Body
    $steps.Add([pscustomobject]@{ Name = $Name; Ok = ($LASTEXITCODE -eq 0) })
}

Invoke-Step 'build' { dotnet build WiseOwl.Cobol.sln --nologo -v quiet }
if ($steps[-1].Ok) {
    Invoke-Step 'unit tests' { & $PY scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Unit --no-build --nologo }
    Invoke-Step 'characterization tests' { & $PY scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Characterization --no-build --nologo }
    if (-not $NoConformance) {
        Invoke-Step 'conformance tests' { & $PY scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --nologo }
    }
}
Invoke-Step 'doc audits' { & $PY scripts/doc_audits.py --check }
Invoke-Step 'iso rule chains' { & $PY scripts/spec/iso_rule_chains.py --check }
Invoke-Step 'work register' { & $PY scripts/spec/work.py check }

$red = @($steps | Where-Object { -not $_.Ok } | ForEach-Object Name)
if ($red.Count -eq 0) {
    Write-Host "=== BUILD-LOCAL: GREEN — $(($steps | ForEach-Object Name) -join ', ') ==="
    exit 0
}
Write-Host "=== BUILD-LOCAL: RED — $($red -join ', ') ==="
exit 1
