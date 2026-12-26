// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// The ENVIRONMENT DIVISION (§2023:12.1: "This division allows specification of the configuration of the compiling
// computer and the object computer"): its header and the configuration section, whose paragraphs are
// SOURCE-COMPUTER, OBJECT-COMPUTER, SPECIAL-NAMES and REPOSITORY (§2023:12.3.1: "the SPECIAL-NAMES
// paragraph, which provides a means for specifying the currency sign" ...), so the SPECIAL-NAMES paragraph
// and all its clauses are here too. The input-output section is the file facility's (CobolIO.g4).
// Imported by CobolParserCore.g4. A rule lives in the fragment of the clause or statement whose general format
// defines it (DESIGN-architecture-review §8.4; kb/Work PB2410), so the clause → rule address of the
// spec-grammar-conformance audit is the clause → fragment layout of these files.

parser grammar CobolEnvironment;

options {
    tokenVocab = CobolLexer;
}


// ==========================================
// ENVIRONMENT DIVISION
// ==========================================

environmentDivision
    : ENVIRONMENT DIVISION DOT
      configurationSection?
      inputOutputSection?
    ;

// ==========================================
// CONFIGURATION SECTION
// ==========================================

configurationSection
    : CONFIGURATION SECTION DOT configurationParagraph*
    ;

// ⛔ THE §2023:12.3.2 GENERAL FORMAT IS CLOSED (kb/Work PB829; RENDERED from the printed page — PDF p313 / folio 283):
// `CONFIGURATION SECTION.` followed by an optional source-computer-paragraph, object-computer-paragraph,
// special-names-paragraph and repository-paragraph — four bracketed paragraphs, and nothing else. The last
// alternative is the error production, NOT a vendor hook (see Core/CobolExpressions.g4#unrecognizedClause); the
// DOT is written HERE because a PARAGRAPH is period-terminated and the shared production is not.
// `configurationParagraph*` is order-free and repeatable, a SUPERSET of the figure's fixed sequence of once-only
// brackets (§2023:5.2.1, §2023:5.2.6.2): ClosedFormatPass narrows it from the ClauseCardinalities row (COBOL2987 out of
// order, COBOL2423 repeated; kb/Work PB1508), as it does the OPTIONS paragraph's clauses.
configurationParagraph
    : sourceComputerParagraph
    | objectComputerParagraph
    | specialNamesParagraph
    | repositoryParagraph
    | unrecognizedClause DOT   // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1971)
    ;

// REPOSITORY paragraph (COBOL-2002, ISO §2023:12.3.8) — declares the program prototypes, function prototypes, classes,
// interfaces and properties a source element references, plus the intrinsic-function-names usable without the word
// FUNCTION. Each entry starts with its specifier keyword, so the rule cannot over-run into the next section.
// ⛔ ONE SEPARATOR PERIOD: §2023:12.3.8.2 prints `REPOSITORY. [ { specifier } … . ]` — the period inside the bracket, once,
// after the last specifier. The `DOT?` after every entry is a PUNCTUATION SUPERSET kept so a period after each entry
// (or none after the last) is refused BY NAME, not as a bare parse error: ClosedFormatPass reads the periods through
// ParagraphPeriods (COBOL3407 / COBOL3408; kb/Work PB2727). It was a silent "period-per-entry style" tolerance.
// ⛔ EVERY SPECIFIER THAT PRINTS `[ AS literal-n ]` CARRIES THE ONE `externalizedNamePhrase` (kb/Work PB974; rendered
// PDF p334-335 / folios 304-305 — AS underlined, the phrase bracketed, after the declared name and BEFORE the class and
// interface specifiers' EXPANDS phrase). §2023:12.3.8.4 GR2: "literal-1, literal-2, literal-3, or literal-5 is the
// externalized name by which the class, interface, function, or program, respectively, is known to the operating
// environment", and the property specifier's literal-4 names the property the declared classes implement. The local
// name stays the word the source element writes; what it RESOLVES to is found by the literal — RepositoryScope
// (class / interface), CompilationGroupBinder.UserFunctionsOf (function), CompilationGroupBinder.ProgramPrototypesOf (program) and
// ReferenceResolver.ResolveObjectProperty (property). The PROGRAM specifier had it alone (kb/Work PB237) and the
// other four refused `CLASS BOXY AS "R11BOX"` with COBOL0901 (AS reserved).
// ⛔ AND THE INTRINSIC SPECIFIER TAKES A LIST: `FUNCTION { intrinsic-function-name-1 } … INTRINSIC` (same page) — one
// name only refused `FUNCTION PI E INTRINSIC` (COBOL0307). The user-defined-function specifier is the one-name form
// WITHOUT INTRINSIC; ALL(*) tells the two apart on the trailing INTRINSIC keyword.
repositoryParagraph
    : REPOSITORY DOT (repositoryEntry DOT?)*
    ;

repositoryEntry
    : FUNCTION ALL INTRINSIC
    | FUNCTION ({!EditionWords.keywordContinuesHere()}? nnFunctionName1=functionName)+ INTRINSIC
    | FUNCTION defFunctionName1=functionName externalizedNamePhrase?   // §2023:12.3.8.2 user-defined-function-specifier [AS literal-5]
    | CLASS defClassName1=className externalizedNamePhrase? nnExpandsPhrase1=expandsPhrase?   // OO (2002): CLASS class-name [AS literal-1] [EXPANDS …] — introduction-gated post-bind by VersionConformancePass ParseArm.VisitRepositoryEntry (rearch 14g.5); className rule in Core/CobolOO.g4
    | INTERFACE defInterfaceName1=interfaceName { Declared.declareInterfaceName(TokenStream.LT(-1)); } externalizedNamePhrase? nnExpandsPhrase2=expandsPhrase?   // OO (2002): the interface specifier [AS literal-2] — introduction-gated post-bind by VersionConformancePass ParseArm.VisitRepositoryEntry (rearch 14g.5); position-safe (entry-leading keyword in a closed alt set)
    | PROGRAM defProgramPrototypeName1=programPrototypeName externalizedNamePhrase?   // §2023:12.3.8.2 program-specifier (2002) — kb/Work PB237; introduction-gated post-bind by VersionConformancePass ParseArm.VisitRepositoryEntry; position-safe (entry-leading keyword in a closed alt set — no configuration paragraph, section header or division header begins with the PROGRAM token)
    | PROPERTY defPropertyName1=propertyName externalizedNamePhrase?     // OO (2002): the property specifier [AS literal-4] — introduction-gated post-bind by VersionConformancePass ParseArm.VisitRepositoryEntry (rearch 14g.5); position-safe (§2023:8.4.3.9.3 SR1)
    ;

