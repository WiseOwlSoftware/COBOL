## 2026-12-08 - steps 1 and 2 done on worktree-wf_86cde114-ba6-1 (wave 20262379 A, SPLIT); what steps 3 and 4 need

**Sites:** `src/WiseOwl.Cobol.Lowering/Tree/EmitNodes.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitDeclarationChecker.cs`,
`src/WiseOwl.Cobol.Lowering/Tree/EmitBodyChecker.cs`, `src/WiseOwl.Cobol.Lowering/Tree/EmitTreeChecker.cs`,
`src/WiseOwl.Cobol.Lowering/RepositoryAttributeNodes.cs`, `src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpDeclPrinter.cs`,
`src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs`, `src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpStmtPrinter.cs`,
`docs/rearchitecture/DESIGN-emit-tree.md`; ride-alongs `src/WiseOwl.Cobol.Runtime/IO/FileRegistry.cs`,
`src/WiseOwl.Cobol.Runtime/IO/CobolFile.cs`, `src/WiseOwl.Cobol.Runtime/Control/CobolObject.cs` (a sibling the sweep found),
`src/WiseOwl.Cobol.Compiler/Binding/Model/FileModel.cs`, `scripts/hooks/tooling_check.py`.

**Step 1, done.** `ParameterDecl.RefKind` (`Ref` only: `out` and `in` are refused, so is a default, a parameter array and a
lambda's by-ref parameter, D12), its `SignatureType` the `ByRefType` a call names (D7, D16, D19, B1);
`ParameterDecl.Attributes` and `MethodDecl.ReturnAttributes` (D15); an attribute argument is an expression, a `Constant` or an
`ArrayInit` of constants of an attribute argument type (D15). The `out var __hg` argument needs no node: a `LocalDecl` with no
initializer and `AddressOf(local, Out)`, which B-flow already marks assigned. The C# printer writes a block-bodied lambda and a
`DisplayClassDecl` (captured locals declared with no initializer, then the scope); the checker now holds a captured variable to
definite assignment where it is read and where a lambda reading it is made (CS0165), a rule the old printer never needed because
it refused both shapes. The conversion oracle at 0fddbbb206 against 7ed0c98fa4: IL and diagnostics identical over 24438 cases.

**Step 2, done.** `RepositoryAttributeNodes.Node` lowers an `AttributeApplication` to an `AttributeUse` (the constructor from
`RuntimeRefs.All`, an enum as its typed underlying integer, an array as an `ArrayInit`). It has no consumer until step 4;
`RepositoryAttributeNodesTests` holds every fixture's applications to the text renderer token for token (the renderer escapes a
`char` as `'+'`, the printer writes `'+'`: one value, one blob). The text renderer stays the text path: a hole needs a
lowering scope (`EmitHole.Begin`), and the renderer is also called outside one.

**The IL backends.** `Backend.Cil`, `.Srm` and `.Cecil` lower the bound tree themselves and read no declaration or closure node
of the emit tree (a grep for `ParameterDecl|AttributeUse|DisplayClassDecl` under them finds none); they write the host entry's
attributes from `AttributeApplication` already. "Both IL backends" for these nodes is N/A until a backend prints the emit tree.

**Step 3 needs more than this note listed.** `PublishedRecordEmitter`'s record struct uses, beyond today's node set: a record
struct's explicit parameterless constructor (D19 refuses one), get/set auto-properties (no setter node), `readonly` instance
methods, `out` parameters, optional parameters with defaults on module methods, property patterns (`is { Length: n } __wd`),
`for` loops, `Array.Fill` and `StringBuilder` calls. Each is a node-set addition with its rule, as in step 1; plan step 3 as
two branches (the node set, then the producer) or narrow the record's text first.

**NEXT.** Step 3b, `DataEmitter.FreshArea` as a node: `OccurrenceRunEmit.Lambda(b, Func<StorageCell>, [], _images.NewCell(...))`
with the text form a hole of it; then step 3a as above, then step 4.

**Stop rule.** This branch's `git diff -w` of `src` against 7ed0c98fa4: 235 added, 46 deleted, 281 lines.
