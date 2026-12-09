## Re-probed after landing — 2026-12-08, wave 20262401 group B

**Re-probe** (base bc3d2d25b0): the note's four members are gone. `git log -S VarGroupRunOf` names the landing,
04b9411063 ("PB6931: delete three caller-less VarGroup string builders from RuntimeApi"), and `Access.HostLandingRequireCapacity`
went with PB6928 (2f0ce213a7). The note's own follow-up was still open: `VarGroupValueComponents`, which PB6534 added, had no
caller once PB6312/PB6534 landed (`git grep -nw VarGroupValueComponents` found only its definition and two kb notes).

**Sibling sweep.** A script listed every `public`/`internal` member that `RuntimeApi.cs` declares (832) and searched every
tracked `.cs` file except `RuntimeApi.cs` for each name as a whole word. Seven names appear nowhere outside the file:

- `StrStoreJustified` stays: `StrStoreAligned` calls it, and three inventory rows (GR-13.18.32.4-1/-2, 2002-GR-13.16.30.3-1/-2)
  name it as a witness.
- Six are string builders that nothing calls, left behind when their emitters moved onto emit-tree nodes (PB6912, PB6534):
  `SortUseProcedureExited`, `VarGroupValueComponents`, `VarGroupOccurrences`, `VarGroupDyn`, `VarGroupElementCarriersAt` and
  `BitsWriteWindowInto`. All six are deleted. Each runtime member they named is still live through `RuntimeRefs`:
  `DispatchEmitter.cs` ~835 (`CobolSort.UseProcedureExited`), and `PublishedRecordEmitter.cs` ~516 (`ValueComponents`), ~608/620
  (`Dyn`, `Occurrences`, `ElementCarriersAt`) and ~766 (`CobolBits.WriteWindowInto`).

`dotnet build WiseOwl.Cobol.sln -c Debug`: 0 Warning(s), 0 Error(s).

**Sites:** `src/WiseOwl.Cobol.Lowering/Roslyn/RuntimeApi.cs` (`SortUseProcedureExited`, `VarGroupValueComponents`,
`VarGroupOccurrences`, `VarGroupDyn`, `VarGroupElementCarriersAt`, `BitsWriteWindowInto`).
