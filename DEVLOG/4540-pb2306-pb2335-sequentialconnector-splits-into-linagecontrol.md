## Entry 4540 — 2026-12-08 16:13 PST — PB2306, PB2335: SequentialConnector splits into LinageControl and RecordCodec, FileConnector into OpenModeMachine and RecordArea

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

### Step 2: the record forms leave SequentialConnector as RecordCodec (wave 20262172 group B)

The step-1 branch was cherry-picked onto a274b55504 (the citation baseline regenerated, 1,926 entries), and its first gate
there was RED in RepoDrift alone: a 1985 row that landed on main since (1985-GR-VII.4.7.4-16) still named
`SequentialConnector.cs#BeginNextLogicalPage`; a `record_verdicts --edition 1985` batch re-pointed it to `LinageControl.cs`.

**Re-probe.** A census measurement: on this tree the three record forms were one walk (`NextFrame`) whose form was decided at
about twenty sites (`_lineSequential`, `IsVarying`) over twelve per-form fields.

**The fix shape.** `src/WiseOwl.Cobol.Runtime/IO/RecordCodec.cs`: the abstract `RecordCodec` and one sealed class per form,
`LineRecordCodec`, `FixedRecordCodec` and `VaryingRecordCodec` (the last two over `BlockRecordCodec`, the logical read offset
and the block anchor). The connector's constructor chooses the form, the organization first; each OPEN starts it again (a
new frame index). A codec owns the walk of one physical record (`ReadPhysicalRecord`, with the read side's one CODE-SET
conversion, §2023:13.18.13.4 GR6 a), the read position, the anchors of the record a REWRITE replaces (§2023:14.9.35.4 GR16,
GR17), the §2023:14.9.30.4 GR15 remainder, where an ordinal's record starts (GR21) and the record count. It holds no reader
and sets no status: `NextFrame` hands it the connector's reader after `EnsureReaderCoherent`, and the counting handle stays
the connector's (`RecordCodec.IConnector`). REWRITE dispatches on the form (`RewriteLine`, `RewriteFramedRecord`,
`RewriteRecordSequential` take the codec whose record they replace). The write side's framing stays on the connector, since
it shares the device-line state with the print stream.

**One behaviour changed, a defect the old dispatch hid.** `CountRecords` asked `IsVarying` before the organization, so a LINE
SEQUENTIAL file with a RECORD VARYING clause was counted as length-framed records, and a sharing EXTEND writer released its
first record as ordinal 1 over a three-line file (§2023:14.9.51.4 GR19; §2023:9.1.16). The line form counts lines
(§2023:12.4.5.10.3 GR2). Witnesses: `RecordCodecTests.ALineSequentialVaryingFile_IsCountedByItsLines` ("1" before, "4" after)
and `ALineSequentialVaryingFile_SharedExtendReleasesLockTheirOwnOrdinals` (the lock table through an observer); both fail
with the old count put back.

**The boundary's drift tests.** `SharedReadCoherenceDriftTests.EveryPhysicalReadGoesThroughTheOneWalkAndItsCoherenceCheck` is
re-cut for two files: the connector reads no character itself and calls the codec's walk from `NextFrame` alone; the codec
keeps no reader, reads characters only in `FillChars` and `ReadPhysicalLine`, and builds its frame medium only in the walk
(Roslyn). `FrameDecoderDriftTests.FrameReaders` names `VaryingRecordCodec.ReadPhysicalRecord`; the medium-seam test scans
`RecordCodec.cs` too.

**Rows.** `DOC-A.1-114` and `GR-14.9.30.4-15` re-pointed (`retire-witnesses`), GAP 2023 1 to 1. Docs: the §8.3 row,
DESIGN-runtime-library decision 6, FILES_DESIGN, D-FRA, DOC-A.1-114.

