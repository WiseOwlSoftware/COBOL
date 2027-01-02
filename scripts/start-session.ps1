<#
.SYNOPSIS
  Start a fresh ATTENDED Claude Code session in this repository with the restart prompt.
.DESCRIPTION
  A session cannot start its own successor: something outside it must launch the new one. This is that launcher, and it is the
  ONLY one: the Startup entry and a context-full restart both run it.
    pwsh -NoProfile -File scripts/start-session.ps1
  The session is named COBOL (`-n COBOL`). The prompt names no state of its own: the memory index's START HERE note is the
  single source, so the same script serves a boot start and a context-full restart. All state is on disk (git, kb/Work,
  the memory notes and the account's resume file), so no context is lost; agents of the previous session died with it and
  left worktrees and WIP commits behind.

  Context-full procedure (the attended session does this BEFORE asking the owner to run this script; there is no automatic
  trigger, a model cannot restart itself):
    1. save: the account's resume file and the memory note marked START HERE, WIP commits pushed on the worktree branches;
    2. tell the owner to run this script in a new terminal.

  The ACCOUNT is a parameter: -ConfigDir names the Claude config dir of the account to start (default:
  the one CLAUDE_CONFIG_DIR selects, resolved by scripts/orchestrator/account.py, the one resolver). The session is started
  with exactly that account: CLAUDE_CONFIG_DIR set to the dir for a named account, UNSET for the default one.
    pwsh -NoProfile -File scripts/start-session.ps1 -ConfigDir C:\Users\brent\.claude-config-claude

  Rules this file keeps (each was an owner report):
  - `-n COBOL`, never `--resume COBOL`: --resume takes a SESSION ID, and any other value opens the interactive session picker and
    blocks forever (owner).
  - `--dangerously-skip-permissions` IS intentional on this path (owner decision), so a boot start never waits on a
    permission prompt. It bypasses every permission check for the whole session; the gates that remain are structural: work
    happens on branches in worktrees, every landing is a pull request through GitHub's merge queue (`gh pr create`, then
    `gh pr merge <n> --auto`), main takes only queued pull requests (the ruleset binds administrators, ci-gate required on
    the merge group), and the PreToolUse hook (scripts/hooks/forbidden_commands.py) still runs. `skipDangerousModePermissionPrompt`
    is already true in the user settings, so the flag raises no confirmation screen.
  - Do not put this file in the Windows Startup folder: Windows launches every file there by its file association, so a .ps1 there
    opens in Notepad. The Startup entry is a .cmd that calls this script.
#>
[CmdletBinding()]
param(
    # The Claude Code executable (a test seam; the default is the user-level install).
    [string]$ClaudeExe = (Join-Path $env:USERPROFILE '.local\bin\claude.exe'),
    # The Claude account's config dir (default: account.py's resolution of CLAUDE_CONFIG_DIR).
    [string]$ConfigDir = '',
    # Print what would run and start nothing.
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$Repo = Split-Path $PSScriptRoot -Parent
$acctArgs = @((Join-Path $PSScriptRoot 'orchestrator/account.py'), '--json') + $(if ($ConfigDir) { @('--config-dir', $ConfigDir) } else { @() })
$acctOut = & python @acctArgs 2>&1
if ($LASTEXITCODE -ne 0) { throw "start-session: $($acctOut -join ' ')" }
$Account = ($acctOut -join "`n") | ConvertFrom-Json
$Prompt = @'
RESTART (owner-authorized auto-start; also used when the previous session's context filled). The previous session saved its state to disk and wound down running work. Do this, in order: (1) run the session-start skill; (2) read the memory index MEMORY.md and the note it marks START HERE, and follow that note's first steps; trust `python scripts/session_probe.py` and `python scripts/spec/work.py next` over any remembered state; (3) do NOT dispatch a fleet or spend quota until you have read the note's quota instructions: the weekly allowance in force is stated there; (4) say in one short line what you found and what you are doing first, then continue autonomously. Agents of the previous session died with it; their worktrees and WIP commits survive on disk.
'@
if ($DryRun) {
    Write-Host "would run in ${Repo} as account $($Account.name) (CLAUDE_CONFIG_DIR $(if ($Account.child_config_dir) { "= $($Account.child_config_dir)" } else { 'unset' })): $ClaudeExe -n COBOL --dangerously-skip-permissions <prompt of $($Prompt.Length) characters>"
    return
}
Set-Location $Repo
if ($Account.child_config_dir) { $env:CLAUDE_CONFIG_DIR = $Account.child_config_dir } else { Remove-Item Env:CLAUDE_CONFIG_DIR -ErrorAction SilentlyContinue }
Write-Host "starting the attended session as account $($Account.name) (config dir $($Account.config_dir))"
& $ClaudeExe -n COBOL --dangerously-skip-permissions $Prompt
