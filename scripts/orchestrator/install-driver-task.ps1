#Requires -Version 7.0

<#
.SYNOPSIS
Register (or remove) the scheduled task through which the host, not a session, keeps the landing driver running. Run by
the OWNER, once, from an elevated PowerShell. It registers nothing unless run, and -WhatIf prints the task.

.DESCRIPTION
DESIGN-landing-pipeline.md section 9.3: `landing_driver.py ensure` is the one way the driver starts, and this task is
the caller that needs no session. Its action runs `ensure` from the MAIN checkout (account.main_checkout, so a run from
a worktree still names the checkout the lanes run from) under pythonw.exe, which opens no window. It runs at startup, at
logon and every 5 minutes. `ensure` is idempotent under the driver's OS lock, so each run finds the driver or starts it.

The task's settings:
  - no execution time limit: the driver stays in the task's job (Task Scheduler refuses breakaway), so ending the task
    ends the driver, and the task must never be ended for running long;
  - a new instance runs beside any that still runs (Parallel): the driver the task starts stays in the task's job, and
    an instance that has not ended, whether it waits on that driver or on an `ensure` that hangs, must never keep the
    next start from running; `ensure` is idempotent under the driver's OS lock, so a parallel instance finds the driver
    and ends;
  - a start missed while the host was off runs when it is next available;
  - no idle, battery or network condition.

-LogonType chooses how the task runs as the user who registers it:
  Interactive (the default)
      Runs only while that user is logged on. No credential is stored. A boot trigger cannot start an interactive
      task, so after a restart nobody logs on to, nothing runs until the next logon.
  S4U
      Runs whether or not the user is logged on, and no password is stored. The task has none of the user's stored
      secrets (DPAPI, Credential Manager: the tokens of gh and of the git credential manager), so until a logon each
      lane observes and says why (`gh auth status` fails), and no lane acts.
  Password
      Runs whether or not the user is logged on, with every secret. Task Scheduler stores the user's password, asked
      for once here. A changed password stops the task until this script is run again. The password reaches
      Register-ScheduledTask as text, the one form it takes, and the script drops it as that call returns. Where
      PowerShell module logging is on for the ScheduledTasks module (event 4103 of the PowerShell operational log), that
      log records the call's parameters, the password among them: register with module logging off, or clear that log.
      Script block logging and transcription record the script and what it prints, which hold no password.

Registering needs an elevated PowerShell: only an administrator may create a task with a boot trigger. -Remove
unregisters the task. -WhatIf prints the task's definition (the XML Task Scheduler is given) and registers or removes
nothing. Running it again replaces the task with the same definition. A registration or removal that fails stops the
script with Task Scheduler's error, and it says the task is registered (or removed) only once it has read the task back
(or found it gone).

Nothing else registers, changes or removes the task: no lane, hook, `ensure` or test does. While it is not registered,
the lanes' health line and `landing_driver.py status` print the one line to run, elevated, from the repository root
(landing_driver.INSTALL_COMMAND):
  pwsh -NoProfile -File scripts\orchestrator\install-driver-task.ps1 -LogonType Password
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Interactive', 'S4U', 'Password')]
    [string]$LogonType = 'Interactive',
    [switch]$Remove
)
$ErrorActionPreference = 'Stop'

#: How often the task runs `ensure` (an ISO 8601 duration, Task Scheduler's form).
$Every = 'PT5M'
#: Task Scheduler's name of each logon type.
$Principal = @{ Interactive = 'InteractiveToken'; S4U = 'S4U'; Password = 'Password' }

