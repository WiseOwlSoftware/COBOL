# PB7074: UNOBSERVED and UNJUDGED TWICE are built; the hang and host-death arms are still open (2026-12-12, wave 20262477 group B)

**Landed on branch w20262477b-gate.**

- **The UNOBSERVED class.** `Gate._unobserved` handles a failed case whose text carries `HarnessNonObservationException`
  (`gate.UNOBSERVED_MARK`) when no host-resource signature took it. A host whose every failed case is one, with a trx
  that explains its red, is no test red. Alone, the verdict is `NOT RUN [unobserved]` (exit 2, a new ENVIRONMENT cause
  in `gate_verdict.NOT_RUN_CAUSES`). Beside a test red, the gate is RED and keeps the cases apart in the record's
  `unobserved` map.
- **The second observation.** The train lane already answers a NOT RUN with `no_verdict`, which gates the same tree
  again in the same worktree, so `train_lane.py`'s state machine is unchanged. The pass carry runs only the unobserved
  cases and hands the first run's map forward (`Carry.unobserved`, the record's `unobserved_before`). A case unobserved
  in both runs, on a host with no resource signature, is `RED — UNJUDGED TWICE` (`Gate._twice`). A second run that is
  host-exhausted stays NOT RUN [host-exhausted].
- **The release rule.** A GREEN that observed and passed such a case records it in `observed_again`.
  `train_lane.gate_outcome` (the verdict reading) holds the train in its gate state, saying `release HELD` and naming
  the case (`unfiled_flakes`). The hold lasts until an open defect names the case in `flaky_cases` (`work.flaky_cases_shape`,
  `work.open_flaky_cases`) in the lane's register or the train's.
- **Witnesses:**
  - Gate self-test `case_12` (test_verdicts.py): alone; beside a genuine red; twice; observed and passed the second
    time; a host-exhausted second run.
  - `test_train_lane.py` `case_106`: NOT RUN [unobserved] is no verdict; GREEN held; an open defect releases it; a
    landed one does not.
  - `test_work.py` `case_26`.

**Still open (this note stays `open`):**

1. A host HUNG again in a test the first hang named, and a host that died again, are not yet UNJUDGED TWICE. The record
   holds the `hung` list, but `Carry` does not hand it forward yet.
2. A second run that is host-exhausted does not yet hold-and-regate the same train. `no_verdict` shelves it after
   `GATE_TRIES` like any no-verdict, and `on_hung` still bisects a first HUNG. Both are the train lane's state machine,
   which group A of wave 20262477 rewrites; they wait for that rewrite.
3. The held release is said on every tick (`say`). The ⛔ in `lane_health` and the one notice to the account's lane are
   not built.
4. `work.py check` does not yet refuse closing a `flaky_cases` defect while the journal shows the case unobserved since
   its fix landed. The journal of unobserved cases (section 3.1) does not exist yet.

**Sites (this landing):** `scripts/gate.py` (`Gate._verdict`, `Gate._unobserved`, `Gate._twice`, `Gate._unobserved_words`, `Gate._host_judgement`, `Gate._record`, `Gate._gate`), `scripts/gate_verdict.py` (`Outcome`, `NOT_RUN_CAUSES`), `scripts/gate_reuse.py` (`Carry`, `PassCarry.carry`), `scripts/gate_fake_host.py` (`FakeHost._exhaustion`), `scripts/orchestrator/train_lane.py` (`gate_outcome`, `unfiled_flakes`), `scripts/spec/work.py` (`flaky_cases_shape`, `open_flaky_cases`, `register_problems`), `scripts/selftests/gate/test_verdicts.py` (`case_12_a_non_observation_is_unjudged_and_red_only_the_second_time`), `scripts/selftests/orchestrator/train_lane/test_train_lane.py` (`case_106_a_green_from_a_second_observation_waits_for_its_defect`), `scripts/selftests/spec/work/test_work.py` (`case_26_flaky_cases_name_cases_on_a_defect`), `docs/rearchitecture/DESIGN-test-build-ci.md` (§3.14.3), `docs/rearchitecture/DESIGN-landing-pipeline.md` (§0)
