## PB2324, PB2407, PB2290, PB2406, PB2161, PB2159: CopyProcessor in five types, three layer moves, one unify, one stay-apart

Wave 20262168 group B ran six notes of the PB2119 restructuring program (behavior-neutral by contract) and left five for a
successor (PB2334, PB2297, PB2300, PB2303, PB2310). Each is one checkpoint commit. Nothing here changes emitted C# or a
diagnostic, and the §4 oracle (`compare_oracle.py`) is the proof; its verdict line is in the report.

### PB2324: CopyProcessor in five types

The re-probe found `CopyProcessor` at 1,874 lines (1,164 at census R0-0029). Besides library-text location and REPLACING
matching, the two concerns the design row named, it held the REPLACE statement, the operand reader and screen both statements
share, and the text-word cursor. The design's three types would have left the driver over 1,500 lines, so the wave made five,
moving bodies unchanged: `CopyTextLocator` (the DOC-A.1-40 library search and the read), `ReplacingMatcher` (the one replacing
action of COPY REPLACING and REPLACE, §2023:7.2.3.4 GR9 and §2023:7.2.4.4 GR8), `ReplacingOperandReader` (the one reader and screen
of both statements' operand pairs), `ReplaceStatementProcessor` (the REPLACE statement's states, scope and line map) and
`StatementCursor` (with `FindStatementKeyword` and `OpenStatementAt`). `CopyProcessor` keeps the COPY statement and the nesting
driver (about 650 lines). DESIGN-architecture-review §8.3's row and DESIGN-cc-in-copy §3.2 now say so.
`CopyProcessorBoundaryDriftTests` pins the seams; it went red on a planted second `ApplyReplacements` and a `ReadSourceText` call
in `CopyProcessor.cs`. Two drift baselines followed the moved code (`LiteralScreenDriftTests` names `StatementCursor.cs`;
`InlineEditionComparisonDriftTests` moves the five comparisons to `ReplacingOperandReader.cs`). Every inventory witness whose symbol
`CopyProcessor.cs` no longer declares was re-sited by `record_verdicts` batches (51, 35 and 39 rows at 2023, 1985 and 2002;
GAP unchanged).

### PB2407: CompilationInputs to Frontend.Common, and the read-and-report funnel

Moving `CompilationInputs`, `InputProbe` and `EnvironmentRead` alone, as the what-if planned, failed the edges test. It added
`frontend.common -> frontend.pipeline` (`SourceTextDecoder`) and `frontend.common -> frontend.diagnostics` (`ReadSourceText`
reported COBOL5434 and COBOL5435 into a `DiagnosticBag`), and the layers forbid both. The fix changes the design: the pure decoder moves with
the gateway, `ReadSourceText(path)` records the read and returns the `DecodedSourceText`, and
`Frontend.Diagnostics.SourceTextFindings.Read` reports it. That is the one funnel `Frontend.Parse` and `CopyTextLocator.ReadLibraryText` call. The messages, the
once-per-file rule and the null-for-malformed result are unchanged. Both tolerated rows (`CodeGen -> Frontend` and
`Frontend.Preprocessor -> Frontend`) were removed by the ratchet over a census recorded on this branch. Inventory witnesses
were re-sited (CompilationInputs 15 rows, SourceTextDecoder 12), and the rows that cite `ReadSourceText` gained the funnel.

### PB2290: the CSharpEmitter shim is gone

Only `EmitBound` was left (PB2398 had removed the `Bind` facade). `RoslynBackend.Emit` builds its own `ProgramEmitter`, and
`BackendFactory.For(BackendId)` is parameterless, as DESIGN-codegen-backend §2.2 designs it. `CompilerDriver` constructs no
emitter, and fifteen unit tests call `ProgramEmitter` directly. The current-state docs the note listed were rewritten.

### PB2406: cursor records, EC-EXTERNAL names and the compile clock move to the model

The four cursor records moved to `Binding/Model/PlaceCursor.cs` (`BuildCellPath` was already the model's).
`EcBinder.ExternalNames` became `Model.EcActivationFamilies.ExternalNames`. The design put the compile clock on
`BoundCompilation` as a value read at bind time. That would read the clock for every compilation, where today only one that
renders WHEN-COMPILED reads it (PB985 cacheability). The seam also cannot sit in `Binding.Model`, because a delegate on the
backend input fails `BackendContractDriftTests`. So it moved unchanged to `CompilationInputs.CompileClock`, beside the read it
serves, and the design paragraph records the deviation. The `CodeGen -> Binding.Procedure` row was removed with the census.

### PB2161 and PB2159

`IsAlphabeticUpper` and `IsAlphabeticLower` under a classification locale bound the same members, so their loop is now one
`CobolClass.AreLettersOfCase(s, facts, upper)` (§2023:8.8.4.4.4 GR3 d1 and c1). `ModDec` and `RemDec` share a shape but not a
rule. Each uses its own AR2 raise, its own exact-integer arm and INTEGER against INTEGER-PART (§2023:15.64.4 and §2023:15.77.4
RV1), so PB2159 is retired with that reasoning and the code is unchanged.

### Registers

PB2324, PB2407, PB2290, PB2406 and PB2161 are landed, and PB2159 is retired. None has inventory rows (`closes_rows: []` with
its reason). Two open notes' Sites followed the diff: PB5952 names `ReplaceStatementProcessor.cs`, and PB2408's `CSharpEmitter.cs:32`
is gone with the file. No code generation file names `DirectiveResults` now, so PB2408 looks already discharged (a lead in
the report).

### The census and a layering defect it surfaced

Removing a tolerated row needs a census recorded in the remover's landing. The census at 13cd47cf7496 found two changes that
landed on main after the last record (ad187e16d6). The first was `compiler.validation -> compiler.symbols`:
`FlagConformancePass` named the Symbols enum `NameClass` (PB5932), a use the layers forbid. It now asks the symbol table's
typed probes `SymbolTable.ProbeFile` and `ProbeReport`, the same lookup with nothing reported. The second was
`CodeGen -> Binding` growth from 68 to 70, admitted by hand with its removers unchanged; this landing's code generation
changes name only `Binding.Model`. The ratchet deleted the three rows whose removers landed here.
