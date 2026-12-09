**Step 4b, done: `Call` is a `MethodDecl`, so the host entry class holds no text (wave 20262388 A).** `HostEntryEmitter.CallBuilder`
builds it:
- each formal is a `ParameterDecl`: by `ref` for BY REFERENCE, `Nullable<T>` or a nullable reference for OPTIONAL, with its
  `FormalAttributes`, and the RETURNING record on `ReturnAttributes`;
- the body is the parts DESIGN-external-repository §4.3 lists, as statements;
- a record that holds references has its cell captured in one `DisplayClassDecl`, which the argument's `OverField` closures read
  and write;
- each argument is `CallEmitter.Described`'s node: a `CloneWith`, printed by the new C# printer arm;
- `CallProgram`'s arguments, `Area` among them, are all positional.

The text helpers are deleted: `EmitCallBody`, `Storage`, `ReceiverSeed`, `Arg`, `ArgOver`, `Decode`, the text `NumericDecode`
and `Unsigned16`, and `GroupCrossing`/`GroupImage`. `GroupAtomTable` now declares `__GroupAtoms` as a `StaticClass` `TypeDecl`
(`RefNode`), so a node can name an atom array. Two mechanisms changed on the way:
- **`RuntimeRefsRenderer` types a self-instantiated generic as an instance.** It used to type it as the open definition, so
  `ManagedPointer<string>.Cell(...)` typed as `ManagedPointer`1`. `RuntimeRefsDriftTests` now shapes reflection's definition the
  same way.
- **`EmitModule.TextTypes`.** These are the object classes, interfaces and skeletons that the OO emitter still writes as text. An
  object-reference formal names them as a `ModuleType`. The checker resolves those names, and B9 treats them as references.
  13 suite cases failed the check without it (for example 2002/g2exi04).

**The oracle:** run against base 4b2b290138, `--conversion --families ProgramShell,Repository,GroupRecords,ParametersAndLinkage`.
- 24444 cases: 9532 moved their tree or their C# text, and 8 changed their IL.
- The 8 are exactly the OPTIONAL formals of a value type: 2002/pb971, pb2671, pb5623, pb6107, pb615, pb2087,
  g2002-call-restricted-pointer, and 2014/pb971_function.
- The text's `x is null` on the `ref Nullable<T>` parameter made Roslyn copy it to a temporary before reading `HasValue`. Rule B9
  makes the node state `!x.HasValue` on the parameter in place, which drops that copy.
- That copy is the only difference. An experiment let B9 accept `is null` on `Nullable<T>` and printed it; the result was
  `=== ARCH-ORACLE: CONVERSION — 9532 of 24444 cases moved … the Roslyn IL and the diagnostics are identical`. The experiment was
  then reverted.
- B9 is kept: the in-place read is the IL a CIL back end emits too.

**Sites:** src/WiseOwl.Cobol.Lowering/HostEntryEmitter.cs; src/WiseOwl.Cobol.Lowering/GroupAtomTable.cs;
src/WiseOwl.Cobol.Lowering/Verbs/CallEmitter.cs; src/WiseOwl.Cobol.Lowering/EmitModule.cs; src/WiseOwl.Cobol.Lowering/CodeWriter.cs;
src/WiseOwl.Cobol.Lowering/ProgramEmitter.cs; src/WiseOwl.Cobol.Lowering/Tree/EmitTreeChecker.cs;
src/WiseOwl.Cobol.Lowering/Tree/EmitBodyChecker.cs; src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt;
src/WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs; src/WiseOwl.Cobol.Compiler.SourceGen/RuntimeRefsRenderer.cs.

PB6838 P2 is complete with this step: the program shell, the registrar, the USE tiers and the host entry class are all nodes.
Stop rule: this step's `git diff -w` of `src` is 335 added and 202 deleted lines.
