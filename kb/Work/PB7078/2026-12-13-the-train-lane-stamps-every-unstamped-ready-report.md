## The train lane stamps every unstamped READY report; READY for a train requires the stamp

Built on branch `pb7078-lane-stamp` per DESIGN-landing-pipeline.md section 5.2 (with 5.1, 7.1-7.4, 8.2, 9.1, 10 and 11).
It finishes what the 2026-12-12 finding left: `Report.ready` requires the stamp in the same change as the lane's stamp.

**What is built.**
- **One predicate.** `Report.ready` is READY and stamped at the HEAD; `Report.unstamped` is READY with no stamp there.
  Every reader of readiness reads the two through `train._readiness`. No train carries an unstamped report:
  `ready_branches` refuses it as `train.UNSTAMPED`, and the planner counts only stamped members.
- **The lane stamps.** Each tick runs `read_stamps` (the read-back; it starts nothing, so an observing tick may run it)
  and `ensure_stamps` before the train steps. A round per branch and HEAD, in one journal per branch (`stamps/`), works
  as follows:
  - `ready.launch` starts `ready.py stamp` detached, then the lane journals `stamping` with the pid.
  - The stamp is read back later: GREEN gives `stamped-by-lane`, and the branch is planned in the same tick.
  - RED gives `stamp-red`, and the report turns SPLIT under `## Ready stamp RED at <head12>` with the reds and the red
    audits' findings.
  - A death, a REFUSED answer, or a WRITTEN answer that left no stamp starts it again. After STAMP_TRIES (2) stamps the
    round is PARKED and its account told once.
- **Where a stamp runs.** `ready.lane_stamp` runs in the branch's worktree under a `train` lease (a live lease is waited
  for) and in a `landing` gate slot taken after the HEAD is proved. If the branch's worktree cannot prove the HEAD, it
  runs in the account's stamp worktree, `lane-stamp-<account>`. The answer file is written whole.
- **Seen as such.** The survey reads the rounds:
  - a branch being stamped is READY, the lane's work;
  - a PARKED stamp is a DECISION with its reason;
  - the lane's probe and stamp worktrees (`lane_worktree`) read IN FLIGHT, never a DECISION, so no `decide` unit is spent
    on them.

  `lane_health` prints `N stamping` (never a stall). It prints ⛔ for a stamp parked in the window and for a stopped
  driver while a stamp runs. The stamps' faults count as faults.

**Sites:**
- `scripts/orchestrator/reports.py` (`Report.ready`, `Report.unstamped`, `IndexedReport`, `report_index`)
- `scripts/orchestrator/train.py` (`UNSTAMPED`, `ready_branches`, `unstamped_branches`, `_readiness`, `waiting_ready`,
  `STAMP_RED_SECTION`)
- `scripts/orchestrator/ready.py` (`Unfit`, `Red`, `run_check`, `audit_findings`, `proved_head`, `stamp`, `Host`,
  `real_host`, `lane_stamp`, `launch`, `answer`, `main`)
- `scripts/orchestrator/train_state.py` (`STAMPS`, `STAMP_ENTERS`, `EVENTS`, `Stamp`, `stamp_slug`, `stamp_path`,
  `fold_stamp`, `stamp_journals`, `stamps`)
- `scripts/orchestrator/train_lane.py` (`LANE_WORKTREE_USES`, `lane_worktree`, `lane_worktree_use`, `STARTED_BY`,
  `Effects`, `PHASE_EFFECTS`, `step`, `read_stamps`, `read_stamp`, `ensure_stamps`, `ensure_stamp`, `start_stamp`,
  `park_stamp`, `notify_parked`, `_stamp_guarded`, `STAMP_STEPS`, `stamp_rounds`, `real_effects`, `status`)
- `scripts/orchestrator/lane_health.py` (`LANE_FAULTS`, `Health`, `account_health`, `lines`)
- `scripts/prune_worktrees.py` (`lifecycle`, `survey`)
- `scripts/selftests/orchestrator/land_lane/fixtures.py` (`TrainStop`: a train's member reports are stamped at their HEAD)
- `scripts/orchestrator/lane_replay.py` (`World`, `World.phase`, `World.pending`, `World.outcome`, `World.fault_runs`,
  `SCENARIOS`, `world`, `incident`, `stamped_as_expected`) and six incidents under `testdata/lane_replay/stamp-*.json`
- the three prompts that state READY's rule:
  - `.claude/agents/cobol-implementer.md` (step 8)
  - `.claude/skills/workstream/templates/dispatch-spec-implementer.md` (the gate paragraph)
  - `.claude/skills/workstream/templates/implementer-report-template.md` (Status)
- `docs/rearchitecture/DESIGN-landing-pipeline.md` (§5.2, §7.1, §7.4, §9.1, §10, §11)

**Witness tests:**
- `test_train.py`: `case_010`, `case_040`, `case_050`, `case_090`
- `test_owner.py`
- `test_ready.py`: `case_f` to `case_k`
- `test_train_lane.py`: `case_120`, `case_150`, `case_200` to `case_235`
- `test_lane_health.py`: `case_027`
- `test_lane_replay.py`: the incidents and the sweep over the two stamp rows

The incidents:
- `stamp-red-refused-generation-20261213T013219Z` replays the two members whose refused trees cost trains
  20261213T013219Z and 20261213T035157Z five bisection gates. It uses their recorded audit blocks: both stamps RED, both
  reports SPLIT with the refusal, the train planned with the other two, and 0 attribution gates.
- The old unstamped READY reports are stamped, then carried.
- A stamp dies once, then twice.
- The tree moves during the stamp.
- A kill comes after a stamp's start, and another before its read-back.

**Left, and why.**
- **The drift stage's wall time on the health line (the design's sections 5.1 and 10).** `lane_health` is meant to print the stage's median wall
  time, with ⛔ past 6 minutes, but it does not. The gate prints the stage's classes (`Legs.preflight`), not the stage's
  own wall time: the stage runs in the same preflight hosts as the declared classes. So two pieces are missing:
  - a record of the stage's minutes per gate;
  - `lane_measure` and `lane_health` reading that record.

  This brief limited `lane_health` to the stamp's figures, so the note stays `half` until that figure lands.
- **The design's status table (section 0).** Its W5 row still says the lane's stamp is left. That table is the planner's to update.

**Acceptance.** It is read after the landing.
- READY reports with no stamp reaching a train: 0. `ready_branches` refuses every one.
- Bisection gates spent on a member whose own tree fails the audits: 5 before (trains 20261213T013219Z and
  20261213T035157Z); 0 after, as in the replay.
- On 2026-12-13 the live reports held 307 READY reports, none stamped. Seven of their branches were READY at their tips;
  each should be stamped within a tick of the landing and carried by the next train.
- Drift-class reds after the population (the 2026-12-12 finding): 23 gates (11.3 h) before, 0 after except the excluded
  class.