// §2023:12.3.8.2 class-specifier / interface-specifier `[ EXPANDS object-class-name-2 USING { object-class-name-3 |
// interface-name-1 } … ]` (the interface twin: interface-name-3 USING { object-class-name-4 | interface-name-4 } …)
// — the EXPANSION of a parameterized class or interface (§2023:12.3.8.4 GR5/GR8, §2023:9.3.12/§2023:9.3.13; kb/Work PB759).
// EXPANDS is a §2023:8.10 CONTEXT-SENSITIVE word ("class-specifier and interface-specifier of the REPOSITORY
// paragraph"), never reserved, so it is read by TEXT at the left edge (expandsAhead) rather than tokenized — the
// LOCALE / STEP discipline. The phrase is its own rule so `repositoryEntry.className()` stays the ONE declared
// name RepositoryScope collects: the parameterized name and the actuals are REFERENCES, each of which §2023:12.3.8.3
// SR4/SR7 requires to be declared by its own specifier in the same paragraph. The specifier itself is already
// introduction-gated (RepositoryClass2002 / RepositoryInterface2002), so the phrase needs no gate of its own.
expandsPhrase
    : {Lookahead.expandsAhead()}? nnCobolWord1=cobolWord refExpandsTarget1=expandsTarget USING refExpandsActual1=expandsActual+
    ;

expandsTarget
    : nameCobolWord1=cobolWord
    ;

expandsActual
    : nameCobolWord1=cobolWord
    ;

// §2023:12.3.8.2 program-specifier: `PROGRAM program-prototype-name-1 [ AS literal-3 ]` (PDF page 334 rendered — PROGRAM
// and AS underlined, the AS phrase bracketed). program-prototype-name-1 is a user-defined word (§2023:8.4.6.8), so it
// rides `cobolWord` like every sibling name rule; literal-3's §2023:12.3.8.3 SR2 class screen (alphanumeric or national,
// not a figurative constant, not zero-length) is a BIND-time narrowing of the deliberately wide `literal`, matching
// the cancelTarget/callTarget discipline. The phrase itself is the SHARED `externalizedNamePhrase` above.
programPrototypeName
    : nameCobolWord1=cobolWord
    ;

// SOURCE-COMPUTER. [computer-name-1] . (ISO §2023:12.3.5.2 — computer-name-1 is OPTIONAL; §2023:12.3.5.3 SR1: without it the
// second period may be omitted). ⛔ THE FORMAT IS CLOSED (kb/Work PB830; RENDERED from the printed page — PDF p314 /
// folio 284): after the optional name there is NOTHING but the period. The empty paragraph was legal in X3.23-1985
// too. The WITH DEBUGGING MODE clause is modelled as its own clause so its edition gate reads a NODE
// (VersionConformancePass ParseArm.VisitDebuggingModeClause: obsolete 2002, removed 2014 — §2014:12.3.4.1 prints
// `SOURCE-COMPUTER. [ computer-name-1 ] .`).
// ⛔ THE CLAUSE STANDS WITH OR WITHOUT THE NAME (kb/Work PB5609). §1985:VI.4.3.2 hangs it off a REQUIRED name,
// `[ computer-name [ WITH DEBUGGING MODE ] . ]`, but §2002:12.2.4.1 (rendered, PDF p212 / folio 190) prints two
// INDEPENDENT brackets, `SOURCE-COMPUTER. [ computer-name-1 ] [ WITH DEBUGGING MODE ] .`, so the name-less
// `SOURCE-COMPUTER. WITH DEBUGGING MODE.` is legal at 2002. The grammar parses the superset; the name-less clause is
// the 2002 relaxation `computer-name-optional-2002` (VisitSourceComputerParagraph, COBOL0900 below 2002), the
// OBJECT-COMPUTER clauses' twin. It was a nested `(computerName debuggingModeClause?)?`, the 1985 shape at every
// edition, and the name-less clause drew a bare COBOL1971 at 2002. Everything else after the name or the clause is the
// error production, refused BY NAME by ClosedFormatPass (COBOL1970). It used to be `computerAttributes : ~DOT+`, an
// UNGATED token sink that accepted `SOURCE-COMPUTER. IBM-370 WIBBLE WOBBLE.` at every edition in silence.
// ⛔ THE SECOND PERIOD IS A PUNCTUATION SUPERSET (kb/Work PB3370): `DOT?` even after a computer-name, and the period
// §2023:12.3.5.3 SR1 does not let go is refused BY NAME by ClosedFormatPass through ParagraphPeriods (COBOL3408). It is
// what makes the optional name's prediction COMMIT: when the name's paragraph and the configuration section's error
// production both fail at the same token (`SOURCE-COMPUTER. XYZ GLOBAL.` — XYZ is a computer-name or an unrecognized
// paragraph, and GLOBAL fits neither), ANTLR's error-time prediction takes the lowest alternative that has already
// LEFT the rule, and with a required period only the exit alternative had: XYZ was read as a configuration paragraph
// and GLOBAL drew a bare COBOL0307. With the period optional the name's alternative leaves the rule too, so it wins,
// and CobolErrorStrategy names GLOBAL in THIS format (COBOL1970). objectComputerParagraph is the same shape.
// A LITERAL after the name is the other half (kb/Work PB3373, PB3390): the error production opens at any literal too
// (Core/CobolExpressions.g4#unrecognizedClause — the unsigned integer and the comma decimals included, since no
// level-number follows this list), so `SOURCE-COMPUTER. XYZ "LIT".` and `SOURCE-COMPUTER. XYZ 12.` are ambiguous
// rather than readable only as a name-less paragraph and an unrecognized `XYZ "LIT"` paragraph, and the tie goes to
// the name.
sourceComputerParagraph
    : SOURCE_COMPUTER DOT ((nnComputerName1=computerName debuggingModeClause? | debuggingModeClause) unrecognizedClause?)? DOT?
    ;

// X3.23-1985 `WITH DEBUGGING MODE` (the '85 debug facility's compile-time switch; WITH is not underlined). Obsolete at
// 2002 and removed at 2014 (owner decision kb/Work R61) — VCR row 7.9, `debugging-mode-removed-2014`. Its presence also
// decides the USE FOR DEBUGGING posture (ConfigurationSlice.DebuggingModeDeclared, VCR row 7.17) and keeps the unit's fixed-form
// debugging lines as source (DebuggingLineRewriter, which reads the clause from the TOKENS: a change to this rule's
// shape — the optional WITH, the clause's place in the paragraph, after the name or without one — is a change to
// DeclaresMode there).
debuggingModeClause
    : WITH? DEBUGGING MODE
    ;

