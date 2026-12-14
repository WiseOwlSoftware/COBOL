## Entry 4758 — 2026-12-13 20:45 PST — The landing pipeline: the finisher job for a red main, the keyed records, the tick lock's hand verbs and what else was built land as one branch

The parts of the landing pipeline's build that were built after the second integration was cut
(docs/rearchitecture/DESIGN-landing-pipeline.md) land here as one branch, `integration-pipeline-3`, with one local
gate and one merge-queue run. The sections below are the branches' own entries, oldest first.

**What it carries.** A finisher job for a red `main`, started by the review lane from the train lane's record, and a
writing job's worktree born leased to it, which also answers the last finding of the second integration's review
(`pb7077-main-finisher`, PB7134); the hand verbs that write what a tick writes as takers of the tick lock
(`pb7121-step-tick-lock`, PB7121); one opener for every file more than one process appends to
(`pb7126-one-appender`, PB7126); the semgrep baseline as identities, with its settler (`pb7124-semgrep-identities`,
PB7124); the three single-file records of the 1985 suite as one file per test, with the resolver that carries a branch
that still adds to the old files (`pb7125-keyed-records`, PB7125); the help of the PowerShell scripts and the texts an
operator is told to run (`pb7129-help-and-texts`, PB7129); a carried row as its carrier's in every lane step that
starts a gate, an agent or a write (the follow-up of PB7139); a job's registration as one step under the record's
lock (PB7143); and the landing's pull request body within GitHub's limit, which the second integration's own landing
was refused for (PB7152). With the finisher for `main` every part of the jobs workstream is built, and kb/Work PB7080 reads
`landed`; DESIGN-landing-pipeline.md sections 0 and 0.1 state what is built and the two items that are not.

**How it was made.** By hand, in one worktree, by the decision of kb/Work PB7114's addendum
(`kb/Work/PB7114/2026-12-13-the-second-integration.md`): each built branch merged in turn, each conflict resolved once
to both sides, the test files each merge touched run, and what failed repaired there and run again alone. The builder
agents that had these branches were stopped mid-work; the carried row's part stood uncommitted in its worktree and was
taken as a patch.

**What the merges showed.** The second integration's rule that a job the lane starts is alive while its runner stands
changed the liveness parameter of every reader of a job: `jobs.main_red`, new on the finisher's branch, still took the
old one, and three test files passed it. The finisher branch and the lease fixes had each added a `case_120` to one
test file. The keyed records and the semgrep identities had each rewritten the same three lines of the pin-growth
test's planted world. `main` had added a record to the suite's generator beside the call the keyed records moved.
The carried row's patch met what the branch already held in six files, each resolved to both sides: the survey's
subjects now come from two readers (`jobs.subjects`, `jobs.main_subjects`) and the close runs over both, and the train
lane's one test of a row (`train_lane.offered`) already kept a carried row off a train and a stamp, so the patch's
second filter was dropped. `main` then landed two 1985 slices that edit the three single-file records this branch
keys one file per test: the merge was a modify/delete conflict in each, and the branch's own resolver
(`scripts/carry_retired_registers.py`) carried the 79 entries they added, with no entry in conflict and nothing
recorded again. The new replay of the registration lock passed at today's clock and failed the runner's clock proof:
a lock's age is the Python clock less the lock file's time, so a lock the test held read stale once the clock alone was
moved, and the case sets the lock's time on the clock it runs at.

**What is left of the build.** A torn ReadyToRun image left by an interrupted build (PB7145); the retention of a
closed job's record, the finisher's hour measured by phase and the review lane's narration of a waiting job (PB7137);
the stamp's base control (section 0.1); the read tracer's resolution of a git child's path arguments, and its placing
of a git child by the host's own path rules (PB7147 and its addendum); and a WSL host whose Python is not the
manifest's, so that the Linux reproduction tool cannot run on it (PB7155).
Each has its note; none is built. One question is the owner's: whether a landing that touches `scripts/**` must first
pass that tool (PB7154). One question is measured and not decided: whether a gate whose change touches tooling
should wait for its audits before it takes the slot (PB7153). The second integration's fourth gate knew its one red
self-test 76.5 s into that test's run and gave its verdict about 21 minutes later; its hosts' passes were recorded and
its re-gate took about six minutes, so the order cost the wait for the verdict, not the hosts' work. This branch ran
the gate's audits alone before its gate (`gate.py --audits-only`: GREEN, 45 audits, 159 self-tests run in 736 s).

