## Entry 4750 — 2026-12-13 12:57 PST — The landing pipeline: the jobs half lands as one branch

Eleven branches of the landing pipeline's build (docs/rearchitecture/DESIGN-landing-pipeline.md) land here as one
branch, `acct1-pipeline-1`, with one local gate and one merge-queue run. The owner ordered it: the build had been
landing one branch at a time, each landing made the next branch merge `main` and gate again, and five branches had
taken eight hours. The decision, its reasons and what it gives up are kb/Work PB7114's addendum
(`kb/Work/PB7114/2026-12-13-one-landing.md`). The sections below are the branches' own entries, oldest first.

**What it carries.** The jobs branch (`w20262486c-jobs`: the job record, recovery, the lane's close of a tip and the
lane's head line, PB7080) with its three review findings answered (`pb7080-jobs-findings`); the train lane's
observing tick and the tick lock's wait (`pb7081-observe-train`, PB7081, PB7118, PB7128); an owner step for every
state of a branch, TURNED BACK, HELD and SHELVED (`pb7080-decision-owners`, PB7117, PB7131); one landing driver for
every account lane (`pb7116-driver-every-account`, PB7116); the health line's flow figures (`pb7119-flow-figures`,
PB7119); the survey's READY row (`pb7127-survey-reads-ready`, PB7127, PB6499); the closed pull request of a train
that is over (`pb7130-shelved-train-pr`, PB7130); the observer that owns a test's whole process tree
(`pb7076-observer-tree`, PB7076, PB6640, PB6644); the lone branch's wait (`pb7132-lone-wait`, PB7132); and one
spelling of a red check for both of its readers (`pb7123-one-spelling`, PB7123), which has no entry of its own
below: `land_lane.check_name` is deleted, and a merge group's red checks and the train lane's search both read
`probe.check_of`.

**What it does not carry.** The pins half of the build: the pin settlers, the drift stage and the READY stamp, the
worktree lease and the train lane's take of it, and the preflight's reading of a lost observation (PB7083, PB7078,
PB7079). Its branches are built and joined on one branch; the merge of that branch with this one has ten
conflicted files and was mid-resolution when the owner cut the first landing ("nothing is delivering": nothing had
reached `main` for two and a half hours while the integration waited for its largest merge). It lands next, as a
second integration branch, with the parts still being built: the review lane's runs as jobs, the job runner's take
of the lease, and a finisher job for a red `main`.

**How it was made.** An integrator merged the branches in turn into one branch, true merges only, and after each
merge ran the self-tests of every test file the merge touched, through one machine-wide queue (an earlier fleet of
builders had pinned the host's processors with three audit runs and three self-test batches at once, and starved a
gate's preflight into a false red; its note and fix ride the pins half). Where two branches met in one statement the merge kept both behaviours and
added the case that shows it: an observing tick closes no pull request of a train that is over
(`test_shelved_train.py` case_035, which fails when the tick's hold is not passed on); one `train.shelved_branches`
with both readers; the driver's per-lane state beside the unclosed pull requests on the health line. A check over
every merged branch found each test case of each branch standing in the result, less the cases their own later
branches rewrote (the driver's self-test, rewritten per lane; the train's survey case, rewritten for the READY row).

**The design's status table.** Section 0 now reads what this tree builds: W6 and W11 are BUILT, W9 is BUILT less
the review lane's own runs, and the lone branch's wait, the owner step of every state, the tick lock's wait and the
one driver each have a row. W5, W8 and W10 stay designed until the pins half lands. Section 0.1 holds the four
items that are left.

**Checks.** Each merge's self-test batch was GREEN (the last, at the cut: `=== SELF-TESTS: GREEN — 10 ran in 140s`).
On Linux, the forty self-tests whose files this branch changes: `=== SELF-TESTS: GREEN — 34 ran in 75s` (6 are
Windows-only and say so). The landing's own checks, run on the gated head before the queue, all passed.

**The gate, twice.** The first gate, at the cut (`df2b86f2d4`, run `000001-20261213T201343Z`), was RED on one Unit
case of 46,307; every other leg ran whole and passed. The case was the observer tree's own new witness, that a root
is put in its tree's job before it runs an instruction. It read the scheduler's state of the root's thread and
expected `Wait, Suspended`; it read `thread 208848: Ready`. A thread created suspended takes its suspension on its
first turn on a processor and reads Ready until then, and the gate ran on a host 97 % busy. The witness now reads
the thread's suspend count, which holds from the thread's creation. A replay that keeps the root from its first
turn (one processor, the test host above a spinner, the spinner ahead of the root) failed the gated witness 4 times
of 4 with the gate's own message and passed the new one 4 times of 4 (kb/Work PB7076's addendum,
`kb/Work/PB7076/2026-12-13-birth-witness-reads-the-suspend-count.md`). The second gate, at the fixed head
(`24e6d8c873`): GREEN, run `000002-20261213T204810Z`.
Its line, cut where the suite, the preflight (`PREFLIGHT GREEN: 33 case(s) of 6 class(es)`) and the toolchain
follow; the three legs it calls up to date are the first gate's passes of the same sources:

```
=== BUILD-LOCAL GATE: GREEN — Conformance up to date (run 000001-20261213T201343Z of acct1-pipeline-1, 31,053 cases) · Unit 46,131/46,131 ran · RepoDrift 347/347 ran · Characterization up to date (run 000001-20261213T201343Z of acct1-pipeline-1, 39 cases) · BuildGraph up to date (run 000001-20261213T201343Z of acct1-pipeline-1, 7 cases) (skipped 0) · …
```

### Jobs, the lane's head, and a driver that observes while the loop is stopped (PB7080, PB7081)

The landing-pipeline redesign's W9 and W11 (DESIGN-landing-pipeline.md sections 8 and 9.2, rules 6 and 7), each part
built against a recorded incident replayed as a self-test that fails on the code before this change (each replay carries
a CONTROL arm that shows the old reading).

**Jobs (8.1, 8.2).** `scripts/orchestrator/jobs.py` is the one job record, `<coord>/jobs/<id>.json`: subject, role,
worktree and branch, scratch, brief, start head, pid, session, heartbeat, resumes, outcome. A job binds its agent by
REGISTRATION: `make_dispatch_specs.py` registers an implementer job per group naming its scratch directory, and
`progress.py` reads that directory's acts as the group's. Re-probe: wave 20262477's three hand-dispatched groups had
prompts naming no `msg-w<wave>-<letter>.txt` and scratch two levels under `scratch/` (`acct1-pre/w20262477/a`), so
`group_agents` and `group_activity` both found nothing and the 12:34 and 14:36 mails said NOT STARTED, "release it".
The replay (`hand-dispatch-no-spec-20261212.json`) reads 3 NOT STARTED with no registration and 3 RUNNING with it. A dead
job is resumed by `jobs.recover` under the lane's preamble (the commits since its start, the tree's state), at most twice,
then PARKED; the design's dead conflict finisher after its merge commit is its case.

