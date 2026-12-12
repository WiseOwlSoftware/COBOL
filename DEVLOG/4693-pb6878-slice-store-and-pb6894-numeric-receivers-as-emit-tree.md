## Entry 4693 — 2026-12-11 21:15 PST — PB6878 slice store and PB6894 numeric receivers as emit-tree nodes; PB5577 VALIDATE's INVALID clause (wave 20262466 B); PB6969 slice 3: an imported class copied from the definition its module carries; PB6488 S3: STRING, UNSTRING, SORT, MERGE, INSPECT and EVALUATE's WHEN phrase cite the 2002 and 2014 clause; A FORMAT file with no record description entry formats the entry of each READ INTO and WRITE FROM operand (PB5578)

### PB6878 slice store and PB6894 numeric receivers as emit-tree nodes; PB5577 VALIDATE's INVALID clause (wave 20262466 B)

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
§2023:14.9.50.4 GR5, GR6d): the condition is evaluated in stage four, subordinate before group, only while the indicator is valid, several clauses joined by OR;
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

### PB6969 slice 3: an imported class copied from the definition its module carries

**Mechanism.** A class that inherits from several classes derives from one emitted base. Every other class of its lineage is re-emitted as a
copy type (§2002:9.3.9; §2002:11.2.3 GR2). Before this change, a copy could only be made from a class written in the same group. A
lineage that needed a copy of an imported class, such as two imported classes on two lineages, was therefore refused COBOL8989.

**Re-probe.** On main 435f1052fe, built 0/0, `ExternalRepositoryClassImportTests` passed 17/17, so
`TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable` still asserted COBOL8989.

**Fix.**
- `OoClassTableBuilder.Build` chooses the emitted base first among the classes that need no copy of an imported class, and only then among
  those whose imported classes carry their definitions (schema 5, `--repository-definitions on`).
- Each imported class it must copy gets a copy source. That is its carried text, re-lexed under the recorded edition and words map,
  re-lined to the INHERITS clause in a `DiagnosticRegion`, and built by the steps a written class takes (`OoClassSymbol.CopySource`,
  `OoClassTable.CopySources`).
- The copy source binds only as it was compiled: the state at the INHERITS clause (`CompileState.BindsAs`) and every REPOSITORY
  specifier's identity must match, or the compilation refuses COBOL9468.
- An imported class carrying no definition is refused COBOL9467, which names the option.
- Copy units bind with the group's classes, hand their warnings back to their own module (`WithdrawWarningsOf`), and render only through
  `OoEmitter.EmitCopy` (`BoundCompilation.CopyUnits`). `OverrideResolver` joins each copy method's slot to its imported twin.
- R2: the copy's factory type initializer verifies the deployed class's `[CobolDefinition]` digest (`CopiedDefinition.Verify`). A replaced
  module stops the run unit with EC-OO-METHOD (§2023:14.9.23.4 GR7b).
- COBOL8989 is retired.

**Tests.** `ExternalRepositoryClassImportTests` adds five tests in place of the refusal:
- the copy itself: each object's own inherited data, SELF as the subclass, and an EXTERNAL item shared with the program;
- COBOL9467;
- COBOL9468 under another edition;
- R2 on a replaced module;
- an unqualified SUPER in a copied method that searches the runtime class across two libraries.

**Re-verdicted.** Row 2002-GR-11.2.3-2 goes from PARTIAL to CONFORMS (2002 GAP 2550 → 2549), and the retired witness is recorded. The notes
of five 2023 rows (GR-11.3.4-2, GR-11.3.4-4, GR-8.4.3.8.4-4, SR-11.3.3-7, SR-8.4.3.8.3-5) are restated without COBOL8989.
`tests/doc-facts/compiler-facts.json` and `tests/version-matrix/conformance-register.json` are regenerated by intent, for the retired and
new codes.

**Docs.** The slice 3 section of docs/OO_DESIGN.md, DESIGN-external-repository §10, A.4.10, OO-OPTIONAL-ITEMS, migrating.md and the README.

**Verdicts.**
- ExternalRepositoryClassImportTests: Passed 21/21.
- Unit (Oo|Repository|Inherit|Diagnostic|MethodRoster|CompileState|PublicApi|Catalog): Passed 4163/4163.
- generate.py --check: GREEN.

### PB6488 S3: STRING, UNSTRING, SORT, MERGE, INSPECT and EVALUATE's WHEN phrase cite the 2002 and 2014 clause

Slice S3 of the PB6488 sweep (`kb/Work/PB6488/2026-12-10-ratchet-exact-and-slices.md`): the 84 two-arm `EditionInfo.Cite`/`CiteRule` calls of
`StringUnstringBinder`, `SortMergePhraseBinder`, `SortBinder`, `InspectBinder`, `WhenPhraseBinder` and `SortKeyAdmission` now name their `y2002:` and
`y2014:` arms; the ratchet's baseline falls from 512 to 428. The dispatch named `StatementValidation.cs`, which S2 had finished (no two-arm call is left
in it), so the group's work was the next slice the note's own retry directive names.

**Re-probe.** Before the change `--std 2002` and `--std 2014` told a STRING, UNSTRING, SORT, MERGE, INSPECT or EVALUATE refusal the 2023 rule number
(`ISO §2023:14.9.43.3 SR4` for a reference-modified STRING receiver at --std 2002); after it each message cites its own edition's clause.

