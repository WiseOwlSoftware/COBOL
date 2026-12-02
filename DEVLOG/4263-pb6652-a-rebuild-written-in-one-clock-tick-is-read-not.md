## Entry 4263 — 2026-12-01 23:34 PST — PB6652: a rebuild written in one clock tick is read, not refused from stale facts

`RepositoryRelocateTests` had failed twice in train gates and once in a filtered run, each time passing alone. The cause was in
the product. `MetadataRepositoryProvider.Load` reopens a located entry, finds another module version id, and locates the file
again. That re-locate went through `RepositoryLocator.FactsOf`, whose per-process facts are keyed on the file's length and last
write time. A same-length replacement written inside one tick of the file system's clock keeps both, so the re-locate returned
the stale build. The provider then refused the file with COBOL5964 "replaced while this compilation read it", even for a rebuild
that still carries the unit. `FindInFile` now takes `replacedBuild`, the module version id the caller has proved gone, and
`FactsOf` reads the file again instead of answering from facts of that build. The tests now set the stamp back and keep the
length equal, so the same-tick case runs deterministically on every host. Without the argument, two cases fail; with it, all
pass. DESIGN-external-repository §7.4 records the rule.

