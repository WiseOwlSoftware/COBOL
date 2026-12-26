// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// REPORT SECTION rules (ISO 1989:2023 §2023:13.14 report description entry / §2023:13.15 report group description
// entry; clauses §2023:13.18.12 CODE, .14 COLUMN, .16 CONTROL, .29 GROUP-USAGE, .35 LINE, .37 NEXT GROUP,
// .39 PAGE, .41 PRESENT WHEN, .53 SOURCE, .54 SUM, .57 TYPE, .64 VARYING).
// The COBOL-85 surface plus the 2002 additions (PRESENT WHEN, VARYING, the multiple/relative COLUMN and
// multiple LINE operand forms) — superset parse; the 2002 forms are introduction-gated post-bind by the
// VersionConformancePass ParseArm (0900 below 2002). Imported by CobolParserCore.g4 — no options block of
// its own beyond tokenVocab.

parser grammar CobolReportWriter;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// REPORT SECTION
// ==========================================

reportSection
    : REPORT SECTION DOT reportDescriptionEntry*
    ;

// RD report-name [report-description-clause]... .  { constant-entry | report-group-description-entry } ...
// (§2023:13.8.2). The brace group's ellipsis is "one or more", and §2023:13.8.4 says "An RD entry shall be followed by one
// or more report group description entries": the grammar admits the list EMPTY and ReportSectionBinder.BindReportSection
// reports the RD with no report group entry (COBOL2708), exactly as the sort-merge twin's "one or more record
// description entries" is a bind-time rule (COBOL1837) — a rule-named diagnostic, not a parse error.
reportDescriptionEntry
    : RD defReportName1=reportName reportDescriptionClause* DOT (constantEntry | reportGroupEntry)*
    ;

reportName
    : nameCobolWord1=cobolWord
    ;

// ⛔ THE ONE PARSE SHAPE OF A REPORT-GROUP REFERENCE (`GENERATE`'s data-name-1, §2023:14.9.16.3 SR1; USE BEFORE
// REPORTING's identifier-1, §2023:14.9.49.3 SR9). §2023:8.4.2.2.2 Format 1 is `data-name-1 [ data-qualifier ] …
// [ file-report-qualifier ]`, and a report group is a LEVEL-01 entry — it has no superordinate data-name, so
// the only available qualifier is the `IN/OF report-name-1` half of file-report-qualifier. §2023:14.9.16.3 SR1
// spells it out: "Data-name-1 shall name a detail report group. It may be qualified by a report-name."
// §2023:8.4.2.2.3 SR3 makes IN and OF equivalent. Both consumers bind through ReportGroupResolution — the one
// funnel that turns (head, qualifier) into exactly one group and diagnoses an ambiguous reference
// (§2023:8.4.2.2.1 / §2023:8.4.2.2.3 SR1) instead of taking the first report that happens to carry the name.
reportGroupReference
    : refCobolWord1=cobolWord ((IN | OF) qualReportName1=reportName)?
    ;

reportDescriptionClause
    : globalClause   // §2023:13.18.27 — the ONE GLOBAL clause rule (CobolData.g4; kb/Work PB2724)
    | reportCodeClause
    | reportControlClause
    | reportPageClause
    ;

// CODE IS { literal-1 | identifier-1 } (§2023:13.18.12.2) — the characters written at the start of every line of the report;
// identifier-1 "is evaluated at the start of the processing for each body group" (§2023:13.18.12.4 GR3): a sending operand.
reportCodeClause
    : CODE IS? sendingOperand
    ;

// {CONTROL IS | CONTROLS ARE} {FINAL | data-name}... (§2023:13.18.16) — the control hierarchy (major→minor).
// ⛔ THE SYNONYMS ARE WRITTEN INTERCHANGEABLY (kb/Work PB7608). §2023:13.18.16.3 SR1 (§2002:13.16.15.2 SR1): "CONTROL and
// CONTROLS are synonyms", and §2023:5.3.2 (§2002:5.2.1): synonymous words "may be written interchangeably and have the
// same meaning", so either word may stand in either alternative of the brace: CONTROL ARE and CONTROLS IS are legal from
// COBOL-2002. ANSI X3.23-1985 prints the same brace with no synonym rule, so there the brace is closed: the two crossed
// spellings are introduction-gated post-bind by VersionConformancePass ParseArm.VisitReportControlClause.
reportControlClause
    // §2023:13.18.16.2 prints `FINAL [ data-name-1 ] …`: FINAL once, first. The binder refuses a FINAL written again or
    // after a data-name (COBOL2421), and the grammar audit reports it as DECIDED (kb/Work PB2024):
    // audit:repeated-word FINAL decided-by ReportSectionBinder.BindReportDescriptionClauses
    : (CONTROL | CONTROLS) (IS | ARE)? (FINAL | refDataReference1=dataReference)+
    ;

