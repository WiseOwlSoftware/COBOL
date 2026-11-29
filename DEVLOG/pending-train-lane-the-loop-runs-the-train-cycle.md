## The loop runs the train cycle itself: train_lane.py, stepped by every landing-lane tick (kb/Work PB6398)

**The defect.** PB6357 made READY branches land only in trains and made `enqueue.py land` refuse a non-train branch while
one waits (exit 18, TRAIN WAITING, which the landing lane retries once none waits). Nothing in the loop ran the commands that
end that wait (`train.py plan|build|release|bisect|record`): a grep of scripts/orchestrator found `train` imported only by
`enqueue.py` (the refusal) and `land_lane.py` (the wait). Every landing deadlocked behind the READY branches; on 2026-11-28
land-lane attempt 001286 on worktree-wf_cfb955a1-5a7-35 ended exit 18 with four READY branches waiting, and the operator
built trains by hand.

**The fix.** A deterministic train lane (no model, no agent turn), `scripts/orchestrator/train_lane.py`, stepped by
`land_lane.tick` after its stops and before its landings (`step_trains`, never fatal). One train cycle at a time
(`<coord>/train-lane/cycle.json`): plan (N waiting, a free gate slot, or the oldest READY report older than the new
`model_rules.json` `train.max_wait_min`, 60), build, ONE detached `landing`-class gate of the train's worktree, release and
record on GREEN, shelve and bisect on RED (each GREEN subset released as its own train, the red member's report turned SPLIT
so the wave planner plans its finisher), and on a gate with no verdict one relaunch, then shelve, mail the account's lane
and hold an hour. train.py gained `live_trains` (a pending or released train carries its members: they wait for no train,
in the planner and in the solo refusal), `shelve`, `mark_red`, `release_train` and `record_built`, each the one copy the
verbs and the lane share. DESIGN-orchestrator-loop.md section 17.6 and rolling-wave.md "Trains" describe the lane.

**Two siblings.** `train.py plan` re-proposed the members of a train released but not yet landed (train
20261129T010941Z): `plan`, `build` and `waiting` now leave out every branch `live_trains` carries, a released train
included. `train.py record` counted every train as 1 gate (`gates` = 1 + bisect gates), though that train ran 3 (two
RED, fixed on its branch, then GREEN): `train.record_outcome` counts the GREEN or RED gate runs of the train's own
worktree (`counted_gates`, REUSED and NOT RUN left out) as `own_gates` in landing_measure's record.

**Tests.** scripts/selftests/orchestrator/train_lane/test_train_lane.py, 12 cases over planted effects and scratch report
files: the plan's three triggers and its wait, GREEN, a RED train of four bisected to its red member in two subset gates, a
red train of one, no verdict twice then the hold and its expiry, a refused release, a bisection whose member moved on, the
train files (`live_trains`, `shelve`, `mark_red`), the tick stepping the lane after its stops, and the drift test: every
command a refusal, wait or train report names is in `train_lane.STARTED_BY`, reached from `step`, and `step` from the tick.
Every case fails on the old tree (there is no train lane). Self-review: one mechanism per job (the lane calls train.py's
functions, never a second copy of a rule), the gate's outcome read from the gate's own records (`gate_busy`, `gate_runs`,
`gate_verdict.read_verdict`), and no every-tick retry of a host that kills gates.
