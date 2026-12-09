# THE LOOP LOCK'S HOLDER (kb/Work PB6564): orchestrate.lock is {"pid", "started_at", "host"}, written by Take-Lock after the
# supervisor started. The lock is held only while the process with that id is the one that wrote it. A live process id is
# not enough: Windows hands an exited supervisor's id to the next process, and on 2026-11-30 a bash started three hours
# after the lock held PID 34788, so the restart refused to start behind a supervisor that no longer existed. The holder
# started no later than the lock's started_at; a process that started after it is a reused id, and the lock is stale.
# coord.py loop_state applies the same rule for the Python readers (session probe, enqueue).

# Slack for a start time read coarsely: Linux derives it from the boot time in whole seconds.
$script:StartSlackSeconds = 2

function Test-LoopLockHeld {
    <# True when the lock object $Held names a live process that can be its writer. #>
    param([Parameter(Mandatory)] $Held)
    if (-not $Held -or -not $Held.pid) { return $false }
    $p = Get-Process -Id ([int]$Held.pid) -ErrorAction SilentlyContinue
    if (-not $p) { return $false }
    # ConvertFrom-Json (PowerShell 7) already turns Take-Lock's ISO text into a DateTime; printing that back to text and
    # parsing it in the current culture drops the offset and reads 2026-12-01 as 12 January under en-GB (kb/Work PB6564
    # review R1-1). A DateTime or DateTimeOffset is taken as it is; a string is parsed in the invariant culture only.
    $since = [DateTimeOffset]::MinValue
    $raw = $Held.started_at
    $parsed = $false
    if ($raw -is [DateTimeOffset]) { $since = $raw; $parsed = $true }
    elseif ($raw -is [DateTime]) { $since = [DateTimeOffset]$raw; $parsed = $true }
    elseif ($raw -is [string]) {
        $parsed = [DateTimeOffset]::TryParse($raw, [Globalization.CultureInfo]::InvariantCulture,
            [Globalization.DateTimeStyles]::RoundtripKind, [ref]$since)
    }
    if (-not $parsed) {
        # Take-Lock always writes an ISO time; a lock without one cannot disprove its live PID, so it stays held and
        # the refusal names the lock (the caller prints it).
        return $true
    }
    $started = $null
    try { $started = $p.StartTime } catch { return $true }   # a process whose start time is not ours to read
    if ($null -eq $started) { return $true }
    return ([DateTimeOffset]$started) -le $since.AddSeconds($script:StartSlackSeconds)
}

Export-ModuleMember -Function Test-LoopLockHeld
