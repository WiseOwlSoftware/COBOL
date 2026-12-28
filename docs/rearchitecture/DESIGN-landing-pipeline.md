# DESIGN — The test harness's child processes, pins and the worktree lease

Scope: how the test harness owns the processes a test starts (section 3.3), the shape of a pin or baseline that
plain git must merge right (section 5.4), and the lease on a linked worktree (section 9.1). CI and the local check are
`DESIGN-test-build-ci.md`.

The file keeps its name and its section numbers because code and tests cite them (`DESIGN-landing-pipeline.md section
3.3`). The sections that described the local gate (`gate.py`: its verdict classes, preflight and drift stage, audits
and settlers) and the retired landing lanes are deleted with what they described, and their numbers stay unused.

## 3. The test harness

### 3.3 The observer owns the tree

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
  unit's to end, and whatever outlives a host is ended by the job of the script that ran it (`scripts/process_job.py`). A birth that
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
- `TrackedTree` lists the tracked files once per test assembly (`git ls-files -z`, through the one observer), and every
  test that reads the tree filters that one list.

## 5. Pins

### 5.4 No scalar summary in a pin

A count, a ceiling or a hash of the entries, stored beside the entries, is the one shape plain git merges wrongly:
two branches each raise `135` to `136`, git sees one identical edit, and the true count is 137
(`cite-resolve-baseline.json`'s `count`, a `walkUses` both branches lowered).

- A ceiling is the number of entries, computed where it is read. Each entry a change adds carries its decision in the
  entry (a classification's or a baseline entry's `reason`, a tolerated row's `plan`, a recorded suite verdict), so two
  branches that each add a decided entry merge into a file that is still right.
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
  that drop adjacent entries conflict, resolved by hand. Within a group of equal findings the ordinal is a count: two
  branches that each fix one of a file's two `BigInteger` findings each drop the entry of ordinal 2, the merge keeps
  ordinal 1, check 3 reports it as matching no finding, and `--update-baseline` drops it; until it does, that entry
  accepts a new finding of that text in that file.
  verify.py's self-test replays the two branches over a recorded scan (`scripts/semgrep/testdata/greenfield-scan.json`:
  its results and the text each matched; no self-test runs semgrep): the merge lists 15 `no-biginteger` findings and
  neither fixed one, and a new finding fails check 3, where the same merge of a count per rule reads 16 and passes it.
- `cite-resolve-baseline.json`, once named in 3 of 13 landing conflicts, is one file per source file
  under `scripts/spec/data/cite-resolve-baseline/` with no `count`, the registry shape every shared registry already
  has: two landings that touch different sources touch different files.
- What an entry was measured from is the entry's own, never a shared file's: recomputed from the merged tree, it would
  call every entry current. `conformance-suite/wiseowl/points/<test id>.json` carries its test's
  text, catalog and reading digests beside its points (DESIGN-conformance-suite.md, the record), so two slices that record
  different tests write different files, and a test recorded under an older catalog is refused by its own record; the
  one shared map of those digests it replaces was named in 4 of the 22 landing conflicts of a 72-hour measurement.
- The suite's other records of the tests a slice adds are one file per test at each edition the same way: a compiler's
  baseline (`conformance-suite/baselines/<compiler>/<edition>/<test id>.json`) and measurement
  (`measurements/<compiler>/<edition>/<test id>.json`) and Wise Owl's status reads
  (`wiseowl/status-reads/<edition>/<test id>.json`). What is no test's entry is the entry's own or a file no slice
  rewrites: each status read names the reading that made it, and the measurement's version line, complete editions and
  falling counts are `measurements/<compiler>/record.json`, which `measurements.py` rewrites only when one of them changes. Two slices
  that record different tests merge with plain git; one test's entry changed on both sides conflicts on its file alone.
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
the stack read through its stale layers to the first live one, so a holder killed over an implementer's lease leaves the
implementer holding it. `git worktree remove` reads that file too; the lease gives it one writer and one shape. The
lease lives in the worktree, never in a process's environment: the subagents of one session share its environment and
its pid.

- **Exclusion is at the take.** `worktree_lease.take` is an atomic create and refuses a worktree that holds a live
  lease, naming the holder. `worktree_lease.py take <worktree> --why "<words>"` takes one by hand.
- **Nesting.** A taker handed a lease's id, and one that finds a lock that is no lease (an agent harness's `(pid N)`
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
- **Alive.** A lease is alive while its heartbeat is fresh: a process holder's is its own process, read with its start time so a
  reused pid is not its writer; an implementer's is its worktree's own writes (its index and HEAD's log, quiet at most
  90 minutes), the take itself counting as the newest of those writes; a hand lease has none and lives until released.
  A lease with a stale heartbeat or another boot's time is stale, and the next taker takes it over. A host restart
  therefore frees every lease.
