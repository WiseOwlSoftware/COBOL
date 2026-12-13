## A tick in which the driver does not act reads the train's gate back; a tick waits for the tick lock, bounded; the close waits for a review-lane run (PB7081, PB7118, PB7128)

What W11 left (kb/Work/PB7081/2026-12-13-left.md), PB7118 and PB7128, built from DESIGN-landing-pipeline.md sections
7.2, 7.3, 8.3, 9.2 and the new 9.3. Each part replays its record as a self-test that fails on the code before this
change.

**The observing tick reads gates back (9.2, 7.2).** A landing tick under OBSERVE, a stop or HALT returned before the
train lane, so a gate that ended under it waited for the first acting tick. Train 20261212T074209Z (account mythos): its
gate ended RED at 08:24:39Z after 35.7 min (the last write of its gate log). The account's ticks of 08:17Z to 08:30Z did
not act (each found the tick lock held), and the acting tick read the end at 08:34:22Z (`history.jsonl` `red`), so the
gate counted 45.4 min. `land_lane.observe_trains` now runs `train_lane.observe` in such a tick. The open train is HELD
(`held`, cause `observe` and the tick's why, one event per hold), and the phase's own read runs (`OBSERVE_READS`:
`read_gate`, `read_probe`) over `observed(fx)`, which refuses every effect outside the new `observe` row of
`PHASE_EFFECTS`. The fold keeps the phase under the hold. `hold-ended`, journaled first by the next acting step, returns
the train to that phase. Time under a hold is no time in the phase (`State.acting_s`, read by PROBE_MAX_S and the
stall), and a hold counts no fault and ends no run of them. `lane_health` prints `held <train> in <phase> N min (why)`
plainly, with ⛔ only beside a STOPPED driver, and `held twice` counts the gate's hold alone. `lane_measure` is
unchanged: its gate minutes are now the gate's own, to within one tick.

Replay (`gate-ended-while-the-driver-did-not-act-20261212T074209Z.json`, the recorded ticks as its schedule): the
observing tick of 08:27:14Z journals RED inside the hold, 38.3 min; its CONTROL, observing ticks that read nothing,
reads at 08:34, 45.5 min. The crash sweep also runs every scenario with two observing ticks before each acting tick, and
every injection into the `observe` row the same way: 1728 runs, 0 failures. Its teeth catch an observing tick that acts
and one that holds twice.

**An observing read journals the read alone (with PB7074's unjudged-twice work).** A HUNG gate is gated again in its
worktree, and a GREEN composed from a second observation journals `unobserved` and holds its release until a defect
names each case: both are the acting tick's. An observing tick that reads either journals its `gate-read` alone and
says what the first acting tick will do (`train_lane.acting_next`), and that tick does it (test_train_lane case_117;
case_118 holds `OBSERVE_NEXT` to the phases the reads enter). A release held for its defect keeps its notice key under
an OBSERVE hold (`State.held_entered`) and still prints ⛔ with its case. test_lane_health case_055 fails where the hold
hides the phase and the key (`st.phase`, `st.entered`).

**A tick waits for the tick lock (9.3, PB7118).** In account 1's `lanes-loop.log`, 647 of 1271 ticks over three days
did nothing because the other account's driver held `tick.lock`. `gate_slot.ExclusiveLock.take` is the one bounded
wait, and `gate.py new_run` uses it too. `land_lane.take_tick_lock` makes both lanes' ticks wait up to
TICK_LOCK_WAIT_S = 90 s. Over the driver's 2178 land steps in `steps.jsonl` the 90th percentile is 79 s and the 99th
185 s, so about 3.8 % of ticks would still end for the lock, against 47.5 %. The replay runs on a clock the case moves.
Pid 484948's 85 s land step lets the tick run. Pid 175508's 402 s step ends the tick after 90 s, and the tick names the
holder. The review lane's tick waits the same way.

**The close waits for a review-lane run (8.3, PB7128).** The landing tick's close step waited only for a gate lock, a
live job or a locked worktree. A finisher that the review lane starts is a run, not a job, so the step would publish
and gate the finisher's committed, clean, half-done tip beside it. That window ran 13 minutes for bounce finisher run
000846 of train-20261213T083925Z. `jobs.RealClose.live` now also waits for a review-lane run of the subject that has
not ended, and names it. test_jobs case_065 replays that run: WAIT while it runs, the close goes on once it has ended,
and GATING on the old code. The observing tick runs no close step; test_jobs case_100 holds that.

**Left:** `train_lane.py step` run by hand takes no tick lock, a second writer that section 7.1 does not allow
(PB7121). Both acceptance figures are read over the seven days after the landing.