// OBJECT-COMPUTER. [computer-name-1] [ | CHARACTER CLASSIFICATION … | PROGRAM COLLATING SEQUENCE … | ]… . (ISO
// §2023:12.3.6.2 — the name is OPTIONAL and the two clauses may follow the period directly, in any order, each at most
// once — the figure notes; SR4: with nothing at all the second period may be omitted). X3.23-1985 hung MEMORY SIZE /
// PROGRAM COLLATING SEQUENCE / SEGMENT-LIMIT off a REQUIRED name — the clauses WITHOUT a name are the 2002
// relaxation, gated on recognition (VersionConformancePass ParseArm.VisitObjectComputerParagraph,
// computer-name-optional-2002 — kb/Work PB78: `OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS REV.` was `unexpected
// 'PROGRAM'`).
// ⛔ THE FORMAT IS CLOSED (kb/Work PB830; RENDERED — PDF p315 / folio 285): the clause list is the two standard
// clauses, plus the two X3.23-1985 clauses ISO 2002 deleted — MEMORY SIZE and SEGMENT-LIMIT, MODELLED as clauses
// so their deleted-2002 gates read a NODE — and then the error production, refused BY NAME by ClosedFormatPass
// (COBOL1970). The '85 clauses used to be a `~DOT` token SINK behind the name (`computerAttributes`), which
// swallowed `OBJECT-COMPUTER. IBM-370 WIBBLE WOBBLE.` at every edition AND, because the sink ran to the period,
// REJECTED the '85 format's own printed order `MEMORY SIZE … PROGRAM COLLATING SEQUENCE … SEGMENT-LIMIT …` —
// the sink ate PROGRAM COLLATING SEQUENCE's position and SEGMENT-LIMIT after it had nowhere to go.
// ⛔ THE OPTIONAL computer-name-1 IS GUARDED BY THE CLAUSE LOOKAHEAD (kb/Work PB695). Once CHARACTER and PROGRAM
// became optional words, both clauses can OPEN with an ordinary word (`CLASSIFICATION …`) or with a token the
// name slot would otherwise have to be told apart from, and `(computerName …)?` is greedy: without the guard
// `OBJECT-COMPUTER. CLASSIFICATION IS SYSTEM-DEFAULT.` binds CLASSIFICATION as the computer name and the rest
// is mis-read. The predicate is LEFT-EDGE (it steers the enter/skip decision of the optional group);
// mid-alternative it would let the group be entered and then throw.
// ⛔ THE SECOND PERIOD IS A PUNCTUATION SUPERSET (kb/Work PB3370), sourceComputerParagraph's reason: with it required,
// `OBJECT-COMPUTER. XYZ GLOBAL.` read XYZ as an unrecognized configuration paragraph. §2023:12.3.6.3 SR4 lets it go only
// when neither the name nor a clause is written; ClosedFormatPass refuses it otherwise (COBOL3408). A literal
// after the name resolves to the name the same way (kb/Work PB3373, sourceComputerParagraph's note).
objectComputerParagraph
    : OBJECT_COMPUTER DOT ({!Lookahead.objectComputerClauseAhead()}? nnComputerName1=computerName)? objectComputerClause* DOT?
    ;

objectComputerClause
    : programCollatingSequenceClause
    | characterClassificationClause
    | memorySizeClause         // X3.23-1985 only — deleted 2002 (VCR row 7.7)
    | segmentLimitClause       // X3.23-1985 only — deleted 2002 (VCR row 7.8)
    | unrecognizedClause       // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1970)
    ;

// X3.23-1985 `MEMORY SIZE integer-1 {WORDS | CHARACTERS | MODULES}` (§1985:VI.4.4.2, the printed page VI-11): MEMORY is
// underlined and SIZE is NOT, so SIZE is an optional word and `MEMORY 8 WORDS` is the same clause (kb/Work PB4919).
// MEMORY, WORDS and MODULES are not lexer tokens (none is reserved at 2002+), so the clause is recognized by the TEXT
// of its words through the parser base's one word funnel — the left-edge predicate reads MEMORY followed by the SIZE
// token or by integer-1, the unit predicate the unit word.
memorySizeClause
    : {Lookahead.memorySizeAhead()}? IDENTIFIER SIZE? integerLiteral (CHARACTERS | {Lookahead.memoryUnitAhead()}? IDENTIFIER)
    ;

// X3.23-1985 `SEGMENT-LIMIT IS segment-number` (the Segmentation module; IS is not underlined). Recognized by
// TEXT for the same reason — SEGMENT-LIMIT is no lexer token.
segmentLimitClause
    : {Lookahead.segmentLimitAhead()}? IDENTIFIER IS? integerLiteral
    ;

// CHARACTER CLASSIFICATION {IS locale-phrase-1 [locale-phrase-2] | {FOR ALPHANUMERIC IS locale-phrase-1 | FOR
// NATIONAL IS locale-phrase-2}…} (§2023:12.3.6.2), locale-phrase = locale-name | LOCALE | SYSTEM-DEFAULT | USER-DEFAULT.
// ⛔ PARSED SO IT CAN BE DIAGNOSED, NOT SO IT CAN BE USED — an §2023:A.4.9 item 7 optional-locale element ("OBJECT-COMPUTER
// paragraph, CHARACTER CLASSIFICATION clause"); the binder emits the documented-non-support COBOL1518 the LOCALE
// clause carries (kb/Work PB78 — it was swallowed silently by the attribute sink after a name, a parse error without
// one). CLASSIFICATION is not a token (an ordinary word at '85), so the arm is predicated on the word's text after
// the CHARACTER token; the four locale-phrase spellings are all words here — the binder never gets to tell them
// apart, since the clause is rejected whole.
// ⛔ CHARACTER AND FOR ARE OPTIONAL WORDS (kb/Work PB695, §2023:5.2.3): printed folio 285's underline census for
// §2023:12.3.6.2 is exactly {ALPHANUMERIC, CLASSIFICATION, LOCALE, NATIONAL, OBJECT-COMPUTER., SEQUENCE,
// SYSTEM-DEFAULT, USER-DEFAULT} — the rule under `CHARACTER CLASSIFICATION` covers CLASSIFICATION alone, and
// the FOR of `FOR ALPHANUMERIC IS locale-phrase-1` carries none. `CLASSIFICATION IS SYSTEM-DEFAULT.` and
// `CHARACTER CLASSIFICATION NATIONAL IS L2.` are both conforming and were both rejected.
// ⛔ THE PREDICATE MOVED TO THE LEFT EDGE. It used to sit after the CHARACTER token, where it could only be
// asserted once the alternative had already been chosen; with CHARACTER optional the rule opens on an ordinary
// word and the predicate has to STEER prediction, not throw after it (the `feedback_left_edge_predicates`
// shape). classificationAhead() therefore reads the CHARACTER-then-CLASSIFICATION pair or a bare leading
// CLASSIFICATION. A lone CLASSIFICATION before the period completes no clause, so the name slots take it, and the
// parser base refuses it there from 2002 (§2023:8.10: the keyword is permitted at that position).
characterClassificationClause
    : {Locale.classificationClauseHere()}? CHARACTER? formatWord (classificationForPhrase+ | IS? refLocalePhrase1=localePhrase refLocalePhrase2=localePhrase?)
    ;

classificationForPhrase
    : FOR? (ALPHANUMERIC | NATIONAL) IS? refLocalePhrase1=localePhrase
    ;

// §2023:12.3.6.2 locale-phrase-1 / locale-phrase-2: { locale-name-1 | LOCALE | SYSTEM-DEFAULT | USER-DEFAULT } — three
// KEYWORDS (formatWord, kb/Work PB764) and one REFERENCE to a SPECIAL-NAMES locale-name (§2023:12.3.6.3 SR3).
localePhrase
    : {Words.wordAhead("LOCALE", "SYSTEM-DEFAULT", "USER-DEFAULT")}? formatWord
    | refCobolWord1=cobolWord
    ;

