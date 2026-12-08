## 2026-12-08 - step 4a and step 3a's producer done on worktree-wf_99ceeec3-bcb-1 (wave 20262384 A, SPLIT); Call is the rest

**Sites:** `src/WiseOwl.Cobol.Lowering/HostEntryEmitter.cs`, `src/WiseOwl.Cobol.Lowering/PublishedRecordEmitter.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitExpressions.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitBuilder.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitBodyChecker.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitDeclarationChecker.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitTypes.cs`, `src/WiseOwl.Cobol.Lowering/Tree/StorageEmitTypes.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt`, `src/WiseOwl.Cobol.Backend.Cil/Catalog/base-library.members.txt`,
`src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs`, `docs/rearchitecture/DESIGN-emit-tree.md`,
`tests/WiseOwl.Cobol.Tests.RepoDrift/Architecture/UnconvertedCSharpSites.json`,
`tests/WiseOwl.Cobol.Tests.Unit/HostEntryShapeDriftTests.cs`, `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/EmitDeclarationRulesTests.cs`,
`tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/EmitTreeLoweringTests.cs`, the 14 re-recorded
`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_*.g.cs.txt`, `scripts/spec/data/cite-resolve-baseline.json` (three
entries the entry class's text doc comments held, gone with the text).

**Decision: the order of the conversion.** The class first (62e3a99fee: a `TypeDecl` whose records and `Call` were
`UnconvertedMembers`), then the records (5e15fbb1cd, 60f25ae565), then `Call`. `Call` cannot be a node before the records are:
it names each record's `ModuleType`, which the checker resolves only against declared types.

**Step 4a, done.** `HostEntryEmitter.EmitEntry` declares the class (`w.Declare`): its `[CobolUnit]` and table attributes
(`RepositoryAttributeNodes`), its static `NumProfile` and fresh-cell fields, its records and its `Cancel` are nodes. The
conversion oracle at 62e3a99fee against 10ff719b92: `CONVERSION`, 9532 of 24444 cases moved, IL and diagnostics identical.

**Step 3a's producer, done.** `PublishedRecordEmitter.Emit` builds each record as a `RecordStruct` nested in the class.
New: `SpanInit` (a `ReadOnlySpan<int>` collection expression of constants, rule B10, planted and held to Roslyn CS0029);
`EmitTypeText.Same` ignores a reference type's nullable annotation (metadata, as C#'s identity conversion does), and an array's
element may carry one (`CobolVarGroup[]?[]`); the universal object reference's tree type is `RuntimeRefs.Types.CobolObject`,
never a `ModuleType` (it named a type no module declares: 2002/pb1940_strong_objref_group_content_returning). The first oracle
run on the records found 2 IL differences (2002/pb576, 2023/pb164): the text's `(float)(x)` and `(double)Parse…` are identity
casts C# compiles to `conv.r4`/`conv.r8`; the nodes now state them (`ConversionKind.Identity`).

**Next: `Call` as a `MethodDecl`.** Its parameters (ref, optional, `FormalAttributes` per parameter, `ReturningAttributes` on
the return); its body as nodes: the `OverField(() => __hcN.Ref, __v => {...})` closures need a `DisplayClassDecl`; the argument
clones `(arg with { Length = …, Description = … })` need the C# printer's `CloneWith` arm (it throws `Unbuilt` today); the
named `Area:` argument of `CobolArg` prints positional with its defaults explicit. `HostEntryEmitter`'s text helpers
(`EmitCallBody`, `Storage`, `ReceiverSeed`, `Arg`, `ArgOver`, `Decode`, the text `NumericDecode` and `Unsigned16`) go with it;
the node `NumericDecode`, `Unsigned16`, `Land` and `FormatImage` are already there for the records. `HostEntryShapeDriftTests`
reads `Call`'s text and moves with it. Stop rule: the src diff so far is 802 added and 457 deleted lines (`git diff -w`).
