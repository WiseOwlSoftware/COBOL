## PB5580 finish re-probe: a carried class's ACTIVE-CLASS across assemblies, and the one shape left

Wave 20262422 group A was dispatched to finish PB5580, the `half` note for multiple class inheritance at 2002, on main
de8746dff8, which already carries the w20262419a landing (the emitted base may be any class of the lineage).

**Re-probe.** Built 0/0. `ExternalRepositoryClassImportTests.TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable`
passes: a class that inherits two imported classes on two lineages is still refused COBOL8989. That is the one shape the
decision `kb/Work/PB5580/2026-12-05-decision-copy-of-no-source-class.md` keeps refused, and it alone keeps row
2002-GR-11.2.3-2 PARTIAL. Parametric polymorphism reaches no 2002 row, because 2002 has no method overloading.

**The lead closed.** The previous report left one lead: no cross-assembly witness reached an imported carried class whose
method returns ACTIVE-CLASS. The new Fact `AnImportedCarriedClassesMethodReturningActiveClass_IsTypedByTheInvokingReference`
is that witness (§2023:13.18.60.4 GR22e). It passed on its first run, so the import arm had no defect there.

**Not built, and why.** Copying an imported class needs its method bodies to run on another type's object with that
object's own data. The design that does this is relocatable bodies: each class keeps a data part, emits static bodies over
its class interface, and its virtual methods forward to them. That redesigns OO emission and the repository schema, so it
is not a finish of this note. The report recommends that a design note take row 2002-GR-11.2.3-2. Addendum:
`kb/Work/PB5580/2026-12-09-addendum-finish-reprobe-w20262422a.md`.

**Tests.** `ExternalRepositoryClassImportTests`: `Passed! - Failed: 0, Passed: 17`.
