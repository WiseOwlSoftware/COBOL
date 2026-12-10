## PB6895: DISPLAY of an occurs-depending group, a variable-length group and the report counters as emit-tree nodes

kb/Work PB6895 (the DISPLAY operands PB6892 left on the text path), wave 20262448 B. A behaviour-neutral conversion of the lowering; the note stays open for the shapes whose
renderer is still text.

**Re-probe** (main 170bd5413b, scratch `w20262448b/probes`): `DISPLAY G` of an occurs-depending group printed `G.AsImage().Substring(0, CobolTable.OdoExtentChars(...))` as text,
a variable-length group `G2.CurrentImage()`, a group holding a DYNAMIC LENGTH member and an OCCURS DEPENDING table `VO.CurrentImage(CobolTable.OdoExtent(...))`, and
`DISPLAY PAGE-COUNTER` `CobolNum.FormatUnsignedDisplay(__RPT_0.PageCounter, 10)`. Run output `G=[ABCDE]`, `G=[ABC]`, `G2=[XYZQQ]`, `VO=[KLXY]`, `VO=[KLX]`, `TE=[ABZ]`,
`PC=0000000001 LC=0000000002`: what §2023:13.18.38.4 GR8, DOC-A.1-57 and §2023:8.4.3.15.4 GR1 give; unchanged after the change.

**Mechanism 1, a group's sending image.** `PlaceTree.SendingGroupImage` is the tree twin of `PlaceRenderer.SendingGroupImage`: an occurs-depending group's inner image cut to
`CobolTable.OdoExtentChars` over the wrapper's own geometry. `PlaceTree.CurrentImage` is `VarGroupCurrentImage`'s struct arm: the record struct's generated `CurrentImage`,
named by `RecordStructMembers.CurrentImage` (the declaration and the nested calls in `GroupImageCodec` now spell `CurrentImageName`), with the table's current count. The
choice between the struct, a cell window and the Tier-C loud stays one decision: `PlaceRenderer.VarGroupTransferStruct` exposes `ComposeVarGroup`'s struct arm, and
`IsVarGroupOperand` is the one test `VarGroupOperandImage`, `DisplayNodes.Group` and `GroupMove.FieldImage` ask. Sibling: the group MOVE's sender (`GroupMove.FieldImage`,
`StorageImage.Of`'s group arm) read `GroupImage` and refused the decorator; it reads the same two members now, so `MOVE OG TO X` is a Move node.

**Mechanism 2, LINE-COUNTER and PAGE-COUNTER.** `PlaceTree.ReportEngine` reads the program class's engine field and `DisplayNodes.CounterRegister` (LINAGE-COUNTER's arm,
generalized) shows the getter's value at the register's ten digits. `RuntimeApi.ReportEngineField` is now the one spelling of `__RPT_n`; the seventeen lines of
`ReportWriterEmitter` that spelled it read `RuntimeApi.ReportEngine`. A GLOBAL report's counter read from a contained program keeps the text.

**Tests.** `DisplayNodesTests` (eleven DISPLAY nodes; the report counters' node), `GroupMoveTests` (twenty MOVE nodes); `VariableLengthBoundaryDriftTests` reads the capability
gate in `IsVarGroupOperand`; `ThrowArmRatchetDriftTests` pins PlaceTree at 11 (CurrentImage over the open Place). Targeted run: `Passed! - Failed: 0, Passed: 771`.
Oracle: `=== ARCH-ORACLE: CONVERSION — 91 of 24530 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline
170bd5413b66, new 46ac2e1cee80) ===`. No inventory row moves (`closes_rows: []`, the note's reason); no golden, since no behaviour changed.

**Self-review.** Architecture: the tree reads the text's composition decision rather than a copy; no C# text in a node. Duplication: the engine-field name and the
`CurrentImage` name each have one spelling now. Performance: no new allocation on a run-time path; the lowering allocates one argument array per variable-length DISPLAY.
