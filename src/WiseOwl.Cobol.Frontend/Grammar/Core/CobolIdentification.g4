// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// The IDENTIFICATION DIVISION: "The identification division identifies the program, function, class,
// factory object, object, method, or interface" (§2023:11.1). Its header, the PROGRAM-ID and FUNCTION-ID
// paragraphs, the OPTIONS paragraph and the obsolete comment-entry paragraphs; the class, factory, object,
// interface and method paragraphs are the OO facility's (CobolOO.g4).
// Imported by CobolParserCore.g4. A rule lives in the fragment of the clause or statement whose general format
// defines it (DESIGN-architecture-review §8.4; kb/Work PB2410), so the clause → rule address of the
// spec-grammar-conformance audit is the clause → fragment layout of these files.

parser grammar CobolIdentification;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// IDENTIFICATION DIVISION
// ==========================================

// ISO §2023:11.2.1 prints the division header in BRACKETS — `[ IDENTIFICATION DIVISION. ]` (RENDERED, PDF p293 /
// folio 263) — so a program or function source unit may open directly on its PROGRAM-ID / FUNCTION-ID paragraph,
// exactly as the class, factory, object, interface and method units (Core/CobolOO.g4) already do. X3.23-1985
// REQUIRED the header, so the header-less form is a 2002 relaxation, gated on recognition
// (VersionConformancePass ParseArm.VisitIdentificationDivision, identification-header-optional-2002; kb/Work
// PB829 — `PROGRAM-ID. X.` as a unit's first line was `COBOL0001: unexpected 'PROGRAM-ID'` at every edition).
// Position-safe: PROGRAM-ID and FUNCTION-ID are reserved tokens that open no other construct, so the optional
// header cannot let a unit boundary be mistaken for anything inside the preceding unit.
identificationDivision
    : (IDENTIFICATION DIVISION DOT)? identificationBody
    ;

identificationBody
    : programIdParagraph identificationParagraph*
    | functionIdParagraph identificationParagraph*
    ;

// FUNCTION-ID paragraph (COBOL-2002 user-defined function, ISO §2023:11.5). The function unit is otherwise an
// ordinary source unit (its own ENVIRONMENT/DATA/PROCEDURE DIVISION USING…RETURNING) and is compiled as a
// callable program named after the function; a FUNCTION user-name(args) reference lowers onto it (M2-UDF-1,
// DEVLOG 615). Format 2 — `IS PROTOTYPE` (ISO §2023:11.5 :13127 / §2023:10.6) — is a signature-only prototype unit
// (LINKAGE-only data + a header-only procedure division, §2023:10.6.2 SR4): it registers a signature but emits NO
// body, so a caller resolves a separately-compiled definition across the run unit (M2-UDF-3). The optional tail
// starts with a unique leading token, so it changes no other parse; it is gated 2002+.
functionIdParagraph
    : FUNCTION_ID DOT defProgramName1=programName externalizedNamePhrase? prototypePhrase? DOT  // [AS literal-1] rides BOTH formats (ISO §2023:11.5.2 F1/F2 print it between the name and IS PROTOTYPE); IS PROTOTYPE introduction-gated by VersionConformancePass ParseArm.VisitPrototypePhrase (kb/Work PB894); position-safe (dedicated tail, programName consumes a bare name)
    ;

// ------------------------------------------
// The AS externalized-name phrase
// ------------------------------------------

