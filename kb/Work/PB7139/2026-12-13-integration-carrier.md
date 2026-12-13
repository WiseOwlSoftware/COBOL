# PB7139 — built: a hand integration is a carrier from the moment its branch exists, in every state

**What landed.**
- `scripts/orchestrator/landing_states.py` (`INTEGRATION_PREFIX`, `integration`, `integration_carried`, `_field`,
  `held`, `STATES`): the prefix; the one test of a name (the local branch, or origin's copy the survey names
  `origin/<branch>`; a bare `integration-` is none); the reader of the survey rows an integration carries; `held` reads
  rows through the same accessor; READY's exit names a hand integration.
- `scripts/prune_worktrees.py` (`contained`): an integration's row with a tip, its content not on main and no abandon
  record (`abandon_records` over kb/Work and the landing lane's records, read only while an integration stands) carries,
  in every state, every `CARRIED_STATES` candidate (never a dirty one) whose tip its tip contains, its own commit
  included unless the candidate is another integration. Order, first match wins: a carrier a report names, a train
  listing the READY branch, an integration, the replay arm. The carried row's line:
  `contained in integration-<slug> (a hand integration, <its state>), which lands it; ...`. (the module docstring):
  the IN FLIGHT and READY states name a hand integration.
- `scripts/orchestrator/train_lane.py` (`unheld`, the one filter of the lane's `ready` and `unstamped` lists): a READY
  branch the landing tick's survey reads integration-carried rides no train and gets no stamp, said once per tick as
  `train lane: <branch>: rides no train: contained in integration-<slug> (a hand integration), which lands it`. A
  stamp already running when the branch became carried is read back by the path a held branch's takes
  (`ensure_stamps`); no path is added.
- `scripts/orchestrator/plan_wave.py` (`PlanState.integration_carried`, `plan_held`, `plan`, `plan_main`): the FINDINGS
  arm plans no finisher for a branch with FINDINGS at its tip that an integration carries, read as `unheld` reads it
  (`landing_states.integration_carried`, here over the planner's own survey); the note waits with
  `<branch>: review FINDINGS at its tip; integration-<slug> carries it and answers them`.
- `docs/rearchitecture/DESIGN-landing-pipeline.md` section 6.2 (new: what a hand integration is, its name, what the
  survey reads and the lanes do, the stamp, what the integration answers, the operator's hold on an idle one, its
  release) and section 7.4 (the READY paragraph and both READY rows' exits).

**Witness tests.**
- `scripts/prune_worktrees.py --self-test`, the replay of the incident's graph (a real scratch repository through the
  real `survey`, then `train.ready_branches` and `train_lane.unheld` over the survey file it writes, as
  `train_lane.real_effects`' `ready` composes them): READY `w20262477c-pins`, READY `w20262477a-member`, the held
  `train-20261213T182238Z` (DONE, a FINDINGS stamp at an older head, its finisher's commit past it, its member listed)
  and `integration-all` merging pins and the train.
  - THE TAKE (the integration fresh, no report): pins and the train read IN FLIGHT carried by `integration-all`, the
    member carried by the train; the train lane offers nothing and says why. CONTROL (no name declaring an
    integration, the reading before this change): pins READY and offered a train; the train WAITING FOR REVIEW.
  - THE IDLE CARRIER (every branch idle 14 h; with no report, then with a status-less report naming it): the
    integration reads DECISION and still carries both; nothing offered. CONTROL: pins READY and offered, the train
    WAITING FOR REVIEW, "one cobol-reviewer reviews it".
  - THE CONTROL (the same graph as `acct1-pipeline-all`, report-less): carries nothing; pins offered.
  - THE RELEASE: abandoned by the landing lane's record (its row `ABANDONED (...)`), then by a kb/Work note's line:
    pins READY and offered, the train WAITING FOR REVIEW; merged into main: all four LANDED, nothing offered.
- `scripts/selftests/orchestrator/landing_states/test_landing_states.py` case_050: the name test (local, `origin/`, a
  bare prefix, other names) and `integration_carried` over the lanes' row dicts and the survey's own `Row`.
- `scripts/selftests/orchestrator/train_lane/test_train_lane.py` case_252, through `_stamp_kept_off` (shared with
  case_250, the held branch): the real `real_effects` over a real report, branch and survey file, the stamp planted.
  Carried (`IN FLIGHT`, carrier `integration-all`): no stamp started, the line said once in a tick that read the list
  twice; abandoned (the survey reads it READY): the stamp starts at its tip; carried again while the stamp answers
  RED: the round read back RED and unmarked; abandoned again: the report turned back under the stamp's heading.
- `scripts/selftests/orchestrator/plan_wave/test_planner.py` case_030b: PB79's branch, FINDINGS at its tip, merged into
  `integration-all` (DECISION), read through the real `prune_worktrees.contained` and `owned`: IN FLIGHT, carried; no
  finisher, the note waiting with the line above. CONTROL (no integration read, the planner before this change): the
  finisher is planned. Abandoned by the landing lane's record: DECISION again and the finisher planned.
- At `d42494a58b`, through the heavy-run queue, `python scripts/self_tests.py --only scripts/prune_worktrees.py
  scripts/selftests/orchestrator/landing_states/test_landing_states.py
  scripts/selftests/orchestrator/landing_states/test_held.py scripts/selftests/orchestrator/owner/test_owner.py`:
  `=== SELF-TESTS: GREEN — 4 ran in 231s ===` (`prune_worktrees.py --self-test` GREEN in 215.0 s; the other three
  also green with the clock moved forward 400 days). `python scripts/spec/work.py check`: `6125 work items, all
  well-formed`.
- After the merge of the integration's head and the stamp and planner rules, through the heavy-run queue,
  `python scripts/self_tests.py --only scripts/prune_worktrees.py
  scripts/selftests/orchestrator/landing_states/test_landing_states.py
  scripts/selftests/orchestrator/landing_states/test_held.py scripts/selftests/orchestrator/train_lane/test_train_lane.py
  scripts/selftests/orchestrator/plan_wave/test_planner.py scripts/selftests/orchestrator/plan_wave/test_plannable.py`:
  `=== SELF-TESTS: GREEN — 6 ran in 212s ===`.

**The acceptance figure.** Over the replay's repository, read with no name declaring an integration (the controls), the
train lane offers the READY branch the integration merged a train of its own in 2 of 2 readings (fresh, idle) and the
held train reads WAITING FOR REVIEW in 2 of 2; read by this change, 0 of 2 and 0 of 2. Abandoned, 1 and 1 again
(both records); landed, 4 of 4 rows LANDED and nothing offered. On the live repository no branch is named
`integration-<slug>` (`git branch -a --list '*integration-*'` lists only `pb7139-integration-carrier`, which
`landing_states.integration` reads as none), so no live row reads differently until an integration is named so.

**The stamp's red at a head.** The worry that a RED stamp of a carried branch would stick at its head does not hold
at the integration's head: `ensure_stamps` acts only on a branch listed at the round's head, so a RED round of a
branch off the list stays RED and unmarked, and the first tick that lists it again turns its report back (case_250 for
a held branch, case_252 for a carried one).

**Left, and why.**
- The live integration `acct1-pipeline-all` is not named `integration-<slug>`: this rule reads it only once the
  operator names an integration so.
- The integration's own idle DECISION is read as any DECISION (section 7.4), ownerless like any branch: the lanes'
  owner steps take it (`parked` gives it to the `decide` unit). An operator who keeps one holds its worktree with the
  operator's hold (section 6.2).
- Carriage covers `CARRIED_STATES` only, as for every carrier: a TURNED BACK, STOPPED or BOUNCED branch inside an
  integration keeps its own finisher.
- Only the planner's FINDINGS arm asks `integration_carried`. Its last arm, which plans the finisher of an unfinished
  report (SPLIT, NOT STARTED, a gate ENDED), reads the reports and `branch_carrier` (finished reported branches
  only), so whether it plans one for an unfinished part an integration carries is not yet replayed.