**The first gate.** RED two minutes forty seconds in, before the slot: `pin_growth.py: NOT RUN:
conformance-suite/baselines/gnucobol.json is not a verdicts pin`. The audits alone had been GREEN, measured from a merge
base that declared no pin. The merge of `main` with the second integration, which followed, changed no file of the
branch and moved the merge base to a tree that declares the suite baseline a pin, in the one-file shape this branch
retires. The growth audit read each changed pin file at the base, the deleted one file among them, with this branch's
reader of one file per test. A file the change deletes can add no entry, so `pin_growth.check` now reads a changed pin
file at the base only where the change keeps it (kb/Work PB7125's addendum; case_k of its self-test plants the
migration, with the kept-and-changed file as the control). A base-scoped audit's verdict is for a head and a base: the
audits and the landing checks were run again at the head and base the second gate measured.

**The first landing.** The second gate was GREEN and the branch was queued as pull request 2778. Its merge-group run
49215534943 failed 22 minutes later on two jobs, each red on Linux alone.
`audits (selftests)`: `SELF-TESTS: RED — 1 of 282 failed: scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`,
an UNKEYED READ. The carried row's control case gave two jobs worktrees of the form `E:/wt/<name>` and ran the real
jobs step, which asks git whether a job's worktree is clean; that path is absolute and outside the repository on
Windows, and a relative path inside it on Linux. The case's worktrees are now names under its own scratch directory
(kb/Work PB7139's addendum; what the tracer would need to refuse the case on every host is PB7147's addendum).
`Linux shard 13/16`: `INERT WATCH: RED`, `scripts/semgrep/baseline.json` opened while RepoDrift ran. PB7124 declared
the baseline a pin, the pin census is a compiler test that opens every pin, and the file had no `CODE_READS` entry. It
has one now, and the INERT LANE audit reads the pin declaration, so a pin declared in the tooling lane is red in the
audit phase on every host (`source_reads.PATH_DECLARATIONS`; kb/Work PB7124's second addendum; cases 09 to 11 of
`scripts/selftests/inert_lane/test_scratch_repository.py` replay it, and fail with the new read taken out).
The plan this integration ran under asked for a Linux run of each changed self-test before the landing, and it was not
run. Run after the landing, it found the first red before the merge group did; it could not have found the second.
`scripts/linux-gate.sh --legs repo-drift` runs both halves, every Linux self-test and RepoDrift under the watch, and
nothing requires it of a landing. Whether a landing that touches `scripts/**` should be held to it is the owner's
question, since the owner's decision is that nothing runs on Linux per change (DESIGN-test-build-ci.md section 3.15):
kb/Work PB7154 puts it, with the measurement (three pull requests in 27 hours bounced by a Linux-only red of a
self-test the pull request itself changed), and nothing of it is built.

**The second landing's proof.** On Windows the gate's audits alone at the fixed head: `=== GATE AUDITS: GREEN — the
gate's 45 audit(s) (full lane, base 2aa4ca44cc73) in 806.5s`, with `=== SELF-TESTS: GREEN — 98 ran, 204 reused`. On
Linux the tool was asked first and could not run: `=== LINUX GATE: NOT RUN [interpreter]`. `toolchain.env` has named
Python 3.15.3 since the bump of 2026-12-11, WSL has 3.15.2, and the setup script installs with a uv that lists no
3.15.3, so the tool has not been runnable on this host since (kb/Work PB7155, filed here and not fixed here; nothing on
the host was changed). Its two halves were made by hand in a WSL clone of the committed head, under 3.15.2. The watch,
around an open of the file the merge group named: at the head before the fix `opened: scripts/semgrep/baseline.json`
and `=== INERT WATCH: RED — 1 watched path(s) were opened`; at the fixed head `=== INERT WATCH: GREEN — no inert or
tooling-lane path was opened (1521 director(ies) watched; command exit 0)`. The self-tests, all of them through the one
runner in 7 minutes 39 seconds: 278 of 282 green, `test_review_lane_jobs.py` and the five inert-lane self-tests among
them. The four red (`guard-verify.sh`, `hooks/test_forbidden_commands.py`, `hooks/tooling_check.py`, `linux-gate.sh`)
are the clone's and not the change's: three stop on the interpreter's version and one on a clone whose origin is not
GitHub, each is red with the same failures at the head before the fix in the same clone, and each was green in the
merge group at that head.

