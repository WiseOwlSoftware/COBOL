// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>The FLAG-14 rules of the VALUE clause (§2023:7.3.15.4 GR4 g NUM-ED-ZERO-FIGCONST, j VALUE-EDITING, k VALUE-FIG-CON-LENGTH and
/// l VALUE-ZERO), asked by <see cref="FlagConformancePass"/> at each data description and report group entry.</summary>
internal sealed class ValueClauseFlagRules(FlagContext flags, DescribedEntries entries)
{
    // ── The VALUE-clause data options — anchored at the VALUE clause's source line (the flaggable syntax). The VALUE clause
    //    is the one WRITTEN on the entry; the description it applies to is the item the data binder bound the entry to
    //    (DescriptionDemand.ItemOf): its completed description, with a TYPE clause expanded (§2023:13.18.57.4 GR1), a group's
    //    USAGE applied to its elementary items (§2023:13.18.60.4 GR1) and the category a BLANK WHEN ZERO clause, the unit's
    //    CURRENCY SIGN and DECIMAL-POINT IS COMMA give the PICTURE (§2023:13.18.8.4 GR2, §2023:13.18.40). The pass derives
    //    none of it from the clauses. An entry that described no item (a 66 or 88 entry, a malformed one) has no
    //    description to flag. The report section's items are data items too, and its VALUE clause (format 4) takes the same
    //    numeric-edited rules (§2023:13.18.63.3 SR6 "literals in formats 1, 2, and 4", SR34); the screen section's takes no
    //    numeric literal and no figurative constant (SR15). k reaches every data item; g/l/j reach numeric-edited items. ──
    public void CheckDataDescription(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (WrittenValue(ctx) is { } value && entries.ItemOf(ctx) is { } item)
            FlagValue(value, HasNoSpecifiedLength(item), item.Pic);
    }

    public void CheckReportGroup(CobolParserCore.ReportGroupEntryContext ctx)
    {
        var clauses = ctx.reportGroupBody().reportGroupClause();
        if (clauses.Select(clause => clause.valueClause()).LastOrDefault(clause => clause is not null) is { } value
            && entries.ReportPictureOf(ctx) is { } picture)
            // A picture the VALUE literal implies (§2023:13.15.3 SR14) specifies no length of its own.
            FlagValue(value, noSpecifiedLength: clauses.All(clause => clause.pictureClause() is null), picture);
    }

