## PB6878 slice store and PB6894 numeric receivers as emit-tree nodes; PB5577 VALIDATE's INVALID clause (wave 20262466 B)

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

**PB5577 S4, in part: the INVALID clause and VALIDATE's relation stage.** Re-probe on the base: `05 A PIC X VALUE "A" INVALID WHEN ...` drew COBOL2167
(SR33), because the VALUE clause's format-5 tail took the words; without the VALUE clause the INVALID clause was declined (COBOL1708). Spec (§2023:13.18.31,
§2023:14.9.50.4 GR5, GR6 d): the condition is evaluated in stage four, subordinate before group, only while the indicator is valid, several clauses joined by OR;
invalid sets the relation bit and stage five raises EC-VALIDATE-RELATION. The fix: the data binder keeps every INVALID clause (`ValidationClauses.Invalid`, built
by `IsBuilt`); `ValidateBinder.ScreenEntry` asks SR1 through `SubjectClassAdmits` (shared with DEFAULT SR1, COBOL9097); `TryRelationOf` binds the conditions per
statement into `ValidateElement.RelationInvalid`; `ValidateEmitter` runs stage four (bit 4) and raises the exception. The parser's `contentValidationPhraseHere` gives
`INVALID WHEN` after a VALUE clause on an entry that is not level 88 its one conforming reading. Refused by name (COBOL7363), the rest of S4 recorded in
kb/Work/PB5577/2026-12-11-s4-invalid-clause.md: a condition that reads storage of the operand (the §2023:13.18.17.4 GR1 default substitution), a container's
entry, and an element whose content check activates a function.

Goldens: pb5577-validate-relation-stage (accepted 2002, 2014, 2023; its output computed from the rules: run 1 checks A, B, G; run 2 the same and
EC-VALIDATE-RELATION; run 3 skips B, invalid on format, and raises EC-VALIDATE-FORMAT), pb5577-invalid-clause-below-2002 (COBOL0900 at 85, the moved declined
case), pb5577-invalid-pointer-subject (COBOL9097), pb5577-validate-relation-reads-operand (COBOL7363), pb5577-value-is-invalid-at-non-88 (COBOL2167). Seven
rows re-pointed through record_verdicts (verdicts unchanged, GAP 0 to 0, ten witnesses retired). The version-matrix row validation-clauses-2002 now writes
PRESENT WHEN, the permissive decline test too; EC-VALIDATE-RELATION left the declined raise sites. Targeted runs: Conformance (DeclinedFacility, the pb5577,
validate, pb556, pb5007 and pb983 cases) 448 of 451, the three reds the matrix row fixed after (VersionMatrixTests 3025 passed); Unit (Validate, Grammar,
Parser, ValueClause, StatementRaise, EcRaise, Declined) 620 of 621, the red the raise-site list fixed after (10 passed); RepoDrift
(SpecTraceabilityInventory, BackendContract) 35 passed.