### While MAIN RED stands, the lane's finisher job fixes `main` and its fix is the one train (PB7134)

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

### PB7124: the semgrep baseline lists each finding by its identity, not a count per rule

`scripts/semgrep/baseline.json` held one count per invariant rule (`"wiseowl-cobol-no-biginteger": 17`), the shape
plain git merges wrongly (DESIGN-landing-pipeline.md section 5.4). Two branches that each fix a different finding both
write 16, git takes the one identical edit, the tree holds 15, and the next new finding passes at 16. e05db5fe32's own
`compare_counts`, run over that merge in a scratch repository, prints `OK wiseowl-cobol-no-biginteger: 16 -> 16`.

**The identity.** `verify.py` computes it from semgrep's own output: the rule its `check_id` ends with, the path
forward-slashed, the text between the result's byte offsets with each run of white space read as one space (semgrep
prints the matched lines only to a logged-in scan, so the text is read from the file), and the finding's ordinal among
the rule's findings in that file with that text. No line number: an edit above a finding moves no entry. Check 3 fails
on a finding no entry names and reports an entry no finding matches; `--update-baseline` drops those entries, keeps
the others' reasons, and adds one only with `--grow --reason`. The baseline is 22 entries, each with its reason,
migrated from one live scan (semgrep 1.189.0 at e05db5fe32, its results kept trimmed as
`scripts/semgrep/testdata/greenfield-scan.json`); no self-test runs semgrep.

