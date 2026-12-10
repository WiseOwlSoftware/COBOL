## PB6874 and PB6886: a SET numeric receiver, an unsigned 16-byte SET amount and the unsigned 16-byte MOVE as emit-tree nodes

Wave 20262450 B took the next bounded shapes of the SET and numeric-MOVE conversions (kb/Work PB6874, PB6886); both notes stay open for their other shapes.

**Re-probe.** On main 64e587677a, `SET N TO IX` into a numeric item (§2023:14.9.39.4 GR2c) was `SetEmitter`'s text through `ArithmeticEmitter.StoreArith`;
every SET amount that was an unsigned 16-byte binary item (`PIC 9(25) COMP-5`) was text (`(Int128)(CobolNum.Widen(U))` into the landing, the `UInt128` overload of
`SetSize`); and every MOVE with an unsigned 16-byte receiver or sender was `MoveEmitter.ConvertSource`'s text (`unchecked((UInt128)(CobolNum.Store(…)))`,
`CobolNum.StoreU`, `CobolNum.RescaleStoreCapU` before an edit, `(double)(U)` or `CobolNum.Widen` into a float). Probes `shapes.cob`, `shapes2.cob`, `uamt.cob`.

**Fix shape.**
- `NumericMove.NativeCarrier` admits the `UInt128` carrier; `NumericMove.Stored` (now internal) stores a `UInt128` sender through `StoreU` and narrows into a `UInt128`
  receiver through `Int128.op_Explicit(Int128) : UInt128`. The note's premise that the tree needed an unchecked-conversion node was wrong: the compilation checks no
  overflow, so the text's `unchecked((UInt128)(…))` calls that same operator, and the oracle shows the IL unchanged.
- `NumericMove.Edited` lands a `UInt128` at the receiver's scale through `RescaleStoreCapU`; `FloatOf` converts a scale-0 one through `UInt128.op_Explicit(UInt128) :
  double` (a new `Tree/base-library.members.txt` line) and every other through `CobolNum.Widen`.
- `SetNodes.TryIndexes` stores a Format 1 numeric receiver through `NumericMove.Stored`, the MOVE's one store, so GR2c's store has no second copy.
  `SetNodes.NumericItem` keeps an unsigned 16-byte amount's `UInt128`, which `SetNodes.Exact` funnels through `CobolNum.Widen` for the landing and the pointer, and
  `TrySize` passes to the `UInt128` overload. `NumValue.IsUnsignedWide` is the one test of the lane.
- `docs/rearchitecture/DESIGN-emit-tree.md` (the SET and numeric MOVE paragraphs) and the `SetNodes` summary now state the converted shapes; the summary's stale "SIZE
  (Format 16) not built" and "a numeric data item amount refused" are corrected.

**Sibling sweep.** `grep -n "IsUnsignedWideBinary\|UInt128" src/WiseOwl.Cobol.Lowering/Verbs/*Nodes.cs src/WiseOwl.Cobol.Lowering/Verbs/NumericMove.cs` found the
other refusal of the same lane, `SetNodes.NumericItem`'s amount (SET index, pointer, capacity, SIZE), fixed here; `DisplayNodes` already reads the lane.

**Proof.** `compare_oracle.py --conversion --families Move,Set,PointersAndAllocation --base 64e587677a`: `=== ARCH-ORACLE: CONVERSION — 96 of 24530 cases moved their
tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 64e587677ad1, new 303200e2b7c3) ===`. Targeted unit tests
(`NumericMoveTests`, `SetNodesTests`, `RuntimeRefsDriftTests`, `SetIndexAmountLandingDriftTests`, `EmitTreeLoweringTests`, the CIL differential and IL-verify tests and
the emit-tree drift tests): `Passed! - Failed: 0, Passed: 141`. No conformance row moves (a behaviour-neutral conversion).