// PAGE [LIMIT IS | LIMITS ARE] { integer-1 | [integer-1 {LINE | LINES}] [integer-2 {COLS | COLUMNS}] }
//      [HEADING IS integer-3] [FIRST {DETAIL | DE} IS integer-4] [LAST {CONTROL HEADING | CH} IS integer-5]
//      [LAST {DETAIL | DE} IS integer-6] [FOOTING IS integer-7]    (§2023:13.18.39.2, the PDF diagram rendered)
// The brace group is a CHOICE between integer-1 alone and the two optional brackets: so the LINE/LINES word belongs
// with integer-1 (it cannot follow an integer-1 that is followed by integer-2), and integer-2 may stand alone — the
// three alternatives below are exactly those shapes, and SR2's "either integer-1 or integer-2 or both" is the
// grammar's own (an empty brace group has no alternative). SR3 — the five trailing phrases "may be specified only
// if integer-1 is specified" — is a bind-time rule (COBOL2709), because the grammar cannot see which
// alternative preceded a repeated phrase list without duplicating it.
// ⛔ ALL FOUR WORDS OF `[ LIMIT IS | LIMITS ARE ]` ARE OPTIONAL WORDS (kb/Work PB3751). On the printed format
// (PDF p468 / folio 438) only PAGE carries an underline, and §2023:8.3.2.4.3 makes each un-underlined uppercase word
// one that "may be specified at the user's option", so a chosen alternative may drop either of its words:
// `PAGE IS 60`, `PAGE LIMIT 60` and `PAGE ARE 60` are conforming source. The rule demanded LIMIT before IS and
// LIMITS before ARE — the words of an optional GROUP written as required inside it, the shape the optional-word
// audit judges as a unit of its own since kb/Work PB715. GnuCOBOL demands LIMIT too; the printed page controls
// (CLAUDE.md rule 1). A word of one alternative never joins the other's (`PAGE LIMIT ARE` stays refused).
reportPageClause
    // §2023:13.18.39.3 SR4 frees the ORDER of the five trailing phrases, so `reportPageSubclause*` spells any order; each is
    // still a bracket with no ellipsis, written once, which the binder enforces (COBOL2423, UnrepeatedElements). The
    // grammar audit reads the next line and reports the phrases' words as DECIDED (kb/Work PB2024):
    // audit:repeated-word HEADING FIRST DETAIL DE LAST CONTROL CH FOOTING decided-by ReportSectionBinder.BindReportDescriptionClauses
    : PAGE (LIMIT IS? | IS | LIMITS ARE? | ARE)?
      ( refIntegerOperand1=integerOperand (LINE | LINES) reportPageWidth?
      | refIntegerOperand2=integerOperand
      | reportPageWidth )
      reportPageSubclause*
    ;

// integer-2 {COLS | COLUMNS} — the page width (§2023:13.18.39.4 GR2b).
reportPageWidth
    : refIntegerOperand1=integerOperand (COLS | COLUMNS)
    ;

// The five trailing phrases, each its own bracket with no ellipsis (SR4 gives the order licence; §2023:5.2.7 the
// at-most-once). SR1: FIRST DE = FIRST DETAIL, LAST CH = LAST CONTROL HEADING, LAST DE = LAST DETAIL.
// ⚠ HEADING is a terminal of TWO alternatives (the HEADING phrase and LAST CONTROL HEADING): a reader classifies
// a phrase by ReportSectionBinder.PagePhraseOf (its first token and the one after it), never by `HEADING()`.
reportPageSubclause
    : HEADING IS? refIntegerOperand1=integerOperand
    | FIRST (DETAIL | DE) IS? refIntegerOperand2=integerOperand
    | LAST (CONTROL HEADING | CH) IS? refIntegerOperand3=integerOperand
    | LAST (DETAIL | DE) IS? refIntegerOperand4=integerOperand
    | FOOTING IS? refIntegerOperand5=integerOperand
    ;

