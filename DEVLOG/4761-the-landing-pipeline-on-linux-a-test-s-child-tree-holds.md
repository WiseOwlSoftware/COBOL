## Entry 4761 — 2026-12-14 08:44 PST — The landing pipeline: on Linux a test's child tree holds every process the scripts' process job would, and the first merge group of the sharded self-test legs took 11 minutes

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

### The checks at the head that lands

All at ab6a20832d, the head that holds everything above, one after the other and each once.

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

Neither the pre-check nor the gate was red.

The Unit leg's 274 seconds on Linux are not a figure for the read's cost: the fifth integration's run took 180, but it
ran no Conformance leg beside its Unit leg and this one did. The measured read above is the figure, and the merge
group's Linux shards are the like-for-like comparison.

### Filed open

Nothing new. PB6581 waits for four more merge groups under its target, and PB7158 for a window of conflict-finisher
jobs that carry their phase facts.

