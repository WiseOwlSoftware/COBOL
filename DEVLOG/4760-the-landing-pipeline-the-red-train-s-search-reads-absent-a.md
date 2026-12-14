## Entry 4760 — 2026-12-14 07:38 PST — The landing pipeline: the red train's search reads ABSENT, a Linux host outage waits, a red self-test is said at once, every recorded build step has a completion record, a verdict names an assertion's cause, the self-test legs leave the merge group's critical path, and a process job's kill on Linux reaches its nested jobs

The fifth integration of the landing pipeline's work: the items the fourth filed open, and those found while it was
gated and queued or while this one was built. Each was built on its own branch by a builder and merged here once. The
verdict lines quoted in a section are its builder's runs on that branch; the checks made at the head that lands are in
the last section.

### The red train's search reads the probe's ABSENT (PB7161)

A check the probed tree does not have counted as a probe that observed nothing. The base was probed twice, then gated
whole, to learn that a self-test a member adds is not main's. `train.locate` now reads ABSENT as an observation: at the
base it leaves the check to the members and asks for no control; with a member or a prefix of the merge, that tree does
not fail it. A red on a self-test the second member adds is located from three probes and no gate. On the code before,
the same replay answered the base's two probes with a request for the control, and the recorded incident cost three
whole-population gates and two probes.

MAIN RED reads a newer main the same way. A check passing or absent there leaves the record, and the record clears
when none is left. A record that moves with main keeps only the checks still main's: those failing there and those no
probe observed. Before, it moved with every check once one failed, so the health line, later briefs and the fix's train
carried checks main passes. A finisher already at work sees no change: its brief was written at its own base, where
each of those checks fails.

The replays are `test_train_lane.py` cases 0916, 065, 0650 and 0651 and the incident
`red-on-a-self-test-a-member-adds.json`. The builder ran each on the commit before its fix and on the branch:
`=== SELF-TESTS: RED — 2 of 2 failed ===` on the search before, `FAIL (111 cases, 420 expectations, 2 failed)` on the
record before, `=== SELF-TESTS: GREEN — 5 ran in 194s ===` on the branch.

### A red preflight names what a failed assertion compared (PB7163)

