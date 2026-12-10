**2026-12-10, the first stacks of a sighting: the finisher of worktree-wf_12a71ea2-48a-5 (w20262435d, PB6974).** Gate run
`000001-20261210T095804Z` (head d1536c8748: the branch merged with origin/main e43fa0d3c2; emit-tree reshapes whose IL the
oracle reads identical, no runtime or file I/O code) went RED on NIST SQ214A: TimedOut twice at 120 s with 3.3 and 3.6 s of
processor time on a 56 % and 58 % busy host (32 logical processors), nothing written to stdout or stderr. This time the
observer took the hung child's stacks before each kill (`hung-stacks-218316-105938756.txt`,
`hung-stacks-178612-106064433.txt` in that run directory). Both captures stop at the SAME frame of the run-unit thread:

```
Interop+Kernel32.<MoveFileExPrivate>g____PInvoke
WiseOwl.Cobol.Runtime.IO.SidecarLockFiles+LockFileHolder.Rename(System.String)
WiseOwl.Cobol.Runtime.IO.SequentialConnector.Write(...)
WiseOwl.Cobol.Runtime.IO.FileRegistry.WriteAnyOrg(...)
WiseOwl.Cobol.Runtime.IO.CobolFile.WriteShared(...)
Cobol.SQ214A._PRG_SQ214A.__Dispatch(...)
```

**Reading.** This is no wait on another holder: it is the per-record entry mutex of an uncovered sharing writer
(`SequentialConnector.CommitControl.cs#TryHoldKeptEntryMutex`, kb/Work PB4387). Each WRITE holds and gives back the kept
entry mutex, and the parking endpoint (`SidecarRegionLocks.cs#GiveBack`, `#TakeParked`) turns that into two `File.Move`
calls of the lock file (`SidecarLockFiles.cs#LockFileHolder.Rename`) per record. SQ214A writes 4,000 records to SQ-FS1
(`WRITE-SQ-FS1-PARA2 VARYING ODO-IX FROM 3 BY 1 UNTIL ODO-IX IS GREATER THAN 4000`), so about 8,000 journaled renames
on the run volume. PB4387 measured 3 s alone and 19-30 s in 24 copies on a loaded volume. Two samples that both land in
`MoveFileEx` with 3.3 s of processor time in 120 s fit a program that is still progressing, one slow metadata operation
at a time, under three concurrent gates. A rename blocked on one handle would fit them too, so the samples do not tell
the two apart. The programs in this note's title (OBSQ3A-5A, SQ204A, IC114A) are each a long run of WRITEs through a
sharing connector of the same shape.

**What decides it.** Take a second capture some seconds after the first. Progress means the record count of SQ-FS1 grew
between the two, and a block means it did not. Or count the `File.Move` calls per WRITE in a unit test of the kept
endpoint. **The fix direction:** take the entry mutex once per OPEN of an uncovered sharing writer, not once per record,
or hold it through a byte-range lock on a handle that needs no metadata operation. The latter is the fix wherever the
file exists. Its creation and DELETE FILE are why the sidecar is used on every host (`HostRegionLocks.cs#EntryMutexByte`).
This is a runtime design change: DESIGN-runtime-library.md 2.2.2.3 and MANDATORY-PRACTICES I11.

**The same gate's second red is this note's own test.** `HungChildStacksTests.ACapturedStack_NamesTheLockWaitOfABlockedChild`
failed with `(the capture ran out of its 20000 ms; later processes are missing)`: on the loaded Unit host the ClrMD attach
outlasted `HungChildStacks.CaptureBudgetMs`. The test asserted on the stacks it read, but it held them to the observer's
wall-clock budget. Fixed on this branch: `HungChildStacks.Capture` takes the budget as a parameter, the observer keeps
20 s, and the test passes `Timeout.Infinite`.

Repro path: `TestResults/build-local/000001-20261210T095804Z/` in worktree `wf_12a71ea2-48a-5` (`Conformance.observations.log`,
the two stack files, `Unit.trx`).

**The re-gate at 1269a0780e (run `000002-20261210T111758Z`, the test fix above in it) is RED on this note again and on nothing else.** Unit is GREEN with the fix, 45,986 of 45,986. SQ214A TimedOut at 120 s with 2.8 s of processor time, and so did SQ204A (2.3 s). The durable flush on the run volume had a median of 21.3 ms and a worst of 167.7 ms, about seven times the first run's 3 ms. Three more captures land in the same frame (`hung-stacks-18784-109559845.txt` and `hung-stacks-212256-109851757.txt` for SQ214A, `hung-stacks-228872-109723333.txt` for SQ204A): `MoveFileExPrivate` < `SidecarLockFiles+LockFileHolder.Rename` < `SequentialConnector.Write`. Five of five samples across two gates sit in the per-record rename. That fits the cost reading above better than a block: a block would sample in a wait on a holder, not in the rename every record makes.
