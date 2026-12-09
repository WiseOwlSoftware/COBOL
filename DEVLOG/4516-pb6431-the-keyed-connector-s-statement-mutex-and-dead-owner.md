## Entry 4516 — 2026-12-08 06:05 PST — PB6431: the keyed connector's statement mutex and dead-owner settle become types; the DeadOwners partial is gone

**The finish of a SPLIT branch, re-done rather than replayed.** Wave 20262213 group C left PB6431 on `worktree-wf_02caab65-271-3`
(fc44c9a478). Its train gate was RED in RENDERED VIEWS: `KeyedConnectorBoundaryDriftTests carries [Trait("Sweep", "tree")] but is
no tree-wide sweep` (`E:\COBOL-coord\logs\train-lane-20261130T052148Z-b1-gate1.log:1119`). Cherry-picking its two commits onto
main (5da68f206f) conflicted in five files, because main had landed PB6433 in the meantime: `StoreHandle` is the branch's
`KeyedStoreHandle`, the note's first target. So the remaining targets were re-done on main from the branch's design.

**Re-probe.** At 5da68f206f `KeyedConnector.cs` is 1,315 lines plus the 128-line `KeyedConnector.DeadOwners.cs` partial;
`KeyedStore.StatementDepth` (public, settable) and `KeyedStore.MutexHolder` are written from both files; the partial opens a
host handle and its region endpoint by hand (`HostFile.OpenConnectorStore` plus `HostRegionLocks.Open`), a second copy of
`StoreHandle.Take`, and sizes the input-output areas a second time. The finding held.

**Fix shape (behavior-neutral).** `StoreStatementMutex` (new) owns the depth and the holder, one per store
(`KeyedStore.Statement`); `Enter`, `EndStatement` and `WaitOutsideStatement` keep the policy. `DeadOwnerSettle.Settle` (new) is
the partial's scratch-handle settle, and now takes its handle through `StoreHandle.Take`, so every keyed host handle has one
taker. The partial is deleted; `SettleDeadOwnersOfTheOpen` moved into the main file; the entry's settle is inlined in `Enter`;
`AreaPages` is the one sizing. `StoreStatement` has its own file. `KeyedConnector.cs` is 1,381 lines with no partial. The
holdings gate stays the connector's (decision on DESIGN-architecture-review §8.3's row); the kept state is PB6432's remaining
step (addendum `kb/Work/PB6432/2026-12-08-statement-mutex-settle-extracted.md`).

**Pins and docs.** `KeyedConnectorBoundaryDriftTests` (new, without the `Sweep` trait): `HostFile.OpenConnectorStore(` only in
`StoreHandle`, `StoreHandle.Take(` only in the connector and the settle, `HostRegionLocks.HoldStoreMutex(` only in
`StoreStatementMutex`, no statement state on `KeyedStore`, one connector file under 1,420 lines. DESIGN-architecture-review §8.3's
`Runtime.IO.KeyedConnector` row names the new types; DESIGN-runtime-library 2.2.1.10 and DESIGN-communication-facility name the
new homes.

**Rows.** record_verdicts batch `pb6431-keyed-connector-statement-mutex-settle`: GR-9.1.18.5-p1, 3 code-locations re-sited off
the deleted partial; GAP 0 to 0. PB6431 landed with `closes_rows: []` (behavior-neutral).

**Verdicts.** Build `0 Warning(s)`, `0 Error(s)`. Unit, 87 keyed and registry classes: `Passed! - Failed: 0, Passed: 3008`.