function Test-Elevated {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return ([Security.Principal.WindowsPrincipal]::new($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-DriverFacts([string]$Python) {
    # The main checkout (account.main_checkout: THE rule; gate_slot.git_common_dir is the one reader of the git common
    # dir) and the task's name (landing_driver.TASK, the name the health line and `landing_driver.py status` ask about).
    $orchestrator = $PSScriptRoot
    $here = Split-Path (Split-Path $orchestrator -Parent) -Parent
    $facts = @(& $Python -c 'import pathlib, sys; sys.path[:0] = [sys.argv[1]]; import account, landing_driver; print(account.main_checkout(pathlib.Path(sys.argv[2]))); print(landing_driver.TASK)' $orchestrator $here)
    if ($LASTEXITCODE -ne 0 -or $facts.Count -ne 2) { throw "reading the main checkout and the task's name failed (exit $LASTEXITCODE): $facts" }
    return @{ Main = ([string]$facts[0]).Trim(); Task = ([string]$facts[1]).Trim() }
}

function New-DriverTaskXml([string]$Pythonw, [string]$Main, [string]$User, [string]$Logon, [string]$Start) {
    $e = { param($s) [Security.SecurityElement]::Escape($s) }
    $driver = Join-Path $Main 'scripts\orchestrator\landing_driver.py'
    return @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>Keeps the WiseOwl COBOL landing driver running: landing_driver.py ensure (DESIGN-landing-pipeline.md section 9.3). Registered by scripts/orchestrator/install-driver-task.ps1.</Description>
    <URI>$(& $e "$TaskPath$TaskName")</URI>
  </RegistrationInfo>
  <Triggers>
    <BootTrigger>
      <Enabled>true</Enabled>
    </BootTrigger>
    <LogonTrigger>
      <Enabled>true</Enabled>
      <UserId>$(& $e $User)</UserId>
    </LogonTrigger>
    <TimeTrigger>
      <Repetition>
        <Interval>$Every</Interval>
        <StopAtDurationEnd>false</StopAtDurationEnd>
      </Repetition>
      <StartBoundary>$Start</StartBoundary>
      <Enabled>true</Enabled>
    </TimeTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$(& $e $User)</UserId>
      <LogonType>$Logon</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>Parallel</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>true</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT0S</ExecutionTimeLimit>
    <Priority>7</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>$(& $e $Pythonw)</Command>
      <Arguments>$(& $e "`"$driver`" ensure")</Arguments>
      <WorkingDirectory>$(& $e $Main)</WorkingDirectory>
    </Exec>
  </Actions>
</Task>
"@
}

# Register-ScheduledTask, Unregister-ScheduledTask and Get-ScheduledTask are CDXML functions of the ScheduledTasks
# module: this script's $ErrorActionPreference does not reach a module's function, so a failure they report would pass
# as success. Each call here states -ErrorAction Stop, and the task is read back before the script says it is done.
function Register-DriverTask([hashtable]$Register) {
    Register-ScheduledTask @Register -ErrorAction Stop | Out-Null
    return Get-ScheduledTask -TaskName $Register.TaskName -TaskPath $Register.TaskPath -ErrorAction Stop
}

function Unregister-DriverTask([string]$Name, [string]$Path) {
    Unregister-ScheduledTask -TaskName $Name -TaskPath $Path -Confirm:$false -ErrorAction Stop
    if (Get-ScheduledTask -TaskName $Name -TaskPath $Path -ErrorAction SilentlyContinue) {
        throw "the scheduled task $Path$Name is still registered after Unregister-ScheduledTask"
    }
}

# Dot-sourced (its self-test), the script defines its functions and does nothing else.
if ($MyInvocation.InvocationName -eq '.') { return }

$python = (Get-Command python -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$facts = Get-DriverFacts $python
$TaskPath = $facts.Task.Substring(0, $facts.Task.LastIndexOf('\') + 1)
$TaskName = $facts.Task.Substring($facts.Task.LastIndexOf('\') + 1)

if ($Remove) {
    if ($WhatIfPreference) { Write-Output "WHAT IF: would remove the scheduled task $TaskPath$TaskName" }
    if ($PSCmdlet.ShouldProcess("$TaskPath$TaskName", 'unregister the scheduled task')) {
        if (-not (Test-Elevated)) { throw 'run this from an elevated PowerShell: the task was registered by an administrator' }
        if (Get-ScheduledTask -TaskName $TaskName -TaskPath $TaskPath -ErrorAction SilentlyContinue) {
            Unregister-DriverTask $TaskName $TaskPath
            Write-Output "removed the scheduled task $TaskPath$TaskName"
        }
        else { Write-Output "nothing to remove: no scheduled task $TaskPath$TaskName" }
    }
    return
}

$pythonw = Join-Path (Split-Path $python -Parent) 'pythonw.exe'
if (-not (Test-Path -LiteralPath $pythonw)) { throw "no pythonw.exe beside ${python}: the task's action runs the windowless interpreter" }
$main = $facts.Main
$user = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$xml = New-DriverTaskXml $pythonw $main $user $Principal[$LogonType] ((Get-Date).ToString("yyyy-MM-dd'T'HH:mm:00"))

if ($WhatIfPreference) {
    Write-Output "WHAT IF: would register the scheduled task $TaskPath$TaskName as $user, logon type $LogonType, with this definition:"
    Write-Output $xml
}
if ($PSCmdlet.ShouldProcess("$TaskPath$TaskName", "register the scheduled task as $user (logon type $LogonType)")) {
    if (-not (Test-Elevated)) { throw 'run this from an elevated PowerShell: only an administrator may create a task with a boot trigger' }
    $register = @{ Xml = $xml; TaskName = $TaskName; TaskPath = $TaskPath; Force = $true }
    if ($LogonType -eq 'Password') {
        $credential = Get-Credential -UserName $user -Message "The password Task Scheduler stores to run $TaskName while $user is logged off"
        $register.User = $credential.UserName
        $register.Password = $credential.GetNetworkCredential().Password
    }
    try { $task = Register-DriverTask $register }
    finally {
        # The password's text lives for that one call (help: what PowerShell's logging can record).
        $register.Remove('Password')
        Remove-Variable -Name credential -ErrorAction SilentlyContinue
    }
    Write-Output "registered the scheduled task $($task.TaskPath)$($task.TaskName) as $user (logon type $LogonType): it runs landing_driver.py ensure from $main at startup, at logon and every 5 minutes"
    Write-Output "check it: python $(Join-Path $main 'scripts\orchestrator\landing_driver.py') status"
}
