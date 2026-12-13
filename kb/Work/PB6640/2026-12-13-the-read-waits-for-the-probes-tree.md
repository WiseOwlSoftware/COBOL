# PB6640: landed: the read after the probe waits for the probe's whole tree, and a holder outside it is named (2026-12-13)

**The fix** (kb/Work PB7076, branch pb7076-observer-tree, `docs/rearchitecture/DESIGN-landing-pipeline.md` section 3.3).
`OemConsoleCli.Run` observes its probe through `ProcessObserver`, and the probe (`cmd.exe /c probe.cmd`, `/bin/sh
probe.sh`) is the root of a tree of its own: a job it is put in before it runs an instruction (Windows), or a process
group it leads (Linux). The observation returns once every process of the tree has ended, each held by a handle opened
before any kill, so the `cobol` grandchild that writes `stdout.bin` has closed it before the read. A probe killed at its
budget is killed whole, `cobol` with it. `Run` reads its captures through `HeldFile`: a read another process still
refuses then (one outside the tree) is a `HarnessNonObservationException` that names the holder, never an `IOException`.

**The sweep the note asked for.** The other read of a redirected capture after a child is `WindowsConsoleDeviceTests`
(a script run on a pseudoconsole with `>` redirections). Its child is adopted into a tree too (`ChildTree.Adopt`), its run
returns once that tree has ended, and it reads through `HeldFile`. The other reads after an observation run once the
tree has ended, so no process of the tree holds the file; a holder outside the tree there would be an `IOException`, and
none of the measured reds has that shape (PB7076's addendum `2026-12-13-the-observer-owns-the-tree.md`, "Left").

**Witnesses.**
- `ProcessObservationDriftTests.AFileAGrandchildHoldsAfterItsParentExits_IsReadAfterTheTreeEnds` (Unit) replays this
  note's record, `train-lane-20261201T184213Z-gate1.log` line 70: the child starts a grandchild that writes a file
  after the child has exited, and the read after the observation sees the whole file. With the root's wait put back in
  place of the tree's, it fails on Windows (`FileNotFoundException`).
- `ProcessObservationDriftTests.AFileStillHeldAfterTheTree_IsANonObservationThatNamesItsHolder` (Unit): a holder
  outside the tree is named in a non-observation.
- `ProcessObservationDriftTests.AFileHeldThroughALinkedDirectory_IsANonObservationThatNamesItsHolder` (Unit, Linux): the
  holder of a file read through a symbolic link is found by the file's real path. With the match by full path put back,
  it fails under WSL: the report names no holder.
- `WindowsPseudoConsoleTests.ARun_ReturnsAfterItsTree_AProcessTheScriptLeftRunningAmongIt` (Conformance, Windows): a
  file that a process the script left running (`start /b`) finishes writing after the script has ended is read whole.
  With the run's wait for its root alone put back, it fails (`FileNotFoundException` of `written.txt`).

**The reading after the landing.** `lane_measure.py` over the gates after the landing: the file-in-use class, 3 gates
(2.2 h) in the PB7073 measurement, at 0.
