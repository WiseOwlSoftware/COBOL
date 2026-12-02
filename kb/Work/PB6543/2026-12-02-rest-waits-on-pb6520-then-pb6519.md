# PB6543 — the open half waits on PB6520's branch and then PB6519 (wave 20262265 group A)

**Not made, and why.** Re-probed on main be8b678b3a: `StorePageSizeDriftTests` passes, and Store still names the three
tolerated IO types (`HostFile` in `Store/HandlePageMedium.cs`, `FixedFileAttributes` and `KeySegment` in `Store/MetaPage.cs`
and `Store/StoreKind.cs`).

- **`HostFile.IsFileSizeLimit`.** The SPLIT branch `worktree-wf_57dff069-506-1` (PB6520, a0333bc2ba, its finisher planned:
  kb/Work PB6520 addendum 2026-12-02) moves this member to `HostFaultClassifier` and edits `Store/HandlePageMedium.cs`,
  `Store/IPageMedium.cs` and `Store/PageHeader.cs`. PB6519 then moves the host classes into a Host layer below Store. Both
  rewrite the files this edge lives in, so changing the edge on main now would only conflict with the PB6520 finisher and be
  redone by PB6519.
- **`FixedFileAttributes` and `KeySegment`.** Both are runtime ABI types: the compiler emits `KeySegment`
  (`RuntimeApi.cs`, `KeyedIoEmitter.cs`), and both are in `PublicAPI.Shipped.txt`. Their new home is a namespace in the runtime
  layer table, which DESIGN-architecture-review §8.1 writes after the Move waves. The 2026-12-01 addendum already places
  them "together with or after the Host layer".

**Order.** First the PB6520 finisher lands. Then PB6519 (Host), together with these two moves. Then the drift test's
`Tolerated` map empties and this note lands.
