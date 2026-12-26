// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// Data division rules: sections, file descriptions, data description entries,
// and the INITIALIZE statement.
// Imported by CobolParserCore.g4 — no options block.

parser grammar CobolData;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// DATA DIVISION
// ==========================================

dataDivision
    : DATA DIVISION DOT
      fileSection?
      workingStorageSection?
      localStorageSection?
      linkageSection?
      communicationSection?   // ISO/IEC 1989:2002 13.1, Annex A.1.1 (CobolCommunication.g4; kb/Work PB4677)
      reportSection?
      screenSection?
    ;

// ==========================================
// FILE SECTION
// ==========================================

fileSection
    : FILE SECTION DOT (fileDescriptionEntry | sortMergeDescriptionEntry)*
    ;

fileDescriptionEntry
    : FD refFileName1=fileName fileDescriptionClauses? DOT dataDescriptionEntry*
    ;

// SD entry — per §2023:13.4.6.3, only RECORD clause is permitted (not BLOCK, CODE-SET, etc.)
sortMergeDescriptionEntry
    : SD refFileName1=fileName sortMergeDescriptionClauses? DOT dataDescriptionEntry*
    ;

sortMergeDescriptionClauses
    : sortMergeDescriptionClause+
    ;

// ⛔ THE §2023:13.4.6.2 GENERAL FORMAT IS CLOSED (kb/Work PB829; RENDERED from the printed page — PDF p376 / folio
// 346): `SD file-name-1 [ record-clause ] .` and nothing else. DATA RECORDS is the COBOL-85 §2023:13.4.6.2 clause
// removed at COBOL-2002 (superset-parsed here, removal-gated post-bind like every other removed construct).
// The last alternative is the error production, NOT a vendor hook — see CobolExpressions.g4#unrecognizedDataClause
// (the form a level-number may follow).
sortMergeDescriptionClause
    : recordClause
    | dataRecordsClause
    | unrecognizedDataClause   // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1970)
    ;

fileDescriptionClauses
    : fileDescriptionClause+
    ;

// ⛔ THE §2023:13.4.5.2 GENERAL FORMATS ARE CLOSED (kb/Work PB829; RENDERED from the printed pages — PDF p372-373 /
// folios 342-343). The union of Format 1 (sequential), Format 2 (relative-or-indexed) and Format 3 (report) is
// IS EXTERNAL [AS literal-1] · IS GLOBAL · FORMAT {BIT|CHARACTER|NUMERIC} DATA · BLOCK CONTAINS · record-clause ·
// linage-clause · CODE-SET · REPORT(S), plus the COBOL-85 clauses removed at COBOL-2002 (LABEL RECORDS, DATA
// RECORDS, VALUE OF) which are superset-parsed and removal-gated post-bind. The last alternative is the error
// production, NOT a vendor hook — see CobolExpressions.g4#unrecognizedDataClause (the form a level-number may
// follow).
// ⚠ The five alternatives after recordClause are the FILE CONTROL ENTRY's clauses (§2023:12.4.5.1), which no FD format contains.
// They are SUPERSET-PARSED here so the binder can refuse them BY NAME ("a clause of the file control entry —
// write it in the SELECT entry", COBOL2604) instead of a token error; and which of the three formats an entry
// is — and so which of the other clauses it admits — is decided in ONE place, Binding/FileDescriptionFormats.cs
// (kb/Work PB1238), whose table FileDescriptionFormatDriftTests holds total over this rule's alternatives.
// ⚠ recordClause STANDS BEFORE recordKeyClause: `RECORD K1` satisfies both (CONTAINS, CHARACTERS and KEY are optional words, and an
// integer constant-name may stand for integer-1, §2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2), and the clause of a file
// description entry is the RECORD clause. `RECORD KEY K` and `RECORD IS K` are the file control entry's clause alone (kb/Work PB8211).
fileDescriptionClause
    : recordClause
    | organizationClause
    | accessModeClause
    | recordKeyClause
    | alternateKeyClause
    | fileStatusClause
    | blockContainsClause
    | codeSetClause
    | formatClause
    | labelRecordsClause
    | dataRecordsClause
    | valueOfClause
    | externalClause   // §2023:13.4.5.2 prints `[ IS EXTERNAL [ AS literal-1 ] ]` and `[ IS GLOBAL ]` as two brackets:
    | globalClause     // the ONE clause rules each, shared with the data description entry (kb/Work PB2724)
    | linageClause
    | reportClause
    | unrecognizedDataClause   // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1970)
    ;

// FORMAT clause (§2023:13.18.24.2, printed general format p403 — RENDERED, not read off the OCR; ISO/IEC 1989:2002 §13.16.22).
//
// Annex A.4.8 item 1), CLAIMED (kb/Work PB5578): the clause is bound (FileSectionBinder.BindFormatClause), its syntax rules are
// ResolveRecordFormatPass's (COBOL7342) and its introduction gate is VersionConformancePass.VisitFormatClause (COBOL0900 at COBOL-85).
//
// SHAPE: `FORMAT { | BIT | CHARACTER | NUMERIC | } DATA`. The three alternatives are enclosed in CHOICE
// INDICATORS (the `|` bars just inside the braces), so §2023:5.2.6.4 makes them ONE OR MORE, each at most once,
// IN ANY ORDER — `FORMAT BIT CHARACTER DATA` is legal source, not a syntax error. `DATA` is NOT underlined
// in the printed format: an optional word. The "each at most once" half is a §2023:5.2.6.4 syntax rule an EBNF
// `+` cannot express; ChoiceIndicators.AtMostOnce reads it at bind (BindFormatClause).
formatClause
    : FORMAT (BIT | CHARACTER | NUMERIC)+ DATA?
    ;

// REPORT(S) clause (§2023:13.18.46): names the report(s) produced on this file by the Report Writer.
reportClause
    : (REPORT IS? | REPORTS ARE?) refReportName1=reportName+
    ;

// BLOCK CONTAINS clause (§2023:13.18.10)
blockContainsClause
    : BLOCK CONTAINS? refIntegerOperand1=integerOperand (TO refIntegerOperand2=integerOperand)? (CHARACTERS | RECORDS)?
    ;

// RECORD clause (§2023:13.18.43) — fixed-length, variable-length, or VARYING forms.
// ⛔ THE BYTES/CHARACTERS BRACE GROUP IS A PAIR, NOT ONE WORD: §2023:13.18.43.3 SR2 — "The words BYTES and CHARACTERS
// are synonymous and may be used interchangeably" — and all three printed general formats carry the same brace
// group. Only CHARACTERS was admitted until kb/Work PB721, so `RECORD CONTAINS 20 BYTES` drew COBOL1970
// ("not a clause of the file description entry") at COBOL-2023, where it is legal source: refused.
// ⚠ THE SPELLING IS A 2023 ADDITION and the EDITION gate is NOT here: Annex E.3.3 item 13 adds BYTES to
// the §2023:8.10 context-sensitive list at 2023, so `VersionConformancePass.VisitRecordClause` refuses it below
// that edition (COBOL0900, `record-clause-bytes-2023`). The word is admitted by the grammar at every
// edition on purpose — a left-edge predicate cannot steer a mid-alternative token, and a parse-arm gate
// names the edition instead of throwing a token error. BYTES is also in cobolWord (§2023:8.10: a
// context-sensitive word outside its format "is treated as a user-defined word"), so `01 BYTES PIC X.`
// stays legal COBOL-85 — the gate is on the CLAUSE, never on the word.
// The FROM and TO phrases of format 2 are optional and FROM is an optional word, so `RECORD VARYING BYTES` reads BYTES as
// the phrase and not as integer-2's constant-name where the word belongs to the clause (recordSizeWordAhead).
recordClause
    : RECORD CONTAINS? refIntegerOperand1=integerOperand (TO refIntegerOperand2=integerOperand)? (CHARACTERS | BYTES)?
    | RECORD IS? VARYING IN? SIZE? ({!Lookahead.recordSizeWordAhead()}? FROM? refIntegerOperand3=integerOperand)? (TO refIntegerOperand4=integerOperand)? (CHARACTERS | BYTES)? (DEPENDING ON? refDataReference1=dataReference)?
    ;

// CODE-SET clause (§2023:13.18.13.2 — the 2002 two-class format; kb/Work PB110): IS alphabet-name-1
// [alphabet-name-2], or the FOR ALPHANUMERIC / FOR NATIONAL phrases — one or both, any order (the inner brace
// carries choice indicators, §2023:5.2.6.4; the binder enforces each class at most once). The '85 one-name form is
// the first alternative's degenerate case.
codeSetClause
    : CODE_SET IS? refCobolWord1=cobolWord refCobolWord2=cobolWord?
    | CODE_SET codeSetForPhrase+
    ;

// ⛔ FOR IS AN OPTIONAL WORD (kb/Work PB695 family 2). §2023:8.3.2.4.3: "uppercase words that are not underlined are
// called optional words and may be specified at the user's option with no effect on the semantics of the format".
// Measured off the printed §2023:13.18.13.2 figure (PDF p414 / folio 384): the only underlined words in the whole
// format are CODE-SET, ALPHANUMERIC and NATIONAL — FOR and IS are plain, so `CODE-SET ALPHANUMERIC IS AL-1` is
// conforming source this rule used to reject. The class word stays REQUIRED, so the rule can never match empty
// and stays LL-disjoint from codeSetClause's first alternative (`CODE_SET IS? cobolWord …`): ALPHANUMERIC and
// NATIONAL are not in cobolWord, so no `?`-relaxation can make the two alternatives compete.
// ⚠ The COBOL-2002 gate keys on the SUBRULE (VersionConformancePass.VisitCodeSetClause reads
// `ctx.codeSetForPhrase().Length`), never on `ctx.FOR()` — relaxing the word cannot switch the gate off.
codeSetForPhrase
    : FOR? (ALPHANUMERIC | NATIONAL) IS? refCobolWord1=cobolWord
    ;

