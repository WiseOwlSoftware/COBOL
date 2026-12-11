# PB6969: slice 2 built, schema 5 and every non-FINAL class carried (wave 20262460 A, 2026-12-11)

This file stands beside the note (CLAUDE.md rule 8). Kind: analysis, with two decisions recorded. The note stays open: slice 3 (the
copy unit and COBOL8989's retirement) remains, so row 2002-GR-11.2.3-2 stays PARTIAL and `closes_rows` stays `[]`.

- **Re-probe** on this branch (main c612e51077, built 0/0): `ExternalRepositoryClassImportTests` 17/17, so
  `TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` still asserts COBOL8989.
- **Built.** Schema 5: `[CobolSkeleton]` keeps the formals and the new `[CobolDefinition(source, …)]` carries a `CarriedDefinition`, a skeleton's
  always and a non-FINAL class's under `--repository-definitions on` (R1, default off), read as `ClassRecord.Definition`. The producer is
  `CarriedDefinitions.OfClass`, and `CarriedDefinitions.Resolution` is now the one resolution of a carried definition's specifier (the skeleton's
  `ExpansionPlacementPass` reads it too). R3: `OoClassTableBuilder.Build` marks every non-FINAL class written in the group carried, so every
  OO module emits the class and factory interfaces of such a class and types every reference to it that is not ONLY by them.
- **Siblings fixed with it (CS0266/CS0311 on an interface-typed reference reaching the universal type):** the ACTIVE-CLASS formal carrier,
  an INVOKE object-reference argument temporary, and a RETURNING delivered through `CobolArgAdapt.StoreReturn`, one conversion
  (`CallEmitter.ObjectReferenceAs`); and a class interface now extends the interfaces its half implements, with their inherited ones
  (`OoEmitter.EmitClassInterfaces`, §2023:11.8.4 GR2), so a class reference converts to an interface its class implements. An interface-name
  reference reached the first three before; the conversion covers it too.
- **Decision: an expansion keeps its class type.** A class of an expansion assembly, or an expansion placed in its group, is not marked
  carried: an expansion is referenced across assemblies by its placement, which names the class type, and it is never published with a
  definition a later module could copy. Marking it broke the expansion contract (`__CLASSIF_HOLD_BOX` missing in the importer).
- **Decision: a directive inside a class definition withholds its definition (COBOL9437, a warning).** The probe the slice-1 addendum asked for:
  a `>>DEFINE` or `>>TURN` written inside a class changes the state the rest of it is compiled under, and a `CarriedDefinition` states one state
  and carries no directive line, so the class is published without its definition and the warning names it; a copy that needs it is refused
  in slice 3 as R1's refusal is. Carrying the directive lines instead would make the carried text a second directive-processing input for one
  rare shape. `>>LEAP-SECOND` cannot occur there: §2023:7.3.17.3 SR1 "The LEAP-SECOND directive shall not be specified within a compilation
  unit", refused as COBOL2652 (`ALeapSecondDirectiveInsideAClass_IsRefused_NotWithheld`).
- **Found, outside this slice (reported as a lead, not filed here):** an IMPORTED skeleton is bound in the importing group without its recorded
  compilation variables: a skeleton whose `01 K CONSTANT FROM XV` reads a `>>DEFINE XV` (written before or inside the definition) compiles in
  its library and is refused in the client (COBOL1547, COBOL2364) — the expansion binds with the group's own `BindSession.CompilationVariables`
  (`ConstantOperandEvaluator`), not the `CompileState.CompilationVariables` the skeleton carries.
- **Next:** slice 3, the copy unit from `ClassRecord.Definition` (R2 digest, R4 (b)/(c)), retiring COBOL8989 and closing 2002-GR-11.2.3-2.
