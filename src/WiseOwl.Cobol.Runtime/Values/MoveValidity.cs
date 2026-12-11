// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>An operand's heading in ISO §2023:14.9.25.3 <b>Table 16 — Validity of types of MOVE statements</b>, as the table
/// prints its ROWS: the numeric row split into Integer and Noninteger, the edited forms separate from their plain
/// categories. The COLUMNS pair "Alphanumeric-edited, Alphanumeric", "National, National-edited" and "Numeric,
/// Numeric-edited", which is why a receiver is read through the same heading.
/// <para>The table's Type-name row and column have no member: a strongly-typed group is <see cref="None"/>, because
/// SR2 ("If identifier-2 references a strongly-typed group item, identifier-1 shall be specified and be described as
/// a group item of the same type") refuses every "No" of the Type-name column before SR10 reads the table, and the
/// Type-name row is all "Yes" — what §2023:14.9.25.4 GR4's group exemption gives every group sender.</para></summary>
public enum Table16Category
{
    /// <summary>Not a heading of the table: a group (§2023:14.9.25.4 GR4 — an alphanumeric group moves as a character copy
    /// without conversion; a strongly-typed group is SR2's), or an operand of a class SR1 governs (index, object,
    /// pointer). The table admits every pair with this side.</summary>
    None = 0,
    /// <summary>Alphabetic (PICTURE A).</summary>
    Alphabetic,
    /// <summary>Alphanumeric.</summary>
    Alphanumeric,
    /// <summary>Alphanumeric-edited.</summary>
    AlphanumericEdited,
    /// <summary>Boolean (a bit group's as-if PICTURE too, §2023:13.18.29.4 GR1b).</summary>
    Boolean,
    /// <summary>National (a national group's as-if PICTURE too, §2023:13.18.29.4 GR2b).</summary>
    National,
    /// <summary>National-edited.</summary>
    NationalEdited,
    /// <summary>Numeric, Integer.</summary>
    NumericInteger,
    /// <summary>Numeric, Noninteger — digits to the right of the decimal point, or a floating-point item.</summary>
    NumericNoninteger,
    /// <summary>Numeric-edited.</summary>
    NumericEdited,
}

/// <summary>Which figurative-constant sender ISO §2023:14.9.25.3's figurative rules tell apart
/// (<see cref="MoveValidity.FigurativeRefusal"/>): SR5's SPACE arm, SR6's ZERO, and SR7's exemption for a sender whose
/// associated characters are all boolean characters. Every other figurative constant and ALL literal is
/// <see cref="Other"/>.</summary>
public enum FigurativeSender
{
    /// <summary>A figurative constant or ALL literal that none of the other members names.</summary>
    Other = 0,
    /// <summary>The figurative constant ZERO (ZEROS, ZEROES, ALL ZERO): SR6's sender, and boolean zeros in a boolean
    /// context (§2023:8.3.3.6.4 GR4), so SR7 lets it into a boolean receiver.</summary>
    Zero,
    /// <summary>The figurative constant SPACE (SPACES, ALL SPACE): the one figurative constant §2023:14.9.25.3 SR5 keeps out
    /// of a numeric or numeric-edited receiver at EVERY edition.</summary>
    Space,
    /// <summary>An ALL literal every one of whose characters is a boolean character ('0' or '1'), which SR7 lets into a
    /// boolean receiver.</summary>
    BooleanCharacters,
}

