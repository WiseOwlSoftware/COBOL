# PB6969: slice 3 built, an imported class copied from its carried definition (wave 20262466 C, 2026-12-11)

This file stands beside the note (CLAUDE.md rule 8). Kind: analysis, with three decisions recorded. The note closes: row 2002-GR-11.2.3-2
goes from PARTIAL to CONFORMS, and COBOL8989 is retired.

- **Re-probe** on this branch (main 435f1052fe, built 0/0): `ExternalRepositoryClassImportTests` 17/17, so
  `TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` still asserted COBOL8989.
- **Built.** Each imported class that a class of the group copies gets a copy source (`OoClassSymbol.CopySource`, `OoClassTable.CopySources`).
  The carried text is lexed again under its recorded edition and words map. Its tokens are re-lined to the INHERITS clause in a
  `DiagnosticRegion`, the way an expansion of a repository skeleton is, and the copy is built by the steps a written class takes. Copy units
  bind as classes, follow the group's classes, and render only through `OoEmitter.EmitCopy` (`BoundCompilation.CopyUnits`). The design is in
  docs/OO_DESIGN.md, "A copy of an imported class", slice 3.
- **Decision: the emitted base prefers the group's sources.** `ChooseEmittedBase` first tries the classes that need no copy of an imported
  class. A lineage that the group's own sources serve therefore keeps the derivation it had before this slice, and only a lineage that needs
  a copy reads a carried definition. COBOL9467 refuses the lineage only when an imported class it must copy carries no definition, and it
  names `--repository-definitions on`.
- **Decision: a copy binds only as it was compiled (R4 (a)).** The recorded `CompileState` must bind as the group's state at the INHERITS
  clause (`CompileState.BindsAs`). Every REPOSITORY specifier of the copied text must also name the identity it recorded
  (`CarriedDefinitions.Resolution`). Anything else is COBOL9468. A copy bound under another state would not run the class its module
  published.
- **Decision: a copy's warnings are its module's.** They are withdrawn (`EditionContext.WithdrawWarningsOf`) because that module's
  compilation already reported them. An error in the copy stops the compilation at the INHERITS clause.
- **R2.** The copy's factory type initializer calls `CopiedDefinition.Verify(typeof(imported), digest)`. The digest covers the source, the
  state other than `FlagExtensions`, and the resolutions. A replaced module fails the check, which is EC-OO-METHOD (§2023:14.9.23.4 GR7b)
  through `RunUnit.FactoryObject` ("could not be initialized").
- **Tests** (`ExternalRepositoryClassImportTests`, 21/21):
  - `TwoImportedClassesOnTwoLineages_AreCopiedFromTheDefinitionTheirModuleCarries`: per-object copies of the inherited data, SELF as the
    subclass, and an EXTERNAL item shared with the program (§2023:13.18.22.4 GR1).
  - `…_PublishedWithoutTheirDefinitions_AreRefused` (COBOL9467).
  - `ACopyOfAnImportedClass_UnderAnotherEdition_IsRefused` (COBOL9468).
  - `ACopyOfAnImportedClass_WhoseModuleIsReplaced_StopsTheRunUnit` (R2).
  - `ASuperInACopiedMethod_SearchesTheRuntimeClassAcrossTwoLibraries` (R4 (c)).