**The lane writes the head (8.3).** `jobs.close_tip` runs as the landing tick's step 5 for every finished report whose
pushed tip is past its head: it reads `origin/<branch>` and fast-forwards a clean lanes' worktree to it (the w20262483a
finisher pushed from its own worktree), reads a finished job's own worktree and branch (w20262482a cut
`worktree-wf_2327fab6-89e-1`), publishes, gates when no GREEN record covers the tip, sends a RED gate to a finisher job,
and writes the report through `reports.write_lane_head`: `DONE`, a `**Lane:** head` line the report reader reads before
any agent-written head, `## Commits since` from git and the job's prose.

**States and evidence (7.4, 7.5).** `scripts/orchestrator/landing_states.py`: `STATES`, held by a drift test against
every state `prune_worktrees.lifecycle` can return, and `prefer`, which `prune_worktrees.py --abandon` now asks: the
a8a2e744f9 abandon (a CLEAN, GREEN branch abandoned for one with no report and no gate) is refused without `--owner`.
Account 2's two DECISION-class defects: `next_unit.pending_keys` reads a decide unit's enqueued, unmerged pull request
(#2743) as its answer, so the row is PENDING, not "its answer changed nothing"; a report's `**Lead:**` field wins over
its file name, so `pb6321-resite-anchors` is not "superseded" by the landed PB6321 its report was named for.

**OBSERVE (9.2).** `landing_driver.mode` reads ACT or OBSERVE each cycle; OBSERVE (a stop, no supervisor of its own,
the quota above the line) runs `land_lane.py tick --observe <why>` alone, which starts nothing. `ensure` starts a driver
with no supervisor (bound to none; the first supervisor ends it), and the session-start hook calls it.
`land_lane.journal_bounces` journals every removal GitHub reports as `bounced` in `<coord>/landing/<branch>.jsonl`, and
`lane_health.py` prints each open one with its age and the driver's mode. Replay: #2746's removals at 02:29Z and 02:47Z
on 2026-12-13 while the loop was stopped journal `bounced`, `cleared`, `bounced` and print `bounce open ... 15 min`.
The driver self-test's stop, supervisor-exit and ensure cases changed with the rule (they asserted the old "ends, starts
nothing" behaviour); the quota case is new.

**Left** (addenda kb/Work/PB7080/2026-12-13-left.md and PB7081/2026-12-13-left.md): the review lane's runs as job
records, the held loser of 7.5, the finisher brief and the `decide` unit; the train lane's gate read-back in OBSERVE.

**Joined with the train and PB7120's stop finishers.** The branch merged `train-20261213T083925Z`, which it conflicts
with, so it is ready when the train lands. Three things PB7120 left for this branch are done on the merged tree
(kb/Work/PB7120/2026-12-13-joined-the-jobs-branch.md): the STOPPED and BOUNCED rows of `STATES` and of section 7.4 name
the stop finishers' owners and `review_lane.plan_stop`'s recovery; `test_refused_train.py` checks that the driver in
OBSERVE runs the observing landing tick alone; and `train.path_offenders`' docstring names its real callers.

**Self-review.** Architecture: one job record, one rule of evidence (`prefer`), one bounce writer, one mode reader; the
review lane keeps its own recovery until its runs move (no second recovery of one run). Duplication: `close_tip` reuses
`review_lane.push_tip`, `enqueue.tested_locally`, `enqueue.gate_busy` and `train_lane.launch_detached_gate`; the quota is
the review lane's `budget_decision`. Performance: the bounce journal reads one small file per bounced pull request per
tick; `scratch_act` walks at most 5000 entries of one registered directory.

### A tick in which the driver does not act reads the train's gate back; a tick waits for the tick lock, bounded; the close waits for a review-lane run (PB7081, PB7118, PB7128)

What W11 left (kb/Work/PB7081/2026-12-13-left.md), PB7118 and PB7128, built from DESIGN-landing-pipeline.md sections
7.2, 7.3, 8.3, 9.2 and the new 9.3. Each part replays its record as a self-test that fails on the code before this
change.

**The observing tick reads gates back (9.2, 7.2).** A landing tick under OBSERVE, a stop or HALT returned before the
train lane, so a gate that ended under it waited for the first acting tick. Train 20261212T074209Z (account mythos): its
gate ended RED at 08:24:39Z after 35.7 min (the last write of its gate log). The account's ticks of 08:17Z to 08:30Z did
not act (each found the tick lock held), and the acting tick read the end at 08:34:22Z (`history.jsonl` `red`), so the
gate counted 45.4 min. `land_lane.observe_trains` now runs `train_lane.observe` in such a tick. The open train is HELD
(`held`, cause `observe` and the tick's why, one event per hold), and the phase's own read runs (`OBSERVE_READS`:
`read_gate`, `read_probe`) over `observed(fx)`, which refuses every effect outside the new `observe` row of
`PHASE_EFFECTS`. The fold keeps the phase under the hold. `hold-ended`, journaled first by the next acting step, returns
the train to that phase. Time under a hold is no time in the phase (`State.acting_s`, read by PROBE_MAX_S and the
stall), and a hold counts no fault and ends no run of them. `lane_health` prints `held <train> in <phase> N min (why)`
plainly, with ⛔ only beside a STOPPED driver, and `held twice` counts the gate's hold alone. `lane_measure` is
unchanged: its gate minutes are now the gate's own, to within one tick.

Replay (`gate-ended-while-the-driver-did-not-act-20261212T074209Z.json`, the recorded ticks as its schedule): the
observing tick of 08:27:14Z journals RED inside the hold, 38.3 min; its CONTROL, observing ticks that read nothing,
reads at 08:34, 45.5 min. The crash sweep also runs every scenario with two observing ticks before each acting tick, and
every injection into the `observe` row the same way: 1728 runs, 0 failures. Its teeth catch an observing tick that acts
and one that holds twice.

**An observing read journals the read alone (with PB7074's unjudged-twice work).** A HUNG gate is gated again in its
worktree, and a GREEN composed from a second observation journals `unobserved` and holds its release until a defect
names each case: both are the acting tick's. An observing tick that reads either journals its `gate-read` alone and
says what the first acting tick will do (`train_lane.acting_next`), and that tick does it (test_train_lane case_117;
case_118 holds `OBSERVE_NEXT` to the phases the reads enter). A release held for its defect keeps its notice key under
an OBSERVE hold (`State.held_entered`) and still prints ⛔ with its case. test_lane_health case_055 fails where the hold
hides the phase and the key (`st.phase`, `st.entered`).

**A tick waits for the tick lock (9.3, PB7118).** In account 1's `lanes-loop.log`, 647 of 1271 ticks over three days
did nothing because the other account's driver held `tick.lock`. `gate_slot.ExclusiveLock.take` is the one bounded
wait, and `gate.py new_run` uses it too. `land_lane.take_tick_lock` makes both lanes' ticks wait up to
TICK_LOCK_WAIT_S = 90 s. Over the driver's 2178 land steps in `steps.jsonl` the 90th percentile is 79 s and the 99th
185 s, so about 3.8 % of ticks would still end for the lock, against 47.5 %. The replay runs on a clock the case moves.
Pid 484948's 85 s land step lets the tick run. Pid 175508's 402 s step ends the tick after 90 s, and the tick names the
holder. The review lane's tick waits the same way.

**The close waits for a review-lane run (8.3, PB7128).** The landing tick's close step waited only for a gate lock, a
live job or a locked worktree. A finisher that the review lane starts is a run, not a job, so the step would publish
and gate the finisher's committed, clean, half-done tip beside it. That window ran 13 minutes for bounce finisher run
000846 of train-20261213T083925Z. `jobs.RealClose.live` now also waits for a review-lane run of the subject that has
not ended, and names it. test_jobs case_065 replays that run: WAIT while it runs, the close goes on once it has ended,
and GATING on the old code. The observing tick runs no close step; test_jobs case_100 holds that.

**Left:** `train_lane.py step` run by hand takes no tick lock, a second writer that section 7.1 does not allow
(PB7121). Both acceptance figures are read over the seven days after the landing.

### A test's child is the root of a tree of its own: the observer measures, kills and waits for the tree

kb/Work PB7076, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 3.3 (workstream W6).

**The mechanism replaced.** `ProcessObserver` measured, killed and waited for the one process it started. A child is
rarely one process. `ListingCliTests`' probe `cmd.exe /c probe.cmd` read "0.0 s of processor time itself" on both attempts
while the `cobol` it ran did the work. A kill that walks the root's descendants by parent misses an orphaned grandchild.
`OemConsoleCli.Run` read `stdout.bin` while a grandchild still held it, an `IOException` and a test red. The measurement
counted 9 gates (5.8 h) of children that produced no output and 3 gates (2.2 h) of files in use.

**The launcher.** `tests/_shared/ChildTree.cs` starts every child a test runs, through `ProcessObserver` and
`LiveProcess`. On Windows the child is started by .NET with an explicit handle list (`InheritedHandles = []`: the three
standard handles and nothing else) and `StartSuspended`. It is assigned to a kill-on-close job of its own, with no
breakaway and the host holding its one handle, and only then resumed. It runs no instruction outside the job, so node,
whose libuv makes a job at its first spawn, is in the tree with everything it starts. On Linux `StartDetached` makes the
child lead its own session and process group.

The design named a `CreateProcessW` of the harness's with `PROC_THREAD_ATTRIBUTE_JOB_LIST`. .NET starts an explicit handle
list under the shared side of its process-start lock. A start that inherits every inheritable handle, such as the
runtime's `ServerActivation` inside a test host, takes the exclusive side, so it never inherits the child's pipe ends. A
start of the harness's own would run outside that lock, and the only public way in takes pointers. Started suspended,
assigned and resumed is the same birth in the job, and it is the shape `scripts/process_job.py` already uses.

**The tree.** Its processor time is the job's accounting, or the group's `utime + stime + cutime + cstime` read from
`/proc`. The kill is `TerminateJobObject` or `kill(-group, SIGKILL)`. The tree has ended when no process of it runs. On
Windows that wait holds a `SYNCHRONIZE` handle to every listed process, opened before the kill, because the job's list
drops a process before its handles close. A timeout's detail now reads "its tree had used X s of processor time; N live
process(es): …", with the managed stacks of every process of the tree (`HungChildStacks` is handed the tree's members;
its walk of parent ids, which missed an orphaned grandchild, is deleted). A file read after the tree that another
process still refuses is a `HarnessNonObservationException` naming the holder (`HeldFile`: the Restart Manager on
Windows, `/proc/<id>/fd` on Linux). The pseudoconsole's child, which only `CreateProcessW` can start, is created
suspended and adopted into a tree (`ChildTree.Adopt`), so the console-device tests read their captures after the whole
script has ended.

**What the review of the tree's code found.** A read-only review of the first version returned eleven findings. The wait
that ran out named every process it held and had not waited on, so a process that ended meanwhile was reported alive,
and the tree's release closed every handle before the retry waited for the survivors by id, which Windows may by then
have given to another process. The survivors are now the processes whose handles read unsignaled when the wait ends,
moved out of the tree's hold and carried to the retry (`HeldProcess`, `SurvivingTree`; on Linux an id and its start
time), and `WaitForExitById` is gone. Every `OpenProcess` refusal but access denied had read as an end; only
`ERROR_INVALID_PARAMETER` (no process has the id) does now. The read of the output after the tree had no bound: a
Linux descendant that leaves the group with `setsid` keeps the pipe open, so the read now waits 5 s and reports
`OutputHeld`, naming the pipe's holders. `LiveProcess.Dispose` records what did not end instead of raising it over the
test's own failure. A failed birth raises its own error, not the failed kill after it; the first witness of that
adopted the system process and passed against the old catch too, because .NET's kill of a process it cannot open
returns without raising, so the undoing's order became a function of its own (`ChildTree.Undo`) whose kill a witness
can make fail. The Linux kill probes the group right before its signal. A held file's Linux holders are matched by its
real path, and a process whose descriptors the host cannot read is counted, never read as a hold that had ended. The
witness that the root is born in the job had passed with the suspended start removed, because Windows lets a process in
a job join an empty job; it now reads every thread of the root suspended at the assignment. Not built: a completion port
to see a process the wait never listed, since its messages are not guaranteed to arrive.

**One mechanism.** `HostBoundChildren`, which put the whole test host in one kill-on-close job before its first child, is
deleted: the per-tree job takes each child with its host. A RepoDrift sweep reads every committed test source for a start
by the runtime and allows one only where it names its reason. The two generator drift tests that ran `pwsh` unobserved
are observed.

**What Linux taught.** A child in its own session sees a .NET named mutex without the `Global\` prefix in its own session
only. Under WSL, `HungChildStacksTests`' child took a lock of the test's name at once and exited; the lock is named
`Global\…`. The processor-time witness read 0.49 s for a burner that spun to 0.5 s of its own precise clock, because
`/proc` counts in whole clock ticks; it allows a 50 ms grain.

**What the birth hook taught.** `ChildTree.AtBirth` sees every birth of the flow that sets it. The failed-birth witness
first set it before it named python, so the hook refused the interpreter's own probe (`python --version`, run once per
test host), the probe's cached failure ("neither python nor python3 launches here") failed seven other witnesses in
1 ms each, and the run read 118 of 126. Each witness that sets the hook resolves the interpreter first.

**Witnesses.** Six for the measured reds, each naming its class and record: a grandchild's held file is read after the
tree; an outside holder is named; an orphaned grandchild dies with the tree's kill while a kill by parent misses it; a
shell's child's 0.5 s is the tree's; a child that makes a job of its own at its start is in the tree with its child; a
released tree dies as with its host. Beside them, an orphaned grandchild's stack is captured, a pseudoconsole run
returns after the process its script left running, and one witness for each review fix. With each replaced mechanism
put back for one run, its witness failed, on Windows or under WSL; the unbounded drain hung both escapee witnesses to the
2-minute hang guard. The failed birth of a real process passes with the old undoing too, since no kill of a real
process raises, so the undoing's order has a witness of its own, which fails. No witness can stage a process or group
id given to another process. The witnesses pass on Windows, and under WSL in Debug and Release.

**Notes.** PB7076, PB6640 and PB6644 landed. PB6641 (why a killed build waited) and PB6747 (children blocked at
moderate load) stay open; the part of each that was the harness's is removed.

### Every branch that is not parked has an owner step: TURNED BACK, HELD, the `decide` unit's job, the finisher's return (PB7080, PB7117)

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

### One landing driver for every account lane, started by the host, that needs no session (PB7116)

Work reached main only while something drove its lane. When the host restarted itself for a Windows update with
nobody logged on, no lane of either account ran for 7 h 23 min. Account 1's lanes were ticked by a shell loop that
a session started by hand, and the loop exited once its list of branches had landed. The driver ran only for the
supervisor that held the loop's lock, and it ended with that supervisor. DESIGN-landing-pipeline.md section 9.4
holds the seven decisions that close this, each built against a recorded incident replayed as a self-test that
fails on the code before it.

**One driver, every lane.** The driver's cycle runs each account lane in turn, and each step is a process of that
lane's own account:
- the account table's row that `owner.mine` reads as the lane, with that row's `CLAUDE_CONFIG_DIR`;
- a step record and the run record that name the lane;
- a wait between steps measured within one lane.

A lane acts unless one of three things holds:
- a stop addresses it (the loop's STOP addresses the supervisor's lane only);
- its account's quota is above the line;
- the driver cannot act as that account: no config directory, `gh auth status` fails, or the remote does not
  answer.

No mode depends on a supervisor. The supervisor's settings are recorded for its own lane while it holds the loop.

**The restart replay.** Train `20261212T074209Z-b1` and the operator's two conflict finishers that the restart
killed are replayed. `ensure`, with no session in its environment, starts a driver whose first cycle acts for both
lanes. On the base, the driver read "no supervisor runs the loop", observed, and served one lane.

**The caller that ends.** `detached.py`'s self-test proves each case on Windows:
- a session host's job that kills on close: the driver breaks away;
- a console: Ctrl+Break does not reach the driver;
- Task Scheduler's job, which refuses breakaway: the driver stays in it, and the launcher logs that;
- a pythonw caller, whose children had no console: `console_interpreter` starts the driver under python.exe.

**It follows main.** While no supervisor holds the loop, the driver adopts a stable main itself. When the move
changes a module it has loaded, it hands its lock to exactly one successor running the adopted code. Two adoptions
never run at once: `adopt_main.adopt` holds an OS lock.

**The health line knows a lane nobody drives.** Each lane prints the driver as that lane sees it. A driver that is
not running, or a lane that observes for any cause but a stop, is ⛔ while any subject of the lane is not terminal.
On the live coordination directory, the operator lane printed a plain "driver STOPPED (no run record)" while 34
subjects waited. It now stops the line.

**The host starts it.** `install-driver-task.ps1` is the owner's to run. Its task runs `ensure` at startup, at
logon and every 5 minutes, and `-WhatIf` prints the XML. The help states what each logon type means with nobody
logged on:
- Interactive stores nothing, and nothing runs before a logon.
- S4U runs without the user's secrets, so each lane observes until a logon.
- Password stores the password.

Nothing but a person running the installer registers, changes or removes the task: the driver only asks
(`schtasks /Query`). While the task is not registered, the health line and `landing_driver.py status` print the one
line to run, elevated, from the repository root:

`pwsh -NoProfile -File scripts\orchestrator\install-driver-task.ps1 -LogonType Password`

**The review's fourteen findings, fixed at their roots.** A design review of the branch found fourteen faults; each
was verified in the code first, and each fix has a case that fails on a copy with that fix undone.
- A bounded wait that did not bound: `subprocess.run(timeout=)` kills the child alone and then reads its pipes with
  no limit on Windows, where git's `git-remote-https` holds them. `detached.run_bounded` kills the whole tree at the
  deadline and reads the pipes for a bounded time, and every child the driver waits on uses it.
- The loop's fleet stop outlived the supervisor that wrote it. It now records its writer and ends with it, while a
  stop a person wrote stands until a person clears it.
- The lane a stop addresses came from the last `configure`. The supervisor's lock now records its lane as it takes
  the loop, and keeps it as `orchestrate.last.json` after it ends.
- A registration that failed read as registered: the ScheduledTasks functions do not see a script's error
  preference when it runs from a prompt. Each call now states `-ErrorAction Stop`, and the task is read back.
- A successor judged its predecessor by a pid the system can hand on, and a fresh driver gave up after one try at a
  lock an `ensure` probe held for an instant. Both now wait for the lock.
- An unread start commit read as current; an older driver held the lock unnamed; `ensure`'s log line lay under the
  driver's first line; pythonw's missing stderr swallowed every error; the launcher took any error for a refused
  breakaway; the password lingered; the drift sweep was case-sensitive and missed two routes; three replays missed
  their real trigger. Each is fixed, and the replays now launch for real.

A step now runs in the host's environment, never in the session's that started the driver: `CLAUDECODE` and the
session's `CLAUDE_CODE_*` names are dropped, and the host's own `CLAUDE_CODE_*` settings are put back.

**Merged with the observing train lane.** The branch carries pb7081-observe-train, whose section 9.3 is the tick lock's
wait, so the driver's section is 9.4. The two meet in four places:
- the health line keeps one driver rule per lane, and a train an OBSERVE hold holds is one of the lane's subjects;
- the observing tick holds the open train for any cause the lane observes (a stop addressed to it, HALT, its quota
  line, an account the driver cannot act as);
- the tests of the refusal and bounce finishers ask the driver for one lane's paths, and plant the loop's fleet stop
  as its live supervisor writes it (a fleet stop whose writer has ended is removed by its first reader);
- a log the launcher opens may begin with its own line, when the caller's job refused breakaway
  (`detached.REFUSED_NOTE`), so the shared-log cases read the target's lines after it.

Every log the driver shares now opens through `detached.open_shared_log`, as does the jobs runner's log, which it hands
to its agent.

The seven scripts whose help never parses are filed as PB7129.

### The lanes' health line asks flow_numbers.py for its two figures, and prints the owner's reason when it cannot (PB7119)

The health line printed `UNMEASURED trains with no outcome per 100 built · UNMEASURED notes on two branches` on every line
of both lanes, whatever the coordination directory held. It read the two figures from a section layout of
`flow-numbers.json` that `flow_numbers.py` never writes: that file holds the waiting share alone, the duplicate-work
reading lives in `flow-numbers-duplicates.json`, and the trains figure is kept nowhere. The line's self-test planted the two
sections by hand, so it passed against a file no writer produces.

**The fix.** `lane_health.flow_figures(cdir, now)` asks each owner at every print:
- trains with no outcome per 100 built from `flow_numbers.train_figures`, over the line's own 7 days and the trains of both
  lanes (the call `flow_numbers.measure` makes);
- notes on two branches from the new `flow_numbers.kept_duplicates`, the last full reading of duplicate work with its age on
  the line. The full reading is half a minute of git, so only `flow_numbers.py` takes it. `duplicate_reading`'s `kept_only`
  branch calls the same function, so `--brief` and the health line cannot disagree.

A figure its owner cannot measure prints its words and `flow_numbers.why_unmeasured` (`UNMEASURED (<the owner's reason>)`),
never a bare `UNMEASURED` and never a number. That function, the report's private `_why` made public, is the one wording of
an unmeasured figure: `--brief` (the session probe's `flow :` line) printed a bare `UNMEASURED` for each figure it could not
measure and now prints it too, with a reason that spans lines (git's stderr) joined onto the one line. A kept reading that cannot be read is now that reason, naming the file, where it raised out of `--brief`.

**Evidence.** On the live coordination directory, read only, from this branch: `10.8 trains with no outcome per 100 built`
(9 of 83 built in the 7 days, the figure `flow_numbers.py --brief` rounds to 11), and `notes on two branches UNMEASURED (no
full reading yet: run `python scripts/orchestrator/flow_numbers.py`)`, because the directory holds no duplicate-work reading.
The two calls cost 0.004 to 0.037 s and under 1 ms, plus 0.10 to 0.19 s once per process for importing `flow_numbers`. The new cases print
`33.3 trains with no outcome per 100 built · 1 notes on two branches (3 h old)` from journals and a reading kept through
`duplicate_reading`; run over the old `lane_health.py`, 4 cases and 8 expectations fail, each showing the bare `UNMEASURED`.
The retired record that case 040 plants now carries the `at` stamp its writer put on every line, as the line reads it through
`train_figures`.

**Two things found, left to the owner of the design.** Nothing takes the full duplicate-work reading on a schedule, so the
figure reads its reason until a person runs `flow_numbers.py`. And neither figure has a threshold: section 10's table said
"past its threshold there", and `flow_numbers.py` and `model_rules.json` define none; the row now says so.

### The branch survey reads a READY branch READY where the train lane takes it

No row of the branch survey ever read READY. The READY arm of `prune_worktrees.lifecycle` asked for the report's
coverage, and the survey measured that coverage only for a finished report, which a READY report never is. Every branch
waiting for a train read IN FLIGHT while fresh and DECISION after, so the landing driver never saw a `build` path, the
`decide` unit was offered branches whose only wait was a train, and the planner read them as nobody's work. The
mythos survey of 18:14Z held 96 rows and none READY, while the train lane, reading the same reports, took one branch
and refused four others as the members of a released train (kb/Work PB7127; PB6499 filed the cause two weeks earlier).

The arm now reads the train lane's own test: the report's HEAD is the tip, by `reports.same_commit`, the function
`train.ready_branches` calls. The coverage would have read a tip past the HEAD by a merge of main or a register-only
commit as covered, and the train lane takes no such tip, so the driver would poll a READY row nobody takes every 30
seconds. A READY report the tip moved past reads DECISION once idle, naming the commits since its HEAD: the landing
lane's `close_tip` is its designed owner and takes a finished report alone (`jobs.subjects`), never a READY one. A
released train carries its READY members whatever its own state, as `train.live_trains` does, so the four members
read IN FLIGHT beside their train's one DECISION rather than READY with no lane to take them.

`prune_worktrees.py --self-test` replays the survey over a planted repository and checks it against the train lane
itself: the survey's READY rows equal `train.ready_branches`' taken set, and `landing_driver.paths` names the branch
with `build`. Its control runs the finished-only coverage rule over the same rows and reads no READY row. With the old
rules restored, the self-test reads RED (10).

### A train that is over closes its pull request (PB7130)

**PB7130: the landing tick closes the pull request of a shelved train (DESIGN-landing-pipeline.md section 7.4).** A
train whose report is shelved is over: no lane gates, reviews or lands its branch, and its members ride later trains.
Its pull request stayed open, and an open pull request owns the DEVLOG entry it adds. `enqueue.open_predecessors`
reads every open pull request into main as a predecessor that will land, so a later landing that carries that entry,
or a pending entry of its title beside a second one, ends exit 15 and `land_lane.predecessor_free` holds it for as
long as that pull request is open. The recorded case is train `20261213T002418Z`: attempt 001666 ended exit 6, NO
ENTRY, its report was shelved and its one member made READY again, and pull request #2746 stayed open, owning
`DEVLOG/4725-the-worktree-lease-the-pin-settlers-and-the-drift-stage.md`, whose title the member's own pending entry
carries.

- **The close.** `land_lane.close_shelved_trains` runs on one new line of `tick`, right after the queue watch, on the
  facts the survey read. Each open pull request into main whose head branch is in `train.shelved_branches` (a shelved
  train report's branch that no live train report names) is closed through a new `WatchEffects.close` effect
  (`close_pull_request`: `gh pr close` with a comment naming the shelved report). GitHub's state is the record, so the
  step is an ensure from either account's tick. One in the merge queue is left and said. Whatever holds the tick's
  landings (`why`: HALT or a stop file, and the driver's OBSERVE where it is built) closes nothing, and each one is
  said. Unobserved facts close nothing.
- **A close that fails** is said on every tick and tried again on the next. The acting tick writes it to
  `<coord>/land-lane/unclosed-prs.json` (`coord.LAND_UNCLOSED`), and `lane_health.py` prints each one with ⛔, read
  from that record and never from GitHub.
- **Tests.** `test_shelved_train.py` replays the incident from its records (one tick closes #2746 once with the
  comment, the next does nothing) and the wedge through the real `enqueue.open_predecessors` and `predecessor_free`
  with a planted `gh`. The controls are live trains, a branch that is no train, a stop, HALT, unobserved facts, the
  merge queue, a failed close on the health line and the real effect. On main's code all eight cases fail.
- **Acceptance.** No open pull request whose head is a shelved train's after the first tick on this code. Before:
  #2746, the 1 open pull request into main at 18:25Z.

### A lone READY branch waits only while a branch of its account could join its train (PB7132)

**The incident.** `w20262486c-jobs` (account `mythos`) was READY at f98ea1e0b0 from 17:41Z. The train lane planned train
`20261213T182238Z` 41 minutes later, "the one READY branch has waited 41 min (train.lone_wait_min 40)". The survey that
tick wrote held no branch that could have joined it. The one other branch of the account in flight, `w20262477c-pins`, is
built on jobs: their merge base, jobs' earlier head 2120cb2be3, is not on main. Three `worktree-wf_b67b516c-edd-*` rows
read IN FLIGHT only because another branch replays them, and every other IN FLIGHT row had no owner. `train.train_due`
bet the bound on a partner without asking whether one could come, so a serial build paid the whole bound once per branch.

**The rule (DESIGN-landing-pipeline.md section 6.1).** `train.possible_partners` is a pure function. It names the rows of
the landing tick's survey that could join a lone train. Each such row is owned by the lane's account and reads IN FLIGHT
by its own work. It holds no READY report and shares no unlanded commit with the lone tip. `train_due` takes the
partners. With none, the train is due at once, docs-only or not, and its reason says no branch of its account could join.
With some, the bound applies (`lone_wait_min`, or `docs_lone_wait_min` for a docs-only diff). A survey that is missing,
unreadable, has no readable time or is older than `land_lane.SURVEY_MAX_AGE_MIN` answers unknown, and the bound applies.
The lane reads the survey through a new effect, `tick_survey` over `land_lane.view`, and asks the ancestry through
another, `shares_unlanded`. The waiting line names the partners (three, then a count) or says why the survey was not
read. A train of one records `partners` on its `planned` event. `land_lane.row_dicts` writes each row's `carrier` (the
branch it lands through) for rule 2, and `land_lane.tick` is unchanged. `model_rules.json` `train._doc` and `wait_source`
say what the wait is for.

**The evidence.** `test_train_lane.py` case_041 replays the train from the saved survey's rows. It plans at minute 0 with
partners [] and asks the ancestry of pins alone. The bound alone, the old rule, still waits at minute 0 and gives the
recorded why at 41 minutes. Cases 042 to 046 and `test_train.py` case_027 cover the controls. They are an independent
partner (the bound, named on the line), the other account and owner unknown, a carrier, a DECISION, READY branches left
out as waits-on and stale, a carried member, a shared commit, the survey unread, two READY branches, docs-only with and
without a partner, the survey reader's refusals and the ancestry on a scratch repository.

### The jobs review's findings: a GREEN record covers a tip only through origin/main, and the close's RED arm says what it did

The lane's reviewer recorded three findings on the jobs branch (review `train-20261213T182238Z`).

**A GREEN record of an ancestor read as the tip's.** `prune_worktrees.green_at_tip` called `enqueue.tested_locally`
with the tip as its own base. No commit lay beyond that base, so the rule of evidence read a branch with ungated code as
GREEN at its tip. `jobs.RealClose.gate` used the tip as the base whenever git computed no merge base. `tested_locally`
now defaults its base to origin/main, and both readers pass none. The landing and a train already passed a real base.

**The close's RED arm.** A new case drives the review lane's tick through the red-gate job's start. It checks the
runner, the prompt (the brief), the command and the checkout, then the wait while the runner is alive and the resume
once it is dead. The arm's line now says what became of the reds. It used to claim "a finisher job takes the reds"
even where it had parked a job or done nothing.

Two stalls are fixed at the root. A `decide` job's DONE at a tip whose red-gate job ended BLOCKED parked nothing, so
the branch stayed IN FLIGHT with no agent. The close now parks the DONE it answers. `RED_GATE_MAX` counted red-gate jobs
from before the lane's last close. After a close a new RED got no finisher, and the branch was not parked.

**The design and the note.** DESIGN-landing-pipeline.md (7.4, 7.5, 8.1 to 8.3, 9.1, 11), `jobs.py`'s module text and
`landing_states.STATES` now say what is built. The review lane's reviewer and finishers are runs, not jobs, and they
recover by the review lane's own rule. kb/Work PB7080 reads `half`, with an addendum that names that as the part left.