**The merge.** Entries are written in one order and shape, so two branches that drop entries apart merge clean to a
file that lists neither, and adjacent drops conflict. Within a group of equal findings the ordinal is a count: two
branches that each fix one of a file's two `BigInteger` findings both drop ordinal 2 and the merge keeps ordinal 1.
`scripts/settle.py` gains the `semgrep-baseline` row (`verify.py --update-baseline` after every clean merge, proven a
shrink by verify.py's identity), which drops it.

**The pins.** `pins.json` declares the baseline with the new `findings` kind of `scripts/pin_growth.py`, which reads a
file at the base only where the base declares it with that kind, so the change that declares a pin lists each entry
with its reason. `RegistryShapeDriftTests` reads a pin of numbers alone as a count per name, the shape its census
missed because no count was named as one.

**The replay.** verify.py's self-test merges two such branches over the recorded scan in a scratch repository: the
merge lists 15 `no-biginteger` findings and neither fixed one, a new finding fails check 3, and the same merge of a
count per rule reads 16 and passes it.

### Every file that more than one writer appends to opens through the one opener: concurrent journal and telemetry records are no longer lost on Windows (PB7126)

PB7122 fixed a log that a runner shares with its children; its sibling sweep measured the same mechanism between plain
appenders. On Windows the C runtime's append (`open(path, "a")`, `os.O_APPEND`) is a seek to the end and then a write,
two calls that are atomic neither across processes nor across descriptors, so two writers that both seek before either
writes put their records at one offset and the later overwrites the earlier. The note's probes on this host: four
processes appending 41-byte records through `ab` kept 22,945 of 80,000 records, and eight threads appending as the
telemetry sink's request threads do kept 10,050 of 24,000.

`detached.open_shared_text` joins `detached.open_shared_log` as the one opener: the same append-only handle under a UTF-8
writer with LF line ends. Every append of the live tools now goes through one of the two, and a record is handed over in
one `write` call. An AST sweep over every tracked Python file found 15 appends in 14 files on the base, four of them
unlisted in the note: the landing lane's bounce journal (`land_lane._append`), the lease and hand journals
(`worktree_lease.journal`), the gate slots' wait ledger (`gate_slot._record_wait`, an `os.open` with `O_APPEND`) and
`fuzz_pair`'s result file. By directory: `scripts/orchestrator` 8 appends in 7 files, `scripts/` top level 5,
`scripts/telemetry` 1 (the sink, whose day file `budget.py` estimates the quota from, so a lost record under-read it),
`scripts/arch` 1.

The sweep is the drift check: `scripts/selftests/_tree/one_opener/test_no_plain_append.py` fails on any call that opens
a file for appending any other way (`open`, `io.open`, `codecs.open`, `Path.open`, `os.fdopen` and `io.FileIO` with an
`a` mode, `os.open` with `O_APPEND`, a logging file handler, a mode it cannot read) unless its table names the append
with a reason: the opener itself and its self-test's plain control, a CI step's `$GITHUB_OUTPUT` and
`$GITHUB_STEP_SUMMARY`, the scratch fixture's git configuration and a fake host's one planted line. A table entry that
matches no append is a finding too. Run over the base's sources it reports the 15 appends; over this branch none.

Evidence, this host (Windows 11, Python 3.15). `detached.py --self-test` arm 9: through the opener four processes kept
10,000 of 10,000 records, and eight threads kept 3,200 of 3,200 (41 bytes) and 800 of 800 (20,000 bytes); through the
plain append, the control, 3,696 of 10,000, 1,318 of 3,200 and 363 of 800. On Linux (WSL2) the control keeps every
record, as the kernel's `O_APPEND` does, and the arm asserts that. `otlp_sink/test_concurrent_posts.py`: eight clients
post 1,200 exports at the sink's handler, 1,200 records whole; the same test over the base's `otlp_sink.py` kept 1,177,
1,197 and 1,193 in three runs.

What is left: the PowerShell `Add-Content` appends of `orchestrate.ps1` and `fuzz_night.ps1` are outside a Python sweep
and each file is written by one process; the records the base lost are gone.

### A hand `train_lane.py step` takes the tick lock and obeys the stops, and `review_lane.py collect` re-reads under the hold's lock

kb/Work PB7121, built from docs/rearchitecture/DESIGN-landing-pipeline.md sections 7.1, 9.3 and 10.

Section 7.1 gives a train's journal one writer at a time, whoever holds the landing lane's tick lock. The landing tick
steps the train lane inside that lock, but the verb `train_lane.py step` called `real_step` with none. An operator's
step beside the driver's land step made two processes fold and append one journal at once: each `ensure` read a world
the other was changing, and `train_state.append`, which reads the last `seq` and then appends, could give two events one.

`train_lane.hand_step` is now the verb. It takes the lock through `land_lane.take_tick_lock`, the one take of every tick
(lane `train lane`, label `train_lane.py step (pid N, <stamp>Z)`), waits up to `TICK_LOCK_WAIT_S` for a holder and says so,
and steps inside the lock. A wait that runs out says who holds the lock and how long it waited, exits 1, and has written
and started nothing. `real_step` takes no lock of its own, because the landing tick calls it inside its own; the drift
test (case_275) holds its callers to the landing tick's `step_trains` and the verb's `hand_step`.

**The replay.** `scripts/selftests/orchestrator/train_lane/test_train_lane.py` case_273 runs two `step` verbs at once
over one coordination directory, the second begun inside the first at the instant it is about to start the train's gate.
With the lock the journal holds one `gate-launched`, one gate is started, and the second ends 1 naming the holder. On the
code before the change the second step ran, the journal held two `gate-launched` events, and the lane started two gates
for one train.

**The stops and the hand event.** A hand step is a taker of the tick lock, so it follows the rules every taker follows.
It reads the stops a tick reads, by the tick's own reader (`land_lane.stop_reason`: the loop's STOP and fleet stop, the
owner's global stop, the queue's HALT), before it takes the lock and again inside it. A stop is said with its file and
the step exits 1 having taken no lock and written nothing; a person who wants to step removes the stop first. A step that
acts appends one `hand` event to `landing/hand.jsonl` by `lane_health.hand_event`, the writer of every other hand verb's
line (`land_lane.py rearm`, `clear-halt`, `abandon`; `train.py build`, `release`, `record`); a refused step writes none
(cases 276 and 277).

**The collect.** `review_lane.py collect` rewrote each uncollected hold whole from the listing it had read, with no lock,
while the review tick unlinks a hold whose head moved and writes the next one. A tick's write between the read and the
write was replaced by the old head's record marked collected, or a hold the tick removed was written back. `collect` now
marks the hold through `land_lane.update`, the one writer of an existing record that `land_lane.py collect` and `run` use:
under the hold's own lock it re-reads the hold and sets `collected` only when the hold is still there and still names the
head the unit read. A hold the tick replaced or removed is left as the tick left it, and `collect` says so and exits 1.
A lock excludes only the writers that take it, so the tick's own writes take it too: `hold` reads, checks and writes under
it, and the tick's removal of a stale hold is `drop_stale_holds`, which unlinks under it. The self-test of `review_lane.py`
plants the tick's write between the listing and the write, once for each, and runs the tick's two writes from inside
`land_lane.update`'s critical section, where both wait on the lock.

