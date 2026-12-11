## Entry 4644 — 2026-12-10 18:14 PST — PB6895: DISPLAY of an occurs-depending group, a variable-length group and the report counters as emit-tree nodes; PB6969 slice 1: a skeleton's source, resolutions and compile state become one CarriedDefinition; PB6874 and PB6886: a SET numeric receiver, an unsigned 16-byte SET amount and the unsigned 16-byte MOVE as emit-tree nodes; PB6176: a data-division clause operand, a procedure-name and the listing print the word as written

### PB6895: DISPLAY of an occurs-depending group, a variable-length group and the report counters as emit-tree nodes

kb/Work PB6895 (the DISPLAY operands PB6892 left on the text path), wave 20262448 B. A behaviour-neutral conversion of the lowering; the note stays open for the shapes whose
renderer is still text.

**Re-probe** (main 170bd5413b, scratch `w20262448b/probes`): `DISPLAY G` of an occurs-depending group printed `G.AsImage().Substring(0, CobolTable.OdoExtentChars(...))` as text,
a variable-length group `G2.CurrentImage()`, a group holding a DYNAMIC LENGTH member and an OCCURS DEPENDING table `VO.CurrentImage(CobolTable.OdoExtent(...))`, and
`DISPLAY PAGE-COUNTER` `CobolNum.FormatUnsignedDisplay(__RPT_0.PageCounter, 10)`. Run output `G=[ABCDE]`, `G=[ABC]`, `G2=[XYZQQ]`, `VO=[KLXY]`, `VO=[KLX]`, `TE=[ABZ]`,
`PC=0000000001 LC=0000000002`: what §2023:13.18.38.4 GR8, DOC-A.1-57 and §2023:8.4.3.15.4 GR1 give; unchanged after the change.

**Mechanism 1, a group's sending image.** `PlaceTree.SendingGroupImage` is the tree twin of `PlaceRenderer.SendingGroupImage`: an occurs-depending group's inner image cut to
`CobolTable.OdoExtentChars` over the wrapper's own geometry. `PlaceTree.CurrentImage` is `VarGroupCurrentImage`'s struct arm: the record struct's generated `CurrentImage`,
named by `RecordStructMembers.CurrentImage` (the declaration and the nested calls in `GroupImageCodec` now spell `CurrentImageName`), with the table's current count. The
choice between the struct, a cell window and the Tier-C loud stays one decision: `PlaceRenderer.VarGroupTransferStruct` exposes `ComposeVarGroup`'s struct arm, and
`IsVarGroupOperand` is the one test `VarGroupOperandImage`, `DisplayNodes.Group` and `GroupMove.FieldImage` ask. Sibling: the group MOVE's sender (`GroupMove.FieldImage`,
`StorageImage.Of`'s group arm) read `GroupImage` and refused the decorator; it reads the same two members now, so `MOVE OG TO X` is a Move node.

**Mechanism 2, LINE-COUNTER and PAGE-COUNTER.** `PlaceTree.ReportEngine` reads the program class's engine field and `DisplayNodes.CounterRegister` (LINAGE-COUNTER's arm,
generalized) shows the getter's value at the register's ten digits. `RuntimeApi.ReportEngineField` is now the one spelling of `__RPT_n`; the seventeen lines of
`ReportWriterEmitter` that spelled it read `RuntimeApi.ReportEngine`. A GLOBAL report's counter read from a contained program keeps the text.