// ISO §2023:8.3.2.2, last paragraph: "For any externalized user-defined words for which the AS phrase is specified,
// the content of the literal specified in that AS phrase is a name that is externalized to the operating
// environment. The implementor defines the formation and mapping rules of these names." ONE rule for the ONE
// phrase, because the standard prints the identical `[ AS literal-n ]` on every surface that declares or names
// an externalized entity:
//   the PROGRAM-ID paragraph §2023:11.10.2 (Formats 1 and 2) · the FUNCTION-ID paragraph §2023:11.5.2 (Formats 1 and
//   2) · the CLASS-ID paragraph §2023:11.3.2 · the INTERFACE-ID paragraph §2023:11.6.2 · the METHOD-ID paragraph
//   §2023:11.7.2 · the REPOSITORY paragraph's class-, interface-, program-, property- and user-defined-function
//   specifiers §2023:12.3.8.2 (kb/Work PB237, PB974) · the EXTERNAL clause of a file description entry §2023:13.4.5.2 and
//   of a data description entry §2023:13.18.22.2 (kb/Work PB511).
// `literal` is deliberately wide here; each paragraph's own syntax rule (PROGRAM-ID §2023:11.10.3 SR1,
// FUNCTION-ID §2023:11.5.3 SR1, CLASS-ID §2023:11.3.3 SR1, INTERFACE-ID §2023:11.6.3 SR1, METHOD-ID §2023:11.7.3 SR1 and the
// REPOSITORY paragraph §2023:12.3.8.3 SR2 — the same sentence six times) narrows it at BIND time through the
// single screen `ExternalizedName.Screen`, matching the cancelTarget/callTarget discipline. The COBOL-2002
// introduction is gated post-parse by VersionConformancePass ParseArm.VisitExternalizedNamePhrase
// (externalized-name-as-2002) — a below-2002 use names its edition instead of drawing a bare syntax error.
// The WORD alternative is a constant-name (kb/Work PB2588): ISO §2023:13.10.3 SR2 — "constant-name-1 may be used
// anywhere that a format specifies a literal of the class and category of constant-name-1" — puts one in every
// AS literal position, and the constant entry stands later, in the DATA DIVISION, so the parser cannot tell it
// from any other word. The operand is exactly one token after AS, so the alternative is unambiguous; the ONE
// screen decides what the word names (`ExternalizedName.Screen` over the phrase, through the constant reading its
// caller hands it — `DataBinder.ReadConstant` inside the data bind, `PreBindConstants.Identify` before it).
externalizedNamePhrase
    : AS (literal | nnCobolWord1=cobolWord)
    ;

// ------------------------------------------
// PROGRAM-ID paragraph
// ------------------------------------------

// ISO §2023:11.10.2 Format 1: PROGRAM-ID. program-name-1 [AS literal-1] [IS {COMMON|INITIAL|RECURSIVE}… PROGRAM].
// IS and the trailing PROGRAM are optional noise words around the attribute list (IC401M writes
// `IC401M IS INITIAL.`); the attribute list itself stays required inside the group.
// ⚠ `AS literal-1` is a phrase of its OWN (externalizedNamePhrase), never an attribute: the figure prints
// it POSITIONALLY between program-name-1 and the attribute group, while the attributes are a §2023:5.2.6.4
// choice-indicator group (any order, each at most once). Folding it into programIdAttribute is what produced
// kb/Work PB303's exact inversion — `AS` fell through dataReferenceAttribute → cobolWord, so 2002+ rejected
// it with COBOL0901 (AS is reserved from 2002) while '85 — the ONE edition whose PROGRAM-ID paragraph has
// no AS phrase — accepted it and folded the literal into the program name.
// ⛔ AND §2023:11.10.2 FORMAT 2 (prototype) — `PROGRAM-ID. program-prototype-name-1 [ AS literal-1 ] IS PROTOTYPE .`
// (kb/Work PB894; the §2023:10.6.1 program-prototype source unit prints the same paragraph). It used to be UNWRITABLE:
// this rule offered only the Format-1 attribute group, so `PROGRAM-ID. P IS PROTOTYPE.` drew COBOL0901 on the
// reserved word while the byte-identical FUNCTION-ID tail compiled. The two formats are alternatives — IS
// PROTOTYPE never combines with COMMON / INITIAL / RECURSIVE — and the tail is the ONE `prototypePhrase` both
// paragraphs share, so ProgramIdParagraphBinder.Bind reads one node for either unit kind.
programIdParagraph
    : PROGRAM_ID DOT defProgramName1=programName externalizedNamePhrase? (prototypePhrase | IS? programIdAttributes PROGRAM?)? DOT
    ;