// PROGRAM COLLATING SEQUENCE {IS alphabet-name-1 [alphabet-name-2] | {FOR ALPHANUMERIC IS alphabet-name-1 |
// FOR NATIONAL IS alphabet-name-2}…} (ISO §2023:12.3.6.2). The 85 surface is the single-name IS form; the second
// name and the FOR forms arrived with the national class (2002) — introduction-gated on recognition by
// VersionConformancePass ParseArm.VisitProgramCollatingSequenceClause (program-collating-national-2002).
// collatingForPhrase is the ONE shared FOR-class subrule (CobolIO.g4 — SORT/MERGE reuse it).
// ⛔ PROGRAM IS AN OPTIONAL WORD TOO (kb/Work PB695): folio 285 prints `PROGRAM COLLATING SEQUENCE` with the
// rule under SEQUENCE only, so `SEQUENCE IS REV.` and `COLLATING SEQUENCE IS REV.` are conforming spellings.
// COLLATING was already relaxed and PROGRAM was not — the two-word head was half-measured.
// ⛔ ALPHABET-NAME-2 IS NEVER THE NEXT CLAUSE (kb/Work PB5298): §1985:XVI.2.2.2 prints [SEGMENT-LIMIT IS segment-number]
// right after this clause, and SEGMENT-LIMIT, MEMORY and CLASSIFICATION open their clauses as bare words, so the optional
// second name asks the one clause-or-name question the computer-name slot asks.
programCollatingSequenceClause
    : PROGRAM? COLLATING? SEQUENCE (collatingForPhrase+ | IS? refCobolWord1=cobolWord ({!Lookahead.objectComputerClauseAhead()}? refCobolWord2=cobolWord)?)
    ;

// computer-name-1 is a SYSTEM-NAME (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1, §1985:XVI.2.2.3 SR1: "Computer-name is a
// system-name"), a COBOL word whose one standard restriction beyond its formation is §2023:8.3.2.1 SR1's "Reserved words
// shall not be used as user-defined words or system-names" (§1985:IV.4.2.2.1.3 alike). So a reservation-gated word §2023:8.9
// leaves FREE at the targeted edition is a legal computer-name, and the `reservedGatedWord` arm is where the slot takes it:
// its match frees the word, and the token-level gate (ReservationGateRewriter) retypes it and parses again (kb/Work PB5804).
// Without the arm the optional name let the parse LEAVE the paragraph at a word that heads a later edition's construct, so
// `OBJECT-COMPUTER. CLASS-ID.` at COBOL-85 opened a class definition and failed at the next token, never at the word, and
// the gate's second witness (a syntax error AT the free word) never fired; a word that heads nothing (TYPEDEF) reached the
// name through that witness. ⛔ THE ARM IS TAKEN ONLY WHERE THE WORD IS FREE (gatedWordFreeHere, a left-edge predicate, so
// it steers the optional slot's enter/skip decision): where §2023:8.9 reserves the word the slot is a system-name that may
// not be it, and the empty paragraph followed by the construct the word heads is the reading (`OBJECT-COMPUTER.` then
// `REPOSITORY.` at 2023). Migration-blind on purpose, the entryNameHere reason: --permissive never changes the reading of
// conforming source.
computerName
    : nameCobolWord1=cobolWord
    | {EditionWords.gatedWordFreeHere()}? nameReservedGatedWord1=reservedGatedWord
    ;

// ==========================================
// SPECIAL-NAMES PARAGRAPH
// ==========================================

// SPECIAL-NAMES.
specialNamesParagraph
    // §2023:12.3.7.2 prints `SPECIAL-NAMES. [clauses] .` and §2023:12.3.7.3 SR31 lets ONE of the two separator periods go
    // when no clause is written (kb/Work PB1090) — the full empty spelling `SPECIAL-NAMES. .` is the second alternative,
    // as the SOURCE-COMPUTER / OBJECT-COMPUTER siblings write theirs, and §1985:VI.4.5.2 allows it too, bracketing
    // each clause inside the bracket that holds the period (kb/Work PB7770). ⛔ A non-empty paragraph has ONE closing period,
    // after its last clause. The `DOT?` after every entry is a PUNCTUATION SUPERSET written HERE, on the paragraph
    // (not inside specialNameEntry), so the periods are this rule's own children: ClosedFormatPass reads them through
    // ParagraphPeriods and refuses a period after an inner entry (COBOL3407) or a missing closing one
    // (COBOL3408) BY NAME (kb/Work PB2727) — `SPECIAL-NAMES. CLASS HEXD IS "0" THRU "9". DECIMAL-POINT IS COMMA.`
    // compiled clean, a period-per-entry spelling §2023:12.3.7.2 does not print.
    : SPECIAL_NAMES DOT ((specialNameEntry DOT?)+ | DOT)?
    ;

specialNameEntry
    : currencySignClause
    | decimalPointClause
    | classDefinitionClause
    | symbolicCharactersClause
    | alphabetClause
    // CRT STATUS / CURSOR (§2023:12.3.7; Annex A.4.2 item 25; bound by ScreenSpecialNameClauses).
    // ⚠ RESERVATION-GATED. §2023:8.9 reserves CRT and CURSOR from 2002 ONLY, so at COBOL-85 they
    // are ordinary user words and `SPECIAL-NAMES. CURSOR IS FOO.` is a legal '85 implementor-switch entry that
    // must keep parsing as one — the localeClause precedent exactly (kb/Work PB301).
    | {EditionWords.reservedHere("CRT")}?    crtStatusClause
    | {EditionWords.reservedHere("CURSOR")}? cursorClause
    // MUST precede implementorSwitchEntry: `LOCALE FR IS "fr_FR"` otherwise matches `cobolWord (IS cobolWord)?`
    // as far as the bare word LOCALE, then re-enters as `FR IS "fr_FR"` and dies on the LITERAL with
    // COBOL0308 "a data-name is expected here, not a literal" — a parse error pointing at the wrong token, for a
    // clause the standard defines (fix-queue PB25).
    | localeClause
    // MUST precede implementorSwitchEntry, for the LOCALE clause's reason: at COBOL-85 §2023:8.9 leaves ORDER
    // user-definable, so `cobolWord`'s gated alternative still admits it and `ORDER TABLE OT1 IS "…"` would
    // otherwise match `cobolWord (IS cobolWord)?` as far as the bare word ORDER, and the entry loop re-enters on
    // TABLE — a keyword token no cobolWord admits — dying on a token the user never wrote a clause around
    // (kb/Work PB101). ORDER became a lexer token at kb/Work PB704, which retired the clause's text predicate but
    // NOT this ordering requirement.
    | orderTableClause
    // DYNAMIC is reserved at every edition, so it heads no switch entry — but it is listed ahead of
    // implementorSwitchEntry anyway, the LOCALE / ORDER TABLE posture for a clause with a keyword anchor.
    | dynamicLengthStructureClause
    | nnImplementorSwitchEntry1=implementorSwitchEntry
    // ⛔ THE §2023:12.3.7.2 GENERAL FORMAT IS CLOSED (kb/Work PB829; RENDERED from the printed page — PDF p320 /
    // folio 290): alphabet-name-clause · CLASS · CRT STATUS · CURRENCY SIGN · CURSOR · DECIMAL-POINT ·
    // dynamic-length-structure-clause · LOCALE · the switch-name/feature-name/device-name entry ·
    // symbolic-characters-clause · ORDER TABLE, and nothing else.
    // ⚠ REACH: `implementorSwitchEntry` above takes a word plus a REQUIRED continuation, and IS is un-underlined
    // in the printed format, so a TWO-word entry (`WIBBLE WOBBLE`) is shape-legal as `device-name-1 [IS]
    // mnemonic-name-3` and never reaches here — what the standard refuses there is §2023:12.3.7.3 SR8 (the name is
    // not one the implementor specifies), a SEMANTIC rule refused by name at bind (COBOL2241, kb/Work PB862).
    // This alternative catches what NO arm of the format admits: a lone word (kb/Work PB716), a run carrying a
    // literal, or three or more words. The vendor `CHANNEL integer IS mnemonic-name` and `RESERVE integer
    // [CHANNELS]` entries, which no ISO format prints and nothing implements, match no arm at all, this one
    // included (its word run stops at IS, and RESERVE is a reserved word that never starts it), so they are a
    // syntax error, COBOL0001, rather than arms no binder reads (kb/Work PB2727; they compiled clean and did nothing).
    | unrecognizedClause   // ⛔ LAST — refused BY NAME by ClosedFormatPass (COBOL1970)
    ;

