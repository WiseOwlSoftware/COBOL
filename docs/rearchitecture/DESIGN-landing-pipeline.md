# DESIGN — The gate's observation and verdict, the drift stage, settlers, pins and the worktree lease

Scope: how the local gate (`scripts/gate.py`, run by `pwsh scripts/build-local.ps1`) and the test harness observe a
test, what a gate's verdict means when a case was not observed, the tests that start a build, the drift stage, the
settlers that recompute derived counts after a merge, the shape of a pin, and the worktree lease a gate runs under. The
gate's contract and CI are `DESIGN-test-build-ci.md` (section 0 and section 3.14).

The file keeps its name and its section numbers because code and tests cite them (`DESIGN-landing-pipeline.md section
3.1`). The sections that described the retired landing lanes (trains, the review and landing lanes, their jobs, the
driver and their measurement) are deleted, and their numbers stay unused. Their history is in `DEVLOG/` and git.

## 1. The measured basis

A measurement of the gates over two weeks (kb/Work PB7073) found that most gate-hours spent on gates that answered
nothing went to four mechanisms, each with the remedy this design builds:

| Mechanism | Root cause | Remedy | Section |
|---|---|---|---|
| D. A test host could not observe a child process, or the host ran out (39 gates, 34.3 h) | The verdict asked WHY a case was not observed (a host-resource signature) before calling it unjudged; with no signature it called a missing observation a test red | The verdict reads the KIND of evidence: a non-observation is never a red. It is observed once more; a second one is a red with a named case | 3.1 |
| D1. `AnalyzerBuildsOnceDriftTests` (14 gates, 14.0 h) | A Release build, with its nested publishes, started inside the loaded test phase of every gate, to prove a property only the build files can change | Build-spawning tests are a keyed target of their own that runs alone and only when its inputs changed | 3.2 |
| D2. Child produced no output, file in use, `git ls-files` hang (15 gates, 10.2 h) | The observer watched and killed one process of a tree; a grandchild held files and the pipe. One `git ls-files` per test process decided 51 files of tests | The observer owns the tree (a job object); the gate lists the tracked files once and hands the list to every host | 3.3 |
| C. The same pin or census red on unrelated changes (30 gates, 10.4 h) | A change edited code without its hand-judged pin; a pin held a count or a hash that two correct branches merge into a wrong value | The drift layer runs as a stage before the population; derived counts are settled after every clean merge, and no pin holds a scalar summary | 5 |

## 2. The rules

1. **A verdict needs an observation.** A case that was not observed (the harness says so, the host died, the case never
   ran) is UNJUDGED: never passed and never red. Nothing asks why before saying so.
2. **The unit of re-observation is the case.** What was not judged is observed again exactly once, by a gate that runs
   only what the last one did not pass. Twice unjudged is a red that names the case or the host. An assertion that
   failed is never observed again to turn it green, and a case judged only the second time is filed as a kb/Work
   defect.
3. **One lease per worktree**, taken by everything that writes there and read by everything that would (section 9.1).

## 3. The gate: observation and verdict

### 3.1 A non-observation is UNJUDGED

The harness already draws the line: `ProcessObserver` throws `HarnessNonObservationException` ("NOT a value mismatch and
NOT a compiler verdict") after its own two attempts. The gate reads it as a failed case and asks `host_resources.judge`
whether a host-resource signature explains it; the `starved-child` row answers only when both attempts saw the host 90 %
busy. The measured non-observations at 52 to 64 % busy have no row, so without this rule they would be test reds.
The question "why was it not observed" has no reliable answer on this host, and the verdict does not need one.

**The rule.** The gate classifies each failed case of a host's trx, and each host, by its evidence (`Gate._verdict`:
`host_resources.judge` reads the signatures, the watchdog names a hang, `gate_legs.host_died` a death). The rows are
asked in order, so a signature takes a case first: a non-observation on a host 90 % busy in both attempts is UNJUDGED
(host), one with the processors to spare UNOBSERVED. One function applies the first two rows and FAILED to a host's
failed cases (`gate_verdict.classed`), over the run's one judgement of its red hosts (`gate_legs.host_judgement`), for
every stage that reads them: the population's verdict (`Gate._unobserved`), the preflight's (`gate_legs.read_preflight`,
in the gate and in `scripts/preflight.py`). No stage has a classifier of its own:

| Evidence | Class | Verdict when it is the only kind |
|---|---|---|
| The error type is `HarnessNonObservationException` | UNOBSERVED | `NOT RUN [unobserved]` |
| A primary host-resource signature (`host_resources.SIGNATURES`), or a secondary one beside it | UNJUDGED (host) | `NOT RUN [host-exhausted]` |
| A case the listing holds that no trx reports, in a host the watchdog killed or that died | UNJUDGED (not run) | `HUNG`, or `NOT RUN [host-died]` |
| Anything else | FAILED | `RED` |

A host DIED when it is red, the watchdog did not kill it, and its log carries vstest's `The active test run was aborted`
(`gate_legs.HOST_DIED`, vstest's words when a test host process crashes, its trx short of the listing); the third
row is its class when its failed cases are none or all UNOBSERVED. A preflight host that hangs or dies ends the gate at
the preflight (`Gate._lost`), as a preflight red ends it RED, and so does a preflight whose failed cases are all
UNJUDGED (host) or UNOBSERVED: `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]` (exit 2), naming the cases, the
stage and that the whole population did not run. Its record holds them as the population's would (`unjudged` by host
file stem, `preflight-<assembly>`; `unobserved` by assembly) with its tree and keys at the end, so the next gate of the
tree carries the preflight's passes and runs the rest: the unjudged cases and the population. `Gate._lost` reads the red
hosts as `Gate._verdict` does (`Gate._judged_reds`), so a red beside the loss (an exclusive stage's test red, a case
lost twice, an audit's or the corpus's reason) ends it RED with the loss named apart. `scripts/preflight.py` prints the
gate's verdict and words (`gate_verdict.unjudged_named`, `unobserved_named`), exit 2: no verdict, run it again. A gate
with one FAILED case is RED and names the unjudged cases and lost hosts apart, as it does for host exhaustion. The
record keeps one map per class: `unobserved` (by assembly, the cases), `unjudged` (the host's, also written to
`<run>/unjudged.txt`), `hung` (the watchdog's records) and `died` (by host file stem, the log's line). Nothing is run
again inside the gate.