// ==========================================
// REPORT GROUP DESCRIPTION ENTRY (§2023:13.15)
// ==========================================

// level-number [entry-name-clause] [clause]... .  (§2023:13.15.2). The entry-name clause is §2023:13.18.20, THE SAME RULE
// as the data description entry's: data-name-1 or FILLER (§2023:13.18.20.3 SR3 — "either data-name-1 or FILLER shall
// be specified" in a data description entry or a report group description entry; §2023:13.18.20.4 GR1 — "The word
// FILLER may be used to name a data, report, or screen item"). The report arm reads `dataName` rather than a
// hand-written name rule of its own (kb/Work PB1226/PB1287): two arms with two name lists is the shape in which
// one of them forgets FILLER, and one entry-name rule makes the next word it admits automatic here too.
// DataBinder reads the name through CstExtensions.NameOrNull (null for the omitted and the FILLER forms).
// ⛔ THE ENTRY-NAME SLOT YIELDS TO THE CLAUSE A RESERVED WORD BEGINS, HERE AS IN THE DATA DESCRIPTION ENTRY (kb/Work PB4889,
// PB845). §2023:13.15.2 prints `[ USAGE IS ] { DISPLAY | NATIONAL }`, so `10 NATIONAL COLUMN 1 PIC N(3) VALUE N"ABC".` is a
// conforming unnamed USAGE NATIONAL item wherever §2023:8.9 reserves NATIONAL. The name slot admits a reservation-gated word
// (dataName's reservedGatedWord), so without the predicate ANTLR took the name and the funnel's COBOL0901 refused legal
// source. entryNameHere asks the grammar whether the entry's clauses read the rest of the entry, which is why the clause
// list is its own rule (reportGroupBody, the probe's rule, followed by the period alone: ReadingParsesFollowDriftTests).
reportGroupEntry
    : levelNumber ({Readings.entryNameHere(RULE_reportGroupBody)}? defDataName1=dataName)? reportGroupBody DOT
    ;

reportGroupBody
    : reportGroupClause*
    ;

reportGroupClause
    : reportTypeClause
    | reportLineClause
    | reportNextGroupClause
    | reportColumnClause
    | reportSourceClause
    | reportSumClause
    | reportGroupIndicateClause
    | reportPresentWhenClause
    | reportVaryingClause
    | pictureClause
    | usageClause
    | signClause
    | justifiedClause
    | blankWhenZeroClause
    | occursClause
    | valueClause
    ;

// TYPE IS {REPORT HEADING|RH | PAGE HEADING|PH | CONTROL HEADING|CH [FINAL|data] | DETAIL|DE |
//          CONTROL FOOTING|CF [FINAL|data] | PAGE FOOTING|PF | REPORT FOOTING|RF}  (§2023:13.18.57)
reportTypeClause
    : TYPE IS? reportGroupType
    ;

reportGroupType
    : (REPORT HEADING | RH)
    | (PAGE HEADING | PH)
    | (CONTROL HEADING | CH) (reportControlName (OR PAGE)?)?
    | (DETAIL | DE)
    | (CONTROL FOOTING | CF) reportControlName?
    | (PAGE FOOTING | PF)
    | (REPORT FOOTING | RF)
    ;

// §2023:13.18.57.2 Format 2, rendered: `{CONTROL HEADING | CH} [ [ON | FOR] {data-name-1 | FINAL} [OR PAGE] ]` and
// `{CONTROL FOOTING | CF} [ [ON | FOR] {data-name-2 | FINAL} ]` — ON and FOR are not underlined (optional words,
// §2023:5.2.3), the whole operand phrase is ONE optional bracket (so OR PAGE needs a control operand; SR11's omission is
// of the operand), and OR PAGE exists on the heading only. The group kind is read by GroupKindOf from the phrase's
// FIRST token: `PAGE` is also a terminal of OR PAGE, so a reader keyed on PAGE() would take a control heading for a
// page heading.
reportControlName
    : (ON | FOR)? (FINAL | refDataReference1=dataReference)
    ;

