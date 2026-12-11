## Entry 4659 — 2026-12-11 01:12 PST — PB6999: the input-output store primitives return statement nodes; Adjudicate 1985 failed-OPEN re-OPEN (PB6967) and NOT END-OF-PAGE in the footing area (PB6968); PB6895: a GLOBAL report's counters from a contained program and a bit or national occurs-depending group are DISPLAY nodes

### PB6999: the input-output store primitives return statement nodes

**Mechanism.** Four emit-tree conversions (PB6975, PB6977, PB6978, PB6979) stopped at the same wall: the store primitives every
input-output emitter shares wrote their text through `ctx.Writer` themselves, so a member that called one could not become nodes.
`SequentialIoEmitter.EmitImageInto` (a READ, RETURN, communication, messaging or APPLY COMMIT restore distributing an image into a
record area, §2023:14.9.30.4 GR13c, §2023:14.9.34.4 GR3) and `SequentialIoEmitter.EmitStoreFileStatus` (the I-O status stored into
the FILE STATUS item, §2023:12.4.5.8.4 GR1) were the two.

**Re-probe.** On this tree (`dotnet build` 0 warnings 0 errors) both primitives were `void` members of the hatch ratchet, writing
`w.Line(PlaceRenderer.WriteRecordAreaImage(...))`, `ReceivingStore.StorageArea(...)` and `PlaceRenderer.Write(place, status)`; the
four notes' members reached them through 29 call sites.

**Fix shape (the decision is in kb/Work PB6999).** A primitive cannot be nodes only while `PlaceTree` refuses some places (a
REDEFINES view's window, a level-66 alias, a group with no image, a native numeric record, a unit with no program class), and a raw-text
member renamed or re-typed is a new ratchet member. So each keeps its name and parameters and RETURNS the statement: the nodes of the
new `Verbs/RecordAreaStore.cs` (file input-output family) where `PlaceTree` builds the place, else its old text recorded as one run
(`CodeWriter.OpenStatements`). `PlaceTree` gains `WriteRecordAreaImage` and `WriteFullGroupImage`, the twins of `PlaceRenderer`'s;
the storage-area decode node (`IsCharacterArea`, `StorageCharacters`) moves from `GroupMove` to `ReceivingStore`, beside its text,
and serves both the group MOVE into an elementary item and the READ into an elementary record area. Every caller places the
statement with `CodeWriter.Node`. `EmitStoreFileStatus` returns null for a file with no FILE STATUS clause.

**Half.** The sending channel `RecordAreaImage.Of` (APPLY COMMIT's save, a WRITE's image) has no node twin yet, and PB6978/PB6979
call other `PlaceRenderer` writes; PB6999 stays `half` and keeps PB6977, PB6978, PB6979 blocked; PB6975 is released.

**Goldens.** None: a behaviour-neutral conversion. `RecordAreaStoreTests` holds the shape (ten file input-output statement nodes for
six FILE STATUS stores and four character record areas, the printed stores, a native numeric record kept as one recorded run).

**Rows.** None (`closes_rows: []`, a conversion that moves no conformance row).

### Adjudicate 1985 failed-OPEN re-OPEN (PB6967) and NOT END-OF-PAGE in the footing area (PB6968)

Both rows were left undecided by the 1985 code re-read (reader CONFORMS, refuter DOUBTFUL). Re-probed at `--std 85` on this
build; neither diverges, so no runtime change.

**PB6967 (1985-GR-VII.1.3.5-3).** OPEN INPUT of a missing file 35, CLOSE 42, file made through a second FD, OPEN 00, READ 00.
§1985:VII.1.3.5 GR3 leaves the correcting technique implementor-defined (item 44 of the implementor-defined list);
DOC-A.1-105 defines it as CLOSE, and for a failed OPEN the closed state. A CLOSE of the unopened file answers 42, so no
program verb could invoke a technique otherwise and no program could retry an OPEN after a 35. Verdict CONFORMS.

**PB6968 (1985-GR-VII.4.7.4-9).** LINAGE 6 FOOTING 3, WRITE with only NOT END-OF-PAGE: transfers at counter 2 and after the
overflow (7), not at counters 3 to 6 nor on the overflow write. The literal reading of GR18 ("with the END-OF-PAGE phrase") is
rejected: it would take opposite arms for the footing area and for the page overflow, two causes of one condition
(§1985:VII.3.7.4 GR1). Recorded in `docs/conformance/4/NOT-EOP-FOOTING-1985.md`. Verdict CONFORMS.

Both verdicts, each with its written refutation reasoning, are in `kb/Work/PB6967/2026-12-10-adjudication.md` and
`kb/Work/PB6968/2026-12-10-adjudication.md`, recorded with `code_reads.py adjudicate`; both notes are landed and name their
row in `closes_rows`.

### PB6895: a GLOBAL report's counters from a contained program and a bit or national occurs-depending group are DISPLAY nodes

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