// LABEL RECORDS clause — §1985:VII.3.6.2, verbatim: LABEL {RECORD IS | RECORDS ARE} {STANDARD | OMITTED}. An obsolete
// COBOL-85 element, deleted from COBOL-2002 (VersionConformancePass.VisitLabelRecordsClause, COBOL0902). The braces
// require one of the two words (§1985:IV.2.1.4), so any other word is not the clause (kb/Work PB5070: IGNORED was
// eaten by a `cobolWord+` arm). Labels are not processed, so the clause changes no I-O (no label support is claimed).
labelRecordsClause
    : LABEL (RECORD IS? | RECORDS ARE?) (STANDARD | OMITTED)
    ;

// DATA RECORDS clause — §1985:VII.3.5.2: DATA {RECORD IS | RECORDS ARE} {data-name-1} …, documentation only (GR1, GR2);
// an obsolete COBOL-85 element, deleted from COBOL-2002 (COBOL0873). §1985:VII.3.5.3 SR1, each data-name-1 the name of
// an 01 record description of the entry, is ObsoleteFdClauseBinder.ScreenDataRecords (COBOL6849, kb/Work PB5070).
dataRecordsClause
    : DATA (RECORD IS? | RECORDS ARE?) refCobolWord1=cobolWord+
    ;

// VALUE OF clause — §1985:VII.3.9.2: VALUE OF {implementor-name-1 IS {data-name-1 | literal-1}} …, an obsolete COBOL-85
// element deleted from COBOL-2002 (COBOL0902). IS is not underlined, so it is optional; implementor-name-1 stands before
// EVERY operand (the braces, §1985:IV.2.1.4), so `VALUE OF "F1DATA"` is not the clause (kb/Work PB5070: a word-eater
// `(cobolWord | literal | IS)+` took it). Labels are not processed, so implementor-name-1 names a label field this
// implementation does not check (any word is admitted: docs/CONFORMANCE.md 3.7); data-name-1's syntax rules
// (§1985:VII.3.9.3 SR1, SR2) are ObsoleteFdClauseBinder.CaptureValueOf and ResolveValueOfDataNames (COBOL6849).
valueOfClause
    : VALUE OF nnValueOfEntry1=valueOfEntry+
    ;

valueOfEntry
    : nnCobolWord1=cobolWord IS? (literal | refDataReference1=dataReference)
    ;

// LINAGE clause (ISO §2023:13.18.34) — page-based printing for sequential files
linageClause
    : LINAGE IS? (refDataReference1=dataReference | integerLiteral) LINES?
      linageFootingPhrase?
      linageLinesAtTopPhrase?
      linageLinesAtBottomPhrase?
    ;

linageFootingPhrase
    : WITH? FOOTING AT? (refDataReference1=dataReference | integerLiteral)
    ;

linageLinesAtTopPhrase
    : LINES? AT? TOP (refDataReference1=dataReference | integerLiteral)
    ;

linageLinesAtBottomPhrase
    : LINES? AT? BOTTOM (refDataReference1=dataReference | integerLiteral)
    ;

// ==========================================
// OTHER DATA SECTIONS
// ==========================================

workingStorageSection
    : WORKING_STORAGE SECTION DOT dataDescriptionEntry*
    ;

localStorageSection
    : LOCAL_STORAGE SECTION DOT dataDescriptionEntry*
    ;

// ISO §2023:13.7.2: `LINKAGE SECTION. [ { 77-level-description-entry | constant-entry | record-description-entry |
// type-declaration-entry } ... ]` — the same four entry kinds as §2023:13.5.2's working-storage section, all of which
// ride dataDescriptionEntry. ⛔ There is NO fifth kind (kb/Work PB1252): the `linkageProcedureParameter` alternative
// that stood here (`level dataName? USING [BY] {REFERENCE|VALUE|CONTENT} data-ref clauses.`) is defined by no ISO
// edition and no dialect this compiler declares, and every binder filtered it out, so `01 L-X USING BY VALUE W-A
// PIC 9(4).` compiled clean and the entry silently vanished. A USING phrase on a linkage entry is now a syntax
// error at every edition; a formal parameter and its passing mode are written in the procedure division header's
// using-phrase (§2023:14.2.1).
linkageSection
    : LINKAGE SECTION DOT dataDescriptionEntry*
    ;

// ==========================================
// DATA DESCRIPTION ENTRIES
// ==========================================

// ⛔ THE ENTRY-NAME IS REFUSED A WORD §2023:8.9 RESERVES WHEN THE ENTRY PARSES WITHOUT IT (kb/Work PB845, PB2501). A
// reservation-gated word reaches dataName through reservedGatedWord, so `05 NATIONAL PIC N(3).` parsed BOTH ways and
// ANTLR took the name (the optional block's first alternative) — a COBOL0901 on a conforming unnamed USAGE NATIONAL
// item (§2023:13.16.3 SR4: no entry-name clause is the filler format; §2023:13.18.60.2: `[ USAGE IS ]` is optional).
// entryNameHere() refuses the name reading only where the targeted edition reserves the word AND the clause reading
// parses, so `05 DEFAULT PIC X.` still names DEFAULT and draws the funnel's 0901, and a word an edition leaves free
// (NATIONAL at COBOL-85) is still a name. The report group description entry asks the same predicate of its own clause
// list (CobolReportWriter.g4 reportGroupEntry, kb/Work PB4889).
dataDescriptionEntry
    : levelNumber ({Readings.entryNameHere(RULE_dataDescriptionBody)}? defDataName1=dataName)? dataDescriptionBody DOT
    ;

levelNumber
    : INTEGERLIT
    ;

dataName
    // The trailing action records the declared name for keywordContinuesHere() (kb/Work PB805/PB655): a word
    // §2023:8.9 leaves free at this edition that the program DECLARES is a user word in every operand list; one it
    // does not declare keeps its keyword reading. Actions never run during prediction.
    : ( nameCobolWord1=cobolWord
    | nnFiller1=FILLER
    // kb/Work PB137/PB655: a reservation-gated word is never a cobolWord (so operand lists cannot absorb the
    // bare facility verbs), but a DECLARATION naming one must still PARSE — where §2023:8.9 reserves it so the
    // funnel's targeted COBOL0901 can NAME the word instead of a generic parse error (the user-word-commit
    // pin), and where §2023:8.9 frees it because this match is what the token-level gate retypes the word for. ⛔ THIS WAS A HAND-WRITTEN LIST OF TWO WORDS (COMMIT/ROLLBACK) and it silently
    // rotted: CRT and CURSOR became reservation-gated with kb/Work PB301 and were never added here, so
    // `01 CRT PIC X.` at --std 2002 answered COBOL0001 "no viable alternative" instead of naming §2023:8.9.
    // `reservedGatedWord` is GENERATED from the SAME cobol-words.json `reservationGated` flag that generates
    // the cobolWord gates (kb/Work PB300, CLAUDE.md rule 5), so the two halves cannot drift apart and the next
    // gated word is automatic; CobolWordsDriftTests pins both directions.
    // ⛔ noHeaderWrittenHere (kb/Work PB4706): the gated word before SECTION or DIVISION writes a header, and no format
    // follows a data-name with either, so `01` with its period forgotten, then `LOCAL-STORAGE SECTION.`, stops at the
    // word as the missing period rather than naming an entry after it.
    // ⛔ NO PROCEDURE ALTERNATIVE (kb/Work PB4706): §2023:8.9 reserves PROCEDURE at every edition, so §2023:8.3.2.1 SR1 keeps it out of
    // this slot. NC205A names no item PROCEDURE: its `77 PROCEDURE` continues on the next line as `DIVISION`, one word.
    | {Lookahead.noHeaderWrittenHere()}? nameReservedGatedWord1=reservedGatedWord
      ) { Declared.declareName(TokenStream.LT(-1)); }
    ;

dataDescriptionBody
    : constantEntryBody
    | dataDescriptionClauses
    | renamesClause
    ;

// Constant entry (ISO §2023:13.10, COBOL-2002): {1|01} constant-name CONSTANT [IS GLOBAL]
// {AS {arithmetic-expression-1 | BYTE-LENGTH OF data-name-1 | literal-1 | LENGTH OF data-name-2}
//  | FROM compilation-variable-name-1}.
// SUPERSET PARSE at every edition — the COBOL-2002 introduction gate is the VersionConformancePass parse arm
// (VisitConstantEntryBody → constant-entry-2002 → COBOL0900 below 2002). LL-disjoint from the clause list
// (no dataDescriptionClause begins with CONSTANT except constantRecordClause, whose SECOND token RECORD
// separates it) and from renamesClause (RENAMES). The binder (ConstantEntryBinder.cs) folds the entry into
// the compile-time constant table — a constant occupies NO storage (§2023:13.10.4 GR1/GR3: references substitute
// the literal).
// ⛔ IS, AS and OF are OPTIONAL words (kb/Work PB1225): the printed §2023:13.10.2 format (PDF p.355, rendered) underlines
// 1/01, CONSTANT, GLOBAL, BYTE-LENGTH, LENGTH and FROM and nothing else, so `01 K CONSTANT 8.`,
// `01 K CONSTANT "AB".` and `01 K CONSTANT LENGTH W.` are the same entries as their AS / OF spellings (§2023:5.2.3:
// optional words are "shown in uppercase and not underlined in general formats" and "may be written to add clarity"). No alternative of constantValue begins with a word the clause list or FROM can
// begin with (FROM and RECORD are reserved), so the bare operand stays LL-disjoint from `CONSTANT RECORD`.
constantEntryBody
    : CONSTANT globalClause? (AS? constantValue | FROM nnCobolWord1=cobolWord)
    ;

// The constant entry as a REPORT SECTION entry (kb/Work PB1226): §2023:13.8.2's brace group
// `{ constant-entry | report-group-description-entry } …` lets a constant entry stand between the report
// description entry's report groups, and §2023:13.10.2 gives it the same format wherever it stands. It is the
// dataDescriptionEntry arm's constantEntryBody under its own entry rule because the report section's entry
// list is a choice between two entry KINDS, not a data description entry (§2023:13.16) with a report group body.
// ONE body rule (constantEntryBody), ONE binder (ConstantEntryBinder.BindConstantEntry), ONE version gate
// (VersionConformancePass.VisitConstantEntryBody): the report section adds a host, never a second constant form.
constantEntry
    : levelNumber defDataName1=dataName? constantEntryBody DOT
    ;

