## One landing driver for every account lane, started by the host, that needs no session (PB7116)

Work reached main only while something drove its lane. When the host restarted itself for a Windows update with
nobody logged on, no lane of either account ran for 7 h 23 min. Account 1's lanes were ticked by a shell loop that
a session started by hand, and the loop exited once its list of branches had landed. The driver ran only for the
supervisor that held the loop's lock, and it ended with that supervisor. DESIGN-landing-pipeline.md section 9.3
holds the seven decisions that close this, each built against a recorded incident replayed as a self-test that
fails on the code before it.

**One driver, every lane.** The driver's cycle runs each account lane in turn, and each step is a process of that
lane's own account:
- the account table's row that `owner.mine` reads as the lane, with that row's `CLAUDE_CONFIG_DIR`;
- a step record and the run record that name the lane;
- a wait between steps measured within one lane.

A lane acts unless one of three things holds:
- a stop addresses it (the loop's STOP addresses the supervisor's lane only);
- its account's quota is above the line;
- the driver cannot act as that account: no config directory, `gh auth status` fails, or the remote does not
  answer.

No mode depends on a supervisor. The supervisor's settings are recorded for its own lane while it holds the loop.

**The restart replay.** Train `20261212T074209Z-b1` and the operator's two conflict finishers that the restart
killed are replayed. `ensure`, with no session in its environment, starts a driver whose first cycle acts for both
lanes. On the base, the driver read "no supervisor runs the loop", observed, and served one lane.

**The caller that ends.** `detached.py`'s self-test proves each case on Windows:
- a session host's job that kills on close: the driver breaks away;
- a console: Ctrl+Break does not reach the driver;
- Task Scheduler's job, which refuses breakaway: the driver stays in it, and the launcher now logs that;
- a pythonw caller, whose children had no console: `console_interpreter` starts the driver under python.exe.

**It follows main.** While no supervisor holds the loop, the driver adopts a stable main itself. When the move
changes a module it has loaded, it hands its lock to exactly one successor running the adopted code. Two adoptions
never run at once: `adopt_main.adopt` holds an OS lock.

**The health line knows a lane nobody drives.** Each lane prints the driver as that lane sees it. A driver that is
not running, or a lane that observes for any cause but a stop, is ⛔ while any subject of the lane is not terminal.
On the live coordination directory, the operator lane printed a plain "driver STOPPED (no run record)" while 34
subjects waited. It now stops the line.

**The host starts it.** `install-driver-task.ps1` is the owner's to run. Its task runs `ensure` at startup, at
logon and every 5 minutes, and `-WhatIf` prints the XML. The help states what each logon type means with nobody
logged on:
- Interactive stores nothing, and nothing runs before a logon.
- S4U runs without the user's secrets, so each lane observes until a logon.
- Password stores the password.

Nothing but a person running the installer registers, changes or removes the task: the driver only asks
(`schtasks /Query`). While the task is not registered, the health line and `landing_driver.py status` print the one
line to run, elevated, from the repository root:

`pwsh -NoProfile -File scripts\orchestrator\install-driver-task.ps1 -LogonType Password`

A sibling, left: seven of the repository's PowerShell scripts put their `<#` help block on the line after
`#Requires`, and PowerShell then reads no help for them at all.
