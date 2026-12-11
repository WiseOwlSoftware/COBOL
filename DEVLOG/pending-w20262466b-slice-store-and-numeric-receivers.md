## PB6878 slice store and PB6894 numeric receivers as emit-tree nodes (wave 20262466 B)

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

**PB6894, the image-held and image-decoded numeric receivers.** Re-probe on the base: a group MOVE into an elementary numeric item, a READ into an elementary numeric
record, the pre-2023 figurative fill into a numeric item and the four in-place overlap kinds were text, and a numeric sender held as its image was refused. The fix:
`NumValue.CarrierOfImage` is the one crossing decode as nodes (`CobolNum.StoreImage` of the carrier's own overload; `ParseImageSingle`/`ParseImageFloat` under the
carrier's identity cast, which the first oracle run showed is load-bearing: without it pb1556_elementary_record_area_2014 lost its conv.r8), `ReceivingStore.StorageArea`'s
node is `WriteDecoded`'s two arms for every fixed-width receiver, `NumericMove.TryBuildFillImage` the fill, and `MoveEmitter.TryInPlaceStore` the overlap kinds over
`GroupMove.StorageImageOf`. `GroupMove.FieldImage` sends an image-held numeric item's string, and now takes a reference-modified sender as `StorageImage.Of`'s slice arm
does (the old arm order would have packed a usage-bit slice to identifier-1's length).

Proof: `compare_oracle.py --conversion --families Move,FileInputOutput,Set,Debugging --base 5c76f1789298`: 472 of 24698 cases CONVERTED (73 more than the slice store
alone), IL and diagnostics identical, exit 0. The targeted unit set (Lowering.Tree, ReceivingStore, MoveOverlap, Gr4Group, RuntimeApiGuard, FillNumberKind,
GroupMoveSender, ExtractBoundary, ImplicitMoveConstruction): 530 passed, 0 failed. Three pinned "stays text" tests were rewritten to the node they now are
(`GroupMoveTests.AGroupMoveIntoANumericItem_IsItsImageStore`, `RecordAreaStoreTests.ANativeNumericRecord_DecodesItsCarrier_AsANode`, the node counts).
