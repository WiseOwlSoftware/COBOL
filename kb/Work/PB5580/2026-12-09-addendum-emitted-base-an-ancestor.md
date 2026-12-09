# PB5580: the emitted base may be any class of the lineage; COBOL8989 now takes an imported class (addendum, 2026-12-09)

This file stands beside the note (CLAUDE.md rule 8). Wave 20262419 group A, the finish of the open half.

**Re-probe.** On main 4eb3459318 merged with worktree-wf_4bbfdd19-d75-1, the wiseowl case
`pb5580-inherited-copy-unavailable` (P58UC INHERITS FROM P58UA P58UB, lineage P58UC P58UA P58UZ P58UB BASE, BASE only
through P58UB, whose lineage P58UB P58UZ BASE orders P58UZ after P58UB) still printed `error COBOL8989: class 'P58UC'
inherits 'BASE' ...` at `--std 2002`. Legal source (§2002:11.2.3 GR2 inherits each class "according to 9.3.9").

**The root.** `OoClassTableBuilder.ChooseEmittedBase` asked only the SUPERCLASSES for a lineage holding every class without
source in the subclass's order. Nothing in the copy model needs the emitted base to be a direct superclass: the copies stack
above it in lineage order, so C# dispatch follows §2002:9.3.5 GRL2.2 whichever class of the lineage the base is. Now every
class of the lineage is a candidate, the superclasses first in the order written (so every shape that built before emits as
before), then the other ancestors in lineage order. BASE's lineage is BASE alone, so a class whose only no-source class is
BASE always has a base: COBOL8989 is reachable only with an imported class (two imported classes on two lineages), the shape
`2026-12-05-decision-copy-of-no-source-class.md` keeps refused, and row 2002-GR-11.2.3-2 stays PARTIAL for it alone.

**Two latent emitter assumptions the new shape exposed, fixed at their roots.**
1. A copy implemented its class's interfaces on its own type. When the base is not the first superclass, a copy's ancestor
   can be a copy stacked ABOVE it (P58UZ above P58UB), and C# admits an interface only on a type that holds every member
   (CS0535). `OoClassSymbol.CopiesImplementedAt` puts a copy's interfaces on the highest copy of its lineage (the class's own
   type when that is position 0); in every derivation that built before, each copy's ancestors stand below it, so the output
   is unchanged.
2. `BackendAnswers` described only methods with no OVERRIDE clause, but whether a slot overrides is a fact of the type that
   renders it: a copy of an override stacked above nothing of its name is a fresh slot with a universal dispatch case
   (`OoEmitter: method 'WHO' has a universal dispatch case and no bound descriptions`). Every method with no BY VALUE formal
   is now described.

**The repository.** The emitted base may name an ancestor the record does not list: `RepositoryReader` refuses an emitted
base only on a class of fewer than two superclasses, and `MetadataRepositoryProvider.Complete` resolves it on the completed
lineage (each superclass import completes its own first), reporting COBOL5965 when it names no class of the lineage. The
schema version is unchanged: no attribute changed shape, and a reader that met an ancestor before refused it loudly.

**Witnesses.** `pb5580_base_through_an_ancestor` (2002, runs) and its 85 twin (COBOL0900);
`ExternalRepositoryClassImportTests.AClassDerivedFromAnAncestor_IsImportedWhereItsModuleEmittedItsCopies` (an importer derives
from such a class and a `class-name OF SUPER` reaches a copy's body) and
`TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` (COBOL8989, positioned at the INHERITS clause, the
half of `OoClassTablePositionTests` whose single-compilation row no longer refuses).