// The AS operand (§2023:13.10.2). LENGTH OF and BYTE-LENGTH OF are listed FIRST so they win over arithmeticExpression's
// qualified-dataReference reading of the same tokens (`LENGTH OF X` — LENGTH is a cobolWord; `BYTE-LENGTH OF X` —
// BYTE-LENGTH is a §2023:8.9 context-sensitive word, "constant entry", with no token of its own). A single numeric literal
// rides arithmeticExpression and is re-classified as a LITERAL by the binder (§2023:13.10.3 SR1). Both length phrases
// carry their operand as a dataReference, and ConstantEntryBinder.BindConstantLength binds both (§2023:13.10.4 GR5 / GR6;
// kb/Work PB1227 — the BYTE-LENGTH form used to ride arithmeticExpression as the qualified reference
// `BYTE-LENGTH OF x`, recognized by its spelling and staged loud). OF is an optional word in both phrases (§2023:13.10.2 does
// not underline it, kb/Work PB1225): `LENGTH W` and `BYTE-LENGTH W` are no arithmetic expression, so the omission is
// unambiguous.
constantValue
    : LENGTH OF? refDataReference1=dataReference
    | constantByteLengthWord OF? refDataReference2=dataReference
    | nonNumericLiteral
    | arithmeticExpression
    ;

// The keyword of the constant entry's byte-length phrase (§2023:13.10.2), a context-sensitive word whose §2023:8.9 context is
// "constant entry", so it has no token: recognized by its spelling through the ONE word-text predicate (wordAhead, so a
// >>COBOL-WORDS synonym steers it too).
constantByteLengthWord
    : {Words.wordAhead("BYTE-LENGTH")}? IDENTIFIER
    ;

// ==========================================
// DATA DESCRIPTION CLAUSES
// ==========================================

dataDescriptionClauses
    : dataDescriptionClause*
    ;

// ⛔ THE §2023:13.16.2 FORMAT-1 CLAUSE LIST IS CLOSED (kb/Work PB487; the general format is RENDERED from the printed
// page — PDF p393/folio 363 — and carries exactly the 21 optional clause slots transcribed above at §2023:13.16.2).
// It used to END in `genericDataClause -> genericClause : IDENTIFIER (IDENTIFIER|literal)*`, a vendor-extension
// catch-all that swallowed ANY word sequence at the tail of an entry. Three harms followed from that ONE
// alternative, and all three are the same harm: a word the grammar does not know was DISCARDED rather than
// diagnosed.
//   (a) the §2023:13.18.1 ALIGNED clause — a REAL clause of this general format with no rule of its own — parsed and
//       did nothing, so `05 B2 PIC 1(4) USAGE BIT ALIGNED.` laid out at the WRONG bit offset in silence;
//   (b) the bare (USAGE IS-less) `01 M MESSAGE-TAG.` that §2023:13.18.60.2 makes legal bound with NO usage, and the
//       missing PicInfo escaped the binder into an unhandled NullReferenceException in MoveEmitter;
//   (c) every "…the only other clauses permitted are…" rule of §2023:13.16.3 (SR12/SR13/SR17/SR18) was unenforceable
//       against a word the parser never classified, however carefully its condition list was maintained.
// The replacement is `unrecognizedDataClause` (CobolExpressions.g4), the grammar's error production in the form a
// level-number may follow (kb/Work PB3390: its run never holds the unsigned integer that may open the next entry):
// it still RECOGNIZES the word run — which keeps recovery local, one diagnostic per entry instead of a cascade —
// but `Validation/ClosedFormatPass.cs` REFUSES it BY NAME (COBOL1941 for this format) at every edition and
// every strictness. There is no dialect that admits it: a vendor extension is admitted only under the dialect
// that owns it, never by a catch-all, and this compiler declares no vendor dialect. It is LAST because ANTLR
// takes the first matching alternative.
// ⚠ kb/Work PB829 generalized this: the SAME catch-all was wired into seven more closed general formats, and the
// rule is now written ONCE — one error production (in its two forms), one pass, one format table — rather than
// once per format.
dataDescriptionClause
    : pictureClause
    | usageClause
    | occursClause
    | redefinesClause
    | valueClause
    | signClause
    | syncClause
    | justifiedClause
    | blankWhenZeroClause
    | alignedClause   // ISO §2023:13.18.1 (COBOL-2002); superset parse, introduction-gated by VersionConformancePass ParseArm.VisitAlignedClause
    | constantRecordClause   // COBOL-2014 §2023:13.18.15; superset parse, introduction-gated by VersionConformancePass ParseArm.VisitConstantRecordClause
    | propertyClause   // COBOL-2002; parses at all editions (superset), introduction-gated post-bind by VersionConformancePass ParseArm.VisitPropertyClause (rearch 14g.2). (The VALUE-list PROPERTY guards below are KEPT — they are value-operand disambiguation, not an edition gate.)
    | externalClause
    | globalClause
    | typeClause
    | typedefClause
    | sameAsClause
    | basedClause
    | anyLengthClause
    | dynamicLengthClause
    | groupUsageClause   // COBOL-2002 §2023:13.18.29 (kb/Work PB79); superset parse, introduction-gated by VersionConformancePass ParseArm.VisitGroupUsageClause
    | selectWhenClause   // ISO §2023:13.18.51 / §2002:13.16.49 — Annex A.4.8 item 2), claimed (kb/Work PB5578); introduction-gated by VersionConformancePass.VisitSelectWhenClause, screened by ResolveRecordFormatPass (COBOL7343)
    | validationClause   // ISO §2023:13.16.2 validation-clauses — Annex A.4.14, the VALIDATE facility (kb/Work PB5577); superset parse, introduction-gated by VersionConformancePass ParseArm.VisitValidationClause (COBOL0900 below 2002, kb/Work PB5007); the rule and its rationale are in Grammar/Core/CobolValidation.g4
    | unrecognizedDataClause   // ⛔ LAST — the error production above; refused BY NAME by ClosedFormatPass (COBOL1941)
    ;

// ALIGNED clause (ISO §2023:13.18.1.2 — the general format is the single required word `ALIGNED`, underlined).
// §2023:13.18.1.3 SR1 confines it to "a bit group item or an elementary bit data item" and §2023:13.18.1.4 GR1 makes it
// align the subject "on the first bit of the first available byte boundary"; both live at the ONE bit-layout
// site (Binding/Model/BitLayout.cs) and the ONE entry-shape site (DataEntryBinder.BindEntry, COBOL1942). The
// COBOL-2002 introduction gate is VersionConformancePass ParseArm.VisitAlignedClause.
alignedClause
    : ALIGNED
    ;

// SELECT WHEN clause (§2023:13.18.51.2, printed general format p481 — RENDERED).
//
// Annex A.4.8 item 2), CLAIMED, the twin of formatClause above (ISO/IEC 1989:2002 §13.16.49): recorded on the entry by DataEntryBinder.BindSelectWhen
// (SR1: level 01), resolved and screened by ResolveRecordFormatPass (SR2 - SR6, COBOL7343), gated by VersionConformancePass.VisitSelectWhenClause.
//
// SHAPE: `SELECT WHEN { condition-name-1 | OTHER }`. Plain braces, NO choice indicators: exactly one of the
// two. SELECT, WHEN and OTHER are underlined (required words); condition-name-1 is a user-defined word "including
// qualification and subscripting if needed" (§2023:5.2.4), so `dataReference` reads it, as it reads every other condition-name
// reference: two record description entries may each have a level-88 of one name, told apart by the record (kb/Work PB8210).
// What the reference may carry (no reference modifier) is DataNameOperands.ScreenDataNameShape's, as for every data-name-n of a clause.
selectWhenClause
    : SELECT WHEN (OTHER | refDataReference1=dataReference)
    ;

// GROUP-USAGE clause (COBOL-2002 §2023:13.18.29): the group item is treated as an elementary item of usage bit /
// category boolean (BIT) or usage national / category national (NATIONAL) — data-model design D20. Only the
// GROUP-USAGE token is unique to this clause; BIT / NATIONAL stand alone here (no USAGE prefix), which is why
// they are dedicated tokens rather than cobolWord-admitted here.
groupUsageClause
    : GROUP_USAGE IS? (BIT | NATIONAL)
    ;

// PROPERTY clause (§2023:13.18.42): the data item is a property of the object, with generated GET and/or SET methods
propertyClause
    : PROPERTY (WITH? NO (GET | SET))? (IS? FINAL)?   // §2023:13.18.42.2 :21146-21148 (WITH optional per the IS?-style tolerance)
    ;

// EXTERNAL clause (ISO §2023:13.18.22.2, general format RENDERED from the printed page — PDF p430/folio 400):
//     IS <u>EXTERNAL</u> [ <u>AS</u> literal-1 ]
// IS is NOT underlined (an optional word, §2023:8.3.2.4.3); EXTERNAL and AS are. The data-description Format 1
// (§2023:13.16.2) and the file-description Formats 1/2/3 (§2023:13.4.5.2) print the SAME slot as
// `[ IS EXTERNAL [ AS literal-1 ] ]`, so the phrase belongs to BOTH surfaces — see
// fileDescriptionClause, which references THIS rule (kb/Work PB511, PB2724: the AS asymmetry a fused FD rule once hid).
// ⚠ `AS literal-1` is the SHARED externalizedNamePhrase, never a local `AS literal` of its own: PB303's
// landing made that rule the ONE surface and VersionConformancePass ParseArm.VisitExternalizedNamePhrase the
// ONE COBOL-2002 introduction gate (the construct catalogue externalized-name-as-2002), so a new AS site is gated by
// writing `externalizedNamePhrase?` and NOTHING else. §2023:13.18.22.3 SR3 narrows the literal at bind
// (ExternalizedName.Screen → COBOL2156) and §2023:13.18.22.4 GR5 makes it the record's externalized name.
externalClause
    : IS? EXTERNAL externalizedNamePhrase?
    ;

