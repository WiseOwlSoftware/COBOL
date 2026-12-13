# PB7074: a lost host twice, the hold, the held release and the close refusal are built; nothing of W2 is left (2026-12-13, branch pb7074-twice)

**Landed on branch pb7074-twice** (the four items the 2026-12-12 note left open):

1. **A host hung twice in one test, and a host that died twice, are RED — UNJUDGED TWICE.**
   - A red host that the watchdog did not kill and whose log carries vstest's abort line DIED (`gate_legs.host_died`).
     Alone, that is `NOT RUN [host-died]`, an ENVIRONMENT cause.
   - The carry hands every hang and death forward at every shared key (`Carry.hung`, `Carry.died`, `hang_names`), and
     `Gate._twice` reds the second one on a clean host.
   - A preflight hang or death ends the gate (`Gate._lost`).
2. **A second run that is host-exhausted counts for nothing.**
   - HUNG folds to UNJUDGED: the same train is gated again in the same worktree, and a first hang is never bisected.
   - After GATE_TRIES gates with no verdict, `regate` holds the train one HOLD_MIN (`held`) and then gates it again.
     The train is kept.
   - `train.locate` starts a red that names no check at the bisection.
3. **The held release is told once and printed.**
   - `journal_unobserved` writes one `unobserved` event per case: both runs with their host readings, and the members.
   - `hold_release` sends ONE notice per held read and waits in GREEN (now a waiting phase) until an open defect names
     each case.
   - `lane_health` prints ⛔ with the case and its evidence while the held notice stands (`held_key`), and does not
     count it as stalled.
4. **The close refusal.**
   - The journal of unobserved cases is the train journals' `unobserved` events (`train_state.unobserved_events`);
     there is no second file. `work.py` reads it through `train_state` alone, which is a declared code read
     (`scripts/lane_classification.py`): a compiler test imports `work.py`.
   - `work.unobserved_since_fix` refuses a closed `flaky_cases` defect when one of its cases was unobserved in a train
     whose base carries the commit that closed the note (`close_commit`).

**Sites (this landing):** `scripts/gate.py` (`Gate._gate`, `Gate._tested`, `Gate._verdict`, `Gate._lost`, `Gate._hangs`, `Gate._deaths`, `Gate._twice`, `Gate._host_judgement`, `Gate._record`), `scripts/gate_verdict.py` (`host_case`, `NOT_RUN_CAUSES`, `HostRun`, `Outcome`), `scripts/gate_legs.py` (`HOST_DIED`, `host_died`, `read_preflight`, `Legs.run_hosts`, `Legs.exclusive`, `Legs.preflight`), `scripts/gate_reuse.py` (`Carry`, `hang_names`, `PassCarry.carry`), `scripts/gate_fake_host.py` (`NO_TEST_STACKS`, `died_log`, `FakeHost.sample_stacks`, `FakeHost._planted_host`), `scripts/gate_watchdog.py` (`module_paths`), `scripts/orchestrator/train_state.py` (`LANES`, `READ_PHASE`, `WITHIN`, `State`, `fold`, `unobserved_events`, `unobserved_line`), `scripts/orchestrator/train_lane.py` (`lane_dir`, `Effects`, `PHASE_EFFECTS`, `WAITING`, `read_gate`, `ensure_released`, `journal_unobserved`, `held_key`, `hold_release`, `read_control`, `locate`, `search`, `regate`, `ensure_marked`, `gate_outcome`, `host_reading`, `unfiled_flakes`, `real_effects`), `scripts/orchestrator/train.py` (`locate`, `bisect_next`), `scripts/orchestrator/lane_health.py` (`Health`, `account_health`, `lines`), `scripts/orchestrator/lane_replay.py` (`World`, `SCENARIOS`, `world`, `incident`, `kept`), `scripts/spec/work.py` (`flaky_cases_shape`, `close_commit`, `unobserved_since_fix`, `register_problems`), `scripts/lane_classification.py` (`CLASSIFICATION`), `docs/rearchitecture/DESIGN-landing-pipeline.md` (§3.1, §7.2, §10, §11, §12), `docs/rearchitecture/DESIGN-test-build-ci.md` (§3.14.3, §3.14.16), `docs/rearchitecture/DESIGN-orchestrator-loop.md` (§17.6)

**Witnesses:**

- Gate:
  - `test_verdicts.py` `case_13_the_host_death_of_train_20261129T182540Z_is_unjudged_and_red_only_the_second_time`.
  - `test_hang.py` `case_06_a_host_hung_again_in_a_test_the_first_hang_named_is_unjudged_twice` and
    `case_07_the_preflight_hang_of_train_20261208T121621Z_twice_is_unjudged_twice`. Each case includes the gate after
    the hold on a clean host.
  - `test_preflight.py` `case_07_a_preflight_host_that_breaks_records_nothing`.
- Train lane (`test_train_lane.py`):
  - `case_077_a_hang_is_gated_again_in_the_same_worktree_and_never_searched`
  - `case_078_a_hang_again_in_the_same_test_is_red_and_searched_from_the_base_s_gate`
  - `case_079_a_hang_that_comes_back_in_another_test_holds_the_train_and_keeps_it`
  - `case_106_a_green_from_a_second_observation_waits_for_its_defect`
  - `case_107_a_held_release_journals_its_evidence_is_told_once_and_waits_for_its_defect`
- `test_lane_health.py` `case_027_a_held_release_prints_its_case_and_evidence_and_is_no_stall`.
- `test_work.py` `case_27_a_closed_flaky_defect_is_refused_while_its_case_goes_unobserved_since_its_fix`.
- Replays, in `scripts/orchestrator/testdata/lane_replay/`, held by `test_lane_replay.py`:
  - `hang-twice-in-one-test-20261208T121621Z.json`
  - `host-died-twice-20261129T182540Z.json`
  - `exhausted-second-run-held-20261205T001210Z.json`
  - `green-held-for-its-defect-20261203T021901Z.json`

**Left:** no code of W2. The acceptance figure can only be read after the landing, over seven days of trains:
`lane_measure.py`, gates RED whose every failed case is a non-observation, from 31 (26.7 gate-hours, PB7073's
measurement) to the UNJUDGED TWICE reds alone; trains released over an unobserved case with no defect, 0. On the
recorded incidents the replays give:

- the two deaths read as RED and members named are one NOT RUN each, then a second observation;
- the preflight hang bisected at once is gated again in its own worktree;
- the exhausted second run that was shelved is one hold and the same train gated again.
