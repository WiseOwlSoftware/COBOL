## PB6878 slice store as emit-tree nodes (wave 20262466 B)

**PB6878, the reference-modified slice's store.** Re-probe on the base (5c76f17892): `PlaceTree.Write` refused a `RefModPlace` by name, because the storing
families (the group MOVE, and READ INTO through it) fitted the value to identifier-1's width before they called it, where the text's splice fits it to the slice's
run-time length; the first attempt's splice moved the IL of 8 oracle cases for that reason. The fix: `PlaceTree.Write` of a slice is `CobolString.SpliceInto` of the
inner item's characters written back into it (§2023:8.4.3.3.4 GR5; a boolean slice converted and padded with boolean zero, §2023:14.6.8.6), `PlaceTree.WriteFill` the
fill's repetition (§2023:8.3.3.6.4 GR2), and the families pass their characters unfitted: `GroupMove.TryBuildToElementary`'s slice arm through
`ReceivingStore.SliceStorageArea`'s node, and a new slice arm of `AlphanumericMove` (`MoveEmitter.SliceStore`'s twin). A national or usage-bit slice receiving a group's
bytes stays text.

Proof: `compare_oracle.py --conversion --families Move,FileInputOutput,Set,Debugging --base 5c76f1789298`: 399 of 24698 cases CONVERTED, the Roslyn IL and the
diagnostics identical, exit 0. `PlaceTreeTests` (14 passed) and `AlphanumericMoveTests` (6 passed) hold the shapes. No conformance row moves (a behaviour-neutral
conversion).