// {LINE NUMBER IS | LINE NUMBERS ARE | LINES ARE} {integer-1 [ON NEXT PAGE] | {PLUS|+} integer-2 | ON NEXT PAGE}...
// (§2023:13.18.35.2 Format 1, the PDF diagram rendered). ⛔ THE KEYWORD PREFIX IS A CLOSED THREE-WAY BRACE OVER THE
// NUMBER WORDS, NOT A CROSS PRODUCT (kb/Work PB1221): NUMBER / NUMBERS / IS / ARE are underlined in no alternative, so
// §2023:5.2.6.3 admits [NUMBER] [IS], [NUMBERS] [ARE] and [ARE] after the spelling, and never NUMBER with ARE or NUMBERS
// with IS. ⛔ BUT LINE AND LINES ARE WRITTEN INTERCHANGEABLY (kb/Work PB7608): §2023:13.18.35.3 SR2 (§2002:13.16.33.2 SR2)
// "LINE and LINES are synonyms", and §2023:5.3.2 (§2002:5.2.1) makes synonymous words ones that "may be written
// interchangeably and have the same meaning", so either spelling opens any of the three alternatives: `LINES NUMBER IS 3`,
// `LINES IS 3` and `LINES NUMBERS ARE 3` are legal, `LINE NUMBER ARE 3` and `LINE NUMBERS IS 3` are not. The spelling is
// factored so that `LINE` alone, which every alternative admits, has ONE parse. The multi-operand form (a "multiple LINE
// clause", §2023:13.18.35.3 SR10) and the LINES/NUMBERS/ARE spellings are COBOL-2002 — introduction-gated post-bind by
// VersionConformancePass ParseArm.VisitReportLineClause.
reportLineClause
    : (LINE | LINES) (NUMBERS ARE? | ARE | NUMBER? IS?) reportLineOperand+
    ;

reportLineOperand
    : reportRelativeSign refIntegerOperand1=integerOperand
    | refIntegerOperand2=integerOperand (ON? NEXT PAGE)?
    | ON? NEXT PAGE
    ;

// ⛔ THE ONE SPELLING OF A REPORT-WRITER RELATIVE OPERAND (kb/Work PB951). The same sentence is printed at three
// clauses — ISO §2023:13.18.35.3 SR1 (LINE), §2023:13.18.14.3 SR2 (COLUMN) and §2023:13.18.37.3 SR2 (NEXT GROUP): "PLUS and + are
// synonyms." — and each general format prints the pair as a nested brace (PDF pp. 386/420/427, rendered). The three
// productions each wrote the WORD alone, so `LINE + 1` was a bare COBOL0001; one fragment referenced by every
// relative operand makes the next clause that takes one unable to regress to a single spelling
// (GrammarRelativeSignDriftTests pins it). PLUSWORD is the reserved word PLUS, PLUS the '+' symbol (CobolLexer.g4).
reportRelativeSign
    : PLUSWORD
    | PLUS
    ;

// NEXT GROUP IS {integer-1 | {PLUS|+} integer-2 | NEXT PAGE [WITH RESET]}  (§2023:13.18.37.2, PDF p427 rendered — both
// the outer and the inner delimiters are braces). Bound by ReportSectionBinder BindNextGroupClauses (kb/Work PB957).
reportNextGroupClause
    : NEXT GROUP IS? (reportRelativeSign refIntegerOperand1=integerOperand | refIntegerOperand2=integerOperand | NEXT PAGE (WITH? RESET)?)
    ;

