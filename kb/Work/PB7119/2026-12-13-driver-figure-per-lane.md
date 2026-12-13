# PB7119 — the driver half built on branch pb7116-driver-every-account: a lane nobody drives stops the line; the flow figures left

**What landed (root cause 2).** `lane_health.driver_state(cdir, now, lane)` reads the landing driver's run record for
each lane (DESIGN-landing-pipeline.md sections 9.3 and 10):
- **ACT**;
- **OBSERVE** with the cause and why from the lane's plan;
- **NOT RUNNING**, for any of these:
  - no record;
  - a record whose process has ended (`coord.lock_held` on its pid and start);
  - a live driver silent for longer than `driver_stale_s`, which is the driver's own step timeout plus its idle
    wait plus its hand-over wait;
  - a driver that does not serve the lane.

NOT RUNNING, or OBSERVE for any cause but a stop, prints ⛔ while any subject of the lane is not terminal. A subject
is one of these:
- an open train (`Health.open`, however old);
- a row of the lane's own survey (`waiting_rows`) whose state `landing_states` does not mark terminal.

The ⛔ names the first three subjects and counts the rest. A lane with a survey and no train journal now has its line
(`lanes_of`), and `--json` carries the figure.

**Witnesses.**
- `test_lane_health.py` case 050 covers:
  - each NOT RUNNING form;
  - a stop is no alarm;
  - a row of another account, or a landed row, is no subject;
  - the silence bound on either side;
  - the count beyond the names shown.
- `test_landing_driver.py` case 095 is the replay of a lane that cannot act. It plants an account with no config
  directory, then a quota above the line, for one lane. The health line, read over the run record the cycle wrote,
  stops on that lane while its row waits, and the other lane says ACT.

Both fail on the health line before this change. The line read on `E:\COBOL-coord` (read only) gives the same
contrast:

| | Operator lane, with nothing driving it |
|---|---|
| Before | `operator 7d: ... driver STOPPED (no run record)`, a plain line |
| After | `⛔ operator ... driver NOT RUNNING (no run record) while 34 subject(s) of this lane are not terminal` |

**Left: root cause 1.** `flow_figures` still reads sections `flow_numbers.py` never writes, so both flow figures
print UNMEASURED on the live line. This branch's scope for `lane_health.py` is the driver figure and its ⛔ only.

**Sites:**
- `scripts/orchestrator/lane_health.py` (`Driver`, `driver_state`, `driver_stale_s`, `waiting_rows`, `lanes_of`, `lines`, `account_health`, `main`);
- `scripts/selftests/orchestrator/lane_health/test_lane_health.py` (`_run`, `_world`, `case_020_each_threshold_prints_its_stop_and_subject`, `case_050_the_driver_figure_is_per_lane_and_stops_the_line_while_a_lane_nobody_drives_has_work`);
- `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py` (`case_095_replay_a_lane_that_cannot_act_the_health_line_stops_on_it_while_a_subject_waits`).
