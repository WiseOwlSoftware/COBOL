## A red member the survey holds is marked from the train's record, and its finisher job starts when the hold ends

A red train's search names the member whose merge fails a check, and the train lane's LOCATED step turns that member's
report SPLIT under `## Train gate RED` so the review lane's finisher job starts for the branch (kb/Work PB7140). The step
(`train_lane.ensure_marked`) asked the list the lane starts work from, which the rule of evidence filters
(`train_lane.offered`, DESIGN-landing-pipeline.md 5.2 and 7.5), whether the member was still a READY branch. A member the landing
survey read HELD at that tick was passed over: its report stayed READY, no turn-back stood for a job to answer, the
journal said `marked ... skipped="no longer READY: its newer tip rides a later train"` (false for it), and the branch
rode the next train again at the same red tip once its hold ended.

One list answered two questions. `ready` says which branches the lane may start work on, and HELD means no agent, no
gate and no train. The mark asks whether this is the report the train gated, a fact of the train's own record: a mark
starts nothing, so the hold has no say in it. The new effect `Effects.markable(branch, tip)` asks `train.ready_branches`'
own reading of the reports, before the survey's hold weighs any branch, whether `branch` is a READY branch at the tip the
train merged (`State.members`), and `ensure_marked` marks every named member it answers yes for, a held one included. The
review lane starts no job for a HELD row, and the job starts when the hold ends and the survey reads the branch TURNED
BACK. A member READY at another tip than the one the train merged is passed over too (a newer report covers a new tip that
no gate saw), where the old test marked it. The journaled skip names its reasons. `PHASE_EFFECTS[LOCATED]` names
`markable` where it named `ready`; `lane_replay`'s planted world answers it.

A hand integration's carry (section 6.2) is the one reading of the survey that stops a mark. The carry takes only DECISION,
READY and WAITING FOR REVIEW rows, so a mark would turn the carried branch into a TURNED BACK one, which no integration
carries, and the review lane would start a finisher job for a branch the operator's integration lands. `markable` asks the
survey's one reader of the carry (`landing_states.integration_carried`), the member is journaled as skipped, and it rides
again as a READY branch should the integration be abandoned.

DESIGN-landing-pipeline.md writes the rule in section 4 (after the search), 6.2 (the carry), the LOCATED row of 7.2 and the
hold's starters in 7.5. DESIGN-orchestrator-loop.md 17.7 gave a member dropped under `## Train audits RED` to the planner
(the planner schedules its finisher); the lane's turn-back finisher job answers it, as it answers each of
`reports.TURN_BACKS` (7.4), and 17.6's sentence on the mark says what the code does.

Replay: `test_train_lane.py` `case_0900` (planted effects) and `case_0901` (the real `ready`, `markable` and mark over a
scratch repository, its reports and a planted survey holding the member) turn the held red member back once, and pass over
a member READY at a newer tip, one that landed and one a hand integration carries. On the base code (`38b298783a`) with
these case files the held member is skipped: `case_0900` wants it marked and reads it skipped, and `case_0901` reads its
report still READY and the `marked` event a skip (4 of its expectations fail, the newer-tip control's newer report turned
SPLIT among them). `test_held.py` `case_025` pins the other half and passes on the base as on the branch: the held
turned-back branch starts no finisher job, and the winner parked, the survey reads it TURNED BACK and the review lane
starts its one job.

Left (kb/Work PB7140): the halves' subset (`next_subset`) still reads the starters' list, so a held member ends the search
naming nobody under a reason that omits the hold; the stamp's red mark of a held branch still waits for the hold's end
(5.2).