// The `IS PROTOTYPE` tail of §2023:11.10.2 Format 2 and of the FUNCTION-ID paragraph's prototype format — ONE rule for
// the one phrase (IS is not underlined in either printed figure, so it is optional). The COBOL-2002 introductions
// (function-prototype-2002 / program-prototype-2002) are recognition-fired on THIS node by VersionConformancePass
// ParseArm.VisitPrototypePhrase, the parent paragraph picking the row.
prototypePhrase
    : IS? PROTOTYPE
    ;

// §2023:11.10.2 program-name-1 is a user-defined word (§2023:8.3.2.2). The `reservedGatedWord` alternative is the
// DECLARATION home of every reservation-gated word (kb/Work PB693/PB655, the dataName precedent): a gated word
// is never a cobolWord, so without this `PROGRAM-ID. UNLOCK.` at --std 2002 answers a raw COBOL0001 "no
// viable alternative" instead of the targeted COBOL0901 that names §2023:8.9 — and where §2023:8.9 leaves the word
// FREE, this match is the declaration the token-level gate retypes the word for. A retyped word is an
// IDENTIFIER, so the two alternatives never compete for one token.
programName
    : nameCobolWord1=cobolWord
    | nameReservedGatedWord1=reservedGatedWord
    ;

programIdAttributes
    : programIdAttribute+
    ;

// The §2023:11.10.2 Format 1 attribute group ONLY. `literalAttribute` / `dataReferenceAttribute` (a bare
// STRINGLIT / INTEGERLIT / cobolWord sink) were DELETED with PB303: no clause of §2023:11.10.2 admits either,
// nothing but MakeUnit's AS-literal hack ever read them, and the cobolWord arm WAS the accidental '85 accept.
programIdAttribute
    : commonProgramAttribute
    ;

// ⛔ THE ATTRIBUTE ALTERNATIVES ARE EXACTLY §2023:11.10.2 FORMAT 1's: COMMON, INITIAL, RECURSIVE (kb/Work PB1507). A
// GLOBAL alternative used to ride here, which neither the figure nor any edition's PROGRAM-ID paragraph prints
// (GLOBAL is a DATA DESCRIPTION clause, §2023:13.18.27): `PROGRAM-ID. X IS GLOBAL.` compiled and MakeUnit dropped the
// word in silence. The ONLY-ONCE half of the choice indicators (§2023:5.2.6.4) is read in ProgramIdParagraphBinder.Bind
// through ChoiceIndicators.AtMostOnce, as for every other format with such a group.
commonProgramAttribute
    : INITIAL_
    | COMMON
    | RECURSIVE
    ;

// ------------------------------------------
// Other identification paragraphs
// ------------------------------------------

// ⛔ THE §2023:11.2.1 GENERAL FORMAT IS CLOSED (kb/Work PB829; RENDERED from the printed page — PDF p293 / folio 263):
// `[ IDENTIFICATION DIVISION. ]`, then exactly one of the seven source-unit paragraphs (program-id, function-id,
// class-id, factory, object, method-id, interface-id — each matched by its own source-unit rule, not here), then
// `[ options-paragraph ]`. The AUTHOR / INSTALLATION / DATE-WRITTEN / DATE-COMPILED / SECURITY comment-entry
// paragraphs are the COBOL-85 §2023:11.2.1 list, removed at COBOL-2002 (superset-parsed, removal-gated post-bind);
// REMARKS is the COBOL-74 one. ⚠ Their `~DOT+` / `(IDENTIFIER|STRINGLIT)+` bodies are ALSO unbounded token runs
// and are CORRECT: what those removed paragraphs took was a COMMENT-ENTRY — arbitrary text by definition, which
// is why ISO/IEC 1989:2023 defines no syntax for one anywhere. A sink over a COMMENT-ENTRY is right; a sink over
// a CLAUSE or PARAGRAPH LIST is what this last alternative closes. `identificationParagraph*` lets the OPTIONS
// paragraph be written twice where the figure brackets it once: ClosedFormatPass refuses the repeat from the
// ClauseCardinalities row (COBOL2423; kb/Work PB1508 — OptionsBinder read only the first, in silence).
identificationParagraph
    : optionsParagraph
    | authorParagraph
    | installationParagraph
    | dateWrittenParagraph
    | dateCompiledParagraph
    | securityParagraph
    | remarksParagraph
    | unrecognizedClause DOT   // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1971)
    ;

