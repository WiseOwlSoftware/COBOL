# PB7161 — a MAIN RED record that moves with main keeps only the checks still main's

**The defect.** `train_lane.main_red_stands` moved a MAIN RED record to a newer `origin/main` with every check it held
as soon as one of them failed there (or after PROBE_TRIES probes that observed nothing). A check that passed at the new
head, or that the new head no longer has (ABSENT), stayed in the record. The record then said `main` was red on checks
it is not red on: the lane's line and `lane_health` printed them, a finisher job started from the record later was
briefed on them, and the train of the fix carried them in `fixes`, so a red of that train on one of them named the fix
at once as "did not fix it" though `main` itself passes it. The record also kept only a try count (`tries`), so a check
one probe at the new head observed was asked again by the next probe, and an answer the next probe did not give was
lost.

**What is built.** On branch `pb7161-search-reads-absent`.

- `train_lane.main_red_stands` keeps each answered probe of the new head in the record (`probes`, each shaped as the
  search's probes are) and reads them with the search's reader of repeated probes, `train.observed`. A check passing or
  ABSENT there is not `main`'s red; one no probe there observed is asked again, alone, PROBE_TRIES times in all. The
  record clears when no check is left red there. Once a check fails there, or no check is left to ask, the record moves
  its base to the new head with only the checks still `main`'s: each one failing there and each one no probe there
  observed (nothing was learned of it). A check passing or ABSENT there leaves the record. The move is journaled as a
  new lane event, `main-red-moved` (`was`, `base`, `checks` kept, `left` {check: PASS|ABSENT}, `unobserved`), and the
  lane's line says what stays and what left. The record's `tries` is gone: the probes count the tries.
- `train_lane.probes_at`: the record's probes at one head, for the decision and for the evidence.
- `train_lane.main_red_evidence` ends with the record's own probes of the base it moved to, so a job started after a
  move is briefed on the probe that kept each of its checks. `review_lane.main_prompt` says so in its header.
- Docs: DESIGN-landing-pipeline.md section 4.1 (the record's probes, the move's rule and event, the evidence, and what
  a finisher job already started on the wider set sees); `train_lane.py`'s module doc and `main_red_stands`;
  `train.py`'s comment on the answers; `train_state.lane_event`'s list of lane events.
- Fixtures: the planted records of `test_train_lane.py`, `test_main_red.py` and `lane_replay.World` lose `tries`.

**The readers of the narrowed record.**

- `jobs.main_red` reads the record's `job`, base and whether it names a check: a record that narrows keeps its `job`
  until the fix has gone to main, so the job already started on the wider set keeps the red (WAIT, CLOSE, RIDES), and
  no second job starts. Once the fix has gone to main and a check still fails, the record drops the job as before, and
  the new job is started on the narrowed checks.
- `review_lane.main_start` starts a job only at START, and `start_main` writes its brief from the record as it stands:
  the narrowed checks, and the evidence ending on the probe of the new base.
- `jobs.main_subjects` and `jobs.main_report` read the job record alone (its head, the base it started from, its tip,
  the note it filed); the report names that base and no check, so nothing in it is falsified by a narrowing.
- The health line (`lane_health`) and the lane's waiting line print the record's checks: the narrowed ones.
- The planner's `fixes` (the train of the fix) carries the narrowed checks, so only a check still in the record names
  the fix at once when that train fails it.
- **A running finisher job sees nothing of the narrowing.** Its brief was written once, at its start, and a resume
  reads the same file again (`jobs.preamble` above it); it names the wider set at the base its branch was made from,
  where each of those checks still fails, so its work stays true of its own branch. Work it spends on a check that left
  the record is at worst redundant; if its fix conflicts with the one that went to main, the train's selection turns
  the branch back stale and the turn-back finisher merges main.

**The proof.**

- `python E:/Temp/claude/s/640307050474/scratchpad/fleet/q.py pb7161 -- python scripts/self_tests.py --only` with
  train_lane/test_train_lane.py, lane_replay/test_lane_replay.py, jobs/test_main_red.py,
  lane_health/test_lane_health.py and train/test_train.py, at this tree: `=== SELF-TESTS: GREEN — 5 ran in 194s ===`.
  The replays are `test_train_lane.py` case_0650 (a record of four checks moves with K still failing, P passing, A
  absent and U unobserved: it keeps K and U, its event names P and A with their answers, the finisher job started
  on the four keeps the red, the evidence ends on the probe of the new base, the fix's train carries K and U, and
  the next head is asked K and U alone) and case_0651 (a check one probe observed is not asked again; one two
  probes could not observe stays).
- The same replays on the lane of `27db98b679`, the branch's previous head (its `train_lane.py` checked out over
  `8d8444d6eb`, the tests the branch's; then put back, the tree clean), through the same command with
  train_lane/test_train_lane.py: `=== SELF-TESTS: RED — 1 of 1 failed ===`, `FAIL (111 cases, 420 expectations, 2
  failed)`: case_0650 and case_0651, every other case passing. case_0650 got the record moved with all four checks and
  no `main-red-moved` event, the evidence ending on the original base's probe, the fix's train carrying all four, and
  the next head asked all four; case_0651 got the probes at the new head asking `[P, U]` twice, the record moved with
  both, and the next head asked both.