The fourth integration's first gate ended `PREFLIGHT RED ... no failed case's message names its cause` over a message
whose expected and actual lists named it. `failure_cause` took a failed case's first line and answered nothing when
that line was an assertion's header. It now returns the header and the labelled lines under it (`Expected:` and
`Actual:`, `Collection:` and `Not found:`) in one line, padding collapsed, cut by fair share so every part keeps its
start. For an `Assert.All` it returns the first failing item's index, value and error. A header that stands alone
still names none: `Assert.True()` and `Assert.False()` say nothing their header does not.

The message that filed the note now reads `Assert.Equal() Failure: Collections differ | Expected: string[]
["IlDisassembler.cs", ...] | Actual: OrderedIterator<string, string> ["AssemblyPackager.cs", "IlDisassembler.cs",
...]`. The recorded messages are xunit.assert 2.9.2's own, produced by the pinned package. No drift test holds them to
the package: when a new xunit changes a message's shape the rule answers nothing, the verdict says what it said
before, and the leg's output still carries the message.

### A Linux host outage is a wait the lane clears itself (PB7160)

Since the fourth integration a script change lands only with a GREEN Linux run, which the landing lane makes. When the
Linux host could not make the run, the attempt ended exit 2 and was retried once; after that every script branch
needed a hand. The tool now answers a question, `bash scripts/linux-gate.sh --legs repo-drift --ready`: the run's own
refusals by the same code, with no gate slot, no clone and nothing written. It answered READY in 8.61 seconds through
WSL. The lane's runner asks it before the run. A no of the host's ends the attempt in LINUX WAIT, exit 19: the account
is told once per outage, `lane_health` and `land_lane.py status` name the cause, and the tick asks again, at most once a
tick, in the worktree asked longest ago, until READY starts every waiting landing with no re-arm. A run that began on
READY and left no record still ends exit 2: a wait the question clears at once would start it again every tick.

One answer is not a prediction of the run: `NOT RUN [arguments]`. Every other refusal is decided by the same code for
the question and for the run, and the question differs from the run by exactly one argument. So the run is made on that
answer, and its own verdict is read. Without this rule every script branch cut before this change and landed after it
would have been refused as untested on Linux and handed to a finisher, for a tool that makes the run perfectly well.

Two siblings in the tool. The built self-tests leg read both test assemblies, ran only when `--legs` named both, and
said that the legs asked for "neither" when one was named; it runs when either is named, and its statements agree. And
a run of `--legs repo-drift`, the lane's own, built the whole solution a second time in the audit clone, 1 minute 51
seconds beside the first build, for no leg that reads it; the audit clone is built only for a leg that does.

### The gate says a red self-test the moment the runner finds it (PB7157)

The SELF-TESTS audit printed nothing until its runner ended. In the fourth integration's first pre-check two self-tests
were red within minutes, and the first word of either came after 930 seconds, the gate's test hosts running throughout.
The runner now takes `--red-file PATH` and appends one line to that plain file as each red self-test ends, after it has
printed the self-test's report. Nothing waits on a reader, and a failed append is printed and never fatal. The gate
reads the file four times a second and once more when the audit ends, prints
`⛔ SELF-TESTS: <self-test> ended RED — <its first failing line>` at once, records SELF-TESTS RED and stops its test
hosts then. The pre-check and a run of named audits print the same line.

What did not change: the runner runs to its end, so its block still names every red self-test; "the first red stops the
rest" still fires only when an audit ENDS red; a runner another audit's red stops, after it said a red of its own, is
RED and never STOPPED; and a hang is never written to the file, so SELF-TESTS HANG stands. On the code before, the
replay's red came at 0.2 seconds and the hosts were stopped at 60.7, when the audit ended.

Two things it leaves: the post-build self-tests are no audit, so the gate reads their reds when it joins them, with no
line at once; and hosts stopped sooner record fewer passes for the next gate to carry.

### The merge group's script self-tests run in shards (PB7164)

The merge group's wall was its two script self-test legs. The three groups before this change (runs 49277044832,
49224091437 and 49215534943) took 22.3 to 23.0 minutes: `Windows script self-tests 1/2` ended at minute 22.1 to 22.3,
`audits (selftests)` ran 9.3 to 11.2 minutes of a 15-minute limit, and the last Linux test shard ended near minute 11
in two of the three. The nightly's `Job limits` job was red on the audits job for that.

Each self-test's seconds were read from the job logs of run 49277044832 and the deal simulated for two to eight
shards; the model gives 1091 seconds for the Windows leg's first shard, which measured 1095. The Linux self-tests are a
job of their own, `linux-self-tests`, in every merge group, and the audits run in four legs, the longest 4.1 minutes.
Each sharded job states its count once, as its matrix list: `self_tests.ci_shard_findings` holds its name and its
`--shard` argument to that count and allows one such job a platform. `ci_bounds.py` counts a matrix leg's runs only
for the values the matrix lists, so a leg that is gone stops counting against its job's limit. Every job runs on the
runner label it had.

With the files as they were, no count reached the 12-minute target on Windows: four Linux shards were predicted to end
9.9 minutes after the run's creation and five Windows shards at 17.1, against 22.3. A whole file is the unit of the
deal, `test_lane_replay.py` alone ran 10.8 minutes there and `test_runs_and_locks.py` 7.5, and no deal puts the slowest
shard under the longest file: longest-first from the measured seconds gave 10.8 too. So the two files were cut (the
next section) and the shards dealt again.

### The two longest self-test files, and a planted gate order that never came (PB7166)

Those two files set the floor of every self-test run, not CI's alone: the second was about 400 of the 412 seconds of
the Linux run the lane makes before every script landing, and 465 to 544 seconds of a pre-check that found it stale.

Most of `test_runs_and_locks.py` was not work. Three gates of one arm each waited out a 60-second bound, 180 of a
run's 222 seconds: the fake gate host counted four test hosts for a planted order of events, but one of the four is
planted up to date and never starts, so the order never came and the wait ran to its bound. `gate_fake_host.py` now
states once which hosts a planted world starts, and a planted order that never comes turns the gate RED, which a
control proves. The 820-line case is 13 cases in three files, the same 69 expectation lines and the new case with its
control. The lane replay's sweep runs as six case files, one kind of crash at one point each, and a guard holds the
six to the kinds and points the replay declares.

On this host, through the runner with the clock proof: `test_lane_replay.py` went from 203.6 seconds to 1.5 and six
files of 32.1 to 42.3; `test_runs_and_locks.py` from 438.7 to three files of 15.1, 30.6 and 29.9. Dealt again from the
new seconds, by the rule that neither self-test job ends after the last Linux test shard: `linux-self-tests` in two
shards, predicted to end 7.7 minutes after the run's creation, and `windows-self-tests` in six, predicted at 10.4. The
next floor is `enqueue.py`'s own self-test, 303 seconds on the Windows runner. A full group is 41 to 42 jobs with 35 to
37 running at once, and the busiest moment of the 30 measured groups would ask for 69 runners where the
organization's limit is 60, so some jobs wait a few minutes for one.

Two limits the nightly's `Job limits` check also named were set by its rule, twice the longest recent run: the Linux
test shard's 30 minutes to 35, and the nightly self-tests' 60 to 65. The check reads GREEN on this branch.

None of the predicted ends is a CI measurement. This branch's own merge group is the first run of the layout; its wall
is written under PB7164 then.

### A process job's kill on Linux reaches every job its members start (PB7167)

Found while PB7157 was built. `ProcessJob` promises that its kill ends the root and every process of its tree and
returns only once all are gone. On Windows the tree is a job object, and a job inside it belongs to it. On POSIX the
tree was the process group the root leads, and a job a member starts leads a session and a group of its own: the outer
kill neither signalled it nor listed it, and returned as though the tree were gone. The self-test runner starts every
self-test as a process job and many self-tests start jobs, so a self-test stopped on Linux left its nested jobs
running. `detached.kill_tree` had the same fault.

On Linux a process is now a member when it is in the root's group while that group stands, or its environment as
`/proc` reads it names one of the tree's jobs, or its parent is a member; a job's id names the process that owns it, so
the tree's jobs are its own and every job a member started. `ProcessJob.start` adds the id whatever environment its
caller passes. `alive`, `cpu_seconds` and the kill read that one membership. The kill first stops every member, until a
read finds none running unstopped, so no child started during the kill is lost with its parent; then it kills each.
Every signal goes through a pidfd to the process the read found, never to an id another process took. The residue is
stated and pinned by a case: a process outside the group whose environment names no job of the tree and whose parent
is no member.

The replay is in the module's own self-test and runs on both systems: a job in a job, three deep with the mark removed
from each environment, an orphan adopted outside the tree, a member that starts a session and exits, and the residue.
On Linux, with the mechanism before put back under the new self-test, 13 lines fail. One case of the gate's self-tests
passed whether or not the runner's stop reached its slower self-test, which ended by itself; it now expects that
self-test gone when the audits return.

### Every step whose output the next build trusts is under a completion record (PB7159)

The fourth integration put the runtime's ReadyToRun images under a completion record, after a stopped build left a torn
image the next build read as finished. The same fault stood for every other step whose outputs the next build trusts
by their write times. Nine steps of the SDK now keep a record each: the compile (the assembly, its symbols, its
reference assembly and its documentation), the copy of the reference assembly, the two generated attribute files, the
application host, the dependency and runtime configuration files, the publish's dependency file, and crossgen. One
target, `CompletionRecord` in the root `Directory.Build.targets`, reads and writes them all. A hook calls it through
the MSBuild task with that file as the project, and each hook's inputs are its step's outputs and its output the
record, so MSBuild's own comparison skips the hook unless an output is newer than its record: a build that changes
nothing makes no call, and an output written after its record is always seen. The shape was decided by measurement:
with no guard, a no-op build of the solution took 10.16 seconds against 5.87 with the one record; with the guard its
median is 5.38 seconds against 6.21 before the change.

The replay stages a minimal executable beside the runtime and tears ten outputs, each with a write time newer than
every input: cut short, half written, or empty. Every output must come back byte for byte, and
the second build of the unchanged tree must compile nothing, rewrite no record and call the target not once. On the
build files before, exactly the ten new cases fail. One of them shows why a record is needed and a check by name is
not enough: an `AssemblyInfo.cs` of 0 bytes compiles without a word into an assembly with no version attributes.

The repository's drift tests refuse a nested build that does not pass `BuildProjectReferences=false`. A call of the
record is no build, and the judge now counts one instead of refusing it; a second test holds why it may, each way out
planted: the file names no SDK, imports nothing, holds no reference, and the record's targets depend on no other, have
none beside them and run no task that builds. The first build after this lands runs each recorded step once in every
project, since no record exists yet.

The CLI's pack was measured for the same change: 52.9 seconds and 64 records written the first time, 6.4 seconds and no
call the second. The measurement corrected three texts that said the tool package packs the CLI's publish today: the
project sets no `PackAsTool`, and its pack makes the library package.

### A restore never fails because the audit's source is unreachable (PB7165)

Every warning is an error here, and NuGet's package audit is on by default. So NU1900, the audit failing to reach a
source of vulnerability data, failed every fresh restore while nuget.org was unreachable: a CI job's, whose cache
holds its packages and not NuGet's HTTP answers, and now and then a staged restore of the build-graph tests. It was
seen once while the completion record was built: two build-graph classes red on `error NU1900: Warning As Error ...
Unable to load the service index for source https://api.nuget.org/v3/index.json`, with nuget.org answering a minute
later. NU1900 is the network's state, not the tree's: it is in `WarningsNotAsErrors`, and what the audit finds, NU1901
to NU1904, stays an error. The staged repositories of the build-graph tests audit nothing: their packages are the
tree's own, which the tree's restore audits.

