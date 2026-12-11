# PB6878: a reference-modified slice's store is built (2026-12-11, w20262466b)

The retry `2026-12-11-examined-2.md` asked for: the slice's store, with the storing families no longer fitting to the item.

- **The store:** `PlaceTree.Write` of a `RefModPlace` is `CobolString.SpliceInto` of the inner item's characters at the slice's leftmost position and length, written
  back into the inner item (§2023:8.4.3.3.4 GR5), `PlaceRenderer.Write`'s arm: a boolean slice's characters become boolean positions (`CobolBool.FromCharacters`, D-B5)
  padded with boolean zero (§2023:14.6.8.6). `PlaceTree.WriteFill` is the figurative constant's and `ALL literal`'s repetition over the slice (§2023:8.3.3.6.4 GR2),
  `PlaceRenderer.WriteFill`'s form. The slice arm is decided before the as-if-elementary arm, as the text's `Write` orders them.
- **The storing families ask the slice, not the item:** the splice is the §2023:14.6.8 alignment of the slice's run-time length, so a family passes its characters
  unfitted. The group MOVE into a slice (`GroupMove.TryBuildToElementary`'s slice arm, through `ReceivingStore.SliceStorageArea`'s node; READ INTO a slice is this
  MOVE) takes the sending image as it is, where it had fitted it to identifier-1's byte width (the 8 cases of the first attempt). `AlphanumericMove` gains the
  elementary MOVE into a slice (`MoveEmitter.SliceStore`'s twin: a fill, a literal or an alphanumeric or national item). The overlap prefill of a JUSTIFIED slice
  receiver (`MoveEmitter.TryOverlapPrefill`) now builds too.
- **Proof.** `python scripts/arch/compare_oracle.py --conversion --families Move,FileInputOutput,Set,Debugging --base 5c76f1789298` printed `=== ARCH-ORACLE: CONVERSION —
  399 of 24698 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 5c76f1789298, new 5c76f1789298-dirty) ===`,
  exit 0 (pb5211-read-into-edited-refmod among them). `PlaceTreeTests.ASliceReadsAsRefModOfItsItem_AndAStoreIntoOneIsTheTextsSplice` and
  `AlphanumericMoveTests.AStoreIntoASlice_IsTheSlicesSplice_AsAMoveStatementNode` hold the shapes.

**Still refused or text:** a national or usage-bit slice receiving a group's bytes (`ReceivingStore.SliceStorageArea`'s decode over the slice's run-time length in
bytes, `PlaceRenderer.SliceLength`; `ReceivingStore.IsCharacterSlice` admits neither); a slice over a decorated inner item (a group's, a numeric item's or a national
group's image), which refuses as its read does; and the lines `2026-12-11-examined-2.md` leaves after the store (coded windows, the pointer-located receipt, the BASED
pointer displacement, decorators, untyped positions).

**Sites (this landing):** `src/WiseOwl.Cobol.Lowering/Roslyn/PlaceTree.cs#Write`, `#WriteFill`, `#SliceWrite`; `src/WiseOwl.Cobol.Lowering/Verbs/AlphanumericMove.cs#TryBuild`,
`#TryBuildSlice`; `src/WiseOwl.Cobol.Lowering/Verbs/GroupMove.cs#TryBuildToElementary`; `src/WiseOwl.Cobol.Lowering/Verbs/ReceivingStore.cs#IsCharacterSlice`,
`#SliceStorageArea`; `docs/rearchitecture/DESIGN-emit-tree.md`.