// LOCALE locale-name-1 IS { external-locale-name-1 | literal-4 } (§2023:12.3.7).
// ⛔ PARSED SO IT CAN BE DIAGNOSED, NOT SO IT CAN BE USED. This is an §2023:A.4.9 item 10 optional-locale element —
// "SPECIAL-NAMES paragraph: LOCALE clause and LOCALE phrases in the ALPHABET clause (12.3.7)" — and WiseOwl COBOL's
// documented non-support of the locale module is conformant per §2023:4.2.7 / §2023:A.4.1 ONLY if it is DIAGNOSED. The
// binder emits COBOL1518, the same cited message the LOCALE phrase of LOWER-CASE / NUMVAL-C already gets; a
// raw parse error is not documented non-support, it is an unexplained rejection. Superset-parse / bind-narrow,
// exactly as the rest of this grammar does it.
// ⚠ The predicate is EDITION-GATED (2002+, where §2023:8.9 reserves LOCALE). At COBOL-85 LOCALE is an ordinary user
// word, so `SPECIAL-NAMES. LOCALE IS FOO.` is a legal implementor-switch entry and must keep parsing as one —
// below 2002 localeClauseAhead() is false and this alternative is unreachable.
localeClause
    : {Locale.localeClauseAhead()}? formatWord defCobolWord1=cobolWord IS? (nnCobolWord1=cobolWord | literal)
    ;
// ⚠ Three slots, three KINDS of word (kb/Work PB764): the keyword LOCALE is a formatWord (a use OF the reserved
// word, §2023:5.2.2); locale-name-1 is a user-defined word (§2023:8.3.2.2) and external-locale-name-1 a SYSTEM-NAME
// (§2023:8.3.2.3.1) — §2023:8.3.2.1 SR1 forbids a reserved word as EITHER, so both stay cobolWord for the §2023:8.9 funnel.

// ORDER TABLE ordering-name-1 IS literal-9 (ISO §2023:12.3.7.2 — the LAST item of the SPECIAL-NAMES general format,
// bracketed and therefore at most once). ORDER *is* a lexer token (kb/Work PB704 — a keyword slot may not borrow
// `cobolWord`, whose §2023:8.9 funnel refuses the word position-blind at 2002+), and so is TABLE, so the clause is
// recognized by its own two keywords and needs no text predicate: the retired `{orderTableAhead()}?` read the
// same word pair by text only because ORDER had no token.
// literal-9 names the cultural ordering table (§2023:12.3.7.4 GR17 — "The implementor specifies the allowable content
// of literal-9"); ordering-name-1 "may be specified only in the STANDARD-COMPARE intrinsic function"
// (§2023:12.3.7.3 SR9). The binder (SpecialNamesBinder.OrderTableBind) enforces SR10/SR11 and registers the name.
// ⚠ NOT edition-gated, unlike localeClause: TABLE is reserved at EVERY edition, so the pair ORDER + TABLE has no
// competing COBOL-85 reading (nothing else in a SPECIAL-NAMES paragraph can be followed by, or begin with, TABLE)
// — and ORDER is reserved at every edition (kb/Work PB3957), so no edition has a user-defined ORDER for a switch entry
// to name. This alternative stays AHEAD of implementorSwitchEntry in specialNamesEntry so `ORDER TABLE …` is
// never absorbed as a switch-name.
// Recognizing the clause at every --std is what lets the version pass answer below 2002 with the explanatory
// `order-table-2002` introduction gate rather than a parse error.
orderTableClause
    : ORDER TABLE defCobolWord1=cobolWord IS? refSpecialNamesLiteral1=specialNamesLiteral
    ;

// ⛔ A SPECIAL-NAMES LITERAL POSITION WHOSE ONLY WORD IS A CONSTANT-NAME (kb/Work PB1942): literal-5 / literal-6 of the
// CLASS clause, literal-7 / literal-8 of the CURRENCY SIGN clause and literal-9 of the ORDER TABLE clause.
// §2023:13.10.3 SR2 — "Except in a compiler directive, constant-name-1 may be used anywhere that a format specifies a
// literal of the class and category of constant-name-1" — puts a constant-name in each of them, and the constant
// entry stands LATER, in the DATA DIVISION, so the parser cannot tell a constant-name from any other word: the word
// is admitted here and DataBinder.SpecialNamesConstant decides it (it binds the constant entry on demand,
// kb/Work PB1231), refusing a word that names no constant. ONE rule, so the next literal position joins by naming it.
// The positions whose word alternative has a meaning of its own — the ALPHABET clause's literal-phrase operands (a
// code-name, a figurative synonym) and the LOCALE clause's literal-4 (external-locale-name-1) — keep their own
// `cobolWord | literal` shape, and their binders ask the same constant question of the word.
specialNamesLiteral
    : literal
    | refCobolWord1=cobolWord
    ;

