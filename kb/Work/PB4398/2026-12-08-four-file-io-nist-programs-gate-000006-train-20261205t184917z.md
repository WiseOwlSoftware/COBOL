**2026-12-08, sighting by the finisher of train-20261205T184917Z (PB6798).** Gate run `000006-20261208T091234Z`
(merged head 18d231e91c: origin/main 9845fe1cb4 plus a messaging-transport connect change reached only from
`MessagingPeer`, and a comment edit; no file I/O code) went RED on four HARNESS NON-OBSERVATIONs, each TimedOut twice at
120 s with 1.2-2.1 s of processor time on a 55-59 % busy host (32 logical processors): NIST IC114A, SQ204A, SQ214A and
OBSQ5A, the same four programs as the 2026-11-24 sighting. SQ217A, SQ116A, SQ222A and SQ127A timed out once and passed on
retry. Every child wrote nothing to stdout or stderr before the kill. The four cases pass alone on the same build in 15 s
(`dotnet test --filter` over them, 4/4).

Repro path: `TestResults/build-local/000006-20261208T091234Z/Conformance.observations.log` in that worktree. The re-gate ran
with a watcher that takes `dotnet-stack report` of any NIST child alive past 60 s. The re-gate (run `000007-20261208T101706Z`)
re-ran only the four and they passed. The watcher caught one live stall from a concurrent gate's host (pid 55364), NIST OBSQ3A
at 63 s: the run-unit thread was in `Kernel32.MoveFileEx`, called from `SidecarLockFiles.LockFileHolder.Rename`
(`src/WiseOwl.Cobol.Runtime/IO/Sharing/SidecarLockFiles.cs:264`, the `File.Move` of a region-lock file, reached through
`SidecarRegionLocks` at lines 120 and 129) inside `SequentialConnector.Write` through `CobolFile.WriteShared`; the main thread was
joining the run-unit thread. One sample does not show how long the thread stayed in the rename, but it is the first stack of a
stalled child in this defect, and it points at a rename of a sidecar lock file on every shared WRITE, a filesystem call that
another process (an antivirus filter or the indexer on the scratch volume, or a concurrent opener of the same directory) can
hold. Stack file: `E:\COBOL-coord\scratch\finish-train-20261205T184917Z\stacks\dotnet-49184-023003.txt`.
