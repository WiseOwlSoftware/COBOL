# PB6644: landed: the node dry run is measured, named and killed as a tree, its children in it from birth (2026-12-13)

**The fix** (kb/Work PB7076, branch pb7076-observer-tree, `docs/rearchitecture/DESIGN-landing-pipeline.md` section 3.3).
The note's defect is that the observer counted only the `node` process, so a dry run killed at its budget with 0.1-0.2 s
of processor time could not say which of its `spawnSync` children (`python --version`, `r2_collect.py --launch`) was
waiting. The observer now starts every child as the root of a tree of its own: on Windows a kill-on-close job the root
is put in before it runs an instruction, which nothing may leave, and on Linux a process group the root leads. A
timeout's detail reads the tree before the kill: "its tree had used X s of processor time; N live process(es): process
<id> (<name>), …", and the line naming the file of the managed stacks of the tree's processes. The whole tree is then
killed and waited for.

The same test's other red is gone with it: the five `ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm` reds
with `ERROR_ACCESS_DENIED`, where libuv made a job at node's first spawn before the host's job assignment reached the
process. The root is now in the tree's job from birth.

**Witnesses.**
- `ProcessObservationDriftTests.AShellWhoseChildBurnsProcessorTime_ReportsTheTreesTime_NotTheShells` (Unit) replays the
  mechanism, a wrapper whose child does the work, from `train-lane-20261203T015015Z-gate1.log` lines 51 to 67 ("0.0 s of
  processor time itself", `ListingCliTests`' probe). With the root's processor time put back in place of the tree's, it
  fails on Windows (the tree read 0.03 s of 0.5 s). No witness runs node itself; the tree reads every process the same
  way, whatever its image.
- `ProcessObservationDriftTests.AChildThatMakesAJobOfItsOwnAtItsStart_IsInItsTreeFromBirth_AndSoIsWhatItStarts` (Unit)
  replays the five `ERROR_ACCESS_DENIED` reds: the child makes a job at its start as libuv does, and it and its child are
  in the tree. Every thread of the root reads suspended when it is put in the job (`ChildTree.AtBirth`). With the root
  started running and put in the job after its start, it fails on Windows: the root had four threads by then, none
  suspended (`Wait, Executive`, `Wait, EventPairLow`).
- `HungChildStacksTests.ACapture_ReadsEveryProcessOfTheTree_AnOrphanedGrandchildAmongThem` (Unit): the stacks captured
  are those of every process of the tree, an orphaned grandchild's among them. With the walk of parent ids from the root
  put back, it fails on Windows: the orphan's stack (`Child.WaitOnHeldLock`) is not in the capture.

**What a recurrence is.** A dry run killed at its budget names every live process of its tree and the processor time
the tree used, so the process it waited on is among those named (the stack file reads the managed stacks of the .NET
processes and names node and python as processes with no managed runtime). The cause of that wait is fixed under a note
of its own.
