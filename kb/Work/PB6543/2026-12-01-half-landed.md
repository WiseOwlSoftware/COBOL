# PB6543 — half landed (wave 20262246 group D, carrying the work of wave 20262225 group B)

**Landed.**
- `PageHeader.PageSize` is the on-disk wire literal 4096. It is no longer an alias of the RESERVE input-output area tunable.
- `MetaPage.Describes` reads its caller's stream. `FileConnector.StoreFormatAt` opens that stream.
- `WeightedKeyOrder` moved out of `Store/` and into the connectors (`src/WiseOwl.Cobol.Runtime/IO/WeightedKeyOrder.cs`).
- DESIGN-runtime-library 2.2.1.3 decision 2 was amended to match.
- `StorePageSizeDriftTests` pins the page size and ratchets Store's remaining IO edges.

**Still open.** Store still depends on three IO types:
- `HostFile.IsFileSizeLimit` in `Store/HandlePageMedium.cs`. This waits on PB6519's Host move, which is held by the same 1985
  code-read re-read as PB6520 (see PB6519's addendum of this date).
- `FixedFileAttributes` and `KeySegment`. These are describe-the-file types that the store's meta page persists. They belong to
  a lower layer than the connectors, and they move together with or after the Host layer.