// dynamic-length-structure-clause (ISO §2023:12.3.7.2; kb/Work PB829 — it had NO rule, so the clause was COBOL0001
// "unexpected 'DYNAMIC'"):
//   DYNAMIC LENGTH [STRUCTURE] dynamic-length-structure-name-1 [IS]
//       { |[SIGNED] [SHORT] PREFIXED|  |DELIMITED| }  |  physical-structure-name-1
// ⛔ RENDERED from the printed page (PDF p321 / folio 291), not the OCR: DYNAMIC, LENGTH, SIGNED, SHORT, PREFIXED and DELIMITED are
// underlined; STRUCTURE and IS are not, so both are optional words (§2023:5.2.3). The PREFIXED / DELIMITED pair sits in
// CHOICE INDICATORS (§2023:5.2.6.4 — braces: ONE OR MORE of the alternatives, any order, each at most once), which the
// grammar writes as `(…)+` and `ChoiceIndicators.AtMostOnce` reads the at-most-once half of at bind — the one
// reader of that rule. STRUCTURE, SHORT and PREFIXED are not lexer tokens (context words, never reserved), so they
// are recognized by TEXT through the parser base's one `Word` funnel; each predicate sits at the LEFT EDGE of its
// own rule, where it steers prediction (a mid-alternative predicate throws instead of steering). The clause is a
// COBOL-2014 introduction, gated at its node by VersionConformancePass (`dynamic-length-structure-2014`).
dynamicLengthStructureClause
    : DYNAMIC LENGTH dynamicLengthStructureWord? defCobolWord1=cobolWord IS? nnDynamicLengthLayout1=dynamicLengthLayout
    ;

dynamicLengthStructureWord
    : {Words.wordAhead("STRUCTURE")}? IDENTIFIER
    ;

dynamicLengthLayout
    : (dynamicLengthPrefixedPhrase | dynamicLengthDelimitedPhrase)+
    | nnCobolWord1=cobolWord                                   // physical-structure-name-1 (§2023:12.3.7.3 SR32 — implementor names)
    ;

// [SIGNED] [SHORT] PREFIXED — the length-field prefix (SPECIAL-NAMES paragraph, §2023:12.3.7.4 GR18).
dynamicLengthPrefixedPhrase
    : SIGNED? dynamicLengthShortWord? dynamicLengthPrefixedWord
    ;

dynamicLengthShortWord
    : {Words.wordAhead("SHORT")}? IDENTIFIER
    ;

dynamicLengthPrefixedWord
    : {Words.wordAhead("PREFIXED")}? IDENTIFIER
    ;

// DELIMITED — the binary-zero delimiter (SPECIAL-NAMES paragraph, §2023:12.3.7.4 GR19). A rule of its own so the at-most-once reader sees it as a
// context like its sibling.
dynamicLengthDelimitedPhrase
    : DELIMITED
    ;

// SPECIAL-NAMES switch entry: switch-name-1 [IS mnemonic-name-1] [ON [STATUS] [IS] condition-name-1] [OFF [STATUS] [IS]
// condition-name-2] (ISO §2023:12.3.7.2). ⛔ MEASURED, NOT TRANSCRIBED (kb/Work PB695, §2023:5.2.3 / §2023:8.3.2.4.3): on printed folio 290 the
// switch rows carry EXACTLY TWO underline rules — under ON and under OFF. IS and STATUS are un-underlined in
// every one of the three lines, so `SW1 MN1`, `ON STATUS C1`, `ON C1` and `OFF C2` are all conforming spellings
// of the same entry. The IS of `[IS mnemonic-name-1]` was demanded here and the ON arm's STATUS/IS were split
// across two alternatives that between them still could not spell `ON STATUS condition-name-1`.
// ⛔ A CONTINUATION IS REQUIRED (kb/Work PB716; RENDERED — PDF p320 / folio 290). The switch arm's continuation
// is in BRACES — `IS mnemonic-name-1 [ |ON …|OFF …| ]` or `{ |ON …|OFF …| }` — and the feature-name and
// device-name arms require `IS mnemonic-name`, so NO arm is a bare word. The old `cobolWord (IS? cobolWord)?
// switchOnClause? switchOffClause?` had a one-word minimum spelling, and inside the unbounded `specialNameEntry*`
// loop every word left over after a clause became a complete, silent entry (`CLASS DIGITS IS "0" ZOTZOT.` ran).
// Which system-name the first word IS — and so which arm it may be written in — is §2023:12.3.7.3 SR8's implementor
// table (WiseOwl.Cobol.Editions/ImplementorNames.cs, COBOL2241), a semantic rule the grammar cannot decide: the three arms
// share one shape here and the NAME picks the arm.
implementorSwitchEntry
    : nnCobolWord1=cobolWord ( IS? defCobolWord1=cobolWord switchStatusPhrases?
                | switchStatusPhrases
                )
    ;

// The CHOICE INDICATORS of both switch-arm status groups (§2023:5.2.6.4 — "any single alternative shall be specified
// only once", in any order): ON then optional OFF, or OFF then optional ON. Spelled as the two orders rather than
// `(switchOnClause | switchOffClause)*` so "each at most once" is the SHAPE and needs no bind-time count; the old
// `switchOnClause? switchOffClause?` refused the legal `OFF STATUS IS C2 ON STATUS IS C1` with COBOL0001.
switchStatusPhrases
    : switchOnClause switchOffClause?
    | switchOffClause switchOnClause?
    ;

// ONE alternative, not two: STATUS is an optional word, so `ON STATUS? IS? …` IS the printed format. The old
// two-arm spelling was a hand-written power set of the same two optional words and, as such power sets do, it
// dropped a member (STATUS written, IS omitted) — see OptionalWordSubsetDriftTests for the mechanical form.
switchOnClause
    : ON STATUS? IS? defCobolWord1=cobolWord
    ;

switchOffClause
    : OFF STATUS? IS? defCobolWord1=cobolWord
    ;

// CURRENCY SIGN IS literal [WITH PICTURE SYMBOL literal]
// PICMODE exploit: PICTURE triggers PIC token + pushes PICMODE, which captures
// "SYMBOL" as PIC_STRING. Parser sees: WITH PIC PIC_STRING literal.
// Semantic validation ensures PIC_STRING == "SYMBOL".
// No IS: the SPECIAL-NAMES phrase prints none (§2023:12.3.7.2), and PICMODE lexes an IS as the IS token, which this rule does not
// take, so `WITH PICTURE IS SYMBOL` is refused (kb/Work PB5213).
// ⛔ WITH IS AN OPTIONAL WORD (kb/Work PB695): folio 290 prints `[ WITH PICTURE SYMBOL literal-8 ]` with rules
// under PICTURE and SYMBOL only — `CURRENCY SIGN IS "$" PICTURE SYMBOL "#"` is conforming and was rejected.
// literal-7 and literal-8 are specialNamesLiteral positions: either may be a constant-name (kb/Work PB1942).
currencySignClause
    : CURRENCY SIGN? IS? refSpecialNamesLiteral1=specialNamesLiteral (WITH? PIC PIC_STRING refSpecialNamesLiteral2=specialNamesLiteral)?
    ;

// [ DECIMAL-POINT IS COMMA ] — folio 290 underlines DECIMAL-POINT and COMMA, never the IS (kb/Work PB695).
decimalPointClause
    : DECIMAL_POINT IS? IDENTIFIER    // DECIMAL-POINT IS COMMA (COMMA is IDENTIFIER)
    ;

