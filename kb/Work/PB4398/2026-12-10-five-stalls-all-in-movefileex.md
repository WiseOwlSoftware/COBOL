**2026-12-10, sighting by the operator lane (account 2) on comments-no-history-3.** Gate run
`000007-20261210T111559Z` (head e4e33ce764, a branch whose src and tests change only comments: `comment_history.py same
origin/main src tests` reports 0 files not comment-only) went RED on one HARNESS NON-OBSERVATION: NIST IC114A, TimedOut at
120 s with 0.9 s of processor time, then on retry SurvivedKill, still alive 5 s after the kill, with 2.1 s of processor
time. Conformance otherwise passed 30,547 of 30,548.

The harness took stacks of every child it killed. Five of the dumps carry a NIST program's frames, from four programs, and
all five show the run-unit thread inside `Interop.Kernel32.MoveFileExPrivate`, called from
`SidecarLockFiles.LockFileHolder.Rename` (`src/WiseOwl.Cobol.Runtime/IO/Sharing/SidecarLockFiles.cs`, the `File.Move` in
`Rename`) through `SidecarRegionLocks.Hold`, `SequentialConnector.JournalAppend` and `SequentialConnector.Write`, reached from
`CobolFile.WriteShared`. In each, the main thread is joining the run-unit thread:

| stack file (in that run's directory) | program |
|---|---|
| hung-stacks-229708-109719322.txt | IC114A (as IC115A, attempt 1) |
| hung-stacks-79620-109948338.txt | IC114A (attempt 2, the SurvivedKill) |
| hung-stacks-216872-109701722.txt | SQ217A |
| hung-stacks-221500-109815536.txt | SQ204A |
| hung-stacks-28876-109876889.txt | SQ214A |

The 2026-12-08 sighting beside this note had one sample of this frame, from OBSQ3A, and could not say how long the thread
stayed in it. These five dumps were taken after 120 s, at the kill, so the thread had been in the rename, or returned to it
on every record, for most of two minutes while using about one second of processor time. A thread that waits in a kernel
rename and survives a kill for 5 s is in an uninterruptible wait, the kind a file-system filter (antivirus, indexer) or a
pending oplock break causes. The rename is of a lock file the process itself holds open; it runs once each way per record
of every shared WRITE (PB4387's parked entry mutex). The root-cause work starts at that rename: what holds the file, and
whether a held, locked file needs to be renamed at all.

Run path: `E:\COBOL\.claude\worktrees\comments-no-history-3\TestResults\build-local\000007-20261210T111559Z`
(`Conformance.observations.log` and the stack files).
