## Entry 4592 — 2026-12-09 15:06 PST — PB2324, PB2407, PB2406, PB2161, PB2159: CopyProcessor in five types, two layer moves, one unify, one stay-apart

Wave 20262168 group B ran six notes of the PB2119 restructuring program (behavior-neutral by contract) and left five for a
successor (PB2334, PB2297, PB2300, PB2303, PB2310). The branch was cut on 2026-11-24 and merged origin/main (169d3e5373) on
2026-12-09, after main had split the C# back end into `WiseOwl.Cobol.Lowering` and `WiseOwl.Cobol.Backend.CSharp` (PB6832,
PB6839) and moved the namespaces under their folders. Nothing here changes emitted C# or a diagnostic.

### PB2324: CopyProcessor in five types

The re-probe found `CopyProcessor` at 1,874 lines (1,164 at census R0-0029). Besides library-text location and REPLACING
matching, the two concerns the design row named, it held the REPLACE statement, the operand reader and screen both statements
share, and the text-word cursor. The design's three types would have left the driver over 1,500 lines, so the wave made five,
moving bodies unchanged: `CopyTextLocator` (the DOC-A.1-40 library search and the read), `ReplacingMatcher` (the one replacing
action of COPY REPLACING and REPLACE, §2023:7.2.3.4 GR9 and §2023:7.2.4.4 GR8), `ReplacingOperandReader` (the one reader and screen
of both statements' operand pairs), `ReplaceStatementProcessor` (the REPLACE statement's states, scope and line map) and
`StatementCursor` (with `FindStatementKeyword` and `OpenStatementAt`). `CopyProcessor` keeps the COPY statement and the nesting
driver (about 650 lines). Main's eight `CopyProcessor` commits since the cut (the `TextCarrier.DebugLine` reads of PB6443, the
2002 text-word citations) were carried into the types that now hold that code. DESIGN-architecture-review §8.3's row and
DESIGN-cc-in-copy §3.2 say so. `CopyProcessorBoundaryDriftTests` pins the seams. `LiteralScreenDriftTests` names
`StatementCursor.cs`, `InlineEditionComparisonDriftTests` drops `CopyProcessor.cs` (its five comparisons are
`ReplacingOperandReader.cs`'s), and the pseudo-text delimiter rule's citation is now `§2023:8.3.5 SR6` (the citation debt
baseline shrinks by two). Every inventory witness whose symbol `CopyProcessor.cs` no longer declares was re-sited by
`record_verdicts` batches (GAP unchanged).

### PB2407: CompilationInputs to Frontend.Common, and the read-and-report funnel

Moving `CompilationInputs`, `InputProbe` and `EnvironmentRead` alone, as the what-if planned, failed the edges test. It added
`frontend.common -> frontend.pipeline` (`SourceTextDecoder`) and `frontend.common -> frontend.diagnostics` (`ReadSourceText`
reported COBOL5434 and COBOL5435 into a `DiagnosticBag`), and the layers forbid both. The fix changes the design: the pure
decoder moves with the gateway, `ReadSourceText(path)` records the read and returns the `DecodedSourceText`, and
`Frontend.Diagnostics.SourceTextFindings.Read` reports it. That is the one funnel `FrontendDriver.Parse` and
`CopyTextLocator.ReadLibraryText` call. The messages, the once-per-file rule and the null-for-malformed result are unchanged;
main's shared read (`CompilationInputs.ReadShared`, PB6076) moved with the type. `BackendOptions.Inputs` now names
`frontend.common`, so the edges file allows `compiler.backend -> frontend.common`, the layer under the `frontend.diagnostics`
the contract already reads. The four tolerated rows into `WiseOwl.Cobol.Frontend.Pipeline` (from `Lowering`, `Backend.CSharp`,
`Compiler.Backend` and `Frontend.Preprocessor`) fall to zero walked pairs.

### PB2406: cursor records, EC-EXTERNAL names and the compile clock move out of the procedure binder

The four cursor records moved to `Binding/Model/PlaceCursor.cs` (`BuildCellPath` was already the model's).
`EcBinder.ExternalNames` moved to the model; main's PB6536 had moved the same trio to `Model.ExternalConditions`, so at
the merge the branch's copy was deleted and every reader asks that one table. The design put the compile clock on
`BoundCompilation` as a value read at bind time. That would read the clock for every compilation, where today only one that
renders WHEN-COMPILED reads it (PB985 cacheability). The seam also cannot sit in `Binding.Model`, because a delegate on the
backend input fails `BackendContractDriftTests`. So it moved unchanged to `CompilationInputs.CompileClock`, beside the read it
serves, and `Lowering`'s `ProgramEmitter` reads it there; the design paragraph records the deviation. The two tolerated rows
from `Lowering` into the procedure binder fall to zero walked pairs.

### PB2161 and PB2159

`IsAlphabeticUpper` and `IsAlphabeticLower` under a classification locale bound the same members, so their loop is now one
`CobolClass.AreLettersOfCase(s, facts, upper)` (§2023:8.8.4.4.4 GR3 d1 and c1). `ModDec` and `RemDec` share a shape but not a
rule. Each uses its own AR2 raise, its own exact-integer arm and INTEGER against INTEGER-PART (§2023:15.64.4 and §2023:15.77.4
RV1), so PB2159 is retired with that reasoning and the code is unchanged.

### What main had already done

PB2290 (delete the `CSharpEmitter` shim) is retired, not landed here: main's PB6832 and PB6839 replaced `ICodeGenBackend` and
`BackendFactory` with the host-composed `CodeGenBackend` and turned the shim into the static `Lowerer.Lower`, so the merge kept
main's back end and this branch carries none of its PB2290 change. The census this branch recorded at the cut found
`FlagConformancePass` naming `Symbols.NameClass`; main has since removed that read itself (the pass asks the binder's resolved
files and reports), so the branch's `SymbolTable.ProbeFile` probes went with main's deletion of `SymbolTable.Identify.cs`.

### Registers

PB2324 and PB2161 are landed; PB2159 and PB2290 are retired. PB2406 and PB2407 are half: their code moved, and the edges
ratchet took the six tolerated rows they empty to zero walked pairs, but a row leaves the file only at a census that measures
it at zero, and the census of the merged head (77a75a903a) failed its population check (the workspace saw
`<RegexGenerator_g>` types the built assemblies do not define, in five projects this branch does not touch; the first census
since main's dotnet-sdk 11.0.101 bump, kb/Work PB6948). None of the six has inventory rows (`closes_rows: []` with its
reason). PB5952's Sites name `ReplaceStatementProcessor.cs`.

