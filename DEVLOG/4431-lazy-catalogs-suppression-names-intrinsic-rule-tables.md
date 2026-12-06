## Entry 4431 — 2026-12-05 14:33 PST — Lazy catalogs: suppression names, intrinsic rule tables, citation numbering (PB6818)

Every compile paid for three tables a clean compile never reads. `WarningSuppression.Of([])` returned `None`, and reading `None` ran the class initializer that also built `Known` by reflecting the 799-descriptor `DiagnosticCatalog`. `IntrinsicArgumentRules` held about 100 function schemas, the unscreened and name-kind tables and the class sets as static fields, so any MOVE or arithmetic (`ClassOf`) built them. `IntrinsicCatalog` built `Module1989` and the clause maps of three editions though only a citation paragraph reads them, for one edition.

Fix: each table now lives in a nested static class (`KnownNames`, `Tables`, `Numbering`) that the runtime initializes on first use; the clause maps are one `Lazy` per edition. The public names keep their shape (`Verified` and the other two are read-only properties over `Tables`). `IntrinsicArgumentClassDriftTests` locates the `Verified` initializer in the source text, so it now starts its search inside `Tables`. Diagnostics, their text and their order are unchanged.

Measured CPU of the 40-line `g85_f34_03.cob` at `--std 85`, Debug, 5 runs twice: mean 4.67 s before, 4.36 s after (about 0.3 s). Targeted tests (Intrinsic*, Suppress*, DiagnosticRegistry*, FunctionDeviceForm*, FunctionValueIntermediate*) pass after the drift-test fix. Not split: the `DiagnosticCatalog` initializer itself, which the placement rules still need.

