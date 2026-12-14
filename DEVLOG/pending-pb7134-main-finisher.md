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
no stop and with the quota line's `go`. It makes the branch from origin/main at the base in a worktree born leased to
the job, registers the job, then starts it under that lease. The brief is the lane's own text: the checks as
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
account's job drops it once that fix lands. One red base has one finisher job, whichever account's lane reads it, from
the record's birth until its fix is on main: a record born while another lane's record names a job whose fix has not
gone to main names that job (`train_lane.fix_on_its_way`), so no lane starts a second one. A parked job, or a fix the
turn-back rule parked, is told to the account once.

**A writing job never starts without its worktree (section 9.1).** Where no worktree holds its branch, the starter
makes one before it registers the job, born leased to it (`jobs.born_leased`): the job's `job` lease, its heartbeat a
file beside the job's record, is the lock's reason when `train.add_worktree` creates the worktree, so no second
starter's take succeeds before the job starts. The job runner's take adopts that lease at the first start and at each
resume, beats it, presents it to the agent and gives it back. Two starters call the one function: `main`'s, and the
`decide` unit's on a parked branch no worktree holds. That second one had the same hole: its job named no worktree, its
brief told the agent to add one, so the agent ran with no lease and a resume went on after the operator held the
worktree the agent made. Every other starter's job names a worktree that stands, and `jobs.py register --agent` now
refuses a writing role with no `--worktree`.

**The evidence.** `test_main_red.py` runs the review lane's tick over a planted record and a scratch repository: one job,
its command, its directory, its branch at the base and its brief; a second tick, the other account's lane and a dead
job's resume start none beside it; the close writes the report READY for the job's account, and `train.ready_branches`
reads it; a DONE with no note and a BLOCKED job park; OBSERVE, a stop and the quota line start none.
Its case_011 reads a fix a train turned back: WAIT, then PARKED, and the job records alone when the survey is unread.
`test_train_lane.py` cases 0771 to 0778 cover the planner: the fix alone, nothing beside it, the record cleared and the
waiting branches carried; red on the record's checks, named at once; the record's job kept across a base move and
dropped once the fix went to main; a parked job told once; the fix stamped before its train; a fix the turn-back rule
parked, told once; another account's job dropped once its fix is on main; case_0779, a record born while another
account's fix is on its way names that job and clears when the fix lands. `test_main_red.py` case_070: a second
starter's take is refused while the fix's worktree waits for its job, which starts under the lease the worktree was born
with and resumes under it after its runner died. `test_job_lease.py` case_120: a `decide` job on a parked branch no
worktree holds starts in one born leased to it, a hold then stops its resume, and `jobs.py register` refuses a writing
job with no worktree. `test_lane_health.py` case_022 checks the stop line, a parked turn-back included, and case_052
the MAIN RED stop beside the driver's, which names the fix once. The crash sweep of `test_lane_replay.py` runs
scenarios whose job is parked, whose fix rides, and whose red another account's fix has, so it crashes the lane around
the plan's notice, its read of main and the record's birth as around any effect. Each case fails on the code before
the change.

**Left.** Nothing to build. The acceptance figure (kb/Work PB7134) is read from both accounts' train-lane directories
after the landing.
