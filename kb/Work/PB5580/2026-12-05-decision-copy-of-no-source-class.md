# PB5580: the SUPER contract is built; a copy of a class with no source stays refused (decision, 2026-12-05)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. Wave 20262342 group A built the SUPER contract that
`2026-12-05-decision-super-runtime-class.md` deferred and the SUPER targets into BASE and imported classes that
`2026-12-05-addendum-super-targets-and-emitted-base.md` left refused. This decision supersedes both on those points and
records the one shape that stays refused.

**Built: an unqualified SUPER dispatches on the runtime class.** §2023:8.4.3.8.4 GR3 searches the methods of the runtime class,
ignoring the containing class and its subclasses (docs/conformance/3/D-SUPER-RUNTIME-CLASS.md). Each class that is not FINAL
declares a `protected virtual` SUPER entry per method name its unqualified SUPERs search for (`__SUPERCALL_<n>_<CLASS>_<METHOD>`,
`NamingConvention.SuperEntryName`, `OoClassSymbol.SuperEntries`), whose default reaches its superclass's answer; every unqualified
SUPER calls it; and every class of the compilation, as the runtime class, overrides each entry of its lineage whose answer it
changes (`OoClassTable.ResolveSuperCalls`, `OoClassSymbol.SuperEntryOverrides`). The bound tree tells GR3 from GR4
(`InvokeForm.Super` and `InvokeForm.SuperOf`, `NewSuper` and `NewSuperOf`). `OoConformance.ValidateSuperRuntimeClasses` is
deleted, and `pb5580-super-on-second-arm` runs: C-M, B-M, A-M.

**Built: a SUPER into BASE or an imported class.** A class whose module publishes its repository record renders every method's
SUPER target in every type of its derivation, its copies included, and the runtime's BASE renders `__SUPER_4_BASE___New` and
`__SUPER_4_BASE___FactoryObject`. The repository records where a module emitted each copy (`ClassRecord.EmittedBase`, schema 4),
so an importer finds the type that holds a selected method's body. `pb5580-super-through-copy` runs.

**Retired: COBOL8991.** Both of its shapes are built; the descriptor is deleted and the code never reallocated.

**Why one contract and not two.** An importer overrides an imported class's entries and calls its targets by name, so the names
are part of the repository contract (DESIGN-external-repository §6.6, version 3 to 4). The reader implements one schema version,
so a module compiled before the bump is refused as another version and recompiled; there is no reader for version 3.

**The names are formed from the externalized name (review R1-1).** Both names name the class by its externalized name in its one
upper-case spelling (`NamingConvention.SuperClassKey`), never its C# type name: two modules may each define a class `QX` (as
`"QX-ONE"` and `"QX-TWO"`) on one lineage, and a subclass overriding both entries would otherwise declare one member twice (CS0111
on legal source). Two classes of one run unit never share an externalized name (§2023:8.3.2.2; COBOL2213 refuses it within a
group), so two classes of one lineage never share a name. `TwoClassesOfOneLineageWithOneClassName_HaveTheirOwnSuperEntries`
runs that shape.

**Still refused: COBOL8989, a copy of a class with no source.** The copy model re-emits every class off the emitted base's
lineage from its OWN bound unit (§2002:9.3.9 NOTE). A lineage that no one superclass's lineage holds every no-source class of,
in the subclass's order (chiefly two imported classes on two lineages), would need a copy of an imported class or of BASE, and
this compilation has no bound unit for either: an imported class's repository record carries its signatures, not its
procedure division. Building it needs one of: delegation to an instance of the imported class (whose data would then not be the
subclass's own, against §2002:9.3.9: "Each instance object has its own copy of inherited data"), or the repository carrying the bound unit itself (a new schema of procedure bodies,
far beyond this note). Neither is a fix to this note's slice. The shape is rare (two imported multi-class lineages joined in a
third module), the refusal names the remedy (order the superclasses so the first holds the no-source classes, or compile them in
one group), and it stays debt recorded on row 2002-GR-11.2.3-2 (PARTIAL) and in docs/conformance/5/A.4.10.md.
