# PB6969: R1, whether a published class carries its definition (decision, 2026-12-10, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: the build has not started.

**The question (review amendment R1, `2026-12-09-design-review-w20262435d.md`).** The copy design makes every published class that
is not FINAL carry its post-text-manipulation source in its module, so a module compiled later can re-bind it as a copy. That source
is the publisher's: anyone holding a library assembly could read the source of its classes.

**Decision: carrying is the publisher's option, off by default.** `--repository-definitions on|off` (default `off`). With `on`, each
published class that is not FINAL carries its `CarriedDefinition`; with `off`, none does. A skeleton always carries its source, as
today: an expansion cannot be built without it, and a publisher who publishes a parameterized class publishes it to be expanded.
An importer whose lineage needs a copy of an imported class published without a definition is refused with a diagnostic that names
the class, its module, and the option its publisher must set, in place of COBOL8989's present text.

**Why off by default.** Carrying source silently would surprise every publisher of a class library, and the shape that needs it (two
imported classes on two lineages of one subclass) is rare. The refusal is loud and names its remedy, so no program compiles to a
wrong answer. The interface typing of R3 does not depend on this option: every published non-FINAL class still emits its class and
factory interfaces, so a module that later turns the option on needs no change in the modules that reference its classes.

**Cost (CLAUDE.md rule 3).** With the default, the §2002:11.2.3 GR2 shape across two libraries is refused until the publisher
recompiles with the option; row 2002-GR-11.2.3-2 records that limit when slice 3 retires COBOL8989.

**Docs.** DESIGN-external-repository §0 item 10 (the option) and OO_DESIGN's PB6969 section (R1) state it.
