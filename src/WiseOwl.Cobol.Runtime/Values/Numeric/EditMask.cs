// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>⭐ THE MASK OF AN EDITED ITEM, ANALYZED ONCE — what the edit, the de-edit, the size-error bound and the scale of a fixed-point numeric-edited or
/// a character-edited item are read from: the expanded PICTURE, the item's PICTURE EDITING rules, currency string, BLANK WHEN ZERO and DECIMAL-POINT IS COMMA. A
/// generated module declares one per distinct mask, a <c>static readonly</c> field of its <c>__EditMasks</c> class, and every entry of <see cref="CobolEdit"/> takes it,
/// so an execution of a statement analyzes no picture.
/// <para>⭐ THE DIGIT POSITIONS are decided here and nowhere else. Which symbols of an edited
/// PICTURE are digit positions is the question the render, the size-error bound (<see cref="Capacity"/>), the scale (<see cref="Scale"/>) and the de-edit must all
/// answer identically, and none re-derives it from the mask text: a version that dropped the
/// <see cref="CobolEdit.EditRule"/> array would make a FLOATING extended editing sign control symbol — a digit position by
/// §2023:13.18.40.5 GR6 — a digit in the render and not in the bound or the scale.
/// The rule: 9, Z and * always; the currency symbol and the editing sign control symbols '+' and '-'
/// when used as FLOATING insertion symbols (a string of at least two, rule 6); and a PICTURE EDITING
/// character-1 whose <see cref="CobolEdit.EditRule.Floating"/> bind decided. Rule 6's fourth paragraph — "The second
/// floating symbol represents the leftmost limit of the numeric data that may be stored in the item" — makes
/// ONE member of a floating string the symbol itself, so <see cref="Capacity"/> is the digit-position count
/// less one whenever any floating string exists. The rules are a required argument for that reason: a
/// caller with no PICTURE EDITING phrase says so with <c>null</c>.</para></summary>
public sealed class EditMask
{
    /// <summary>The currency symbol an expanded mask carries, whatever PICTURE SYMBOL the program declares (ISO §2023:12.3.7.4 GR13; '$' per SR25).</summary>
    internal const char CurrencySymbol = '$';

    /// <summary>Analyze <paramref name="picture"/>, the EXPANDED edited picture (repeats unrolled, uppercased, the implied decimal point <c>V</c> and every <c>P</c>
    /// retained) as the program writes it.</summary>
    /// <param name="picture">The expanded picture.</param>
    /// <param name="edits">The item's PICTURE EDITING rules, or null for an item with none.</param>
    /// <param name="blankWhenZero">Whether the item has BLANK WHEN ZERO (§2023:13.18.8.4 GR1).</param>
    /// <param name="commaMode">Whether the item is described under DECIMAL-POINT IS COMMA (§2023:12.3.7.4 GR14).</param>
    /// <param name="currencyString">The item's currency string (§2023:12.3.7.4 GR13), or null for the currency symbol itself.</param>
    [GeneratedCodeCallable]
    public EditMask(string picture, CobolEdit.EditRule[]? edits, bool blankWhenZero = false, bool commaMode = false, string? currencyString = null)
    {
        Picture = picture;
        Edits = edits;
        BlankWhenZero = blankWhenZero;
        CommaMode = commaMode;
        CurrencyString = currencyString;
        // DECIMAL-POINT IS COMMA: canonicalize the mask (dot = decimal, §2023:13.18.40.3 SR13).
        Canonical = commaMode ? CobolEdit.SwapSeparators(picture) : picture;
        Pattern = Canonical.Replace("V", "").Replace("P", "");   // V and P hold no output position (§2023:13.18.40.3)
        // The currency STRING replaces the canonical '$' the mask carries whenever it is not that single
        // character — a one-character '#' (§2023:12.3.7.4 GR13) as much as a multi-character "USD" (§2023:12.3.7.3 SR23).
        WideCurrency = currencyString is not null and not "$";
        if (edits is not null)
            foreach (var e in edits) if (e.Width > 1) WideLiteral = true;
        CheckProtects = Pattern.Contains('*');
        HoldsNine = Pattern.Contains('9');
        foreach (char raw in Pattern)
        {
            if (raw == '+') Plus++;
            else if (raw == '-') Minus++;
            else if (raw == CurrencySymbol) Currency++;
        }
        foreach (char raw in Pattern)
        {
            if (!IsDigitPosition(raw)) continue;
            DigitSymbols++;
            if (IsFloatingChar1(raw)) FloatingChar1 = true;
        }
        Point = PointOf();
    }

