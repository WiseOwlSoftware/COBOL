## One landing driver for every account lane, started by the host, that needs no session (PB7116)

Work reached main only while something drove its lane. When the host restarted itself for a Windows update with
nobody logged on, no lane of either account ran for 7 h 23 min. Account 1's lanes were ticked by a shell loop that
a session started by hand, and the loop exited once its list of branches had landed. The driver ran only for the
supervisor that held the loop's lock, and it ended with that supervisor. DESIGN-landing-pipeline.md section 9.4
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
- Task Scheduler's job, which refuses breakaway: the driver stays in it, and the launcher logs that;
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

**The review's fourteen findings, fixed at their roots.** A design review of the branch found fourteen faults; each
was verified in the code first, and each fix has a case that fails on a copy with that fix undone.
- A bounded wait that did not bound: `subprocess.run(timeout=)` kills the child alone and then reads its pipes with
  no limit on Windows, where git's `git-remote-https` holds them. `detached.run_bounded` kills the whole tree at the
  deadline and reads the pipes for a bounded time, and every child the driver waits on uses it.
- The loop's fleet stop outlived the supervisor that wrote it. It now records its writer and ends with it, while a
  stop a person wrote stands until a person clears it.
- The lane a stop addresses came from the last `configure`. The supervisor's lock now records its lane as it takes
  the loop, and keeps it as `orchestrate.last.json` after it ends.
- A registration that failed read as registered: the ScheduledTasks functions do not see a script's error
  preference when it runs from a prompt. Each call now states `-ErrorAction Stop`, and the task is read back.
- A successor judged its predecessor by a pid the system can hand on, and a fresh driver gave up after one try at a
  lock an `ensure` probe held for an instant. Both now wait for the lock.
- An unread start commit read as current; an older driver held the lock unnamed; `ensure`'s log line lay under the
  driver's first line; pythonw's missing stderr swallowed every error; the launcher took any error for a refused
  breakaway; the password lingered; the drift sweep was case-sensitive and missed two routes; three replays missed
  their real trigger. Each is fixed, and the replays now launch for real.

A step now runs in the host's environment, never in the session's that started the driver: `CLAUDECODE` and the
session's `CLAUDE_CODE_*` names are dropped, and the host's own `CLAUDE_CODE_*` settings are put back.

**Merged with the observing train lane.** The branch carries pb7081-observe-train, whose section 9.3 is the tick lock's
wait, so the driver's section is 9.4. The two meet in four places:
- the health line keeps one driver rule per lane, and a train an OBSERVE hold holds is one of the lane's subjects;
- the observing tick holds the open train for any cause the lane observes (a stop addressed to it, HALT, its quota
  line, an account the driver cannot act as);
- the tests of the refusal and bounce finishers ask the driver for one lane's paths, and plant the loop's fleet stop
  as its live supervisor writes it (a fleet stop whose writer has ended is removed by its first reader);
- a log the launcher opens may begin with its own line, when the caller's job refused breakaway
  (`detached.REFUSED_NOTE`), so the shared-log cases read the target's lines after it.

Every log the driver shares now opens through `detached.open_shared_log`, as does the jobs runner's log, which it hands
to its agent.

The seven scripts whose help never parses are filed as PB7129.
