# PB6969: slice 1 built, the `CarriedDefinition` extract and R4 (a) (wave 20262450 A, 2026-12-10)

This file stands beside the note (CLAUDE.md rule 8). Kind: analysis. The note stays open: slices 2 and 3 remain.

- **Re-probe** on this branch (main 64e587677a, built 0/0): `ExternalRepositoryClassImportTests` all pass, so
  `TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` still asserts COBOL8989; row 2002-GR-11.2.3-2 stays PARTIAL.
- **Built (behaviour-neutral):** `CarriedDefinition(Source, Resolutions, State)` in `Binding/Model/SkeletonRecord.cs`; `SkeletonRecord` holds it
  as `Definition`. Its writer (`RepositoryAttributes.SkeletonAttribute`), reader (`RepositoryReader.Skeleton`), key (`ExpansionKey.Of`, the same
  part values, so every published expansion key is unchanged), producer (`SkeletonSource.ToRecord`) and re-parse (`OoExpansion.ImportedSkeleton`)
  read it there. The `[CobolSkeleton]` attribute and the repository schema (4) are unchanged.
- **R4 (a):** `CompileStateDriftTests` states each reason for every definition a module may carry. The one reason that named a skeleton's
  edition (`CopyNames`) now holds for a class definition at 2002 and later and is asserted (`ACarriedDefinitionsEdition_HasNoCopyNameWords`);
  `AClassDefinitionsOwnEnvironmentDivision_TravelsInItsCarriedText` re-parses a class that is not parameterized, with its own SPECIAL-NAMES
  (DECIMAL-POINT IS COMMA, CURRENCY SIGN ... WITH PICTURE SYMBOL) and REPOSITORY, from its carried text to the tree its group read.
- **Open for slice 2 (found by this slice's reading, not yet probed):** the state is taken at the definition's FIRST line (`CompileInputs.At`)
  and the carried text (`SkeletonText.Of`, on-channel tokens) holds no directive line, so a `>>TURN`, `>>PROPAGATE`, `>>REF-MOD-ZERO-LENGTH`,
  `>>LEAP-SECOND` or `>>DEFINE` written INSIDE a definition is not carried. A class definition is likelier than a skeleton to hold one; slice 2
  must probe it and carry the in-definition directive lines, or refuse to carry such a definition.
- **Next:** slice 2 (schema 5, `ClassRecord.Definition` under `--repository-definitions on`, the class and factory interfaces of every
  published non-FINAL class), then slice 3.
