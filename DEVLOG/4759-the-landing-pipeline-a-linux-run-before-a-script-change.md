## Entry 4759 — 2026-12-14 03:27 PST — The landing pipeline: a Linux run before a script change lands, a stopped build's torn output, the stamp's base control, a job's facts and the retired store, a traced git child's directory and the bump that asks every installer land as one branch

The lane defects that were open when the third integration reached `main` land here as one branch,
`integration-pipeline-4` (docs/rearchitecture/DESIGN-landing-pipeline.md). With it every part of that design is built.
Its section 0.1 names one item, the conflict finisher's redesign, which waits for figures the job records now carry
(kb/Work PB7158).

**What it carries.** The facts of a job, the phases of its wall time, the retired store and what the lanes' lines tell
of a job that waits (kb/Work PB7137). The READY stamp's base control (kb/Work PB7156). A stopped build's torn output
(kb/Work PB7145). The Linux run a script change owes before it lands, and the landing lane making it (kb/Work PB7154,
decided by the owner). The directory of a traced git child (kb/Work PB7147). The bump rule that asks every installer,
and the Linux host's line of the readiness check (kb/Work PB7155), with the toolchain bump that brought the WSL host
back to the manifest. The verdict on the gate's order (kb/Work PB7153). The rewording of two statements about what an
exit 12 waits for (kb/Work PB4354).

**How it was built.** Two of the parts were built by builder agents, each on a branch of its own, and merged here: the
stamp's base control (`pb7156-stamp-base-control`) and the torn output (`pb7145-torn-build-output`). The rest was built
on this branch.

### A job's facts, its phases, and the retired store (PB7137)

The jobs directory was counted before anything was written: 877 records and 20 brief and prompt files in one flat
directory, every record with an outcome, 459 of them with their last act over seven days before, the oldest from
2026-10-29. Every tick of both lanes read all of them. And no record held a fact: the measurement that started this
work (kb/Work PB7104) could say that the conflict finishers took 34 hours in 72 and nothing of where in the hour.

A job's record now holds each fact with its time, written where it happens: the registration, each start, the agent's
`finish`, each end, the lane's close. What a start did in its worktree is read by its runner as the agent exits, from
what the tools leave there: the first merge commit over the job's head, each gate run of the run store, each push in
the reflog of the remote-tracking ref. `lane_measure.py` prints the gaps between consecutive facts as phases, per role
and the conflict finisher first; the gaps sum to the wall time by construction. `lane_health.py` names a finisher in
flight past the 90th percentile of its present phase. This is the measurement; the conflict finisher's redesign is
decided from its figures (kb/Work PB7158).

The jobs step retires a job with an outcome, past seven days, that nothing lists, to `<coord>/jobs/retired/<yyyy-mm>/`.
Three things the note did not say were found while building it:

- **The clock.** The retirement compares ages, and the step read the wall clock. The self-test runner runs each test
  a second time with the clock moved 400 days forward, and under it the step retired the planted job of an existing
  replay (`test_review_lane_jobs.py`, case 050), which then failed. The step takes its clock from its caller.
- **The door back.** A job's id can be a function of its subject (`decide-<branch>-<tip>`, `main-<base>`), so a starter
  can form a retired id again. `register` is an ensure over the live records and the store: the retired job comes back
  with its outcome, and the starter reads that it already ran.
- **MAIN RED.** `jobs.main_red` reads the job a standing `main-red.json` names, and the survey lists no row for it
  once its branch is gone. Retired, it would have read as never registered and the lane would have started a second
  finisher for `main`. The subjects of every standing MAIN RED record are read as listed.

The lanes' lines said a job "is running" from its missing outcome alone, so a finisher refused its worktree read as
running for as long as it waited. `jobs.narration` says what a job waits for in the words its refused start wrote, and
the review lane's five plan lines use it. `jobs.standing` keeps its words, since the recovery and the close compare it
with DEAD and a refused start must stay DEAD to them.

The replays are `scripts/selftests/orchestrator/jobs/test_facts.py`; its first case reads a real repository through
the fixture, which is where the reflog's form was proven (a fetch that moves the same ref is not a push). Ten rules
were taken out of `jobs.py` one at a time; the file went red on each.

