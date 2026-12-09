## Entry 4544 — 2026-12-08 17:59 PST — PB6931 follow-up: delete six more caller-less RuntimeApi string builders

PB6931 had already landed on the base (04b9411063 deleted `VarGroupRunOf`, `VarGroupWindowOf` and `VarGroupFixed`; PB6928 deleted
`Access.HostLandingRequireCapacity`). The note asked for one more check: delete `VarGroupValueComponents` if it was still uncalled
once PB6312/PB6534 landed. It was.

A sibling sweep listed all 832 members that `RuntimeApi.cs` declares and searched every tracked `.cs` file except `RuntimeApi.cs`
for each name. Seven names had no hit. `StrStoreJustified` stays, because `StrStoreAligned` calls it and inventory rows name it as
a witness. The other six had no caller: `SortUseProcedureExited`, `VarGroupValueComponents`, `VarGroupOccurrences`, `VarGroupDyn`,
`VarGroupElementCarriersAt` and `BitsWriteWindowInto`. They were left behind when PB6912 and PB6534 moved their emitters onto
emit-tree nodes. Each runtime member they named is still emitted through `RuntimeRefs` (`DispatchEmitter`, `PublishedRecordEmitter`).
All six are deleted. The addendum is `kb/Work/PB6931/2026-12-08-six-more-caller-less-builders.md`.

This deletes dead code only. Generated output does not change, and no golden, inventory row or diagnostic code is touched.
`dotnet build WiseOwl.Cobol.sln -c Debug` reports 0 warnings and 0 errors.

