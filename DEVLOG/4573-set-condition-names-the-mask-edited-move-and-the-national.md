## Entry 4573 — 2026-12-09 07:09 PST — SET condition-names, the mask-edited MOVE and the national MOVE as emit-tree nodes, and a bit or national group's value store (PB6874, PB6886, PB6894)

Wave 20262418 group A took three more shapes off the text path of the MOVE and SET families. Each is behaviour-neutral: the Roslyn IL and the diagnostics of every
oracle program are unchanged.

**Re-probe.** On the base build (169d3e5373), probe programs under the wave's scratch directory showed each shape still written as text: `SET X-B TO TRUE` and the
other condition-name SETs were `UnconvertedStatements` holding the VALUE recipe's node as a hole (the `--emit-tree` dump of `setcond.cob`); `NumericMoveTests` asserted
`E = CobolEdit.` as text for `MOVE A TO E` into `PIC ZZ9.99`; `AlphanumericMove` refused every national receiver; and `PlaceTree.Write` refused a bit or national group by
name. DISPLAY's remaining shapes (kb/Work PB6895: a function, a reference-modified item) re-probed as text too and were not touched (`displeft.cob`).

**The mechanisms.**
- *A bit or national group's value store* (§2023:13.18.29.4 GR1b, GR2b). `PlaceTree.Write` now stores the group's boolean or national positions through the record struct's
  `FromBits` or `FromNat` (`WriteGroupValue`, `PlaceRenderer.ElementaryWrite`'s record-struct arm), named by `RecordStructMembers.FromBitsName`/`FromNatName`, which the bit and
  national codecs' declarations now spell. A view, an alias, the DEBUG-ITEM register and an occurs-depending group (GR8's splice) still refuse.
- *SET Format 4* (§2023:14.9.39.4 GR6, GR7). `SetNodes.TryConditions` stores the one VALUE recipe's node (`DataEmitter.ValueOf` over `ValueInitializer.InitializerFrom`)
  through `PlaceTree.WriteGroupImage` for an ordinary group and `PlaceTree.Write` otherwise. `SetEmitter.ConditionLiteral` and `TakesGroupImage` are now the one statement of
  the literal choice and the group test, asked by both paths. The first oracle run stopped on the checker: `1985-GR-VI_5_5_4-2`'s FILLER PIC 9 is stored as its image, so the
  recipe gives a string while the access path states a `long` (kb/Work PB6890's shape). A conditional variable stored as its image now keeps the text.
- *The mask-edited MOVE* (§2023:14.9.25.4 GR6, §2023:14.6.8.2 GR5). `NumericMove.Edited` builds `CobolEdit.Format` of a fixed-point literal's, ZERO's or a native item's
  unscaled value and scale. The editing configuration that `EditCfg` and `BwzFlag` write as argument text is now typed constants: BLANK WHEN ZERO, DECIMAL-POINT IS COMMA
  and the currency string. The currency symbol is the parameter's declared default (`DefaultOf`). Float-edited, LOCALE-edited and PICTURE EDITING receivers keep the text.
- *The national MOVE* (§2023:14.9.25.4 GR6). `AlphanumericMove` admits an elementary national receiver, which takes the same fixed-width fit as an alphanumeric one, and
  a national group receiving as its as-if N(m) through `FromNat`. It also admits a national elementary sender, whose read is its characters.

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Set,Move` (baseline 169d3e53738c) printed `=== ARCH-ORACLE: CONVERSION — 1367 of 24451 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 169d3e53738c, new 2ffbc11ec2e7-dirty) ===`
(Format 4 alone: 67; with the edited MOVE: 1280).

**Tests.** `SetNodesTests.ASetOfConditionNames_IsTheValueRecipeStoredAsNodes` (eight Set statement nodes: an elementary, numeric, group, bit-group, national-group and table
variable; the occurs-depending group keeps its text; the struct declares `FromBits` and `FromNat`). `NumericMoveTests` counts thirteen nodes (`E = CobolEdit.Format((Int128)(A), 2, "ZZ9.99");`),
and `AMaskEditedReceiver_IsAMoveStatementNode_WithItsEditingConfiguration` holds the currency string, the comma mode and BLANK WHEN ZERO, with the float-edited receiver as text.
`AlphanumericMoveTests.ANationalReceiver_AndANationalGroup_AreMoveStatementNodes` holds six national MOVEs. `PlaceTreeDriftTests` stores a string into every bit or national
group of its witness set, and a census floor requires at least one. `ConditionValueRecipeDriftTests` now holds the text and the node path to the one VALUE recipe
(`DataEmitter.ValueOf`), and it scans `SetNodes` as well as `SetEmitter` for a private copy. `ThrowArmRatchetDriftTests` raises `PlaceTree.cs`'s pin from 9 to 10 for
`WriteGroupValue`, a partial function over the open `Place` like its sending twin. One file was re-recorded, as this change intends:
`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_move_basic.85.g.cs.txt`. Its edited MOVE now prints the B2 widening `CobolEdit.Format((Int128)(WS_SIGNED), …)`;
the oracle proves the IL is unchanged.

**Self-review.** Architecture: each shape sits in its family's existing class, and the group channel's store stays in `PlaceTree`, beside its read. Full code: each node arm
cites the text arm it twins (`ElementaryWrite`, `ConvertSource`'s edited arm, `ReceivingStore.Characters`) and refuses what that arm handles differently. Duplication: the literal
choice and the group-image test had one copy in the text; they are now named members both paths ask. The edit's default currency symbol is read from the runtime member's
declared default, not written a second time. Performance: no new allocation on a hot path; the VALUE recipe's node is built once per pair.

**Notes.** PB6874, PB6886 and PB6894 each gain a Landing section with these sites, and each stays open for its remaining shapes. PB6892 and PB6895 are unchanged. The
landing closes no inventory row (a behaviour-neutral conversion).