### A traced git child's directory (PB7147)

The bounce of pull request 2778 was a self-test with a verdict per host: the tracer recorded a git child's path
arguments from the tracing process's directory, and judged the child's directory by the host's path rules. The tracer
now records them from the directory git resolves them in, and a git child that runs neither in the repository nor in
one of the run's own directories is an UNKEYED READ.

The rule's first run over the 302 self-tests found something nobody was looking for. The command guard's self-test
(`scripts/hooks/test_forbidden_commands.py`) hands the guard commands that name host paths, and the guard runs git in
them to ask whether they are repositories. On this box two of those paths are the owner's own repositories, so the
self-test had been reading them at every run. Its cases now name a directory of the run's own that does not exist.
The second red was the tracer's own new arms, which started git themselves and are now driven through the fixture.
The two workarounds the bounce's fix carried (a renamed work file in `test_ready.py`, a docstring in `settle.py`) are
gone.

### The bump asks every installer, and the WSL host is back on the manifest (PB7155)

`toolchain.py bump` took CPython 3.15.3 on 2026-12-11 with uv at 0.13.14, whose download list has no 3.15.3. WSL and
the cloud image install CPython with uv, so the WSL host could not be brought to the manifest by any run of its setup
script, and `scripts/linux-gate.sh` stopped NOT RUN on this box from that day. Three pull requests bounced on a
Linux-only red in the 27 hours before this work, with the tool that reproduces one unusable.

The rule: the CPython the bump takes is the newest that every installer of the manifest can supply. A first shape of
it, a state of its own in `Newest.state`, broke five existing arms that hold "an installable tool ahead of its
publisher stays LATEST", and was taken back out; the rule is a note on the Python row. The readiness check prints a
second line for the Linux host, so a session hears that the Linux tool cannot run before a landing needs it.

The host itself was fixed in the same change. The owner ran the setup script from `main`, and it stopped exactly where
the count said it must (`No download found for request: cpython-3.15.3-linux-x86_64-gnu`). The instruction he had been
given named the script and not the bump it needed first, which was this session's error. The bump moved `UV_VERSION`
to 0.13.15, one line in each copy of the manifest and a commit of its own; run from this worktree the script ended
`[wsl-tooling] DONE` with the host check GREEN, and the Linux host's line reads OK. uv is a host-scope tool, so the
bump opened no window in which another gate on the host stops. The cloud environment's setup script is still to be
pasted again, which is the owner's.

### The gate's order stays (PB7153)

The claim under test was this session's own: that the gate should wait for its audits before it takes a slot. All 140
verdict files on the host were read. Of 69 code-lane gates that touched tooling, 8 ended red on SELF-TESTS after a
host had run. Waiting for the audits would add a median 5.5 minutes to each of the 41 green gates to bring those 8
verdicts 45 minutes sooner in all. The order stays, and the claim is withdrawn. What the count did show is that the
runner knows of a red self-test minutes before the gate prints a line, which is filed on its own (kb/Work PB7157).

### The READY stamp decides a red no path explains at the branch's merge base (PB7156)

The train lane's READY stamp turned a branch back only when a red audit's finding line named a path the branch
changes. Every other red was answered UNATTRIBUTED, the round was parked and its account told. So a READY branch waited
for a hand on a red nobody had shown to be its own, and one red on main parked every READY branch on that base, one
notice each.

A red no path explains is now named as checks in the probe's spelling, and the lane's stamp runs each again, alone, at
the branch's merge base with `origin/main`, in the stamp worktree under its lease and a gate slot of the landing class.
A check that passes at the base, or that the base does not have, is the branch's: RED, turned back, the control named.
Every red check failing at the base too is the base's red, and the report is stamped with the base's stamp and stays
READY. Anything else is refused, started again, then parked. One answer per base and check is kept, so seven branches
on one base cost one control. UNATTRIBUTED is gone; a stamp journal that still holds it reopens its round and the next
stamp decides it.

