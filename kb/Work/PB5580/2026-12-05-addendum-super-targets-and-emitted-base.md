# PB5580: SUPER targets, the emitted base, and a repository that records every superclass (addendum to the 2026-12-03 decision)

This file stands beside the note (CLAUDE.md rule 8). Wave 20262336 group A built most of what the 2026-12-03 decision
(`2026-12-03-decision-copy-model-limits.md`) left refused. Each paragraph below says which limit it replaces.

**COBOL8991 is now narrow: SUPER targets.** A SUPER call whose selected method (§2002:8.4.2.8.3 GR3/GR4) the emitted
derivation does not reach below the calling definition used to be refused. Now the type that holds the selected method's
definition renders the method's body a second time under a non-virtual name (`NamingConvention.SuperTargetName`,
`__SUPER_<n>_<OWNER>_<METHOD>`). The method's own slot in that type calls this body, so the method still has one body.
The SUPER call reaches it directly by a cast to that type (`OoClassSymbol.SuperCallReaches`, `DefinitionSite`,
`SuperTargets`; `OoConformance.ResolveSuperSelections` records the targets; `OoEmitter.SuperCallTarget` renders the call).
This covers the shape the decision named (`class-name-1 OF SUPER` naming a later superclass whose method the first
lineage defines). The pin is in the shared class's own type. An unqualified SUPER in a copied class whose superclass an
earlier lineage shadows (a diamond's second arm) is NOT a SUPER target: §2023:8.4.3.8.4 GR3 resolves it on the runtime
class, so it stays refused, by the separate decision `2026-12-05-decision-super-runtime-class.md` (review R1-1).
**Still refused (COBOL8991), with the reason:** the selected method belongs to the standard class BASE or to an imported
class. Neither has a body that this compilation renders. Reaching that body directly would need the runtime, or the other
module, to publish a non-virtual entry for every method. That is a repository and runtime contract, not a choice the
emitter can make.

**COBOL8989 is now narrow: the emitted base.** A class of several superclasses no longer has to derive from its first
superclass. It derives from the first superclass whose lineage (a) holds every class this compilation cannot copy (BASE,
an imported class) and (b) appears in the subclass's lineage in that superclass's own order. Condition (b) keeps C#
dispatch below the copies in the §2002:9.3.5 item L2.2 order (`OoClassTableBuilder.ChooseEmittedBase`,
`OoClassSymbol.EmittedBase`). A copy renders a method unless an emitted-base class that the lineage inspects before it
defines the same name (`CopyRenders`). The first superclass always meets (b), so single inheritance and the old
multi-superclass output are unchanged. **Still refused (COBOL8989):** no superclass meets both conditions. Chiefly this is
two imported classes on two lineages, or BASE reached only through a superclass whose own lineage orders a shared class
differently. Building either would mean copying a class whose definitions this compilation does not have.

**The repository records the whole lineage.** `ClassRecord.Superclasses` (every superclass, in INHERITS order) replaced
`BaseIdentity`, and `ClassRecord.Carried` records whether a class is carried. The attributes are `CobolUnitAttribute.Superclasses`
and `CobolUnitAttribute.Carried`, schema version 3. An importer therefore resolves methods of an imported class of several
superclasses in its module's order, and types a reference to an imported carried class by that class's interfaces.
`ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage` proves it.

**Rows.** 2002-GR-11.2.3-2 and 2002-GR-8.4.2.8.3-4 stay PARTIAL. Only the two narrow refusals above keep them there, and
their notes say so. PB5580 stays `half` on those two shapes. Parametric polymorphism (A.4.10 item 3) stays declined, as the
decision recorded.
