## PB6878, PB6894: the MOVE receivers of a run-time width, and a slice over a group, as emit-tree nodes

Wave 20262475 B took the two retries the 2026-12-12 examinations asked for, one root: places whose width exists only at execution.

**Re-probe** (base 6a105bdb6c, Debug build 0 warnings 0 errors). A group MOVE into a national or usage-bit slice, into a dynamic-length item or into an
ANY LENGTH item, an elementary MOVE into the last two, and any store into a slice of a group (an alphanumeric group's image, a national group's positions)
all kept `MoveEmitter`'s text: `ReceivingStore.IsCharacterSlice`, `IsStorageArea` and `AlphanumericMove.IsReceiver` refused the receivers, and
`PlaceTree.Read`/`Write` refused every `GroupImagePlace`, `BitImagePlace` and `NatImagePlace` by its decorator arm.

**The mechanisms.**
- `PlaceTree.SlicePositions`, `PlaceRenderer.SliceLength`'s twin: the slice's positions at execution (a specified length through `CobolNum.Position32`, an omitted
  one to the end of identifier-1 floored at zero, §2023:8.4.3.3.4 GR5c). `ReceivingStore.SliceStorageArea(EmitBuilder, …)` decodes a national or usage-bit slice
  from the group's bytes fitted to the bytes those positions occupy (§2023:14.9.25.4 GR4, §2023:8.4.3.3.4 GR6). `Math.Max` joins the tree's base-library list.
- `ReceivingStore.DynamicContent`/`DynamicCharacters` (§2023:8.5.1.10.4's whole new content, `CobolDynString.Store` at the maximum) and `AnyLengthStorageArea`/
  `AnyLengthWidth` (§2023:13.18.2.4 GR1b's carrier length) are `EmitGroupToElementaryMove`'s two arms as nodes; `AlphanumericMove.TryBuildRunTimeWidth` is
  `ConvertSource`'s two arms for an alphanumeric or national item or literal (a figurative constant filling an ANY LENGTH item).
- `PlaceTree` reads a group's image or bit or national positions through its group channel (`SendingGroupImage`, `SendingGroupValue`, §2023:8.4.3.3.3 SR1) and
  stores a non-occurs-depending one back through `WriteGroupImage` or `FromBits`/`FromNat`.

**Proof.** `compare_oracle.py --conversion` over fifteen families, base 6a105bdb6c: `117 of 24753 cases moved their tree and/or C# text and nothing else: the
Roslyn IL and the diagnostics are identical`. `GroupMoveTests.TheRunTimeWidthReceivers_AreMoveStatementNodes` holds thirteen statement shapes; a run of national
slices of a dynamic-length and an ANY LENGTH item printed `PAB†` and `WXCD`, GR4's unconverted bytes.

**Self-review.** The text forms of the slice length were mirrored arm for arm, so the IL could not move (`(long)` of an `Occurrence` is its implicit operator in
both); the slice length is built once per use, as the text evaluates it; the stale "not numeric, PB6894" remark on `ReceivingStore.IsCharacterArea` went with the
change. What stays text is named in each note's landing addendum: a slice over a numeric item's image, an occurs-depending group's current-extent store, an
`ALL literal` into a run-time-width receiver, a figurative constant into a dynamic-length one, the READ of a dynamic-length record.

**Targeted tests.** `dotnet test --filter` over the group MOVE, PlaceTree, ReceivingStore, AlphanumericMove, RecordAreaStore, RuntimeRefs, converted-family and
emit-tree classes: `Passed! - Failed: 0, Passed: 199`.
