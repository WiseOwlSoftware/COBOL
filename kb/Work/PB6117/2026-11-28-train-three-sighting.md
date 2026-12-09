# PB6117 sighting 5: train 20261129T021542Z run 000001 (2026-11-28)

`ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm` failed again with `System.ComponentModel.Win32Exception :
AssignProcessToJobObject failed for process 47840` (`KillOnCloseJob.Assign`, `tests/_shared/HostBoundChildren.cs:82`, from
`ProcessObserver.Observe`, `ProcessObserver.cs:170`), in the gate of train `20261129T021542Z` (log
`E:/COBOL-coord/scratch/train-20261129T021542Z-gate.log`). The other 259 RepoDrift tests passed; Conformance 29,649,
Unit 43,217 and Characterization 37 passed. The train's five members change nothing the test runs. Fifth sighting, same test
every time; the error code is still not in the message, so the cause is still unclassified. The operator dispatched the
root fix the same evening (fix-first, owner 2026-11-13).
