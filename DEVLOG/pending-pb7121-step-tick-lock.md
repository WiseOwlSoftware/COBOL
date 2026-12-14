## A hand `train_lane.py step` takes the tick lock and obeys the stops, and `review_lane.py collect` re-reads under the hold's lock

kb/Work PB7121, built from docs/rearchitecture/DESIGN-landing-pipeline.md sections 7.1, 9.3 and 10.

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

**The stops and the hand event.** A hand step is a taker of the tick lock, so it follows the rules every taker follows.
It reads the stops a tick reads, by the tick's own reader (`land_lane.stop_reason`: the loop's STOP and fleet stop, the
owner's global stop, the queue's HALT), before it takes the lock and again inside it. A stop is said with its file and
the step exits 1 having taken no lock and written nothing; a person who wants to step removes the stop first. A step that
acts appends one `hand` event to `landing/hand.jsonl` by `lane_health.hand_event`, the writer of every other hand verb's
line (`land_lane.py rearm`, `clear-halt`, `abandon`; `train.py build`, `release`, `record`); a refused step writes none
(cases 276 and 277).

**The collect.** `review_lane.py collect` rewrote each uncollected hold whole from the listing it had read, with no lock,
while the review tick unlinks a hold whose head moved and writes the next one. A tick's write between the read and the
write was replaced by the old head's record marked collected, or a hold the tick removed was written back. `collect` now
marks the hold through `land_lane.update`, the one writer of an existing record that `land_lane.py collect` and `run` use:
under the hold's own lock it re-reads the hold and sets `collected` only when the hold is still there and still names the
head the unit read. A hold the tick replaced or removed is left as the tick left it, and `collect` says so and exits 1.
A lock excludes only the writers that take it, so the tick's own writes take it too: `hold` reads, checks and writes under
it, and the tick's removal of a stale hold is `drop_stale_holds`, which unlinks under it. The self-test of `review_lane.py`
plants the tick's write between the listing and the write, once for each, and runs the tick's two writes from inside
`land_lane.update`'s critical section, where both wait on the lock.

**A sibling.** `train_lane.py status` read the hold with `held`, which removes an expired `hold.json`, so it removed a hold
a tick had written between its read and its removal. It reads with `hold_why` now and removes nothing (case_274); `held`,
the planner's read inside the lock, still removes an expired hold.

**Checked and left.** The other hand verbs of `land_lane.py`, `review_lane.py` and `jobs.py` that write a record are
listed in kb/Work PB7121's built addendum. `jobs.py`'s `beat`, `finish` and the other whole-record writes take no lock at
all, which the tick lock cannot give them (their writers are the job's own processes, and two lanes hold two locks); it
is filed as its own note. A hand step reads the stops but not the driver's other causes of OBSERVE (the account's quota
line, an account the driver cannot act as).

Verdicts: one batch of `review_lane.py` (in-file self-test) and test_train_lane.py over the tree merged with acct1-pipeline-all at fde9719655: both GREEN, also green with the clock moved forward 400 days, `=== SELF-TESTS: GREEN - 2 ran in 109s ===`. Cases 273 to 277 over the previous head: `FAIL (5 cases, 24 expectations, 4 failed)`.