// {COLUMN NUMBER | COLUMN NUMBERS | COLUMNS | COL NUMBER | COL NUMBERS | COLS} {LEFT|CENTER|RIGHT} [IS|ARE]
//     {integer-1 | {PLUS|+} integer-2}...  (§2023:13.18.14.2 Format 1, the PDF diagram rendered)
// ⛔ THE KEYWORD PREFIX IS CLOSED, NOT A CROSS PRODUCT (kb/Work PB1221). §2023:13.18.14.3 SR1 (§2002:13.16.14.2 SR1):
// "COLUMN, COL, COLUMNS, and COLS are synonyms", which §2023:5.3.2 (§2002:5.2.1) lets "be written interchangeably"
// (kb/Work PB7608), so any of the four words opens any alternative of the spelling brace: the word, then NUMBER,
// NUMBERS or neither (NUMBER and NUMBERS are not underlined). SR4 ("The keyword ARE may be specified only if COLUMNS,
// COLS, or NUMBERS is specified") with SR5 ("The keyword IS shall not be specified if COLUMNS, COLS, or NUMBERS is
// specified") splits the [IS|ARE] bracket by what was written: a SINGULAR prefix (COLUMN or COL, NUMBER optional)
// takes only IS, a PLURAL one (a NUMBERS, or COLUMNS or COLS with NUMBER, NUMBERS or neither) only ARE. The two
// alternatives below are those two halves, so the parser refuses `COLUMN ARE 5`, `COLUMNS IS 5`, `COLS NUMBER IS 5`
// and every other shape SR4/SR5 exclude, instead of an over-accepting (COLUMN | COLUMNS | COL | COLS)
// (NUMBER | NUMBERS)? … (IS | ARE)? that compiled them all. The alignment word sits between the spelling and IS/ARE,
// which is why the split is two whole alternatives rather than a pairing of adjacent words.
// ⛔ THE ALIGNMENT BRACE IS OPTIONAL HERE although the diagram prints it as a brace: §2023:13.18.14.3 SR9 — "If any of the
// operands is absolute and neither LEFT, CENTER, nor RIGHT is specified, LEFT is assumed" — licenses its omission,
// and `COLUMN 5` is the form every report program writes. The phrase is once per clause (the ellipsis closes only the
// operand brace); SR9's "all the operands shall be absolute" is bound, not parsed (ReportSectionBinder, kb/Work
// PB1220). The multi-operand form (a "multiple COLUMN clause", §2023:13.18.14.3 SR10), the relative PLUS operand, the
// COL/COLS/COLUMNS/NUMBERS/ARE spellings and the alignment phrase are COBOL-2002 — introduction-gated post-bind by
// VersionConformancePass ParseArm.VisitReportColumnClause.
reportColumnClause
    : ( ((COLUMN | COL) NUMBERS | (COLUMNS | COLS) (NUMBER | NUMBERS)?) reportColumnAlignment? ARE?
      | (COLUMN | COL) NUMBER? reportColumnAlignment? IS?
      ) reportColumnOperand+
    ;

// {LEFT | CENTER | RIGHT} — the COLUMN clause's alignment word (§2023:13.18.14.4 GR6), its own rule so that both halves of
// the closed keyword prefix above read ONE spelling of it.
reportColumnAlignment
    : LEFT
    | CENTER
    | RIGHT
    ;

reportColumnOperand
    : reportRelativeSign? refIntegerOperand1=integerOperand
    ;

// {SOURCE IS | SOURCES ARE} {identifier-1 | arithmetic-expression-1}... [rounded-phrase]  (§2023:13.18.53.2)
// ⛔ THE KEYWORD PREFIX IS THE PRINTED TWO-WAY BRACE, NOT A CROSS PRODUCT (kb/Work PB1221's sibling sweep): SOURCE
// pairs with IS and SOURCES with ARE (IS and ARE not underlined, so each is optional within its alternative), so
// {SOURCE IS | SOURCES ARE}: §2023:13.18.53.3 SR1 (§2002:13.16.51.2 SR1) "SOURCE and SOURCES are synonyms", written
// interchangeably (§2023:5.3.2; kb/Work PB7608), so `SOURCE ARE X` and `SOURCES IS X` are legal, as CONTROL ARE and
// CONTROLS IS are above; both are COBOL-2002 spellings (SOURCES and ARE are gated below 2002).
// THE OPERAND LIST IS PLURAL BY DESIGN (kb/Work PB506). §2023:13.18.53.2's ellipsis follows the
// `{ identifier-1 / arithmetic-expression-1 }` brace pair, so the clause takes one or MORE operands, and
// §2023:13.18.53.3 SR6 confines the multi-operand form to a repeating entry — the VALUE clause's §2023:13.18.63.3 SR35
// written a second time for SOURCE, with §2023:13.18.53.4 GR4 the twin of §2023:13.18.63.4 GR23. SOURCES/ARE are the
// 2002 spellings (§2023:13.18.53.3 SR1 — SOURCE and SOURCES are synonyms); the multi-operand form and the plural
// spellings are introduction-gated post-bind by VersionConformancePass ParseArm.VisitReportSourceClause.
// What stops the greedy operand list is the §2023:8.9 reservation gate on cobolWord (the PB792 argument): every
// clause that can follow opens with a reserved word.
// The operand is `reportValueOperand` — identifier-1 AND arithmetic-expression-1, one production (kb/Work
// PB852). The `[ rounded-phrase ]` closing the general format sits OUTSIDE the ellipsis (PDF p485 rendered), so
// ONE phrase governs the whole clause; §2023:13.18.53.3 SR5 then makes a ROUNDED identifier an arithmetic-expression
// and §2023:13.18.53.4 GR2 gives it the implicit COMPUTE.
reportSourceClause
    : (SOURCE | SOURCES) (IS | ARE)? reportValueOperand+ roundedPhrase?
    ;