**A sibling.** `train_lane.py status` read the hold with `held`, which removes an expired `hold.json`, so it removed a hold
a tick had written between its read and its removal. It reads with `hold_why` now and removes nothing (case_274); `held`,
the planner's read inside the lock, still removes an expired hold.

**Checked and left.** The other hand verbs of `land_lane.py`, `review_lane.py` and `jobs.py` that write a record are
listed in kb/Work PB7121's built addendum. `jobs.py`'s `beat`, `finish` and the other whole-record writes take no lock at
all, which the tick lock cannot give them (their writers are the job's own processes, and two lanes hold two locks); it
is filed as its own note. A hand step reads the stops but not the driver's other causes of OBSERVE (the account's quota
line, an account the driver cannot act as).

Verdicts: one batch of `review_lane.py` (in-file self-test) and test_train_lane.py over the tree merged with acct1-pipeline-all at fde9719655: both GREEN, also green with the clock moved forward 400 days, `=== SELF-TESTS: GREEN - 2 ran in 109s ===`. Cases 273 to 277 over the previous head: `FAIL (5 cases, 24 expectations, 4 failed)`.

### PB7125: the baseline, the measurement and the status reads are one file per test, and one tool converts and carries them

Every 1985 slice that adds a test writes three records: gnucobol's baseline, its measurement and WiseOwl's status
reads. Each held every test's entry in one file. Plain git met them in 9 of 414 merges in three days, and every one
was resolved by hand as a union of disjoint keys. Design section 8 answered such a conflict by re-recording, which
means a GnuCOBOL run.

**The shape.** Each record is now a directory per edition holding one `<test id>.json` per test:
`baselines/gnucobol/85/<id>.json` holds `{"verdict": ...}`, `measurements/gnucobol/85/<id>.json` holds the verdict with
its bucket, cause and citation, and `wiseowl/status-reads/85/<id>.json` holds the inputs, the reading, the verdict and
why. What was a file-wide field went into the entries, or into one small file that changes only with what it holds:
- each status read names the reading that made it, so a merge that mixes two readings is red, by test;
- the measurement's version line and its complete editions are `measurements/gnucobol/record.json`, which `record`
  rewrites only when either changes;
- the compiler is the directory's name.

**One reader, one writer.** `conformance-suite/harness/config.py` holds the rule that names a file, the reader and the
writer, for these three records and for the refusals, options and points. The generator's copy of the reader is
gone. The writer leaves a file alone when it already holds its entry. The reader takes each name's kind from the one
listing (`os.scandir`), because on this host a `stat` per file cost more than half as much as reading the file. The generator reads each
record once: the readers on its path take 300 ms, against 8 ms for the three single files. The same listing change
takes the 5,767 refusals from 424 ms to 224 ms.

**The conversion is the resolver's other half.** `scripts/carry_retired_registers.py --split` wrote the records-only
commit, and the files read back equal to the single files, value for value: 3,062 baseline verdicts, 2,342 measured
tests with 597 failures, and 1,390 status reads. A branch that still writes a single file meets a modify/delete
conflict at its merge of main. In the conflicted worktree the same tool, run without `--split`:
- writes each entry the branch added as that entry's own file;
- carries a changed or removed entry when main left it as the merge base had it;
- reports a test both sides changed, with the branch's entry and main's file;
- prints the counts, and re-records nothing.
Its self-test replays the two recorded merges with neutral ids: the single files conflict in all three records, and the
per-test files merge clean with both sides' entries. `RegistryShapeDriftTests` holds the shape, and its census refuses
any suite JSON file that holds two tests' entries.

### A carried row is its carrier's: no lane step makes a subject of it (PB7139)

kb/Work PB7139, built from docs/rearchitecture/DESIGN-landing-pipeline.md sections 6.2, 7.4 and 8.3. It follows the
hand integration's carry by name, which landed with the second integration.

