// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY PLACE THE FRONT END READS THE COMPILE EDITION IS ONE THE PB2291 VERDICT RECORDED (kb/Work PB2291;
/// docs/rearchitecture/DESIGN-architecture-review.md §8.4; DESIGN.md §1.1, the D7 rule).
///
/// <para><b>The rule D7 states.</b> The grammar parses the SUPERSET of all editions and the ONE edition gate is the
/// post-bind <c>VersionConformancePass</c>. The front end nevertheless reads the edition in two ways that no post-bind
/// gate can replace — and, until PB2291, in one way it should not. A read either decides <b>word status</b> (ISO §2023:8.9:
/// whether a word is RESERVED at this edition, so a legal earlier-edition program that uses LOCATION, RETRY or LOCALE as
/// a name keeps its reading; and the Annex C spelling a word has there) or it is a <b>construct gate</b> (a construct
/// whose words have no other reading below its introducing edition, refused at parse time instead of being named by
/// the conformance pass). Word-status reads are sanctioned, and so is the one §2023:14.5.3.3 phrase-association read
/// (which statement a [NOT] phrase belongs to depends on the formats the edition prints, kb/Work PB3830), and so are the
/// diagnosis-only reads that decide what a syntax diagnostic names as expected (kb/Work PB4174, PB4435); a construct
/// gate is a D7 defect.</para>
///
/// <para><b>What this test computes, rather than lists</b> (DESIGN-architecture-review §8.4's rule, applied):
/// <list type="number">
///   <item>EDITION STATE is the parser's <c>Edition</c> property, an <c>EditionInfo</c>, or a lexer field PRIMED from
///     one — the fields the retype stage's edition reads set through a lexer setter (computed from
///     <c>TokenRetypes</c>, never named here).</item>
///   <item>An EDITION READ is a method or property of the parser (<c>CobolParserCoreBase</c>, every committed
///     <c>CobolParserCore</c> partial and any parser grammar's <c>@members</c>), of the lexer (its superclass
///     <c>CobolLexerBase</c>, <c>CobolLexer.g4</c>'s <c>@members</c> and its committed partials) or of the retype stage (<c>TokenRetypes</c>) — a NESTED type's
///     members included, since C# lets a nested type read its container's protected and private state through an
///     instance — whose syntax reaches edition state, or that calls another read — to a fixpoint. A type in
///     <c>src/</c> DERIVED from a stage (transitively, computed from every base list) reads the stage's protected
///     state and calls its protected reads through <c>this</c>, so its members that reach edition state or a stage
///     read are reads too, recorded under the derived type's own file as <c>Type.Member</c>.</item>
///   <item>A SITE is a predicate or action body of any grammar that names a read OR edition state itself
///     (<c>{Edition.Has(2014)}?</c>, a primed lexer field); any C# member in <c>src/</c> outside a read's own stage
///     (the parser's syntax-error listeners, the front end's driver) that calls or reads that read; a
///     front-end member that hands the edition to a parser (<c>Edition = …</c>); and any caller of such a member that
///     is not private (it passes the edition on).</item>
/// </list>
/// Outside the parser, edition state cannot be read at all: the parser's <c>Edition</c> getter is <c>protected</c>
/// (the compiler refuses <c>parser.Edition</c> in a listener or pass) and the lexer's primed fields are private, and
/// <see cref="TheParsersEdition_IsWriteOnlyOutsideIt"/> pins that, so the C# arm needs no type inference. The only
/// code that CAN still read that state is lexically inside the stage — its nested types too — or in a type derived
/// from it (the generated <c>CobolParserCore</c> is a non-sealed public partial and <c>CobolParserCoreBase</c> is
/// public abstract), which is exactly the code the read arm takes as the stage's members
/// (<see cref="TheRule_SeesTheStagesDerivedTypes"/>). The rule's population is <c>src/</c>: a test double deriving
/// from the lexer is not product code.
/// Both computed sets are compared, per file, with the inventory PB2291's verdict recorded below. A new read under
/// ANY name — a sixth <c>{isXXXX()}?</c> spelling, a new <c>reservedHere</c> site, a new member, a lexer field primed
/// from the edition, a new listener call — fails here until it is adjudicated and recorded, with its verdict.</para>
///
/// <para><b>Why the construct-gate verdict is kept with no site.</b> PB2291 found three (<see cref="Verdict.ConstructGate"/>):
/// the §2023:13.16.2 validation clauses, the VALUE clause's §2023:13.18.63 format-5 phrase and the §2023:12.4.6.3 APPLY
/// COMMIT clause. Below its introducing edition each was refused with a generic parse error where D7 wants the
/// conformance pass to name the edition (COBOL0900). kb/Work PB5007 moved the first two (the declined-row form,
/// <c>validation-clauses-2002</c>; their word status is the token-level reservation gate's, <c>ReservationGateRewriter</c>)
/// and kb/Work PB5025 the third (the {is2023()}? before <c>applyCommitClause</c> deleted; VersionConformancePass names
/// COBOL-2023 on recognition through <c>apply-commit-clause-2023</c>). None remains, and
/// <see cref="ConstructGates_AreNone"/> keeps it so: a new edition read whose verdict is a construct gate is a D7 defect
/// to fix, never a row to add.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EditionReadDriftTests
{
    /// <summary>PB2291's two outcomes for a site.</summary>
    private enum Verdict
    {
        /// <summary>ISO §2023:8.9 word status: whether a word is reserved at the edition (or, in the lexer, its Annex C
        /// spelling there). A superset parse cannot avoid it.</summary>
        WordStatus,

        /// <summary>A construct refused at parse time by edition: belongs in <c>VersionConformancePass</c>.</summary>
        ConstructGate,

        /// <summary>Decides nothing itself: hands the edition to a lexer or parser (or primes one), whose own reads are
        /// adjudicated at their own sites.</summary>
        Carrier,

        /// <summary>ISO §2023:14.5.3.3 phrase association (kb/Work PB3830): a [NOT] phrase belongs to the most recent open
        /// statement "with which that phrase may be syntactically associated", and WHICH formats a statement has is
        /// an edition fact (CALL's ON OVERFLOW format is printed 85–2014 only). Like word status, a superset parse
        /// cannot avoid it: reading the superset would move a legal later-edition program's phrase to the wrong
        /// statement. It refuses nothing itself — a phrase only an earlier edition's format prints still associates,
        /// last of all, so the conformance pass names it.</summary>
        PhraseAssociation,

        /// <summary>Decides only what a syntax diagnostic NAMES as expected at a refused token (kb/Work PB4174, PB4435): the
        /// parse is the superset of the editions, so its expected set holds words and operands the compile edition's formats
        /// do not print. It refuses nothing and gates no construct; the parse and its verdict are the same without it.</summary>
        DiagnosisOnly,
    }

    // ── The verdict (kb/Work PB2291), recorded ────────────────────────────────────────────────────────────────────

    /// <summary>The edition-read MEMBERS each stage holds, as the rule computes them, keyed by the stage's principal
    /// source (the parser's key also covers its <c>CobolParserCore</c> partials, the lexer's its partials).</summary>
    private static readonly SortedDictionary<string, string[]> RecordedMembers = new(StringComparer.Ordinal)
    {
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolParserCoreBase.cs"] =
        [
            "EditionInForce", "FreeGatedWord", "HeaderReadingRefused", "IsKeywordReadingHere", "KeywordContinuesFrom", "NoteGatedOffender", "PrintsConstantName", "PrintsKeyword", "ReservedAsAName", "ReservedEntryName", "ReservedGatedWord",
            "ReservedProcedureName", "ReservedUserWordViolation", "ReservedWord", "ReservedWordHere", "UserWordViolationOf", "conditionalPhraseAssociates",
            "entryNameHere", "facilityWord",
            "gatedDeclaration", "gatedWordFreeHere", "is2002", "is2014",
            "is2023", "is85", "keywordContinuesHere", "pointerOperandHere", "procedureHeaderHere", "reservedHere", "screenPositionAhead", "setLocaleAhead",
            "userWordHere",
        ],
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolLexerBase.cs"] =
            ["ApplyEditionSpelling", "NextToken", "OnDefaultLParen", "PreviousTokenCouldBeDataName"],
        ["src/WiseOwl.Cobol.Frontend/Parsing/TokenRetypes.cs"] =
            ["LexesDifferentlyFrom", "PrimeLexer", "ReservedNonDataNames"],
    };

    /// <summary>Every SITE that calls a read: <c>file | rule or Type.Member | read</c> → its count and verdict.</summary>
    private static readonly SortedDictionary<string, (int Count, Verdict Verdict)> RecordedSites = new(StringComparer.Ordinal)
    {
        // PERFORM [WITH] LOCATION: bare LOCATION is the 2023 phrase only where §2023:8.9 reserves the word; below 2023
        // `PERFORM LOCATION` is an out-of-line PERFORM of a paragraph named LOCATION.
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4 | performLocationPhrase | is2023"] = (1, Verdict.WordStatus),
        // OPEN's RETRY phrase: RETRY is a §2023:8.9 user word below 2002 and sits in the file-name list.
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | openClause | is2002"] = (1, Verdict.WordStatus),
        // SET LOCALE: setLocaleAhead's `|| Edition.Has(2002)` decides whether LOCALE and USER-DEFAULT are §2023:8.9 user
        // words (two receivers of a COBOL-85 SET) or the Format-11 keywords.
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | setLocaleStatement | setLocaleAhead"] = (1, Verdict.WordStatus),
        // The bare-verb facility statements COMMIT and ROLLBACK: is the verb reserved here (below 2023 `COMMIT.` is a
        // paragraph header). VALIDATE left this read for the union grammar and its introduction gate (kb/Work PB3148).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | statement | facilityWord"] = (2, Verdict.WordStatus),
        // §2023:14.5.3.3: a Table 12 [NOT] phrase joins the innermost open statement whose general format, as the edition
        // prints it, admits it (kb/Work PB3830).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | conditionalPhrases | conditionalPhraseAssociates"] = (1, Verdict.PhraseAssociation),
        // DISPLAY's operand loop stops at COL / COLS / COLUMNS only where §2023:8.9 reserves them (kb/Work PB260).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | displayStatement | screenPositionAhead"] = (1, Verdict.WordStatus),
        // The SPECIAL-NAMES CRT STATUS and CURSOR clauses: CRT and CURSOR are reserved from 2002.
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | specialNameEntry | reservedHere"] = (2, Verdict.WordStatus),
        // The generated user-word slot (single-sourced from cobol-words.json): a keyword that continues the
        // enclosing format is not a user word here, and a declared reservation-gated word is recorded.
        // The list-end predicate, ONE per loop that can take a user word and end at a keyword (kb/Work PB6811 moved it from the 67
        // keyword alternatives of the generated cobolWord to the loops' bodies): a keyword that continues the enclosing format is
        // not a user word here (OperandListKeywordDriftTests derives the loops from the ATN).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | indexNameList | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | occursKeyClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | valueClause | keywordContinuesHere"] = (2, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | valueItem | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | alphabetDefinition | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | classValueSet | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | repositoryEntry | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | symbolicCharacterEntry | keywordContinuesHere"] = (2, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | symbolicCharactersClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | applyCommitClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | fileCollatingSequenceClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | inspectCountPhrase | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | multipleFileClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4 | sameClause | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | declarativeSection | keywordContinuesHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | procedureDivision | keywordContinuesHere"] = (3, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | sectionDefinition | keywordContinuesHere"] = (1, Verdict.WordStatus),
        // The TO-less pointer operand yields to a keyword of what follows the usage in THIS entry, read through the same
        // word-status question as the generated user-word slot (kb/Work PB848, PB4235).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | dataPointerUsage | pointerOperandHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | functionPointerUsage | pointerOperandHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | programPointerUsage | pointerOperandHere"] = (1, Verdict.WordStatus),
        // The optional entry-name yields to the clause a word §2023:8.9 reserves here begins (kb/Work PB845, PB2501).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4 | dataDescriptionEntry | entryNameHere"] = (1, Verdict.WordStatus),
        // ... and of the report group description entry, whose §2023:13.15.2 format prints the same optional name (kb/Work PB4889).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolReportWriter.g4 | reportGroupEntry | entryNameHere"] = (1, Verdict.WordStatus),
        // ... and of the screen description entry, whose §2023:13.17.2 format prints the same optional name (kb/Work PB4890).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolScreen.g4 | screenDescriptionEntry | entryNameHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolWords.g4 | reservedGatedWord | gatedDeclaration"] = (1, Verdict.WordStatus),
        // The computer-name slot takes a reservation-gated word only where §2023:8.9 leaves it free here; where it reserves the
        // word the optional name is skipped for the construct the word heads (kb/Work PB5804).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolEnvironment.g4 | computerName | gatedWordFreeHere"] = (1, Verdict.WordStatus),
        // A paragraph or section header names a word §2023:8.9 reserves here only where its period or SECTION follows it;
        // elsewhere the word is its keyword (a stray END-DISPLAY beginning a sentence, kb/Work PB4132 review R1-1).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | paragraphName | procedureHeaderHere"] = (1, Verdict.WordStatus),
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolProcedure.g4 | sectionName | procedureHeaderHere"] = (1, Verdict.WordStatus),
        // The lexer: the Annex C spelling of a word at the edition, and whether a '(' after a word the edition
        // reserves can open a subscript (kb/Work PB1465).
        ["src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolLexer.g4 | LPAREN | OnDefaultLParen"] = (1, Verdict.WordStatus),
        // The error strategy names a syntax error on a reserved word §2023:8.9 reserves here (a reservation-gated word, or a
        // verb a statement begins with, kb/Work PB4208), written where a user-defined word stands, as that word's §2023:8.9
        // violation (COBOL0901), ranked with its other diagnoses of the token and not when the word begins the statement
        // that follows an incomplete one (kb/Work PB693, PB4132, PB4207). Every recovery of such a word reads the same
        // decision: the resynchronization after the report consumes the word as the operand it stood for, never resuming
        // at it (kb/Work PB3248); the single-token deletion, asking it before its report, deletes it (review R3-1 of the
        // PB4133 branch); and the single-token substitution reads it as the name (kb/Work PB4218).
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | CobolErrorStrategy.ReservedWordUse | ReservedUserWordViolation"] = (1, Verdict.WordStatus),
        // ... and a reserved word written where a data entry's NAME is due (`01 MOVE PIC X.`, ISO §2023:13.16.3 SR4) is that same §2023:8.9
        // violation, never the closed format's "not a clause" residue: whether the word is reserved at the edition decides only
        // which of the two reports the position draws (kb/Work PB4604). It refuses nothing the parse had not refused.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | ParseErrorDiagnoses.ClosedFormatResidue | ReservedAsAName"] = (1, Verdict.WordStatus),
        // ... and a syntax error a word §2023:8.9 reserves here explains by standing in a procedure-name slot, where the parse
        // read it as its keyword (kb/Work PB4229): whether the word is reserved at the edition decides only whether it is
        // a candidate for that report (COBOL0901). It refuses nothing the error had not refused and gates no construct.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | CobolErrorStrategy.Report | ReservedProcedureName"] = (1, Verdict.WordStatus),
        // ... and a syntax error inside an entry that wrote no name, where the keyword after the level-number began a clause and the
        // entry reads whole with that word as its name (`01 CLASS PIC X.`, kb/Work PB382): whether the word is reserved at the edition
        // decides only whether it is a candidate for that report (COBOL0901). It refuses nothing the error had not refused.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | CobolErrorStrategy.Report | ReservedEntryName"] = (1, Verdict.WordStatus),
        // ... and the sentence that is a reservation-gated verb alone (`FREE.`) is reported at its period and skipped whole where a
        // sentence may begin, because the paragraph-header reading procedureHeaderHere refuses for it is what the prediction keeps
        // alive beside the statement's (kb/Work PB4494): whether the verb is reserved at the edition decides only where the
        // report stands and that the sentences after it keep theirs. It refuses nothing the parse had not refused.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | CobolErrorStrategy.SkipsBareVerbSentences | HeaderReadingRefused"] = (1, Verdict.DiagnosisOnly),
        // The error strategy's COBOL5506 sentence names the keywords EXPECTED at a refused token, leaving out each one a
        // general format of the compile edition cannot print (kb/Work PB4174, PrintsKeyword): a word the §2023:8.9 table proves
        // a LATER edition introduced, or a §2023:8.10 context-sensitive word first listed at a LATER edition
        // (ContextSensitiveWordEntry.Introduced). Every other word is named: one reserved at the edition, one a later
        // edition dropped (WORDS at 2023; COBOL and PHYSICAL, which 2023 formats underline though its §2023:8.9 omits them), one in
        // neither table, and the words a format spells where §2023:8.9 leaves them free (IsKeywordWhereFree). It refuses nothing
        // itself and gates no construct.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | ParseErrorDiagnoses.KindNotAdmitted | PrintsKeyword"] = (1, Verdict.DiagnosisOnly),
        // ⛔ THE ERROR STRATEGY'S DIAGNOSES READ THE EDITION ONE WAY (kb/Work PB4950 review R1-2): EditionOf, through EditionInForce, so a syntax
        // diagnostic cites the rule of the edition in force (CiteAt, a closed format's refusal, the MOVE CORRESPONDING position, the
        // empty block, the GO TO complement, the COBOL0313 extension-word sentence). A recognizer that is no COBOL parser is an
        // internal error, never a later-edition default. Wording only: it refuses nothing and gates no construct.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | ParseErrorDiagnoses.EditionOf | EditionInForce"] = (1, Verdict.DiagnosisOnly),
        // The COBOL5506 sentence names a user-defined word where an operand is due only where the compile edition has one to write
        // (kb/Work PB4435, PrintsConstantName): where every word the position takes stands for a literal (§2023:13.10.3 SR2), the
        // word is a constant-name, and the constant entry is COBOL-2002's, so a COBOL-85 sentence names the literal alone.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolErrorStrategy.cs | ParseErrorDiagnoses.KindNotAdmitted | PrintsConstantName"] = (1, Verdict.DiagnosisOnly),
        // The listener: the gate's second witness notes a syntax error's offending reservation-gated word.
        ["src/WiseOwl.Cobol.Frontend/Parsing/ReservationGateRewriter.cs | OffenderWitness.SyntaxError | NoteGatedOffender"] = (1, Verdict.WordStatus),
        // The one re-lex loop (CobolTokenStream.UntilLexStable, kb/Work PB2735) decides whether a re-parse lexes differently
        // because a word the program declared is reserved at the edition; the whole group's parse and a recorded skeleton's
        // re-parse (FragmentParse.ParseUnit, kb/Work PB2104) both run it.
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolTokenStream.cs | CobolTokenStream.UntilLexStable | LexesDifferentlyFrom"] = (1, Verdict.WordStatus),
        // The carriers: the one token-stream preparation primes each lexer and hands each parser the edition
        // (CobolTokenStream, kb/Work PB2735), and its callers pass the edition on: the driver's whole-group parser and the
        // fragment parser's three entries (a directive expression parses at the newest edition's word status; a parameterized
        // definition's expansion and a published skeleton at the edition they were written under).
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolTokenStream.cs | CobolTokenStream.Lexer | PrimeLexer"] = (1, Verdict.Carrier),
        ["src/WiseOwl.Cobol.Frontend/Parsing/CobolTokenStream.cs | CobolTokenStream.Parser | Edition="] = (1, Verdict.Carrier),
        ["src/WiseOwl.Cobol.Frontend/Parsing/FragmentParse.cs | FragmentParse.Parse | CobolTokenStream.Parser"] = (1, Verdict.Carrier),
        ["src/WiseOwl.Cobol.Frontend/Parsing/FragmentParse.cs | FragmentParse.ParseTokens | CobolTokenStream.Parser"] = (1, Verdict.Carrier),
        ["src/WiseOwl.Cobol.Frontend/Parsing/FragmentParse.cs | FragmentParse.ParseUnit | CobolTokenStream.Parser"] = (1, Verdict.Carrier),
        ["src/WiseOwl.Cobol.Frontend/Pipeline/FrontendDriver.cs | FrontendDriver.NewParser | CobolTokenStream.Parser"] = (1, Verdict.Carrier),
    };

    // ── The rule, applied ─────────────────────────────────────────────────────────────────────────────────────────

    private const string ParserBase = "src/WiseOwl.Cobol.Frontend/Parsing/CobolParserCoreBase.cs";
    private const string LexerGrammar = "src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolLexer.g4";
    private const string LexerBase = "src/WiseOwl.Cobol.Frontend/Parsing/CobolLexerBase.cs";
    private const string RetypeStage = "src/WiseOwl.Cobol.Frontend/Parsing/TokenRetypes.cs";

    [Fact]
    public void EditionReads_AreExactlyTheAdjudicatedSet()
    {
        var model = EditionReadModel.Compute();

        var computedMembers = new SortedDictionary<string, string[]>(StringComparer.Ordinal)
        {
            [ParserBase] = [.. model.ParserReads.Keys.Order(StringComparer.Ordinal)],
            [LexerBase] = [.. model.LexerReads.Keys.Order(StringComparer.Ordinal)],
            [RetypeStage] = [.. model.RetypeReads.Keys.Order(StringComparer.Ordinal)],
        };
        foreach (var g in model.DerivedReads.GroupBy(d => d.Rel))
            computedMembers[g.Key] = [.. (computedMembers.GetValueOrDefault(g.Key) ?? [])
                .Concat(g.Select(d => $"{d.Type}.{d.Member}")).Distinct().Order(StringComparer.Ordinal)];
        var problems = new List<string>();
        foreach (var file in computedMembers.Keys.Union(RecordedMembers.Keys).Order(StringComparer.Ordinal))
        {
            var members = computedMembers.GetValueOrDefault(file) ?? [];
            var recorded = RecordedMembers.GetValueOrDefault(file) ?? [];
            foreach (var m in members.Except(recorded)) problems.Add($"NEW edition read {file}#{m}");
            foreach (var m in recorded.Except(members)) problems.Add($"STALE recorded read {file}#{m}");
        }

        foreach (var (site, count) in model.Sites)
        {
            if (!RecordedSites.TryGetValue(site, out var r)) problems.Add($"NEW site {site} ×{count}");
            else if (r.Count != count) problems.Add($"site {site}: recorded ×{r.Count}, computed ×{count}");
        }

        foreach (var site in RecordedSites.Keys.Where(s => !model.Sites.ContainsKey(s)))
            problems.Add($"STALE recorded site {site}");

        Assert.True(problems.Count == 0,
            "the front end's edition reads drifted from the PB2291 verdict (kb/Work PB2291;"
            + " DESIGN-architecture-review §8.4). Adjudicate each one — ISO §2023:8.9 word status, or a construct gate that belongs in "
            + "VersionConformancePass — and record it:\n  " + string.Join("\n  ", problems)
            + "\n\nComputed inventory:\n" + model.Render());
    }

    /// <summary>The rule is not vacuous: each stage it reads contributes reads, each kind of site is found, and the
    /// lexer's primed fields are derived from the retype stage rather than assumed. A scanner that silently stopped
    /// finding bodies or members would empty the computed sets, and the comparison above would then report only
    /// STALE rows — this states the population directly.</summary>
    [Fact]
    public void TheRule_FindsReadsInEveryStage()
    {
        var model = EditionReadModel.Compute();
        Assert.Contains("is2002", model.ParserReads.Keys);
        Assert.Contains("ApplyEditionSpelling", model.LexerReads.Keys);
        Assert.Contains("PrimeLexer", model.RetypeReads.Keys);
        Assert.Equal(["_caseMappingEdition", "_reservedNonNames"], model.PrimedLexerFields.Order(StringComparer.Ordinal));
        Assert.Contains(model.Sites.Keys, s => s.EndsWith(".g4 | procedureDivision | keywordContinuesHere", StringComparison.Ordinal));
        Assert.Contains(model.Sites.Keys, s => s.EndsWith(".cs | OffenderWitness.SyntaxError | NoteGatedOffender", StringComparison.Ordinal));
        // The fixpoint is real: NextToken reaches the edition only through ApplyEditionSpelling.
        Assert.Contains("NextToken", model.LexerReads.Keys);
    }

    /// <summary>No recorded site is a construct gate: PB2291 found three, and kb/Work PB5007 and PB5025 moved them to
    /// VersionConformancePass. A new one is a D7 defect to fix, never a row to add (CLAUDE.md rule 4).</summary>
    [Fact]
    public void ConstructGates_AreNone()
        => Assert.DoesNotContain(RecordedSites, kv => kv.Value.Verdict == Verdict.ConstructGate);

    /// <summary>Edition STATE named directly is a site too, not only a call of a read (review finding w1092e R1-1): a
    /// grammar predicate spelling <c>{Edition.Has(2014)}?</c>, a lexer action naming a primed field, and a parser
    /// partial or <c>@members</c> member that reads <c>Edition</c> are each found; and a C# use of an outside-callable
    /// read is found whether it is called or read as a property. Applied to synthetic text, so the rule's reach is
    /// stated without a construct gate in the tree.</summary>
    [Fact]
    public void TheRule_SeesEditionStateNamedDirectly()
    {
        var model = EditionReadModel.Compute();

        var parserReads = EditionReadModel.ParserReadsOf(
            EditionReadModel.ParserMembersOf("protected bool newGate() => Edition.Has(2014);"));
        Assert.Equal(["newGate"], parserReads.Keys);

        const string parserGrammar = "parser grammar T;\nr\n    : {Edition.Has(2014)}? a\n    | {newGate()}? b\n    ;\n";
        Assert.Equal([("r", "Edition"), ("r", "newGate")],
            EditionReadModel.GrammarSites(parserGrammar, parserReads, EditionReadModel.ParserState));

        string primedField = model.PrimedLexerFields.Order(StringComparer.Ordinal).First();
        string lexerGrammar = $"lexer grammar L;\nX : 'x' {{{primedField} >= 2002}}? ;\n";
        Assert.Equal([("X", primedField)],
            EditionReadModel.GrammarSites(lexerGrammar, new Dictionary<string, bool>(), model.PrimedLexerFields));

        var root = CSharpSyntaxTree.ParseText(
            "class L { void M(P p) { var y = p.Level; p.Level = 2; p?.Note(); p.Note(); } }").GetRoot();
        Assert.Equal(["Level", "Note", "Note"],
            EditionReadModel.OutsideUses(root, new Dictionary<string, IReadOnlySet<string>> { ["parser"] = new HashSet<string> { "Level", "Note" } },
                    EditionReadModel.StagesOf([root]))
                .Select(u => u.Name));
    }

    /// <summary>A NESTED type of a stage is the stage (review finding w1092e R2-1): C# lets a nested type of
    /// <c>CobolParserCore</c> read the protected <c>Edition</c> getter and call the protected reads through a parser
    /// instance, so its members are reads when they reach edition state — directly or through another read — and a
    /// use of a stage's read is skipped as a site only when it sits inside THAT stage, never because of the file it
    /// is in: a second top-level type in a stage's file is a site source like any other.</summary>
    [Fact]
    public void TheRule_SeesTheStagesNestedTypes()
    {
        // The reviewer's two spellings, in a nested context class of a committed parser partial.
        var direct = EditionReadModel.ParserReadsOf(EditionReadModel.ParserMembersOf(
            "public partial class CompilationUnitContext { internal bool Strict(CobolParserCore p) => p.Edition.Has(2014); }"));
        Assert.Equal(["Strict"], direct.Keys);
        var throughRead = EditionReadModel.ParserReadsOf(EditionReadModel.ParserMembersOf(
            "protected bool userWordHere(string w) => Edition.Has(2014);"
            + " public partial class CompilationUnitContext { internal bool Strict(CobolParserCore p) => p.userWordHere(\"LOCALE\"); }"));
        Assert.Equal(["Strict", "userWordHere"], throughRead.Keys.Order(StringComparer.Ordinal));

        // The site arm: the parser's own nested type is the read arm's; a listener in the same file is a site.
        var root = CSharpSyntaxTree.ParseText(
            "public partial class CobolParserCore { public partial class C { bool S(CobolParserCore p) => p.userWordHere(\"X\"); } }"
            + " class Listener { bool T(CobolParserCore p) => p.userWordHere(\"Y\"); }").GetRoot();
        var uses = EditionReadModel.OutsideUses(root,
            new Dictionary<string, IReadOnlySet<string>> { ["parser"] = new HashSet<string> { "userWordHere" } },
            EditionReadModel.StagesOf([root])).ToList();
        Assert.Equal(["Listener"], uses.Select(u => u.Node.Ancestors().OfType<ClassDeclarationSyntax>().First().Identifier.Text));
    }

    /// <summary>A type DERIVED from a stage is the stage (review finding w1096b R1-1, first raised as w1092e R3-1): C#
    /// lets a subclass of <c>CobolParserCore</c> read the protected <c>Edition</c> getter and call the protected reads
    /// through <c>this</c>, and a subclass of <c>CobolLexer</c> call the lexer's, so the derivation is computed from
    /// the base lists (transitively), the derived members that reach edition state or a stage read are reads, a
    /// derived type's own use of a read is the read arm's, and an outside use of a derived read is a site.</summary>
    [Fact]
    public void TheRule_SeesTheStagesDerivedTypes()
    {
        // The reviewer's spelling, a type deriving from THAT one, a lexer subclass named by a qualified base, and a listener.
        var root = CSharpSyntaxTree.ParseText(
            "class StrictParser(ITokenStream s) : CobolParserCore(s) { public bool Strict() => Edition.Has(2014); bool Word() => reservedHere(\"LOCALE\"); }"
            + " sealed class Stricter(ITokenStream s) : StrictParser(s) { internal bool Both() => this.Strict(); int Plain() => 1; }"
            + " sealed class MyLexer(ICharStream c) : WiseOwl.Cobol.Frontend.Parsing.CobolLexer(c) { public bool Spelled() => ApplyEditionSpelling(); }"
            + " class Listener { bool T(StrictParser p) => p.Strict(); }").GetRoot();
        var stages = EditionReadModel.StagesOf([root]);
        Assert.Equal(("parser", "parser", "lexer"), (stages["StrictParser"], stages["Stricter"], stages["MyLexer"]));
        Assert.False(stages.ContainsKey("Listener"));

        (string, SyntaxNode)[] trees = [("Synthetic.cs", root)];
        var parser = EditionReadModel.DerivedReadsOf(trees, stages, "parser", EditionReadModel.ParserState,
            new Dictionary<string, bool> { ["reservedHere"] = false });
        Assert.Equal(["StrictParser.Strict", "StrictParser.Word", "Stricter.Both"],
            parser.Select(d => $"{d.Type}.{d.Member}").Order(StringComparer.Ordinal));
        Assert.Equal(["Both", "Strict"], parser.Where(d => d.Outside).Select(d => d.Member).Order(StringComparer.Ordinal));
        var lexer = EditionReadModel.DerivedReadsOf(trees, stages, "lexer", new HashSet<string>(),
            new Dictionary<string, bool> { ["ApplyEditionSpelling"] = false });
        Assert.Equal(["MyLexer.Spelled"], lexer.Select(d => $"{d.Type}.{d.Member}"));

        var uses = EditionReadModel.OutsideUses(root,
            new Dictionary<string, IReadOnlySet<string>> { ["parser"] = new HashSet<string> { "Strict" } }, stages).ToList();
        Assert.Equal(["Listener"], uses.Select(u => u.Node.Ancestors().OfType<ClassDeclarationSyntax>().First().Identifier.Text));
    }

    /// <summary>Outside the parser and lexer, edition state cannot be read at all, which is what lets the C# arm of
    /// the rule look only for reads: the parser's <c>Edition</c> getter is protected (a listener writing
    /// <c>parser.Edition.Has(2002)</c> does not compile) while the front end can still set it, and every primed lexer
    /// field is private.</summary>
    [Fact]
    public void TheParsersEdition_IsWriteOnlyOutsideIt()
    {
        var edition = typeof(CobolParserCoreBase).GetProperty(nameof(CobolParserCoreBase.Edition));
        Assert.NotNull(edition);
        Assert.True(edition.GetMethod is { IsFamily: true },
            "CobolParserCoreBase.Edition's getter must be protected: an outside read is an edition read no inventory sees");
        Assert.True(edition.SetMethod is { IsPublic: true }, "the front end hands the parser its edition");

        var model = EditionReadModel.Compute();
        foreach (string field in model.PrimedLexerFields)
            Assert.True(typeof(CobolLexerBase).GetField(field, BindingFlags.Instance | BindingFlags.NonPublic) is { IsPrivate: true },
                $"CobolLexer.{field} is primed from the edition and must stay private");
    }

    /// <summary>The computed model: the reads of each stage, the primed lexer fields and the sites.</summary>
    private sealed class EditionReadModel
    {
        public required IReadOnlyDictionary<string, bool> ParserReads { get; init; }   // name → callable from outside
        public required IReadOnlyDictionary<string, bool> LexerReads { get; init; }
        public required IReadOnlyDictionary<string, bool> RetypeReads { get; init; }
        public required IReadOnlySet<string> PrimedLexerFields { get; init; }
        public required IReadOnlyList<DerivedRead> DerivedReads { get; init; }
        public required SortedDictionary<string, int> Sites { get; init; }

        /// <summary>A read declared by a type derived from a stage: its file, the derived type (the outermost one in
        /// that file), the member, and whether code outside the stage can call it.</summary>
        public sealed record DerivedRead(string Rel, string Type, string Member, bool Outside);

        public string Render()
        {
            var sb = new StringBuilder();
            sb.AppendLine($"  {ParserBase}: {string.Join(", ", ParserReads.Keys.Order(StringComparer.Ordinal))}");
            sb.AppendLine($"  {LexerBase}: {string.Join(", ", LexerReads.Keys.Order(StringComparer.Ordinal))}");
            sb.AppendLine($"  {RetypeStage}: {string.Join(", ", RetypeReads.Keys.Order(StringComparer.Ordinal))}");
            foreach (var d in DerivedReads) sb.AppendLine($"  {d.Rel}: {d.Type}.{d.Member} (derived)");
            foreach (var (site, n) in Sites) sb.AppendLine($"  {site} ×{n}");
            return sb.ToString();
        }

        public static EditionReadModel Compute()
        {
            // The parser: the superclass, every committed partial of the generated parser and any parser grammar's
            // @members — their members that reach the parser's Edition property.
            var parserBodies = new List<MemberDeclarationSyntax>(ClassBodies(File.ReadAllText(Repo(ParserBase)), "CobolParserCoreBase"));
            foreach (var path in SourceFiles().Where(p => IsPartialOf(File.ReadAllText(p), ParserType)))
                parserBodies.AddRange(ClassBodies(File.ReadAllText(path), ParserType));
            foreach (var path in Grammars().Where(p => Rel(p) != LexerGrammar))
                foreach (var (_, body) in NamedActions(File.ReadAllText(path), "members"))
                    parserBodies.AddRange(ParserMembersOf(body));
            var parserReads = ParserReadsOf(parserBodies);

            // The retype stage: its members whose syntax names an EditionInfo.
            var retypeMembers = Members(ClassBodies(File.ReadAllText(Repo(RetypeStage)), "TokenRetypes"));
            var retypeReads = Fixpoint(retypeMembers, ids => ids.Overlaps(RetypeState), exclude: []);

            // The lexer: its superclass (kb/Work PB2726), any @members, and every committed partial of CobolLexer.
            string lexerText = File.ReadAllText(Repo(LexerGrammar));
            var lexerBodies = new List<MemberDeclarationSyntax>(ClassBodies(File.ReadAllText(Repo(LexerBase)), LexerBaseType));
            foreach (var (_, body) in NamedActions(lexerText, "members"))
                lexerBodies.AddRange(ClassBodies($"partial class CobolLexer {{ {body} }}", "CobolLexer"));
            foreach (var path in SourceFiles().Where(p => IsPartialOf(File.ReadAllText(p), LexerType)))
                lexerBodies.AddRange(ClassBodies(File.ReadAllText(path), LexerType));
            var lexerMembers = Members(lexerBodies);
            var lexerFields = lexerBodies.OfType<FieldDeclarationSyntax>().Where(f => f.Parent is TypeDeclarationSyntax { Identifier.Text: LexerType or LexerBaseType })
                .SelectMany(f => f.Declaration.Variables.Select(v => v.Identifier.Text)).ToHashSet(StringComparer.Ordinal);

            // The primed fields: a retype read calls a lexer SETTER (an invocation on a CobolLexer parameter) with an
            // argument that reaches its EditionInfo parameter, and the lexer fields that setter's body names are edition
            // state from then on. (A setter fed only from other state — the >>COBOL-WORDS plan — primes nothing.)
            var setters = new HashSet<string>(StringComparer.Ordinal);
            foreach (var m in retypeMembers.Where(m => retypeReads.ContainsKey(m.Key)).SelectMany(m => m.Value.Nodes))
            {
                var parameters = m.DescendantNodes().OfType<ParameterSyntax>().ToList();
                var lexerParams = parameters.Where(p => p.Type?.ToString() == "CobolLexer")
                    .Select(p => p.Identifier.Text).ToHashSet(StringComparer.Ordinal);
                var editionParams = parameters.Where(p => p.Type?.ToString() == "EditionInfo")
                    .Select(p => p.Identifier.Text).ToHashSet(StringComparer.Ordinal);
                foreach (var inv in m.DescendantNodes().OfType<InvocationExpressionSyntax>())
                    if (inv.Expression is MemberAccessExpressionSyntax { Expression: IdentifierNameSyntax recv } ma
                        && lexerParams.Contains(recv.Identifier.Text)
                        && inv.ArgumentList.DescendantNodes().OfType<IdentifierNameSyntax>()
                              .Any(id => editionParams.Contains(id.Identifier.Text)))
                        setters.Add(ma.Name.Identifier.Text);
            }

            var primed = new HashSet<string>(StringComparer.Ordinal);
            foreach (var s in setters)
                if (lexerMembers.TryGetValue(s, out var info))
                    primed.UnionWith(info.Identifiers.Where(lexerFields.Contains));
            var lexerReads = Fixpoint(lexerMembers, ids => ids.Overlaps(primed), exclude: setters);

            // The stages' DERIVED types (review finding w1096b R1-1): a type deriving from a stage reads its protected
            // state and calls its protected reads through `this`, so its members are reads just as a nested type's
            // are. The derivation is computed from the base lists of src/, to a fixpoint (a file can only derive from
            // a stage it names, so only those files are parsed).
            var sources = SourceFiles().Select(p => (Rel: Rel(p), Text: File.ReadAllText(p))).ToList();
            var roots = new Dictionary<string, SyntaxNode>(StringComparer.Ordinal);
            SyntaxNode RootOf((string Rel, string Text) s) =>
                roots.TryGetValue(s.Rel, out var r) ? r : roots[s.Rel] = CSharpSyntaxTree.ParseText(s.Text).GetRoot();
            var stages = StagesOf([]);
            for (int known = 0; known != stages.Count;)
            {
                known = stages.Count;
                var names = stages.Keys.ToList();
                stages = StagesOf(sources.Where(s => names.Any(n => s.Text.Contains(n, StringComparison.Ordinal))).Select(RootOf));
            }

            var parsed = roots.Select(kv => (kv.Key, kv.Value)).ToList();
            List<DerivedRead> derived =
            [
                .. DerivedReadsOf(parsed, stages, ParserStage, ParserState, parserReads),
                .. DerivedReadsOf(parsed, stages, LexerStage, primed, lexerReads),
                .. DerivedReadsOf(parsed, stages, RetypeStageName, RetypeState, retypeReads),
            ];

            // Sites, 1: the predicate and action bodies of every grammar — a read, or the stage's edition state named
            // directly (the parser's Edition, a primed lexer field).
            var sites = new SortedDictionary<string, int>(StringComparer.Ordinal);
            foreach (var path in Grammars())
            {
                string rel = Rel(path);
                bool lexer = rel == LexerGrammar;
                foreach (var (rule, id) in GrammarSites(File.ReadAllText(path), lexer ? lexerReads : parserReads,
                             lexer ? primed : ParserState))
                    Bump(sites, $"{rel} | {rule} | {id}");
            }

            // Sites, 2: every other C# member in src/ that calls or reads a read callable from outside its stage, and
            // every front-end DRIVER member that hands edition state to a parser (`Edition = …`) — plus, one level up,
            // each call of a non-private driver member that does so, which passes edition state on (the fragment
            // parser's callers). Edition state itself is unreadable here: the parser's getter is protected and the
            // primed lexer fields are private (TheParsersEdition_IsWriteOnlyOutsideIt).
            // A use inside a read's OWN stage (nested types included) is the read arm's, not a site; every file is
            // parsed, so a second top-level type in a stage's file is a site source like any other.
            IReadOnlySet<string> Callable(IReadOnlyDictionary<string, bool> reads, string stage) =>
                OutsideCallable(reads).Union(derived.Where(d => d.Outside && stages[d.Type] == stage).Select(d => d.Member))
                    .ToHashSet(StringComparer.Ordinal);
            var outside = new Dictionary<string, IReadOnlySet<string>>(StringComparer.Ordinal)
            {
                [ParserStage] = Callable(parserReads, ParserStage),
                [LexerStage] = Callable(lexerReads, LexerStage),
                [RetypeStageName] = Callable(retypeReads, RetypeStageName),
            };
            var trees = new List<(string Rel, SyntaxNode Root)>();
            foreach (var source in sources)
            {
                bool frontEnd = source.Rel.StartsWith("src/WiseOwl.Cobol.Frontend/", StringComparison.Ordinal);
                if (!outside.Values.SelectMany(n => n).Any(n => source.Text.Contains(n, StringComparison.Ordinal)) && !frontEnd) continue;
                trees.Add((source.Rel, RootOf(source)));
            }

            var drivers = new HashSet<string>(StringComparer.Ordinal);   // "Type.Member" of a non-private hand-off
            foreach (var (rel, root) in trees)
            {
                foreach (var (node, name) in OutsideUses(root, outside, stages))
                    Bump(sites, $"{rel} | {SiteOf(node)} | {name}");

                if (!rel.StartsWith("src/WiseOwl.Cobol.Frontend/", StringComparison.Ordinal)) continue;
                foreach (var a in root.DescendantNodes().OfType<AssignmentExpressionSyntax>())
                {
                    string? target = a.Left switch
                    {
                        IdentifierNameSyntax id when a.Parent is InitializerExpressionSyntax => id.Identifier.Text,
                        MemberAccessExpressionSyntax ma => ma.Name.Identifier.Text,
                        _ => null,
                    };
                    if (target is null || !ParserState.Contains(target) || StageOf(a, stages) == ParserStage) continue;
                    Bump(sites, $"{rel} | {SiteOf(a)} | {target}=");
                    if (a.Ancestors().OfType<MemberDeclarationSyntax>().FirstOrDefault(m => m is not BaseTypeDeclarationSyntax) is { } md
                        && !md.Modifiers.Any(m => m.IsKind(SyntaxKind.PrivateKeyword)))
                        drivers.Add(SiteOf(a));
                }
            }

            foreach (var path in SourceFiles())
            {
                string text = File.ReadAllText(path);
                if (!drivers.Any(d => text.Contains(d, StringComparison.Ordinal))) continue;
                string rel = Rel(path);
                foreach (var inv in CSharpSyntaxTree.ParseText(text).GetRoot().DescendantNodes().OfType<InvocationExpressionSyntax>())
                    if (inv.Expression is MemberAccessExpressionSyntax { Expression: IdentifierNameSyntax type } ma
                        && drivers.Contains($"{type.Identifier.Text}.{ma.Name.Identifier.Text}")
                        && SiteOf(inv) is var site && !drivers.Contains(site))
                        Bump(sites, $"{rel} | {site} | {type.Identifier.Text}.{ma.Name.Identifier.Text}");
            }

            return new EditionReadModel
            {
                ParserReads = parserReads, LexerReads = lexerReads, RetypeReads = retypeReads,
                PrimedLexerFields = primed, DerivedReads = derived, Sites = sites,
            };
        }

        private static void Bump(SortedDictionary<string, int> d, string key) => d[key] = d.GetValueOrDefault(key) + 1;

        /// <summary>The parser's edition state: the one property every parser read reaches, excluded from the reads
        /// themselves and named directly by a site.</summary>
        public static readonly IReadOnlySet<string> ParserState = new HashSet<string>(["Edition"], StringComparer.Ordinal);

        /// <summary>The retype stage's edition state: the <c>EditionInfo</c> its reads take.</summary>
        private static readonly IReadOnlySet<string> RetypeState = new HashSet<string>(["EditionInfo"], StringComparer.Ordinal);

        private const string ParserType = "CobolParserCore";
        private const string LexerType = "CobolLexer";
        private const string LexerBaseType = "CobolLexerBase";
        private const string ParserStage = "parser";
        private const string LexerStage = "lexer";
        private const string RetypeStageName = "retype";

        /// <summary>The NAMED stage types, whose members — nested types' included — ARE a stage: code lexically inside
        /// one reads that stage's state directly, so its uses of the stage's own reads are reads, never sites. The
        /// types derived from them join their stage (<see cref="StagesOf"/>).</summary>
        private static readonly IReadOnlyDictionary<string, string> StageTypes = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["CobolParserCoreBase"] = ParserStage,
            [ParserType] = ParserStage,
            [LexerType] = LexerStage,
            [LexerBaseType] = LexerStage,
            ["TokenRetypes"] = RetypeStageName,
        };

        /// <summary>The stage of every type: the named <see cref="StageTypes"/>, plus each type declared in
        /// <paramref name="roots"/> whose base list names a stage type, transitively.</summary>
        public static IReadOnlyDictionary<string, string> StagesOf(IEnumerable<SyntaxNode> roots)
        {
            var stages = new Dictionary<string, string>(StageTypes, StringComparer.Ordinal);
            var derivable = roots.SelectMany(r => r.DescendantNodes().OfType<TypeDeclarationSyntax>())
                .Where(t => t.BaseList is not null).ToList();
            for (bool grew = true; grew;)
            {
                grew = false;
                foreach (var t in derivable.Where(t => !stages.ContainsKey(t.Identifier.Text)))
                    if (t.BaseList!.Types.Select(b => stages.GetValueOrDefault(SimpleName(b.Type))).FirstOrDefault(s => s is not null) is { } stage)
                    {
                        stages[t.Identifier.Text] = stage;
                        grew = true;
                    }
            }

            return stages;
        }

        private static string SimpleName(TypeSyntax type) => type switch
        {
            QualifiedNameSyntax q => SimpleName(q.Right),
            AliasQualifiedNameSyntax a => SimpleName(a.Name),
            SimpleNameSyntax s => s.Identifier.Text,
            _ => type.ToString(),
        };

        /// <summary>The reads the types DERIVED from <paramref name="stage"/> declare: their members (nested types'
        /// included) whose syntax reaches the stage's <paramref name="state"/> or one of its
        /// <paramref name="stageReads"/>, or another derived read, to a fixpoint. Each is reported under the
        /// outermost derived type of its file.</summary>
        public static List<DerivedRead> DerivedReadsOf(IEnumerable<(string Rel, SyntaxNode Root)> trees,
            IReadOnlyDictionary<string, string> stages, string stage, IReadOnlySet<string> state,
            IReadOnlyDictionary<string, bool> stageReads)
        {
            var declared = new List<(string Rel, string Type, MemberDeclarationSyntax Member)>();
            foreach (var (rel, root) in trees)
                foreach (var t in root.DescendantNodes().OfType<TypeDeclarationSyntax>())
                    if (!StageTypes.ContainsKey(t.Identifier.Text) && stages.GetValueOrDefault(t.Identifier.Text) == stage
                        && !t.Ancestors().OfType<BaseTypeDeclarationSyntax>().Any(a => stages.ContainsKey(a.Identifier.Text)))
                        declared.AddRange(t.DescendantNodes().OfType<MemberDeclarationSyntax>()
                            .Where(m => m is MethodDeclarationSyntax or PropertyDeclarationSyntax)
                            .Select(m => (rel, t.Identifier.Text, m)));

            var reads = Fixpoint(Members(declared.Select(d => d.Member)),
                ids => ids.Overlaps(state) || ids.Overlaps(stageReads.Keys), exclude: [.. state]);
            return [.. declared.Select(d => (d.Rel, d.Type, Name: MemberName(d.Member)!))
                .Where(d => reads.ContainsKey(d.Name))
                .Select(d => new DerivedRead(d.Rel, d.Type, d.Name, reads[d.Name])).Distinct()];
        }

        /// <summary>The stage <paramref name="node"/> sits lexically inside (its outermost stage type, derived ones
        /// included), or <see langword="null"/>.</summary>
        private static string? StageOf(SyntaxNode node, IReadOnlyDictionary<string, string> stages) =>
            node.Ancestors().OfType<BaseTypeDeclarationSyntax>()
                .Select(t => stages.GetValueOrDefault(t.Identifier.Text)).LastOrDefault(s => s is not null);

        private static IReadOnlySet<string> OutsideCallable(IReadOnlyDictionary<string, bool> reads) =>
            reads.Where(kv => kv.Value).Select(kv => kv.Key).ToHashSet(StringComparer.Ordinal);

        /// <summary>The parser's edition reads among <paramref name="bodies"/>: the members whose syntax reaches its
        /// <see cref="ParserState"/>, to a fixpoint.</summary>
        public static Dictionary<string, bool> ParserReadsOf(IEnumerable<MemberDeclarationSyntax> bodies) =>
            Fixpoint(Members(bodies), ids => ids.Overlaps(ParserState), exclude: [.. ParserState]);

        /// <summary>The members a parser grammar's <c>@members</c> (or a committed partial's body) adds.</summary>
        public static IEnumerable<MemberDeclarationSyntax> ParserMembersOf(string body) =>
            ClassBodies($"partial class {ParserType} {{ {body} }}", ParserType);

        /// <summary>Every <c>(rule, name)</c> where a predicate or action body of <paramref name="g4"/> names a read
        /// or the edition state itself.</summary>
        public static IEnumerable<(string Rule, string Name)> GrammarSites(string g4, IReadOnlyDictionary<string, bool> reads,
            IReadOnlySet<string> state) =>
            RuleActions(g4).SelectMany(a => Identifiers(a.Body).Where(id => reads.ContainsKey(id) || state.Contains(id))
                .Select(id => (a.Rule, id)));

        /// <summary>Every use of an outside-callable read in <paramref name="root"/> — called (<c>x.M()</c>,
        /// <c>x?.M()</c>) or read as a property (<c>x.P</c>) — from code outside that read's own stage (a type derived
        /// from the stage is inside it), but not an assignment to it. <paramref name="outside"/> maps each stage to
        /// its outside-callable reads; <paramref name="stages"/> maps each type to its stage (<see cref="StagesOf"/>).</summary>
        public static IEnumerable<(SyntaxNode Node, string Name)> OutsideUses(SyntaxNode root,
            IReadOnlyDictionary<string, IReadOnlySet<string>> outside, IReadOnlyDictionary<string, string> stages)
        {
            foreach (var node in root.DescendantNodes())
            {
                string? name = node switch
                {
                    MemberAccessExpressionSyntax ma => ma.Name.Identifier.Text,
                    MemberBindingExpressionSyntax mb => mb.Name.Identifier.Text,
                    _ => null,
                };
                if (name is null) continue;
                string? home = StageOf(node, stages);
                if (!outside.Any(kv => kv.Key != home && kv.Value.Contains(name))) continue;
                if (node.Parent is AssignmentExpressionSyntax a && a.Left == node) continue;
                yield return (node, name);
            }
        }

        private static bool IsPartialOf(string code, string type) =>
            Regex.IsMatch(code, $@"\bpartial\s+class\s+{type}\b");

        private static IEnumerable<string> Grammars() =>
            Directory.GetFiles(Repo("src/WiseOwl.Cobol.Frontend/Grammar"), "*.g4", SearchOption.AllDirectories)
                .Where(IsSourcePath).Order(StringComparer.Ordinal);

        /// <summary><c>Type.Member</c> enclosing <paramref name="node"/>.</summary>
        private static string SiteOf(SyntaxNode node)
        {
            string type = node.Ancestors().OfType<BaseTypeDeclarationSyntax>().FirstOrDefault()?.Identifier.Text ?? "?";
            string member = node.Ancestors().OfType<MemberDeclarationSyntax>()
                .FirstOrDefault(a => a is not BaseTypeDeclarationSyntax) is { } md ? MemberName(md) ?? "?" : "?";
            return $"{type}.{member}";
        }

        private static string Repo(string rel) => TestRepo.Within("src/WiseOwl.Cobol.Frontend/", rel);

        private static string Rel(string path) => Path.GetRelativePath(TestRepo.Root, path).Replace('\\', '/');

        private static bool IsSourcePath(string p)
        {
            string r = Rel(p);
            return !r.Contains("/obj/", StringComparison.Ordinal) && !r.Contains("/bin/", StringComparison.Ordinal)
                && !r.Contains("/Generated/", StringComparison.Ordinal);
        }

        private static IEnumerable<string> SourceFiles() =>
            Directory.GetFiles(TestRepo.Src(), "*.cs", SearchOption.AllDirectories).Where(IsSourcePath).Order(StringComparer.Ordinal);

        /// <summary>The members of every declaration of <paramref name="type"/> in <paramref name="code"/>, the
        /// members of its NESTED types included (review finding w1092e R2-1): a nested type reads its container's
        /// protected and private state through an instance, so it is the stage as much as a direct member is.</summary>
        private static IEnumerable<MemberDeclarationSyntax> ClassBodies(string code, string type) =>
            CSharpSyntaxTree.ParseText(code).GetRoot().DescendantNodes().OfType<TypeDeclarationSyntax>()
                .Where(t => t.Identifier.Text == type)
                .SelectMany(t => t.DescendantNodes().OfType<MemberDeclarationSyntax>().Where(m => m is not BaseTypeDeclarationSyntax));

        private sealed record MemberInfo(List<MemberDeclarationSyntax> Nodes, HashSet<string> Identifiers, bool Outside);

        /// <summary>Methods and properties by name (overloads merged): the identifiers their syntax names, and whether
        /// anything outside the type can call them.</summary>
        private static Dictionary<string, MemberInfo> Members(IEnumerable<MemberDeclarationSyntax> nodes)
        {
            var result = new Dictionary<string, MemberInfo>(StringComparer.Ordinal);
            foreach (var n in nodes.Where(n => n is MethodDeclarationSyntax or PropertyDeclarationSyntax))
            {
                string name = MemberName(n)!;
                bool outside = !n.Modifiers.Any(m => m.IsKind(SyntaxKind.PrivateKeyword))
                               && n.Modifiers.Any(m => m.IsKind(SyntaxKind.PublicKeyword) || m.IsKind(SyntaxKind.InternalKeyword));
                if (!result.TryGetValue(name, out var info))
                    result[name] = info = new MemberInfo([], new HashSet<string>(StringComparer.Ordinal), outside);
                info.Nodes.Add(n);
                info.Identifiers.UnionWith(n.DescendantNodes().OfType<IdentifierNameSyntax>().Select(i => i.Identifier.Text));
                if (outside && !info.Outside) result[name] = info with { Outside = true };
            }

            return result;
        }

        private static string? MemberName(MemberDeclarationSyntax n) => n switch
        {
            MethodDeclarationSyntax m => m.Identifier.Text,
            PropertyDeclarationSyntax p => p.Identifier.Text,
            ConstructorDeclarationSyntax c => c.Identifier.Text,
            FieldDeclarationSyntax f => f.Declaration.Variables.FirstOrDefault()?.Identifier.Text,
            _ => null,
        };

        /// <summary>The members whose syntax reaches edition state (<paramref name="seed"/>) or names another such
        /// member, to a fixpoint: name → callable from outside the stage.</summary>
        private static Dictionary<string, bool> Fixpoint(Dictionary<string, MemberInfo> members,
            Func<HashSet<string>, bool> seed, IReadOnlyCollection<string> exclude)
        {
            var reads = new Dictionary<string, bool>(StringComparer.Ordinal);
            bool grew = true;
            while (grew)
            {
                grew = false;
                foreach (var (name, info) in members)
                {
                    if (reads.ContainsKey(name) || exclude.Contains(name)) continue;
                    if (seed(info.Identifiers) || info.Identifiers.Any(i => i != name && reads.ContainsKey(i)))
                    {
                        reads[name] = info.Outside;
                        grew = true;
                    }
                }
            }

            return reads;
        }

        /// <summary>The identifiers a predicate or action body names outside its string and character literals.</summary>
        private static IEnumerable<string> Identifiers(string body)
        {
            var root = CSharpSyntaxTree.ParseText($"class __B {{ object __m() {{ return {body.Trim().TrimEnd(';')}; }} }}").GetRoot();
            // An action is a statement list rather than an expression; parse it as a block when the expression form fails.
            if (root.ContainsDiagnostics)
                root = CSharpSyntaxTree.ParseText($"class __B {{ void __m() {{ {body} }} }}").GetRoot();
            return root.DescendantNodes().OfType<IdentifierNameSyntax>().Select(i => i.Identifier.Text)
                .Where(i => i is not ("__B" or "__m"));
        }

        /// <summary>Every named action <c>@<paramref name="name"/> { … }</c> of a grammar.</summary>
        private static IEnumerable<(string Rule, string Body)> NamedActions(string g4, string name) =>
            Blocks(g4).Where(b => b.Kind == BlockKind.Named && b.Label == name).Select(b => (b.Label, b.Body));

        /// <summary>Every predicate <c>{…}?</c> and action <c>{…}</c> inside a rule, with the rule's name.</summary>
        private static IEnumerable<(string Rule, string Body)> RuleActions(string g4) =>
            Blocks(g4).Where(b => b.Kind == BlockKind.Rule).Select(b => (b.Label, b.Body));

        private enum BlockKind { Rule, Named, Other }

        /// <summary>A small scanner over ANTLR grammar text: skips comments, quoted literals and lexer character sets,
        /// tracks the rule a column-0 identifier opens, and yields every brace block — a named action (<c>@members</c>),
        /// an <c>options</c>/<c>tokens</c>/<c>channels</c> block, or a predicate or action inside a rule.</summary>
        private static IEnumerable<(BlockKind Kind, string Label, string Body)> Blocks(string g4)
        {
            string rule = "";
            string lastWord = "";
            bool fragmentPending = false;
            int i = 0;
            while (i < g4.Length)
            {
                char c = g4[i];
                if (c == '/' && i + 1 < g4.Length && g4[i + 1] == '/') { while (i < g4.Length && g4[i] != '\n') i++; continue; }
                if (c == '/' && i + 1 < g4.Length && g4[i + 1] == '*') { int e = g4.IndexOf("*/", i + 2, StringComparison.Ordinal); i = e < 0 ? g4.Length : e + 2; continue; }
                if (c is '\'' or '[') { i = SkipQuoted(g4, i, c == '[' ? ']' : '\''); continue; }
                if (char.IsLetter(c) || c == '_' || c == '@')
                {
                    int s = i;
                    // A named action's label may carry a scope (`@lexer::members`); no other word holds a colon.
                    while (i < g4.Length && (char.IsLetterOrDigit(g4[i]) || g4[i] is '_' or '@' || (g4[s] == '@' && g4[i] == ':'))) i++;
                    string word = g4[s..i];
                    bool col0 = s == 0 || g4[s - 1] == '\n';
                    if (fragmentPending) { rule = word; fragmentPending = false; }
                    else if (col0 && word == "fragment") fragmentPending = true;
                    else if (col0 && word is not ("parser" or "lexer" or "grammar" or "options" or "tokens" or "channels"
                                 or "import" or "mode") && !word.StartsWith('@'))
                        rule = word;
                    lastWord = word;
                    continue;
                }

                if (c == '{')
                {
                    int end = MatchBrace(g4, i);
                    string body = g4[(i + 1)..end];
                    var kind = lastWord.StartsWith('@') ? BlockKind.Named
                        : lastWord is "options" or "tokens" or "channels" ? BlockKind.Other : BlockKind.Rule;
                    string label = kind == BlockKind.Named ? lastWord[(lastWord.LastIndexOf(':') + 1)..].TrimStart('@') : rule;
                    yield return (kind, label, body);
                    i = end + 1;
                    lastWord = "";
                    continue;
                }

                if (!char.IsWhiteSpace(c)) lastWord = c.ToString();
                i++;
            }
        }

        private static int SkipQuoted(string s, int i, char close)
        {
            for (int j = i + 1; j < s.Length; j++)
            {
                if (s[j] == '\\') { j++; continue; }
                if (s[j] == close) return j + 1;
            }

            return s.Length;
        }

        /// <summary>The index of the brace closing the block opened at <paramref name="open"/>, skipping C# string,
        /// character and comment syntax inside it.</summary>
        private static int MatchBrace(string s, int open)
        {
            int depth = 0;
            for (int j = open; j < s.Length; j++)
            {
                char c = s[j];
                if (c == '/' && j + 1 < s.Length && s[j + 1] == '/') { while (j < s.Length && s[j] != '\n') j++; continue; }
                if (c == '/' && j + 1 < s.Length && s[j + 1] == '*') { int e = s.IndexOf("*/", j + 2, StringComparison.Ordinal); j = e < 0 ? s.Length : e + 1; continue; }
                if (c == '"') { j = SkipQuoted(s, j, '"') - 1; continue; }
                if (c == '\'') { j = SkipQuoted(s, j, '\'') - 1; continue; }
                if (c == '{') depth++;
                else if (c == '}' && --depth == 0) return j;
            }

            throw new InvalidOperationException($"unbalanced brace block at offset {open}");
        }
    }
}