/// <summary>⛔ THE CITATION OF EACH RULE <see cref="MoveValidity"/> STATES, as the edition in force numbers it (kb/Work PB4950: a
/// diagnostic cites the rule of the edition the program compiles under). The rule texts are the runtime's, the editions are the
/// compiler's, so the compiler hands the citations in: <see cref="Iso2002"/> and <see cref="Iso2014"/> at those editions
/// (<c>ConformanceClauses.Move</c> carries each edition's), <see cref="Iso2023"/> at COBOL-2023 and for the run time,
/// where nothing is shown, and for COBOL-85 the paragraphs of its MOVE statement (§1985:VI.6.19.4 general rule 3) that say what
/// Table 16 prints. A rule COBOL-85 lacks (SR7's boolean figurative constants, SR8's binary-width usages, the National and
/// Boolean rows of the table) cites its 2023 number at 85 too.</summary>
/// <param name="Space">SR5's SPACE arm: "The figurative constant SPACE shall not be moved to a numeric or numeric-edited item".</param>
/// <param name="Zero">SR6: ZERO to an alphabetic data item.</param>
/// <param name="Boolean">SR7: a figurative constant whose characters are not boolean characters, to a boolean item.</param>
/// <param name="BinaryWidth">SR8: the fixed-width binary usages move only to numeric receivers.</param>
/// <param name="ToNumeric">Table 16: an alphabetic, alphanumeric-edited (or SPACE) sender to a numeric or numeric-edited receiver.</param>
/// <param name="NumericToAlphabetic">Table 16: a numeric or numeric-edited sender to an alphabetic receiver.</param>
/// <param name="Noninteger">Table 16: a noninteger numeric sender to an alphanumeric or alphanumeric-edited receiver.</param>
/// <param name="Table16">Table 16 for every other cell (the national and boolean rows and columns).</param>
public sealed record MoveCitations(string Space, string Zero, string Boolean, string BinaryWidth, string ToNumeric,
    string NumericToAlphabetic, string Noninteger, string Table16)
{
    /// <summary>The citations of ISO §2023:14.9.25.3.</summary>
    public static readonly MoveCitations Iso2023 = new(
        "ISO §2023:14.9.25.3 SR5", "ISO §2023:14.9.25.3 SR6", "ISO §2023:14.9.25.3 SR7", "ISO §2023:14.9.25.3 SR8",
        "ISO §2023:14.9.25.3 SR10, Table 16", "ISO §2023:14.9.25.3 SR10, Table 16", "ISO §2023:14.9.25.3 SR10, Table 16",
        "ISO §2023:14.9.25.3 SR10, Table 16");

    /// <summary>The citations of ISO §2002:14.8.24.2: SR5 to SR7 as printed, and SR8, which closes with Table 17, "Validity of types of
    /// MOVE statements".</summary>
    public static readonly MoveCitations Iso2002 = new(
        "ISO §2002:14.8.24.2 SR5", "ISO §2002:14.8.24.2 SR6", "ISO §2002:14.8.24.2 SR7", "ISO §2002:14.8.24.2 SR8",
        "ISO §2002:14.8.24.2 SR8, Table 17", "ISO §2002:14.8.24.2 SR8, Table 17", "ISO §2002:14.8.24.2 SR8, Table 17",
        "ISO §2002:14.8.24.2 SR8, Table 17");

    /// <summary>The citations of ISO §2014:14.9.24.2, whose SR10 is the table's rule, Table 17.</summary>
    public static readonly MoveCitations Iso2014 = new(
        "ISO §2014:14.9.24.2 SR5", "ISO §2014:14.9.24.2 SR6", "ISO §2014:14.9.24.2 SR7", "ISO §2014:14.9.24.2 SR8",
        "ISO §2014:14.9.24.2 SR10, Table 17", "ISO §2014:14.9.24.2 SR10, Table 17", "ISO §2014:14.9.24.2 SR10, Table 17",
        "ISO §2014:14.9.24.2 SR10, Table 17");
}