// OPTIONS paragraph (COBOL-2002, ISO §2023:11.9) — fully parsed into a structured clause tree (the model is consumed
// program-wide; see WiseOwl.Cobol.Compiler.Binding.OptionsModel / OptionsBinder). §2023:11.9.2 (RENDERED, PDF p302 / folio 272) prints
// `OPTIONS.`, seven SEPARATE brackets in a fixed sequence, and an independent `[.]` (kb/Work PB1508):
// - ORDER AND REPETITION. Each clause begins with a distinct keyword token, so `optionsClause+` is LL(1)-clean, but it
//   is a SUPERSET: §2023:5.2.1 binds the printed sequence (no §2023:11.9.3 rule frees it) and a bracket admits its clause once.
//   Both halves are read from ONE table row (ClauseCardinalities, OptionsClauseContext → ClosedFormatPass:
//   COBOL2987 out of order, COBOL2423 repeated) — a superset parse with a named diagnostic, never a raw
//   COBOL0307 at the second clause.
// - THE PERIOD. `[.]` is its own bracket, so with no clause it may still be written (`OPTIONS. .`); §2023:11.9.3 SR1
//   ("If any of the clauses are specified, then there shall be a terminating separator period") makes it required
//   once a clause is written. The two alternatives below are exactly those two cases. No clause body contains a
//   period, so the loop ends cleanly at it.
optionsParagraph
    : OPTIONS DOT (optionsClause+ DOT | DOT)?
    ;

optionsClause
    : arithmeticClause
    | defaultRoundedClause
    | entryConventionClause
    | floatBinaryClause
    | floatDecimalClause
    | optionsInitializeClause
    | intermediateRoundingClause
    ;

// §2023:11.9.5 — ARITHMETIC IS {NATIVE | STANDARD-BINARY | STANDARD-DECIMAL}. Bare STANDARD is also accepted (a common
// vendor spelling; the CCVS uses `ARITHMETIC IS STANDARD`).
arithmeticClause
    : ARITHMETIC IS? arithmeticMethod
    ;

arithmeticMethod
    : NATIVE
    | STANDARD_BINARY
    | STANDARD_DECIMAL
    | STANDARD
    ;

// §2023:11.9.6 — DEFAULT ROUNDED MODE IS rounding-mode. Reuses the shared 8-mode roundingModeName.
defaultRoundedClause
    : DEFAULT ROUNDED MODE? IS? roundingModeName
    ;

// ⛔ A GENERAL-FORMAT KEYWORD WITH NO LEXER TOKEN, MATCHED BY TEXT (kb/Work PB764) — the twin of
// `reservedGatedWord`. §2023:5.2.2: "Keywords are reserved words or context-sensitive words … required in order to
// select the functionality associated with that keyword"; §2023:5.2.3 makes the uncapitalized ones optional words. A
// word standing where its own general format prints it is a USE OF that word, never the user-defined word or
// system-name §2023:8.3.2.1 SR1 governs — so a keyword slot may not borrow `cobolWord` (DESIGN-frontend-grammar
// "A KEYWORD SLOT MAY NOT BORROW cobolWord"), whose every occurrence the §2023:8.9 funnel screens as a name.
// Some keywords cannot take a lexer token (LOCALE must stay a bare word inside `LOWER-CASE(x LOCALE …)`, which
// IntrinsicBinder reads by text; the LC_ categories and CLASSIFICATION are §2023:8.10 context-sensitive), so they ride
// this rule instead: IDENTIFIER, never `cobolWord`, so the funnel (`VersionConformancePass.VisitCobolWord`) does
// not meet it BY CONSTRUCTION — no per-slot exemption list exists to forget the next slot. The recognizing
// predicate stays where it always was: at the enclosing clause's left edge (localeClauseAhead,
// classificationAhead, …) for a slot that is ONLY the keyword, or at the left edge of the brace alternative
// (`{wordAhead("NESTED")}? formatWord | cobolWord`) where the general format offers the keyword OR a name.
// A literal-argument predicate, never a rule parameter: a parameterized predicate is context-dependent and ANTLR
// cannot evaluate it while predicting from an enclosing rule (feedback_left_edge_predicates).
// `FormatWordDriftTests` fails when a keyword the parser recognizes by text reaches `cobolWord` instead.
formatWord
    : IDENTIFIER
    ;

