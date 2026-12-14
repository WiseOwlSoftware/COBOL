# PB7139 — the unfinished part: no planner arm reads a branch a hand integration carries

**What changed.** `plan_wave.plan_held` keeps a carried branch off every arm with ONE test, before them all. It
replaces the per-arm FINDINGS check of the first round. Each note the branch holds waits with one line:
`<branch>: contained in integration-<slug> (a hand integration), which lands it and answers what it owes`. These notes
are the ones whose newest report is the branch's (minus a note its finished report never started, the predicate arm 1
now shares, `unstarted`) and the ones its commit subjects name that no live branch's report decides. The branch leaves
`s.unlanded`. `landing_states.carried_why` is the one wording shared by the train lane and the planner.
`docs/rearchitecture/DESIGN-landing-pipeline.md` section 6.2 says this, and says in one sentence why a TURNED BACK,
STOPPED or BOUNCED part keeps its own finisher.

**The arms, and what each did for a carried part before this test.** These are the arms of the `plan_held` loop:
- A finished report's never-started note: released to the cluster arms, which stays (the note is not the branch's).
- FINDINGS on an owned branch: never fired, because `owned` excludes a carried row.
- A FINDINGS stamp older than the tip: waited, with a line naming a reviewer that is never sent.
- FINDINGS the review lane answers: never fired, because a carried row has no lane findings file.
- FINDINGS at the tip: kept off by the first round's per-arm check.
- FINDINGS a reported carrier's CLEAN review answers, a gate RUNNING, TURNED BACK: each waited.
- SPLIT, NOT STARTED or gate ENDED: **planned a finisher**, or a rider on a replaying branch's finisher.
- A finished report on an unlanded branch: listed as awaiting landing ("an `enqueue` unit first").

Beside the loop:
- The unlanded-branch arm of `plan_finishers`, for notes a branch's commits name with no report deciding them (such as
  commits past a finished report's head): **planned a finisher**.
- The judgment list (`unlanded_without_note`): **listed** a carried branch that names no open note.
- The unit holds: waited.

**Witness.** `test_planner.py`:
- case_030b: a FINDINGS part.
- case_030c: a SPLIT part, and a DONE part whose tip is one commit past its head, that commit naming an open note.

Each case reads the parts through the real `prune_worktrees.contained`:
- carried: nothing planned, nothing awaiting, one line per note;
- CONTROL (no integration read): the SPLIT finisher and the past-head finisher are both planned;
- abandoned by the landing lane's record: both are planned again.

Through the heavy-run queue, `python scripts/self_tests.py --only scripts/prune_worktrees.py
scripts/selftests/orchestrator/landing_states/test_landing_states.py
scripts/selftests/orchestrator/landing_states/test_held.py scripts/selftests/orchestrator/train_lane/test_train_lane.py
scripts/selftests/orchestrator/plan_wave/test_planner.py scripts/selftests/orchestrator/plan_wave/test_plannable.py
scripts/selftests/orchestrator/next_unit/test_plannable.py`: `=== SELF-TESTS: GREEN — 7 ran in 150s ===`.

**Left, and why.** The landing lane's `close_tip` reads no integration. `jobs.subjects` skips a foreign row, a row
`landing_states.held` names, an unfinished report and a job that ended short, and does not read the state of a finished
row. So a carried part whose tip is past its finished report's head is still published, gated when no GREEN gate covers
it, and has its report written at the tip: a gate for a branch the integration lands. There are two fixes. One is a
check in `subjects`. The other answers "carried" inside `landing_states.held`, the question every starter already asks,
so every starter keeps such a branch off with one test. The second changes eight callers' meaning of `held` and is the
briefing session's decision.
