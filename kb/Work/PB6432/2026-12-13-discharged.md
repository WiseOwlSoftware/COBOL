## Discharged (2026-12-13): the kept state is judged no seam by DESIGN-architecture-review §8.3 (23)

Source: the decision note PB7106 and the entry it records.

Three of this note's four targets landed (`StoreHandle`, `DeadOwnerSettle`, `StoreStatementMutex` with `StoreStatement`:
the addendum of 2026-12-08). The fourth, the state a CLOSE under commit control kept, was left as "not a seam yet" with two
options: an interface the connector implements, or `Attach` and `Detach` moved to the store side.

Entry (23) reads every member of `KeyedConnector` at origin/main 622b2a89e5 and judges the type not cut further. A third
option was designed and a refuter overturned it from the code: the kept fields (`_kept`, `_givenBack`,
`_unpublishedBySettle`) as a type whose operations take what they act on as arguments.

- An adopted kept handle is the connector's own handle (`TakeFileLock` sets both, `AbandonOpen` clears both).
- A kept state implies an attachment: `ReleaseKept`, `RetireKept`, `InheritKept` and `Detach` keep `_kept` and `_attached`
  paired, and `InheritKept` calls the organization's `InheritStore` between its test and its set.
- `RetakeKeptHandle` takes a handle with `StoreHandle.Take`, attaches it with `Attach`, and enters the store mutex: the
  "taken again" half of the rule needs the connector whole, so the rule would have had two owners, not one.
- `_givenBack` and `_unpublishedBySettle` live for one OPEN and are reset with `FileConnector`'s `_begunByOpen` and
  `_openChangedFile` (`OpenCore`, `AbandonOpen`, `CarryKeptOver`).
- `KeptFile` already owns the kept record and its endings (`Release`, `GiveBack`, `AdoptRestored`, `CommitTransaction`,
  `RollbackTransaction`), so the new type would have held one-line updates of that record.

The entry says what would change the verdict: a type for the whole hold (the connector's handle, the kept one and the
attachment) becomes a seam when `FileConnector` gives the state of an OPEN in progress a type of its own, or when the stores
take the attach. Not judged here: whether `CarryKeptOver` and `KeptFile.Release` can be one ending with two forms; they
differ in which record locks they release and in whose store and physical-file state they read, so that is a question of
behaviour, for a note of its own if someone raises it.

`KeyedConnectorBoundaryDriftTests` keeps the line ceiling as it is. Nothing is left for this note to do, so it is retired.
