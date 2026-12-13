## While MAIN RED stands, the lane's finisher job fixes `main` and its fix is the one train (PB7134)

**The gap.** A red train whose search finds checks failing at its base alone writes `main-red.json` (PB7077). The train
lane then planned no train, told the account "Fix main (--fix-first)" and waited for a person. Section 4 of the landing
design said the lane starts a finisher job for `main` itself, and the jobs of section 8 (PB7080) exist, but nothing
started that job, and the planner would have refused its fix's train as it refused every other.

**The rule (DESIGN-landing-pipeline.md section 4.1).** The MAIN RED paragraph is its own subsection now. One job answers
one red base. Its id is `main-<base12>` and its branch `fix-main-<base12>`, both functions of the base, and it is
registered as an ensure, so two ticks or two accounts' lanes register one job. The other account's lane reads it as
THEIRS and starts none. A record that names no check starts no job and stays the account's. Who has the red is one rule,
`jobs.main_red`, over the record and the job records. Its steps are NONE, START, THEIRS, WAIT, CLOSE, RIDES and PARKED.
The review lane's START reads it, and so do the planner's waiting line and `lane_health`, which prints the job, its state
and its age against `train.main_fix_deadline_min`. The review lane starts the job first of its candidates, in ACT, under
no stop and with the quota line's `go`. It registers the job, then makes the branch from origin/main at the base through
`train.add_worktree`, the creator `train.build` uses too, then starts it. The brief is the lane's own text: the checks as
the probe spells them, the red train's evidence (`train_lane.main_red_evidence`) and the task. The jobs step closes a
DONE READY at the pushed tip, ungated, in the report the close creates (`w0main<base12>-<note>-report.md`). Its account
is the job's and its lead the note the finisher filed; a DONE that filed none is parked. That report carries no stamp,
so the train lane stamps it as it stamps any READY report, and its line says the fix is being stamped. While the record
stands the planner plans only the train whose one member is that branch. It rides alone, asks no partner, and its
`planned` carries `fixes`. Red on the record's checks, the search names it at once with no probe and the fix is turned
back to its finisher. While a train has the fix turned back, the rule reads the turn-back rule from the fix's survey
row: WAIT until its finisher starts, PARKED once that rule parks it. The record names its job and keeps it while main
moves before the fix lands, then clears by its probe when the fix merges. The fix has gone to main when origin/main holds
the commit its newest finisher job was closed at, whichever account's train carried it, so a record that names another
account's job drops it once that fix lands. A parked job, or a fix the turn-back rule parked, is told to the account
once.

**The evidence.** `test_main_red.py` runs the review lane's tick over a planted record and a scratch repository: one job,
its command, its directory, its branch at the base and its brief; a second tick, the other account's lane and a dead
job's resume start none beside it; the close writes the report READY for the job's account, and `train.ready_branches`
reads it; a DONE with no note and a BLOCKED job park; OBSERVE, a stop and the quota line start none.
Its case_011 reads a fix a train turned back: WAIT, then PARKED, and the job records alone when the survey is unread.
`test_train_lane.py` cases 0771 to 0778 cover the planner: the fix alone, nothing beside it, the record cleared and the
waiting branches carried; red on the record's checks, named at once; the record's job kept across a base move and
dropped once the fix went to main; a parked job told once; the fix stamped before its train; a fix the turn-back rule
parked, told once; another account's job dropped once its fix is on main. `test_lane_health.py` case_022 checks the
stop line, a parked turn-back included. The crash sweep of `test_lane_replay.py` runs a scenario whose job is parked and
one whose fix rides, so it crashes the lane around the plan's notice and its read of main as around any effect. Each
case fails on the code before the change.

**Left.** The fix's worktree is not born leased yet: its lease is the job runner's to hold (PB7080), which takes a job's
lease for every writing role.