The replay needs no outage. A library restores its one package from a staged directory source, beside a second source
on a closed loopback port; the build must exit 0 with every NU1900 a warning, and the restore's own record must show
the audit on. On the properties before, the same build ends `error NU1900: Warning As Error`. An unreachable entry
under `auditSources` raises NU1905 beside it, so a third fact refuses an audit source in the repository's
`nuget.config`.

### What the pre-check found at the merged head

Each run of `gate.py --audits-only` was made at the head that held the branches merged so far.

The first ended `GATE AUDITS: RED — CITATIONS RED` in 124.5 seconds: two section numbers of a design doc in a builder's
note, written with no document's name beside them, which the audit reads as clauses of the standard cited without an
edition. The note names the document beside each.

The second ended `SELF-TESTS: RED — 1 of 306 failed` in 1008.3 seconds, on the tree's drift test that holds every
append of the live tools to the one opener: the red file of PB7157 was appended with a plain `open(path, "a")`, by the
runner and by three fixture writes of its arms. All four go through `detached.open_shared_text`; no exemption was
added. The builder's own runs had not included that drift test, which reads every script and is no self-test of the
files it changed. It was also PB7157's first use on itself: the gate printed
`⛔ SELF-TESTS: scripts/selftests/_tree/one_opener/test_no_plain_append.py ended RED` nine to eleven minutes before the
audit ended.

