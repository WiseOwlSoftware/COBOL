## Entry 4761 — 2026-12-14 08:44 PST — The landing pipeline: on Linux a test's child tree holds every process the scripts' process job would, and the first merge group of the sharded self-test legs took 11 minutes; The zero-allocation witnesses run under blocking collections only: a background GC inflates the thread's allocation counter (PB7172)

### The landing pipeline: on Linux a test's child tree holds every process the scripts' process job would, and the first merge group of the sharded self-test legs took 11 minutes

The sixth integration of the landing pipeline's work: the one item the fifth filed open and in work, and the
measurement the fifth's own merge group was the first chance to make.

### On Linux the test hosts' child tree reads the scripts' membership (PB7168)

On Linux the tree of processes a test's child owns (`tests/_shared/ChildTree.cs`) was the process group the child
leads, and nothing else. A member that started a session of its own, such as the root of a scripts' process job or a
daemon, was neither killed nor listed, and the tree read as ended while it ran. It is the C# twin of PB7167, which the
fifth integration fixed in `scripts/process_job.py`.

The tree now reads the membership the scripts' process job reads. A process is a member when it is in the child's
group while that group stands, or its `/proc/<pid>/environ` names one of the tree's jobs in `WISEOWL_PROCESS_JOBS`, or
its parent is a member, read to a fixpoint; the tree's jobs are its own and every job a member started. One read
(`ProcMembers.Read`) serves `Live`, `ProcessorTime`, `AwaitEnd`, the kill and the release. The kill freezes the tree
(`SIGSTOP`, read again until no running member is unstopped) and then kills it, and every signal goes through a pidfd
opened before the process is read again, so it reaches the process the read found or none. .NET 11.0.1 signals a
process only by its id (`kill(2)`), so `pidfd_open` and `pidfd_send_signal` are glibc's, bound by `DllImport`.

The mark is one contract across the two languages: `JobMark.Variable`, `Id`, `Owner`, `Parse` and `Value` in C#, and
`JOBS_ENV`, `format_job_id`, `job_owner`, `parse_jobs` and `mark_value` in `scripts/process_job.py`. RepoDrift's
`ProcessObservationDriftTests.TheTreesMark_IsTheProcessJobsMark` runs the Python four on the inputs it gives the C#
ones and holds each pair of answers equal, so a process job inside a test's tree and a test's tree inside a process
job are each in the other's.

The replay is Unit's `AProcessInASessionOfItsOwn_IsInTheTree_AndDiesWithIt`. On Linux, against the group-only tree, it
failed: `process 5415 (python), in a session of its own, is not among the tree's live processes ()`. On the fix it
passes, with Unit's `ProcessObservationDriftTests` at 54 of 54 on Linux and on Windows, `HungChildStacksTests` at 6 of
6 and RepoDrift's `ProcessObservationDriftTests` at 3 of 3. Two witnesses of an output a process outside the tree
holds had planted that process with a session of its own; such a process is now in the tree, so they plant the stated
residue instead.

**The residue, stated in the class's summary.** A process outside the child's group whose environment names no job of
the tree (replaced at an exec, as `env -i` and `sudo` do, or not the host's to read) and whose parent is no member (it
exited) is outside the tree: the kill does not reach it, `Live` does not list it, and the tree's end does not wait for
it. A host that dies still does not take its tree with it, by the decision the summary keeps.

**What the read costs.** The group-only tree learned the common end, a root that exited and left nothing, from one
`kill(-group, 0)` and no read of `/proc`. Every child's end now costs one read of every process. Measured in the Linux
distro with a program that makes the read's file accesses 200 times, at 118 processes (111 of them not the user's to
read): `stat only: 0.559 ms a read` and `stat and environ: 1.263 ms a read`.

### The first merge group of the sharded self-test legs (PB7164, PB6581)

The fifth integration's own merge group, run 49325844876, was the first run of the layout it landed: the Linux script
self-tests in two shards, the Windows ones in six, after the two longest self-test files were cut. It took 11 minutes
14 seconds, against 22.3 to 23.0 minutes for the three groups before it, and its pull request went from enqueued to
merged in 13 minutes 5 seconds, against 25.5 for the fourth integration's.

In minutes after the run's creation: the audits ended at 3.8 to 5.2; the Linux self-tests at 5.0 and 6.0, predicted
7.7; the Windows self-tests at 6.4 to 8.8, predicted 10.4; the Linux post-build self-tests at 8.6; the slowest Linux
test shard at 10.8; `ci-gate` at 11.2. No self-test leg is on the path that sets the wall, which is now `changes` (1.5
minutes), `Linux generated targets` (1.2), the slowest Linux test shard (8.2) and `ci-gate` (0.3).

