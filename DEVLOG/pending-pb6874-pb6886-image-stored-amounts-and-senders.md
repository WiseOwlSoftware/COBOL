## PB6874, PB6886, PB6890: image-stored SET amounts and MOVE senders as emit-tree nodes; an access segment's type read from the decided storage

Wave 20262464 group A (account 1). The examined notes asked for one lowering for two shapes: the SET amount (kb/Work PB6874) and the numeric MOVE sender
(kb/Work PB6886) that is a fixed-point item stored as its character image.

**Re-probe.** On main 52fe76447d, `probes/img.cob` (six leaves of a group the program moves as a whole: zoned, signed with a fraction, 20 digits, COMP, SIGN LEADING
SEPARATE, COMP-3) gave text for every MOVE from a leaf (`R1 = (long)(CobolNum.Store(CobolNum.ParseImageSending(G.N1, _P_1), 0, _P_10, CobolRounding.Truncation));`) and every
SET amount (`Int128 __amt0 = (Int128)(CobolNum.ParseImageSending(G.N1, _P_1));`).

**The root was kb/Work PB6890.** Admitting the shape, `PlaceTree.TryRead` of the leaf answered `long`: the procedure binder builds an access path before
`StorageFormPass` decides the leaf is stored as its image, and each segment fixed its `StorageType` when built. `AccessSegment` now holds the source of its type, a fixed
type or a data item and which of its storages the step reaches, and resolves it when `Type` is asked. `TestSegments` builds its bare-typed steps through the same source.
PB6890 flips to `landed`; the refusals it named that are not this group's shapes (SET Format 4 into an image-stored variable, `GroupMove.FieldImage`,
`ReceivingStore.IsCharacterArea`) stay as unconverted shapes of their own notes, their comments corrected.

**The lowering.** `NumValue.OfImage`, the tree's one windowed reader, the twin of `NumericRenderer.WindowedNum`'s fixed-point lanes: the image decoded through the
item's profile at its picture's scale, `CobolNum.ParseImageSending` (or `ParseImageU128Sending` for an unsigned 16-byte item) where §2023:14.6.13.2 GR2's check applies.
`NumericMove.Sent` asks it under `SendingRef.MoveToNumeric`, so the native store, the mask edit and both floating-point conversions take an image-stored sender;
`SetNodes.NumericItem` asks it under `SendingRef.Normal`, so SET index TO, UP/DOWN BY, a pointer's amount and SET SIZE take an image-stored amount. A floating-point item stored
as its image and an item in a window or view (kb/Work PB6878) keep the text. `NumericImageDecodeSiteDriftTests` gains the tree's twin of its rule: only `NumValue.cs` (and the
published-record decode) names a fixed-point image decode as nodes.

**Tests.** `NumericMoveTests.AnImageStoredSender_IsItsDecodedImage_AsMoveStatementNodes`, `SetNodesTests.AnImageStoredAmount_IsItsDecodedImage_AsSetStatementNodes`,
`NumericImageDecodeSiteDriftTests.OnlyTheTreesOneWindowedReader_DecodesAFixedPointImageAsNodes`. The probe's output and `.g.cs` are byte-identical before and after.
`python scripts/arch/compare_oracle.py --conversion --families Move,Set,PointersAndAllocation,Display` (baseline 52fe76447dcc, new 973e388ab4ae) printed `=== ARCH-ORACLE: CONVERSION — 228 of 24571 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 52fe76447dcc, new 973e388ab4ae) ===`, exit 0. The Display family is listed because PB6890's fix corrects the tree of a DISPLAY of an occurs-depending group whose DEPENDING item is stored as its image (the count's `CobolPosition` read now names the `string` overload the text's call already bound; two cases, IL unchanged). No conformance row moves (a behaviour-neutral conversion).
