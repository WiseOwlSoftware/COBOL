# PB7076: the observer owns the tree: one launcher, the tree measured, killed and waited for, a held file named (2026-12-13)

**Built on branch pb7076-observer-tree** (`docs/rearchitecture/DESIGN-landing-pipeline.md` §3.3, whose body describes it).

- **One launcher.** Every child a test runs starts as the root of a tree of its own. On Windows it is .NET's own start with
  an explicit handle list (`InheritedHandles = []`: the three standard handles) and `StartSuspended`, assigned to a
  kill-on-close job of the tree's own (no breakaway; its one handle the host's), then resumed, so the child runs no
  instruction outside the job. On Linux `StartDetached`: the child calls `setsid` and leads its own session and process
  group. The design named `CreateProcessW` with `PROC_THREAD_ATTRIBUTE_JOB_LIST`; the decision for the suspended .NET start
  and its reason (.NET's process-start lock keeps a concurrent inherit-all start, the runtime's `ServerActivation` in a test
  host, from inheriting the child's pipe ends; the only public way into that lock takes pointers, unsafe code no test
  project builds) is written in the design's section 3.3.
- **The tree measured, killed and waited for.** Processor time is the job's accounting (Windows) or the group's
  `utime + stime + cutime + cstime` (Linux); the kill is `TerminateJobObject` or `kill(-group, SIGKILL)`; the tree has
  ended when no process of it runs (Windows: a `SYNCHRONIZE` handle held to every listed process, opened before the kill,
  because the job's list drops a process before its handles close). The observer waits for the root and then the tree
  within the budget; its detail reads "its tree had used X s of processor time; N live process(es): …", and
  `SurvivedKill` names every survivor for the retry to wait for by id.
- **A held file names its holder.** A read after the tree that another process refuses is a
  `HarnessNonObservationException` naming the holders (Restart Manager `RmGetList` on Windows, `/proc/<id>/fd` on Linux),
  never an `IOException`.
- **One mechanism.** `HostBoundChildren` (the host joining one kill-on-close job before its first child) is deleted: the
  per-tree job carries a child's death with its host. A RepoDrift sweep holds the rule that no test source starts a child
  outside the launcher.

**Sites:** `tests/_shared/ChildTree.cs` (whole: a new class; `Start`, `StartInJob`, `Live`, `ProcessorTime`, `Describe`, `WaitForEnd`, `Kill`, `WaitForExitById`, `JobMembers`, `GroupMembers`), `tests/_shared/ProcessObserver.cs` (`ObserveHolding`, `ReportKilled`, `SurvivingTree`, `AwaitSurvivor`, `ProcessObservation`), `tests/_shared/LiveProcess.cs` (`Start`, `Load`, `Tree`, `Kill`, `Dispose`), `tests/_shared/HeldFile.cs` (whole: a new class; `ReadAllBytes`, `ReadAllText`, `IsHeldByAnother`, `Holders`), `tests/WiseOwl.Cobol.Tests.Unit/OemConsoleCli.cs` (`Run`), `tests/_shared/HostBoundChildren.cs` (whole: deleted), `tests/WiseOwl.Cobol.Tests.RepoDrift/ProcessObservationDriftTests.cs` (`NoTestSource_StartsAChildOutsideTheLauncher`), `tests/WiseOwl.Cobol.Tests.RepoDrift/GrammarDiagramGeneratorDriftTests.cs` (`Generator_RunsClean`, `DefaultFragmentCount`), `tests/WiseOwl.Cobol.Tests.RepoDrift/VaultReferenceGeneratorDriftTests.cs` (`Generator_RunsClean`), `tests/WiseOwl.Cobol.Tests.Unit/HungChildStacksTests.cs` (`LockName`), `tests/_shared/PythonInstrument.cs` (`Interpreter`), `tests/WiseOwl.Cobol.Tests.Unit/ProcessObservationDriftTests.cs` (`ATreeReleasedWithoutAKill_Dies_AsWhenItsHostDies`, `AFileAGrandchildHoldsAfterItsParentExits_IsReadAfterTheTreeEnds`, `AFileStillHeldAfterTheTree_IsANonObservationThatNamesItsHolder`, `ATreeWhoseRootIsKilled_DiesWhole_AnOrphanedGrandchildWithIt`, `AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells`, `AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts`, `TheSurvivorsWaitById_SeesALiveProcessAliveAndAnExitedOneExited`, `AKilledTreeThatEndsWithinTheWait_IsATimeoutWithNoSurvivor`, `AKilledTreeStillAliveAfterTheWait_IsASurvivedKillThatNamesItsSurvivors`, `ARetryWaitsForTheSurvivorToExit_ThenRestoresTheDirectoryAndRuns`, `ARetryWhoseSurvivorNeverExits_RaisesNamingTheSurvivorAndDoesNotRetry`, `Observe_ReportsATimeoutWithoutThrowing`, `AProcessPastOneUnit_IsANonObservationThatNamesItsWorkAndTheHostLoad`, `Python`, `Script`), `docs/rearchitecture/DESIGN-landing-pipeline.md` (§3.3), `docs/rearchitecture/DESIGN-test-build-ci.md` (the ProcessObserver row), `docs/DOC_INDEX.md` (the ProcessObserver row)

**Witnesses** (Unit `ProcessObservationDriftTests`, each naming its class of the measured reds and the record it replays):
`AFileAGrandchildHoldsAfterItsParentExits_IsReadAfterTheTreeEnds` (file in use, `train-lane-20261201T184213Z-gate1.log`
line 70); `AFileStillHeldAfterTheTree_IsANonObservationThatNamesItsHolder` (the same class, a holder outside the tree);
`ATreeWhoseRootIsKilled_DiesWhole_AnOrphanedGrandchildWithIt` (child no output, `train-lane-20261129T065133Z-gate1.log`
line 48; the test shows a kill by parent leaving the orphan alive first);
`AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells` (child no output,
`train-lane-20261203T015015Z-gate1.log` lines 51 to 67, "0.0 s of processor time itself");
`AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts` (the five
`ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm` reds, `ERROR_ACCESS_DENIED`);
`ATreeReleasedWithoutAKill_Dies_AsWhenItsHostDies` (NIST DB205A, five hours after its host). With the tree's wait and
processor time swapped for the root's, the file and processor-time witnesses fail on Windows (`FileNotFoundException`; the
tree read 0.03 s of 0.5 s); the launcher sweep, replayed over the base revision's sources, finds 5 offenders.

