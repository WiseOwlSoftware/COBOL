# PB6234: `ObjectReferenceFacts` leaves `OoClassTable` (wave 20262278 group A)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. Status: `half`.

**Done (behavior-neutral):** the third step of `2026-12-02-step-1-override-resolver.md`'s list, built before the first two
because it touches neither the group tier nor the REPOSITORY answers. The static `Oo/ObjectReferenceFacts.cs` owns the
§2023:11.8.4 GR2 implements closure (`ImplementsClosure`) and the one derivation of an `ObjectReferenceOperand` (`Facts`,
read through `SetOperand`, `DescribedOperand` and the pair `SetOperands`). The text is unchanged except that the table's name
index is read as `table.Names` and the table is the first parameter. Callers: `OoConformance` (the SET table, the IMPLEMENTS
check), `ActivationDescriptions.Of`, `StorageFormPass`, `OoBinder`, `OverrideResolver` and the table's own
`ClassHasProperty`. `OoClassTableDecompositionDriftTests` carries its row, and the static/no-state fact now covers both
extracted types. Re-sited inventory rows: 5 of 2023 and 3 of 2002 (GAP unchanged); no stored code read names them.

**The next steps, in order:** 1, 2 and 4 of the step-1 addendum's list (the group-tier move, `RepositorySpecifierAnswers`,
`OoClassTableBuilder`).

**Sites (this step's diff):**
- `src/WiseOwl.Cobol.Compiler/Oo/ObjectReferenceFacts.cs` (whole: a new file, the members it took from OoClassTable)
- `src/WiseOwl.Cobol.Compiler/Oo/OoClassTable.cs` (`OoClassTable.ClassHasProperty`: reads the moved closure)
- `src/WiseOwl.Cobol.Compiler/Oo/OoConformance.cs` (`OoConformance.ValidateImplements`, `OoConformance.ClassRaisingCovered`, `OoConformance.ObjectRefAssignmentMismatch`: callers and doc comments)
- `src/WiseOwl.Cobol.Compiler/Oo/ActivationDescriptions.cs` (`ActivationDescriptions.Of`)
- `src/WiseOwl.Cobol.Compiler/Oo/OverrideResolver.cs` (`OverrideResolver.ResolveOverrides`)
- `src/WiseOwl.Cobol.Compiler/Binding/Passes/StorageFormPass.cs` (`StorageFormPass.HarmonizeStorageCrossings`)
- `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OoBinder.cs` (`OoBinder.SelfSenderRefusals`)
- `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ParameterConformance.cs` (whole: one doc-comment cref)
- `src/WiseOwl.Cobol.Runtime/Control/ObjectReferenceSet.cs` (`ObjectReferenceSet`: its doc comment)
- `docs/rearchitecture/DESIGN-architecture-review.md` (§8.3 (13)), `docs/OO_DESIGN.md`, `docs/rearchitecture/DESIGN-external-repository.md`
- `tests/WiseOwl.Cobol.Tests.Unit/Architecture/OoClassTableDecompositionDriftTests.cs` (`OoClassTableDecompositionDriftTests.Extracted`, `OoClassTableDecompositionDriftTests.TheExtractedConcern_IsStatic_AndHoldsNoState`)
- `tests/WiseOwl.Cobol.Tests.Unit/ObjectReferenceIdentityDescriptionTests.cs` (`ObjectReferenceIdentityDescriptionTests.TheCompileTimeSetOperand_KeepsTheWords`)
- `tests/WiseOwl.Cobol.Tests.Unit/ObjectReferenceSetDriftTests.cs` (`ObjectReferenceSetDriftTests.BothPhases_AskTheOneTable`)
- `tests/WiseOwl.Cobol.Tests.Unit/Listing/name-comparisons.json` (whole: the moved site's classification)
- `tests/version-matrix/inventory/` (GR-11.3.4-6, GR-11.4.4-1, GR-11.4.4-2, GR-11.8.4-2, SR-14.9.39.3-10) and
  `tests/version-matrix/inventory-2002/` (2002-GR-11.2.3-6, 2002-GR-11.3.3-1, 2002-SR-14.8.35.2-10)
