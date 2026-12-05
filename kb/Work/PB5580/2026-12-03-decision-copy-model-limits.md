# PB5580: multiple class inheritance by the copy model, and the two shapes it does not build (decision, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8). Wave 20262297 group B implemented multiple CLASS inheritance at every
edition that has classes and retired COBOL0849; the design is `docs/OO_DESIGN.md`, Hard problems, "COBOL permits MULTIPLE
class inheritance".

**Decision 1, the linearization.** `OoClassSymbol.Lineage()` is depth-first, left to right as the INHERITS clause writes the
superclasses, each class once at its first reach. That is the reading of §2002:9.3.5 item L2.2 ("each inherited class upward in
the hierarchy of inheritance is inspected in left to right order as written in the INHERITS clause"); §2023:9.3.6 says "in the order in which the
hierarchy is specified in the INHERITS clause". A C3 order would bind a later superclass's override of a shared ancestor's method before the ancestor; the
standard's sentence names no such merge, so the plain reading is taken, and docs/conformance/5/A.4.10.md says so.

**Decision 2, the emission.** The copy model of §2002:9.3.9's NOTE ("as if their source code had a copy of the superclass
definitions"): one C# base (the first superclass), every other class of the lineage that the first lineage lacks re-emitted
from its own bound unit as a copy type stacked above it, carried classes typed by their class and factory interfaces.
Single-inheritance output is unchanged.

**Decision 3, two shapes refused, debt taken here (CLAUDE.md rule 3).** Both reject legal source; both are the copy
model's own edges, and each has a named way out that writes the same class.
- COBOL8989: a superclass off the first lineage whose definitions the compilation does not hold, the standard class BASE
  (implemented by the runtime) or a class imported from the external repository. A copy is made from bound source; BASE as a
  copy would re-root a class that does not itself inherit BASE, and the repository records no method bodies. Way out: name
  that superclass first, or give the first superclass the same ancestor.
- COBOL8991: a SUPER whose selected method (§2023:8.4.3.8.4 GR3/GR4) is not the one the emitted derivation reaches below
  the calling definition: chiefly `class-name-1 OF SUPER` naming a later superclass whose method the first lineage also
  defines, so the copy omits it. Way out: declare the method in the subclass. Building it means emitting the shadowed
  method a second time under a non-virtual name and pointing the SUPER call at it.
- The external repository's `ClassRecord` carries one `BaseIdentity`, so an importing compilation sees an imported
  multi-superclass class through its first lineage alone (a conformance check against its other superclasses refuses,
  never miscompiles).

**Rows.** At 2002, where multiple inheritance is not optional (§2002:3.1), these limits keep 2002-GR-11.2.3-2 and
2002-GR-8.4.2.8.3-4 PARTIAL and PB5580 `half`. At 2023 multiple class inheritance is the optional Annex A.4.10 item 1;
the A.4.10 row documents the claim and its two limits, so the 2023 rows of the claimed surface stay CONFORMS.

Parametric polymorphism (A.4.10 item 3), named in the note's Scope line, stays declined (COBOL0822): 2002 has no method
overloading, as the 2026-11-15 design addendum recorded, so no row of this note reaches it.
