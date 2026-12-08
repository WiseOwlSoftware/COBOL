# PB6580 - the driver is bound to its supervisor; operator-held branches leave it idle (2026-12-01, wave 20262243 A)

Answers the branch review of train-20261201T081124Z (`review-train-20261201T081124Z.jsonl`):

- **R1-1 (BLOCKING).** The first mechanism's driver ended only under a stop file, so a supervisor that exited by its circuit
  breaker, an owner question, `-MaxUnits` or Ctrl+C left it starting reviewers, finishers and landings with no supervisor.
  Now `ensure` starts a driver only for the supervisor holding `orchestrate.lock` (`supervisor_of`, judged by
  `coord.lock_held`) and passes that holder's pid and `started_at` to `drive` (required arguments); the driver ends before
  each step and within `POLL_S` (5 s) of its wait once the lock is gone, names another supervisor, or names a dead PID
  (`supervisor_gone`, `end_reason`).
- **R1-3.** The same binding: Restart-Supervisor removes the lock and its successor writes its own, so the old driver ends and
  the successor's `Ensure-LandingDriver` starts one on the adopted code with the successor's `-ReviewAgents`.
- **R1-2.** `in_flight` no longer counts STOPPED or NOT QUEUED rows, nor a row with an uncollected review lane hold at its tip.
  It counts what moves without the operator: a train cycle, a landing attempt, a review lane agent running (newly read), a
  queue watch not ended (MERGED, LEFT, ALERTED: `land_lane.WATCH_DONE`), and READY, WAITING FOR REVIEW, WAITING TO LAND or
  BOUNCED rows.

Live probe: a planted loop lock naming a pwsh stand-in, `ensure` started the driver, a second `ensure` said it was running,
and killing the stand-in ended the driver ("its supervisor (PID 217908) is gone: the driver ends"). Cases 080-100 of
`test_landing_driver.py` pin each arm.

**Sites:** `scripts/orchestrator/landing_driver.py` (`in_flight`, `PATH_STATES`, `supervisor_of`, `supervisor_gone`, `end_reason`, `wait`, `cycle`, `drive`, `ensure`, `main`), `scripts/orchestrator/orchestrate.ps1` (`Ensure-LandingDriver` comment), `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py` (whole: every case now plants a live loop lock; new cases 080, 085, 090, 100), `docs/rearchitecture/DESIGN-orchestrator-loop.md` (4.9.2)
