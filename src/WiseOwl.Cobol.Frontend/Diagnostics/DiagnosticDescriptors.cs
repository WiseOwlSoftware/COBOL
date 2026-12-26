// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// A descriptor for a frontend diagnostic: its code and its message template.
/// <para>⛔ NO SEVERITY. Every frontend descriptor names an ERROR, and that is decided by its emit path,
/// not declared beside it: a parser hint is the gloss <c>CobolErrorStrategy</c> puts on a syntax error, which
/// <c>CobolErrorListener.SyntaxError</c> reports as an error whatever the hint says, and the COPY failures (COBOL3620-3622)
/// leave the library text unincluded. Seventeen hint rows once declared <c>Warning</c> and were reported as errors; a
/// severity column no path reads cannot be stated falsely if it does not exist.</para>
/// </summary>
public sealed record DiagnosticDescriptor(
    string Code,
    string MessageTemplate)
{
    /// <summary>⛔ THE ONE COMPOSITION of this descriptor's message: <see cref="MessageTemplate"/> with
    /// <paramref name="args"/> substituted, or the template itself when there are none. A site that reports the descriptor
    /// passes its arguments here and never types the sentence again.</summary>
    public string Format(params object?[] args)
        => args.Length > 0 ? string.Format(System.Globalization.CultureInfo.InvariantCulture, MessageTemplate, args) : MessageTemplate;
}

/// <summary>
/// The frontend's own diagnostic descriptors: the generic parse error (COBOL0001), the parser's syntax hints
/// (COBOL0100–0313, chosen in <c>CobolErrorStrategy</c>), the parse-layer twins of <c>DiagnosticCatalog</c>
/// descriptors (each COBOL#### twin takes its code from the catalogue descriptor, so the two cannot drift) and the
/// COPY preprocessing errors (COBOL3620–3622). Every other compiler diagnostic is a <c>DiagnosticCatalog</c> descriptor
/// (<c>WiseOwl.Cobol.Editions.Diagnostics</c>).
/// </summary>
public static class DiagnosticDescriptors
{
    // ══════════════════════════════════════
    // COBOL0001: Generic parse error
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL0001 = new("COBOL0001",
        "{0}");

    // ══════════════════════════════════════
    // COBOL0100: Parser — a misplaced OCCURS KEY phrase ({0} the word as written, {1} the edition's general format)
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL0100 = new("COBOL0100",
        "{0} KEY is out of place: the OCCURS clause writes its ASCENDING and DESCENDING KEY phrases before its INDEXED BY phrase ({1}).");
    // COBOL0101-0107 were "may not be supported" / "not yet supported" hints keyed on a word's spelling, each
    // claiming a limitation the compiler does not have: 0104 (OCCURS DEPENDING ON), 0105 (INSPECT CONVERTING) and
    // 0106 (INITIALIZE REPLACING) are not defined; neither are 0101 (BLANK WHEN ZERO), 0102 (SET), 0103 (SEARCH) and
    // 0107 (EVALUATE ALSO).

    // COBOL0200 ("STATUS is a reserved word here") and COBOL0201 ("PROGRAM is a reserved word") are not defined: a reserved
    // word where a user-defined word is due is COBOL0901 or COBOL5506, which name the word and the rule (kb/Work PB7361).