**Mechanism.** Each call got its edition arms, every locator through `cite.py --check` in its own edition. The clause maps differ by verb (STRING loses SR3
at 2002 and shifts SR4 to SR8 down by one; SORT's declarative rule is SR1 at 2002 and 2014 against SR3 at 2023; MERGE's SRn agree; key sub-rule b) differs
at both editions so the OCCURS sentence is f) alone, and d) at 2002 is one sentence about variable-length data items). A rule an edition lacks (STRING SR11,
UNSTRING SR10) is `CiteRuleFrom2014`. Plain-text 2023 citations the two-arm scan cannot count (SORT's table-form SR13/SR14a/SR14e/SR15 messages, the
table-sort key clause, the index-data-item rule in the key screen, UNSTRING's receiver sentence and constant-name rule) were fixed in the same files.
The class sentence of the key rule drops "message-tag" at 2002 and 2014, which lack that class.

**Goldens.** 26 refusals at --std 2002 (`pb6488-s3-*-2002`), 19 the 2002 twin of an existing refusal and 7 new programs (STRING INTO a reference-modified or
JUSTIFIED receiver, UNSTRING numeric sender, ALL-figurative delimiter, DELIMITER IN without DELIMITED BY, EVALUATE object count and NOT ANY), each expecting its
own edition's clause. Eight shared expectations in `conformance-suite/wiseowl/diagnostics` were cut before the edition-bound designator;
`SortMergeRecordSizeTests` and `StringUnstringOperandScreenTests` name each edition's clause.

**Verdicts.** `dotnet test` Conformance whole: Failed 0 after fixes (30818 tests; the first run showed 24 tests naming the 2023 clause at 2002, all updated);
RepoDrift 343 passed; Unit 46252 passed; `audit_code_citations.py --check` 0 findings; `rule_chains.py --check` GREEN.

**Not done, seen.** `ChoiceIndicators.ForPhrasePair` takes a bare 2023 subclause; INSPECT refuses a zero-length literal at --std 2014 under a rule only 2023 prints.

### A FORMAT file with no record description entry formats the entry of each READ INTO and WRITE FROM operand (PB5578)

ISO/IEC 1989:2002 §2002:13.16.22.3 GR2 c: a file whose description entry has a FORMAT clause and no record description entry formats, for a READ, the data description entry of the INTO identifier and, for a WRITE or
REWRITE, that of the FROM identifier or the implicit entry of its literal. The compiler refused such a file (COBOL7344, "no record description entry"). Re-probe before the change: that refusal; after, the new golden
`format_record_less_operand_entry_2002` runs at `--std 2002` and prints the four derived lines (subordinate group, elementary binary item, alphanumeric literal and national literal, each read back through its own entry).

**Mechanism.** `SequentialIoBinder.NameFormatEntry` records each statement operand's item on `FileModel.StatementFormatEntries` (one entry per distinct item) and refuses an operand with no plan (COBOL7344); the
statement carries its index (`BoundRead.FormatEntry`, `BoundWrite.FormatEntry`, `BoundRewrite.FormatEntry`). The registration is `RecordFormat.ByStatementOperand` over one `RecordPlan` per entry, with no selector.
`RecordPlans.Of` measures an entry's offsets from its own first byte (`RecordOffsets.OffsetInEntry`, `RecordPlans.Within`), so an item beneath a record, a table element and an elementary item are entries; the
OCCURS DEPENDING ON guards are relative the same way. Each READ, WRITE and REWRITE names its entry just before it executes (`CobolFile.NameOperandEntry`) by the KEY of its plan (`FileRegistrationEmitter.OperandEntryKey`, a digest of what the plan translates), not by its place in the program's list, and the governed statement clears it when it ends. The branch review found why the place could not be the name: an EXTERNAL file's connector is one for the run unit (§2023:13.18.22.4 GR4a) and each describing program registered its own list over it, so a statement of one program formatted with another's plan, or read past its list into an `IndexOutOfRangeException`. `FileRegistry.RegisterRecordFormat` now adds each program's operand plans to the ones the connector holds (`RecordFormat.AdoptOperandPlans`). `runtime-member-names.txt` carries `CobolFile.NameOperandEntry` and the new `ByStatementOperand` signature.

**Still refused by name (COBOL7344), recorded in docs/conformance/5/A.4.8.md:** a reference-modified operand, and a SORT or MERGE transfer of such a file (the transfer reads and writes no operand).

**Goldens.** Accepted: `format_record_less_operand_entry_2002` (2002 rules), `format_record_less_external_operand_entry_2002` (two programs over one EXTERNAL connector), `format_record_less_read_at_end_2002` (AT END with and without the phrase and a USE procedure, then status 46), `format_record_less_status_44_and_30` (WiseOwl: the record length after formatting, §2002:14.8.47.3 GR14, and a record that is no value of the INTO entry) and `format_record_less_operand_entry` (2014 and 2023). Refused: `format_record_less_reference_modified_operand`, `format_record_less_sort_transfer`
(2002, 2014, 2023). The retired `format_file_without_record_description_unsupported` witnessed the old refusal. Unit: `RecordFormatTests.ByStatementOperand_...`. Rows: `2002-GR-13.16.22.3-2` and `GR-13.18.24.4-2`
re-verdicted CONFORMS; PB5578 lands.

