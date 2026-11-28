## PB2306: SequentialConnector splits into LinageControl (the LINAGE logical page) and RecordCodec (the record forms)

Wave 20262168 group C (PB2306, PB2335, PB2248-PB2256, the kb/Work PB2119 architecture cluster). This branch carries the
first mechanism of the group, the LINAGE half of the `SequentialConnector` extract that
docs/rearchitecture/DESIGN-architecture-review.md §8.3 designs (R0-0011: `LinageControl`; RecordCodec). The rest of the
group (the RecordCodec half of PB2306, the `FileConnector` extract PB2335, and the nine folder-namespace moves
PB2248-PB2256) are separate mechanisms and continue from this checkpoint.

**Re-probe.** The note is a census measurement, not a defect: at e82a581777 `SequentialConnector` was 2,438 lines plus the
675-line `CommitControl` partial (the census measured 1,794 at 79a4b6c58), and the LINAGE page was 340 lines of it — five
page fields, the counter, the end-of-page condition, the GR6b 2 latch and eight members.

**The fix shape.** `src/WiseOwl.Cobol.Runtime/IO/LinageControl.cs` holds the page model of ISO §2023:13.18.34.4 (page
body, footing start, margins and the pending top margin), the LINAGE-COUNTER register (§2023:8.4.3.14), the end-of-page
condition of the current WRITE (§2023:14.9.51.4 GR26, GR27a), the GR6b 2 latch and the one decision of how a WRITE moves
the device on the page (`PositionOnLogicalPage`, `BeginNextLogicalPage`, `EmitTopMarginIfPending`, `EvaluateLinage`,
`LinageValuesConform`, `EndLinagePage`), every member under its old name and every doc comment with it. The page moves the
device only through `LinageControl.IDevice`, the connector's two travel primitives (`AdvanceLines`, `WriteTravel`), so a
margin line and an ADVANCING line are still the same bytes, and it sets no I-O status: the connector keeps
`BeginLinagePage`, `RefuseOpenForLinage`, `LinageViolationStatus` and `WriteSucceeded`. The ROLLBACK snapshot holds
`LinageControl.State` beside the connector's own device line and print-control bit. `SequentialConnector.LinageCounter` and
`SequentialConnector.EndOfPage` left the public surface (the registry reads `connector.Linage`), so the runtime major moved
35 to 36 (`scripts/abi_pin.py bump --runtime-major`). No emitted C# changes: the generated code reaches the counter and
the end-of-page probe through `CobolFile`, which is unchanged.

**The boundary's drift test.** `LinageControlBoundaryDriftTests`: the connector declares no page-model field of its own,
the page holds no stream, writer, reader or connector, and the page's file sets no I-O status.

**Rows re-verdicted.** None: a behavior-neutral restructuring. Thirteen inventory rows (six 2023, six 1985, one 2002) named
a moved member as `SequentialConnector.cs#<member>`; three `record_verdicts` batches re-pointed each witness to
`LinageControl.cs#<member>` with a `retire-witnesses` record (GAP unchanged: 2023 1 to 1, 1985 0 to 0, 2002 1131 to 1131).
docs/FILES_DESIGN.md, DOC-A.1-110, DOC-A.1-130 and the §8.3 row name the new home.

**Found on the way.** `SequentialConnector`'s constructor carried the summary of an `IsOpen` property ("True between a
successful OPEN and the matching CLOSE"); it now describes the constructor's parameters.

**Golden (I11).** The extract restructured the ROLLBACK snapshot of the page, and no test ran a LINAGE file under APPLY
COMMIT: `conformance-suite/cases/14.9.36-ROLLBACK/pb2306_linage_page_rollback` writes past a page overflow after a
COMMIT, rolls back, and shows LINAGE-COUNTER back at the COMMIT's 2 and the next record where the rolled-back one was
(§2023:14.9.36.4 GR3, §2023:13.18.34.4 GR4 and GR7, §2023:14.9.51.4 GR26; DESIGN-runtime-library 2.2.2.7, whose decision
6 now names `LinageControl`). Witness of GR-14.9.36.4-3.

**Self-review.** One owner of the page, no status and no medium in it; every moved member kept its body; no per-WRITE
allocation; `LinageValuesConform` is still the one GR6b predicate. The first gate was RED on CITATIONS: the moved comments
re-surfaced two baselined non-canonical designators and the new code wrote two more; all four are canonical now and the
citation debt baseline shrank 1,937 to 1,935.

**Step 1 gate** (wave 20262168, before the cherry-pick onto a274b55504). `=== BUILD-LOCAL GATE: GREEN — Conformance 29,372/29,372 ran · Unit 42,988/42,988 ran · RepoDrift 245/245 ran ·
Characterization up to date … (run 000003-20261124T211930Z) ===`. Linux gate at 360a5989d5: leg unit 43,120/43,120 and
leg conformance 29,372/29,372 GREEN (the golden included); its verdict is RED only on the selftests leg's
`scripts/hooks/test_forbidden_commands.py` (398/400 on Linux, 400/400 on Windows; no hook is touched here), a lead.