// CLASS class-name-1 [FOR {ALPHANUMERIC|NATIONAL}] IS {literal-5 [THROUGH literal-6]}... [IN alphabet-name-4]
// ⛔ THE FOR PHRASE FOLLOWS class-name-1 AND PRECEDES IS (kb/Work PB716; RENDERED — PDF p320 / folio 290: the
// bracketed FOR group is on the CLASS line, the IS line holds the literals and the IN phrase). It used to be
// spelled AFTER the literals, so the printed `CLASS X FOR NATIONAL IS "0"` was REFUSED (COBOL0305 at FOR) and the
// unprinted `CLASS X IS "0" NATIONAL` was accepted — the exact inverse. No dialect owns the postfix spelling, so it
// is never ACCEPTED; it is PARSED only as misplacedSpecialNamesForPhrase so ClosedFormatPass can refuse it BY NAME
// (kb/Work PB977 — superset-parse / bind-narrow; it drew a bare `COBOL0001: unexpected 'FOR'`). FOR is an optional
// word (kb/Work PB695: folio 290 rules ALPHANUMERIC and NATIONAL, never FOR), so `CLASS X NATIONAL IS "0"` is
// conforming. The phrase is the SHARED specialNamesForPhrase, so its 2002 gate keys on the SUBRULE and not on a
// word the standard lets the user omit.
classDefinitionClause
    : CLASS defCobolWord1=cobolWord specialNamesForPhrase? IS? classValueSet (IN refCobolWord1=cobolWord)? misplacedSpecialNamesForPhrase?
    ;

// { literal-5 [ THROUGH literal-6 ] }… — JUXTAPOSED groups (the SPECIAL-NAMES paragraph's §2023:12.3.7.2
// diagram carries its own ellipsis
// on the group; the comma is the optional separator it is everywhere). `(COMMA x)*` REQUIRED a comma between
// groups and rejected `CLASS HEXDIG IS "0" THRU "9" "A" THRU "F"` — legal COBOL at every edition (kb/Work PB60's
// configuration-inheritance golden surfaced it, 2026-08-17; the OO in-line invocation's argumentList had the
// same shape and was swept in the same change).
// ⛔ A LATER OPERAND IS ADMITTED BY classOperandAhead (kb/Work PB1942): an operand may be a constant-name WORD
// (specialNamesLiteral), and a switch / device entry written after the clause without a separator period begins with
// words too (`CLASS C IS "A" CONSOLE MYCON`), as does the paragraph's last alternative, the unrecognized word run. A
// word continues the list only when the compilation unit declares it a constant-name, so every program that parsed
// before a word could be an operand keeps its reading. The predicate sits at the LEFT EDGE of the loop body, where
// it steers the loop decision.
classValueSet
    : classValueItem ({Declared.classOperandAhead() && !EditionWords.keywordContinuesHere()}? COMMA? classValueItem)*
    ;

classValueItem
    : refSpecialNamesLiteral1=specialNamesLiteral ((THRU | THROUGH) refSpecialNamesLiteral2=specialNamesLiteral)?
    ;

// SYMBOLIC CHARACTERS [FOR {ALPHANUMERIC|NATIONAL}]
//   {name}... {IS|ARE} {integer}... [IN alphabet-name] ...
// N:N positional mapping: first name ↔ first integer, etc. (SPECIAL-NAMES paragraph, §2023:12.3.7)
// ⛔ CHARACTERS, FOR, IS AND ARE ARE ALL OPTIONAL WORDS (kb/Work PB695). Printed folio 292 ("where
// symbolic-characters-clause is:") carries underline rules under SYMBOLIC, ALPHANUMERIC, NATIONAL and IN and
// under nothing else: the one rule on the heading line ends at x=112.24, three points short of CHARACTERS' left
// edge, and the IS/ARE pair is stacked inside a SQUARE BRACKET with no rule under either. So `SYMBOLIC SC1 65`
// is conforming. ⚠ specs/ISO_COBOL_2023.md's figure NOTE for this clause CLAIMED SYMBOLIC *and* CHARACTERS were
// underlined while its own <pre> wrote only <u>SYMBOLIC</u>; the page sides with the <pre>, and THIS COMMIT
// repairs that note (2026-09-06). The earlier "(note repaired)" written here was false for as long as it stood —
// the claim was made in the same change set that decided the grammar, and nothing checked it against the file.
symbolicCharactersClause
    : SYMBOLIC CHARACTERS? specialNamesForPhrase?
      ({!Locale.localeClauseHere() && !EditionWords.keywordContinuesHere()}? defSymbolicCharacterEntry1=symbolicCharacterEntry)+ (IN refCobolWord1=cobolWord)? misplacedSpecialNamesForPhrase?
    ;

// ⛔ integer-1 IS AN `integer-n` POSITION, so an integer constant-name stands there (ISO §2023:13.10.3 SR2; kb/Work PB1948)
// — but the format's own repeated group `{symbolic-character-1}… [IS|ARE] {integer-1}…` writes the names and the
// ordinals as WORDS side by side, so a constant-name ordinal cannot be told from the next symbolic-character-1 by
// the parser alone. THREE ordered alternatives admit every spelling and leave the decision where the information is:
//   1. literal ordinals — the spelling every pre-constant program used, listed FIRST so a program with no constant
//      parses exactly as it always did (an ambiguity resolves to the lowest alternative);
//   2. `IS|ARE` then `integerOperand+` — the ordinals may be constant-names;
//   3. words only — the optional IS/ARE omitted with constant-name ordinals: `SYMBOLIC CHARACTERS SOH K1`.
// Whichever alternative parsed, the BINDER (SpecialNamesBinder.SymbolicClauseOperands) re-reads the clause's tokens, all entries, in source
// order and decides each WORD by whether the compilation unit defines it as a constant — the only fact that
// separates a name from an ordinal — so a greedy parse that folded a following IS-less group into the previous
// group's ordinals (`SC-A IS K1 SC-B K2`) is regrouped correctly.
// ⛔ A LOCALE CLAUSE THAT FOLLOWS IS NO GROUP (kb/Work PB9740): LOCALE has no token, so the lists end before it by
// localeClauseHere, and alternative 2 is not taken for a run of words whose IS is the LOCALE clause's
// (`SYMBOLIC SC-A K1 LOCALE FR IS FR-FR`).
symbolicCharacterEntry
    : defCobolWord1=cobolWord+ (IS | ARE)? integerLiteral+
    | {!Locale.localeClauseWithinWords()}? defCobolWord2=cobolWord+ (IS | ARE)
      ({!Locale.localeClauseHere() && !EditionWords.keywordContinuesHere()}? refIntegerOperand1=integerOperand)+
    | ({!Locale.localeClauseHere() && !EditionWords.keywordContinuesHere()}? defCobolWord3=cobolWord)+
    ;

