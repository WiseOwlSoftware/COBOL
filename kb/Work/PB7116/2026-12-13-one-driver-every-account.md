# PB7116 — built on branch pb7116-driver-every-account: one driver for every account lane, which needs no session; the owner's task and the cutover left

**What landed.** `docs/rearchitecture/DESIGN-landing-pipeline.md` section 9.4 replaces this note's plan of one driver
per account with the briefing session's seven decisions, each built with its design text in the same commit.

1. **One driver serves every account lane.** The cycle runs each lane of `mailbox.PARTIES` in turn. Each lane's
   steps run as processes of that lane's account: `lane_account` finds the account table's row, and `account_env`
   sets that row's `CLAUDE_CONFIG_DIR`. The run record and each step record (`landing_measure.record_step`) name
   the lane.
2. **It acts without a supervisor** (`plan_lane`). A lane observes only for one of three causes:
   - a stop addressed to it: `land_lane.loop_stop(cdir, lane)`, where the loop's STOP and fleet stop address the
     supervisor's lane, which `coord.loop_lane` reads;
   - its account's quota above the line;
   - the driver cannot act as that account (`can_act`: its config directory, `gh auth status`,
     `git ls-remote`).
3. **The supervisor configures and does not own.** `ensure --supervisor-pid` records the supervisor's settings for
   its own lane while it holds the loop lock (`configure`, `settings_in_force`). `supervisor_gone`, `end_reason`
   and the binding are deleted.
4. **`ensure` is the one starter.** It starts the main checkout's driver in that checkout and logs each start. Its
   callers are the supervisor, the session-start hook, `autostart.ps1` (before its STOP check) and the host's
   task. `detached.spawn_detached` is proven for each caller that ends:
   - a session's job that kills on close: the driver breaks away;
   - a console that is closed: Ctrl+Break does not reach the driver;
   - a scheduled task's job, which refuses breakaway: the driver stays in that job, and the log says so;
   - a pythonw caller: the driver starts under the console twin.
5. **It adopts main itself** while no live supervisor holds the loop (`follow_main`, `adopt_main.adopt`):
   - `adopt_main.adopt` holds one OS lock (`adopt-main.lock`), so two adoptions never run at once;
   - when the checkout's move changes a module the driver has loaded (`_own_files`), the driver hands over to one
     successor (`hand_over`, `take_over`, `handover.json`).
6. **The health line knows a lane nobody drives.** `lane_health.driver_state` gives each lane ACT, OBSERVE with
   its cause, or NOT RUNNING. That figure prints ⛔ while any subject of the lane is not terminal (the PB7119
   addendum of this date).
7. **`install-driver-task.ps1`** defines the host's task:
   - triggers: at startup, at logon and every 5 minutes;
   - settings: no time limit, a new instance run beside one that still runs (`Parallel`), a missed start run when
     the host is next available, and no idle or battery condition;
   - logon type: Interactive, S4U or Password, with each consequence stated in the help;
   - `-WhatIf` prints the XML and registers nothing.

**The design review's fourteen findings**, each verified in the code first and fixed at its root, with the case that
fails on a copy of the branch with that fix undone (the controls):

1. **The task ignored a new instance while one ran**, so an instance that never ended (an `ensure` that hangs, or
   the driver in the task's job) kept every later start from running. It is `Parallel`; `ensure` is idempotent.
   Case: `test_install_driver_task.ps1`.
2. **A bounded wait that did not bound.** `subprocess.run(timeout=)` kills the child alone and then reads its pipes
   with no limit on Windows, and git's `git-remote-https` inherits them. `detached.run_bounded` is the one bounded
   wait: unattended, git's own stall limits set, the whole tree killed at the deadline, the pipes read for a bounded
   time. Every child the driver waits on uses it (`_run`, `can_act`, `_head`, `task_registered`, `adopt_main._git`,
   `adopt_main.real_gh`). Case: `detached.py --self-test`, "a bounded wait kills the whole tree at its deadline";
   with `subprocess.run` in its place, the grandchild finishes.
3. **The fleet stop outlived the supervisor that wrote it.** A stop a person writes stands until a person clears
   it; `scratch/STOP-loop` records its writer (orchestrate.ps1 `Write-FleetStop`), which removes it as it ends
   (`Remove-OwnFleetStop`), and a reader that finds its writer ended removes it (`coord.loop_fleet_stop`). The
   OBSERVE line names the writer. Cases: `test_landing_driver.py` case 040, "REPLAY: the fleet stop of a supervisor
   that has ended"; `test_orchestrate_winddown.ps1`, "the supervisor's own fleet stop ended with it".
4. **The lane was recorded only by `configure`.** Take-Lock records `owner.py --lane` in `orchestrate.lock`, and
   Release-Lock keeps the lock as `orchestrate.last.json`; `coord.loop_lane` reads the lane there, and `configure`
   records settings for that lane. `review_lane.stop_line` names the loop's stops only to the lane they address.
   Cases: case 040's replay (an earlier mythos supervisor's settings on record, the operator's supervisor holding
   the loop), case 080, `review_lane.py --self-test`, `test_owner.py` case 080.
