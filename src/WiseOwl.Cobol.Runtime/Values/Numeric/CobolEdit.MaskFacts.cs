// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

public static partial class CobolEdit
{
    /// <summary>⭐ THE MASK'S DIGIT-POSITION FACTS — written ONCE. Which symbols of an edited
    /// PICTURE are digit positions is the question <see cref="Format"/> (the render), <see cref="TryFormat"/> (the
    /// size-error bound), <see cref="MaskCapacity"/>, <see cref="MaskScale"/> and <see cref="DeEdit"/> must all
    /// answer identically, and none re-derives it from the mask text: a version that dropped the
    /// <see cref="EditRule"/> array would make a FLOATING extended editing sign control symbol — a digit position by
    /// §2023:13.18.40.5 GR6 — a digit in the render and not in the bound or the scale.
    /// <para>The rule: 9, Z and * always; the currency symbol and the editing sign control symbols '+' and '-'
    /// when used as FLOATING insertion symbols (a string of at least two, rule 6); and a PICTURE EDITING
    /// character-1 whose <see cref="EditRule.Floating"/> bind decided. Rule 6's fourth paragraph — "The second
    /// floating symbol represents the leftmost limit of the numeric data that may be stored in the item" — makes
    /// ONE member of a floating string the symbol itself, so <see cref="Capacity"/> is the digit-position count
    /// less one whenever any floating string exists. The <paramref name="picture"/> may hold V and P: neither is
    /// counted. Taking <paramref name="Edits"/> is not optional, which is why <see cref="Of"/> has no overload
    /// without it.</para></summary>
    private readonly record struct MaskFacts(char CurrencyChar, int Plus, int Minus, int Currency, EditRule[]? Edits,
        int DigitSymbols = 0, bool FloatingChar1 = false)
    {
        /// <summary>A single '+' with no '-' (and the reverse) is FIXED insertion; two or more are a floating
        /// string (§2023:13.18.40.5 GR6: "a string of at least two identical floating insertion editing symbols").
        /// The pair of counts is the classification the pre-scan has always used, moved here unchanged.</summary>
        public bool FixedPlus => Plus == 1 && Minus == 0;

        /// <inheritdoc cref="FixedPlus"/>
        public bool FixedMinus => Minus == 1 && Plus == 0;

        /// <summary>One occurrence of the currency symbol is fixed insertion; two or more float.</summary>
        public bool FixedCurrency => Currency == 1;

        /// <summary>Does a floating insertion string of any kind exist in the mask?</summary>
        public bool HasFloating => Currency > 1 || Plus > 1 || Minus > 1 || FloatingChar1;

        /// <summary>The mask's digit-position capacity — the §2023:14.7.5 size-error bound and the width of the
        /// rendered digit string.</summary>
        public int Capacity => HasFloating ? DigitSymbols - 1 : DigitSymbols;

        /// <summary>Is <paramref name="raw"/> (a symbol of the expanded mask) a digit position?</summary>
        public bool IsDigitPosition(char raw)
        {
            char p = char.ToUpperInvariant(raw);
            return p is '9' or 'Z' or '*'
                || (p == CurrencyChar && !FixedCurrency)
                || (p == '+' && !FixedPlus)
                || (p == '-' && !FixedMinus)
                || IsFloatingChar1(raw);
        }

        /// <summary>Is <paramref name="raw"/> a FLOATING PICTURE EDITING character-1 (a digit position by rule 6)?</summary>
        public bool IsFloatingChar1(char raw) => RuleFor(raw, Edits) is { Floating: true };

        /// <summary>Count the mask's symbols. <paramref name="currency"/> is the currency PICTURE SYMBOL (any
        /// case); <paramref name="picture"/> is dot-canonical (a comma-mode mask already swapped).</summary>
        public static MaskFacts Of(string picture, EditRule[]? edits, char currency = '$')
        {
            char cur = char.ToUpperInvariant(currency);
            int plus = 0, minus = 0, cs = 0;
            foreach (char raw in picture)
            {
                char p = char.ToUpperInvariant(raw);
                if (p == '+') plus++;
                else if (p == '-') minus++;
                else if (p == cur) cs++;
            }
            var counted = new MaskFacts(cur, plus, minus, cs, edits);
            int digits = 0;
            bool floatingChar1 = false;
            foreach (char raw in picture)
            {
                if (!counted.IsDigitPosition(raw)) continue;
                digits++;
                if (counted.IsFloatingChar1(raw)) floatingChar1 = true;
            }
            return counted with { DigitSymbols = digits, FloatingChar1 = floatingChar1 };
        }

        /// <summary>⭐ WHERE THE DECIMAL POINT STANDS, decided ONCE for every way a picture says it: <paramref name="At"/>
        /// is the index in the OUTPUT PATTERN (the mask without V and P, which hold no character position,
        /// §2023:13.18.40.4 GR14) of the first symbol at or right of the point, the pattern's length when there is none,
        /// and <paramref name="Scale"/> is the mask's fraction scale. The scale alignment, the end of the suppression
        /// walk and the end of a floating string's landing (§2023:13.18.40.5 GR6a and GR7a, "the decimal point
        /// position") are all read from this one answer, so they cannot place the point differently.</summary>
        public readonly record struct DecimalPoint(int At, int Scale);

        /// <summary>The decimal point position of <paramref name="picture"/>, which is dot-canonical (a comma-mode mask
        /// already swapped) and still holds V and P. §2023:13.18.40.4 GR14:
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
        public DecimalPoint PointOf(string picture)
        {
            int at = -1, position = 0, digitsLeft = 0, digitsRight = 0, scaling = 0;
            bool inFloating = false;   // the floating string's leftmost symbol has been seen
            foreach (char c in picture)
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
}
