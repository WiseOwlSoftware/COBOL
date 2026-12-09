# PB5580: held `blocked` until a design note owns a copy of an imported class (decision, 2026-12-09)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. Wave 20262425 group A, the third FINISH-FIRST dispatch of
this `half` note on 2026-12-09 (after w20262419a and w20262422a).

**Re-probe.** On main 2fe0d5dea5, built 0/0, `ExternalRepositoryClassImportTests` passes 17 of 17, among them
`TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable`: P5583C INHERITS FROM two imported root classes is still
refused COBOL8989. That shape is the only open item. Every other shape in the note's scope builds and has a witness
(addenda 2026-12-05 and 2026-12-09). Row 2002-GR-11.2.3-2 stays PARTIAL because of it alone. The source is legal:
§2002:11.2.3 GR2 says the INHERITS clause "specifies the names of classes that are inherited by class-name-1 according to
9.3.9, Class inheritance".

**Why another finish slice cannot close it.** Two dispatches have now reached the same conclusion
(`2026-12-05-decision-copy-of-no-source-class.md` and `2026-12-09-addendum-finish-reprobe-w20262422a.md`). A copy of an imported
class has to run that class's method bodies on another type's object, against that object's own data (§2002:9.3.9: "Each
instance object has its own copy of inherited data"). The importer has the class's signatures and no bodies. Two routes do
the job, and each one changes the whole OO back end:
- relocatable bodies, where every published class keeps its instance data in a data part and its methods forward to static
  bodies typed on its class interface; or default interface bodies over an abstract data-part accessor, which is the same
  change in a different form;
- the repository carries the class's bound unit or expanded source, and the importer re-binds it as a copy. That means a new
  repository schema, plus binding against the imported module's own REPOSITORY and options.

Each route changes the emission of every OO program and the repository contract. That is a redesign. It needs its own design
note and an adversarial review before anything is built, which is the design-first rule of DESIGN.md §0.5 and CLAUDE.md
rule 5.

**The decision: hold the note.** `status: half` keeps PB5580 in `work.py next`'s population, so the loop plans it as a
FINISH every wave. Three implementers re-probed it on one day and found nothing to build. That is spend on work whose inputs
did not change (CLAUDE.md, "Do not redo work"). The note now carries `status: blocked`, the hold `waiting_on` reads. The debt
stays where the 2026-12-05 decision put it: row 2002-GR-11.2.3-2 PARTIAL, COBOL8989 naming its remedy (order the superclasses
so the first one holds the classes with no source, or compile them in one group), and docs/conformance/5/A.4.10.md. The
built scope has already landed, and `closes_rows` is unchanged.

**What releases it.** The orchestrator allocates a design note (kind `analysis`, area compiler/oo): "a copy of an imported
class: relocatable bodies or a carried bound unit; repository schema 5". Row 2002-GR-11.2.3-2 moves to that note's
`inventory_rows`, and PB5580 then goes to `landed` with its `closes_rows` as they stand. An implementer has no id of its own to
allocate, so this file records the hold and the release condition, and the wave's report carries the request.

**Released the same day** (addendum `2026-12-09-addendum-row-moved-to-pb6969.md`): the design note is PB6969, it owns row
2002-GR-11.2.3-2, and PB5580 is `landed`.