// BASED clause (COBOL-2002 §2023:13.18.5) — level 01/77 only; the item is a template with an implicit
// data-address pointer (initially NULL) and NO storage until SET ADDRESS OF / ALLOCATE gives it one.
basedClause
    : BASED   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitBasedClause (rearch 14g.2)
    ;

// CONSTANT RECORD clause (COBOL-2014 §2023:13.18.15) — identifies a STRUCTURED CONSTANT: the record's content is
// its normal initial content (§2023:13.18.15.4 GR1 — as though INITIALIZE … WITH FILLER ALL TO VALUE THEN TO
// DEFAULT), and neither the record nor any subordinate may be a receiving operand (SR2 → COBOL1548 at
// bind). Structural SRs (§2023:13.18.15.3 SR1 WS/LS-only; §2023:13.16.3 SR3/SR6/SR13) bind-check in DataBinder.
constantRecordClause
    : CONSTANT RECORD   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitConstantRecordClause
    ;

// ANY LENGTH clause (COBOL-2002 §2023:13.18.2) — the length of a LINKAGE item varies at runtime with the length
// of the corresponding argument (GR1). UNGATED superset parse (the basedClause pattern); the SR1–SR4 shape
// rules bind-check in DataBinder and the placement sweeps.
anyLengthClause
    : ANY LENGTH   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitAnyLengthClause
    ;

// DYNAMIC LENGTH clause (ISO §2023:8.5.1.10 / §2023:13.18.19, COBOL-2014) — a variable-length, minimum-length-zero PIC X or
// PIC N string. Format: DYNAMIC LENGTH [dynamic-length-structure-name] [LIMIT IS? integer]. UNGATED superset parse
// (the anyLengthClause pattern); the §2023:13.18.19.3 SR1 (PICTURE exactly one N or X), §2023:13.16.3 SR18 (permitted
// co-clauses), and the structure-name non-support bind-check in DataBinder (COBOL1561/1562/1563), and the
// COBOL-2014 introduction gate is VersionConformancePass ParseArm.VisitDynamicLengthClause → COBOL0900 below
// 2014. LL-disjoint from occursClause: occursClause always leads with OCCURS (its Format-4 dynamic-capacity
// alternative has DYNAMIC only as the SECOND token); here DYNAMIC is the leading token, and DYNAMIC appears
// nowhere else at the start of a dataDescriptionClause — so tokens DYNAMIC/LENGTH/LIMIT need no lexer change.
// ⛔ LENGTH IS AN OPTIONAL WORD (kb/Work PB695 family 2). Measured off the printed §2023:13.18.19.2 figure (PDF p427 /
// folio 397): `DYNAMIC LENGTH [ dynamic-length-structure-name-1 ] [ LIMIT IS integer-1 ]` carries underlines
// under DYNAMIC and LIMIT ONLY, so LENGTH and IS are optional words (§2023:8.3.2.4.3) and `DYNAMIC DLS-1 LIMIT 30` is
// conforming source. DYNAMIC stays the required anchor and heads no other data-description clause, so the
// relaxation adds no ambiguity; the COBOL-2014 gate keys on the CLAUSE context, not on the word.
dynamicLengthClause
    : DYNAMIC LENGTH? refCobolWord1=cobolWord? (LIMIT IS? refIntegerOperand1=integerOperand)?
    ;

// GLOBAL clause (§2023:13.18.27) — visible to contained programs. ⛔ THE ONE SPELLING (kb/Work PB2724): §2023:13.18.27.3 SR1's
// entries reference this rule — the constant entry (constantEntryBody), the data description entry (dataDescriptionClause),
// the screen description entry (screenClause), the file description entry (fileDescriptionClause) and the report
// description entry (reportDescriptionClause) — so a reader asks the HOST rule, never a second GLOBAL spelling
// (OoDefinitionRules.GlobalClauseSites, held equal to this rule's hosts by OoDefinitionRulesDriftTests).
globalClause
    : IS? GLOBAL
    ;

// TYPE clause (ISO §2023:13.18.57; the TYPEDEF clause it names is §2023:13.18.58): a COBOL-2002 introduction, the edge
// quoted from the edition texts (kb/Work PB3965): §2002:13.16.55 and §2002:F.2 item 137 introduce TYPE and TYPEDEF, and the
// 1985 TYPE clause is the report writer's alone (§1985:XIII.3.20.1). The former {is2023()}? gate was wrong (DEVLOG 582;
// tests/version-matrix/constructs/ row type-clause-2002).
// ⛔ THE OPTIONAL WORD IS `TO`, NOT `IS` (kb/Work PB889). §2023:13.18.57.2 Format 1 prints `TYPE TO type-name-1` with TYPE
// underlined and TO not (rendered PDF page 524, printed folio 494) — §2023:5.2.3 makes an un-underlined uppercase word an
// OPTIONAL word. The rule used to read `TYPE IS? IDENTIFIER`, so the standard's own spelling `TYPE TO T` was rejected
// (COBOL0001 "unexpected 'TO'") while a spelling no format prints was accepted. `TYPE IS` is Format 2's (the report
// group TYPE clause, CobolReportWriter.g4), not this one's.
// ⛔ type-name-1 IS A cobolWord, NEVER A BARE IDENTIFIER (kb/Work PB2721). A type-name is a user-defined word
// (§2023:8.3.2.2), declared through `dataName` — which is cobolWord — so its REFERENCE slot must admit the same word set.
// The rule used to read `TYPE TO? IDENTIFIER`, and a type-name that is a §2023:8.10 context-sensitive word (§2023:8.3.2.1 SR3):
// "Context-sensitive words may be used as user-defined words … in contexts other than the language construct in
// which they are defined") was declared cleanly by `01 CAPACITY TYPEDEF …` and then refused by `TYPE CAPACITY`
// (COBOL0001), because CAPACITY has a lexer token. UserWordSlotDriftTests holds every name slot to cobolWord.
typeClause
    : TYPE TO? refCobolWord1=cobolWord   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitTypeClause (rearch 14g.2)
    ;

// TYPEDEF clause (ISO §2023:13.18.58, COBOL-2002; data-model D17) — marks this data description entry as a TYPE
// DECLARATION (a named template; it allocates no storage). STRONG (§2023:13.18.58.2) makes the type strongly-typed.
// LL-disjoint from externalClause/globalClause (IS? EXTERNAL | GLOBAL): the keyword after the optional IS differs.
typedefClause
    : IS? TYPEDEF STRONG?   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitTypedefClause (recognition; rearch 14g.2, DEVLOG 734)
    ;

// SAME AS clause (ISO §2023:13.18.49, COBOL-2002): the subject takes the SAME data description as data-name-1's
// entry, subordinates included (GR1/GR2 — coded in place, minus data-name-1's level/name/CONSTANT RECORD/
// EXTERNAL/GLOBAL/REDEFINES/SELECT WHEN; subordinate levels renumber). §2023:13.16.3 SR12 composes it only with
// CONSTANT RECORD / entry-name / EXTERNAL / GLOBAL / level-number / OCCURS — enforced at bind (COBOL1555).
// data-name-1 is a data-name-n operand, so it is the shared dataReference: QUALIFIED (OF/IN) always, and SUBSCRIPTED where
// the edition's clause admits it (§2002:13.16.47.2 SR1 says only "may be qualified"; §2014:13.18.49.2 SR1 "shall not be
// subscripted"), screened by the binder's one data-name-n capture (DataNameOperands.ClauseDataNameSubscripted,
// SubscriptedClauseOperand.SameAs). LL-disjoint from every other dataDescriptionClause (unique leading token
// SAME; the I-O-CONTROL sameArea rule is a different context).
// Expansion rides the ONE TYPEDEF clone machinery (TypeExpansion.ExpandSameAs → CloneItem; data-model D17).
sameAsClause
    : SAME AS refDataReference1=dataReference   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitSameAsClause (recognition; the typedefClause pattern)
    ;

// PIC Clause — PIC/PICTURE triggers PICMODE in the lexer, which emits a single PIC_STRING token after the one
// optional IS (an IS token: the format prints IS once, §2023:13.18.40.2; a second IS is the character-string, kb/Work
// PB5213, CobolLexer.OnPictureIs). The optional trailing EDITING phrases (ISO §2023:13.18.40.2 Format 1, COBOL-2023) are lexed in DEFAULT
// mode: PIC_STRING stops at whitespace and pops PICMODE, so ` EDITING …` follows as an ordinary token stream.
// The whole EDITING group is additive/repeatable; SR11 (distinct character-1) is enforced at bind. The 2023
// introduction gate is VersionConformancePass ParseArm.VisitPictureClause (recognition on editingPhrase presence).
pictureClause
    : PIC IS? PIC_STRING editingPhrase* pictureLocalePhrase?
    ;

// PICTURE Format 2 (locale) — `PIC IS character-string-1 LOCALE [IS locale-name-1] SIZE IS integer-1` (ISO
// §2023:13.18.40.2; LIVE since kb/Work PB64 T6 — the item is fixed-point numeric-edited with locale editing, bound by
// DataBinder's format-2 arm; the 2002 introduction is the picture-locale-format2-2002 construct gate, so the
// predicate is NOT edition-gated — see pictureLocaleAhead's comment). LOCALE is not a lexer token (a plain word
// at COBOL-85, reserved 2002+), so the arm is text-predicated; the first cobolWord IS the word LOCALE. Both IS
// words are optional (non-underlined in the §2023:13.18.40.2 figure; §2023:5.2.3) — `LOCALE FR SIZE 12` is legal, and the
// required IS this rule used to demand before locale-name-1 rejected legal source (kb/Work PB114). A superset
// parse admits editingPhrase* alongside; format 2 has no EDITING phrase and the binder diagnoses the pairing.
pictureLocalePhrase
    : {Locale.pictureLocaleAhead()}? formatWord (IS? refCobolWord1=cobolWord)? SIZE IS? refIntegerOperand1=integerOperand   // LOCALE = formatWord (kb/Work PB764)
    ;

