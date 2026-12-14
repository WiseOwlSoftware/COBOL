## The train lane takes the lease; the job runner's take is left

Built on branch `pb7079-lease-takes`, per DESIGN-landing-pipeline.md sections 9.1, 7.2, 7.3, 10 and 11:

- **The take, an effect of the train lane's machine.** `scripts/orchestrator/train_lane.py` (`take_lease`,
  `lease_refused`, `LeaseWait`, `give_back`, `unlease_ended`, `lane_holder`, `Effects` (`lease`, `unlease`,
  `probe_worktree`, `launch`'s lease), `PHASE_EFFECTS`, `step`, `plan`, `ensure_built`, `launch_gate`, `launch_probe`,
  `after_release`, `real_effects`, `launch_detached_gate`); `train_state.py` (`WITHIN`, `State` (`leases`, `refused`),
  `fold`); `train.py` (`build`'s `lock`, `adopt`, `unlease_own`); `scripts/probe.py` (`run`, `create`, `run_leased`,
  `launch`, `main`: a `probe` lease nested over the lane's, handed as `--lease`). The subject's worktree is born leased
  at its build; the gate and the probe take theirs before they start; each take is journaled `leased`; the gate presents
  the lease; a refusal is journaled `lease-refused` once and waited on; the release hands the worktree over and the
  planner gives back every lease an ended train holds.
- **What a holder that outlives its processes needs.** `scripts/worktree_lease.py` (`mint`, `own`, `surrender`,
  `_stale_layers` and `take`'s take-over of a whole stale stack, kind `probe` in `KINDS`, `NESTING`, `NO_COMMIT`).
  `own` resumes the holder's lease wherever it stands in the lock, under its own gate or probe too: without it a lane
  killed after launching its gate would have read its own gate as another holder.
- **`scripts/orchestrator/lane_health.py`** (`lease_events`, `lease_line`, `event_time`, `hand_count`): a line with each
  steal of the last 24 hours, its holder and its taker, and the hand takes counted; none stolen, no line. A hand take
  in `hand.jsonl` (its time in `at` alone) is counted.
- **The replay harness** (`scripts/orchestrator/lane_replay.py`, `World`): leases as the lock keeps them, `reboots`,
  second `starters`, `beside`, the leases left in the outcome the sweep compares; incidents
  `testdata/lane_replay/two-takers-of-one-worktree.json` and `gate-beside-a-finisher-20261212T220115Z.json`; scenario
  `leased-elsewhere`.

**Witness tests.** `test_train_lane.py` case_160 to case_167 (the take before each act, held across phases, handed over
at release; a red train's worktrees given back after its end; a kill between take and act resumes the same lease;
another holder's lease journaled once over four ticks and waited on, the build's too; parked; under a running gate;
the real effects over a scratch repository, a host restart journaled `lease-stolen`; a removed worktree), case_030,
050, 080, 082 and 150 updated; `test_train.py` case_026 (born leased; a half-built worktree given back and rebuilt; a
hand lease refuses the build) and case_140; `test_probe.py` case_010 to case_030; `test_lease.py` case_f to case_i;
`test_lane_replay.py` (both incidents; the sweep, with a crash at every effect of every phase); `test_lane_health.py`
case_050 (the recorded steal of 2026-12-13T06:35:19Z).

**The recorded class.** The records of 2026-12-12 hold no train-lane gate whose run overlapped a finisher's in time:
the TreeMoved red (gate run 000005-20261212T060936Z) was a commit made in a worktree under a gate running there. The
incident `gate-beside-a-finisher-20261212T220115Z.json` therefore replays train 20261212T220115Z's own timeline (built,
its gate NOT RUN [host-exhausted], gated again in the same worktree, GREEN, released, a findings finisher on its branch
after) with a host restart and a finisher planted before the regate: the regate is refused, journaled once, and gated
after the finisher's lease ends.

**Left, and why.** The job runner's take (`jobs.py run`, `recover`, `close_tip`, the `decide` unit's job start) is
built with the job record on another branch (PB7080); `jobs.py` is not on this branch's base. PB7079 stays `half` until
that take lands. The review lane's finishers, the one job runner on this base, take the lease already.

**Acceptance.** A gate or probe the train lane starts in a worktree another holder holds: 0 (`beside` in both
incidents and in every crash of the sweep); a refusal is journaled once however long it waits (`refused` 1 in the
incident; 1 over four ticks in case_163); after a host restart the lane's lease is taken over with one `lease-stolen`
and the lane resumes; an ended train holds no lease (`leases_left` [] in both incidents, `w.leases` {} in the cases).
Before: the train lane took no lease (the base's `train_lane.py` holds no `worktree_lease`), so nothing refused a
finisher or a hand dispatch in a train's worktree mid-gate. Live, read only: `python scripts/orchestrator/lane_health.py
--coord E:/COBOL-coord` prints `⛔ leases 24h: 1 stolen, 0 hand take(s) — train-20261213T002418Z: a gate lease
L-4f77bc62204b held by gate ...`, the steal of 2026-12-13T06:35:19Z, which nothing printed before.