// ⛔ THE ONE OPERAND OF A REPORT VALUE CLAUSE (kb/Work PB852 × PB883). §2023:13.18.53.2 (SOURCE) and §2023:13.18.54.2
// (SUM) print the SAME operand brace — `{ identifier-1 | arithmetic-expression-1 }`, SUM adding `data-name-1`,
// which is an identifier too — so both clauses reference ONE production and a second copy cannot drift from it.
// §2023:8.4.3.1.2 Format 2 makes an identifier a primary of an arithmetic expression, so `arithmeticExpression`
// admits the identifier form as its degenerate case and the BINDER classifies which form was written (a tree
// that is exactly one `dataReference` is identifier-1 / data-name-1; anything else is arithmetic-expression-1).
// That is also the standard's own reading: SR5 says an identifier written WITH the ROUNDED phrase "is
// considered to be an arithmetic-expression".
// ⚠ The operand list is separated by nothing but a space, so a written operator BINDS (the `(addOp
// multiplicativeExpression)*` loop is greedy): `SOURCES ARE A + B` is ONE operand. §2023:13.18.53.3 SR7 is what makes
// that unambiguous — with more than one operand and any of them an expression, "each operand shall be enclosed
// in parentheses" — and the binder ENFORCES it (COBOL2142) rather than inferring it from this shape.
// What stops the greedy list is unchanged: the §2023:8.9 reservation gate on cobolWord (the PB792 argument) — every
// clause that can follow opens with a reserved word, and so does ROUNDED.
reportValueOperand
    : arithmeticExpression
    ;

// SUM OF {data-name-1|identifier-1|arithmetic-expression-1}... [UPON data-name-2...]
//   [RESET ON {FINAL|data-name-3}] [rounded-phrase]   (§2023:13.18.54.2)
// `OF` is an OPTIONAL word: the printed general format (§2023:13.18.54.2, PDF p487 rendered) underlines SUM, UPON,
// RESET and FINAL and leaves OF and ON plain, and §2023:8.3.2.4.3 makes an un-underlined uppercase word optional.
// Without it `SUM OF WS-A` — conforming source — was a raw COBOL0001 parse error (kb/Work PB482).
// The addend is `reportValueOperand`, the SAME production SOURCE uses: §2023:13.18.54.3 SR1 — "Each data-name-1,
// identifier-1 or arithmetic-expression-1 is an addend" — and §2023:13.18.54.4 GR3 gives an expression addend the
// COMPUTE-with-ON-SIZE-ERROR accumulation (kb/Work PB883). ⛔ THE RESET GROUP AND THE ROUNDED-PHRASE SIT OUTSIDE
// THE REPEATED `SUM … [UPON …]` GROUP (§2023:13.18.54.2, PDF p487 rendered: "the large outer brace closes immediately
// after the UPON phrase — the trailing ellipsis repeats only the SUM OF … [ UPON … ] group"), so the grammar says
// exactly that and no more (kb/Work PB1295): the repeated `reportSumGroup`, then at most one RESET and at most one
// rounded-phrase for the whole clause. A phrase written BETWEEN two SUM groups ends the clause, so the second group
// is a SECOND `reportSumClause` in the entry, which the binder refuses (a SUM clause is written once, SR1's "whole
// clause"). Before this the two phrases hung on EACH group and the binder could only count them.
reportSumClause
    : reportSumGroup+ reportSumReset? roundedPhrase?
    ;