PB6581 stays open: its criterion is five consecutive groups under 12 minutes, and this is the first, with 46 seconds
to spare. Both notes carry the figures as dated addenda.

### The first merge group was red on a race in a self-test's fixture (PB7169)

Pull request 2781 was queued from ab6a20832d, and its merge group, run 49340045610, was red on one job, `Windows
script self-tests 1/6`, on one self-test: `self-test scripts/process_job.py --self-test: RED (exit 1) in 5.3s`. One
line of its 41 failed, `a job whose root has exited, its orphan adopted outside the tree: the case runs to its end`,
with a `PermissionError: [Errno 13] Permission denied` on the pid file of the case's third level. Every other job of
the group was green.

It was classified before anything changed: a flake, and main's. The failing lines came with PB7167 in the fifth
integration, and this one changed `scripts/process_job.py` only by naming four functions. The fixture waited for a pid
file's name and then read it with a plain `open`. Each level publishes its pid by renaming a temp file onto the name,
and on Windows the rename's own handle holds the file for an instant after the name appears; Python opens a file
without `FILE_SHARE_DELETE`, so a read in that instant is refused. `scripts/sharedfile.py` exists for that race, its
self-test replays the refusal, and its drift check forbids a plain read of a file a function waited for. The check
missed this one twice over: it knew a wait only by two names, `_wait_for` and `wait_for`, and this wait is
`hang_guard`; and it knew the question only as `<path>.exists`, so it read `os.path.exists(path)` as a question about
`os.path`.

The check now sees the shape whatever the wait is called: a call handed a predicate that asks whether a path is
there, or a `while` loop whose test asks, by the path's own `.exists` or `.is_file` or by `os.path.exists` or
`os.path.isfile`. The list of wait names is gone. Run on the tree before the fixture changed, the widened check failed
with `got ['scripts/process_job.py:823', 'scripts/process_job.py:828', 'scripts/process_job.py:842',
'scripts/process_job.py:1021']`: the read that failed and three more of the same self-test. The nested cases now read
each level's pid through `sharedfile.await_text`; the orphan cases' root publishes its pid whole and `read_pid` reads
it through `sharedfile.read_text`. After: `sharedfile.py --self-test: ALL GREEN` and `process_job self-test: GREEN`.
No other script, no C# test and no PowerShell script reads a file it waited for by name.

The same merge group answers what the child tree's read costs. Fifteen of its sixteen Linux test shards ran 5,744
seconds in sum against 5,711 in the group before. The sixteenth ran 744 against 353, and 220 of its seconds were its
restore of the package cache, 16:53:57 to 16:57:37, before any test started.

### The checks at the head first queued

All at ab6a20832d, one after the other and each once.

- The pre-check: `=== GATE AUDITS: GREEN — the gate's 45 audit(s) (full lane, base 7c3cfd78c464) in 568.9s`, with
  `=== SELF-TESTS: GREEN — 117 ran, 197 reused (inputs unchanged since a recorded PASS) in 439s`.
- The Linux run, made through the landing lane's own start with every test leg asked for, because the change is in
  the half of the test harness only Linux runs: `=== LINUX GATE: GREEN (legs selftests unit repo-drift characterization
  conformance build-graph selftests-built inert-watch; HEAD ab6a20832) ===`. `leg unit: GREEN in 274s` (46,391 passed),
  `leg conformance: GREEN in 234s` (31,108), `leg repo-drift: GREEN in 149s` (355), `leg characterization: GREEN in 6s`
  (39), `leg build-graph: GREEN in 144s` (12), `leg selftests: GREEN in 104s` (294 ran). `linux_gate_record.py show`
  exits 0.
- The one gate, run 000001-20261214T163027Z: `=== BUILD-LOCAL GATE: GREEN — Conformance 31,108/31,108 ran · Unit
  46,203/46,203 ran · RepoDrift 355/355 ran · Characterization 39/39 ran · BuildGraph 12/12 ran (skipped 0) ...
  PREFLIGHT GREEN: 32,817 case(s) of 628 class(es) in 116.7 s, before the population`.

Neither the pre-check nor the gate was red; the merge group was, as the section above says.

The Unit leg's 274 seconds on Linux are not a figure for the read's cost: the fifth integration's run took 180, but it
ran no Conformance leg beside its Unit leg and this one did. The measured read is the figure, and the merge group's
Linux shards, in the section above, are the like-for-like comparison.

