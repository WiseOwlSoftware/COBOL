## Entry 4702 — 2026-12-12 00:29 PST — PB6975: the implicit CLOSE and the OPEN/CLOSE mode scope as emit-tree nodes

**The mechanism.** The program class's `CloseFiles` (the implicit CLOSE of a CANCEL, §2023:14.9.5.4 GR9, which an INITIAL program's return
also executes) held each file's close as a run of text, because `OpenCloseEmitter.EmitImplicitClose` wrote through
the writer. PB6902's open half waits on that member. The note names `SequentialIoEmitter.EmitImplicitClose`; the member moved to
`OpenCloseEmitter` when `SequentialIoEmitter` was split, so the re-probe on this tree found it there and on the hatch ratchet with
`EmitCloseStatement`, `ActiveReportOf`, `EmitStatementScope` and `OpenScope.Dispose`.

**The fix.** CloseSequenceDriftTests requires every CLOSE to be one sequence, so converting the implicit close converts the sequence:
- `EmitCloseStatement` returns the mode scope as nodes of the FileInputOutput family: `CobolFile.BeginClose`, a `try` holding the written
  form's entry (the `BoundCloseKind` switch moved here from `RuntimeApi.FileClose`), the FILE STATUS store node (PB6999's primitive) and the
  reach's USE hook, and `CobolFile.EndModeScope` in the `finally`. The hook still writes text. `EmitCloseStatement` records it as one run
  inside the `try`, which keeps it on the ratchet as the door.
- `EmitImplicitClose` returns its guarded `if (CobolFile.IsOpen(..))` statement. The report-active local of §2023:14.9.6.4 GR5 is a node
  (`ActiveReportOf`, read through `PlaceTree.ReportEngine`). `ProgramClassEmitter` puts the statement straight into `CloseFiles`'s body.
- The OPEN scope is the CLOSE scope's twin and goes through the same private `ModeScope`, so the scope is rendered in one place.
  `EmitOpen` and `SortEmitter.EmitImplicitOpen` record the OPEN's statements as a run and pass it to `EmitOpenScope`. `RuntimeApi.OpenModeOf`
  is the one mapping of an OPEN mode to the runtime's `FileOpenMode`. `RuntimeApi.FileIsOpen`, `FileBeginOpen`, `FileBeginClose`,
  `FileEndModeScope` and `FileClose` lost their last callers and are deleted.
- A unit with no program class (an OO class half, `EmitContext.Tree` null) builds the same nodes with a builder of its own and its own
  type, so the sequence has no text twin.

**Proof.** `compare_oracle.py --conversion --families FileInputOutput --base 1b6d3e444c`: `=== ARCH-ORACLE: CONVERSION — 3331 of 24698
cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical`. The OO arm is among the moved
cases (suite/2002/l1m8_report_section_placements closes `__fkey_RPT_O`). No golden: a conversion that leaves behavior unchanged adds none,
and no inventory row moves (`closes_rows: []`).

**Tests.** CloseSequenceDriftTests now checks `RuntimeRefs.CobolFile.Close`, its four written forms, `BeginClose` and `IsOpen`, which are
the references the sequence makes now. RecordAreaStoreTests used to find the 14 stores among the recorded operations. It now finds them
wherever they stand (`EmitTreeSamples.StatementsIn`), because the OPEN and CLOSE scopes and `CloseFiles` hold them as nodes. The throw-arm
pin for the enum switch moved from RuntimeApi.cs to OpenCloseEmitter.cs. The ratchet lost four entries.

**Docs.** FILES_DESIGN.md: the sequence is nodes, the drift test names the RuntimeRefs entries, and a stale sentence that said the implicit
CLOSE lacks the GR5 report-active check now says it has it. DESIGN.md: the mode-scope paragraph named a nonexistent `EmitCloseScope`. It
now names `EmitCloseStatement`.

**Re-recorded and re-sited.** `tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_seq_file.85.g.cs.txt` is re-recorded
(`WISEOWL_COBOL_UPDATE_SNAPSHOTS`). The change is intended: the converted calls print through the C# printer, which spells the runtime type
as `global::WiseOwl.Cobol.Runtime.IO.CobolFile`, and the oracle shows the IL is identical. Three 1985 rows (1985-FMT-IX.4.2.2,
1985-GR-IX.4.2.4-2, 1985-GR-VIII.4.4.4-5) named `RuntimeApi.cs#FileClose`, so one `record_verdicts` batch retires that witness and names
`OpenCloseEmitter.cs#EmitCloseStatement` in its place. It restates each row's prose and keeps every verdict CONFORMS (GAP 0 to 0).