// EDITING character-1 { IS literal-1 | FOR { NEGATIVE/POSITIVE choice } } (ISO §2023:13.18.40.2 Format 1). `IS` is
// optional noise (non-underlined in the figure). The FOR sub-group carries CHOICE INDICATORS (§2023:5.2.6.4) —
// NEGATIVE and/or POSITIVE, each at most once, in either order — so it is TWO ordered alternatives, not the
// exclusive stacked braces the OCR transcription implied.
//
// ⛔ CHARACTER-1 IS WRITTEN BARE, NOT QUOTED (kb/Work PB568). The PRINTED general format — re-rendered from the
// canonical PDF, printed page 441 — is `EDITING character-1 { IS literal-1 | FOR { … } }`: character-1 carries
// no quotation marks and is named character-1, exactly as character-string-1 is, while literal-1/-2/-3 are named
// as literals. SR8 types it as "any basic letter in the COBOL character set", §2023:13.18.40.4 GR14 ("Character-1 in
// character-string-1 represents a character position") and §2023:13.18.40.5 GR3 make it a PICTURE SYMBOL occurring
// in character-string-1, and SR9 — the rule that types the phrase's literals — enumerates only literal-1,
// literal-2 and literal-3. This rule used to demand a quoted literal there, so EVERY conforming EDITING phrase
// was a parse error and the SR8/SR10/SR11 checks were reachable only through a spelling the standard does not
// define. Parse-wide/bind-narrow: the quoted spelling still PARSES and draws the named COBOL2149 at bind
// (never a bare ANTLR syntax error), and the insertion literals stay broad so SR8/SR9 violations surface as
// named bind diagnostics.
//
// ⛔ LITERAL-1/-2/-3 ARE LITERAL POSITIONS, NOT THE NARROW `literal` RULE (kb/Work PB778). §2023:13.10.3 SR2 puts a
// constant-name "anywhere that a format specifies a literal", §2023:8.3.3.6.3 SR1 a figurative constant, and a
// symbolic-character is a figurative (§2023:8.3.3.6.2 Format 7) — so the three operands are `editingLiteral`, the
// VALUE clause's literal-position superset, screened and substituted at bind by the ONE literal-position
// chokepoint (ValueOperandReader.RawValueOperandText). Character-1 is a DIFFERENT operand kind (a picture symbol, not a
// literal) and keeps its own spelling above: the two kinds are separate rules so they can never again be
// widened or narrowed together by accident.
editingPhrase
    : EDITING ( nnCobolWord1=cobolWord | literal ) ( IS? editingLiteral | FOR editingForPhrase )
    ;

editingForPhrase
    : NEGATIVE IS? editingLiteral ( POSITIVE IS? editingLiteral )?
    | POSITIVE IS? editingLiteral ( NEGATIVE IS? editingLiteral )?
    ;

editingLiteral
    : valueClauseOperand
    ;

// USAGE Clause (ISO §2023:13.18.60.2): `[USAGE IS] usage-keyword` — the USAGE keyword is OPTIONAL for EVERY usage, so
// the bare and the prefixed spellings are ONE alternative over ONE usageKeyword rule (kb/Work PB95: the former
// hand-listed bare alternatives omitted POINTER, OBJECT REFERENCE, NATIONAL, BIT, PROGRAM-POINTER and
// FUNCTION-POINTER, so `PIC 1(3) BIT` was a parse error). The clause's four optional PHRASES — binarySign,
// noSignPhrase and the two floatFormatPhrase kinds — are parsed after EVERY usageKeyword, and the binder narrows
// each to the usages whose line of the §2023:13.18.60.2 figure prints it: ONE table, UsagePhraseRules
// (Binding/Model/UsagePhrase.cs), read by ONE method, UsageClauseRules.ScreenUsagePhrases, with a named refusal per
// phrase (COBOL4733 SIGNED/UNSIGNED, COBOL1565 WITH NO SIGN, COBOL1716 endianness, COBOL1717
// encoding). The phrases stay OUT of usageKeyword because UsageClauseRules.UsageKeyword derives the canonical keyword
// from that node's text (a phrase inside it would glue: "BINARY-CHARSIGNED"), and the narrowing is the binder's so
// the misuse draws a diagnostic naming the usage and the phrase rather than a raw parse error.
// UsageClausePhraseDriftTests holds this rule's phrase children to the table's rows (kb/Work PB3517). A 2002 usage word
// that is a USER word at 85 (BIT, NATIONAL, PROGRAM-POINTER, FUNCTION-POINTER — all reservation-gated) needs no
// predicate here: at 85 `05 BIT.` is an item named BIT (the word is free, so the entry-name reading stands), from 2002
// `05 BIT.` is an unnamed USAGE BIT item (dataDescriptionEntry's entryNameHere(), kb/Work PB845), and `05 X BIT.`
// reads as the usage at every edition, which the binder / VersionConformancePass names as the 2002 introduction at
// 85 — the superset-parse / bind-narrow direction of DESIGN-version-conformance-pipeline.
usageClause
    : (USAGE IS?)? usageKeyword binarySign? noSignPhrase? floatFormatPhrase*
    ;

// USAGE PACKED-DECIMAL WITH NO SIGN (ISO §2023:13.18.60.2 / GR11 — a COBOL-2023 addition): no trailing sign nibble.
// Parsed after any usageKeyword; the binder refuses it on any usage but PACKED-DECIMAL (COBOL1565, the
// UsagePhraseRules table) and refuses an 'S' picture with NO SIGN (§2023:13.18.40.3 SR31, COBOL1566). WITH is an
// optional word (not underlined on the printed page).
noSignPhrase
    : WITH? NO SIGN
    ;

// The floating-point FORMAT phrases of the USAGE clause (ISO §2023:13.18.60.2 general format, verified against the
// PRINTED page — PDF p.533 / printed 503): `FLOAT-BINARY-32/-64/-128 [ endianness-phrase ]`, and FLOAT-DECIMAL-16/
// -34 followed by a BRACKETED CHOICE-INDICATOR group over { encoding-phrase, endianness-phrase }. §2023:5.2.6.4 gives
// that group its semantics — "When enclosed by brackets, zero or more of the alternatives contained within the
// choice indicators shall be specified, but any single alternative may be specified only once" and "The
// alternatives may be specified in any order" — which IS the `*` written here plus a binder duplicate screen
// (COBOL1718). The `*` is on the CLAUSE, not inside usageKeyword, and that placement is load-bearing:
// UsageClauseRules.UsageKeyword derives the canonical keyword from the usageKeyword node, so a phrase INSIDE it would
// glue ("FLOAT-BINARY-32HIGH-ORDER-LEFT") and fall to PictureAnalyzer.ParseUsage's internal-error arm — the exact
// failure that method's own doc comment records for bare `BINARY-CHAR SIGNED` (the W2 loud-guard sweep).
// Parsed after ANY usageKeyword, like binarySign and noSignPhrase: the binder refuses an endianness-phrase on a
// usage that is not a standard float (COBOL1716, §2023:13.18.60.4 GR19c/d scope it) and an encoding-phrase on
// anything but FLOAT-DECIMAL-16/-34 (COBOL1717, GR20), through the UsagePhraseRules table. The 2014 introduction gate is
// VersionConformancePass ParseArm.VisitUsageClause (Constructs.UsageFloatFormatPhrase2014) — NOT a parse-time
// {is2014()}? predicate: a parse-time edition read is sanctioned only where it decides §2023:8.9 word status, and no
// word here has another reading (DESIGN §1.1; kb/Work PB2291, pinned by EditionReadDriftTests).
floatFormatPhrase
    : encodingPhrase
    | endiannessPhrase
    ;

// encoding-phrase / endianness-phrase (ISO §2023:13.18.60.2 "where encoding-phrase is" / "where endianness-phrase is").
// ONE definition, THREE citing clauses: the USAGE clause above, the OPTIONS FLOAT-BINARY clause (§2023:11.9.8) and the
// OPTIONS FLOAT-DECIMAL clause (§2023:11.9.9) — the two OPTIONS rules live in CobolIdentification.g4 and reach these
// through the import merge. They are DEFINED here, in the imported fragment, so each rule has its one definition and every fragment
// reaches it through the import merge.
encodingPhrase
    : BINARY_ENCODING
    | DECIMAL_ENCODING
    ;

endiannessPhrase
    : HIGH_ORDER_LEFT
    | HIGH_ORDER_RIGHT
    ;

usageKeyword
    : DISPLAY
    | COMPUTATIONAL
    | COMPUTATIONAL_1
    | COMPUTATIONAL_2
    | COMPUTATIONAL_3
    | COMPUTATIONAL_4
    | COMPUTATIONAL_5
    | COMP
    | COMP_1
    | COMP_2
    | COMP_3
    | COMP_4
    | COMP_5
    | FLOAT_SHORT
    | FLOAT_LONG
    | FLOAT_EXTENDED
    | FLOAT_BINARY_32 | FLOAT_BINARY_64 | FLOAT_BINARY_128     // §2023:13.18.60.4 GR14-16 IEEE binary32/64/128 (2014)
    | FLOAT_DECIMAL_16 | FLOAT_DECIMAL_34                       // §2023:13.18.60.4 GR17-18 IEEE decimal64/128 (2014)
    | BINARY_CHAR
    | BINARY_SHORT
    | BINARY_LONG
    | BINARY_DOUBLE
    | BINARY
    | PACKED_DECIMAL
    | INDEX
    | MESSAGE_TAG           // §2023:13.18.60.4 GR9 (COBOL-2023, Annex E.2 item 25) — the MCS message-tag usage (kb/Work
                            // PB4740: a bound message-tag category). ⛔ It is in the CLAUSE grammar, not just the reserved-word
                            // table, because §2023:13.18.60.2 prints `[ USAGE IS ]` as OPTIONAL for every usage: without
                            // an arm here the bare `01 M MESSAGE-TAG.` fell to the §2023:13.16.2 catch-all and bound with
                            // NO usage at all (kb/Work PB487).
    | NATIONAL
    | BIT
    | dataPointerUsage       // USAGE POINTER [[TO] type-name] (§2023:13.18.60.2; the operand makes a RESTRICTED data-pointer, GR23; TO is optional, kb/Work PB848)
    | programPointerUsage    // USAGE PROGRAM-POINTER [[TO] prototype] (§2023:13.18.60.4 GR24/GR25, 2002) — introduction-gated post-bind (VersionConformancePass UsageConstructId)
    | functionPointerUsage   // USAGE FUNCTION-POINTER [TO] prototype (§2023:13.18.60.4 GR26, 2014) — the operand is MANDATORY, screened in DataBinder (COBOL1958)
    | objectReferenceUsage   // USAGE OBJECT REFERENCE [class] (OO/2002) — introduction-gated at BIND time (PicInfo.ParseUsage → ConstructRegistry.Check), like NATIONAL/BIT/POINTER above
    ;

