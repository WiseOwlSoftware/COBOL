## PB6285, PB6287: OperandText keeps the operand text; the record area, the storage codec and DISPLAY's device form get their own types, and the windowed decode is written once

Two R2 findings of the PB1754 architecture review, one root: `CodeGen/Emit/OperandText.cs` (census R0-0065, 957 lines).

**PB6285 (extract).** OperandText held four reasons to change: the operand character text that MOVE, the relations, STRING
and INSPECT read; the record-area channel that only the input-output, sort, messaging, communication and debug emitters
call; the storage-representation codec shared by CALL and INVOKE crossings, CONVERT and the group MOVE; and DISPLAY's
`--numeric-display` device form. Re-read on this tree (dfbb5e33e2), the four were exactly as the finding described, so the
split followed its target. `RecordAreaImage` (`Of`, `Extents`, `SendImage`, `SendExtents`, `CurrentRecord`,
`CurrentRecordLength`, with `AreaUse` now a top-level enum) holds the file-section rules (§2023:13.18.43.4 GR16, D-FRA, D-DL3).
`StorageImage` (`Of`, `OfCounterRegister`, `GroupMoveSender`, `Converter`, `IfDiffers`, `CarrierDiffersFromStorage`,
`RepresentationDiffersFromText`) holds the codec. `DisplayDeviceText.Of` sits beside `FunctionDeviceText` as the one home of
§2023:14.9.11.4 GR1's device form. It reaches the field text through `OperandText.FieldDeviceImage`, the one entry that sets
the device flag, so the option still has one reader. OperandText keeps `AsString` and its two visitors,
`AsTransferString`, the 1985 comparison temporaries and the field text. Every caller changed in the same change, with no
forwarders: 21 source files, 13 docs, the R0-0065 row of DESIGN-architecture-review §8.3, and the tolerated architecture
edge `OperandText -> IntrinsicArgumentRules`, which moved to `StorageImage` with the codec. The drift tests that read
OperandText.cs by path now read the file that holds the rule: RecordAreaUse, Gr4GroupDecision, GroupMoveSenderChannel,
NationalUnit, NumericDisplayForm and VariableLengthBoundary.

Seventeen inventory rows (eleven in 2023, one in 2002, five in 1985) cited a moved member as `OperandText.cs#<member>`.
record_verdicts batches re-sited them: the old location was retired with its reason, the new one added, and the notes'
prose renamed. No verdict changed, and the GAP did not move (2023 0 -> 0, 2002 1127 -> 1127, 1985 0 -> 0). The 1985 code
reads that cite `OperandText.cs#AsDeviceString` or `#NonElementaryMoveSender` are evidence at their pin and now appear in
`code_reads.py plan`'s re-read group, which is informational and never red.

**PB6287 (unify).** The windowed numeric decode was written three times: `NumericRenderer.WindowedNum`,
`NumericRenderer.FloatCarrierRead` and `OperandText.NonTextBytes` each chose the float, unsigned-16-byte or signed lane. The
copies differed only in the float carrier: arithmetic widens to binary64, while a content copy or its text keeps a binary32
item's own carrier. `WindowedNum` now takes that intent as a `WindowedRead` (`Arithmetic`, `Content`). `FloatCarrierRead` and
`NonTextBytes` ask it and only format the `NumX` it returns. `NumericImageDecodeSiteDriftTests` no longer admits
OperandText.cs as a decode site, and its new `TheTextAndContentReads_AskTheOneWindowedReader` pins both readers to the one
reader.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build`:
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 915ee10d9321-dirty) ===`. The only uncommitted
files at the capture were docs and notes.

**Self-review.** Architecture: one job per type. OperandText -> RecordAreaImage (the current-record operand's text is the
record area's image) -> StorageImage -> OperandText (the group-move sender's fallthrough is the operand text) is a cycle
of static helpers in one namespace, and both edges are rules about one operand, so it stays. Code: each moved body is
byte-identical apart from its callers' names, which the oracle confirms. Performance: no new allocation; the intent is an
enum. Duplication: the lane choice now exists once.

**Targeted tests.** Unit drift filter: `Passed! - Failed: 0, Passed: 30723`. RepoDrift: `Failed: 1, Passed: 269` (the
architecture edge above), then `ArchitectureEdgesDriftTests` `Passed! - Failed: 0, Passed: 6`. Characterization guard:
`Passed! - Failed: 0, Passed: 5`. Audits: `work.py check` well-formed, `generate.py --check` GREEN, `semgrep/verify.py`
PASS, `audit_annex_a1.py --check` no findings, `code_reads.py --check` GREEN, `audit_witness_loss.py --check` GREEN.
