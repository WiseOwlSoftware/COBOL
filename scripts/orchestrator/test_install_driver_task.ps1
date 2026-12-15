#Requires -Version 7.0
# SELF-TEST-PLATFORM: windows — the subject defines a Windows Task Scheduler task (Register-ScheduledTask, pythonw.exe)
# Self-test for install-driver-task.ps1, by -WhatIf: the task it prints is the task it would register (the triggers,
# the settings, the principal of each logon type, the action), and every cmdlet and program that could register, change,
# start, stop or remove a task, or ask for a password, is shadowed here by a tripwire, so nothing is registered, started
# or removed on this host. Then its registration and removal, dot-sourced as from a prompt, against planted ScheduledTasks
# functions that fail as the real ones do there (a module's function reads the session's $ErrorActionPreference): a failure stops
# them and nothing reads as registered or removed.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$repo = Split-Path (Split-Path $here -Parent) -Parent
$installer = Join-Path $here 'install-driver-task.ps1'
$checks = 0; $failed = @()
function Check([string]$name, [bool]$ok) { $script:checks++; if (-not $ok) { $script:failed += $name } }

# The tripwires: a function takes precedence over a cmdlet or a program of its name, in the installer's scope too.
$script:tripped = @()
function Register-ScheduledTask { $script:tripped += 'Register-ScheduledTask'; throw 'tripwire: Register-ScheduledTask' }
function Unregister-ScheduledTask { $script:tripped += 'Unregister-ScheduledTask'; throw 'tripwire: Unregister-ScheduledTask' }
function Set-ScheduledTask { $script:tripped += 'Set-ScheduledTask'; throw 'tripwire: Set-ScheduledTask' }
function Start-ScheduledTask { $script:tripped += 'Start-ScheduledTask'; throw 'tripwire: Start-ScheduledTask' }
function Stop-ScheduledTask { $script:tripped += 'Stop-ScheduledTask'; throw 'tripwire: Stop-ScheduledTask' }
function Enable-ScheduledTask { $script:tripped += 'Enable-ScheduledTask'; throw 'tripwire: Enable-ScheduledTask' }
function Disable-ScheduledTask { $script:tripped += 'Disable-ScheduledTask'; throw 'tripwire: Disable-ScheduledTask' }
function schtasks { $script:tripped += 'schtasks'; throw 'tripwire: schtasks' }
function Get-Credential { $script:tripped += 'Get-Credential'; throw 'tripwire: Get-Credential' }

function Read-Task([object[]]$out) {
    # The definition -WhatIf prints, parsed: the text from the XML declaration to the end of the task element.
    $text = ($out | ForEach-Object { "$_" }) -join "`n"
    $from = $text.IndexOf('<?xml'); $to = $text.IndexOf('</Task>')
    if ($from -lt 0 -or $to -lt $from) { return $null }
    return [xml]$text.Substring($from, $to + '</Task>'.Length - $from)
}