5. **A failed registration passed as success.** The ScheduledTasks functions are CDXML, out of reach of the script's
   `$ErrorActionPreference` when it runs from a prompt (under `pwsh -File` the script's preference is the
   session's). `-ErrorAction Stop` on each call, and the task read back before "registered" (`Register-DriverTask`)
   and checked gone before "removed" (`Unregister-DriverTask`). Case: the test's planted-module arms, after a
   control that the real `Get-ScheduledTask`'s error passes on there.
6. **Lock hand-over races.** (a) The successor judged its predecessor by its pid, which the system can hand on; it
   now waits for the lock (`take_lock`). (b) A fresh driver tried the lock once, so an `ensure`'s probe could end
   it; it waits `HANDOVER_S`, and `wake` takes no lock (`running`). Cases: 260's replay with a live pid, 050's
   replay with a probe released on the third second, 050's "`wake` takes no lock".
7. **An unread start commit read as current.** It counts as changed once HEAD reads, and is said once while HEAD
   cannot be read. Case 265.
8. **A driver older than this code holds the lock.** `ensure`, `status` and the health line name it and what ends
   it (`older_driver`); section 9.4's cutover says live worktrees merge main. Cases 235 and `test_lane_health.py`
   case 050.
9. **`ensure`'s log line lay under the driver's first line** (an inherited handle writes at its own offset). The
   line is written before the launch. Case 230's replay launches for real. Every log the driver shares (`ensure`'s
   line, the moved streams of finding 10) opens through `detached.open_shared_log`, the one opener PB7122 built, and so
   does the one other runner that hands its log to a child, `jobs.run_job` (its sibling). Cases 230, 290 and
   `test_jobs.py` case 120.
10. **pythonw has no stderr.** `streams_to_log` points stdout and stderr at the driver's log. Case 290.
11. **`except OSError` in the launcher was too broad.** Only `REFUSED_BREAKAWAY` (error 5) is the refusal; any other
   error raises. Case: `detached.py --self-test`, "its log says no refused breakaway".
12. **The plaintext password lingered.** Dropped as the call returns; the help says what module logging records.
13. **The drift sweep missed routes.** Case-insensitive, with the ScheduledJob cmdlets and the COM object; planted
   lines hold the pattern. Case 280 (the committed pattern finds none of the six planted routes).
14. **Replays that missed the real trigger.** Case 200 launches for real; case 230 replays finding 9; case 260 runs
   a live pid (6a) and case 050 a held probe (6b).

**A step's environment** (decided here). A step runs in the host's environment, never a session's: `step_env` drops
what a Claude Code session exports (`CLAUDECODE`, `CLAUDE_PID`, `CLAUDE_EFFORT`, `AI_AGENT`, every `CLAUDE_CODE_*`)
and puts back the host's own `CLAUDE_CODE_*` settings (`host_env`, the registry's machine and user environment), so a
driver a session started runs its steps as the scheduled task's would. Case 205.

**Filed on the way.** PB7129: seven scripts whose help block never parses.

**Sites:**
- `scripts/orchestrator/landing_driver.py` (whole: the driver is rebuilt to serve every account lane with no session);
- `scripts/detached.py` (`spawn_detached`, `console_interpreter`, `_launch`, `_windows_caller_arms`, `run_bounded`);
- `scripts/orchestrator/adopt_main.py` (`adopt`, `supervisor_files_changed`, `ADOPT_LOCK`, `_git`, `real_gh`);
- `scripts/orchestrator/landing_measure.py` (`record_step`, `step_gaps`);
- `scripts/orchestrator/lane_health.py` (`driver_state`, `driver_stale_s`, `waiting_rows`, `lanes_of`, `lines`, `main`);
- `scripts/orchestrator/land_lane.py` (`loop_stop`, `view`);
- `scripts/orchestrator/review_lane.py` (`tick`, `run_agent`, `stop_line`);
- `scripts/orchestrator/coord.py` (`LOOP_SUPERVISOR`, `LOOP_LAST`, `FLEET_STOP_WRITER`, `loop_lane`, `loop_addresses`,
  `loop_fleet_stop`);