The replays are the recorded incidents: POINTS RECORD 85 of train 20261213T013219Z (green at the base: turned back)
and main's census pin red of 20261212T074209Z (red at the base: the base's stamp). With main's 13 production modules
checked out over the branch's, the seven case files read `=== SELF-TESTS: RED — 7 of 7 failed ===`. The probe gained
the answer ABSENT for it, which the red train's search does not use yet (kb/Work PB7161).

### A build stopped while it writes an output leaves nothing the next build trusts (PB7145)

A gate stopped mid-build left crossgen's runtime image at 0 bytes, and the build had already copied it into 20
folders. The next gate built incrementally, found every output newer than its inputs and kept the empty files. Every
compile of a COBOL program then failed CS0103, while the preflight said only that a derived or pinned file was stale,
and the worktree's owner cleaned it by hand.

The repository's `Directory.Build.targets` now records the crossgen images a build finished and deletes any image it
has no record of before crossgen's own up-to-date check, so exactly that image is compiled again. Every copy into an
output or publish directory is made by equality. The ANTLR generator generates beside `Generated/` and moves only
whole files in. A torn runtime image is an error at the copy, and in the compiler a `CompilerDeploymentException` that
names the file (`cobol` exits 72 with the message alone, never an internal compiler error). The preflight's fail-fast
line carries a failed case's own cause.

`InterruptedBuildDriftTests` replays the stop on a staged repository: it tears each image in turn with a write time
newer than every input and builds again. Its builder reported it red on main's build files and green on the branch.
The merge met the stamp's base control twice: both added a field to `gate_legs.PreflightReading` and both added a
`case_13` to the preflight verdict's test, and both sides are kept. What the sweep named and did not cover, the SDK's
own compile and its generated files, is filed (kb/Work PB7159).

### A Linux run before a script change lands, made by the landing lane (PB7154)

Three pull requests bounced in the merge queue in 27 hours on a Linux-only red of a script self-test they had changed.
The note asked the owner whether `enqueue.py land` may refuse a change that touches `scripts/**` until `bash
scripts/linux-gate.sh --legs repo-drift` is GREEN at its head. He answered "Yes" on 2026-12-14. A refusal with nobody
to make the run would have stopped 5 of the last 13 trains for a finisher, so a second question went to him the same
day: may the lanes start that run themselves, inside a landing, holding a gate slot? "Yes" again. Both answers reached
this session through the coordinating session.

The tool writes a record of each run that tested a head, and holds one of the host's two gate slots while it runs. The
landing reads the record after the gate's own: a change that touches a script and has no GREEN run covering its tip is
exit 14, `UNTESTED ON LINUX`, before anything is merged. The landing lane's runner asks the same question first and
makes the run when it is not yet made, then starts the landing. A change that touches no script runs nothing on Linux.
The standing rule that no gate or landing script starts the tool is restated, not given an exception:
`scripts/test_linux_gate.py` holds the tool to ONE STARTER, and DESIGN-test-build-ci.md section 3.15 opens with the
rule as it now stands.

The runner's replay found a defect before any landing ran. The attempt's log is opened for append alone, and Git for
Windows' bash cannot write to such a handle: every line the tool printed was lost, its verdict line among them, so the
lane would have read every run as one that left no verdict. Control: with the handle the planted `echo` exits 1 and the
log is empty; through a pipe it exits 0 and the line is there. The start copies the tool's output through a pipe.

Three decisions were taken while building. A branch cut before the tool wrote a record owes no run until it merges
main, since its own tool can leave no proof; refusing it would have sent every script branch in flight to a finisher
whose whole work is a merge. A Linux host that cannot run the tool ends the attempt as the lane ends any cause in the
environment, one retry and then the operator, and the hand that needs afterwards is filed (kb/Work PB7160). And the
run is never made beside a gate of its own worktree. One run of the asked legs took 9 minutes 24 seconds on this host,
7 of them the 283 Linux self-tests.

### An exit 12 waits on the gate lock alone (PB4354)

Two statements said that a landing answering exit 12 also waits on a Linux gate: the lane's action text for a waiting
branch and the exit table of DESIGN-orchestrator-loop.md. No landing has waited on one since the Linux half left the
per-change gate. Both are reworded. The note had been retired in a mass retirement without its fix.

