## Every branch that is not parked has an owner step: TURNED BACK, HELD, the `decide` unit's job, the finisher's return (PB7080, PB7117)

What the W9 builder left (kb/Work PB7080, `2026-12-13-left.md`) and the turned-back branch of PB7117, built from
DESIGN-landing-pipeline.md sections 7.2, 7.4, 7.5 and 8, each part replaying a recorded incident as a self-test that
fails on the code before it, with a CONTROL arm showing the old reading.

**TURNED BACK (7.2, 7.4, 8.3).** In 72 hours the train lane turned 13 branches back 14 times, and the survey read each
one DECISION once idle, nobody's. A READY report a lane turned SPLIT under one of the four turn-back headings
(`reports.TURN_BACKS`, written only by `train.turn_split`) now reads TURNED BACK; the review lane starts one finisher job
per turn-back from the lane's own record (the report's turn-back section, and the conflict brief for a merge conflict);
the landing lane closes the job's DONE at the tip READY and ungated, for the next train; past the 240 minute deadline
the job's recovery, then PARKED. The planner neither plans nor counts it. Replays: train 20261213T005509Z's member
dropped at the build and train 20261213T013219Z's named red member (`jobs/test_turn_back.py`).

**HELD (7.5).** `prefer` ranked two branches carrying one note, but nothing held the loser: in the recorded abandon
(decision-class-20261212) finishers were sent onto the branch with no report and no gate while the reviewed, gated one
waited. The survey now holds every carrier the best unparked one outranks (`landing_states.holds`), every starter asks
`held`, the landing lane records each hold and abandons the held branch through its one writer (`land_lane.abandon`,
both evidence rows) once the winner or its note lands, and a winner parked or abandoned first releases it
(`landing_states/test_held.py`). The replay found the lane's step writing into directories it never created.

**The `decide` unit (7.5, 8.3).** It is given PARKED rows only (`parked` on every survey row): a finished branch whose
tip is past its report's head is the landing lane's close (the dead conflict finisher's branch, one merge commit past
its head, which the chooser gave a `decide` unit before). Its FINISH is `jobs.py decide <branch> --brief F`, a job the
lane registers only for a parked branch with a report naming its head; the job has the branch, IN FLIGHT, until the
lane closes its DONE once (gated and DONE, or READY when turned back), and the chooser reads the job records itself, so
the row a unit just answered is no longer put to the operator (`jobs/test_decide.py`). Its ABANDON is the lane's writer.

**The finisher's return (8.3).** The finisher brief, the `cobol-finisher` definition, MANDATORY-PRACTICES P2 and the
workstream skill no longer tell a finisher to write the report's header: it returns through `jobs.py finish`, and at
its turn cap with its gate running it pushes and returns DONE while the landing lane waits for that gate.

**The review's findings (Part A).** A FINISH that pushed past the report's head and ended BLOCKED had its tip closed
DONE with an older finisher's prose: a branch whose newest finisher job ended short of DONE is now closed for nobody
and read parked, and a close writes only the prose of the job it answers. A hold recorded while its branch was unheld
let that branch win the next survey, and three surveys left two branches holding each other: a recorded branch cannot
win. A branch a live job has is never held or abandoned under its agent; the queue watch re-queues no held branch. A
RED gate at the lane's close registered a job with no command that nobody started: it is a `red-gate` finisher job with
the lane's record of the red cases, the review lane starts any registered job its registrar did not start within two
minutes, and a second red parks the branch. A turned-back branch with no worktree is parked, said; the third turn-back
of one report parks it; an undecodable report byte or a vanished heading no longer ends the review tick. The enqueue
unit's finisher of a landing stop is a job (role `stop`).

**Shelved trains and their own commits (PB7117, PB7131).** Three train branches whose reports were shelved at enqueue
read DECISION, nobody's: a train whose report is shelved now reads SHELVED and the housekeeping deletes its branch. But
train 20261213T002418Z, parked, held five commits its finishers made after its build that were on no member's branch:
a park now turns back each member that takes such commits (`## Train PARKED`: one member merges the train's branch,
several cherry-pick the commits that change their paths), before the report is shelved, and the train's branch is kept
until no member's report takes them (`train/test_train.py`).