/// <summary>
/// ⭐ THE RULES OF ISO §2023:14.9.25.3 THAT A DATA DESCRIPTION ALONE DECIDES, in ONE place for both phases:
/// SR10's Table 16 (<see cref="Table16Refusal"/>) and SR8's fixed-width binary sender (<see cref="BinaryWidthRefusal"/>).
/// <para>The compiler asks them for every MOVE it binds (<c>MoveTable16</c>'s chain, through
/// <c>Table16Operand.Heading</c>), and the generated universal-dispatch switch asks them at RUN TIME, where §2023:9.3.6
/// match rule 7 needs "may be a sending item in a MOVE statement" between a method's returning item and the
/// invocation's — two descriptions compiled independently, so the question cannot be answered at either compile
/// (<see cref="ActivationMatch.ReturningMatches"/>). Before, the run-time side asked only whether both items were
/// MOVE-class, and a method returning <c>PIC 9V99</c> matched an invocation returning <c>PIC X(4)</c>; a second copy
/// of the table in the runtime would have been the next drift, so the table moved here and the compiler reads it.</para>
/// <para>Every reason names its rule; the texts are the ones the compiler's MOVE diagnostics have always carried.</para>
/// </summary>
public static class MoveValidity
{
    /// <summary>ISO §2023:14.9.25.3 SR10 — "For all other cases not described in Syntax rules 8 and 9, table 16, Validity of
    /// types of MOVE statements, specifies the validity of the move" — as the reason the table refuses the
    /// <paramref name="sender"/> → <paramref name="receiver"/> pair, or null when it admits it. A
    /// <see cref="Table16Category.None"/> side is admitted (a group, §2023:14.9.25.4 GR4; a class SR1 governs).
    /// <para>The arms are the table read AS PRINTED (specs/ISO_COBOL_2023.md, Table 16); with them every cell over the
    /// nine headings is decided here (<c>Table16PrintedTableDriftTests</c> compares all 81). The classic '85 rows carry
    /// the same "No" cells, so the table is version-invariant.</para></summary>
    /// <param name="cites">The citations of the edition in force (<c>MoveTable16.CitationsOf</c> in the compiler); the run time,
    /// which has no edition, passes <see cref="MoveCitations.Iso2023"/>.</param>
    public static string? Table16Refusal(Table16Category sender, Table16Category receiver, MoveCitations cites)
    {
        if (sender is Table16Category.None || receiver is Table16Category.None) return null;

        // ── BOOLEAN column: alphabetic, alphanumeric-edited, national-edited, numeric and numeric-edited are "No" ──
        if (receiver is Table16Category.Boolean)
            return sender is Table16Category.Alphabetic or Table16Category.AlphanumericEdited
                   or Table16Category.NationalEdited or Table16Category.NumericInteger
                   or Table16Category.NumericNoninteger or Table16Category.NumericEdited
                ? "an alphabetic, alphanumeric-edited, numeric or numeric-edited sending operand does not move "
                  + $"to a boolean receiver ({cites.Table16})"
                : null;

        // ── NATIONAL column ("National, National-edited"): only a NONINTEGER numeric sender is "No" ──
        if (receiver is Table16Category.National or Table16Category.NationalEdited)
            return sender is Table16Category.NumericNoninteger
                ? "a noninteger numeric sending operand does not move to a national receiver "
                  + $"({cites.Table16})"
                : null;

        // ── NATIONAL-EDITED row: the ONLY "Yes" is the "National, National-edited" column, decided above. It is a
        //    SEPARATE ROW from National (which is "Yes" into boolean and into the numeric column) for the reason the
        //    alphanumeric-edited row differs from alphanumeric: an edit mask has no de-editable value and no boolean
        //    characters. ──
        if (sender is Table16Category.NationalEdited)
            return "a national-edited sending operand moves only to a national or national-edited receiver "
                 + $"({cites.Table16})";

        // ── NATIONAL row: alphabetic / alphanumeric / alphanumeric-edited receivers are "No" ──
        if (sender is Table16Category.National)
            return receiver is Table16Category.Alphabetic or Table16Category.Alphanumeric
                       or Table16Category.AlphanumericEdited
                ? "a national sending operand does not move to an alphabetic, alphanumeric or "
                  + $"alphanumeric-edited receiver ({cites.Table16}; FUNCTION DISPLAY-OF is the "
                  + "sanctioned conversion)"
                : null;

        // ── BOOLEAN row: alphabetic / numeric / numeric-edited receivers are "No" (plain alphanumeric is Yes) ──
        if (sender is Table16Category.Boolean)
            return receiver is Table16Category.Alphabetic || IsNumericColumn(receiver)
                ? "a boolean sending operand does not move to an alphabetic, numeric or numeric-edited receiver "
                  + $"({cites.Table16})"
                : null;

        // ── ALPHABETIC column: a numeric or numeric-edited sender is "No" (`MOVE 5 TO a-pic-a` stored "5   "). ──
        if (receiver is Table16Category.Alphabetic && IsNumericColumn(sender))
            return "a numeric or numeric-edited sending operand does not move to an alphabetic receiver "
                 + $"({cites.NumericToAlphabetic})";

        // ── ALPHABETIC row: numeric and numeric-edited receivers are "No" (a PIC A sender into PIC 9 stored zeros). ──
        if (sender is Table16Category.Alphabetic && IsNumericColumn(receiver))
            return "an alphabetic sending operand does not move to a numeric or numeric-edited receiver "
                 + $"({cites.ToNumeric})";

        // ── ALPHANUMERIC-EDITED row: numeric and numeric-edited receivers are "No". The DE-EDITING move is the
        //    NUMERIC-edited row's (numeric-edited → numeric is Yes) — an ALPHANUMERIC edit mask has no de-editable
        //    value, which is exactly why the two rows differ. ──
        if (sender is Table16Category.AlphanumericEdited && IsNumericColumn(receiver))
            return "an alphanumeric-edited sending operand does not move to a numeric or numeric-edited "
                 + $"receiver ({cites.ToNumeric})";

        // ── NUMERIC row, Noninteger: alphanumeric and alphanumeric-edited receivers are "No" (`MOVE 5.5 TO a-pic-x`
        //    printed "5.5"); the alphabetic receiver is refused by the column arm above, and the INTEGER row's Yes
        //    is the classic digit-image move. ──
        if (sender is Table16Category.NumericNoninteger
            && receiver is Table16Category.Alphanumeric or Table16Category.AlphanumericEdited)
            return "a noninteger numeric sending operand does not move to an alphabetic, alphanumeric or "
                 + $"alphanumeric-edited receiver ({cites.Noninteger})";

        return null;
    }

