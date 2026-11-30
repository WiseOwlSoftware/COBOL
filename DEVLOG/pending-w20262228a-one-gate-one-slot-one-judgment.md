## One keyed gate chain, one kept file-lock slot, INITIALIZE through the receiving chokepoint, one repository compatibility judgment, FileSupport.cs split

Wave 20262228 group A, the second slice of the group wave 20262225 began (its PB6527, PB6528 and PB6530 commits are
cherry-picked onto main here). Landed: PB6434, PB6529, PB6229 (with PB5966), PB6297, PB6296 and PB6520. Not started, and left
open for a wave of their own: PB6433 (a `HostHandleSlot` out of `KeyedConnector`) and PB6525 (a `CommitControlSession` owned by
`FileConnector`), one extraction of the kept-state protocol that needs its own design pass.

**PB6434 (unify).** The relative and indexed WRITE, REWRITE and DELETE each wrote the holdings gate, the reevaluation after a
rollback and the lock request (PB2848's last check), and REWRITE and DELETE each wrote the '49' then '43' preamble. Now
`KeyedConnector.MutationGate` and `KeyedConnector.AccessedRecordRefusal` hold them; a DELETE asks the gate with no lock request,
as before (the registry sets `CommitGate` only for WRITE and REWRITE). `CommitGateDriftTests.KeyedOrganizations_AskTheOneGateChain`
pins the six verbs to the one chain.

**PB6529 (unify).** The kept Table 19 file lock lived in a sequential field and in `KeptFile.FileLock`, with take-over,
restore, suspend, resume-or-clear and landed-dispose written in both connectors and both give-backs. `KeptFileLockSlot` is the
one slot (shared by every `with` copy of a `KeptFile`), `FileConnector` asks it through one virtual `KeptFileLockSlot` property,
and `RemovalGiveBack` owns the file-lock half so `HeldGivenBack` and `KeptGivenBack` keep only the handle half.

**PB6229 (unify, with PB5966).** INITIALIZE detected a whole OCCURS DYNAMIC identifier-1 by its name, identified it twice and
copied the LINKAGE screen by hand, and no receiving bar ran on it. `ReferenceResolver.ResolveAdmittingWholeDynamicTable` threads
one flag into `Identify`, which answers the whole table after its lookup and LINKAGE screen, and `ResolveReceiving(dref,
admitsWholeDynamicTable: true)` applies the form and place bars to it. Re-probe: `INITIALIZE WS-ROW` gives `[   ][00]` twice
before and after; `MOVE SPACES TO WS-ROW` is still COBOL2270. The lead this found (the arm accepts what §2023:8.4.2.3.3 SR5
refuses) is in the report.

**PB6297 (unify).** The schema test was written in the locator, the compiler's reader and the previous-build check with three
sentences, and `RuntimeAbi.Skew` was asked of an entry in four more places. `RepositoryCompatibility.SchemaSkew` and `.Skew` are
the one judgment and sentence; the sweep found the two siblings the note did not name (`StateOfExpansionFile`,
`ProgramTable.LocateSiblingModule`). `RepositorySchemaDriftTests.EntryCompatibility_IsJudgedInOnePlace` pins it.

**PB6296 (unify).** `MetadataRepositoryProvider.Load` reopened a located entry without checking it was the build the locator
judged. A reopened index of another module version id now locates the file again and loads that entry; the hit's origin is the
build read (`Loaded.Entry`). DESIGN-external-repository §7.4 no longer claims the header is decoded once.

**PB6520 (extract).** `FileSupport.cs` is `HostFile.cs`, `FileStatus.cs` is `FileStatusCode.cs`, each vocabulary enum has its own
file, `SharedAppendStream` its own, `HostFaultClassifier` the errno and HRESULT tables (and the status mappings, renamed
`DeleteFileStatus` and `WriteStatus`), `IoAreaSizing` the input-output areas. The lock-directory, directory-fsync and sort-work
moves were not made: each asks the host a question or opens a stream, and `HostFileProbeDriftTests` keeps those in one home
(the note's addendum records the decision). `RuntimeAbi.pin` re-measured with `abi_pin.py repin`: no compiled module calls a
moved member.

Self-review found the edit tool had appended a blank line after each substitution and split three lines; all were removed before
the first build of each change.