**Ran**, at the branch's last code change (`56b4cb3f33`). Windows (Debug): Unit, the eight classes that use the changed
instruments, 112 of 112; RepoDrift, fourteen classes (the sweeps, both generator tests, the msbuild tool runs,
`ArchReviewFleetDriftTests` with node, `GateLegDriftTests` over the targets file), 61 of 61. Linux (WSL Ubuntu, a clone at
that commit), Debug and Release each: Unit six classes 88 of 88, RepoDrift the same fourteen 61 of 61; Debug, Conformance
`MessagingProcessTests` and `ChildSlotCrossLanguageTests` 27 of 27. Windows Release was not run.

**Left, and why.**
- The acceptance reading: `lane_measure.py` over the gates after this lands, file-in-use gates 3 (2.2 h) to 0 and every
  child non-observation naming its tree. No gate has run on it yet, so the note stays `open`.
- A read after an observation other than `OemConsoleCli`'s uses `File.Read*` directly. It runs after the tree has ended,
  so no process of the tree holds the file, but a holder outside the tree is an `IOException` there. No measured red has
  that shape, and no sweep can find "a read after an observation" in a source mechanically; a sighting names its site.
- `HungChildStacks` finds a hung child's descendants by parent id, so an orphaned grandchild's stack is not captured; the
  tree's members (`ChildTree.Live`) are the list to hand it.
- PB6640 (the read at `OemConsoleCli.Run`) and PB6644 (the dry run's children's time) are what this closes; their notes
  are flipped with the acceptance reading, by the landing.
- On Linux a dead host does not take its trees with it (a decision, in the design's section 3.3).

**Acceptance.** `lane_measure.py`: file-in-use gates 3 (2.2 h) to 0; every remaining child non-observation reads "its
tree had used".
