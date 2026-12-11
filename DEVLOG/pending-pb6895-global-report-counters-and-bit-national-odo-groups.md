## PB6895: a GLOBAL report's counters from a contained program and a bit or national occurs-depending group are DISPLAY nodes

Wave 20262456 A, kb/Work PB6895 (the DISPLAY operands PB6892 left on the text path). Two more operand shapes build as emit-tree nodes; the note stays open for the shapes
whose prerequisites have not landed (the arithmetic and intrinsic families' numeric, string and boolean channels, PB6878's window and view places, the current record).

**Re-probe** (main 67c74d628c, scratch `probes/grpt.cob` and `probes/bnodo.cob`): a DISPLAY of PAGE-COUNTER and LINE-COUNTER in a program contained one and two levels in the
declarer of a GLOBAL report was text, `CobolNum.FormatUnsignedDisplay(__outer.__outer.__RPT_0.PageCounter, 10)`, because `PlaceTree.ReportEngine` refused any depth above 0;
a DISPLAY of a GROUP-USAGE BIT or NATIONAL occurs-depending group was text, `BG.AsBits().Substring(0, CobolTable.OdoExtentTrimmed(...))` and
`NG.AsNat().Substring(0, (CobolTable.OdoExtentChars(...)) / 2)`, because `PlaceTree.SendingGroupValue` refused a bit or national decorator. The run output (`A PC=0000000001
LC=0000000003` through `C … LC=0000000005`; `BG=[101]`, `NG=[ABC]`, `BG=[10] NG=[AB]`, `BG=[] NG=[]`) is the same before and after.

**The fix.**
- `PlaceTree.ReportEngine` reads a report declared `depth` programs out through `PlaceTree.Outer`: `this`, then each contained class's `__outer` field in turn, over the container
  classes `UnitEmitters` now hands `TreeEmission` and `PlaceTree` nearest first (the list `TreeEmission.ProfileOwners` already read). A GLOBAL report's counters are global
  (§2023:13.14.4 GR1) and a contained program references them (§2023:8.4.6.2.1). `RuntimeApi.OuterField` is the one spelling of the field: the declaration in
  `ProgramClassEmitter`, its `OutTo` walk, the three `__RunGlobalUse` walks (`DispatchEmitter`, `EcEmitter`, `ProgramClassEmitter`), `RuntimeApi.OuterChain` and
  `ReportWriterEmitter`'s GR4 b) forward to the containing program's selector all read it (the sibling sweep: `grep -rn "__outer" src --include=*.cs` now finds only the constant
  and comments).
- `PlaceTree.SendingGroupValue` of a bit or national occurs-depending group cuts its inner's value to the current extent in its value's positions (§2023:13.18.38.4 GR8):
  `PlaceTree.CurrentPositions`, the tree twin of `PlaceRenderer.Positions`' two as-if-elementary arms, `CobolTable.OdoExtentTrimmed` for bit positions or the character extent
  over `RuntimeApi.BytesPerNational` for national positions. The character extent is `PlaceTree.CurrentChars`, which `SendingGroupImage` now shares. `DisplayNodes.Group`
  reaches it unchanged, and so does every other converted family that sends a group's value.

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Display,Move,Set --base 67c74d628c` printed `=== ARCH-ORACLE: CONVERSION — 10 of 24539 cases moved
their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 67c74d628c9a, new 0320a92c62c4-dirty) ===`, exit 0 (the dirty part was
tests and docs only). No conformance row moves: the conversion is behaviour-neutral, so no golden is added; `DisplayNodesTests` holds the shapes: thirteen DISPLAY nodes
(the bit and national occurs-depending groups added) and a new test of the GLOBAL report's counters read two programs in.

**Targeted tests.** Unit (`DisplayNodesTests`, `PlaceTree*`, `ThrowArmRatchet`, `EmitFamilies`, `RuntimeRefs`, `RuntimeAccessReader`, `GroupMoveTests`, `ElementEmissionScope`):
`Passed! - Failed: 0, Passed: 66`. RepoDrift (`ArchitectureEdges`, `UnconvertedCSharpRatchet`, `DocCommentShape`, `TwoArmCite`): `Passed! - Failed: 0, Passed: 31`.

**Self-review.** Architecture: one walk out of a contained program in the tree (`Outer`), one spelling of its field; the place tree still names no text. Code: each arm is
the text twin's, and the national divisor is the text's constant. Performance: the container classes are materialized once per unit. Duplication: the extent call
`SendingGroupImage` spelled inline is now `CurrentChars`, shared with the national arm.
