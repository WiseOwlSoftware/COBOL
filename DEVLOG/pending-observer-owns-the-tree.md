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
