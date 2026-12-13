# PB7081 — built: a tick in which the driver does not act reads the train's gate back under one hold

**What landed (branch pb7081-observe-train).** Section 9.2's read-back, the item the W11 addendum
(2026-12-13-left.md) left. A landing tick under OBSERVE, a stop or HALT runs the read-only half of the train step,
not `step`. The open train is HELD for the tick's why: `held` with cause `observe`, one event per hold (an ensure). The
phase's own acting read then runs: `train_lane.OBSERVE_READS`, GATING `read_gate` and PROBING `read_probe`. It runs over
`train_lane.observed(fx)`, which refuses every effect outside the `observe` row of `PHASE_EFFECTS` (`outcome`, `hang`,
`probe_answer`). Nothing is planned, built, launched, released, shelved, located, probed or stamped. The fold keeps the
phase under the hold (`State.held_phase`), and a read back moves it. The next acting `step` first journals `hold-ended`
(cause, why, phase, minutes held) and goes on from that phase in the same tick. Time under a hold is no time in the phase
(`State.acting_s`), so PROBE_MAX_S and the stall count only ticks in which the driver acts. `held` and `hold-ended` count
no fault and end no run of faults. An observing read that fails is said and journals no fault.

`lane_health` prints `held <train> in <phase> N min (why)` with no ⛔. It prints ⛔ only when a STOPPED driver stands
beside the held train. `held twice` counts the gate's hold alone, and the stall counts acting time.
`lane_measure` is unchanged: a gate's minutes run from its launch to the tick that read its end, now within one tick of
the gate's own.

**Sites:** `scripts/orchestrator/train_state.py` (`fold`, `State.acting_s`, `State.held_phase`, `EVENTS`),
`scripts/orchestrator/train_lane.py` (`step`, `end_hold`, `observe`, `observed`, `OBSERVE_READS`, `PHASE_EFFECTS`,
`read_probe`, `real_observe`), `scripts/orchestrator/land_lane.py` (`tick`, `observe_trains`),
`scripts/orchestrator/lane_health.py` (`account_health`, `lines`), `scripts/orchestrator/lane_replay.py` (`World`,
`sweep`, `observed_failures`, `incident`, `read_back`)

**Witnesses.** `scripts/selftests/orchestrator/lane_replay/test_lane_replay.py`:
- case_015 replays train 20261212T074209Z (`testdata/lane_replay/gate-ended-while-the-driver-did-not-act-20261212T074209Z.json`).
  Its gate ended at 08:24:39Z; the account's ticks of 08:17Z to 08:30Z did not act; the acting tick read it at 08:34:22Z,
  45.4 min. Replayed on those ticks, the observing tick of 08:27:14Z reads RED inside the hold, 38.3 min. Its CONTROL,
  observing ticks that read nothing, fails on the late read.
- case_020: the OBSERVED runs of every scenario and of every injection into the `observe` row (1734 runs, 0 failures).
- case_050: their teeth, an observing tick that acts and one that holds twice.

`test_train_lane.py`: case_110 (the observer under a stop), case_112 (one hold, the read inside it, then on), case_114
(no deadline and no fault while held), case_116 (the fold), case_120 and case_150 (the drift of the `observe` row).
`test_lane_health.py`: case_050.

**Left:** nothing of PB7081.

**Acceptance.** A train gate's end journaled more than one tick period after the gate's own last write: 0 over the seven
days after the landing (`lane_measure.py`'s gate minutes against the gate logs). Replayed: 38.3 min read against the
35.7 min the gate ran, where the record read 45.4.