**What was left.** The survey computes carriage into the row (IN FLIGHT, its `carrier` named), and the train lane and the
planner read it. The landing lane's `close_tip` read no carrier: `jobs.subjects` skipped a foreign row, a HELD row, an
unfinished report and a job that ended short, so a carried part whose tip was past its finished report's head was
published, gated and written at the tip, a gate for a branch the carrier lands.

**The rule.** A row the survey reads carried is owned by its carrier, whoever the carrier is (a train, a hand
integration, a branch a report names, a branch an enqueued pull request contains): no lane step makes a subject of it.
`landing_states.carried` is the one reader of carriage; `landing_states.integration_carried` is that reading's carriers
that are integrations, which the planner and a red train's mark ask.

- `jobs.subjects` makes no subject of a carried row and says so once per tick with the row's own why. The DONE of a
  carried part's job stays as it is until the carrier lands: the part then reads LANDED and the close marks the DONE
  closed as landed (`Subject.landed`), with nothing published, gated or written. If the carrier is abandoned first, the
  close goes on as before. Any LANDED row's unclosed DONE is closed the same way, so a later branch of the same name
  never reads it as its answer.
- The sweep of the steps that start a gate, an agent or a write found two more that read no state: the review lane's
  start of a registered job (`due_starts`) and the jobs step's resume of a dead one. The review lane's tick keeps the
  carried rows off every arm beside the HELD ones, and the jobs step resumes no dead job of a carried row, as of a HELD
  one. `train.possible_partners` reads carriage through the same reader.
- The train lane needed no new rule: `train_lane.offered` offers a train or a stamp only to a row that reads READY, and
  a carried row reads IN FLIGHT.
- Every other consumer of the survey's rows that starts something reads a state a carried row never has: WAITING FOR
  REVIEW, STOPPED, BOUNCED, a FINDINGS DECISION, WAITING TO LAND, NOT QUEUED, or a parked row. `landing_states.held`
  stays the rule of evidence between two branches that carry one note.
- `jobs.close_step` is the jobs step's close over its effects, which the main finisher's subjects join
  (`jobs.main_subjects`).

**The replays.** `test_jobs.py` case_066 closes nothing of a part carried by an integration or by a reported carrier,
with one line each, while its uncarried control is gated; case_067 leaves the DONE of a carried part's job unclosed,
then closes it as landed once the part reads LANDED, or writes and closes it as before once the carrier is abandoned.
`test_review_lane_jobs.py` case_060 starts no registered job and resumes no dead one of a carried part, while its
uncarried control starts and resumes both. `test_train_lane.py` case_254 replays the stamp for a READY branch a reported
carrier carries.

**Left.** The idle integration's own DECISION is read as any DECISION. The jobs step's resume reads no terminal state: a
dead job of a LANDED or abandoned branch is resumed, a sibling of this rule for the terminal states that needs its own
decision on what ends such a job.

### A job's registration is one step under the record's lock (PB7143)

kb/Work PB7143, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 8.1.

`jobs.update` is the one write of a registered job: under the record's lock it reads the record again, applies the
change and writes it. `jobs.register` was left outside that lock. It read the record and, finding none, created it, so
two starters that registered one id at the same time both created it and the second overwrote the first's fields. The
ids are derived from the subject and its tip, so two starters of one subject do register the same id. `register` now
takes the record's lock around the read and the create.

**The replay.** `test_jobs.py` case_009 holds the record's lock and starts a registration of that id on a thread. The
registration does not return while the lock is held; the test writes the record under the lock and releases it; the
registration then returns that record. The case passed at today's clock and failed its clock proof, with the clock moved
forward 400 days: `coord.locked` reads a lock's age as the Python clock less the lock file's time, so under the shifted
clock the lock the test held read as stale and the waiting registration broke it. The case sets the held lock's time on
the clock it runs at.

### The help of every PowerShell script parses: a comment on the line before the help block spoiled eight (PB7129)

Eight PowerShell scripts of the repository opened with `#Requires -Version 7.x` on line 1 and the `<#` of their
comment-based help on line 2. `Get-Help <script> -Full` showed the line PowerShell generates from the parameters,
`autostart.ps1 [[-DelaySeconds] <int>] ...`, and none of the script's own `.SYNOPSIS`, `.DESCRIPTION` or parameter
text. Nothing failed, so an operator who asked a script for its help read its parameter names and nothing else. PB7116
found it while building `install-driver-task.ps1`, whose help began to parse the moment a blank line followed its
`#Requires`. The note named seven scripts; the sweep found an eighth, `account-profile.ps1`.

