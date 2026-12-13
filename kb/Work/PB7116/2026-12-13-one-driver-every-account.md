# PB7116 — built on branch pb7116-driver-every-account: one driver for every account lane, which needs no session; the owner's task and the cutover left

**What landed.** `docs/rearchitecture/DESIGN-landing-pipeline.md` section 9.3 replaces this note's plan of one driver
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
   - settings: no time limit, a new instance ignored, a missed start run when the host is next available, and no
     idle or battery condition;
   - logon type: Interactive, S4U or Password, with each consequence stated in the help;
   - `-WhatIf` prints the XML and registers nothing.

**Sites:**
- `scripts/orchestrator/landing_driver.py` (whole: the driver is rebuilt to serve every account lane with no session);
- `scripts/detached.py` (`spawn_detached`, `console_interpreter`, `_launch`, `_windows_caller_arms`);
- `scripts/orchestrator/adopt_main.py` (`adopt`, `supervisor_files_changed`, `ADOPT_LOCK`);
- `scripts/orchestrator/landing_measure.py` (`record_step`, `step_gaps`);
- `scripts/orchestrator/lane_health.py` (`driver_state`, `driver_stale_s`, `waiting_rows`, `lanes_of`, `lines`, `main`);
- `scripts/orchestrator/land_lane.py` (`loop_stop`, `view`);
- `scripts/orchestrator/review_lane.py` (`tick`, `run_agent`);
- `scripts/orchestrator/coord.py` (`LOOP_SUPERVISOR`, `loop_lane`);
- `scripts/orchestrator/orchestrate.ps1` (`Start-DriverCall`);
- `scripts/orchestrator/autostart.ps1` (whole: a script with no functions, whose order gains the `ensure` call);
- `scripts/orchestrator/install-driver-task.ps1` (whole: a new script);
- `scripts/hooks/session_start.py` (`ensure_driver`);
- `docs/rearchitecture/DESIGN-landing-pipeline.md` (sections 7.2, 9.2, 9.3, 10);
- `docs/rearchitecture/DESIGN-orchestrator-loop.md` (sections 4.9, 4.9.1, 4.9.2, 4.10, 10a).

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
- **The cutover is a person's.** It stops the hand loop (`lanes-loop.sh`) and the driver that runs the base's
  code.
- **Review-agent prompts.** `review_lane.stop_line` still tells a review agent to stop on `scratch/STOP-loop`
  whatever its lane. It is outside this branch's sites.
- **Section 0 of the landing design.** Row "The driver observes while the loop is stopped" cites
  `landing_driver.mode`, which no longer exists. Row 8 of section 0.1 has its driver half built. Both are the
  designer's to edit.

**Acceptance figure.** Read `lane_health.py` over the seven days after the cutover. Both lanes should print
`driver ACT`, or OBSERVE for a stop, and no `driver NOT RUNNING` ⛔.

The reading at this branch's head on `E:\COBOL-coord` (read only) is the baseline:
- `⛔ mythos ... driver NOT RUNNING (no run record) while 46 subject(s) of this lane are not terminal`;
- `⛔ operator ... driver NOT RUNNING (no run record) while 34 subject(s) of this lane are not terminal`.
