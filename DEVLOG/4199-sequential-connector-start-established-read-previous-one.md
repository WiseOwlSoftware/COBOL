## Entry 4199 — 2026-11-30 15:52 PST — Sequential connector: START-established READ PREVIOUS, one WRITE admission, an allocation-free READ path; One keyed gate chain, one kept file-lock slot, INITIALIZE through the receiving chokepoint, one repository compatibility judgment

### Sequential connector: START-established READ PREVIOUS, one WRITE admission, an allocation-free READ path

Wave 20262225 group A, first slice (PB6527, PB6528, PB6530); stopped at STOP-loop with PB6529, PB6525, PB6433, PB6434,
PB6520, PB6229, PB6296 and PB6297 still open.

**PB6527 (defect).** Re-probe on the pre-fix build: a five-record sequential file, `START LAST` then `READ PREVIOUS`, delivered
R3; §2023:14.9.30.4 GR21 b says an indicator established by a prior successful OPEN or START selects its record "regardless of
whether NEXT or PREVIOUS is specified", so R5. `TargetReadOrdinal` treated `_readOrdinal == 0` as the only inclusive
indicator and its comment said START had no sequential arm, which `StartFirstLast` disproved. `_startEstablished` now marks a
START-established indicator (set after the START's reposition, cleared by every `SeekToRecord`, every OPEN and the READ that
uses it). After the fix: R5, then R4. The relative and indexed arms already agreed (probed). Golden
`14.9.30-READ/pb6527_read_previous_after_start_seq` (2002 and later, with the at-end '10', the empty file's '23' and the '46'
after it) and its 85 refusal.

**PB6528 (extract).** `AdmitWrite` is the one admission of a sequential WRITE, asked by the plain and the print arm in one
order (the lock request last, PB2848). The plain arm now reroutes a print or LINAGE file's WRITE before admission, which does
not change behaviour because the print arm asks the same checks. The REWRITE arms share `InPlaceStream`, and the lock request
moved into the one `OverwriteInPlace`.

**PB6530 (extract, performance).** A READ allocated a blank record area, a fresh `char[]` and the record string. Now the blank
area is kept per connector, one frame buffer and one line builder are reused, and an ASCII line decodes to itself. New
`SequentialReadAllocationDriftTests`: 552/552/1328 B per READ (fixed/varying/line) before, 184 B (one 80-character string)
after. The SEQHOT BenchmarkDotNet run fails on this host (`GetRuntimeVersion not implemented for NotRecognized`).

Targeted tests: Conformance pb6527/pb352/start 31/31; Unit sequential/commit/write 1408/1408 and 4612/4612; Conformance
write/rewrite/linage 1198/1198, read/seq/line 3349/3349, NIST SQ/RW/ST 605/605, line/utf/national 2319/2319.

### One keyed gate chain, one kept file-lock slot, INITIALIZE through the receiving chokepoint, one repository compatibility judgment

Wave 20262228 group A, the second slice of the group wave 20262225 began (its PB6527, PB6528 and PB6530 commits are
cherry-picked onto main here). Landed: PB6434, PB6529, PB6229 (with PB5966), PB6297 and PB6296; PB6520 was made and reverted (below). Not started, and left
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

**PB6520 (extract), made and reverted.** The split (`HostFile.cs`, `FileStatusCode.cs`, one file per vocabulary enum,
`SharedAppendStream`, `HostFaultClassifier`, `IoAreaSizing`) passed 32,704 unit and 7,837 file I-O conformance tests, but the
CODE READ LANDING audit refused it: 33 stored 1985 code reads name 22 locations in the two renamed files. It lands only with
their re-read, the 1985 code-read lane's work; the note's addendum records what the landing needs and the moves it should not make.

Self-review found the edit tool had appended a blank line after each substitution and split three lines; all were removed before
the first build of each change.

