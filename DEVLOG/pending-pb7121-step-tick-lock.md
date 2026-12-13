## `train_lane.py step` run by hand takes the landing lane's tick lock: a train journal has one writer at a time

kb/Work PB7121, built from docs/rearchitecture/DESIGN-landing-pipeline.md sections 7.1 and 9.3.

Section 7.1 gives a train's journal one writer at a time, whoever holds the landing lane's tick lock. The landing tick
steps the train lane inside that lock, but the verb `train_lane.py step` called `real_step` with none. An operator's
step beside the driver's land step made two processes fold and append one journal at once: each `ensure` read a world
the other was changing, and `train_state.append`, which reads the last `seq` and then appends, could give two events one.

`train_lane.hand_step` is now the verb. It takes the lock through `land_lane.take_tick_lock`, the one take of every tick
(lane `train lane`, label `train_lane.py step (pid N, <stamp>Z)`), waits up to `TICK_LOCK_WAIT_S` for a holder and says so,
and steps inside the lock. A wait that runs out says who holds the lock and how long it waited, exits 1, and has written
and started nothing. `real_step` takes no lock of its own, because the landing tick calls it inside its own; the drift
test (case_275) holds its callers to the landing tick's `step_trains` and the verb's `hand_step`.

**The replay.** `scripts/selftests/orchestrator/train_lane/test_train_lane.py` case_273 runs two `step` verbs at once
over one coordination directory, the second begun inside the first at the instant it is about to start the train's gate.
With the lock the journal holds one `gate-launched`, one gate is started, and the second ends 1 naming the holder. On the
code before the change the second step ran, the journal held two `gate-launched` events, and the lane started two gates
for one train.

**A sibling.** `train_lane.py status` read the hold with `held`, which removes an expired `hold.json`, so it removed a hold
a tick had written between its read and its removal. It reads with `hold_why` now and removes nothing (case_274); `held`,
the planner's read inside the lock, still removes an expired hold.

**Checked and left.** The other hand verbs of `land_lane.py`, `review_lane.py` and `jobs.py` that write a record are
listed in kb/Work PB7121's built addendum. Two are not takers and need a note of their own: `review_lane.py collect`
rewrites a hold whole from a copy it read before a tick may have rewritten it, and `jobs.py`'s `beat`, `finish` and the
other whole-record writes take no lock at all, which the tick lock cannot give them (their writers are the job's own
processes, and two lanes hold two locks). A hand `step` also does not read the stops a tick reads.

Verdicts: `python scripts/self_tests.py --only scripts/selftests/orchestrator/train_lane/test_train_lane.py` over the tree
merged with acct1-pipeline-all at 38b298783a: `GREEN in 44.0s — also green with the clock moved forward 400 days`, `=== SELF-TESTS: GREEN — 1 ran in 47s ===`.
The six new cases run alone over the branch's base: `FAIL (6 cases, 16 expectations, 6 failed)`.
