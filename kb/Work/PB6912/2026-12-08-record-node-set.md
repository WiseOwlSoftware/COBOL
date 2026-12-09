## 2026-12-08 - R1-1, step 3b, and step 3a's node set done (wave 20262380 A, SPLIT); the producer and step 4 land together

**Sites:** `src/WiseOwl.Cobol.Lowering/Tree/EmitBodyChecker.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitDeclarationChecker.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitNodes.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitExpressions.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitStatements.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitBuilder.cs`,
`src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpDeclPrinter.cs`, `src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs`,
`src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpStmtPrinter.cs`, `src/WiseOwl.Cobol.Lowering/DataDivision/DataEmitter.cs`
(`FreshArea`, `ExternalCellSeed`, `CellFactory`, `AreaFormalShape`), `src/WiseOwl.Cobol.Lowering/Verbs/OoEmitter.cs` (the EXTERNAL
cell's seed, a sibling the sweep found), `src/WiseOwl.Cobol.Lowering/HostEntryEmitter.cs` (the seed field takes the hole),
`src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin` (boundary hash re-pinned), `docs/rearchitecture/DESIGN-emit-tree.md` (sections 2 and 6).

**R1-1, done.** A lambda's body starts with the stored captured variables of every environment in scope, its own or an
enclosing one. `HostEntryNodeSetTests.ALambdaReadingAnEnclosingEnvironment_IsHeldToThatEnvironmentsStores` holds both arms
to Roslyn (clean, and CS0165 when the outer store follows the lambda).

**Step 3b, done.** `DataEmitter.FreshArea` returns the node `static () => cell` (`Func<StorageCell>`, `CellFactory`), and so does
its sibling `ExternalCellSeed`'s factory arm (the variant sweep: the one other `static () => {NewCell}` text in the lowering).
The text callers (`AreaFormalShape`, `OoEmitter`, `HostEntryEmitter`) take the hole. A hole prints as an operand, so the
host entry's `__hs0` initializer is now `(static () => …)`; `HostEntryShapeDriftTests` reads through the parentheses until
step 4 makes the field a node. The ABI boundary hash reads those tokens: re-pinned, the call ABI stays 6. Conversion oracle
against cc1d3484ed: CONVERSION, 203 of 24444 cases moved, the Roslyn IL and diagnostics identical.

**Step 3a's node set, done** (each with its rule and a planted defect held to the Roslyn error; the shapes compiled clean in
`PublishedRecordNodeSetTests`): `AutoPropertyDecl` (`{ get; set; }`, through `get_`/`set_` accessors: D5, D6, D8, D9, B1);
a record struct's one public parameterless `ConstructorDecl` (D19, CS8958); `MethodDecl.IsReadOnly` (new rule D20: CS8657,
CS0106, CS1604, CS1605, CS8656); `out` parameters (D12; the body checker holds them to definite assignment, CS0269, CS0177);
`For`, `Coalesce`, `ThrowExpr` (only a conditional's arm or `??`'s right, CS8115), `ArrayLength` (`ldlen`); `IsPattern` with a
`PropertyPattern` and a designation (assigned only where the test is true, CS0165), `NullConditionalGet` (`x?.P`, a reference
only). No producer builds them yet, so no generated IL moved.

**What the producer needs that this branch did not add.** Every `RuntimeApi.*` text spelling the record writes as a
`RuntimeRefs` call (`HostLanding.*`, `CobolNum.FormatImage`, `CobolVarGroup.RunOf/WindowOf/Dyn/Fixed/Dynamic/Elements`,
`StorageCell.StoreVarGroupAt/VarGroupAt/DynTableAt`, `CobolPtr.SlotWrite<T>/SlotRead<T>`, `ManagedPointer.Null`), and the
base-library members both catalogues list (`src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt` and the CIL catalogue's):
`Array.Fill<T>`, `StringBuilder` (constructor, `Append`, `ToString`), `MemoryExtensions.AsSpan(char[], int)`,
`string.CopyTo(Span<char>)`, `string.Substring`, `string.ToCharArray`, `new string(char[])`, `new string(char, int)`,
`Array.Clone`, `Int128`. The `string + int` of a path (`"[" + __i + "]"`) is `Int32.ToString` and a `StringConcat`.

**Why step 3a's producer and step 4 land together.** A converted record is a `TypeDecl`, and a `TypeDecl` cannot stand inside
the host entry class while that class is text: a hole holds an expression or one single-line statement, never a
declaration. So the producer converts in the same change as the class (step 4): the class a `TypeDecl` whose members are the
profile fields, the record structs, `Cancel` and `Call` as nodes. The alternative, a declaration hole in a recorded class
body, is a new hatch shape that would exist only for this one consumer; not taken.

**NEXT.** Steps 3a's producer and 4 as one branch: `PublishedRecordEmitter` builds its record structs with `EmitBuilder`
(the shapes above), `HostEntryEmitter` builds the class as a `TypeDecl`, and the conversion oracle proves the IL identical.

**Stop rule.** This branch's `git diff -w` of `src` against cc1d3484ed: 389 added, 44 deleted, 433 lines.