- `scripts/orchestrator/owner.py` (`main`);
- `scripts/orchestrator/jobs.py` (`run_job`);
- `scripts/orchestrator/orchestrate.ps1` (`Start-DriverCall`, `Take-Lock`, `Release-Lock`, `Write-FleetStop`,
  `Remove-OwnFleetStop`, `Restart-Supervisor`);
- `scripts/orchestrator/autostart.ps1` (whole: a script with no functions, whose order gains the `ensure` call);
- `scripts/orchestrator/install-driver-task.ps1` (whole: a new script);
- `scripts/hooks/session_start.py` (`ensure_driver`);
- `docs/rearchitecture/DESIGN-landing-pipeline.md` (sections 7.2, 9.2, 9.4, 10);
- `docs/rearchitecture/DESIGN-orchestrator-loop.md` (sections 2, 4, 4.6, 4.9, 4.9.1, 4.9.2, 4.10, 10a).

**Witnesses.** Each replay fails on the code before it.

- **The restart with nobody logged on.** `test_landing_driver.py` case 200. The records are:
  - train `20261212T074209Z-b1` in `E:\COBOL-coord\train-lane\mythos\history.jsonl`;
  - the operator's conflict finishers, review-lane runs `000781` and `000782`, reaped DIED.

  On the base, `landing_driver.mode` reads `('OBSERVE', 'no supervisor runs the loop')`, and the first cycle is
  `[('land', True)]`: one lane, observing.
- **The list that landed.** Case 210. The record is `E:\COBOL-coord\scratch\acct1-pre\lanes-loop.log` line 33036
  (`all landed`), and the hole is the one of 2026-12-11.
- **The caller that ends.** Cases 080 and 240, and `detached.py --self-test` arms 6 to 8. Without the console
  twin, the run gives "FAIL a caller under pythonw starts a target under python.exe".
- **Adoption.** Cases 250, 260 and 270, and `test_adopt_main.py`'s lock case. With `follow_main` removed, a scratch
  copy reads "FAIL (25 cases, 97 expectations, 3 failed)". With the lock removed, it reads
  "got ('adopted', ...)".
- **A lane that cannot act.** Cases 087, 090 and 095, and `test_lane_health.py` case 050. On the old health line,
  the observing lane prints a plain line.

**Left, and why.**
- **The owner registers the task.** This is the owner's, because it registers a task on the host. The owner has
  answered that they will run it once with `-LogonType Password`, elevated, after the driver lands. Until they do,
  the health line and `landing_driver.py status` print the line to run from the repository root:
  `pwsh -NoProfile -File scripts\orchestrator\install-driver-task.ps1 -LogonType Password`. Nothing else registers,
  changes or removes the task. The driver only asks (`task_registered`, `schtasks /Query`), and case 280 holds every
  other script to naming no command that changes a scheduled task.
- **The cutover is a person's.** It stops the hand loop (`lanes-loop.sh`) and any driver older than this code
  (`older_driver` names its pid), and every live worktree merges main, so no supervisor or session in a worktree runs
  an older `ensure`, which starts its own checkout's driver.
- **Section 0 of the landing design.** Row "The driver observes while the loop is stopped" cites
  `landing_driver.mode`, which no longer exists. Row 8 of section 0.1 has its driver half built. Both are the
  designer's to edit.

**Acceptance figure.** Read `lane_health.py` over the seven days after the cutover. Both lanes should print
`driver ACT`, or OBSERVE for a stop, and no `driver NOT RUNNING` ⛔.

The reading at this branch's head on `E:\COBOL-coord` (read only) is the baseline:
- `⛔ mythos ... driver NOT RUNNING (no run record) while 46 subject(s) of this lane are not terminal`;
- `⛔ operator ... driver NOT RUNNING (no run record) while 34 subject(s) of this lane are not terminal`.
