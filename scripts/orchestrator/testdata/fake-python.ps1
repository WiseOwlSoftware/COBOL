# A `python` for the orchestrate.ps1 self-tests (orchestrate.ps1 -Python): every call goes to the real python, except
#  - the FIRST `checkpoint.py write` in a coordination directory, which first sleeps FAKE_PYTHON_CHECKPOINT_SECONDS
#    (default 40): the worktree probe on a loaded host (kb/Work PB2590, 2026-10-10: minutes with six gates running). A
#    supervisor whose event loop waits on that write cannot read the unit or tick its startup watchdog until it returns.
#  - every `landing_driver.py ... ensure`, which only appends its argument list to `fake-python-driver-calls.txt` in the
#    coordination directory (the supervisor's call is what a case measures; a real driver would run the lanes against a
#    scratch repository: kb/Work PB3639, PB6580); with FAKE_PYTHON_STOP_AFTER_CALLS=N the Nth call creates the loop's STOP
#    file, so a case can prove that no call starts once STOP exists.
#  - with FAKE_PYTHON_STDERR=<script file name>, that script's calls, which write one line to stderr first (kb/Work PB4046).
$ErrorActionPreference = 'Stop'
if ($args.Count -ge 2 -and ([string]$args[0]).EndsWith('checkpoint.py') -and $args[1] -eq 'write') {
    $mark = Join-Path $env:COBOL_COORD_DIR 'fake-python-slow-checkpoint'
    if (-not (Test-Path $mark)) {
        Set-Content -Path $mark -Value (Get-Date -Format o)
        Start-Sleep -Seconds ([int]($env:FAKE_PYTHON_CHECKPOINT_SECONDS ?? '40'))
    }
}
if ($args.Count -ge 1 -and ([string]$args[0]).EndsWith('landing_driver.py') -and $args -contains 'ensure') {
    $log = Join-Path $env:COBOL_COORD_DIR 'fake-python-driver-calls.txt'
    Add-Content -Path $log -Value ($args -join ' ')
    if ($env:FAKE_PYTHON_STOP_AFTER_CALLS -and @(Get-Content $log).Count -ge [int]$env:FAKE_PYTHON_STOP_AFTER_CALLS) {
        Set-Content -Path (Join-Path $env:COBOL_COORD_DIR 'STOP') -Value 'fake-python.ps1'
    }
    exit 0
}
# FAKE_PYTHON_STDERR=<script file name>: that script's call first writes one line to stderr, then runs as it is, so a
# case can prove the supervisor says a tool's stderr and still parses its answer (kb/Work PB4046)
if ($env:FAKE_PYTHON_STDERR -and $args.Count -ge 1 -and ([string]$args[0]).EndsWith($env:FAKE_PYTHON_STDERR)) {
    Write-Error "fake-python: a warning on stderr from $($env:FAKE_PYTHON_STDERR)" -ErrorAction Continue
}
& python @args
exit $LASTEXITCODE
