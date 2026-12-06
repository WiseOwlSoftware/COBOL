## Entry 4448 — 2026-12-06 02:52 PST — PB6834: the CIL back ends, one lowering written by System.Reflection.Metadata and by Mono.Cecil

Stage 2 of the owner's three-back-end decision (PB6832 was stage 1). `cobol --backend srm` and `cobol --backend cecil`
compile a COBOL program straight to CIL; `csharp` stays the default and its output is unchanged.

**The shape.** Three assemblies. `WiseOwl.Cobol.Backend.Cil` holds the lowering, the seam and the family table, and
references neither writer library. `Backend.Cil.Srm` and `Backend.Cil.Cecil` each implement the seam (`IIlWriter`) and
a `CodeGenBackend`; neither references the other. The architecture-edges test holds all of that as assembly-reference
rules.

**The seam is a data model.** The lowering builds one `IlModule`. `IlBodyBuilder.Build` finishes each body once:
instruction forms, short and long branches, offsets, max stack, exception-clause order, local scopes. A writer chooses
nothing, which is what makes the differential a real test: one module, two writers, the decoded metadata, IL and PDB
compared table by table.

**Refusal, never a wrong answer.** Admission is a whitelist at three levels: the compilation and unit, a data item, a
statement shape. Anything else is diagnostic `CIL0001` naming the back end, the family and the shape; no file is
written, the driver's outcome is `BackendRefused` and the command exits 69. `CilFamilies.All` is the coverage, as data.

**The first families.** The program shell (the class the C# back end emits: `ICobolProgram`, the profiles, `Call`,
`__Activate`, the dispatcher, the host entry class with `[CobolUnit]`, `__CobolModule`, `Main`, the assembly's
`[CobolRepository]`), numeric DISPLAY integer items, DISPLAY, MOVE (an item sender to one
receiver), ADD ... TO, STOP RUN and GOBACK. Four probe programs, at 2023 and at edition 85, print the same output under csharp, srm and cecil; a fifth, with a group item, IF
and COMPUTE, is refused by both CIL back ends with one diagnostic per family and shape.

**What moved to make room.** The values of the repository attributes left the C# back end for
`WiseOwl.Cobol.Compiler.Backend.RepositoryAttributes`; the C# back end keeps only their spelling, and the CIL lowering
encodes the same values as blobs. `BoundCompilation.MainUnit` replaced a private copy in the C# back end.

**What the work found.**

- The System.Reflection.Metadata writer read the operand of `ldc.i4.m1` as an unsigned 16-bit value. The differential
  caught it.
- Mono.Cecil recomputes max stack and counts a call that returns `modreq void` (an init-only setter) as a push. The
  Cecil writer overwrites the header with the seam's value, in one place, with a test pinning Cecil's count (PB6835).
- Cecil wrote an ImportScope row only through a local scope; the rule is now one root row when any body has a scope,
  and every scope points at it.
- Fourteen malformed modules that the System.Reflection.Metadata writer refused, Cecil wrote. Refusal is now the
  seam's by type: `IlModule.Finish()` validates once and returns the frozen module, the only thing a writer accepts.
- A type-design review found seven more holes in the seam (a generic parameter in a definition, generic arity unchecked
  at a call, a class with no base type, the header form decided inside each library, the built-in type names spelled by
  each writer, a PDB name only one writer could state, validation by convention). All seven are closed.
- A comment review found `MOVE A TO B C` refused under "CALL and CANCEL": the binder wraps it in an operand-evaluation
  node that was filed in the wrong family. It is now refused under MOVE, by its shape.
- Four citations in the lowering, inherited from the plan, named the wrong general rule (DISPLAY GR5 and GR7 for GR6,
  GR9 and GR10; STOP RUN GR3 for GR6). Each citation is now checked against a quotation.

**The branch review (round 1).** The CIL lowering restated the `NumProfile` member list that
`PicInfo.ProfileInitializer` writes. The profile is now values in the compiler (`PicInfo.ProfileValues`); the C# back
end spells them, the CIL back ends call each init setter, and `NumProfileStatementDriftTests` fails when the runtime
adds a member the list does not state (proven by a plant). The type names a module reserves are one list
(`ModuleNamespace.ReservedTypeNames`). The PB2116 oracle stays IDENTICAL.

**Not in the seam yet.** Properties and events, generic parameters on a definition, field constants, `System.Type` and
boxed attribute arguments, PDB constants and imports. The next family that needs one adds it to the seam and both
writers.

