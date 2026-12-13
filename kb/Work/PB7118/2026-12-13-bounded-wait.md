# PB7118 — built: a tick waits for the tick lock, up to 90 s

**What landed (branch pb7081-observe-train).** DESIGN-landing-pipeline.md section 9.3.
`gate_slot.ExclusiveLock.take(path, label, wait_s, poll_s=…, clock=…, sleep=…)` is the one bounded wait on an OS lock,
and `gate.py`'s `new_run` uses it for the run store's lock. `land_lane.take_tick_lock` is the one take of a lane's tick
lock, and it serves the landing lane's tick, acting or observing, and the review lane's tick. Each waits up to
`TICK_LOCK_WAIT_S` (90 s), trying each `TICK_LOCK_POLL_S` (1 s), then runs and says how long it waited and for whom.
Only a wait that runs out ends `a tick is already running (<holder>); waited 90 s, past the 90 s bound: nothing done`.
The bound is a named constant in `land_lane.py` that carries its measurement, as the brief asked. The note's Fix put it
in `model_rules.json`, but no model reads it: it is the lock's property.

**The measurement.** Three days of the landing driver's `steps.jsonl` (2178 land steps): the land step held the
landing lane's lock 47.5 % of the time the driver ran, with median 34 s, 90th percentile 79 s, 99th 185 s and longest
407 s. The review step's median is 1 s and its longest 72 s. Account 1's `lanes-loop.log` shows 647 of 1271 ticks that
did nothing for the lock. The share of ticks that would still end for the lock, at each bound:

| Bound | 0 s | 60 s | 80 s | 90 s | 120 s | 180 s |
|---|---|---|---|---|---|---|
| Ticks lost | 47.5 % | 8.2 % | 4.8 % | 3.8 % | 2.1 % | 0.9 % |

At 90 s a tick ends at most 90 s after it began, inside the loop's 180 s period.

**Sites:** `scripts/gate_slot.py` (`ExclusiveLock.take`), `scripts/gate.py` (`Gate.new_run`),
`scripts/orchestrator/land_lane.py` (`TICK_LOCK_WAIT_S`, `TICK_LOCK_POLL_S`, `take_tick_lock`, `tick`),
`scripts/orchestrator/review_lane.py` (`tick`)

**Witnesses.** `scripts/selftests/orchestrator/land_lane/test_tick.py` case_028b runs on a clock the case moves
(`fixtures.LockClock`), so nothing sleeps:
- The recorded holder of 20261212T082714Z (pid 484948, 85 s) lets the tick wait and run.
- The holder of 20261210T100041Z (pid 175508, 402 s) ends the tick after the 90 s bound, naming it.
- The review lane's tick waits the same way: the holder of 20261210T090025Z, 11 s, and a planted holder past the bound.

case_028 holds a lock past the bound.

**Left:** nothing of PB7118. The hand verb `train_lane.py step` takes no tick lock at all; that is a second writer of
the journal, filed as PB7121.

**Acceptance.** The share of an account's ticks that did nothing for the lock, under 5 %, read from its
`lanes-loop.log` over the seven days after the landing. Estimated from the records: 3.8 %.