    /// <summary>Flag g, j, k and l at one VALUE clause. What an operand specifies is the literal it stands for, as the data binder read
    /// it (<see cref="DescriptionDemand.ValueTextOf"/>): a constant-name is its literal (§2023:13.10.4 GR1) and a concatenation
    /// expression the literal it is equivalent to (§2023:8.8.3.3 GR3).</summary>
    private void FlagValue(CobolParserCore.ValueClauseContext value, bool noSpecifiedLength, PicInfo? picture)
    {
        int line = value.Start.Line;
        bool figurative = false, zero = false, unedited = false;
        foreach (string text in ValueOperandsOf(value).Select(entries.ValueTextOf).OfType<string>())
        {
            var constant = FigurativeConstants.Classify(text);
            if (constant.Kind is null && constant.AllLiteral is null) unedited |= HasNoEditingSymbols(text);
            else (figurative, zero) = (true, zero || constant.Kind == 'Z');
        }

        // k VALUE-FIG-CON-LENGTH (§2023:7.3.15.4 GR4 k; E.2 item 11): a figurative constant in the VALUE clause of a data
        // item with no specified length.
        if (figurative && noSpecifiedLength)
            flags.Flag(FlagOption.Flag14ValueFigConLength, line,
                "a figurative constant in the VALUE clause of a data item with no specified length");
        if (picture is not { Category: PicCategory.NumericEdited }) return;
        // g NUM-ED-ZERO-FIGCONST + l VALUE-ZERO — the figurative constant ZERO (ZERO/ZEROS/ZEROES, with or without ALL). One
        // condition, two independently-toggled options.
        if (zero)
        {
            flags.Flag(FlagOption.Flag14NumEdZeroFigconst, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
            flags.Flag(FlagOption.Flag14ValueZero, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
        }
        // j VALUE-EDITING — a LITERAL (numeric or nonnumeric, NOT a figurative constant) carrying no editing symbols.
        // §2023:13.18.63.3 SR6/SR11 + E.2 item 29: at 2023 editing is auto-supplied for a numeric literal and compulsory for an
        // alphanumeric/national literal (both changed 2014→2023).
        if (unedited)
            flags.Flag(FlagOption.Flag14ValueEditing, line, "a numeric-edited VALUE literal that contains no editing symbols");
    }

    /// <summary>The literal operands of a data-item, table or report-section VALUE clause (§2023:13.18.63.2 formats 1, 2 and 4): the
    /// subscripts of a FROM or TO phrase are none.</summary>
    private static IEnumerable<CobolParserCore.ValueClauseOperandContext> ValueOperandsOf(CobolParserCore.ValueClauseContext value)
        => value.valueItem().SelectMany(item => item.valueClauseOperand())
            .Concat(value.valueClauseTablePhrase().SelectMany(phrase => phrase.valueClauseOperand()));

    /// <summary>The VALUE clause written on the entry, or null: the flaggable syntax, whose line anchors the warning.</summary>
    private static CobolParserCore.ValueClauseContext? WrittenValue(CobolParserCore.DataDescriptionEntryContext ctx)
        => ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
            .Select(clause => clause.valueClause()).LastOrDefault(value => value is not null);

    /// <summary>Whether the bound item has no specified length: it is not a group (a group whose VALUE clause specifies a
    /// figurative constant, §2023:13.18.63.3 SR13, has its subordinates' length), and either no PICTURE clause and no length-fixing
    /// USAGE describes it, or a DYNAMIC LENGTH clause does: "the length of the data item defined by the entry can vary"
    /// (§2023:13.18.19.4 GR1), its PICTURE gives one character position and LIMIT a maximum.
    /// A PICTURE synthesized from a picture-less USAGE, its own or its group's, specifies the length that usage fixes
    /// (§2023:13.16.3 SR8, §2023:13.18.60.4 GR1); a PICTURE the VALUE clause implies (§2023:13.16.3 SR9) specifies none,
    /// for it is the length of the figurative constant itself.</summary>
    private static bool HasNoSpecifiedLength(DataItem item)
        => !item.HasSubordinates && (item.Pic is null || item.PicIsValueImplied || item.IsDynamicLength);

    /// <summary>Whether <paramref name="literal"/>, the text of a literal that is no figurative constant, contains NO editing symbols (j
    /// VALUE-EDITING). A numeric literal never carries editing symbols; an alphanumeric (plain or hexadecimal) or national literal is
    /// scanned for the unambiguous numeric-editing insertion characters. Only a '0'- or 'B'-only insertion (ambiguous
    /// with a digit / a letter) escapes the scan — a rare false-negative for this advisory flag. A boolean literal is no
    /// numeric-edited value and is not flagged. The characters scanned are
    /// the literal's VALUE — <see cref="CobolLiteral.Decode"/>, the one literal decoder: a doubled delimiter is one
    /// character (§2023:8.3.3.2.3 SR3, §2023:8.3.3.5.3 SR3 for a national literal; §2023:8.3.3.2.4 GR1: the delimiters are no part of
    /// the value), and an <c>X"2E"</c> hexadecimal literal is the
    /// <c>.</c> it denotes (§2023:8.3.3.2.4 GR4).</summary>
    private static bool HasNoEditingSymbols(string literal) =>
        !CobolLiteral.IsStringLiteral(literal)
        || (CobolLiteral.ClassOf(literal) is LiteralClass.Alphanumeric or LiteralClass.National
            && !ContainsEditingSymbol(CobolLiteral.Decode(literal)));

    // The unambiguous numeric-editing INSERTION characters as they appear in an edited value literal (§2023:13.18.40.3).
    // '0' (zero insertion) and 'B' (space insertion) are omitted — indistinguishable from a digit / a letter in the
    // literal text without re-deriving the picture mask.
    private static readonly char[] EditingChars = [' ', '/', ',', '.', '+', '-', '$', '*'];

    private static bool ContainsEditingSymbol(string content)
    {
        if (content.IndexOfAny(EditingChars) >= 0) return true;
        string trimmed = content.TrimEnd();   // the CR / DB trailing sign insertions
        return CobolNames.EndsWith(trimmed, "CR")
            || CobolNames.EndsWith(trimmed, "DB");
    }
}
