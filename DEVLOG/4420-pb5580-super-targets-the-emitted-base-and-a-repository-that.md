## Entry 4420 — 2026-12-05 08:37 PST — PB5580: SUPER targets, the emitted base, and a repository that records every superclass

Wave 20262336 group A (fix lane, account 1). PB5580 was `half`. The 2026-12-03 decision left two multiple-inheritance shapes
refused: COBOL8989 (a class off the first superclass's lineage that the compilation cannot copy) and COBOL8991 (a SUPER whose
selected method the emitted derivation does not reach). This branch builds most of both and narrows what is left.

**Re-probe.** On this branch before the change, both shapes refused as the decision recorded. One probe covered the
qualified SUPER past a shadowing first lineage (`scratch/p/supertgt.cob`). One covered the diamond's second-arm SUPER
(`diamondsuper.cob`), which the old check also refused without naming the shape (it stays refused; see the review finisher
below). One covered BASE through the second
superclass only (`basesecond.cob`).

**SUPER targets (COBOL8991 narrowed).** `BoundInvoke` now carries the selected method. `OoConformance.ResolveSuperSelections`
replaces `ValidateSuperSelections`. When the derivation reaches the selected method below the calling definition
(`OoClassSymbol.SuperCallReaches`, §2023:8.4.3.8.4 GR3/GR4), the call stays a C# base call. Otherwise the type that holds the
method's definition (`DefinitionSite`) records a SUPER target. That type renders the body under
`__SUPER_<n>_<OWNER>_<METHOD>` (`NamingConvention.SuperTargetName`), and the method's slot forwards to it. The SUPER call casts
to that type and calls the target (`OoEmitter.SuperCallTarget`). The refusal that remains is a target in BASE or in an
imported class, which has no body this compilation renders.

**The emitted base (COBOL8989 narrowed).** `OoClassTableBuilder.ChooseEmittedBase` picks the first superclass whose lineage
holds every no-source class, in the subclass's lineage order. `OoClassSymbol.EmittedBase` and `DeriveFrom` record the choice.
Copies follow the emitted base, and `CopyRenders` and `BaseCallReach` decide what a copy renders and overrides. When the first
superclass qualifies, the output is unchanged.

**Repository schema 3.** `ClassRecord.Superclasses` and `Carried` replace `BaseIdentity`, written as
`CobolUnitAttribute.Superclasses` and `Carried`. `MetadataRepositoryProvider.Complete` links every superclass, so an importer
sees the whole lineage. The new test `ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage`
covers this. The REPO-11 message now says "a superclass". The schema pin and 14 characterization snapshots move to 3.

**Goldens.**
- `8.4.2.8@2002-SELF-AND-SUPER/pb5580_super_reaches_shadowed_method` (accept 2002; 17 lines: the qualified SUPERs and a
  diamond's first-arm SUPER).
- `11.2@2002-CLASS-ID-PARAGRAPH/pb5580_base_through_second_superclass` (accept 2002).
- A refusal below the edition: `8.4.3.8-SELF-and-SUPER/pb5580-qualified-super-at-85` (COBOL0900 at 85).
- The two wiseowl refusals, reshaped to the narrowed shapes.
- `OoClassTablePositionTests` MULTIPLE-BASES, reshaped.

**Rows.** 2002-GR-11.2.3-2 and 2002-GR-8.4.2.8.3-4 were re-noted PARTIAL and re-sited by a record_verdicts batch, and the
`ValidateSuperSelections` witness was retired. The GAP count stays 1010 → 1010. The decision addendum is
`kb/Work/PB5580/2026-12-05-addendum-super-targets-and-emitted-base.md`. PB6712 was not reached.

**Review R1-1 (the finisher): an unqualified SUPER resolves on the runtime class.** The branch first ran a diamond's
second-arm SUPER with its static answer (P58DC's `SUPER "M"` ran P58DA's M in a P58DD object). §2023:8.4.3.8.4 GR3 bases the
search on the runtime class's methods, ignoring only the containing class and its subclasses, so the answer there is
P58DB's M (docs/conformance/3/D-SUPER-RUNTIME-CLASS.md). Dispatching a SUPER on the runtime class is a repository and runtime
contract, deferred by `kb/Work/PB5580/2026-12-05-decision-super-runtime-class.md`. `OoConformance.ValidateSuperRuntimeClasses`
now refuses COBOL8991 every class whose lineage changes an unqualified SUPER's answer (`OoClassSymbol.SuperSearchAnswer`). The
repository records each class's unqualified SUPER searches (`CobolUnitAttribute.SuperSearches`, `FactorySuperSearches`), so a
subclass in another module is asked too (`ExternalRepositoryClassImportTests.AnImportedClassesUnqualifiedSuper_IsAskedOfASubclassInAnotherModule`).
New refusal `wiseowl/cases/8.4.3.8-SELF-and-SUPER/pb5580-super-on-second-arm`; `pb5580-super-through-copy` now uses a
qualified SUPER, the shape it names. Rows: 2002-GR-8.4.2.8.3-3 recorded PARTIAL (2002 GAP 1010 → 1010), GR-8.4.3.8.4-3 re-noted
CONFORMS under the claimed optional item A.4.10 1 (2023 GAP 0 → 0).