// ALPHABET alphabet-name-1 [FOR ALPHANUMERIC] IS {NATIVE|STANDARD-1|STANDARD-2|literal-phrase…}
// ALPHABET alphabet-name-2 FOR NATIONAL IS {NATIVE|UCS-4|UTF-8|UTF-16|literal-phrase…}   (ISO §2023:12.3.7.2)
// The FOR phrase's ISO position is BETWEEN the name and IS. ⛔ The historical postfix position (after the
// definition) is NOT a superset any dialect owns (kb/Work PB977, CLAUDE.md rule 1's precedence: GnuCOBOL's grammar
// takes the FOR target only between the name and IS; IBM Enterprise COBOL's ALPHABET clause has no FOR phrase at
// all — surveyed from the vendors' published syntax, not measured here): it compiled clean at strict 2023, and it
// is now parsed only as misplacedSpecialNamesForPhrase, refused by name at every edition. UCS-4/UTF-8/UTF-16 are §2023:8.10 CONTEXT-SENSITIVE words
// (ALPHABET clause) with no token: codedCharacterSetWord reads them in the FOR NATIONAL branch, the one that prints them,
// and everywhere else they are user-defined words.
// ⛔ IS AND FOR ARE OPTIONAL WORDS (kb/Work PB695). Printed folio 291 ("where alphabet-name-clause is:") rules
// ALPHABET, ALPHANUMERIC, NATIONAL, LOCALE, NATIVE, STANDARD-1, STANDARD-2, UCS-4, UTF-8 and UTF-16 — and
// neither IS in `alphabet-name-1 [ FOR ALPHANUMERIC ] IS …` / `alphabet-name-2 FOR NATIONAL IS …`, nor either
// FOR. `ALPHABET A NATIVE` and `ALPHABET N NATIONAL IS UTF-8` are conforming and were both rejected.
alphabetClause
    : ALPHABET defCobolWord1=cobolWord specialNamesForPhrase? IS? alphabetDefinition misplacedSpecialNamesForPhrase?
    ;

// ⛔ THE ONE `FOR {ALPHANUMERIC | NATIONAL}` PHRASE OF THE SPECIAL-NAMES PARAGRAPH (ISO §2023:12.3.7.2) — its ALPHABET
// clause, its CLASS clause and its SYMBOLIC CHARACTERS clause
// all print it, and until kb/Work PB695 each spelled its own copy. The copies drifted
// exactly where a copy always drifts: the ALPHABET one was a subrule and its 2002 gate tested the SUBRULE, while
// the other two were inline groups whose gates tested `ctx.FOR()` — an OPTIONAL WORD, so relaxing FOR anywhere
// would have silently switched those two edition gates off. One rule, one gate shape, one place to relax.
// The class word stays REQUIRED, so the rule can never match empty and each site's enclosing `?` keeps its meaning.
specialNamesForPhrase
    : FOR? (ALPHANUMERIC | NATIONAL)
    ;

// ⛔ AN ERROR PRODUCTION, NOT A FORMAT (kb/Work PB977): the FOR phrase written AFTER a clause's definition — the
// position no edition of §2023:12.3.7.2 prints and no dialect owns. It exists so that ONE visitor
// (ClosedFormatPass.VisitMisplacedSpecialNamesForPhrase) refuses it by name for all three FOR-bearing clauses, and
// the binders read it only to RECOVER the class the user evidently meant. A distinct rule, so no clause's
// specialNamesForPhrase() accessor can ever return the misplaced one by mistake.
misplacedSpecialNamesForPhrase
    : specialNamesForPhrase
    ;

// NATIVE, STANDARD-1, STANDARD-2 are dedicated lexer tokens.
// ⛔ A WORD THAT OPENS THE NEXT CLAUSE IS NO OPERAND (kb/Work PB9740): an operand may be a word (a constant-name), IS is an
// optional word of the LOCALE clause and of the switch, feature and device entries, and those clauses open with a word that has
// no token, so alphabetOperandHere ends the list before them (`ALPHABET A "Z" LOCALE FR "fr-FR"`, `ALPHABET A "Z" CONSOLE CRT1`).
alphabetDefinition
    : NATIVE
    | STANDARD_1
    | STANDARD_2
    | alphabetLocalePhrase
    | codedCharacterSetWord
    | refAlphabetEntry1=alphabetEntry ({Locale.alphabetOperandHere() && !EditionWords.keywordContinuesHere()}? COMMA? refAlphabetEntry2=alphabetEntry)*
    ;

// UCS-4 | UTF-8 | UTF-16 of the FOR NATIONAL branch (§2023:12.3.7.2). It stands before the entry list, which takes the same
// word as a constant-name, so where the clause ends after the word the keyword is read.
codedCharacterSetWord
    : {Lookahead.codedCharacterSetAhead()}? IDENTIFIER
    ;

// `IS LOCALE [ locale-name-2 ]` (§2023:12.3.7.2, either branch; kb/Work PB100/PB101): LOCALE is the phrase's own
// KEYWORD — a formatWord (kb/Work PB764), recognized by text because it has no lexer token (IntrinsicBinder reads
// `LOWER-CASE(x LOCALE …)` as a bare word) — and locale-name-2 a REFERENCE to a SPECIAL-NAMES locale-name
// (§2023:12.3.7.3 SR24). Not edition-gated: below 2002 the ONE construct gate (alphabet-locale-2002) names the phrase.
// ALL(*) prefers the entry list whenever the words that follow cannot end the phrase (`LOCALE ALSO "A"`).
// A word that opens the next clause is no locale-name-2 (kb/Work PB9740): `ALPHABET A LOCALE LOCALE FR "fr-FR"`.
alphabetLocalePhrase
    : {Words.wordAhead("LOCALE")}? formatWord ({Locale.alphabetLocaleNameHere()}? refCobolWord1=cobolWord)?
    ;

// literal-1 [ {THROUGH|THRU} literal-2 | {ALSO literal-3}… ] — ⚠ A DELIBERATE SUPERSET (kb/Work PB790). The printed
// figure (RENDERED — PDF p321 / folio 291) stacks the two phrases in ONE bracket with no choice indicators, so an
// entry carries at most one of them (§2023:5.2.6.2). The rule still admits both so the binder can refuse the pair BY NAME
// (COBOL2242, SpecialNamesBinder.AlphabetLiteralPhrase) instead of a parse error at ALSO that names no rule.
alphabetEntry
    : (refCobolWord1=cobolWord | literal) ((THRU | THROUGH) (refCobolWord2=cobolWord | literal))?
      (ALSO (refCobolWord3=cobolWord | literal))*
    ;

// [ CRT STATUS IS data-name-2 ] — folio 290 rules CRT and STATUS, not IS, so IS is an optional word (kb/Work PB695).
crtStatusClause
    : CRT STATUS IS? refDataReference1=dataReference
    ;

// [ CURSOR IS data-name-1 ] — folio 290 rules CURSOR alone (kb/Work PB695).
cursorClause
    : CURSOR IS? refDataReference1=dataReference
    ;