// §2023:11.9.7 — ENTRY-CONVENTION IS {COBOL | entry-convention-name}. The value is matched as cobolWord (COBOL or an
// implementor name), text-distinguished in the binder, so COBOL need not be reserved globally.
entryConventionClause
    : ENTRY_CONVENTION IS? nnEntryConventionName1=entryConventionName
    ;

// { COBOL | entry-convention-name-1 } — COBOL is the format's KEYWORD (a formatWord, kb/Work PB764);
// entry-convention-name-1 is a SYSTEM-NAME (§2023:8.3.2.3.1), which §2023:8.3.2.1 SR1 forbids a reserved word to be, so it
// stays a cobolWord the §2023:8.9 funnel screens.
entryConventionName
    : {Words.wordAhead("COBOL")}? formatWord
    | nnCobolWord1=cobolWord
    ;

// §2023:11.9.8 — FLOAT-BINARY [DEFAULT] IS {HIGH-ORDER-LEFT | HIGH-ORDER-RIGHT}.
floatBinaryClause
    : FLOAT_BINARY DEFAULT? IS? endiannessPhrase
    ;

// §2023:11.9.9 — FLOAT-DECIMAL [DEFAULT] IS { | encoding-phrase | endianness-phrase | }: the braces enclose CHOICE
// INDICATORS (printed folio 305, confirmed by figure_geometry.py — kb/Work PB1508), so per §2023:5.2.6.4 at least one
// alternative is written and "The alternatives may be specified in any order". That is exactly the USAGE clause's
// group, so the clause reuses its ONE rule, floatFormatPhrase (Core/CobolData.g4), instead of a second, ORDERED
// copy that refused the legal endianness-first spelling with a raw parse error (the two-arm defect PB174 left:
// it fixed the USAGE arm only). The clause is DECLINED whole — COBOL2424 (OptionsBinder.DeclineFloatDecimal,
// docs/CONFORMANCE.md DOC-A.3-13; kb/Work R43) — so every legal spelling must reach that warning; the `+` is the
// any-order half of the rule, and OptionsBinder refuses an alternative written twice (COBOL2104).
floatDecimalClause
    : FLOAT_DECIMAL DEFAULT? IS? floatFormatPhrase+
    ;

// encodingPhrase / endiannessPhrase are DEFINED in the imported Core/CobolData.g4, beside the USAGE clause that
// is their third citing site (ISO §2023:13.18.60.2) — one rule, one place, reached here through the import merge.

// §2023:11.9.10 — INITIALIZE {ALL | {LOCAL-STORAGE | SCREEN | WORKING-STORAGE}...} [SECTION]
//            TO {BINARY ZEROES | HIGH-VALUES | literal-1 | LOW-VALUES | SPACES}.
// Named distinctly from the PROCEDURE-DIVISION initializeStatement (disjoint parse contexts — no ambiguity).
// ⛔ TO IS AN OPTIONAL WORD (kb/Work PB695, §2023:5.2.3): printed folio 277's underline census for this format is
// exactly {ALL, BINARY, HIGH-VALUES, INITIALIZE, LOCAL-STORAGE, LOW-VALUES, SCREEN, SPACES, WORKING-STORAGE,
// ZEROES} — SECTION and TO are absent from it. SECTION was already relaxed and TO was not, so
// `INITIALIZE ALL SPACES.` was rejected. The fill words are disjoint from the target words, so the omission
// leaves the clause unambiguous.
optionsInitializeClause
    : INITIALIZE optionsInitializeTarget SECTION? TO? refOptionsInitializeFill1=optionsInitializeFill
    ;

optionsInitializeTarget
    : ALL
    | optionsInitializeSection+
    ;

optionsInitializeSection
    : LOCAL_STORAGE
    | SCREEN
    | WORKING_STORAGE
    ;