    /// <summary>The picture as the program writes it.</summary>
    internal string Picture { get; }

    /// <summary>The dot-canonical picture, V and P retained.</summary>
    internal string Canonical { get; }

    /// <summary>The output pattern: the dot-canonical picture without V and P, which hold no character position (ISO §2023:13.18.40.3).</summary>
    internal string Pattern { get; }

    /// <summary>The item's PICTURE EDITING rules, or null.</summary>
    internal CobolEdit.EditRule[]? Edits { get; }

    /// <summary>Whether the item has BLANK WHEN ZERO.</summary>
    internal bool BlankWhenZero { get; }

    /// <summary>Whether the item is described under DECIMAL-POINT IS COMMA.</summary>
    internal bool CommaMode { get; }

    /// <summary>The item's currency string, or null.</summary>
    internal string? CurrencyString { get; }

    /// <summary>Whether a currency string other than the symbol itself stands for the currency symbol.</summary>
    internal bool WideCurrency { get; }

    /// <summary>Whether any EDITING rule inserts a literal wider than one character.</summary>
    internal bool WideLiteral { get; }

    /// <summary>Whether the pattern holds the check-protect symbol <c>*</c>.</summary>
    internal bool CheckProtects { get; }

    /// <summary>Whether the pattern holds a <c>9</c>.</summary>
    internal bool HoldsNine { get; }

    /// <summary>The number of '+' symbols in the pattern.</summary>
    internal int Plus { get; }

    /// <summary>The number of '-' symbols in the pattern.</summary>
    internal int Minus { get; }

    /// <summary>The number of currency symbols in the pattern.</summary>
    internal int Currency { get; }

    /// <summary>The number of digit positions in the pattern, a floating string's own position among them.</summary>
    private int DigitSymbols { get; }

    /// <summary>Whether a FLOATING PICTURE EDITING character-1 stands in the pattern.</summary>
    internal bool FloatingChar1 { get; }

    /// <summary>The decimal point position and the scale (<see cref="PointOf"/>).</summary>
    internal DecimalPoint Point { get; }

    /// <summary>The mask's fraction scale — the digit positions right of the point. Public so
    /// the compiler can fold the working scale of an edited RECEIVER at emit time (a quotient/ROUNDED result must
    /// be computed and rounded AT this scale before editing, ISO §2023:14.7.4/§2023:14.7.7).</summary>
    public int Scale => Point.Scale;

    /// <summary>A single '+' with no '-' (and the reverse) is FIXED insertion; two or more are a floating
    /// string (§2023:13.18.40.5 GR6: "a string of at least two identical floating insertion editing symbols").</summary>
    internal bool FixedPlus => Plus == 1 && Minus == 0;

    /// <inheritdoc cref="FixedPlus"/>
    internal bool FixedMinus => Minus == 1 && Plus == 0;

    /// <summary>One occurrence of the currency symbol is fixed insertion; two or more float.</summary>
    internal bool FixedCurrency => Currency == 1;

    /// <summary>Does a floating insertion string of any kind exist in the mask?</summary>
    internal bool HasFloating => Currency > 1 || Plus > 1 || Minus > 1 || FloatingChar1;

    /// <summary>The mask's digit-position capacity — the §2023:14.7.5 size-error bound and the width of the
    /// rendered digit string. Public so the compiler can reuse the ONE
    /// canonical edited digit-position count for the HIGHEST/LOWEST-ALGEBRAIC PICTURE fold (§2023:15.43/§2023:15.58).</summary>
    public int Capacity => HasFloating ? DigitSymbols - 1 : DigitSymbols;

