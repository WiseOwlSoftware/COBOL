# PB5580: an unqualified SUPER whose answer the runtime class changes is refused, not dispatched (decision, 2026-12-05)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. It answers review R1-1 of acct1-review-w2336a-r1 on
branch `worktree-wf_2a60f04b-523-1`.

**The rule.** §2023:8.4.3.8.4 GR3: "If SUPER is specified for a method invocation, the method resolution is based on the set
of methods defined within the runtime class of the object that invoked the object referenced by SELF and ignores all the
methods defined in the class containing the invocation and all the methods defined in any subclass of that class."
§2002:8.4.2.8.3 GR3 has the same text without its first clause, and §2002:9.3.5 binds every invocation by "the class, at
runtime, of the object on which the method is invoked". The reading, with its trace, is docs/conformance/3/D-SUPER-RUNTIME-CLASS.md.

**What it means for the copy model.** The binder selects an unqualified SUPER once, over the containing class's superclass
(`OoBinder.OoPredefinedSearchRoot`), and the emitted call runs that method in every object. That is GR3's answer for every
runtime class whose lineage reaches no other arm before that superclass: every single-inheritance chain, and a diamond's first
arm. On a diamond's second arm it is not: in `P58DD INHERITS FROM P58DB P58DC` (both inheriting P58DA), P58DC's `SUPER "M"`
selects P58DA's M in a P58DC object and P58DB's M in a P58DD object. The branch first ran P58DA's M in both, and its golden
pinned that; review R1-1 found it.

**Decision: refuse the shape, defer the dispatch.** Running GR3's answer needs a SUPER that dispatches on the runtime class:
a virtual SUPER entry per containing class and method name, declared where the containing class's definitions are emitted
and overridden by every class whose answer differs. A class compiled in another module can be that runtime class (it imports
the containing class and inherits it beside another arm), so the entry is part of the repository and runtime contract: the
module that compiles the containing class must publish it under a name the importer can override, and the importer must
reach the answer's body, which for BASE or an imported class has no non-virtual entry today (the 2026-12-05 addendum's
COBOL8991 shape). That is a contract change beyond this branch. Until it is built, `OoConformance.ValidateSuperRuntimeClasses`
asks GR3 of every source class, as the runtime class, for every unqualified SUPER search of every class of its lineage
(`OoClassSymbol.SuperSearchAnswer`), and refuses COBOL8991 any class whose answer differs from the bound one. An imported
class's searches come from its repository entry (`CobolUnitAttribute.SuperSearches`, `FactorySuperSearches`, at schema 3),
so a subclass compiled in a later module is asked the same question. No program runs a SUPER with the static answer where
GR3 gives another.

**Why refusal and not a guess.** A refusal costs the programmer one qualification, and a wrong method would run silently. The
programmer qualifies the SUPER inside the inherited class's method (`object-class-name-1 OF SUPER`, GR4; allowed under one
superclass, §2023:8.4.3.8.3 SR6) or names that class first in INHERITS. An override in the subclass does not help, because
the inherited method's SUPER still runs in the subclass's objects (round-2 review lead, probe `review-w2336a/r2/src/p1_remedy.cob`). Rule 3 makes the refusal debt: it stays recorded here, in the A.4.10
row (docs/conformance/5/A.4.10.md), and on rows 2002-GR-8.4.2.8.3-3 (PARTIAL) and GR-8.4.3.8.4-3 (CONFORMS under the claimed
optional item A.4.10 1, as row GR-8.4.3.8.4-4 is). Witnesses: `conformance:cases/8.4.2.8@2002-SELF-AND-SUPER/pb5580_super_reaches_shadowed_method`
(first arm, B-M then A-M) and `conformance:wiseowl/cases/8.4.3.8-SELF-and-SUPER/pb5580-super-on-second-arm` (COBOL8991).

**What closes it.** The per-class SUPER entry: emitted for every unqualified SUPER, named by the containing class's identity
and the method's externalized name, recorded in the repository, and overridden by each runtime class from GR3's answer (a
base call where the derivation reaches it, else a SUPER target). The answer's body in BASE or an imported class needs the
same non-virtual entry the addendum's COBOL8991 shape does, so the two close together.