// ── THE THREE POINTER USAGES — `POINTER [ TO type-name-1 ]`, `FUNCTION-POINTER TO function-prototype-name-1`,
// `PROGRAM-POINTER [ TO program-prototype-name-1 ]` (ISO §2023:13.18.60.2, RENDERED from the printed page — PDF p.533
// = printed folio 503). ⛔ TO IS AN OPTIONAL WORD IN ALL THREE (kb/Work PB848): the underline rule sits under
// POINTER / FUNCTION-POINTER / PROGRAM-POINTER only, never under TO, and §2023:5.2.3 makes a non-underlined word an
// optional word "that may be written to add clarity", so `USAGE POINTER T`, `USAGE FUNCTION-POINTER P` and
// `USAGE PROGRAM-POINTER P` are conforming spellings. UNDERLINING decides required-vs-optional, never bracketing:
// the operand's BRACKETS (POINTER's and PROGRAM-POINTER's, not FUNCTION-POINTER's) are a different question,
// answered in DataBinder (FUNCTION-POINTER's mandatory operand, COBOL1958) — so every rule below is the same
// superset `(TO? operand)?` and the binder reads the OPERAND's presence, never the TO token's.
//
// ⛔ THE TO-LESS OPERAND MAY NOT SWALLOW THE NEXT CLAUSE. The slot is a bare `cobolWord` at the END of a clause,
// and ANTLR takes the first viable alternative, so any keyword that both BEGINS a §2023:13.16.2 data-description
// clause and reaches `cobolWord` would be bound as the type-name. The reservation gate inside `cobolWord`
// (kb/Work PB693) stops most of them only where they are RESERVED — and not at all for the §15 function names it
// deliberately exempts: BIT and NATIONAL are bare USAGE keywords AND `cobolWord` alternatives, so without a guard
// `01 P USAGE POINTER BIT.` bound BIT as a type-name (MEASURED — PointerUsageOperandDriftTests caught it), as would
// PROPERTY under --permissive or at an edition before its reservation. So the TO-less arm is guarded by
// `pointerOperandHere()` (EditionWordPredicates), which refuses a word that is the KEYWORD of what follows the usage
// in THIS entry — the USAGE tail phrases (HIGH-ORDER-RIGHT was measured swallowed too) and the entry's next clause —
// walked from the rule's end through the LIVE rule-invocation stack, the walk keywordContinuesHere() uses, so it
// is COMPUTED from the generated ATN, never a hand list, and a clause added to a closed format is excluded
// automatically. ⛔ Never the context-free FOLLOW(usageKeyword) (kb/Work PB4235): the usage clause is also a clause
// of the screen and report group entries, and that union refused AUTO, BELL, SECURE and the other §2023:8.10 screen
// words — user-defined words outside the screen description entry (§2023:8.3.2.1 SR3) — as a data entry's type-name.
// ⛔ The optional operand must stay each rule's LAST element: the predicate reads the rule's end as the slot's
// exit (PointerUsageOperandDriftTests holds the shape). With TO written, the word IS the operand; the predicate
// guards only the TO-less arm.
//
// Each is a RULE, not a bare terminal with a tail: UsageClauseRules.UsageKeyword derives the canonical keyword from the
// node, so the operand must not be glued into it ("POINTERT" — the OBJECT REFERENCE precedent).
//
// POINTER: the operand declares a RESTRICTED data-pointer, §2023:13.18.60.4 GR23 ("If type-name-1 is specified, this
// data item is a restricted data-pointer"); §2023:13.18.60.3 SR18 requires the SUBJECT to carry TYPEDEF (binder).
dataPointerUsage
    : POINTER (TO refCobolWord1=cobolWord | {EditionWords.pointerOperandHere()}? refCobolWord2=cobolWord)?
    ;

// PROGRAM-POINTER: a program-pointer data item (GR24); the operand declares a RESTRICTED program-pointer (GR25 —
// only NULL or a same-signature program's address); §2023:13.18.60.3 SR19 requires TYPEDEF on the subject (binder).
programPointerUsage
    : PROGRAM_POINTER (TO refCobolWord1=cobolWord | {EditionWords.pointerOperandHere()}? refCobolWord2=cobolWord)?
    ;

// FUNCTION-POINTER: the operand is MANDATORY (unbracketed on folio 503; GR26 takes every function-pointer's
// signature restriction from it) — the superset `?` parses its omission so the binder can name the rule.
functionPointerUsage
    : FUNCTION_POINTER (TO refCobolWord1=cobolWord | {EditionWords.pointerOperandHere()}? refCobolWord2=cobolWord)?
    ;

// SIGNED / UNSIGNED — ISO §2023:13.18.60.2 prints `{ SIGNED | UNSIGNED }` after BINARY-CHAR, BINARY-SHORT, BINARY-LONG
// and BINARY-DOUBLE only, with SIGNED not underlined (an optional word, so omitting the phrase means SIGNED) and
// UNSIGNED underlined; §2023:13.18.60.4 GR12 tabulates both ranges. Parsed after any usageKeyword (usageClause above) and
// refused by the binder on every other usage (COBOL4733, the UsagePhraseRules table).
binarySign
    : SIGNED
    | UNSIGNED
    ;

// OCCURS Clause. Each fixed bound (integer-1/integer-2) is an integerOperand: an integer literal OR — COBOL-2002
// §2023:13.10.3 SR2 — an integer CONSTANT-NAME ("if constant-name-1 is an integer, it may also be used to specify …
// repetition"; the OCCURS format's integer positions are literal positions, so a constant substitutes there per
// §2023:13.10.4 GR1/GR3). The constant is resolved at BIND time from the compile-time constant table
// (ConstantEntryBinder.cs) — a cobolWord bound in a program with no such constant rejects loud (COBOL1547).
occursClause
    // Format 4 prints `[ CAPACITY IN data-name-3 ] [ FROM integer-4 ] [ TO integer-5 ] [ INITIALIZED ]`, each once and in
    // that order; `occursDynamicPhrase*` parses any sequence and the binder refuses a repeated or reordered phrase
    // (COBOL2789). The grammar audit reads the next line and reports those words as DECIDED (kb/Work PB2024):
    // audit:repeated-word CAPACITY FROM TO INITIALIZED decided-by DataBinder.NarrowToDataDivisionFormats
    : OCCURS refIntegerOperand1=integerOperand (TO refIntegerOperand2=integerOperand)? timesKeyword?
      (DEPENDING ON? refDataReference1=dataReference)?
      nnOccursStepPhrase1=occursStepPhrase?
      occursKeyClause*
      (INDEXED BY? defIndexNameList1=indexNameList)?
    // Format 4 — a DYNAMIC-capacity table (ISO §2023:13.18.38 Format 4, COBOL-2014; D9). LL-disjoint from Format 1/2
    // on the token after OCCURS (DYNAMIC is not an integerLiteral). occursDynamicPhrase* is a SUPERSET parse: the
    // printed once-each, CAPACITY-FROM-TO-INITIALIZED order (§2023:13.18.38.2 with §2023:5.2.1) is enforced at bind time
    // (DataBinder.Odo.cs#NarrowToDataDivisionFormats, COBOL2789; kb/Work PB1265), as is SR28 (COBOL1522).
    // The Format 1/2 alternative above is likewise the union of Formats 1, 2 and 3; the same binder site narrows a
    // data description entry to Formats 1 and 2, and ReportSectionBinder.cs#ReportOccursOf a report group entry to
    // Format 3. Edition-gated so a pre-2014 probe upgrades to COBOL0900.
    | OCCURS DYNAMIC occursDynamicPhrase* occursKeyClause* (INDEXED BY? defIndexNameList2=indexNameList)?   // introduction-gated post-bind by VersionConformancePass ParseArm.VisitOccursClause (rearch 14g.3)
    ;

// The INDEXED BY phrase's index-names (§2023:13.18.38.2, every format: `[ INDEXED BY { index-name-1 } … ]`). Each is a
// DEFINING occurrence of a user-defined word (§2023:8.3.2.2.11 "An index-name identifies an index associated with a
// specific table"), so the slot is a WORD, never a reference. ⛔ It used to be `dataReferenceList` (kb/Work PB2732):
// a qualified or subscripted operand parsed, and the only reader took its GetText(), which glues the tokens — so
// `INDEXED BY IX OF G` compiled clean and declared an index named IXOFG (the PB1281 REDEFINES glue, unswept). A
// qualifier or subscript is now what the general format makes it, a syntax error. The comma is the §2023:8.3.5 separator.
indexNameList
    : defCobolWord1=cobolWord ({!EditionWords.keywordContinuesHere()}? COMMA? defCobolWord2=cobolWord)*
    ;

