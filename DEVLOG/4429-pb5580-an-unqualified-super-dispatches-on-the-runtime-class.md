## Entry 4429 — 2026-12-05 12:23 PST — PB5580: an unqualified SUPER dispatches on the runtime class, and every SUPER into BASE or an imported class runs

**The mechanism.** §2023:8.4.3.8.4 GR3 searches the methods of the RUNTIME class and ignores the containing class and its
subclasses. Under multiple class inheritance the answer depends on the runtime class. Take a diamond's second arm, P58EC, in
`P58ED INHERITS FROM P58EB P58EC`, where both inherit P58EA. P58EC's `SUPER "M"` runs P58EA's M in a P58EC object and P58EB's M
in a P58ED object. Branch w20262336a refused this shape COBOL8991, under decision `PB5580/2026-12-05-decision-super-runtime-class.md`.
It also refused a SUPER whose selected method belonged to BASE or an imported class, because that method had no body the
compilation could reach.

**Re-probe.** At the base (4ae5f8987e), pb5580-super-on-second-arm and pb5580-super-through-copy were COBOL8991 refusals.

**The fix: one contract.**
- Every class that is not FINAL declares a `protected virtual` SUPER entry, `__SUPERCALL_<n>_<CLASS>_<METHOD>`, for each method
  name its unqualified SUPERs search for, in each half. The entry lives in the type that renders the class's definitions,
  whether that is the class's own type or a copy.
- The entry's default reaches the superclass's answer, and every unqualified SUPER calls the entry.
- Entries and targets name their class by its externalized name (`NamingConvention.SuperClassKey`), not its C# type name.
  Review R1-1 found that two modules' classes `QX AS "QX-ONE"` and `QX AS "QX-TWO"` on one lineage gave a subclass two
  members with one name (CS0111). No two classes of one run unit share an externalized name (§2023:8.3.2.2).
- Each class of the compilation, acting as the runtime class, overrides every entry of its lineage whose answer it changes.
  `OoClassTable.ResolveSuperCalls` is the one writer of SUPER targets and entry overrides. It replaces
  `OoConformance.ResolveSuperSelections` and `ValidateSuperRuntimeClasses`, both deleted.
- The bound tree now tells GR3 from GR4: `InvokeForm.Super` versus `SuperOf`, and `NewSuper` versus `NewSuperOf`.
- A class whose module publishes its repository record renders every method's SUPER target in every type of its derivation.
- The runtime's BASE renders `__SUPER_4_BASE___New` and `__SUPER_4_BASE___FactoryObject`.
- The repository records each class's emitted base, `ClassRecord.EmittedBase`, at schema 4, with the pin regenerated and the
  reader checking the version. An importer therefore finds the copy that holds an imported method's body, and overrides an
  imported class's entries.
- COBOL8991 is retired. COBOL8989, a lineage that would need a copy of a class with no source, stays refused. The reason is
  recorded in the new decision `PB5580/2026-12-05-decision-copy-of-no-source-class.md`.

**Design.** docs/OO_DESIGN.md has new bullets: "SUPER: the selected method's body", "SUPER: the runtime class" and "One narrow
shape not built". DESIGN-external-repository §6.6 gains "Version 3 → 4", which covers the contract and what an importer
overrides. D-SUPER-RUNTIME-CLASS, A.4.10, OO-OPTIONAL-ITEMS, README and migrating.md drop the retired shapes.

**Goldens.**
- pb5580_super_reaches_shadowed_method, at 2002, adds the second arm.
- pb5580-super-on-second-arm moved to cases/. It runs C-M, B-M, A-M and the factory chain, at 2002, 2014 and 2023.
- pb5580-super-through-copy moved to cases/. It runs SC-WHO, A-FO, NULL.
- New C# tests:
  - A runtime class in another module overrides an imported entry.
  - A SUPER into an imported class's copy.
  - A property SUPER on a second arm.
  - BASE's New reached by SUPER on a diamond.
  - Two classes of one lineage that share a class-name across two modules (X2-M, P-M).
  - A repository class record whose emitted base is none of its superclasses is malformed, and one that names a superclass reads.
- Filed PB6804 (review lead R1-3, which predates this branch): a carried class that overrides BASE's New or FactoryObject fails
  in Roslyn.

**Rows.**
- 2002-GR-8.4.2.8.3-3 and 2002-GR-8.4.2.8.3-4 change from PARTIAL to CONFORMS, which moves the 2002 GAP from 1010 to 1008.
- GR-8.4.3.8.4-3 and -4 are re-sited, with their refusal witnesses retired.
- GR-11.3.4-2, GR-11.3.4-4, SR-11.3.3-7 and SR-8.4.3.8.3-5 are restated.
- 2002-GR-11.2.3-2 stays PARTIAL because of COBOL8989.