**The cause is any comment on the line before the block, not `#Requires` alone.** The probes on pwsh 7.7.1 lose the help
with a `#Requires`, another `#` line, a `#!` line, a block comment, two `#Requires` lines, a lower-case `#requires` and
CRLF line endings before the `<#`. They keep it when the block opens the file, when a blank line separates it, when it
ends the file, and when a comment touches the END of the block. So the fix is one blank line at the head of each of the
eight (the head of `orchestrate.ps1` only, since another branch edits the rest of it), and the check asks PowerShell for
the help, never the shape of the first two lines.

**The check.** `scripts/selftests/_tree/powershell_help/test_synopsis.py`, the first test of the `_tree` directory (a
test whose subject is no file), lists every tracked `.ps1`, takes each one that carries a `.SYNOPSIS`, asks one `pwsh`
process for its `Get-Help` synopsis and compares it with the text the script's own help block gives the keyword. A planted
case holds the reading itself: a script a `#Requires` line touches shows the generated line and is the finding, the same
script with a blank line, one that opens with the block and one with no help are not; a script that writes the keyword in
`#` lines, where PowerShell reads no help, is a finding too. On the tree before the fix the check found 13 scripts that
carry a `.SYNOPSIS` and 8 that show the generated line; after it, 13 of 13 show their own. The sweep of every tracked
PowerShell file found 14 help-bearing blocks (13 script heads and the one function's in `LfText.psm1`) and no other
comment before one.

**Two texts, one fix and one left alone.** The enqueue unit's step 4 told it to write a finisher's brief, then register
the job, then start it: a session that died between the write and the register left a brief no job owned, and no lane
reads a scratch directory. The step now registers first, under an id that names the brief (`<role>-<branch>-<tip12>`, the
lane's own form), writes the brief to `{SCRATCH}\<id>-brief.md`, then starts the job; a row of `self_test_arms.py`'s
`WIRING` holds the order. `register` is an ensure on the id, so the step says what to do with an earlier job at the same
tip: go on with it while it was never started, take `-2` after the tip once it ended. `decide.md` registers and starts in
one command, so its brief has only one place.

`Send-Held` in `orchestrate.ps1` read as the mailbox post for a HELD branch, the state of landing design 7.4 and 7.5 that
waits for the branch that holds it. It is not: its rows are loop design 3.2's, a DECISION row a `decide` unit answered
and the survey still reads DECISION. A HELD row never reaches it, and its subject and body name only DECISION and the
decide unit's three answers, so the text is unchanged. The word names two states in the two designs; the note of the
change says where.

### The landing's pull request body is kept within GitHub's limit (PB7152)

**What happened.** The second integration's landing passed its nine landing checks, stamped its entry, pushed and
published, and stopped at the last step: `gh pr create failed (exit 1): pull request create failed: GraphQL: Body is too
long (maximum is 65536 characters)`, `NOT QUEUED (exit 9)`. `enqueue.pull_request_text` built the body from the whole
DEVLOG entry and the commit list with no bound, and an integration's entry is its members' entries folded into one:
79,489 characters here. A second `land` would have built the same body, and exit 9 is an exit the landing lane retries
once, so a lane would have met the refusal again. The dry run stops before `gh pr create` and so never saw it.

**The fix.** `enqueue.bounded_body` builds the body in the first shape that fits: the entry, the branch and the commit
list; else the commit list as its count; else the entry cut after its last whole paragraph that fits, with a line that
names the entry's file, which the pull request adds. `body_size` counts UTF-8 bytes with each line end as two, so it is
never under GitHub's count. The fix-first line, which `land` appended after the body was built, is inside the bound.
`queue` refuses a `--body-file` past the limit with exit 2 before it pushes or opens anything.

**The replay.** `enqueue.py --self-test` lands an entry longer than the limit: the control is that the entry alone is
past it; the body is within it, keeps whole paragraphs only and as many as fit, and ends with the pointer, the branch and
the commits' count. The recorded landing, replayed with the fixed tool over the same range, gives 64,348 characters, the
body pull request 2777 was opened with through the tool's `queue` verb.