### The checks at the head that lands

All at 7f9ad06c70, the head with the fixture's fix, as one chain that stops at the first check that is not green.

- The pre-check: `=== GATE AUDITS: GREEN — the gate's 45 audit(s) (full lane, base 7c3cfd78c464) in 791.4s`, with
  `=== SELF-TESTS: GREEN — 161 ran, 153 reused (inputs unchanged since a recorded PASS) in 682s`.
- The Linux run, through the landing lane's own start: `=== LINUX GATE: GREEN (legs selftests repo-drift build-graph
  inert-watch; HEAD 7f9ad06c7) ===`. `leg selftests: GREEN in 102s` (294 ran, the two the fix touches among them),
  `leg repo-drift: GREEN in 84s` (355), `leg build-graph: GREEN in 86s` (12).
- The gate, run 000002-20261214T173134Z: `=== BUILD-LOCAL GATE: GREEN — Conformance 31,108/31,108 ran · Unit up to
  date (run 000001-20261214T163027Z of integration-pipeline-6, 46,203 cases) · RepoDrift 355/355 ran ·
  Characterization up to date ... · BuildGraph up to date ... (skipped 0) ... PREFLIGHT GREEN: 1,267 case(s) of 94
  class(es) in 247.4 s, before the population`.

The chain ran from 17:12:32Z to 17:41:18Z with no red.

### Filed open

Nothing new. PB6581 waits for four more merge groups under its target, and PB7158 for a window of conflict-finisher
jobs that carry their phase facts.

### The zero-allocation witnesses run under blocking collections only: a background GC inflates the thread's allocation counter (PB7172)

**The red.** The merge group of PR #2781 (run 49352810591, Linux shard 1/16) failed
`WeightedKeyOrderLocaleTests.A_comparison_of_cached_keys_allocates_nothing(locale: "cs")`: 1,832 bytes over 1,000
comparisons of four cached keys, where the test requires 0. PR #2781 touches no collation code.

**What it was not.** Each candidate was forced and measured before any change. The key cache is reached through the
snapshot's pinned collator, so a collection cannot drop it: a `GC.Collect` or a `LocaleCollationResolver.ClearLocaleCache`
inside the loop leaves the window at 0, and 178,001 weak-table churns on another thread beside 19,382 rounds of
`CollationKeyCache.For` gave no other cache and no allocating round. Blocking collections requested from another thread,
tier-1 installation between rounds, a cold process, and 56 runs of the shard's 42 classes on Linux (with and without four
contended processes on four cores) all measured 0. A rebuilt key costs 584 to 632 bytes and a throw-away cache 664, and no
sum of them is forced by anything in the loop.

**What it was.** dotnet/runtime#134724 (open): under a background (concurrent) GC, `GC.GetAllocatedBytesForCurrentThread`
is not an allocation count. A background gen2 collection that completes inside the window retires the measured thread's
allocation context, and the counter adds the context's unused remainder with no object allocated. The test hosts run
Server GC with background collection on, and the red ran beside three compile-heavy classes.

**The replay.** `AllocationCounterHostTests` forces the condition: each of 24 trials requests a non-blocking gen2
collection over a live heap, allocates while it runs, and measures 100-comparison batches of the same cached keys until
the collection has completed, and the cache's miss count must stay unchanged. With background collection on
(`DOTNET_gcConcurrent=1`) it is RED in 3 of 3 runs on Windows (21 or 22 of 24 trials nonzero) and 3 of 3 on Linux (15 to
22 trials; values from 24 to 7,800 bytes, 1,328 and 2,040 among them), the misses unchanged. Off, it is GREEN in 2 of 2
runs on Windows and 3 of 3 on Linux, 0 trials nonzero. A first shape (a worker requesting collections every 4 ms beside
600 windows) also went red, but under blocking collections it stopped the host for 42 s, so the replay was made per
trial.

**The fix.** The product allocates nothing and was not changed. The instrument's precondition is fixed:
`tests/Directory.Build.props` sets `ConcurrentGarbageCollection` false for every test host but the benchmark host, so
each collection is a blocking one, for which the counter is exact. The class keeps the replay and asserts the host's
latency mode is `Batch`. No zero-allocation assertion was loosened. The siblings are the eleven classes of the Unit
assembly that read the counter, and the setting covers them all; no other test assembly reads it. DESIGN-test-build-ci.md
records the setting beside the Server GC paragraph.

