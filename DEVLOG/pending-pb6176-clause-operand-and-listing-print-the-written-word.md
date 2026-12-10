## PB6176: a data-division clause operand, a procedure-name and the listing print the word as written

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