The third, with the completion record merged, ended
`=== GATE AUDITS: GREEN — the gate's 45 audit(s) (full lane, base 1026d6e217e3) in 982.3s`, with
`=== SELF-TESTS: GREEN — 304 ran, 2 reused (inputs unchanged since a recorded PASS) in 846s`. The fourth, with the two
long files cut, ended GREEN in 317.4 seconds: `72 ran, 242 reused ... in 306s`.

### The completion records on a tree built before them

Every worktree built before this change holds the two records of the fourth integration under their old names and none
of the nine. Replayed in such a worktree at the head that merged the records: the first build of the solution ended
`Build succeeded.` in 122.8 seconds with 256 calls of `CompletionRecord`, 23 compiles and 21 crossgen runs, and wrote
every record; the second ended in 12.3 seconds with no call, no compile and no crossgen run. The two files of the old
names stay where they were, read by nothing.

### The checks at the head that lands

All at 63001036ff, the head that holds every branch of this entry, one after the other and each once.

- The pre-check: `=== GATE AUDITS: GREEN — the gate's 45 audit(s) (full lane, base 1026d6e217e3) in 767.8s`, with
  `=== SELF-TESTS: GREEN — 170 ran, 144 reused (inputs unchanged since a recorded PASS) in 638s`.
- The lane's readiness question: `=== LINUX GATE: READY (HEAD 63001036f, legs repo-drift: a run would start now ...` in
  4.0 seconds.
- The Linux run, made through the landing lane's own start with the unit and build-graph legs asked for too:
  `=== LINUX GATE: GREEN (legs selftests unit repo-drift build-graph selftests-built inert-watch; HEAD 63001036f) ===`.
  `leg selftests: GREEN in 108s` (294 ran in 93 seconds; the fourth integration's two runs took 412 and 416), `leg unit:
  GREEN in 180s` (46,390 passed), `leg repo-drift: GREEN in 111s` (354), `leg build-graph: GREEN in 112s` (12), `leg
  selftests-built: GREEN in 180s`, one build of the solution in 119 seconds. `linux_gate_record.py show` answers `proof
  for a landing of a tip that head covers`.
- The one gate, run 000001-20261214T152536Z, about eleven minutes: `=== BUILD-LOCAL GATE: GREEN — Conformance
  31,108/31,108 ran · Unit 46,202/46,202 ran · RepoDrift 354/354 ran · Characterization 39/39 ran · BuildGraph 12/12 ran
  (skipped 0) ... PREFLIGHT GREEN: 32,815 case(s) of 628 class(es) in 121.7 s, before the population`.

The pre-check was red twice on the way and the gate not once: both reds were found, fixed and re-run on what the fix
touched before any gate began.

### Filed open

- PB7168, the sibling PB7167's sweep named and did not fix: the test hosts' C# child tree is the process group alone on
  Linux, so a member that starts a session is neither killed nor listed. In work on a branch of its own.
- PB7158, the conflict phases' redesign, waits for 20 measured jobs or seven days of them.
- PB6581, the merge queue's target, stays open until a merge group measures it.

