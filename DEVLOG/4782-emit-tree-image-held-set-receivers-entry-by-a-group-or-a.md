## Entry 4782 — 2026-12-14 23:41 PST — Emit tree: image-held SET receivers, ENTRY by a group or a slice, run-time-width fills, and numeric and national byte views as nodes (PB6874, PB6894, PB6878)

Wave 20262488 group B. Three behaviour-neutral conversions of shapes the emit-tree families still left as text, each re-probed at base 23c8132286 with `--emit-tree`
(the statements stood as `UnconvertedStatements` lines) before the change.

**SET (kb/Work PB6874).** `SetNodes.TryConditions` no longer refuses a conditional variable stored as its image (`SET PK-SEVEN TO TRUE` over a COMP-3 item of a file
record): the VALUE recipe's image node (PB6890) is stored through `PlaceTree.Write` (§2023:14.9.39.4 GR6). A Format 1 numeric receiver that holds its storage image
(`SetNodes.IsImageReceiver`) takes the occurrence number through `NumericMove.StoredImage`, the numeric MOVE's truncating store encoded by the item's profile
(`CobolNum.FormatImage`; GR2c). `SET … TO ENTRY` names the unit by a slice's read or a group's value (`SetNodes.NameCharacters`, §2023:8.4.3.13.4 GR1). An
arithmetic-expression amount stays text: its value is `NumericRenderer`'s expression text with no node builder, the Arithmetic family's conversion.

**MOVE (kb/Work PB6894).** `AlphanumericMove.TryBuildRunTimeWidth` takes an ALL literal and a figurative constant into a dynamic-length item (one character, or the
literal: §2023:8.3.3.6.4 GR3b, GR3c) and an ALL literal into an ANY LENGTH item (`CobolString.Repeat` to the carrier's length, fitted: GR2; §2023:13.18.2.4 GR1b);
`AlphanumericMove.IsSender` takes a reference-modified sender (§2023:8.4.3.3.4 GR6). The "dynamic-length bit sender" line is re-verdicted: `PIC 1 USAGE BIT DYNAMIC
LENGTH` is refused (COBOL1561, §2023:13.18.19.3 SR1), and an ANY LENGTH bit sender into a group was already a node.

**PlaceTree (kb/Work PB6878).** `PlaceTree.Read`/`Write` build `NumericImagePlace` (`CobolNum.FormatImage` of the read, the overload C# binds; the store
`CobolNum.StoreImage` of the spliced bytes, or the IEEE decode `PlaceTree.FloatOfImage`, now shared by `NumValue.CarrierOfImage`) and `NationalBytesPlace`
(`NationalImage.Bytes`, `NationalImage.ReadWindow`). `MOVE ZD(2:3) TO X4` and `MOVE "99" TO ZW(3:2)` are Move nodes; probe `rm1.cob` printed the same values before and after.

**Proof.** `compare_oracle.py --conversion` over Move, Set, Display, FileInputOutput, Debugging, PointersAndAllocation, Termination, Accept, StringHandling,
InitializeAndValidate, IfAndEvaluate, Arithmetic, SortAndMerge, Search and PerformAndGoTo, baseline 23c8132286cd: 118 of 25026 cases moved their tree and/or C# text
and nothing else; the Roslyn IL and the diagnostics are identical. No golden: the behaviour does not change.

**Tests.** New `SetNodesTests.AnImageHeldReceiver_AndAUnitNamedByAGroupOrASlice_AreSetStatementNodes` and
`AlphanumericMoveTests.AFillIntoARunTimeWidth_AndANumericSlice_AreMoveStatementNodes`; `AlphanumericMoveTests` counts the slice sender as a node (11);
`MoveIdentificationNodesTests.TheLeadingSpacesPrefill_IsOneMoveNodeBeforeTheStore` expects the slice read's node print. `PlaceTreeDriftTests` lays both byte views
over every elementary item of its witness set (census kinds `NumericImageView`, `NationalBytesView`) and counts the `Int128` widening C# applies to a `long`
`FormatImage` argument as it counts `long`. The design doc's SET, MOVE and PlaceTree paragraphs describe the new arms.

**Self-review.** `GroupMove.FieldImage` chooses the `FormatImage` overload by the same read type as `PlaceTree.NumericImage`: a second statement of one choice, left
for the group MOVE's next change (a lead in the report). A figurative constant into a dynamic-length national item takes the alphanumeric fill category in the text and
the node alike (§2023:8.3.3.6.4 GR1 asks for a national value): a lead, not changed here because the change is behaviour-neutral.

