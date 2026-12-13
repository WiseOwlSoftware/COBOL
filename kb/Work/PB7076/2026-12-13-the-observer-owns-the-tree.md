# PB7076: the observer owns the tree: one launcher, the tree measured, killed and waited for, a held file named (2026-12-13)

**Built on branch pb7076-observer-tree** (`docs/rearchitecture/DESIGN-landing-pipeline.md` section 3.3, whose body
describes it). With it nothing of section 3.3 is unbuilt, and the note is `landed`.

- **One launcher.** Every child a test runs starts as the root of a tree of its own. On Windows it is .NET's own start with
  an explicit handle list (`InheritedHandles = []`: the three standard handles) and `StartSuspended`, assigned to a
  kill-on-close job of the tree's own (no breakaway; its one handle the host's), then resumed, so the child runs no
  instruction outside the job. On Linux `StartDetached`: the child calls `setsid` and leads its own session and process
  group. The design named `CreateProcessW` with `PROC_THREAD_ATTRIBUTE_JOB_LIST`; the decision for the suspended .NET start
  and its reason (.NET's process-start lock keeps a concurrent inherit-all start, the runtime's `ServerActivation` in a test
  host, from inheriting the child's pipe ends; the only public way into that lock takes pointers, unsafe code no test
  project builds) is written in the design's section 3.3. The pseudoconsole's child, which only `CreateProcessW` can start,
  is created suspended and adopted the same way (`ChildTree.Adopt`). A birth that fails is undone (`ChildTree.Abandon`)
  and raises its own error.
- **The tree measured, killed and waited for.** Processor time is the job's accounting (Windows) or the group's
  `utime + stime + cutime + cstime` (Linux); the kill is `TerminateJobObject` or `kill(-group, SIGKILL)`, the latter after
  a probe of the group immediately before it; the tree has ended when no process of it runs (Windows: a `SYNCHRONIZE`
  handle held to every listed process, opened before the kill, because the job's list drops a process before its handles
  close; only `ERROR_INVALID_PARAMETER` from `OpenProcess` reads as an end). The observer waits for the root and then the
  tree within the budget; its detail reads "its tree had used X s of processor time; N live process(es): …" and names
  the file of the managed stacks of the tree's processes (`HungChildStacks`, handed `ChildTree.Live()`). `SurvivedKill`
  carries every survivor held (`HeldProcess`: a handle moved out of the tree's hold on Windows, an id and start time on
  Linux), and the retry waits on that, never on an id.
- **The output read to its end, bounded.** After the tree has ended the pipes are read `DrainWaitMs` (5 s) more; a pipe
  still open then is `OutputHeld`, naming its holders (on Linux, a descendant that left the group with `setsid`).
  `LiveProcess.Kill` raises what did not end; `LiveProcess.Dispose` records it.