    /// <summary>ISO §2023:14.9.25.3 SR8 — "If identifier-1 references a data item described with usage binary-char,
    /// binary-short, binary-long, or binary-double, identifier-2 shall reference a numeric or numeric-edited item" — as
    /// the reason, or null. SR10 defers to it ("for all other cases not described in Syntax rules 8 and 9"), so it is
    /// asked before <see cref="Table16Refusal"/>, never instead of it. A receiver that is no heading of the table (a
    /// group) is refused: a group item is neither numeric nor numeric-edited, and §2023:14.9.25.4 GR4's exemption is the
    /// table's, which SR10 does not reach for a case SR8 describes.</summary>
    /// <param name="binaryWidthSender">The sending data item is described with one of the four usages.</param>
    /// <param name="receiver">The receiving operand's heading.</param>
    /// <param name="cites">The citations of the edition in force; the run time passes <see cref="MoveCitations.Iso2023"/>.</param>
    public static string? BinaryWidthRefusal(bool binaryWidthSender, Table16Category receiver, MoveCitations cites) =>
        binaryWidthSender && !IsNumericColumn(receiver)
            ? "a BINARY-CHAR/-SHORT/-LONG/-DOUBLE sending operand shall reference only a numeric or "
              + $"numeric-edited receiver ({cites.BinaryWidth})"
            : null;

    /// <summary>The rules of ISO §2023:14.9.25.3 that a FIGURATIVE-CONSTANT sender meets beside Table 16 (whose figurative row
    /// is the context's choice, §2023:8.3.3.6.4 GR1, so the table cannot be the rule that refuses any of them), as the
    /// reason, or null:
    /// <list type="bullet">
    /// <item>SR5's SPACE arm ("the move of an alphanumeric figurative constant (SPACE, …) to either a numeric item or a
    /// numeric-edited item is prohibited"), the one arm of SR5 that holds at EVERY edition. The 2002
    /// text states it alone, "The figurative constant SPACE shall not be moved to a numeric or numeric-edited item"
    /// (§2002:14.8.24.2 SR5; the same sentence is §2014:14.9.24.2 SR5), and its Annex G.1 item 2 names "any
    /// figurative constant except SPACE" (§2002:G.1 item 2) as the archaic move. 1985 refuses it too: "The figurative constant SPACE,
    /// an alphanumeric edited data item, or an alphabetic data item must not be moved to a numeric or numeric edited
    /// data item." (§1985:VI.6.19.4 GR3a; VCR row 7.41). SR5's other arms (HIGH-VALUE, LOW-VALUE, QUOTE, an ALL literal) were permitted through 2014, so
    /// they are edition rows rather than refusals, and <c>FigurativeAssociation.GateSr5</c> (compiler side) owns them.</item>
    /// <item>SR6: "The figurative constant ZERO shall not be moved to an alphabetic data item."</item>
    /// <item>SR7: "Any figurative constant for which the associated character or characters are not boolean characters
    /// shall not be moved to a boolean data item". ZERO is boolean zeros in a boolean context (§2023:8.3.3.6.4 GR4), and an
    /// ALL literal is exempt only when every one of its characters is a boolean character.</item>
    /// </list>
    /// The ONE copy both the compiler's MOVE chain (<c>MoveTable16</c>) and the activation relations
    /// (<see cref="ArgumentConformance"/>, a figurative argument BY CONTENT, §2023:14.8.2.3.3 rule 2 d)) ask.
    ///</summary>
    /// <param name="sender">Which of the figurative senders the rules tell apart.</param>
    /// <param name="receiver">The receiving operand's heading.</param>
    /// <param name="cites">The citations of the edition in force; the run time passes <see cref="MoveCitations.Iso2023"/>.</param>
    public static string? FigurativeRefusal(FigurativeSender sender, Table16Category receiver, MoveCitations cites) => receiver switch
    {
        _ when sender is FigurativeSender.Space && IsNumericColumn(receiver) =>
            $"the figurative constant SPACE shall not be moved to a numeric or numeric-edited item ({cites.Space})",
        Table16Category.Alphabetic when sender is FigurativeSender.Zero =>
            $"the figurative constant ZERO shall not be moved to an alphabetic data item ({cites.Zero})",
        Table16Category.Boolean when sender is not (FigurativeSender.Zero or FigurativeSender.BooleanCharacters) =>
            "a figurative constant whose characters are not boolean characters shall not be moved to a boolean data "
            + $"item ({cites.Boolean})",
        _ => null,
    };

    /// <summary>Table 16's "Numeric, Numeric-edited" column (and the three rows it pairs).</summary>
    private static bool IsNumericColumn(Table16Category c) =>
        c is Table16Category.NumericInteger or Table16Category.NumericNoninteger or Table16Category.NumericEdited;
}