**Tests.** `DisplayNodesTests` (eleven DISPLAY nodes; the report counters' node), `GroupMoveTests` (twenty MOVE nodes); `VariableLengthBoundaryDriftTests` reads the capability
gate in `IsVarGroupOperand`; `ThrowArmRatchetDriftTests` pins PlaceTree at 11 (CurrentImage over the open Place). Targeted run: `Passed! - Failed: 0, Passed: 771`.
Oracle: `=== ARCH-ORACLE: CONVERSION — 91 of 24530 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline
170bd5413b66, new 46ac2e1cee80) ===`. No inventory row moves (`closes_rows: []`, the note's reason); no golden, since no behaviour changed.

**Self-review.** Architecture: the tree reads the text's composition decision rather than a copy; no C# text in a node. Duplication: the engine-field name and the
`CurrentImage` name each have one spelling now. Performance: no new allocation on a run-time path; the lowering allocates one argument array per variable-length DISPLAY.

### PB6969 slice 1: a skeleton's source, resolutions and compile state become one CarriedDefinition

**Mechanism.** The copy-of-an-imported-class design (docs/OO_DESIGN.md, "A copy of an imported class", reviewed with amendments R1 to R4)
builds in three slices. Slice 1 is the behaviour-neutral extract: the triple a parameterized definition publishes so that another
compilation can bind it again (its post-text-manipulation source, its own REPOSITORY's class and interface resolutions, and its
`CompileState`) is now one record, `CarriedDefinition`, which `SkeletonRecord` holds as `Definition` beside its formals. Slice 2 gives
`ClassRecord` the same record under `--repository-definitions on`.

**Re-probe.** On main 64e587677a built 0/0, `ExternalRepositoryClassImportTests` passes whole, its two-lineage case still refused COBOL8989
(row 2002-GR-11.2.3-2 PARTIAL, unchanged by this slice).

**Fix shape.** The record's one writer (`RepositoryAttributes.SkeletonAttribute`), one reader (`RepositoryReader.Skeleton`), the expansion
key (`ExpansionKey.Of`), the producer (`SkeletonSource.ToRecord`) and the importer's re-parse (`OoExpansion.ImportedSkeleton`) read the
nested record. The `[CobolSkeleton]` attribute, the schema and every expansion key are unchanged: the key's parts digest the same values, and
no resolution or actual surfaces a skeleton record (each names a class or interface symbol). `BackendContract` names
`Model.CarriedDefinition.Source` in place of `Model.SkeletonRecord.Source`.

**R4 (a).** `CompileStateDriftTests` now states its reasons for every definition a module may carry. The `CopyNames` reason held a
skeleton's 2023 edition; it now holds a class definition's (2002 on), asserted by `ACarriedDefinitionsEdition_HasNoCopyNameWords`.
`AClassDefinitionsOwnEnvironmentDivision_TravelsInItsCarriedText` re-parses a non-parameterized class with its own SPECIAL-NAMES
(DECIMAL-POINT IS COMMA, a CURRENCY SIGN with a PICTURE SYMBOL) and REPOSITORY from its carried text to the tree its group read.
`GroupParseAgreementDriftTests.Shape` is shared with it (internal, one copy).

**Found.** A directive written inside a definition is not carried (the state is taken at the first line and the carried text holds no
directive line); filed as slice 2's first question in kb/Work/PB6969/2026-12-10-slice1-carried-definition.md.

**Rows.** None closed or re-verdicted: PB6969 stays open for slices 2 and 3.

### PB6874 and PB6886: a SET numeric receiver, an unsigned 16-byte SET amount and the unsigned 16-byte MOVE as emit-tree nodes

Wave 20262450 B took the next bounded shapes of the SET and numeric-MOVE conversions (kb/Work PB6874, PB6886); both notes stay open for their other shapes.

**Re-probe.** On main 64e587677a, `SET N TO IX` into a numeric item (§2023:14.9.39.4 GR2c) was `SetEmitter`'s text through `ArithmeticEmitter.StoreArith`;
every SET amount that was an unsigned 16-byte binary item (`PIC 9(25) COMP-5`) was text (`(Int128)(CobolNum.Widen(U))` into the landing, the `UInt128` overload of
`SetSize`); and every MOVE with an unsigned 16-byte receiver or sender was `MoveEmitter.ConvertSource`'s text (`unchecked((UInt128)(CobolNum.Store(…)))`,
`CobolNum.StoreU`, `CobolNum.RescaleStoreCapU` before an edit, `(double)(U)` or `CobolNum.Widen` into a float). Probes `shapes.cob`, `shapes2.cob`, `uamt.cob`.

**Fix shape.**
- `NumericMove.NativeCarrier` admits the `UInt128` carrier; `NumericMove.Stored` (now internal) stores a `UInt128` sender through `StoreU` and narrows into a `UInt128`
  receiver through `Int128.op_Explicit(Int128) : UInt128`. The note's premise that the tree needed an unchecked-conversion node was wrong: the compilation checks no
  overflow, so the text's `unchecked((UInt128)(…))` calls that same operator, and the oracle shows the IL unchanged.
- `NumericMove.Edited` lands a `UInt128` at the receiver's scale through `RescaleStoreCapU`; `FloatOf` converts a scale-0 one through `UInt128.op_Explicit(UInt128) :
  double` (a new `Tree/base-library.members.txt` line) and every other through `CobolNum.Widen`.
- `SetNodes.TryIndexes` stores a Format 1 numeric receiver through `NumericMove.Stored`, the MOVE's one store, so GR2c's store has no second copy.
  `SetNodes.NumericItem` keeps an unsigned 16-byte amount's `UInt128`, which `SetNodes.Exact` funnels through `CobolNum.Widen` for the landing and the pointer, and
  `TrySize` passes to the `UInt128` overload. `NumValue.IsUnsignedWide` is the one test of the lane.
- `docs/rearchitecture/DESIGN-emit-tree.md` (the SET and numeric MOVE paragraphs) and the `SetNodes` summary now state the converted shapes; the summary's stale "SIZE
  (Format 16) not built" and "a numeric data item amount refused" are corrected.

**Sibling sweep.** `grep -n "IsUnsignedWideBinary\|UInt128" src/WiseOwl.Cobol.Lowering/Verbs/*Nodes.cs src/WiseOwl.Cobol.Lowering/Verbs/NumericMove.cs` found the
other refusal of the same lane, `SetNodes.NumericItem`'s amount (SET index, pointer, capacity, SIZE), fixed here; `DisplayNodes` already reads the lane.

**Proof.** `compare_oracle.py --conversion --families Move,Set,PointersAndAllocation --base 64e587677a`: `=== ARCH-ORACLE: CONVERSION — 96 of 24530 cases moved their
tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 64e587677ad1, new 303200e2b7c3) ===`. Targeted unit tests
(`NumericMoveTests`, `SetNodesTests`, `RuntimeRefsDriftTests`, `SetIndexAmountLandingDriftTests`, `EmitTreeLoweringTests`, the CIL differential and IL-verify tests and
the emit-tree drift tests): `Passed! - Failed: 0, Passed: 141`. No conformance row moves (a behaviour-neutral conversion).

### PB6176: a data-division clause operand, a procedure-name and the listing print the word as written

At `--std 2002` (and 2014 for the one word its tables differ on) the lexer writes a character the edition does not fold but 2023 does
(U+10A0, §2002:8.1.2.1 GR4c) as a private-use stand-in, so the one comparer answers for the edition. The earlier landing made the
procedure-division COBOL1639 and `DataBinder.Spelled` print the written token. This one finishes the arms it named and the sibling it
found.

**Re-probe (before).** `FD F LINAGE IS ZႠB LINES` with no `ZႠB` declared printed `'Z<U+E1D4>B'` in COBOL1639; `01 AႠB` listed as
`A<U+E1D4>B` in the data map and the cross-reference; `PERFORM NOPARႠ`, `GO TO`, `OCCURS DEPENDING ON NႠ`, `RENAMES QႠ`, SAME AS and SET
printed the stand-in as well.

**Fix.** One reader, `CobolWordRule.WrittenSpelling(node-or-token, word)`: the input text from the word's own token when the word holds a
character at or above U+0080, else the word itself (no read, no allocation for the basic words almost every program is). It is asked where a
binder keeps or quotes a word:

- `WrittenDataName` gains `NameAsWritten` and `QualifiersAsWritten`; `Written` quotes them. `DataBinder.KeyReference` and the SAME AS capture set
  them. `ResolveClauseOperand`, `OdoResolvePass`, `ResolveRedefinesPass` (RENAMES) and `StatementValidation.RejectSetConditionName` print the
  written word, and `DeclarationFact.DeclaredAs` is passed it (the review of the earlier landing found `NameResolution.ReportUnidentified`'s
  non-data arm passing the comparison key; same fix).
- `ProcedureNameShape.AsWritten` and `DebugDeclarativeResolver.DebugOperandAsWritten` read the words written (PERFORM, GO TO, ALTER, USE FOR
  DEBUGGING).
- `NameEntry` gains `Written`; `EntryStore.Enter` takes it from each declaration's token (`DataItem.WrittenName`, `Condition88.WrittenName`,
  `IndexDeclaration.WrittenName` with `DataItem.IndexNamesWritten`, `FileModel.WrittenName`, `ReportModel.WrittenName`,
  `CommunicationDescription.WrittenName`, a paragraph's and a section's header token, a constant's name token). `SymbolTableWriter.Snapshot` puts it
  in `SymbolEntry.Name` and keeps `SymbolEntry.Fold` the fold of the comparison spelling, so the cross-reference order is unchanged. Clones
  (`TypeExpansion.CloneItem`, `CloneNode`, `CloneRenamesOnto`, `Condition88.CopyOnto`, `CompilerTemps`) carry the written name with `CobolName`.

**Design.** `docs/rearchitecture/DESIGN-frontend-grammar.md` (the stand-in paragraph) names the reader and the carriers.

**Goldens and tests.** `UndefinedNameWrittenTextTests`: `ClauseOperandDiagnostics_PrintTheWordAsWritten` (2002, 2014, 2023: LINAGE, ODO,
RENAMES operands and PERFORM) and `ListingDataMapAndCrossReference_PrintTheWordsAsWritten` (2002, 2014: data, record, condition, index, file and
paragraph names). Conformance case `wiseowl/cases/8.4.1@2002-Uniqueness-of-reference/pb6176-undefined-name-printed-as-written`, refused at
2002, 2014 and 2023 with `gives the name 'ZႠB'`. The two census pins that list every `DataItem` member took the new members
(`RepositoryRecordConverseDriftTests.NotRecorded`, `CilAdmissionCensusPins`).

**Still open (PB6176 stays open, its note lists them).** A data item's own name inside a message about that item (about 540 `CobolName`
interpolations), a REDEFINES target, the FILES `CONNECTOR` and `.NET` lines, a PROGRAM-ID entry.

**Verdicts.** `dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter "FullyQualifiedName~UndefinedNameWrittenText"`: Passed 8, Failed 0. The Unit drift,
listing, symbol-table and written-name classes (32,359 tests): the two census pins above were the only reds, fixed. Conformance
`DisplayName~pb6176-undefined-name`: Passed 3 (2002, 2014, 2023). RepoDrift `BackendContractDriftTests` and `ArchitectureEdgesDriftTests`: Passed 21
(the new members are classified CobolWord in `BackendContract`; `CobolWordRule` reads the input interval itself and takes no edge to `Parsing`).
`generate.py --check` GREEN; `semgrep/verify.py` PASS (no count grew).

