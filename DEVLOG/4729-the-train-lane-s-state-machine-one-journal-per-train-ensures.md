## Entry 4729 — 2026-12-12 22:02 PST — The train lane's state machine: one journal per train, ensures, typed errors, a guard and a replay harness

**PB7066.** Train 20261212T074209Z wedged the mythos train lane for 9 h 16 min: its bisection's subset was released,
the step died before `write_cycle`, the next tick read GREEN again, the release refused, the lane re-gated a released
subset, and `pending_report` then raised SystemExit on every tick, which `land_lane.step_trains` (catching `Exception`)
let end each tick's landings. The lane history (lines 745 to 750 of `train-lane/mythos/history.jsonl`) shows each step.

The lane's state is now one append-only journal per train (`scripts/orchestrator/train_state.py`,
`<coord>/train-lane/<account>/trains/<id>.jsonl`), and the open train's phase is its fold. `train_lane.py` is the
phases of DESIGN-landing-pipeline.md 7.2, each step an ensure that reads the world before it acts and appends the event
that enters the next phase. `train.build` adopts a train it already built and removes a half-built one;
`release_train`, `shelve_train` and `turn_split` return the work already done; `train.py` raises `TrainError` below
`main`. Membership is decided by the merge before a train exists: `train.select` merges each READY branch in memory
(`git merge-tree`) onto main and the chosen members, so a stale branch turns SPLIT, a branch that conflicts only with a
member waits READY (`waits-on`), and nobody chosen plans no train. The guard journals anything but KeyboardInterrupt as
a `fault`; three in a row in one phase park the train, and a park never holds the lane. The cycle file of the train in
flight is adopted as its journal on the first tick.

`scripts/orchestrator/lane_replay.py` replays three recorded incidents (`scripts/orchestrator/testdata/lane_replay/`:
the 12-12 subset released then killed, a train released then killed, an effect raising SystemExit every tick) and sweeps
SystemExit, OSError and a kill before and after every effect of every phase across ten scenarios, comparing each world
with its uncrashed run. The sweep found a gap in the design itself: a park whose shelve failed left a pending report
carrying its members for ever. The planner now finishes that shelve (`reshelve_parked`).

Self-review: the phase table and `PHASE_EFFECTS` are held to the step sources by a case; `no_exit_in_library` lists the
eleven other orchestrator functions still raising SystemExit off the lane's path; no rule is written twice (the bisection
stays `train.bisect_next`).

Targeted tests: `=== SELF-TESTS: GREEN — 6 ran` over lane_replay, train_lane, train, landing_driver, owner and gate/test_hang.

**PB7082.** The lanes measured themselves only through a one-off script over gate logs. The `gate-read` event now
carries the gate record's failed and unjudged checks; a lane verb run by hand appends to `<coord>/landing/hand.jsonl`
(the driver's `COBOL_LANE_ACTOR` marks its own runs). `lane_measure.py` is that measurement as a command: over the
recorded logs, up to the train in flight at the export, it prints 204 trains built, 128 green, 73 red, 275 gates, 111.6
gate-hours with 54.6 not green, and 65 subset gates, the PB7073 baseline. `lane_health.py` prints one line per account
with thresholds in `model_rules.json` `lane_health`, and the session probe shows it as `lanes  :`. The two figures
flow_numbers.py owns are read from its reading, never computed here.

A replay incident joins the harness for the four trains of 12-11 and 12-12 that opened with every member conflicting
with main and ended "nothing to build": now no train opens, each branch turns SPLIT, and the lane journal records each
conflict.

The branch review found three more defects, fixed here. A parked train whose shelve kept failing made the planner raise
on every tick, so no train was planned again: `reshelve_parked` now journals `reshelve-fault` and the planner goes on,
and `lane_health` counts the planner's faults and names a parked train still unshelved. A branch waiting on a member was
offered again as soon as that member's train finished, before it landed, so it rode a train built around the conflict:
the planner now holds it while a live train carries the member, at the tip the wait was journaled at. And
`flow_numbers.train_figures` and `merge_times` read the train journals; the retired `history.jsonl` serves only older
trains, so the trains-with-no-outcome figure counts every new train.