$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
. (Join-Path $repo 'scripts/python-resolve.ps1')   # $PY, which runs the one door to git (DESIGN-pipeline.md 5.7)
$common = (& $PY (Join-Path $repo 'scripts/pipeline/git.py') -C $repo rev-parse --path-format=absolute --git-common-dir).Trim()
$main = [IO.Path]::GetFullPath((Split-Path $common -Parent)).TrimEnd('\')
$driver = Join-Path $main 'scripts\orchestrator\landing_driver.py'

$out = & $installer -WhatIf 6>&1
$t = Read-Task $out
Check 'the default -WhatIf prints the task it would register, as this user, logon type Interactive' (
    $null -ne $t -and ($out -join "`n") -match ([regex]::Escape("WHAT IF: would register the scheduled task \WiseOwl\COBOL landing driver as $user, logon type Interactive")))
if ($null -ne $t) {
    $task = $t.Task
    Check 'three triggers: at startup, at logon (this user), and every 5 minutes with no end' (
        @($task.Triggers.ChildNodes).Count -eq 3 -and $task.Triggers.BootTrigger.Enabled -eq 'true' -and
        $task.Triggers.LogonTrigger.UserId -eq $user -and $task.Triggers.TimeTrigger.Repetition.Interval -eq 'PT5M' -and
        $null -eq $task.Triggers.TimeTrigger.Repetition.Duration -and $task.Triggers.TimeTrigger.Repetition.StopAtDurationEnd -eq 'false' -and
        $task.Triggers.TimeTrigger.StartBoundary -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:00$')
    $s = $task.Settings
    Check 'no execution time limit (the driver stays in the task''s job)' ($s.ExecutionTimeLimit -eq 'PT0S')
    Check 'a new instance runs beside any that still runs (an instance that has not ended never blocks the next)' ($s.MultipleInstancesPolicy -eq 'Parallel')
    Check 'a missed start runs when the host is next available' ($s.StartWhenAvailable -eq 'true')
    Check 'no idle, battery or network condition' (
        $s.RunOnlyIfIdle -eq 'false' -and $s.IdleSettings.StopOnIdleEnd -eq 'false' -and $s.DisallowStartIfOnBatteries -eq 'false' -and
        $s.StopIfGoingOnBatteries -eq 'false' -and $s.RunOnlyIfNetworkAvailable -eq 'false' -and $s.Enabled -eq 'true')
    $p = $task.Principals.Principal
    Check 'the principal: this user, interactive token, least privilege' ($p.UserId -eq $user -and $p.LogonType -eq 'InteractiveToken' -and $p.RunLevel -eq 'LeastPrivilege')
    $x = @($task.Actions.Exec)
    Check 'one action: pythonw.exe runs the MAIN checkout''s landing_driver.py ensure, in that checkout' (
        $x.Count -eq 1 -and (Split-Path $x[0].Command -Leaf) -eq 'pythonw.exe' -and (Test-Path -LiteralPath $x[0].Command) -and
        $x[0].Arguments -eq "`"$driver`" ensure" -and [IO.Path]::GetFullPath($x[0].WorkingDirectory).TrimEnd('\') -eq $main)
}

foreach ($kind in @(@('S4U', 'S4U'), @('Password', 'Password'))) {
    $o = & $installer -LogonType $kind[0] -WhatIf 6>&1
    $k = Read-Task $o
    Check "-LogonType $($kind[0]) prints the principal's logon type $($kind[1]) and asks for nothing" (
        $null -ne $k -and $k.Task.Principals.Principal.LogonType -eq $kind[1] -and ($o -join "`n") -match "logon type $($kind[0]),")
}

$o = & $installer -Remove -WhatIf 6>&1
Check '-Remove -WhatIf names the task it would remove and prints no definition' (
    ($o -join "`n") -match ([regex]::Escape('WHAT IF: would remove the scheduled task \WiseOwl\COBOL landing driver')) -and $null -eq (Read-Task $o))

$refused = $false
try { & $installer -LogonType Batch -WhatIf 6>&1 | Out-Null } catch { $refused = $true }
Check 'a logon type it does not offer is refused' $refused

$help = Get-Help $installer -Full | Out-String
Check 'the help states each logon choice''s consequence' (
    $help -match 'Interactive \(the default\)' -and $help -match 'No credential is stored' -and $help -match 'S4U' -and
    $help -match 'no password is stored' -and $help -match "none of the user's stored" -and $help -match 'stores the user''s password' -and
    $help -match 'A changed password stops the task' -and $help -match 'elevated PowerShell')

Check "no tripwire fired: nothing was registered, changed, started, stopped or removed, and no password asked for ($($script:tripped -join ', '))" ($script:tripped.Count -eq 0)

# A FAILURE STOPS THE REGISTRATION AND THE REMOVAL. Run from a prompt (`& install-driver-task.ps1`), the installer's
# $ErrorActionPreference = 'Stop' is its own scope's and the session's stays Continue (under `pwsh -File` the script's is
# the session's). The ScheduledTasks functions are a module's (CDXML), and a module's function reads the session's
# preference, so an error they write passes on unless the call states -ErrorAction Stop. CONTROL: the real
# Get-ScheduledTask, asked about a task that does not exist (it reads and changes nothing), passes its error on there.
# Then the real module is unloaded and kept from loading again, and planted functions of a module of their own fail the
# same way, record their calls and touch no task; the installer is dot-sourced into that scope.
Remove-Item -Path Function:\Register-ScheduledTask, Function:\Unregister-ScheduledTask   # this script's tripwires
$global:ErrorActionPreference = 'Continue'
try {
    & {
        $ErrorActionPreference = 'Stop'   # the installer's own scope, as from a prompt
        $passed = $false
        try { $null = Get-ScheduledTask -TaskName 'no such task' -TaskPath '\WiseOwl\NoSuchPath\' 2>$null; $passed = $true } catch { }
        Check 'CONTROL: run as from a prompt, the real Get-ScheduledTask''s error passes on through the script''s $ErrorActionPreference = Stop' $passed
        Import-Module Microsoft.PowerShell.Management, Microsoft.PowerShell.Utility
        Remove-Module ScheduledTasks
        $PSModuleAutoLoadingPreference = 'None'   # a call below resolves to a planted function or to nothing
        New-Module -Name 'PlantedScheduledTasks' -ScriptBlock {
            $script:calls = [Collections.Generic.List[string]]::new(); $script:fail = ''; $script:present = $false
            function Set-PlantedTasks([string]$Fail, [bool]$Present) { $script:fail = $Fail; $script:present = $Present; $script:calls.Clear() }
            function Get-PlantedCalls { return ($script:calls -join ' ') }
            function Register-ScheduledTask {
                [CmdletBinding()] param($Xml, $TaskName, $TaskPath, $User, $Password, [switch]$Force)
                $script:calls.Add('register')
                if ($script:fail -eq 'register') { Write-Error 'planted: Access is denied.'; return }
                $script:present = $script:fail -ne 'not kept'
            }
            function Unregister-ScheduledTask {
                [CmdletBinding(SupportsShouldProcess)] param($TaskName, $TaskPath)
                $script:calls.Add('unregister')
                if ($script:fail -eq 'unregister') { Write-Error 'planted: Access is denied.'; return }
                $script:present = $script:fail -eq 'not removed'
            }
            function Get-ScheduledTask {
                [CmdletBinding()] param($TaskName, $TaskPath)
                $script:calls.Add('get')
                if ($script:present) { return [pscustomobject]@{ TaskName = $TaskName; TaskPath = $TaskPath } }
                Write-Error "No MSFT_ScheduledTask objects found with property 'TaskName' equal to '$TaskName'."
            }
            Export-ModuleMember -Function *
        } | Import-Module -Force
        $real = @('Register-ScheduledTask', 'Unregister-ScheduledTask', 'Get-ScheduledTask') |
            Where-Object { (Get-Command $_ -ErrorAction SilentlyContinue).ModuleName -ne 'PlantedScheduledTasks' }
        Check "the planted functions are the ones a call resolves to (else nothing below runs): $real" (-not $real)
        if ($real) { return }
        Set-PlantedTasks 'register' $true
        $passed = $false
        try { Register-ScheduledTask -Xml 'x' -TaskName 'n' -TaskPath '\' 2>$null; $passed = $true } catch { }
        Check 'CONTROL: a planted function''s error passes on there too' $passed
        . $installer
        $register = @{ Xml = 'x'; TaskName = 'COBOL landing driver'; TaskPath = '\WiseOwl\'; Force = $true }
        foreach ($arm in @(
                @('register', $true, 'a registration that fails, beside the task an earlier run registered'),
                @('not kept', $false, 'a registration that reports no error, with no task registered after it'))) {
            Set-PlantedTasks $arm[0] $arm[1]
            $said = $null
            try { $said = Register-DriverTask $register 2>$null } catch { $said = "threw: $_" }
            Check "$($arm[2]): it stops, and nothing reads as registered ($said; $(Get-PlantedCalls))" ("$said" -like 'threw: *')
        }
        Set-PlantedTasks '' $false
        $t = Register-DriverTask $register
        Check "a registration that succeeds is read back ($(Get-PlantedCalls))" ($t.TaskName -eq 'COBOL landing driver' -and (Get-PlantedCalls) -eq 'register get')
        foreach ($arm in @(@('unregister', 'a removal that fails'), @('not removed', 'a removal that reports no error, with the task still registered'))) {
            Set-PlantedTasks $arm[0] $true
            $said = 'returned'
            try { Unregister-DriverTask 'COBOL landing driver' '\WiseOwl\' 2>$null } catch { $said = "threw: $_" }
            Check "$($arm[1]): it stops, and nothing reads as removed ($said; $(Get-PlantedCalls))" ($said -like 'threw: *')
        }
        Set-PlantedTasks '' $true
        Unregister-DriverTask 'COBOL landing driver' '\WiseOwl\'
        Check "a removal that succeeds is checked gone ($(Get-PlantedCalls))" ((Get-PlantedCalls) -eq 'unregister get')
        Remove-Module PlantedScheduledTasks
    }
} finally { $global:ErrorActionPreference = 'Stop' }

foreach ($f in $failed) { Write-Host "FAIL: $f" }
Write-Host "install-driver-task self-test: $($checks - $failed.Count)/$checks checks $(if ($failed.Count) { 'RED' } else { 'OK' })"
exit ($(if ($failed.Count) { 1 } else { 0 }))
