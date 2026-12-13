## Retired: PB6676 landed this step's importer as ImportedOoSymbols

This note's target (DESIGN-architecture-review §8.3 (24), step 2) moves the `IOoImporter` half out of
`MetadataRepositoryProvider` into its own type, and makes `ModuleNamespace` the one place a registrar's namespace is read.
Train train-20261213T053532Z landed PB6676 (PB6676/2026-12-13-landed-on-train.md), which delivers both. The importer is
`Binding/Repository/ImportedOoSymbols.cs` (`Class`, `Interface`, `Skeleton`, `Locate`, `NamespaceCollision`, both
`Complete`, `MethodOf`), built over the search, `RepositoryIndexCache`, which implements `IRepositoryProvider` alone and
never names the importer. The registrar reading is `ModuleNamespace.OfRegistrar`. Entry (24) now names the landed types,
so this note is retired.