**The second observation.** A gate that ends `NOT RUN [unobserved|host-exhausted|host-died]` or `HUNG` is no
verdict; the answer is to gate the same tree again, in the same worktree. What that gate runs is the pass carry's rule
(`gate_reuse.PassCarry.carry`): an assembly whose red its trx explains runs only the cases it did not pass, so
UNOBSERVED cases run without their population; an assembly whose host died or was killed runs whole again, beside
nothing else, because the other assemblies' passes are carried. `gate_reuse` hands the second gate what the first could
not judge at every key both share, whether or not the first passed anything there (a hung host writes no trx, and a
preflight that hung ran no population): `Carry.unobserved`, `Carry.hung` and `Carry.died`, the record's
`unobserved_before`, `hung_before` and `died_before`. After a settle (section 5.3) the loss history is the settle
commit's: the gate reads the three again from the carry at the settle commit's keys (`Gate._losses_carried`), so a
loss counts only at the key it was observed at. The verdict rule has one arm for it, **`RED — UNJUDGED TWICE`**
(`Gate._twice`, wherever a gate ends for a lost host: the exclusive stage, the preflight, the verdict): a case UNOBSERVED
in the carried run and UNOBSERVED again; a host HUNG again in a name the first hang named (`gate_reuse.hang_names`: the
tests its stacks name, or the host itself, `<assembly> host hung`, when they name none); a host that died again. Each
counts only in a run whose host shows no resource signature, so a loss in a host-exhausted run is still handed forward
and counts when the next run is clean. A second run that is itself host-exhausted counts for nothing.

**A case observed only the second time is named.** A GREEN gate names in its record's `observed_again` each case and
host its carried runs could not judge (a case by its name, a hang by the tests it named, a host by
`gate_verdict.host_case`: `<assembly> host died`, `<assembly> host hung`). Each one is a flake to file as a kb/Work
defect, naming the case in its `flaky_cases` frontmatter, and to fix at its root: the second observation keeps an
unmeasured case from reading as a red, never lets it be forgotten. No failed assertion is observed again anywhere.

**What this cannot hide.** A change that makes a child hang, a host hang or a host die fails both observations and is
red. A change that only slows a child passes the second observation; no assertion measured its speed before either
(the suite refuses wall-clock assertions).

`host_resources.judge` keeps its table: it still names the resource in the verdict. Whether a non-observation is a red
is not its question.

### 3.2 Build-spawning tests are a target of their own

`AnalyzerBuildsOnceDriftTests` copies the runtime and analyzer projects to a scratch directory and runs `dotnet build
-c Release` twice there, inside the RepoDrift host, while three other hosts run the population on every processor. Its
build used 10 seconds of processor time in six minutes and outlived its kill: it waits on something this host does under
load, and twelve recorded attempts have not named what. The test is sound in what it asserts and unsound in where it
runs: the property (the analyzer compiles once in a build and not at all in a second) can only change when a project,
props or targets file changes, and the test pays a nested Release build in the most loaded minutes of every gate.

- A new test target `build-graph` in `scripts/build_targets.json` (assembly `WiseOwl.Cobol.Tests.BuildGraph`) holds every
  test that starts a build (`dotnet build|publish|msbuild|pack`). Its `inputs` are the build files (`*.csproj`,
  `*.props`, `*.targets`, `global.json`, the analyzer's sources), so the gate's own rule applies: a target up to date at
  its key does not run. A change that touches no build file never runs it.
- The gate runs the target in an **exclusive stage**: after the solution build and before the preflight, with no other
  host of this gate started and no other gate running. `build_targets.json` declares the stage (`"stage":
  "exclusive"`); `gate_legs` runs exclusive targets one at a time, and for the stage the gate takes every slot of
  `gate_slot` (`GateSlots.widen`: it gives its own slot back and waits in the FIFO until no slot is held, so two gates that
  both widen never each hold one slot and wait for the other's; then it holds every slot and gives the extras back with
  `Slot.narrow`). The wait is paid only by a change that touches a build file.
- The new assembly is added where every test assembly is named: the solution, `build_targets.json`, the weights file and
  the CI workflow's shards.
- The drift test `NoBuildInThePopulationDriftTests` scans every other test project for a child process whose file name
  or first argument starts a build, and fails on one: the next such test is refused where it is written.
- The wait itself is a defect of its own, still to be named. In the exclusive stage a wait is a clean observation (one process tree,
  section 3.3, and a quiet gate), which is the evidence its twelve addenda lacked.

### 3.3 The observer owns the tree; the tracked-file list is handed down

A child is rarely one process: `cmd.exe /c probe.cmd` runs `cobol`, a node dry run runs python and git, a build runs its
compilers. An observer that measures, kills and waits for the first process reads the shell's "0.0 s of processor time"
while its child does the work, kills the shell and leaves the child running, hands its caller a `stdout.bin` the `cobol`
grandchild still holds (an `IOException`, a test red), and retries over a directory a killed build's analyzer dll still
holds. The unit of observation is the child's tree.

- **One launcher.** `tests/_shared/ChildTree.cs` starts every child a test runs, through the two instruments
  (`ProcessObserver` for a child that runs to its end, `LiveProcess` for one a test talks to). The one child .NET's start
  cannot give, a Windows pseudoconsole's (`PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE`), `WindowsPseudoConsole` starts with
  `CreateProcessW`, suspended, and `ChildTree.Adopt` makes it a tree before it runs: put in a job of its own, then
  resumed. Its run returns once the whole tree has ended, so a process its script left running (`start /b`) has finished
  writing before the console-device tests read their capture (through `HeldFile`), and a run out of time reads the
  tree's time, processes and managed stacks, kills it, and raises the non-observation naming them, as the observer does.
  The RepoDrift sweep `ProcessObservationDriftTests.NoTestSource_StartsAChildOutsideTheLauncher` reads every committed
  C# source under `tests/` for a start by the runtime (`Process`'s and `SafeProcessHandle`'s starts, the start-arguments
  types, a `Process` made to be started: `new Process` or `new System.Diagnostics.Process`, or a `StartInfo =` as a
  target-typed `new()` takes it) or by the operating system's own call, called or bound (`CreateProcess*`,
  `posix_spawn`, `fork`, `exec*`), and for `ChildTree.Start` or `ChildTree.Adopt`, and allows each only where it names
  its reason: the launcher; `WindowsPseudoConsole`; the planted program of `HungChildStacksTests`, whose own starts run
  inside its tree; the store's fork churn in `CommitRollbackRuntimeTests`, which must inherit every handle;
  `CompileWorkerDriftTests`, whose cases quote starts as text; and, for a tree, the two instruments, the pseudoconsole
  runner and the launcher's witnesses.