### What the pre-check found before the gate (PB7162, PB7145)

The pre-check (`python scripts/gate.py --audits-only`) at the branch's head ended `SELF-TESTS: RED — 2 of 283 failed`
in 15 minutes 30 seconds, before any gate slot was taken.

One was the branch's own. `scripts/test_held_analyzer_output.py` builds a scratch copy of the source generator's
project and stages the build's shared files by name. The torn-output fix added a targets file at the repository's root
that src's targets import, and the list did not have it: `error MSB4020` at the import. The list has it now, and the
import stays unconditional, so a staged copy without the file fails by name.

The other was older than the branch and would have looked like a flake to run again. The control arm of
`scripts/process_job.py`'s self-test started a plain child and read at once that it may be throttled. Its comment said
the child ran outside every watched job. Under the runner it never does: each self-test is the root of a watched job,
and each watching job's sweep opts every descendant out of power throttling every 0.2 s. The control passed only while
it won that race. A control experiment showed it: outside a watched job a plain child reads throttle-able at every
delay; inside one it reads so up to 0.1 s and not from 0.3 s on. A watching job acts on a process once, so the control
now puts its process back in the default state and reads again until the reading stands, with no wait. Replayed with
every process handed back half a second late inside a watched job, the old code fails and the new passes (kb/Work
PB7162).

### What the gate's drift stage found (PB7145)

The first gate ended at its preflight, 115.8 seconds in, on one case of 31,531: the rule that only a named list of
source files may read PE metadata. The torn-output fix checks that a file of the compiler's deployment is a whole
assembly, with `PEReader`, in `AssemblyPackager.cs`, which was not on the list. Its builder had run a subset of the
Unit project that did not hold the class. The file is on the list now, with its reason beside the source listing's
three readers: it reads the headers and whether the metadata is an assembly's, and no repository attribute. Routing
the question through the runtime's index, as the build-identity question is routed, would have moved the runtime's ABI
pin for something no program asks at run time.

The verdict line said "no failed case's message names its cause". The message did, in its expected and actual lists.
That is filed (kb/Work PB7163).

### The checks at the head that lands

At 899158079c, in this order. The pre-check, `python scripts/gate.py --audits-only`: `=== GATE AUDITS: GREEN — the
gate's 45 audit(s) (full lane, base f04ba90facea) in 215.5s`. The gate: `=== BUILD-LOCAL GATE: GREEN — Conformance
31,108/31,108 ran · Unit 46,202/46,202 ran · RepoDrift 352/352 ran · Characterization 39/39 ran · BuildGraph 8/8 ran
(skipped 0)`, run 000002-20261214T105925Z, about ten minutes, 960 passes carried from the red run before it. The Linux
run, made through the landing lane's own start with the unit and build-graph legs added: `=== LINUX GATE: GREEN (legs
selftests unit repo-drift build-graph inert-watch; HEAD 899158079) ===`, with Unit 46,390 passed, the first Linux run
of the torn-output fix's C#. The branch's own landing check, dry: `899158079c87 is covered by the GREEN Linux run at
899158079c87 (the change touches 51 path(s) under scripts/ ...)`, then `=== ENQUEUE: DRY RUN — would stamp and queue
it`. The landing itself is made by main's tool, which has no Linux check until this change merges.

Two gates ran on this branch. The first ended red at its preflight in 115.8 seconds; the second is the green one.
Three pre-checks ran: the first was red on two self-tests, and each later head was green. An earlier Linux run, at the
head before the gate's fix, was green on the legs selftests, repo-drift, build-graph and inert-watch.

### Filed open from this work

kb/Work PB7157 (the gate says nothing of a red self-test until its whole audit ends), PB7158 (the conflict finisher's
redesign, from the figures), PB7159 (the SDK's incremental steps under no completion record), PB7160 (a Linux host
outage needs a hand per branch afterwards), PB7161 (the red train's search does not use the probe's ABSENT) and
PB7163 (the fail-fast line does not carry an assertion's expected and actual). The last four are being built as the
next integration.