// OCCURS … STEP integer-3 — the REPORT-WRITER format's own phrase (ISO §2023:13.18.38.2 Format 3:
// `OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON data-name-1 ] [ STEP integer-3 ]`, verified against the
// printed general-format diagram). Without it a conforming repeating report entry died at the word STEP.
// STEP is a §2023:8.10 CONTEXT-SENSITIVE word ("OCCURS clause"), NEVER reserved at any edition, so it gets NO lexer
// token — a token would have to join `DataNameTokens` to keep `STEP (1)` subscripting a user item named STEP, and
// that set is generated from the §2023:8.9 RESERVED word table. It is therefore read as TEXT, the LOCALE / ATTRIBUTE
// precedent (`pictureLocaleAhead`). Not edition-gated: the phrase is legal only in a report group description
// entry, which the binder enforces (DataBinder.Odo.cs#NarrowToDataDivisionFormats refuses it in a data description
// entry, COBOL2789; §2023:13.18.38.2 — the TO/DEPENDING/STEP shape is Format 3), and no other clause
// can begin with a user word here, so there is no earlier-edition reading to protect.
occursStepPhrase
    : {Lookahead.occursStepAhead()}? nnCobolWord1=cobolWord refIntegerOperand1=integerOperand
    ;

occursDynamicPhrase
    : CAPACITY IN? defDataReference1=dataReference   // CAPACITY IN data-name-3 (the current-capacity register, §2023:13.18.38.4 GR15)
    | FROM refIntegerOperand1=integerOperand         // integer-4 — the minimum / initial capacity (GR16)
    | TO refIntegerOperand2=integerOperand           // integer-5 — the expected capacity (GR17)
    | INITIALIZED                 // seed new occurrences per §2023:8.5.1.9.5
    ;

occursKeyClause
    : (ASCENDING | DESCENDING) KEY? IS? ({!EditionWords.keywordContinuesHere()}? refDataReference1=dataReference)+
    ;

timesKeyword
    : TIMES
    ;

// REDEFINES Clause
redefinesClause
    : REDEFINES refDataReference1=dataReference
    ;

// RENAMES (Level 66)
renamesClause
    : RENAMES refDataReference1=dataReference ((THRU | THROUGH) refDataReference2=dataReference)?
    ;

// VALUE Clause — IS is optional noise word
// For level-88 condition entries, valueItem supports THRU ranges.
// Format 3 (§2023:13.18.63): WHEN SET TO FALSE IS literal for condition-names;
//                        IN alphabet-name for character comparisons.
// ⛔ NO PER-WORD LOOP GUARD (kb/Work PB805). Whether the next word is one more operand or the keyword of what
// follows is decided in ONE place: every keyword-token alternative of `cobolWord` carries the generated
// `{!keywordContinuesHere()}?`, which ANTLR hoists into this loop's decision and which ends the list wherever
// the entry can read the word as its next clause keyword (EditionWordPredicates; the follow set comes from the
// ATN). The hand-written PROPERTY guard that stood here covered one of five clause-initial words the
// migration mode restores — GROUP-USAGE was swallowed under --permissive — and is gone.
valueClause
    // Format 2 (table, ISO §2023:13.18.63.2, COBOL-2002) — literals keyed to occurrence subscripts by a MANDATORY FROM
    // phrase. This arm is FIRST: the mandatory FROM terminates the operand loop, so ALL(*) selects it whenever FROM
    // is present; a bare-list-first ordering would consume the literals then die on FROM (DEVLOG note). FROM/TO are
    // not subscript-trigger words, so `FROM (1)` lexes as DEFAULT LPAREN/RPAREN. The 2002 introduction gate is
    // recognition-fired by VersionConformancePass ParseArm.VisitValueClause on a valueClauseTablePhrase.
    : (VALUE | VALUES) (IS | ARE)? ({!EditionWords.keywordContinuesHere()}? valueClauseTablePhrase)+
    | (VALUE | VALUES) (IS | ARE)? valueItem ({!EditionWords.keywordContinuesHere()}? COMMA? valueItem)*
      // ⛔ WHEN, SET AND TO ARE OPTIONAL WORDS (kb/Work PB695 family 2 — found by hand: a word REQUIRED INSIDE an
      // optional group reached the optional-word audit's candidate list only once kb/Work PB715 made it judge
      // each group as a unit of its own). Measured off the printed §2023:13.18.63.2 format 3 (PDF p546 / folio 516): the bracket reads `[ WHEN SET TO FALSE IS
      // literal-4 ]` and the ONLY rule on that line sits under FALSE (x 228.02–255.10, 92% cover) — WHEN, SET,
      // TO and IS carry no rule at all, and the transcription's own figure note agrees. §2023:8.3.2.4.3 therefore
      // makes `88 X VALUE 1 FALSE 0` conforming source. FALSE_ stays the required anchor and is reachable from
      // neither `valueClauseOperand` nor `cobolWord`, so the greedy operand loop above cannot swallow it.
      // ⚠ WHEN is underlined in format 5's `[ WHEN condition-1 ]` (same page, x 215.18–243.66) — a different
      // phrase in a different format, and `validateValidPhrase` keeps it REQUIRED.
      //
      // ⛔ AND THE TWO TRAILING BRACKETS WERE IN THE WRONG ORDER. The printed format 3 ends
      // `… [ IN alphabet-name-1 ]` and puts `[ WHEN SET TO FALSE IS literal-4 ]` on the LINE AFTER it, and
      // format 5 likewise brackets `[ IN alphabet-name-1 ]` before its `{IS INVALID | ARE VALID}` tail — so
      // IN comes FIRST in both. The rule had them reversed, which rejected the printed spelling
      // `88 CN VALUE 1 IN AL1 WHEN SET TO FALSE 0` (COBOL0001) while accepting an order no format prints.
      // Found by the same sweep; §2023:5.2.6.2 makes bracket ORDER part of the format, not free.
      // ⚠ `IN` ITSELF IS UN-UNDERLINED (an optional word — formats 3 AND 5, PDF p546 / folio 516) AND IS
      // DELIBERATELY NOT RELAXED HERE. §2023:13.10.3 SR2 lets a constant-name stand "anywhere that a format specifies
      // a literal", so alphabet-name-1 with IN omitted is indistinguishable BY POSITION from one more literal-2 —
      // the greedy operand loop above always takes it, and an `IN?` here would be a dead branch. It is decided
      // where it CAN be: by symbol, in the binder (ValueOperandReader.RangeAlphabetPhraseOf, kb/Work PB983) — §2023:8.3.2.2
      // puts alphabet-names and constant-names in disjoint types, so a LAST operand that names a declared
      // alphabet is the phrase. alphabet-name-1 is a user-defined word, so the IN spelling takes `cobolWord`
      // (the EVALUATE range-expression's own spelling), not the narrower IDENTIFIER token.
      // The optional-word audit reads the next line and reports IN as DECIDED rather than as a candidate (kb/Work
      // PB3751; the IN-less spelling is pinned by the pb983_range_alphabet_in_optional golden and
      // TrailingInPhraseDriftTests):
      // audit:optional-word IN decided-by ValueOperandReader.RangeAlphabetPhraseOf
      (IN refCobolWord1=cobolWord)?
      valueClauseFalsePhrase?
      // Format 5 (content-validation-entry, ISO §2023:13.18.63.2) — the A.4.14 tail
      // `[IS|ARE] {INVALID|VALID} [WHEN condition-1]`, the VALIDATE statement's stage three. Written as
      // a tail of the condition-name arm because formats 3 and 5 share their literal/THRU list; the printed
      // format-5 figure differs only in dropping the IS/ARE connective before the list, which this arm's
      // `(IS|ARE)?` already tolerates as a superset. UNGATED, the union grammar (kb/Work PB5007, replacing the
      // {is2002()}? construct gate PB2291 recorded): below 2002 VersionConformancePass ParseArm.VisitValidateValidPhrase
      // names the edition (COBOL0900). VALID is a user-defined word at COBOL-85 (§2023:8.9), and that word status
      // is the token-level reservation gate's (Parsing/ReservationGateRewriter.cs): a program that declares VALID
      // (a symbolic-character, §2023:8.3.3.6.3 SR1, may stand as a VALUE operand) has every occurrence retyped to a
      // user-defined word, so this arm cannot take it.
      // ⛔ `INVALID WHEN` AFTER THE VALUE CLAUSE OF AN ENTRY THAT IS NOT LEVEL 88 IS THE INVALID CLAUSE (§2023:13.18.31.2), not
      // this phrase: format 5 is written only on a level-88 entry (§2023:13.18.63.3 SR33), and the entry's clauses may be written
      // in any order (§2023:13.16.3 SR4), so `05 A PIC X VALUE "A" INVALID WHEN B = 1.` has one conforming reading
      // (contentValidationPhraseHere). Any other spelling of the phrase on such an entry stays here, where SR33 names it.
      ({Lookahead.contentValidationPhraseHere()}? validateValidPhrase)?
    ;

// Format 3's SECOND literal position: `[ WHEN SET TO FALSE IS literal-4 ]` (ISO §2023:13.18.63.2 format 3 — the
// bracket printed on the line after the IN phrase; WHEN/SET/TO/IS are optional words, see the valueClause
// comment above for the measurement).
// ⛔ THE OPERAND IS `valueClauseOperand`, NOT `literal` (kb/Work PB732). literal-4 is a literal POSITION like
// every other operand of the clause, so §2023:13.10.3 SR2 ("constant-name-1 may be used anywhere that a format
// specifies a literal") and §2023:8.3.3.6.2 format 7 (symbolic-character-1) both reach it — and the narrower
// `literal` rule REJECTED both, with COBOL0001 + COBOL0309 "A literal value is expected here, not a data-name"
// on the conforming `88 CN VALUE 1 WHEN SET TO FALSE IS K`. Its own rule (rather than an inline group) so the
// binder can NAME the node it screens instead of relying on "the only direct valueClauseOperand child".
valueClauseFalsePhrase
    : WHEN? SET? TO? FALSE_ IS? valueClauseOperand
    ;

