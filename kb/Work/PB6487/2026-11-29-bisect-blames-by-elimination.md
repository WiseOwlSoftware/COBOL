# PB6487 addendum 2026-11-29: a bisection whose halves are all GREEN blames the member left over

Train 20261130T031748Z (five members) gated RED at 19:50 on one Unit case: RunUnitProcessBoundaryTests.
ARefusedDeleteFile_ReachesTheProgramsHandlers_WithAndWithoutAFileStatusAndADeclarative, a HarnessNonObservation with no
stdout for 2 m 31 s (the PB6076 flake). No member touches that code. The bisection then ran:

- b1 (657-2, aa162, c25-1): GREEN, run 000001-20261130T035038Z;
- b2 (7b9-1): GREEN, run 000001-20261130T042740Z;

and named `notes-endless-wait-2`, a kb/Work-only branch that no test reads (inert lane), "the red member" by
elimination, with no gate of its own, and marked its report SPLIT. The operator restored the report to READY.

So the train lane's bisection, too, treats a red no subset reproduces as a member's fault. What is owed, in addition to the
watchdog: when every subset is GREEN, the train's red is NOT REPRODUCED. That is its own outcome. The red case is
classified (a known flake note, or a new kb/Work defect), every member is released to the next train, and no member is
blamed. A member whose diff no test reads (the inert lane) can never be the red member of a test failure.
