**2026-12-08, targets (1), (3) and (4) are landed; (2), the kept state, is what remains (wave 20262381 group C).**

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. Three of this note's targets are types now:
(1) the handle is `StoreHandle` (kb/Work PB6433); (3) the `KeyedConnector.DeadOwners` partial is deleted, its scratch-handle
settle `DeadOwnerSettle.Settle` (through `StoreHandle.Take`), its OPEN step `KeyedConnector.SettleDeadOwnersOfTheOpen` in the
main file; (4) the statement depth and mutex holder are `StoreStatementMutex`, one per `KeyedStore` (`KeyedStore.Statement`),
no longer settable members of the store, and `StoreStatement` is its own file (kb/Work PB6431's Landed section).
`KeyedConnector.cs` is 1,381 lines (1,443 with its partial before).

**What remains: target (2), the kept state (`KeptAttachment`).** `_kept`, `_givenBack` and `_unpublishedBySettle`, and the
members that move them: `Lock`'s share swap, `RetakeKeptHandle`, `CarryKeptHoldings`, `CarryKeptOver`,
`InheritKept`, `RetireKept`, `ReleaseKept`, and the kept arms of `Attach`, `Detach`, `Recreate`, `AbandonOpen`, `CloseCore` and
`SettleDeadOwnersOfTheOpen`. It is not a seam yet: `RetakeKeptHandle` calls the connector's `Attach` and `Detach`, and
`Attach`/`Detach`/`AbandonOpen` branch on the kept state, so a type holding the fields would call back into the connector for
its own lifecycle. The design question this step owes: whether the kept state's re-OPEN arms become one method of a
`KeptAttachment` that receives the attach and detach as an interface the connector implements, or whether `Attach`/`Detach`
first move onto the store side (`KeyedStore`/`StoreTable`) so that both the connector and the kept state call them.
`KeyedConnectorBoundaryDriftTests`' line ceiling (1,420) is lowered when it lands.

**Sites:**
- `src/WiseOwl.Cobol.Runtime/IO/KeyedConnector.cs` (`Lock`, `RetakeKeptHandle`, `CarryKeptHoldings`, `CarryKeptOver`, `InheritKept`, `RetireKept`, `ReleaseKept`, `Attach`, `Detach`, `Recreate`, `AbandonOpen`, `CloseCore`, `SettleDeadOwnersOfTheOpen`)
- `src/WiseOwl.Cobol.Runtime/IO/KeptFile.cs` (`KeptFile`)
- `tests/WiseOwl.Cobol.Tests.Unit/KeyedConnectorBoundaryDriftTests.cs` (`KeyedConnectorLineCeiling`)