// One Format-2 table phrase: a literal list, then FROM (subscript-1 …) [TO (subscript-2 …)]. The subscripts are
// integer literals (SR19), one per OCCURS dimension (SR20/SR21) — validated at bind (COBOL1585-1590).
// ⛔ THE SUBSCRIPTS ARE `signedIntegerLiteral`, NOT `integerLiteral` (kb/Work PB553). §2023:13.18.63.2 Format 2
// prints these slots as `subscript-1` / `subscript-2`, NOT as `integer-n`, so §2023:5.5 SR1's unsigned-and-nonzero
// default does not reach them; §2023:13.18.63.3 SR19 — "Subscript-1 and subscript-2 shall be integer numeric
// literals" — routes through §2023:5.5 SR2a to §2023:8.3.3.3.2, which admits a leading sign. `FROM (+1) TO (+3)` is
// therefore conforming source and used to be `error COBOL0001: unexpected '+'`. A NEGATIVE or zero subscript
// still fails, but by §2023:8.4.2.3.4 GR2 ("The value of a subscript shall be a positive integer") through the
// existing SR20/SR21 range screen's named COBOL1586/1587 — never as a parse error.
valueClauseTablePhrase
    : valueClauseOperand (COMMA? valueClauseOperand)*
      FROM LPAREN refValueTableSubscript1=valueTableSubscript (COMMA? refValueTableSubscript2=valueTableSubscript)* RPAREN
      (TO LPAREN refValueTableSubscript3=valueTableSubscript (COMMA? refValueTableSubscript4=valueTableSubscript)* RPAREN)?
    ;

// ⛔ subscript-1 / subscript-2 IS A LITERAL POSITION, SO AN INTEGER CONSTANT-NAME STANDS THERE (kb/Work PB780).
// §2023:13.18.63.3 SR19 makes each one an integer numeric literal, and §2023:13.10.3 SR2 lets constant-name-1 "be used
// anywhere that a format specifies a literal of the class and category of constant-name-1" — so `VALUE "A" "B" FROM
// (K)` is conforming source and drew COBOL0309 "A literal value is expected here, not a data-name". The grammar
// cannot tell a constant-name from any other word, so the alternative is `cobolWord` and the BINDER substitutes
// (ValueClauseReader.TableValueSubscript), refusing a word that is not an integer constant-name by SR19
// (DiagnosticCatalog.ConstantEntryRule, COBOL1547).
valueTableSubscript
    : signedIntegerLiteral
    | refCobolWord1=cobolWord
    ;

valueItem
    : valueClauseRange
    | valueClauseOperand ({!EditionWords.keywordContinuesHere()}? valueClauseOperand)*
    ;

// SIGN Clause
signClause
    : (SIGN IS?)? (LEADING | TRAILING) (SEPARATE CHARACTER?)?
    ;

// JUSTIFIED / SYNCHRONIZED
justifiedClause
    : (JUSTIFIED | JUST) RIGHT?
    ;

syncClause
    : (SYNCHRONIZED | SYNC) (LEFT | RIGHT)?
    ;

// BLANK [WHEN] ZERO (§2023:13.18.8.2) — WHEN is optional; ZERO is the keyword and the ONLY spelling admitted: ZEROS and
// ZEROES are distinct reserved words, interchangeable with ZERO only as the figurative constant (kb/Work PB510).
blankWhenZeroClause
    : BLANK WHEN? ZERO
    ;

// 88-LEVEL CONDITION ENTRIES — handled through valueClause with THRU support.
// Level number and condition name are already consumed by dataDescriptionEntry.
// The conditionEntry88 / valueSet / valueRange rules have been removed;
// valueClause now supports THRU ranges via valueItem for level-88 entries.

// ==========================================
// INITIALIZE (§2023:14.9.20)
// ==========================================

initializeStatement
    : INITIALIZE initializeOperandList (WITH? FILLER)?
      initializeCategoryToValue?
      initializeReplacingPhrase?
      initializeDefaultPhrase?
    ;

// `{ identifier-1 } …` (§2023:14.9.20.2). Relaxing THEN and TO to the optional words the printed format makes them
// leaves `INITIALIZE X DEFAULT` as the shortest legal spelling of `INITIALIZE X THEN TO DEFAULT`, and DEFAULT
// rides `cobolWord`. ⛔ The list ends at DEFAULT through the ONE generated `{!keywordContinuesHere()}?` on
// cobolWord's keyword alternatives (kb/Work PB805) — the follow set of this loop contains the DEFAULT phrase —
// never through a per-word guard here (the `reservedHere("DEFAULT")` predicate that stood here was one of
// three hand-written families). The keyword reading wins at every edition: the union grammar parses the
// DEFAULT phrase at 85 too and refuses it BY NAME there.
initializeOperandList
    : receivingIdentifier (COMMA? receivingIdentifier)*
    ;

// [ALL | category-name] TO VALUE (§2023:14.9.20)
// ⛔ TO IS AN OPTIONAL WORD (kb/Work PB695 family 2). Measured off the printed §2023:14.9.20.2 figure (PDF p667 /
// folio 637): the phrase's underlines fall on ALL, VALUE and the thirteen category names — TO is plain, so
// §2023:8.3.2.4.3 makes `INITIALIZE X ALL VALUE` conforming source. VALUE stays the required anchor (it is not in
// cobolWord, so the preceding initializeOperandList loop cannot swallow it) and the COBOL-2002 gate keys on this
// SUBRULE's presence (VersionConformancePass.VisitInitializeStatement), never on `ctx.TO()`.
// ⛔ THE `?` ON THE CHOICE IS AN ERROR-RECOVERY AFFORDANCE, NOT A PERMISSION (kb/Work PB415). The printed figure
// draws `{ ALL | category-name }` inside a plain BRACE, and §2023:5.2.6.3 says "one of the alternatives contained
// within the braces shall be explicitly specified or is implicitly selected" — so `INITIALIZE X TO VALUE` is NOT
// conforming source and InitializeBinder rejects it with COBOL1981. The rule keeps the optional subrule so the
// REJECTION IS THE NAMED RULE rather than a COBOL0001 "extraneous input 'TO'" that never says which rule was
// broken; with TO itself optional there is no token the parser could blame. ⛔ Do NOT read the `?` as a licence:
// the binder's check is the enforcement.
initializeCategoryToValue
    : (ALL | initializeCategory)? TO? VALUE
    ;

initializeReplacingPhrase
    : THEN? REPLACING initializeReplacingItem+
    ;

// THEN TO DEFAULT (§2023:14.9.20). DEFAULT is now a token (added for the OPTIONS paragraph, ISO §2023:11.9.6), so the
// phrase matches it directly — tightening the grammar to reject `TO <other-word>` (which the old IDENTIFIER form
// accepted). DEFAULT remains a legal data-name elsewhere (it is in cobolWord).
// ⛔ TO IS AN OPTIONAL WORD HERE TOO (kb/Work PB695 family 2) — printed §2023:14.9.20.2 (PDF p667 / folio 637) writes
// `[ THEN TO DEFAULT ]` with an underline under DEFAULT alone, so §2023:8.3.2.4.3 makes `INITIALIZE X THEN DEFAULT`
// and `INITIALIZE X DEFAULT` conforming source.
initializeDefaultPhrase
    : THEN? TO? DEFAULT
    ;

// §2023:14.9.20.3 SR4 states it outright: "a MOVE statement with identifier-2 or literal-1 as the SENDING item", so the
// operand is MOVE's sending operand, function-identifier included (§2023:8.4.3.1.2 Format 1; §2023:8.4.3.2.3 SR1 bars one only
// from a RECEIVING operand; the one rule, kb/Work PB2114).
initializeReplacingItem
    : initializeCategory DATA? BY sendingOperand
    ;

// ⛔ category-name IS A SET, NOT ONE WORD (ISO §2023:14.9.20.2 "where category-name is:"; kb/Work PB415). Rendered off
// the licensed PDF (p667 / printed folio 637): the thirteen words are enclosed by a BRACE carrying CHOICE
// INDICATORS — the pair of bars just inside it — and §2023:5.2.6.4 reads them "one or more of the alternatives
// contained within the choice indicators shall be specified, but any single alternative shall be specified only
// once". So `REPLACING NUMERIC ALPHANUMERIC DATA BY SPACE` is conforming source from COBOL-2002, whose format
// (14.8.19.1) prints the same choice indicators, and `category-name` occupies BOTH phrase slots as a set. ⛔ NOT AT
// COBOL-85: §1985:VI.6.17.2 puts the five words in plain braces, so a 1985 REPLACING item names ONE category. The grammar
// keeps the superset (D7) and the second word is refused by name at 85 — construct row
// initialize-replacing-category-set-2002, VersionConformancePass.VisitInitializeReplacingItem (kb/Work PB5180).
// The rule that produced the defect was a SINGLE-ALTERNATIVE scalar naming five of the thirteen; modelling the
// set here is what makes the fourteenth word one table row instead of a new shape (CLAUDE.md rule 5).
initializeCategory
    : initializeCategoryName+
    ;

// ONE printed category-name word. ⛔ EVERY ONE OF THE THIRTEEN IS UNDERLINED IN THE FIGURE, so each is a required
// word with exactly one spelling — the HYPHENATED one. The two-token `ALPHANUMERIC EDITED` / `NUMERIC EDITED`
// alternatives this rule used to carry are in no edition of the standard (EDITED is not an ISO §2023:8.9 reserved word
// at 85, 2002, 2014 or 2023 and has no reserved-words.json row); they were the sole consumer of the hard EDITED
// lexer token, which shadowed IDENTIFIER and made `01 EDITED PIC X.` a COBOL0001 at every edition. Both are gone.
// EDITION GATING IS NOT HERE: the words that ISO §2023:8.9 reserves above 85 are admitted unconditionally and named by
// VersionConformancePass.VisitInitializeStatement (COBOL0900 with the per-word the construct catalogue row), because
// this position only ever takes a category-name — no user-defined word can reach it, so there is nothing for a
// `userWordHere` predicate to disambiguate and a named gate beats a "no viable alternative".
initializeCategoryName
    : ALPHABETIC
    | ALPHANUMERIC_EDITED
    | ALPHANUMERIC
    | BOOLEAN
    | DATA_POINTER
    | FUNCTION_POINTER
    | MESSAGE_TAG
    | NATIONAL_EDITED
    | NATIONAL
    | NUMERIC_EDITED
    | NUMERIC
    | OBJECT_REFERENCE
    | PROGRAM_POINTER
    ;