    /// <summary>Is <paramref name="raw"/> (a symbol of the expanded mask) a digit position?</summary>
    internal bool IsDigitPosition(char raw)
    {
        char p = char.ToUpperInvariant(raw);
        return p is '9' or 'Z' or '*'
            || (p == CurrencySymbol && !FixedCurrency)
            || (p == '+' && !FixedPlus)
            || (p == '-' && !FixedMinus)
            || IsFloatingChar1(raw);
    }

    /// <summary>Is <paramref name="raw"/> a FLOATING PICTURE EDITING character-1 (a digit position by rule 6)?</summary>
    internal bool IsFloatingChar1(char raw) => CobolEdit.RuleFor(raw, Edits) is { Floating: true };

    /// <summary>⭐ WHERE THE DECIMAL POINT STANDS, decided ONCE for every way a picture says it: <paramref name="At"/>
    /// is the index in the OUTPUT PATTERN (the mask without V and P, which hold no character position,
    /// §2023:13.18.40.4 GR14) of the first symbol at or right of the point, the pattern's length when there is none,
    /// and <paramref name="Scale"/> is the mask's fraction scale. The scale alignment, the end of the suppression
    /// walk and the end of a floating string's landing (§2023:13.18.40.5 GR6a and GR7a, "the decimal point
    /// position") are all read from this one answer, so they cannot place the point differently.</summary>
    internal readonly record struct DecimalPoint(int At, int Scale);

    /// <summary>The decimal point position of the dot-canonical picture, which still holds V and P. §2023:13.18.40.4 GR14:
    /// <list type="bullet">
    ///   <item><c>.</c> "indicates the decimal point position for alignment purposes": the point is at the symbol.</item>
    ///   <item><c>V</c> "indicates the position of the assumed decimal point for alignment purposes".</item>
    ///   <item><c>P</c> "implies an assumed decimal point" left of the string of P if "they indicate the leftmost
    ///     digit positions", right of it if they indicate the rightmost; a V beside it says the same place again
    ///     (§2023:13.18.40.3 SR19). Leading P are digit positions right of the point, so the scale is the P count
    ///     plus the digit positions; trailing P make the value a multiple of 10^P, a NEGATIVE scale. Leftmost is
    ///     asked of EVERY digit position, a floating string's members included (§2023:13.18.40.6 Table 10 admits a
    ///     trailing P after a floating string): <c>$$$$PP</c> holds no 9, Z or *, and its P are the rightmost. A
    ///     FIXED <c>+ - cs</c> is no digit position: the P of <c>+PZZ</c> are leftmost, those of <c>99PPCR</c>
    ///     rightmost.</item>
    ///   <item>None of them: the point is right of the rightmost digit position, scale 0.</item>
    /// </list>
    /// A FLOATING extended editing sign control symbol is a digit position on the footing of a floating currency
    /// symbol (§2023:13.18.40.5 GR6). A floating string may reach past the point, so its members right of it count
    /// in the scale, all but the string's leftmost, which is the symbol's own position (as in
    /// <see cref="Capacity"/>).</summary>
    private DecimalPoint PointOf()
    {
        int at = -1, position = 0, digitsLeft = 0, digitsRight = 0, scaling = 0;
        bool inFloating = false;   // the floating string's leftmost symbol has been seen
        foreach (char c in Canonical)
        {
            if (c == 'P')
            {
                if (scaling++ == 0 || digitsLeft > 0) at = position;   // left of a leftmost run, right of a rightmost one
                continue;
            }
            if (c is 'V' or '.') at = position;
            if (c == 'V') continue;
            if (IsDigitPosition(c))
            {
                bool symbolItself = c is not ('9' or 'Z' or '*') && !inFloating;
                if (symbolItself) inFloating = true;
                if (at < 0) digitsLeft++;
                else if (!symbolItself) digitsRight++;
            }
            position++;
        }
        if (at < 0) return new DecimalPoint(position, 0);
        return new DecimalPoint(at, digitsLeft > 0 && scaling > 0 ? -scaling : scaling + digitsRight);
    }
}
