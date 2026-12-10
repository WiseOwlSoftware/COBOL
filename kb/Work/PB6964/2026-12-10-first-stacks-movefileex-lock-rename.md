**2026-12-10: the first sighting with stack files. The run-unit thread is blocked INSIDE the kernel call `MoveFileEx`
(and once `GetFileAttributesEx`), called from `SidecarLockFiles.LockFileHolder.Rename`.** Gate run
`000004-20261210T124417Z` of worktree-wf_455e4a24-d9a-1 (the review-findings finisher of PB6962/PB6963; head cb42cdc9da)
went RED on two NIST cases only: `NistDifferentialTests_P1 OBSQ5A` and `NistDifferentialTests_P0 OBSQ4A`. Each attempt
TimedOut at 120 s, using 1.3-3.5 s of processor time on a host that was 70-84 % busy. The flush probes were normal
(median 1.3-16.1 ms). The branch changes only the COPY/REPLACE operand reader, and neither program has a REPLACING
phrase. Run alone at the same head, `FullyQualifiedName~NistDifferentialTests&DisplayName~OBSQ` passed 3/3 in 9 s.

Step 1's observer wrote the stacks before each kill. Copies are in
`E:\COBOL-coord\scratch\findings-worktree-wf_455e4a24-d9a-1\stacks-000004\`; the originals are under the run's
`TestResults\build-local\000004-20261210T124417Z\`. In all four, the main thread waits in `ActivationStack.RunOnRunUnitThread`
(`Thread.Join`), and the run-unit thread (program `OBSQ3A`) is inside the P/Invoke itself:

- `hung-stacks-214640-113970868.txt` (OBSQ5A attempt 1) and `hung-stacks-237512-114303446.txt`:
  `Kernel32.MoveFileExPrivate` < `SidecarLockFiles+LockFileHolder.Rename` < `SequentialConnector.Write` <
  `FileRegistry.WriteAnyOrg` < `CobolFile.WriteShared`.
- `hung-stacks-221560-114165434.txt` (OBSQ5A attempt 2) and `hung-stacks-240500-114302493.txt` (OBSQ4A attempt 2):
  `Kernel32.MoveFileExPrivate` < `LockFileHolder.Rename` < `SidecarRegionLocks.Hold` <
  `SequentialConnector.JournalLockTest` < `SequentialConnector.JournalAppend`.
- `hung-stacks-204428-114146973.txt` (OBSQ4A attempt 1): `Kernel32.GetFileAttributesExPrivate` < `LockFileHolder.Rename`.

`LockFileHolder.Rename` (src/WiseOwl.Cobol.Runtime/IO/Sharing/SidecarLockFiles.cs:260) has no loop of its own: it
makes one `File.Move` and returns false on an `IOException` or `UnauthorizedAccessException`. So the 120 s are spent in
the kernel's rename or attribute query of a lock file. That points at the host's file-system filters (a scanner opening
each newly written sidecar file under load) more than at a wait of ours. Step 2 has to answer two questions: does a
WRITE of a sequential file need a sidecar rename on every record (`SequentialConnector.Write` and `JournalAppend` both
reach one), and can the rename be removed from the per-record path? The earlier sighting at 63 s
(`kb/Work/PB4398/2026-12-08-four-file-io-nist-programs-gate-000006-train-20261205t184917z.md`) recorded the same frame.
