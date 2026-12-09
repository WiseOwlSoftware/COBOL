# PB5580: the finish re-probe of wave 20262422 group A; the open half is the decided COBOL8989 shape alone (addendum, 2026-12-09)

This file stands beside the note (CLAUDE.md rule 8). Wave 20262422 group A, a FINISH-FIRST dispatch of the `half` note, cut
from main de8746dff8 (which carries the w20262419a landing).

**Re-probe.** On that tree, built 0/0:
- `ExternalRepositoryClassImportTests.TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` passes:
  P5583C INHERITS FROM two imported classes on two lineages is still refused COBOL8989. That is the one shape
  `2026-12-05-decision-copy-of-no-source-class.md` keeps refused, and the only thing that keeps row 2002-GR-11.2.3-2
  PARTIAL and this note `half`. Every other shape of the note's scope builds (the 2026-12-09 ancestor addendum).
- Parametric polymorphism (the Scope line's other item) reaches no 2002 row: 2002 has no method overloading
  (`2026-12-03-decision-copy-model-limits.md`, last paragraph).

**The lead closed here.** The w20262419a report's one open lead said no cross-assembly witness reached an imported CARRIED
class whose method returns ACTIVE-CLASS. `AnImportedCarriedClassesMethodReturningActiveClass_IsTypedByTheInvokingReference`
is that witness: P5584A, copied above the emitted base P5584B in P5584C, returns `OBJECT REFERENCE ACTIVE-CLASS`
(`SET R TO SELF`); an importer receives it through a P5584C, a P5584D and a carried P5584A reference
(§2023:13.18.60.4 GR22e), and it runs `WHO P5584A`, `WHO P5584D`, `WHO P5584D`, `SAME`. It passed on its first run, so
the import arm had no defect there.

**Why the remaining shape is not built in this slice (the decision stands).** A copy of an imported class needs that
class's method bodies to run on another type's object with that object's own data. The one design that does it without
delegation (which would break SELF identity and, by §2002:9.3.9, "Each instance object has its own copy of inherited data") is
RELOCATABLE BODIES: every published class keeps its instance data in a data part of its own, emits each instance method
body as a static method over (its class interface as SELF, its data part, the arguments), and has its own virtual methods
forward to those bodies; an importer's copy then holds a data part and forwards the same way. That changes the emission
of every class and the repository contract (a new schema), and adds an indirection on every instance-data access of every
OO program. It is a redesign of OO emission, so it needs its own design note; it is not a finish of this note. The
recommendation goes to the orchestrator in the w20262422a report: allocate a design note that owns row 2002-GR-11.2.3-2,
so this note can land with its built scope, and stop re-dispatching this note as a finish in the meantime.