optionsInitializeFill
    // §2023:11.9.10.2 prints each fill word in ONE spelling — the plural — as a keyword, not as a figurative
    // constant, so no other spelling is admitted (kb/Work PB510; §2023:5.2.2).
    : BINARY ZEROES
    | nnHighValues1=HIGH_VALUES
    | nnLowValues1=LOW_VALUES
    | nnSpaces1=SPACES
    | literal              // literal-1 (one-byte hex-alphanumeric, §2023:11.9.10.3 — checked in the binder)
    // literal-1 spelled as a constant-name (ISO §2023:13.10.3 SR2: a constant-name "may be used anywhere that a format
    // specifies a literal"; kb/Work PB780). One word, so it cannot swallow the next clause's keyword; the binder
    // substitutes the entry's literal (§2023:13.10.4 GR1) and asks SR1 of it.
    | refCobolWord1=cobolWord
    ;

// §2023:11.9.11 — INTERMEDIATE ROUNDING IS {NEAREST-AWAY-FROM-ZERO | NEAREST-EVEN | PROHIBITED | TRUNCATION}. A
// SEPARATE 4-mode rule (NOT roundingModeName) so the grammar enforces §2023:11.9.11's restricted set.
intermediateRoundingClause
    : INTERMEDIATE ROUNDING IS? intermediateRoundingMode
    ;

intermediateRoundingMode
    : NEAREST_AWAY_FROM_ZERO
    | NEAREST_EVEN
    | PROHIBITED
    | TRUNCATION
    ;

// ⛔ THE COMMENT-ENTRY, ONE RULE (kb/Work PB3845). A comment-entry is arbitrary text by definition - ISO/IEC 1989:2023
// defines no syntax for one anywhere - so `~DOT+` is what it means, and it was spelled out six times (once per
// paragraph below, kb/Work PB829). Its words are NOT COBOL words (§2023:8.3.2.1 governs a word of a COBOL program, not
// the text of a comment), so the stage that asks a rule of every word the lexer produced (WordCharacterScreen) finds
// the entry's tokens by this ONE context, and a seventh comment paragraph needs no arm there.
commentEntry
    : ~DOT+
    ;

// AUTHOR.
authorParagraph
    : AUTHOR DOT commentEntry? DOT
    ;


// INSTALLATION.
installationParagraph
    : INSTALLATION DOT commentEntry? DOT
    ;


// DATE-WRITTEN.
dateWrittenParagraph
    : DATE_WRITTEN DOT commentEntry? DOT
    ;


// DATE-COMPILED.
dateCompiledParagraph
    : DATE_COMPILED DOT commentEntry? DOT
    ;


// SECURITY.
securityParagraph
    : SECURITY DOT commentEntry? DOT
    ;


// REMARKS. (in no held edition: §1985:VI.3.2.1.1 prints no REMARKS paragraph, deleted by the CODASYL Journal of
// Development 1968 (§1985:A.2.5). Recognized only so the removal gate refuses it by name at every edition, COBOL0902,
// and --permissive warns instead; kb/Work PB5026.)
// ⛔ THE SIXTH COMMENT-ENTRY BODY, AND IT WAS THE ODD ONE OUT (kb/Work PB829). The five paragraphs above all
// spell their body `~DOT+` with a terminating DOT; this one spelled it `(IDENTIFIER | STRINGLIT)+` with NO
// terminating DOT, so a comment-entry word that happens to be a LEXER TOKEN ended the content early and the
// remainder of the entry fell out of the paragraph. That was invisible only because the §2023:11.2.1 paragraph list
// then ended in a vendor catch-all which swallowed it: `REMARKS. CCVS-STYLE REMARK TEXT.` parsed as the REMARKS
// paragraph "CCVS-STYLE REMARK" plus a generic paragraph "TEXT." — TEXT being a token — and closing that list
// turned the silent mis-parse into a stray paragraph diagnostic beside the edition gate's (VersionMatrixTests
// remarks-removed-85).
// A comment-entry is arbitrary text by definition, which is why ISO/IEC 1989:2023 defines no syntax for one
// anywhere; `~DOT+` is what that means, and it is now ONE rule, `commentEntry`, shared by all six paragraphs (kb/Work PB3845).
remarksParagraph
    : REMARKS DOT commentEntry? DOT
    ;
