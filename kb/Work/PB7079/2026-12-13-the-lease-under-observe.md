## The train lane's lease and the observing tick, together

On branch `pb7079-lease-takes`, the train lane's take (this note's 2026-12-13 addendum) and the observing tick of
PB7081 are one machine, per DESIGN-landing-pipeline.md sections 9.1 and 9.2:

- **An observing tick takes no lease.** It hands none over, gives none back and journals no lease event: `lease` and
  `unlease` are outside its row of `train_lane.PHASE_EFFECTS`, and `train_lane.observed` refuses them. A lease the train
  holds when the driver turns to OBSERVE stays the train's, and its gate may still run under it. The first acting tick
  resumes it by its holder. A train's lease has no heartbeat, so the time the driver observed never makes it stale. The
  planner's give-back of an ended train's leases runs only in acting ticks.
- **The words.** `train_lane.next_unjudged`, said by the observing tick for an UNJUDGED train that is gated again, names
  the take before the second gate and the wait a refused take makes. A release takes no lease, and a refused take of
  the probe worktree leaves the search what it was, so their words name no lease.
- **The fold and the replay.** `train_state.WITHIN` holds both sides' events. The lease events end no OBSERVE hold
  and change no phase. In `lane_replay.World` the host restarts and second starters move at every tick, acting or
  observing. The world takes both sides' options (`gate_s`, `probe_s`, `reboots`, `starters`), and the scenarios
  `slow` and `leased-elsewhere` both run in the sweep and in the OBSERVED runs.

**Witness tests.** `test_lane_replay.py` case_060 covers a train whose gate ends while the driver observes. The
observing ticks call neither `lease` nor `unlease`, journal no lease event and leave the lock as it was. The first
acting tick resumes the same lease for the second gate, and RELEASED hands it over. Its controls catch an observing
tick that takes the train's lease, and one that gives it back. `test_train_lane.py` case_112 expects the hand-over at
RELEASED after the hold ends. `test_lane_health.py` case_060 holds the exact lines of an OBSERVE hold and a stolen
lease, printed together.
