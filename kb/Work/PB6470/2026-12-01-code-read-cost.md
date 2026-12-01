## Not started in wave 20262249 group E: every partial the target moves is named by stored 1985 code reads

Measured on main 56172dc27b. The four extractions move the declarations of `FileControlBinder.IoControl.cs`,
`FileControlBinder.FileSection.cs`, `FileControlBinder.Resolve.cs` and the collating half of `FileControlBinder.cs` to new files
named for their types. `scripts/spec/code_read_landing.py` (run by `enqueue.py checks` and by `gate.py --audits-only`'s CODE READ
LANDING) refuses a change that moves a member a stored older-edition read names until the branch carries the re-read
(`code_reads.py import --replace`, a reader and a refuter). The stored 1985 reads naming each file: `IoControl.cs` 28,
`FileSection.cs` 72, `Resolve.cs` 24, `FileControlBinder.cs` 61 (`ObsoleteFdClauses.cs` and `Padding.cs` none), about 12
reader probes each. The inventory rows citing them (re-sited by `record_verdicts` batches with `retire-witnesses`, the
PB6468 precedent): 118, 165, 81, 144, 18 and 10 files across the three inventories.

So the extraction is one wave per partial, each with its re-read lane: IoControlBinder first (28 reads, 118 rows; it shares no
field with the other partials and reads the host through 9 `DataBinder` members: `Symbols`, `State`, `ClauseDataName`,
`OperandSubscriptRule`, `ReportSection`, `ReportSwitchConditionRivalry`, `ResolveClauseOperand`, `UnitIsFunction`,
`UnitIsRecursive`). Its outside callers: `DataBinder.cs` (BindIoControl, ApplyCommit), `StatementBinder.cs`
(ApplyCommit, ForeignCommitFiles), `FileLockBinder.cs` and `SequentialIoBinder.cs` (ScreenApplyCommitSubject), and
`FileControlBinder.Resolve.cs` (ResolveRerunConditions, ResolveApplyCommit, called inside ResolveFiles after FILE STATUS,
LINAGE and RECORD resolve, an order the move keeps). `binder-member-readers.json` and `ConfigurationBindersBoundaryDriftTests`
pin the binder members and where each binder is made.
