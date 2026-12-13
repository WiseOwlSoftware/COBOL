## Discharged (2026-12-13): designed as DESIGN-architecture-review §8.3 (24), carried by PB7110, PB7111

Source: the decision note PB7106 and the entry it records.

This note's target is designed as entry (24), read from every member at origin/main 622b2a89e5, in two steps:

- PB7110: `MetadataRepositoryProvider`, `RepositorySearchSpace`, `RepositoryFamily` and `RepositoryEntryOrigin` join
  `Binding/Repository`, one type per file; `StateOfExpansionFile` and its enum leave for `ExpansionTargetFile`;
  `OutputDirectory` and `OutputAssemblyName` become the search space's; the family's word (`KindWord`) joins
  `RepositoryFamily`.
- PB7111: the `IOoImporter` half leaves for `RepositoryOoImporter`, built over the provider, the search space and the
  edition; the registrar-to-namespace rule written twice joins `ModuleNamespace`.

Where the entry differs from this note's target, and why:

- The provider keeps its name. What stays in it is the search this note called `RepositoryIndexCache`, and a rename would
  change every caller for no change of responsibility.
- `ExpansionsNamed` and `ReferencersOf` stay in the provider. They run over its locations and its cache, as `ByName` and
  `ByWord` do; only the probe of the output file reads no state of the provider, and it alone leaves.
- The files move first, so the importer is born beside its family and reads the output assembly name on the search space.

Nothing is left for this note to do, so it is retired.
