## A test's child is the root of a tree of its own: the observer measures, kills and waits for the tree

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
process(es): …". `SurvivedKill` names every survivor for the retry to wait for. A file read after the tree that another
process still refuses is a `HarnessNonObservationException` naming the holder (`HeldFile`: the Restart Manager on
Windows, `/proc/<id>/fd` on Linux).

**One mechanism.** `HostBoundChildren`, which put the whole test host in one kill-on-close job before its first child, is
deleted: the per-tree job takes each child with its host. A RepoDrift sweep reads every committed test source for a start
by the runtime and allows one only where it names its reason. The two generator drift tests that ran `pwsh` unobserved
are observed.

**What Linux taught.** A child in its own session sees a .NET named mutex without the `Global\` prefix in its own session
only. Under WSL, `HungChildStacksTests`' child took a lock of the test's name at once and exited; the lock is named
`Global\…`. The processor-time witness read 0.49 s for a burner that spun to 0.5 s of its own precise clock, because
`/proc` counts in whole clock ticks; it allows a 50 ms grain.

**Witnesses.** Six, each naming its class and record: a grandchild's held file is read after the tree; an outside holder
is named; an orphaned grandchild dies with the tree's kill while a kill by parent misses it; a shell's child's 0.5 s is
the tree's; a child that makes a job of its own at its start is in the tree with its child; a released tree dies as with
its host. With the root's wait and processor time put back, the file and processor-time witnesses fail on Windows. They
pass on Windows, and under WSL in Debug and Release.