- **Windows: a job of the tree's own, from birth.** The child is started by .NET with
  `ProcessStartInfo.InheritedHandles = []` and `StartSuspended`, assigned to a job made with
  `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE` and no breakaway, whose one handle is the host's, and then resumed. It runs no
  instruction outside the job, so a child that makes a job of its own at its start (node's libuv) is in the tree with
  everything it starts: its job nests under the tree's, and nothing breaks away past the tree's. A job assigned after the
  child runs loses that race with `ERROR_ACCESS_DENIED` (the five reds of
  `ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm`; 25 refusals in 40 starts with the assignment held back
  up to 100 ms). The host's death closes the job's last handle and the tree dies with it, so every child a test starts
  dies with its host; a process the product itself starts inside a test host (`ServerActivation`'s servers) is its run
  unit's to end, and whatever outlives a host is ended by the gate's own job (`scripts/process_job.py`). A birth that
  fails is undone (`ChildTree.Abandon`, in the order `ChildTree.Undo` keeps apart from any process so that a kill that
  fails can be read): the root is killed, since one the job refused would wait suspended for ever, and
  released, the job is released, and the caller reads the birth's own error; a kill that fails too is recorded in the
  observation log, never raised in its place. .NET's suspended start keeps the root's first thread in its
  `SafeProcessHandle`, resumes it there (`Resume`), and closes it when that handle is released (with the `Process`); the
  pseudoconsole's `CreateProcessW` thread handle is `WindowsPseudoConsole`'s, closed when its run ends.
- **Why .NET's start and not a `CreateProcessW` of the harness's with `PROC_THREAD_ATTRIBUTE_JOB_LIST`** (decision).
  The explicit handle list (`InheritedHandles`: the three standard handles and nothing else) is started under the shared
  side of .NET's process-start lock, and a start that inherits every inheritable handle (`ServerActivation`, run in a test
  host) takes its exclusive side, so no concurrent start inherits the child's pipe ends and no process outside the tree
  holds a pipe the observer reads to its end. A `CreateProcessW` of the harness's runs outside that lock, and the one
  public way into it (`WindowsProcessStartArguments.Start`) hands its arguments as pointers, unsafe code no test project
  builds. Started suspended, assigned, resumed is the same birth in the job, and the shape `scripts/process_job.py` uses.
- **Linux: what `/proc` reads, by the scripts' membership.** `StartDetached` makes the child call `setsid` between its
  fork and its exec, the one way .NET starts a child in a group of its own, so it leads a session and a group, and its
  environment carries the tree's mark (`JobMark`, the variable `WISEOWL_PROCESS_JOBS`): the ids of the jobs the host is
  in, with the tree's own id added, as `scripts/process_job.py`'s process job writes it. A process is a member when it is
  in the child's group while that group stands, or its `/proc/<id>/environ` names one of the tree's jobs (its own, and
  every job a member started: an id, `<pid>.<start>.<n>`, names the process that started the job), or its parent is a
  member. So a member that starts a session of its own (a process job's root, a daemon) stays in the tree at any depth,
  and a process job inside a test's tree and a test's tree inside a process job are each in the other's. The variable
  and the id's format are one contract across the two languages, one function on each side for each part, which
  RepoDrift's `ProcessObservationDriftTests.TheTreesMark_IsTheProcessJobsMark` holds equal. The members are read from
  `/proc/<id>/stat` and `/proc/<id>/environ`; a zombie holds nothing and runs no more. THE RESIDUE, a stated limit: a
  process outside the group whose environment names no job of the tree (replaced at an exec, as `env -i` and `sudo` do,
  or not the host's to read) and whose parent is no member (it exited) is outside the tree. Two consequences, by
  decision. A dead host does not take the tree with it: `PR_SET_PDEATHSIG` fires when the forking thread ends, which
  would kill a healthy child when a pool thread retires, and the Linux runs are CI's merge group and WSL legs, whose
  runner ends every process it started. And a .NET named synchronization object a test shares with its child is named
  `Global\…`, because .NET scopes any other name to the session on Linux (`HungChildStacksTests.LockName`).
- **Measured, killed and waited for whole.** The tree's processor time is the job's accounting (every process that ran
  in it, ended or not) on Windows and the members' `utime + stime + cutime + cstime` on Linux, a zombie's included (a
  member reaped by a process outside the tree takes its time with it). The kill is `TerminateJobObject`, or on Linux a
  freeze and then a kill: every running member is stopped (`SIGSTOP`) and the tree read again until no running member is
  left unstopped, so no child a member starts as the kill runs is lost with its parent, and then each is killed
  (`SIGKILL`). Every Linux signal goes through a pidfd opened before the process is read again (glibc's `pidfd_open` and
  `pidfd_send_signal`: .NET signals a process by its id), so it reaches the process the read found or none, never one
  given its id after the read. The tree has ended when no process of it runs: on Windows the wait holds a `SYNCHRONIZE`
  handle to every process the job lists, opened before a kill, and the tree has ended when the list holds no process it
  has not seen signaled, because Windows drops a process from the list before it closes that process's handles
  (`scripts/process_job.py` measured it, 18 kills of 50); on Linux when a read of `/proc` finds no member running, which
  takes a read at every end, since an empty group says nothing of a member in a session of its own. A group the read
  finds empty (`kill(-group, 0)` answers `ESRCH`), or whose id a process other than the root holds, is never read or
  signaled again, because its id may then lead another process's group.
  A listed process the Windows wait cannot open has ended only when `OpenProcess` answers `ERROR_INVALID_PARAMETER` (no
  process has the id); any other refusal (access denied, a resource the host has run out of) leaves a live process
  unopened, and the wait looks again until its deadline and names it (`ChildTree.OpenRefusalIsAnEnd`). What the Windows
  wait does not see, by decision: a process it never listed, born after its last listing and gone from the list before
  the next (one the kill ends as it is created, a short-lived grandchild that exits while its parent is waited on), can
  still be closing its handles when the wait returns. Only a completion port on the job (`JOB_OBJECT_MSG_NEW_PROCESS`)
  names every process born in it, and its messages are documented as not guaranteed to arrive, so it would not close
  the gap; the measured reds were long-lived holders, each listed and held, and a file such a process still holds makes
  the read after it (`HeldFile`) or the retry's directory reset a non-observation, never a red.
  The observer waits for the root and then for the tree within the budget. A tree
  still alive at the budget is killed and the attempt is `TimedOut`, its detail "its tree had used X s of processor time;
  N live process(es): process <id> (<name>), …" and the line naming the file of the managed stacks of every process of
  the tree, read before the kill (`HungChildStacks.Capture`, handed `ChildTree.Live`): an orphaned grandchild's among
  them, which a walk of parent ids from the root misses. On Linux, Yama's ptrace scope 1 (Ubuntu's default: CI's and
  WSL's) lets the host read only its own descendants, so an orphan the kernel has given to another parent is named in the
  file with the reason it was not read. A process of the tree still alive `KillWaitMs` after the kill makes it
  `SurvivedKill`, which names every survivor and carries it held (`SurvivingTree` of `HeldProcess`: on Windows the handle
  the wait opened before the kill, moved out of the tree's hold; on Linux its id and its start time), so the retry waits
  on what it holds after the tree is released, never on an id another process may have taken, and releases it after.
  The survivors are the processes not seen to end when the wait ran out, each held handle read at that moment, so a
  process that ended while another was waited on is not among them; a listed process the host could not open is named
  as one whose end cannot be seen. The retry's directory reset therefore runs after the tree has ended, with no killed
  process holding a file of it.
- **The output is read to its end, bounded.** Once the tree has ended no process of it can write the child's pipes, so
  their end comes as soon as the pumps run, and the observer reads them `DrainWaitMs` (5 s) more. A process outside the
  tree that still holds one (on Linux THE RESIDUE above: a descendant in a session of its own whose environment has lost
  the tree's mark and whose parent has exited, keeping the stdout it inherited) makes the attempt `OutputHeld`, a
  non-observation whose detail names the processes whose `/proc/<id>/fd` link to the pipe, and its output is not
  returned. `LiveProcess`'s
  kill reads its stderr the same way and raises the same non-observation. Its dispose kills as its kill does and records
  what did not end in the observation log instead of raising it: a dispose runs while the test's own failure may be on
  its way out, and a test disposes its live processes in a loop before its directory. `LiveProcess.WaitForExit` waits
  for the program itself, unbounded by its own design: a message server the program activates outlives it
  (DESIGN-message-control.md 5.4.5), and its kill at the dispose ends the tree.
- **A file read after the child is read after the tree.** `OemConsoleCli.Run` reads its captures through `HeldFile` once
  the observation has returned, and `WindowsConsoleDeviceTests` once the pseudoconsole's tree has ended. A read another
  process refuses then (Windows: a sharing or lock violation; Linux:
  `EWOULDBLOCK` from the advisory lock .NET takes for a `FileShare`) is a `HarnessNonObservationException` that names the
  holders (Windows: the Restart Manager's `RmGetList`; Linux: the processes whose `/proc/<id>/fd` name the file by its
  real path, every symbolic link in it resolved with `realpath`, as the kernel names it), never an `IOException`. A
  process whose descriptors the host may not read (another user's) may hold it too, so the report counts those and names
  the first ten; only a search that read every process and found no holder says the hold had ended.
- **A tree a child leaves running is the child's.** A daemon the child starts and leaves (an MSBuild node kept for reuse,
  a compiler server) keeps the tree alive to the budget, so a test that runs such a tool turns the reuse off, as
  `AnalyzerBuildsOnceDriftTests` does (`-nodeReuse:false`, `UseSharedCompilation=false`).
- **The witnesses** are Unit's `ProcessObservationDriftTests`, each naming the class of section 1's recorded reds it
  stands for and the record it replays: a grandchild that holds a file after its parent exits (file in use); a
  file still held after the tree names its holder; an orphaned grandchild dies with its tree's kill while a kill by parent
  misses it, and a shell whose child burns processor time reads the tree's (child-no-output); a child that makes a job
  of its own at its start is in the tree with what it starts, every thread of it read suspended when it is put in the
  job (`ChildTree.AtBirth`), which a child started running fails whether or not it wins the race (the five
  `ArchReviewFleetDriftTests` reds); a tree released without a kill dies, as with its host; a process in a session of its
  own is listed, keeps the tree's end waiting while it runs and dies with the tree's kill (on Linux by the mark it
  inherited; a tree of the process group alone misses it all three ways). The mechanisms the tree's wait rests on have
  theirs: a held process is seen alive while it runs and ended after the kill; a wait that runs out
  names the processes alive then and not a child that ended before it; only `ERROR_INVALID_PARAMETER` reads as an end; a
  birth that fails kills its root and raises its own error, and its undoing records a kill that fails and releases the
  root and the job; a file held through a linked directory names its holder, and a holders report that could not read
  every process never calls the hold ended; an output a process outside the tree holds is `OutputHeld` naming it, and a
  live process's kill raises while its dispose records and returns (Linux: no other platform lets a descendant leave
  the tree). Beside them, Unit's `HungChildStacksTests` captures an orphaned grandchild's stack with its root's
  (child-no-output), and Conformance's `WindowsPseudoConsoleTests` (Windows: no other platform has
  a pseudoconsole) reads a file that a process its script left running finishes writing after the script has ended (file
  in use).
- `TrackedTree` reads the file `WISEOWL_COBOL_TRACKED_FILES` names when it is set. The gate writes it once per run
  (`git ls-files -z` in the gate's own process, after the settle step of section 5.3, so it lists the head the gate
  measures, and before any host that measures it) and sets the variable in `gate_host.host_env`. Outside a gate the test
  lists the tree itself, as now. One process the 51 files of tests depended on, per host, is gone from the loaded phase.

## 5. Pins, the drift stage and the audits

### 5.1 The drift stage: the drift layer runs before the population, by rule

The gate's preflight (the classes `build_targets.json` declares, run after the build and before the population, RED in
minutes) holds 12 classes. The pins that cost whole gates were not among them: 23 gates, 11.3 h, went red on a drift
class only after the population ran (`CilAdmissionCensusDriftTests`, `RuntimeMemberNamesDriftTests`,
`SpecTraceabilityInventoryDriftTests` and others), against 2.4 h for the 24 reds the
preflight caught.

The declared preflight cannot simply grow: its budget is 16 s in all and 10 s a class, and the drift layer is 646
classes weighing 2,786 s by the measured weights (78 of them over 10 s).

- **The drift stage.** Beside the declared preflight and before the rest of the population, the gate runs the drift
  layer in the same per-assembly preflight hosts (`gate_legs.Legs.preflight`, after joining the listings): every class whose name ends `DriftTests` or `RatchetTests`, in every test target, and the
  classes `build_targets.json` lists under `drift_stage` because they pin a file under another name
  (`RepositoryRoundTripCorpusTests`). The stage's hosts run at once, one per assembly, on every processor, so its wall
  time is minutes (the heaviest class bounds it), with no budget a new class can break: an unmeasured class runs in the
  stage like any other. A red stage ends the gate RED as a preflight red does, naming the case, and the population does
  not run; a stage whose failed cases the table of section 3.1 leaves unjudged ends it there as no verdict,
  `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`; a green one leaves the population to run less the stage's cases
  (the population check reads both trx files, as it does for the preflight).
- `buildgraph.DRIFT_STAGE_EXCLUDED` leaves two classes to the population, each with why: the build-spawning
  `AnalyzerBuildsOnceDriftTests` (section 3.2) and `BothRunnersVerdictDriftTests`, the suite's in-process judgement,
  which pins no file and weighs 1,107 s of the layer's measured class time.
- An assembly of the exclusive stage (section 3.2) has no preflight host and no drift stage: that stage has already run
  it whole, alone, its drift classes with it, so the gate hands the preflight only the rest of the population.
- The set is computed from the built assemblies' listings by one function (`buildgraph.Graph.drift_stage`); the BUILD
  TARGETS audit holds the `drift_stage` additions to classes that exist.
- **The stage's wall time.** The stage's hosts start together, so its wall time is the finish of the last of them: the
  gate records it in its record's `timings` as `drift_stage_s` (`Legs.preflight`, the one writer), only when the stage
  ran and its hosts were not stopped.
- `preflight.py` runs the declared preflight, the drift stage, and its compile-through classes; the governed query is
  gone (the stage is its superset), so a census that is "not named for the code it counts" needs no query to be picked.

### 5.2 The gate's audits alone: `gate.py --audits-only`

`python scripts/gate.py --audits-only [--base <sha>]` (`gate.audits_only`) is the gate's audit phase alone: the same
base, measured tree and lane (`Host.lane`) and the same `Host.audits` over `gate_audits.AUDITS`, with no lock, run directory, slot, build, test host or record. It prints
the gate's audit blocks and one verdict line, `=== GATE AUDITS: GREEN|RED — … ===` (`gate_audits.AUDITS_VERDICT`). With
`--audit <NAME>` (repeatable) it runs only the named audits, each alone and none stopped by another's red
(`gate.named_audits`, `Host.audits`' `only`); a name that is no audit of the tree is said ABSENT
(`gate_audits.ABSENT_AUDIT`), and the verdict is RED when a named audit is red (exit 1), NOT RUN when none is and a name
is absent (exit 2), else GREEN. It is the cheap check before a whole gate: an audit red is a slip seen in seconds. The
self-test (`scripts/selftests/gate/test_audits_only.py`) plants the gate and the run over one world and requires them
to reach `Host.audits` the same way.

### 5.3 Settlers: derived counts are recomputed after every clean merge

Some pinned values are a pure function of the merged tree that no branch can have measured: a count that only falls
(the `walkUses` counts of `architecture-edges.json` and its `census`), the citation baseline's entries that have stopped
occurring, the semgrep baseline's entries that match no finding of the tree (5.4). Two correct branches merge them clean
into a wrong value (both lower 18 to 17; the tree holds 16), and the next gate is red on a pin nobody mis-edited.

- `scripts/settle.py` holds ONE table of settlers: a name, the command, the files it may write, the proof that its
  output is a function of the tree alone and can only shrink, the identity of its files' entries (`entries`: a parsed
  file to the multiset of its entries, so "only shrinks" is "holds no entry its parent did not"), and, for a command
  that reads a build, the test assembly whose build it reads (`built`). The edges ratchet "never adds a pair or a row,
  raises a count or names a remover"; `audit_code_citations.py --write-baseline` "refuses to add an entry". The table's
  self-test refuses a settler that can add an entry, raise a count, write a classification (a pin `pins.json` gives a
  kind of `pin_growth.CLASSIFICATIONS`, named by its file or by a directory that holds it: each entry is a decision) or
  write a source file, and a built one whose assembly is no test target's or whose files that target does not read.
- The table holds three settlers. The citation baseline's (`audit_code_citations.py --write-baseline`) reads the tree
  alone: its entries are `(citation, kind)` per source, the audit's own key, read by the audit's own reader of a
  baseline file (`audit_code_citations.baseline_entries`). An entry's source is the path of the file that holds it,
  never a key of its own: the reader refuses an entry carrying a key the format does not have (a `file` naming another
  source would move its toleration there with its identity unchanged), so neither the audit nor a settled commit reads
  one. The semgrep baseline's
  (`scripts/semgrep/verify.py --update-baseline`) reads the tree alone: it rewrites `scripts/semgrep/baseline.json` from
  the merged tree's own scan, and only after verify.py's checks show that scan measured every file; it keeps each entry
  a finding matches, with its reason, and refuses to add one. Its entries are verify.py's identities
  (`baseline_identities`, 5.4), so an entry whose match or ordinal moved is growth and a reworded reason is none. It runs
  three semgrep scans (the rules' controls, the parse census of the product tree, the rules over it), so on a host
  without semgrep it fails and the tree stays as merged. The edges ratchet's is
  `ArchitectureEdgesDriftTests.RatchetCommand`, word for word (a run of `EveryProductDependency` with
  `WISEOWL_COBOL_ARCH_EDGES_RATCHET=1` over the RepoDrift build): it deletes the pairs the walk does not measure, lowers
  `uses` and `walkUses` to what the census and the walk count, deletes a row both count at zero, and keys the file to the
  newest census record. Its entries (`settle.edges_entries`) are each row and its plan, each remover of a row and of a
  pair, one entry per counted use and per walked use, each pair, and the layer rules as one frame entry; the `census` key
  is none (it names the tree's newest record, which the census drift test checks). A pair, a row, a remover or a count
  added, or a plan or a layer rule changed, is growth. The ratchet writes the file only when its text changes, and
  whole (written beside and moved over it), so a reader of the tree never sees half a file.
- **A settler never resolves a conflict and never touches a judged value.** `settle.run(worktree)` runs only in a
  worktree on a branch of work with no merge in progress and nothing uncommitted (it refuses `main` and a detached
  HEAD; the paths that are never work, `coord.NEVER_WORK`, are no uncommitted path: the harness edits its tracked
  settings file in every agent's worktree), and commits the settlers' own writes, and nothing else, as one mechanical
  commit (`settle: <names>`), which a reviewer may skip, and only it:
  `settle.settled_commit` excuses a one-parent commit whose subject starts `settle:`, whose every path is a file a
  settler owns, and whose every such file, read from the commit's own blobs, holds no entry its parent did not. A
  baseline grown by hand (`--write-baseline --grow`), under any subject, is read by a reviewer. A conflict, in any file, is a finisher's: plain git does every merge and nothing picks a side (the owner's
  decision, kb/Work PB5110). `RuntimeAbi.pin` has no settler: its counters are decisions (`abi_pin.py`'s own rule that
  its merge "is never a line edit"), and a conflict in it stays the finisher's with `abi_pin.py settle`. A hand-judged
  pin has no settler: its red is a member's and is located.
- The settlers that read the tree alone (`settle.MERGED`) run after a merge git completed clean (`settle.run` in a
  branch's worktree after it merges `main`). A built settler runs in the gate (`Gate._settle`), after the build and before
  everything that measures the head: the tracked-file list (3.3), the exclusive stage (3.2), the drift stage (5.1) and
  the population. It runs when the gate tests the target whose build it reads (`settle.built_for`: the edges ratchet
  when RepoDrift is not up to date at its key). Its own run is the one host not handed the list: the edges ratchet reads
  the build and the census, not the list.
- **The gate settles before it fixes the head it measures.** The settler runs in the gate's slot, from the environment a
  test host starts from (`gate_host.product_clear_env`); `settle.run` drops every variable that narrows a `dotnet test`
  run from whatever environment it is handed (`test_population.scrubbed_env`). When it changed something, the commit
  waits for the audits begun at the head the gate began with; a RED one puts the writes back and the gate ends RED on
  it, at the tree as merged. The audits outlast the build in most gates (58 of 80 recorded runs), so they are waited for
  only when there is something to commit. After the commit the head, its trees and every target's key are fixed again at
  the settle commit; a target whose key the commit moved is tested; the audits run again there; and the record names the
  settle commit as its `head` and the head the gate began with as `settled_from`. A reader that finds a launch's record
  by the head it launched at reads a record of that head, one whose `settled_from` is that head, or one of a commit that
  head reaches through settle commits alone (`settle.settled_over`): a try that settled and ended without a verdict
  leaves the worktree at its settle commit, and the next try, launched at the same head, measures that commit with
  nothing left to settle. The pull request carries the settle commit. The gate never reports a
  settled value for anyone to commit: what it measured is what lands.
- A settler whose command is a filtered `dotnet test` runs only when the population guard (`filter_population.check`,
  which every filtered run under `scripts/` calls) finds a test its filter names in the project it runs: vstest answers a
  filter that matches nothing with a passing run of no test, which would read as nothing to settle. A dead filter fails
  the settler before it writes.
- A settler that fails or adds an entry has its writes put back. A path outside the running settler's files that
  changes while it runs ends the settle (`settle.SettleError`): a stray write and a person's edit look alike, so that
  path is left as it is and only the settlers' own files are put back. A put-back that git refuses ends it too, so a
  rejected write never rides a commit, and a worktree `settle.run` refuses runs no settler. The gate then judges the
  tree as merged, its record and its verdict line say why (`unsettled`), and a `walkUses` both branches lowered is the
  drift stage's red, located like any other.
- The self-test runs planted settlers over planted clean merges, among them the design's case above replayed with a
  planted ratchet (both branches lower 18 to 17; the tree holds 16; the settle commit holds 16), and fails when a path
  outside a settler's files is put back or committed, when a put-back git refuses is not raised, when a second run
  changes anything, when its output differs from a fresh computation on the merged tree, or when the edges row's command
  is not the drift test's or the semgrep row's is not verify.py's own, a commit of it excused only where it drops
  findings; the gate's self-test plants the settle step.

### 5.4 No scalar summary in a pin

A count, a ceiling or a hash of the entries, stored beside the entries, is the one shape plain git merges wrongly:
two branches each raise `135` to `136`, git sees one identical edit, and the true count is 137
(`cite-resolve-baseline.json`'s `count`, a `walkUses` both branches lowered).

- The pins and baselines are declared once, in `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`: each file by path (a
  path ending in `/` is every `*.json` file under it) with the kind of its entries. `RegistryShapeDriftTests` holds
  each to entries only (`ScalarSummaries`: no top-level number named as a count, a total or a ceiling, and no top level
  of numbers alone, a count per name), and a declared path that names nothing is red. A ceiling is the number of
  entries, computed where it is read. The census is a compiler test and it opens every declared pin, so a pin is one
  of that test's inputs: a pin under a tooling tree carries a `CODE_READS` entry in `scripts/lane_classification.py`
  (`source_reads.PATH_DECLARATIONS`; DESIGN-test-build-ci.md section 3.18), so the gate's lane classification never
  reads a change to it as tooling-only.
- "The file only shrinks" is checked by `scripts/pin_growth.py` (`python scripts/pin_growth.py`, by hand: since kb/Work
  PB7234 it is no gate audit), in place of a literal a merge can corrupt. Each declared file the change touches is read at the change's merge base
  and at its head, as committed, and its entries are compared by identity, as a multiset: each entry the change adds
  carries its decision in the entry (a classification's or a baseline entry's `reason`, a tolerated row's `plan`, a
  tolerated pair's `removedBy`, a recorded suite verdict), and a removed, kept or moved entry passes. The declarations
  at both ends are read, so a change cannot take a pin out of the audit in the change that grows it; a file is read at
  the base only where the base declares it a pin of the kind it is judged as, so a pin a change declares held no entry
  there and each entry it lists carries its decision. A file the change deletes is read at neither end: it can add no
  entry, so a pin whose entries move to files of another shape is judged by the files that hold them at the head. A pin
  it cannot read, or a kind it has no reader for, is NOT RUN, never a pass. Two branches that each add a decided entry merge into a file that passes, where a ceiling both raised
  reads one short.
- `scripts/semgrep/baseline.json` lists each finding of `scripts/semgrep/invariants.yml` in the product tree that
  stands, by its identity and with its `reason`, never a count per rule: two branches that each fix a different
  `no-biginteger` finding would both lower 17 to 16, and the tree holds 15. `scripts/semgrep/verify.py` computes the
  identity from semgrep's own output (`Finding`, `identified`): the rule its `check_id` ends with; the path,
  forward-slashed; the text between the result's byte offsets, read from the file (semgrep prints the matched lines only
  to a logged-in scan), with each run of white space read as one space; and the finding's ordinal, from 1 in file
  order, among the rule's findings in that file with that text. No line number is part of it, so a line added above a
  finding moves no entry, and the ordinal tells equal findings of one file apart. Check 3 fails on a finding no entry
  names and reports an entry no finding matches; `--update-baseline` drops those entries, keeps the reasons of the
  rest and refuses to add one; `--update-baseline --grow --reason <why>` lists each new finding with that reason (a
  rule that lands over findings that stand). verify.py writes the one text (`baseline_text`: the entries sorted by
  identity, two-space JSON), so two branches that drop entries apart merge clean to a file that lists neither, and two
  that drop adjacent entries conflict, a finisher's (5.3). Within a group of equal findings the ordinal is a count: two
  branches that each fix one of a file's two `BigInteger` findings each drop the entry of ordinal 2, the merge keeps
  ordinal 1, check 3 reports it as matching no finding, and the settler (5.3) drops it; until it does, that entry
  accepts a new finding of that text in that file. `pin_growth.py` reads the entries as kind `findings`.
  verify.py's self-test replays the two branches over a recorded scan (`scripts/semgrep/testdata/greenfield-scan.json`:
  its results and the text each matched; no self-test runs semgrep): the merge lists 15 `no-biginteger` findings and
  neither fixed one, and a new finding fails check 3, where the same merge of a count per rule reads 16 and passes it.
- `cite-resolve-baseline.json`, once named in 3 of 13 landing conflicts, is one file per source file
  under `scripts/spec/data/cite-resolve-baseline/` with no `count`, the registry shape every shared registry already
  has: two landings that touch different sources touch different files.
- A per-row count that must stay exact (`walkUses`) is a settler's (5.3), so its merge is settled, not trusted.
- What an entry was measured from is the entry's own, never a shared file's and never a settler's: recomputed from the
  merged tree, it would call every entry current. `conformance-suite/wiseowl/points/<test id>.json` carries its test's
  text, catalog and reading digests beside its points (DESIGN-conformance-suite.md, the record), so two slices that record
  different tests write different files, and a test recorded under an older catalog is refused by its own record; the
  one shared map of those digests it replaces was named in 4 of the 22 landing conflicts of a 72-hour measurement.
- The suite's other records of the tests a slice adds are one file per test at each edition the same way: a compiler's
  baseline (`conformance-suite/baselines/<compiler>/<edition>/<test id>.json`) and measurement
  (`measurements/<compiler>/<edition>/<test id>.json`) and WiseOwl's status reads
  (`wiseowl/status-reads/<edition>/<test id>.json`). What is no test's entry is the entry's own or a file no slice
  rewrites: each status read names the reading that made it, and the measurement's version line and complete editions
  are `measurements/<compiler>/record.json`, which `measurements.py record` rewrites only when either changes. Two slices
  that record different tests merge with plain git; one test's entry changed on both sides conflicts on its file alone.
  A branch that still writes one of these records as a single file meets a modify/delete conflict at its merge of main,
  which `scripts/carry_retired_registers.py` resolves (DESIGN-conformance-suite.md section 8).
- A document keeps no figure a command prints about the tree; it names the command. The NIST crosswalk's step log
  (DESIGN-conformance-suite.md, Stage 4), named in 3 of those 22, names each step by what it adjudicated, never by its
  place among the steps, and leaves the map's counts to `crosswalk.py`.

## 9. Worktrees

### 9.1 The worktree lease

`scripts/worktree_lease.py` is the one lock on a linked worktree. Its storage is git's own worktree lock
(`<git dir>/worktrees/<name>/locked`), with one line as the reason: `lease ` and percent-encoded `key=value` fields (a
reason holding a double quote or a backslash is C-quoted by `git worktree list --porcelain`, which every porcelain reader
would then have to undo): the lease's id, the holder's kind, its id, the host's boot time, the time taken, why, its
heartbeat, and the reason it nests over (`under`). `worktree_lease.lock_kind` is the one classification of a layer of
the lock (a live or stale lease, a hold, a live or dead agent harness's lock, a hand lock); `worktree_lease.layers` is
the one walk of the lock's stack, top first, and `worktree_lease.live_holder` the one reading of who holds the worktree:
the stack read through its stale layers to the first live one, so a gate killed over an implementer's lease leaves the
implementer holding it. `git worktree remove` reads that file too; the lease gives it one writer and one shape. The
lease lives in the worktree, never in a process's environment: the subagents of one session share its environment and
its pid.

- **Exclusion is at the take.** `worktree_lease.take` is an atomic create and refuses a worktree that holds a live
  lease, naming the holder. `worktree_lease.py take <worktree> --why "<words>"` takes one by hand.
- **A gate is a holder.** `gate.py` takes the lease for its run when it is free, and runs under another holder's lease
  only when handed its id (`--lease`, or `WISEOWL_COBOL_LEASE` in its environment); the `pre-commit` and
  `pre-merge-commit` hooks under `.githooks/` (`scripts/hooks/lease_commit_guard.py`) refuse a commit in a worktree
  whose live holder is a gate's lease. A commit made mid-gate by another agent, the TreeMoved red, is refused at the
  commit.
- **Nesting.** A gate handed a lease's id, and one that finds a lock that is no lease (an agent harness's `(pid N)`
  lock, an operator's hold), nests: its lease records the old reason in `under`, and its release writes it back. An
  implementer the harness gave a worktree of its own (`isolation: worktree`, locked `claude agent <agent id> (pid N)`)
  nests its lease over that lock (`worktree_lease.own_harness_lock`). The lock is the taker's own only when all three
  hold: its agent id is the worktree's git directory name, its pid is the taker's ancestor, and the taker works inside
  the worktree; every subagent of one session carries the session's pid, so the working directory is what tells a
  sibling's worktree from the taker's own. A self-test's process writes no lock outside the temporary directory
  (`worktree_lease.SCRATCH_ONLY_ENV`, set by `selftest_cases.run`). Stale layers nested over a live lock are no
  holder: a take sets them aside and reads the live lock beneath; over nothing live, the whole stale stack is taken over
  at once. A holder creating its worktree can create it BORN LEASED (`worktree_lease.mint`, then `git worktree add
  --lock --reason`), with no moment unlocked.
- **Alive.** A lease is alive while its heartbeat is fresh: a gate's is its own process, read with its start time so a
  reused pid is not its writer; an implementer's is its worktree's own writes (its index and HEAD's log, quiet at most
  90 minutes), the take itself counting as the newest of those writes; a hand lease has none and lives until released.
  A lease with a stale heartbeat or another boot's time is stale, and the next taker takes it over. A host restart
  therefore frees every lease.

The gate lock stays: it orders gates inside a lease.