reportSumGroup
    : SUM OF? reportValueOperand (COMMA? reportValueOperand)*
      (UPON refDataReference1=dataReference (COMMA? refDataReference2=dataReference)*)?
    ;
// ⛔ `sumOperand : dataReference (OF reportName)?` IS GONE, and this comment stands where it was so the trailing
// qualifier is not re-added. It was DEAD: `dataReference`'s own `dataReferenceSuffix*` swallows `OF word` as an
// ordinary qualification before the optional tail is ever tried, the binder read only `op.dataReference()`, and
// §2023:13.18.54.2's general format prints no qualifier on the addend at all. A cross-report addend's report-name
// qualifier is recognised where it is resolved (ReportSectionBinder ResolveSumAddend, SR4 g).

reportSumReset
    : RESET ON? (FINAL | refDataReference1=dataReference)
    ;

// GROUP INDICATE  (§2023:13.18.28) — print this field only on the first
// detail of a page or after a control break.
reportGroupIndicateClause
    : GROUP INDICATE?
    ;

// PRESENT WHEN condition-1  (§2023:13.18.41 Format 1, COBOL-2002) — the entry (and its subordinates) is processed
// only when the condition is true at group-presentation time. Introduction-gated post-bind by
// VersionConformancePass ParseArm.VisitReportPresentWhenClause.
reportPresentWhenClause
    : PRESENT WHEN condition
    ;

// VARYING {data-name-1 [FROM arith-1] [BY arith-2]}...  (§2023:13.18.64, COBOL-2002) — per-repetition counters for a
// repeating report entry (a multiple LINE/COLUMN clause or a report-group OCCURS, §2023:13.18.64.3 SR1).
// Introduction-gated post-bind by VersionConformancePass ParseArm.VisitReportVaryingClause.
reportVaryingClause
    : VARYING defReportVaryingSpec1=reportVaryingSpec+
    ;

reportVaryingSpec
    : defCobolWord1=cobolWord (FROM arithmeticExpression)? (BY arithmeticExpression)?
    ;

// ==========================================
// REPORT WRITER PROCEDURE-DIVISION VERBS (§2023:14.9.x)
// ==========================================

// INITIATE report-name... (§2023:14.9.21) — begin report processing: reset LINE-COUNTER/PAGE-COUNTER + SUM counters.
initiateStatement
    : INITIATE refReportName1=reportName+
    ;

// GENERATE {data-name-1 | report-name-1} (§2023:14.9.16.2) — produce a detail line (or summary reporting).
// The operand is a detail report-group name (SR1, detail reporting) or a report-name (SR2, summary
// reporting); the binder distinguishes by resolving the name against the report model. SR1's second sentence
// — "It may be qualified by a report-name" — is why the operand is a `reportGroupReference` and not a bare
// `reportName`: `GENERATE DET-A OF R-B` is legal COBOL and used to be COBOL0001 (kb/Work PB365). A qualified
// operand can only be the data-name form (a report-name has no qualifier), which the binder relies on.
generateStatement
    : GENERATE refReportGroupReference1=reportGroupReference
    ;

// TERMINATE report-name... (§2023:14.9.46) — end report processing: produce final CONTROL/REPORT FOOTINGs.
terminateStatement
    : TERMINATE refReportName1=reportName+
    ;

// SUPPRESS PRINTING (§2023:14.9.45) — inhibit printing of a report group for the current instance. The statement
// carries no operand (the single fixed form); §2023:14.9.45.3 SR1 restricts it to a USE BEFORE REPORTING procedure,
// and §2023:14.9.45.4 GR1 fixes the affected group as the one that USE procedure names — both enforced at BIND time
// (the superset grammar admits the verb anywhere; BindSuppress resolves the lexically-enclosing declarative).
// ISO 5.2.3: measured on page 795, SUPPRESS carries an underline rule (45.3 pt) and PRINTING carries NONE, so
// PRINTING is an OPTIONAL WORD and a bare `SUPPRESS` conforms.
suppressStatement
    : SUPPRESS PRINTING?
    ;