**Neutrality.** `python scripts/arch/compare_oracle.py --base 45af1055b2` (the step-1 tip): `=== ARCH-ORACLE: IDENTICAL —
23692 cases ===`. Against a274b55504 9,153 compiled cases differ, by the runtime major in the repository attribute
("36.0.0.0", step 1's bump).

**Self-review.** One walk, one conversion, one count per form; no allocation added on the read path (one interface call per
record); no second copy of a rule (the line delimiter rule, the frame decoder and the block arithmetic each moved whole).

**Step 2 gate.** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,461/29,461 ran · Unit 43,089/43,089 ran · RepoDrift 253/253 ran ·
Characterization 37/37 ran … (run 000002-20261128T012322Z) ===` at 7d8c222c01; at 1f144d313f (the lock witness):
`GREEN — Conformance up to date · Unit 43,090/43,090 ran · RepoDrift 253/253 ran … (run 000003-20261128T013427Z)`. Linux
at 1f144d313f: leg unit 43,222/43,222 and leg conformance 29,461/29,461 GREEN; the verdict is RED only on the selftests leg's
`scripts/hooks/test_forbidden_commands.py`, the open kb/Work PB5390 (no hook is touched here).

### PB2335: the FileConnector extract (wave 20262184 group B)

Replayed onto fa382278c6 (the PB2306 commits cherry-picked; the cite-resolve baseline regenerated) and gated GREEN
there before new work: `=== BUILD-LOCAL GATE: GREEN — Conformance 29,572/29,572 ran · Unit 43,119/43,119 ran · RepoDrift
260/260 ran · Characterization 37/37 ran … (run 000001-20261128T171242Z) ===`.

**Re-probe.** A census measurement (R0-0040, 1,004 lines at 79a4b6c58; 1,758 at the base). Read on the base: the open mode
was three fields (`_openMode`, `ModeKnown`, which always equalled it, and `Mode`) plus the statement mode, and item 8's
'48' (§2023:9.1.13.7 GR8) was written by hand four times (`RelativeConnector.Write`, `IndexedConnector.Write`,
`SequentialConnector.WriteRecord`, `WriteAdvancingRecord`) beside the base's READ, START and REWRITE/DELETE guards and the
registry's own '41'/'42' tests (CLOSE, CLOSE UNIT, UNLOCK, DELETE FILE).

**Fix shape.** `IO/OpenModeMachine.cs`: the open mode (`IsOpen`, `Mode`, the USE statement mode with `BeginOpen`,
`BeginClose`, `EndModeScope` and the three views) moved by `Attempt`, `Settle` and `Closed`, which only `FileConnector.Open`
and `Close` call, and `Transition(FileOperation)`, the one table of §2023:9.1.13.7 GR1, GR2, GR7, GR8 and GR9. Every guard
asks it after the permanent error in effect (§2023:9.1.13.1), which stays the connector's; `WriteOpenModeGuard(sequentialAccess)`
replaces the four '48' copies (the access mode alone selects GR8 a) or b), kb/Work PB325). `IO/RecordArea.cs`: the width,
the RECORD VARYING bounds, the maximum size, the national category, the DEPENDING phrase, the current record with its
length and extent table, and the one fit, blank area, trim, fixed form, stored image and frame. The connector owns one of
each (`Modes`, `Area`, both internal); 25 members leave the runtime's public surface (PublicAPI `*REMOVED*`; the runtime
major was already bumped on this branch). `RecordCodec.IConnector` hands the codec the `RecordArea`. No emitted C# changes:
the program reaches these only through `CobolFile`.

**Found on the way (I9).** kb/Work PB5528, the `LastReadLength` doc comment stale since PB5480: reworded on its new home to
the delivered length, capped at the maximum (§1985:VIII.4.5.4 GR16), with `CurrentRecord`'s length named as the physical
record's (§2023:14.9.35.4 GR16). Landed.

**Witnesses.** `OpenModeMachineBoundaryDriftTests`: no connector declares an open-mode field; no runtime I-O source outside
the table names one of its statuses (three named exceptions, each with its reason, and a stale exception is red); the
machine sets no status; every cell of the table against the item texts (ten operations by not-open and the four modes, and
an OPEN attempting a mode is not open). `RecordAreaBoundaryDriftTests`: no connector declares a record-area field; the area
holds no medium or connector and sets no status; the current record and its delivered length are one write.

**Rows.** 35 inventory code-locations re-pointed from `FileConnector.cs#<member>` to `RecordArea.cs` / `OpenModeMachine.cs`
by `record_verdicts` batches with `retire-witnesses` (2023: 18 rows, GAP 1 to 1; 2002: 5, GAP 1130 to 1130; 1985: 12, GAP 0
to 0). PB2750's sites re-pointed. Docs: the section 8.3 row, FILES_DESIGN D2, D-FRA, D-IO-STATUS-04,
D-USE-OPEN-MODE-BOTH, D-WRT1, DOC-A.1-146, DRV-GR-14.9.30.4-3.

**Self-review.** Architecture: one owner per fact (the open bit, the mode, the area's measures); neither collaborator holds a
medium or sets a status. Full code: every guard keeps its order (permanent error first, then the table; the sequential
WRITE's writer check after the mode); the CLOSE UNIT arm's '42' and the DELETE FILE '41' keep their precedence. Performance: one
switch per guard, no allocation. Duplication: item 8 is one rule now (was four).

**Neutrality.** `python scripts/arch/compare_oracle.py --base bbfe774f5f` (the replayed PB2306 tip): `=== ARCH-ORACLE:
IDENTICAL — 23764 cases (baseline bbfe774f5f18, new 4b2812376177) ===`. `python scripts/semgrep/verify.py`: PASS.

**PB2335 gate.** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,572/29,572 ran · Unit 43,136/43,136 ran · RepoDrift 260/260
ran · Characterization 37/37 ran … (run 000002-20261128T175708Z) ===` at 4b28123761. Linux at 4b28123761 (after
`scripts/wsl/setup-wsl.sh` moved WSL's gh 2.105.0 to the manifest's 2.106.0; the first run stopped NOT RUN [toolchain]): leg
unit 43,289/43,289 and leg conformance 29,572/29,572 GREEN; the verdict is RED only on the selftests leg's
`scripts/hooks/test_forbidden_commands.py`, the open kb/Work PB5390.


### Replay onto main (wave 20262221 group B, DRAIN)

The branch `worktree-wf_b4c2565d-c5e-2` was replayed by cherry-pick onto `ecfe312f6d` (eleven commits; `bbfe774f5f`, a
baseline-only commit, came out empty and was skipped). The only conflicts were `RuntimeAbi.pin` and
`scripts/spec/data/cite-resolve-baseline.json`: main's files were taken, the runtime major re-bumped by
`scripts/abi_pin.py bump --runtime-major` (main had reached 36 meanwhile, so 36 -> 37) and the baseline re-resolved by
`audit_code_citations.py --write-baseline` (four stale `SequentialConnector.cs` entries dropped, 1856 entries, 0 findings).
Targeted runs on the replayed tree: Unit `Passed: 43642 ... Total: 43642`, Conformance `Passed: 29763 ... Total: 29763`
(`pb2306_linage_page_rollback` Passed), RepoDrift `Passed: 270 ... Total: 270`, semgrep verify PASS,
`generate.py --check` GREEN. PB2248-PB2256 (the nine runtime folder = namespace moves) were not started and stay open.

### Merge of main at 10ff719b92 (finisher, 2026-12-08)

Main had gained 2570 commits since `ecfe312f6d`, several on the members this change moves: PB6528 (one sequential WRITE
admission, `AdmitWrite`; one REWRITE in-place guard, `InPlaceStream`, with the lock request asked once in
`OverwriteInPlace`), PB6530 (a READ allocates only its record string: a reused frame buffer, a reused line builder, a
kept blank record area), PB6525 (`FileRemovedByRollback`), PB6518 (the commit and rollback code moved to
`TransactionCoordinator`) and PB6883 (the I-O status trace). The merge keeps main's shape and speaks the extract's
vocabulary: `AdmitWrite` asks `Linage.ClearEndOfPage`, `WriteOpenModeGuard` and `Linage.Broken`; the three REWRITE arms
ask `InPlaceStream` of the record form's anchors (`LineRecordCodec.LastStart`, `BlockRecordCodec.LastBlockStart`); PB6530's
buffers now live with the members that use them (`RecordCodec.FrameChars`, `LineRecordCodec`'s line builder,
`RecordArea.BlankRecordArea`); `FileRegistry` and `TransactionCoordinator` take the extract's renames. The runtime major
went 40 -> 41 (`abi_pin.py bump --runtime-major`), the citation baseline re-resolved to 1734 entries, the
`OpenModeMachineBoundaryDriftTests` allowance follows PB6525's rename, and three stored 1985 code reads that are pure moves
were re-sited (`code_reads.py resite`: 1985-GR-VII.3.8.4-11, 1985-GR-IX.4.8.4-4, 1985-GR-XIII.4.8.4-4). The other 31
stored 1985 code reads the change moves are owed a reader's and a refuter's re-read on this branch (CODE READ LANDING).