    // ══════════════════════════════════════
    // COBOL0300–0312: Parser — syntax guidance
    // ══════════════════════════════════════
    // COBOL0300 ("THROUGH/THRU is not recognized in this context") and COBOL0303 ("did you forget TO") are not defined: a
    // THRU no format prints is the closed-format refusal (COBOL1941, COBOL1970) or COBOL2269, and a missing TO is COBOL5506's
    // "expected TO" (kb/Work PB7361).
    // COBOL0304 ("Missing period after paragraph name") is not defined: a check keyed on a token's text containing ".MOVE" and its
    // siblings would fire on text only a literal or a PICTURE string can contain.
    public static readonly DiagnosticDescriptor COBOL0305 = new("COBOL0305",
        "Unexpected token in SPECIAL-NAMES. Check implementor-name or mnemonic-name syntax.");
    public static readonly DiagnosticDescriptor COBOL0306 = new("COBOL0306",
        "{0} appears without a matching {1} statement. {2}");
    public static readonly DiagnosticDescriptor COBOL0307 = new("COBOL0307",
        "A period may be missing at the end of the previous sentence.");
    // COBOL0308 ("A data-name is expected here, not a literal.") and COBOL0309 ("A literal value is expected here, not
    // a data-name.") named the kind a position admits in two shapes only; COBOL5506 names it in every shape.
    public static readonly DiagnosticDescriptor COBOL0310 = new("COBOL0310",
        "The INDEXED phrase of the OCCURS clause names at least one index-name: INDEXED [BY] index-name-1 … ({0}).");
    // COBOL0311 ("NOT = / NOT > / NOT < abbreviated condition not yet supported") was a hint for a
    // feature that now works; removed (DEVLOG 232).
    public static readonly DiagnosticDescriptor COBOL0312 = new("COBOL0312",
        "Unexpected token in FILE-CONTROL paragraph. Check SELECT/ASSIGN TO syntax.");
    // COBOL0313: a word reserved for a nonstandard extension written as a user-defined word, or a vendor JSON/XML
    // statement behind a parse error — NOT the 0900 edition band (no ISO edition has the construct). Same single-sourcing
    // as 2072/2073 below: the CODE comes from the catalogue descriptor, the message is composed at the hint site.
    public static readonly DiagnosticDescriptor COBOL0313 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.ExtensionReservedWordWritten.Code, "{0}");

    // ══════════════════════════════════════
    // COBOL2072/2073: the required imperative-statement operand and the misplaced WHEN OTHER.
    // Parse-layer twins of catalogue descriptors — the CODE is single-sourced from DiagnosticCatalog so the two
    // registries cannot drift. The message is composed at the CobolErrorStrategy site (it names the enclosing
    // statement and the offending token).
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL2072 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.RequiredImperativeMissing.Code, "{0}");
    public static readonly DiagnosticDescriptor COBOL2073 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.WhenOtherOutOfPosition.Code, "{0}");

    // COBOL2996: a statement whose format requires its explicit scope terminator, ended without it. A twin as 2072/2073 are.
    public static readonly DiagnosticDescriptor COBOL2996 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.RequiredScopeTerminatorMissing.Code, "{0}");

    // ══════════════════════════════════════
    // COBOL2172/2173: a written shape NO general format of its clause prints — the
    // GO TO complement (§2023:14.9.17.2) and a CORRESPONDING phrase after a MOVE sending operand (§2023:14.9.25.2).
    // Same single-sourcing as 2072/2073 above: the CODE comes from the catalogue descriptor, the message is
    // composed at the CobolErrorStrategy site from the format's own cardinalities.
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL2172 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.GoToFormatShape.Code, "{0}");
    public static readonly DiagnosticDescriptor COBOL2173 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.MoveCorrespondingPosition.Code, "{0}");

    // ══════════════════════════════════════
    // COBOL2418: the parse-layer twin of the figurative-spelling keyword refusal. Same single-sourcing as
    // 2072/2073. (The token screens, COBOL2419's PICTURE separator-period rule among them, report their catalogue
    // descriptor itself: ScreenViolation.)
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL2418 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.FigurativeSpellingNotTheKeyword.Code, "{0}");

    // COBOL1719: an operator or a right parenthesis that an expression's combination table does not let follow the symbol
    // before it (ExpressionSymbolPairs), the parse-layer twin of the cells the compiler's screen reports.
    public static readonly DiagnosticDescriptor COBOL1719 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.ExpressionFormationPair.Code, "{0}");

    // COBOL9590: an address-identifier where the grammar takes no operand of class pointer (MisplacedAddressIdentifier).
    public static readonly DiagnosticDescriptor COBOL9590 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.AddressIdentifierMisplaced.Code, "{0}");

    // COBOL1543: a condition written as a function's argument, the parse-layer twin of the argument list's other rules.
    public static readonly DiagnosticDescriptor COBOL1543 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.FunctionKeywordOrArgumentListForm.Code, "{0}");

    // COBOL1632: a function-identifier written where a receiving operand stands, the parse-layer twin.
    public static readonly DiagnosticDescriptor COBOL1632 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.FunctionIdentifierReceiving.Code, "{0}");

    // COBOL2994: an inline method invocation's empty parenthesis pair — the grammar requires the
    // argument list inside the optional parentheses, and CobolErrorStrategy names the refused shape.
    public static readonly DiagnosticDescriptor COBOL2994 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.InlineInvocationEmptyArguments.Code, "{0}");

    // ══════════════════════════════════════
    // COBOL2269: a statement written in a shape none of its general formats prints — the
    // parse-layer twin, for the shapes the grammar now REFUSES rather than admits and hands to the binder: the
    // SEARCH phrases no SEARCH format prints (NOT AT END, a KEY phrase, a second Format-2 WHEN).
    // Same single-sourcing as 2172/2173: ONE code, the message composed at the CobolErrorStrategy site.
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL2269 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.StatementFormatShape.Code, "{0}");

    // COBOL9640-9642: the delimiters of the declaratives, a period that ends no statement, a conditional phrase after the period that
    // ended its statement: the sentences are composed at the arms of ParseErrorDiagnoses. Same single-sourcing as 2269.
    public static readonly DiagnosticDescriptor COBOL9640 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.DeclarativesDelimiters.Code, "{0}");
    public static readonly DiagnosticDescriptor COBOL9641 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.SentenceWithoutStatement.Code, "{0}");
    public static readonly DiagnosticDescriptor COBOL9642 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.PhraseAfterTheSentence.Code, "{0}");

    // COBOL5506: the element written is not of a kind the parse expects at its position (what is named is what the PARSE expects, a superset of the general format, less the keywords the compile edition
    // does not have) — CobolErrorStrategy hint 0i, worded by AdmittedKinds. Same single-sourcing
    // as 2269.
    public static readonly DiagnosticDescriptor COBOL5506 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.WrittenKindNotAdmitted.Code, "{0}");

    // COBOL9600: a context-sensitive word written as a name where the general format permits its keyword
    // (CobolParserCoreBase.ExitRule composes the message). Same single-sourcing as 2269.
    public static readonly DiagnosticDescriptor COBOL9600 = new(
        WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.ContextSensitiveWordAsName.Code, "{0}");

    // ══════════════════════════════════════
    // COBOL3620–3622: COPY preprocessing (ISO §2023:7.2.3). All three are unconditional errors: COBOL3620 is library
    // text that cannot be located (§2023:7.2.3.4 GR1/GR2 — at every edition and on every path;
    // the search is the DOC-A.1-40 determination); COBOL3621 a circular include; COBOL3622 over-deep nesting.
    // ══════════════════════════════════════
    public static readonly DiagnosticDescriptor COBOL3620 = new("COBOL3620",
        "COPY copybook '{0}' not found ({2}). Searched: {1}");
    public static readonly DiagnosticDescriptor COBOL3621 = new("COBOL3621",
        "Circular COPY: copybook '{0}' is already being included ({1})");
    public static readonly DiagnosticDescriptor COBOL3622 = new("COBOL3622",
        "COPY nesting too deep (limit {0}); possible recursive include ({1})");

    // COBOL9743: a text past a limit of the compiler (Parsing/SourceLimits.cs composes the message).
    public static readonly DiagnosticDescriptor COBOL9743 = new("COBOL9743",
        "A limit of this compiler is passed: {0}.");
}
