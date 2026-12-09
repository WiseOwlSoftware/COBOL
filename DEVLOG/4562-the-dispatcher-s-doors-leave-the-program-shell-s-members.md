## Entry 4562 — 2026-12-09 02:08 PST — The dispatcher's doors leave the program shell's members (PB6906 decision 9)

Wave 20262410 group A (account operator) took up PB6906's open half. PB6939's addendum of 2026-12-08 gives it package (1) of the P3 wiring's prerequisites, moving the hatch's door out of the shell, and the dispatcher's share of package (2).

**Re-probe.** At 6a0136e5fa (main 43acaed503 plus train 20261209T085035Z, merged by fast-forward), `UnconvertedCSharpSites.json` lists seven ProgramShell members. Three are `DispatchEmitter`'s. Each did two jobs: it built the dispatcher's nodes, and it opened the runs of text that the statement emitters, the ALTER and report emitters, the file, transaction and communication emitters, the EC selectors and the OO method's local functions write. So the shell could not become Converted while any of those producers was unconverted.

**The fix shape.** Since PB6954 a family owns members. The three listed members keep their ratchet keys and become doors that do nothing else. The node building moved to `Dispatcher`, `DispatchBody` and `UseMachinery`, which open no run. They take each producer's closed run through typed records of delegates (`ProgramDoors`, `BodyDoors`, `UseDoors`, `LocalUseText`). `EmitFamilies` lists `DispatchEmitter.cs` and `ModuleRegistrarEmitter.cs` for ProgramShell member by member (`EmitFamilies.M`), every member but the doors, so each door belongs to no family. The classification prologue was the shell's own text inside `__Activate`; it is now a node (`ObjectComputerEmit.ClassificationPrologue`). DESIGN-emit-tree.md sections 5 and 9 state the rule. Three alternatives were refused: each producer opening its own run, a door inside `CodeWriter.cs`, and a door file of its own. The note's addendum says why.

**Proof.** `compare_oracle.py --conversion --families ProgramShell --base 6a0136e5fafd`: `=== ARCH-ORACLE: CONVERSION — 16 of 24451 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`. The 16 are the CHARACTER CLASSIFICATION programs, where `Globalization`'s two types are now spelled `global::`-qualified. The doors moved no tree. No snapshot was re-recorded.

**Goldens.** None. The change is behaviour-neutral (`closes_rows: []`, the IL is identical).

**Rows re-verdicted.** None.

**Self-review.**
- Architecture: the builders hold no `CodeWriter` call, and the doors hold no node building.
- Code: a run's order and its site are unchanged, so the tree is unchanged.
- Duplication: the sentence door exists once, in `EmitDispatchMethod`, which the program's door calls too.
- Performance: one delegate record per dispatcher, nothing on a hot path.
- One stale comment was fixed: the USE tiers' cases are nodes since PB6908.

**What stays (PB6906's Next).** ProgramShell still cannot be Converted, because of these members:
- `ProgramClassEmitter.EmitProgramClass`'s own residue. The GLOBAL bridges are ref-returning properties, which the node set cannot state. The rest is the presence properties, the carrier fields, the argument-area adaptation, `EndStorage`, `CloseFiles` and `NonfatalDispatch`.
- `ObjectComputerEmit.EmitMembers`' collation carriers.
- `ProgramEmitter.Emit`'s unit mechanism.

**Targeted tests.**
- `UnconvertedCSharpRatchetDriftTests`: Passed 2 of 2.
- Unit (`EmitFamiliesDriftTests`, `CilCoverageDriftTests`, `ConvertedFamilyRawTextAnalyzerTests`, `DispatcherPrinterTests`, `EmitDeclarationRulesTests`, `Lowering.Tree`): Passed 429 of 429.
- `EmittedCSharpSnapshotTests`: Passed 14 of 14.
- The drift tests that name the changed files: Unit Passed 39 of 39, RepoDrift Passed 12 of 12.