- **A held file names its holder.** A read after the tree that another process refuses is a
  `HarnessNonObservationException` naming the holders (Restart Manager `RmGetList` on Windows; on Linux the processes
  whose `/proc/<id>/fd` name the file's real path, and a count of those it could not read), never an `IOException`.
- **One mechanism.** `HostBoundChildren` (the host joining one kill-on-close job before its first child) is deleted: the
  per-tree job carries a child's death with its host. A RepoDrift sweep holds the rule that no test source starts a child
  outside the launcher, by the runtime or by the operating system's own call.

**The review of the tree's code** (read-only, at 11dd908e29), by its numbers. 1: a timed assertion in a witness made a
red with no regression; every wait of the witnesses is a non-observation on expiry (`AwaitKilled`), and the pseudoconsole
run's timeout raises the non-observation with the tree's stacks. 2: survivors were named past their end and waited for
by id after their handles closed; now as above. 3: any refusal but access denied read as an end; now only 87. 4: the
drain of the output had no bound; now as above. 5: the job-from-birth witness passed with the suspended start removed;
it reads every thread of the root suspended at the assignment (`ChildTree.AtBirth`). 6: the sweep missed a target-typed
and a qualified `new Process`; it reads both. 7: a dispose raised over the test's own failure; now it records. 8: a
process the Windows wait never listed is not held; not built, by decision, in the design's section 3.3 (a job
completion port's messages are not guaranteed to arrive). 9: a failed birth's kill could replace its error and skip
the disposals; `Abandon`, in the order `Undo` keeps apart from any process (.NET's kill of a process it cannot open
returns without raising, so no real process can be made to refuse it). 10: the Linux kill could signal a reused group
id after seconds of diagnostics; it probes first. 11: a holder through a symbolic link, or an unreadable process, read
as a hold that had ended; real paths, and the unread counted.

**Sites:** `tests/_shared/ChildTree.cs` (whole: a new class; `Start`, `StartInJob`, `Adopt`, `AtBirth`, `BornInJob`, `Abandon`, `Undo`, `Live`, `ProcessorTime`, `Describe`, `WaitForEnd`, `AwaitEnd`, `Kill`, `Hold`, `OpenRefusalIsAnEnd`, `HeldProcess`, `SurvivingTree`, `JobMembers`, `GroupMembers`), `tests/_shared/ProcessObserver.cs` (`ObserveHolding`, `ReportKilled`, `AwaitSurvivor`, `ObserveWithRetry`, `ProcessObservation`, `ProcessOutcome`, `DrainWaitMs`), `tests/_shared/LiveProcess.cs` (`Start`, `Load`, `Tree`, `Kill`, `Dispose`, `KillTree`), `tests/_shared/HeldFile.cs` (whole: a new class; `ReadAllBytes`, `ReadAllText`, `IsHeldByAnother`, `Holders`, `PipeHolders`, `DescribeHolders`, `DescriptorHolders`, `RealPath`), `tests/_shared/HungChildStacks.cs` (`Capture`), `tests/WiseOwl.Cobol.Tests.Unit/OemConsoleCli.cs` (`Run`), `tests/_shared/HostBoundChildren.cs` (whole: deleted), `tests/WiseOwl.Cobol.Tests.Conformance/WindowsPseudoConsole.cs` (`Run`, `NotObserved`), `tests/WiseOwl.Cobol.Tests.Conformance/WindowsConsoleDeviceTests.cs` (`Run`, `RunOnConsole`), `tests/WiseOwl.Cobol.Tests.Conformance/WindowsPseudoConsoleTests.cs` (whole: a new test class), `tests/WiseOwl.Cobol.Tests.RepoDrift/ProcessObservationDriftTests.cs` (`ProcessStart`, `NoTestSource_StartsAChildOutsideTheLauncher`), `tests/WiseOwl.Cobol.Tests.RepoDrift/GrammarDiagramGeneratorDriftTests.cs` (`Generator_RunsClean`, `DefaultFragmentCount`), `tests/WiseOwl.Cobol.Tests.RepoDrift/VaultReferenceGeneratorDriftTests.cs` (`Generator_RunsClean`), `tests/WiseOwl.Cobol.Tests.Unit/HungChildStacksTests.cs` (`LockName`, `ACapture_ReadsEveryProcessOfTheTree_AnOrphanedGrandchildAmongThem`, `ATimeoutOfAManagedChild_NamesItsStackFile`), `tests/_shared/PythonInstrument.cs` (`Interpreter`), `tests/WiseOwl.Cobol.Tests.Unit/ProcessObservationDriftTests.cs` (the witnesses below; `AKilledTreeThatEndsWithinTheWait_IsATimeoutWithNoSurvivor`, `AKilledTreeStillAliveAfterTheWait_IsASurvivedKillThatNamesItsSurvivors`, `ARetryWaitsForTheSurvivorToExit_ThenRestoresTheDirectoryAndRuns`, `ARetryWhoseSurvivorNeverExits_RaisesNamingTheSurvivorAndDoesNotRetry`, `Observe_ReportsATimeoutWithoutThrowing`, `AProcessPastOneUnit_IsANonObservationThatNamesItsWorkAndTheHostLoad`, `Python`, `Script`, `Held`, `AwaitKilled`, `EndEscaped`), `scripts/build_targets.json` (the judged reads of tests/_shared), `docs/rearchitecture/DESIGN-landing-pipeline.md` (section 3.3), `docs/rearchitecture/DESIGN-test-build-ci.md` (the ProcessObserver row), `docs/DOC_INDEX.md` (the ProcessObserver row)

**Witnesses** (Unit `ProcessObservationDriftTests` unless named; the first six each name their class of the measured
reds and the record they replay): `AFileAGrandchildHoldsAfterItsParentExits_IsReadAfterTheTreeEnds` (file in use,
`train-lane-20261201T184213Z-gate1.log` line 70); `AFileStillHeldAfterTheTree_IsANonObservationThatNamesItsHolder`;
`ATreeWhoseRootIsKilled_DiesWhole_AnOrphanedGrandchildWithIt` (child no output, `train-lane-20261129T065133Z-gate1.log`
line 48); `AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells` (child no output,
`train-lane-20261203T015015Z-gate1.log` lines 51 to 67); `AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts`
(the five `ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm` reds); `ATreeReleasedWithoutAKill_Dies_AsWhenItsHostDies`
(NIST DB205A). Then `HungChildStacksTests.ACapture_ReadsEveryProcessOfTheTree_AnOrphanedGrandchildAmongThem`;
Conformance `WindowsPseudoConsoleTests.ARun_ReturnsAfterItsTree_AProcessTheScriptLeftRunningAmongIt`;
`AHeldProcess_IsSeenAliveWhileItRuns_AndEndedAfterItsTreesKill`;
`ATreesSurvivors_AreTheProcessesAliveWhenItsWaitEnds_NotOneThatEndedBefore`;
`ARefusedOpen_ReadsAsAnEnd_OnlyWhenNoProcessHasTheId`; `ABirthThatFails_KillsItsRoot_AndRaisesItsOwnError`;
`AFailedBirthsUndoing_RecordsAKillThatFails_AndReleasesTheRootAndTheJob`;
`AFileHeldThroughALinkedDirectory_IsANonObservationThatNamesItsHolder`;
`TheHoldersReport_NamesWhatItCouldNotRead_AndCallsAHoldEndedOnlyWhenItReadEveryProcess`;
`AnOutputAProcessOutsideTheTreeHolds_IsANonObservationThatNamesIt`;
`ALiveProcessWhoseOutputOutlivesItsTree_RaisesOnItsKill_AndItsDisposeReturns`.

**Ran** at 6939ca44fc, the code this file's commit carries. Windows, Debug: Unit's 8 classes that use the changed
instruments 126/126, Conformance's 4 process classes 38/38, RepoDrift's 14 sweeps 61/61. WSL, Debug and Release: Unit's
6 classes 102/102 and RepoDrift's 14 sweeps 61/61 in each; Conformance's 2 process classes 27/27 (Debug). Each replaced
mechanism was put back for one run and the branch's files restored after (Windows: `git status` of `tests` empty; the
WSL clone: `git status` empty). The walk of parent ids failed `ACapture…` (the orphan's stack missing). The
pseudoconsole run's wait for its root alone failed its witness (`written.txt` not found). The wait that names every
held process failed `ATreesSurvivors…` (it named `process 198328 (ended)`). Every refusal but access denied read as an
end failed rows 8, 1450 and 1455. The holders report without its unread count failed `TheHoldersReport…` ("the hold
ended before it was asked"). The root started running and assigned after its start failed `AChildThatMakesAJob…` (four
threads, none suspended). The undoing that catches only `InvalidOperationException` failed `AFailedBirthsUndoing…` (its
`Win32Exception` escaped). Under WSL, the match by full path failed the linked-directory witness (no holder named), the
drain with no bound hung both escapee witnesses to the 2-minute hang guard, and the dispose that raises failed the
live-process witness. `ABirthThatFails…` passes with the old undoing too, since no kill of a real process raises; it
holds the behavior, and `AFailedBirthsUndoing…` the order. No witness can stage a process or group id given to another
process (findings 2b and 10).

**Left, and why.**
- The acceptance reading is read from the gates after the landing: `lane_measure.py`, file-in-use gates 3 (2.2 h) to 0,
  and every child non-observation naming its tree ("its tree had used"). It is a figure to read, not unbuilt work.
- A read after an observation other than `OemConsoleCli`'s and the console-device tests' uses `File.Read*` directly. It
  runs after the tree has ended, so no process of the tree holds the file, but a holder outside the tree is an
  `IOException` there. No measured red has that shape, and no sweep can find "a read after an observation" in a source
  mechanically; a sighting names its site.
- A process the Windows wait never listed (review finding 8) and a Linux host's death, which does not take its trees with
  it: both decisions, in the design's section 3.3.
- Two related notes keep their open part, each with a dated file of 2026-12-13: PB6641 (why a killed build waits; no
  witness here replays a dll held across the retry's reset) and PB6747 (children blocked off the processor at moderate
  load; the witness here replays only the wrapper's processor time). PB6640 and PB6644 are landed with this note.
