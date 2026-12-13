## Retired: PB6676 landed the split this note designs, under other names

This note's target (DESIGN-architecture-review §8.3 (24), step 1) was designed at origin/main 622b2a89e5, where
`Binding/MetadataRepositoryProvider.cs` still held three jobs. Train train-20261213T053532Z then landed PB6676's own target
(PB6676/2026-12-13-landed-on-train.md). The file is deleted. `RepositorySearchSpace`, `RepositoryFamily` and
`RepositoryEntryOrigin` are in `Binding/Repository`, one type per file, and the output assembly's name is
`RepositorySearchSpace.OutputAssemblyName`. The placement pass's questions (`ExpansionsNamed`, `ReferencersOf`,
`StateOfExpansionFile` with its `TargetFile` enum, `OutputDirectory`, `PublishedExpansion`) are one type,
`ExpansionFileInspector`, made over the search, which the placement pass alone makes and reads.

The landed split and this step differ in where the placement pass's questions live, not in which responsibilities are
separated. The step puts them on the provider, on the search space and in a static `ExpansionTargetFile`. The landed
code gives them one type of their own, which is the cut the R2 finding asked for. Entry (24) now describes the landed
types and gives this reasoning, so this note has nothing left to do and is retired.
