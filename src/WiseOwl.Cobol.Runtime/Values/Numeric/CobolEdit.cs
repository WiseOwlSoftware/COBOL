// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Numeric-edited PICTURE formatting (ISO §2023:13.18.40.4 editing rules): simple insertion (<c>B 0 / ,</c>), special
/// insertion (<c>.</c>), fixed insertion (<c>cs</c>, leading <c>+ -</c>, trailing <c>+ - CR DB</c>), floating
/// insertion (<c>$$… ++… --…</c>), and zero suppression/replacement (<c>Z *</c>). The ONE numeric→edited
/// conversion — used by MOVE to a numeric-edited receiver and by arithmetic GIVING/COMPUTE stores (§2023:14.7.7: the
/// result is stored per the MOVE editing rules). The algorithm is proven over the NIST-85
/// corpus and hosted on the typed-native substrate (unscaled <see cref="long"/> + scale; no byte areas, no
/// <c>decimal</c>).
///
/// SPECIAL-NAMES threading (ISO §2023:12.3.7): <c>currency</c> is the mask's currency PICTURE SYMBOL (GR13; the
/// compiler CANONICALIZES every mask's currency symbol to <c>$</c> at bind — <c>PictureAnalyzer</c> — so
/// generated code always passes the default) and <c>currencyString</c> is the currency STRING that symbol expands
/// to when it is not the single character <c>$</c> (§2023:12.3.7.3 SR23: "Literal-7 may have any length"; §2023:13.18.40.4
/// GR14: "The first occurrence of the currency symbol adds the number of characters in the currency string to the
/// size of the item. Each subsequent occurrence of the currency symbol adds one" / AR-15.68.3-3).
/// The core edits on the LOGICAL one-character-per-symbol image and <see cref="Materialize"/> maps that image to
/// the physical one — the ONE place a symbol wider than one character position is written out, shared with the
/// PICTURE EDITING literal of §2023:13.18.40.4 GR14 'es' — so neither multi-character string touches
/// an editing rule; <c>commaMode</c> is DECIMAL-POINT IS COMMA (GR14 — the decimal and grouping
/// separators EXCHANGE functionality; §2023:13.18.40.3 SR13: "the rules for the symbol period apply to the symbol
/// comma, and the rules for the symbol comma apply to the symbol period", and §2023:13.18.40.6: "the precedence rules
/// … are interchanged"). The public entries CANONICALIZE: under comma-mode the mask's <c>.</c>/<c>,</c> are
/// swapped so the core logic always sees dot-as-decimal, and the rendered output swaps back — which realizes
/// GR14b exactly (the inserted decimal separator IS the comma, the inserted grouping separator IS the period),
/// including zero suppression absorbing GROUPING periods and stopping at the COMMA decimal position (§2023:13.18.40.5
/// — a dead-flag bug, fixed here per spec).
/// </summary>
[GeneratedCodeCallable]
public static partial class CobolEdit
{
    /// <summary>One resolved PICTURE EDITING phrase (ISO §2023:13.18.40.5): the user editing <paramref name="Char1"/>
    /// renders as <paramref name="Neg"/> when the value is negative and <paramref name="Pos"/> otherwise
    /// (Table 8 for fixed insertion, Table 9 for floating). The simple-insertion (IS) form is sign-independent
    /// (<c>Neg == Pos</c> = literal-1); the extended sign-control (FOR) form selects by sign, the unspecified
    /// side defaulting to "the space character repeated for the number of characters in" the specified one
    /// (SR12c). character-1 is NEVER a digit position while it renders its literal (SR8 excludes every
    /// digit/edit symbol); a FLOATING character-1's other occurrences ARE digit positions, exactly as a floating
    /// currency symbol's are.
    /// <para>⛔ <paramref name="Neg"/> and <paramref name="Pos"/> are STRINGS, not characters, because
    /// §2023:13.18.40.4 GR14's 'es' entry sizes the item from the literal: "If character-1 is a simple insertion
    /// symbol or a fixed insertion symbol, the size of literal-1 is counted in the size of the item. … For
    /// floating inserting, one occurrence of literal-2 or literal-3 is counted in the size of the item plus one
    /// character for each repetition of character-1." A literal of up to 50 characters is legal (SR9), so the
    /// render is VARIABLE-WIDTH and the 1:1 mask model cannot carry it — which is why a 1:1 mask model would have to reject
    /// both shapes, although Annex D.24 demonstrates both. They are
    /// rendered by the SAME logical-image-then-materialize mechanism the multi-character currency string uses
    /// (<see cref="Materialize"/>): the editing rules still edit one position per symbol, and the one pass that
    /// knows a symbol's physical width expands it.</para>
    /// <para><paramref name="SimpleInsertion"/> is the phrase's FORM, and it is what decides whether this
    /// character-1 belongs to a zero-suppression or floating string (§2023:13.18.40.5 rules 6 and 7: "Any of the
    /// simple insertion editing symbols embedded in this string or to the immediate right of this string are part
    /// of the string"). It is the IS form: rule 3 — "the symbols 'B', '0', '/', ',' and, if literal=1 is
    /// specified, character-1 are used as the simple insertion editing symbols"; the FOR form is FIXED insertion
    /// — rule 5 — "When character-1 is used, and is not a simple insertion character, it represents literal-2, or
    /// literal-3 as the insertion characters". ⛔ It is NOT derivable from <c>Neg == Pos</c>: a FOR phrase may
    /// name the same literal on both sides (<c>PIC ZT9 EDITING T FOR NEGATIVE IS ":" POSITIVE IS ":"</c>),
    /// which is fixed insertion and must survive the suppression walk that eats an IS-form ':' beside it.</para>
    /// <para><paramref name="Floating"/> is rule 6's own test applied to THIS character-1 — "Floating insertion
    /// editing is indicated by specifying a string of at least two identical floating insertion editing symbols",
    /// and rule 6's first sentence lists "the extended editing sign control symbols, if specified" among the
    /// floating insertion symbols. It is decided at bind, where the character-string is in hand.</para></summary>
    [method: GeneratedCodeCallable]
    [GeneratedCodeCallable]
    public readonly record struct EditRule(char Char1, string Neg, string Pos, bool SimpleInsertion, bool Floating)
    {
        /// <summary>The character positions this character-1 renders into — SR12a ("Literal-2 and literal-3 shall
        /// occupy the same number of character positions") and SR12c (the defaulted side is that many spaces)
        /// make the two sides agree, so either answers.</summary>
        public int Width => Neg.Length;
    }

    /// <summary>⛔ THE SIMPLE INSERTION EDITING SYMBOLS — ISO §2023:13.18.40.5 GR3, written down ONCE: "the symbols
    /// 'B', '0', '/', ',' and, if literal=1 is specified, character-1 are used as the simple insertion editing
    /// symbols". Every consumer of the set reads <see cref="IsSimpleInsertionSymbol"/> or
    /// <see cref="TrySimpleInsertion"/> — <see cref="Format"/>'s pass 1 (place the insertion character), its
    /// pass 2 (a symbol inside a suppression string takes the replacement character),
    /// <see cref="FindFloatingPlacement"/> (a symbol inside a floating string is a landing position for the
    /// floating character), <see cref="FormatAlphanumeric"/> and the floating-point significand renderer
    /// (<c>RenderFloat</c>) — because the set was previously spelled out at
    /// each site and the copies drifted to the pair {',', 'B'}, so <c>PIC ZZ/ZZ</c> and <c>PIC ZZ0ZZ</c> kept
    /// their insertion character where no significant numeric character stood to its left and <c>PIC ++/++9</c>
    /// landed its sign four positions early. <c>CobolEditSimpleInsertionDriftTests</c> fails if
    /// the consumers disagree again.</summary>
    public static ReadOnlySpan<char> SimpleInsertionSymbols => "B0/,";

    /// <summary>Is <paramref name="maskChar"/> one of the picture's SIMPLE INSERTION editing symbols
    /// (§2023:13.18.40.5 GR3)? <paramref name="grouping"/> is the character playing the GROUPING separator's part —
    /// ',' in the dot-canonical core, and the caller's own choice on a RAW picture, because DECIMAL-POINT IS
    /// COMMA exchanges the two (§2023:13.18.40.3 SR13: "the rules for the symbol period apply to the symbol comma, and
    /// the rules for the symbol comma apply to the symbol period"). Whichever of the pair is NOT the grouping
    /// separator is the decimal point, whose editing is SPECIAL insertion (rule 4), never simple.</summary>
    public static bool IsSimpleInsertionSymbol(char maskChar, char grouping = ',')
    {
        char u = char.ToUpperInvariant(maskChar);
        return u is ',' or '.' ? maskChar == grouping : SimpleInsertionSymbols.IndexOf(u) >= 0;
    }

    /// <summary>⛔ THE SYMBOLS THAT DEFINE AN EDITED CHARACTER CATEGORY — the one set ISO §2023:13.18.40.4 GR7 and
    /// GR10 BOTH name, word for word: "at least one instance of character-1 or one of the symbols from the set
    /// 'B', '0', '/'". GR7 makes an X/A picture holding one ALPHANUMERIC-EDITED (§2023:8.5.2.4); GR10 makes an N
    /// picture holding one NATIONAL-EDITED (§2023:8.5.2.11); §2023:13.18.40.5 Table 7 then gives both categories SIMPLE
    /// INSERTION and nothing else, which is why one predicate serves both.
    /// <para>It is <see cref="SimpleInsertionSymbols"/> minus the grouping separator: rule 3's set carries ','
    /// as well, but §2023:13.18.40.6 Table 10 admits a ',' only beside the NUMERIC rows — the 'A X' and 'N' rows
    /// carry no ',' cell — so a comma can never stand in a character picture and GR7/GR10 leave it out. Deriving
    /// the set rather than spelling it a third time is the point: a literal list written out at the
    /// alphanumeric arm and, missing character-1, at the national arm would leave GR10's character-1
    /// leg would be refused as an INVALID PICTURE.</para>
    /// </summary>
    /// <param name="maskChar">A symbol of the repeat-expanded picture character-string.</param>
    /// <param name="char1">The picture's declared PICTURE EDITING character-1 letters (§2023:13.18.40.3 SR8),
    /// uppercased; null or empty when the clause carries no EDITING phrase.</param>
    public static bool IsEditedCategorySymbol(char maskChar, IReadOnlySet<char>? char1 = null)
    {
        char u = char.ToUpperInvariant(maskChar);
        if (char1 is not null && char1.Contains(u)) return true;
        return u is not (',' or '.') && SimpleInsertionSymbols.IndexOf(u) >= 0;
    }

    /// <summary>The picture's simple insertion symbols INCLUDING every IS-form PICTURE EDITING character-1, with
    /// the character each one inserts: §2023:13.18.40.5 GR3 — "Simple insertion editing results in the insertion
    /// character occupying the same character position in the edited item as the associated symbol occupies in
    /// character-string-1" — over §2023:13.18.40.4 GR14's per-symbol text ('B' "a character position into which the
    /// character space will be inserted", '0' "the character zero", '/' "the character slant", ',' "the character
    /// comma"). The mask given here is the DOT-CANONICAL one <see cref="Format"/> works on, so the grouping
    /// separator is ','.</summary>
    internal static bool TrySimpleInsertion(char maskChar, EditRule[]? edits, out char inserted)
    {
        char u = char.ToUpperInvariant(maskChar);
        if (edits is not null)
            foreach (var e in edits)
                if (e.SimpleInsertion && u == char.ToUpperInvariant(e.Char1))
                {
                    // Rule 3 is sign-independent: the IS form carries Neg == Pos == literal-1. The LOGICAL
                    // image holds one character per symbol, so a literal wider than one character stands here
                    // as its first character and Materialize writes the whole of it (GR14 'es').
                    inserted = e.Pos.Length > 0 ? e.Pos[0] : ' ';
                    return true;
                }
        if (!IsSimpleInsertionSymbol(u)) { inserted = '\0'; return false; }
        inserted = u == 'B' ? ' ' : maskChar;   // B inserts a space; 0 / and , insert themselves
        return true;
    }

    /// <summary>The EditRule whose character-1 is <paramref name="maskChar"/>, or null.</summary>
    internal static EditRule? RuleFor(char maskChar, EditRule[]? edits)
    {
        if (edits is null) return null;
        char u = char.ToUpperInvariant(maskChar);
        foreach (var e in edits)
            if (u == char.ToUpperInvariant(e.Char1)) return e;
        return null;
    }

    /// <summary>Swap <c>.</c>↔<c>,</c> — the §2023:13.18.40.3 SR13 role exchange, applied to a mask entering the
    /// dot-canonical core and to the rendered output leaving it (the swap is its own inverse).</summary>
    internal static string SwapSeparators(string s)
    {
        var a = s.ToCharArray();
        for (int i = 0; i < a.Length; i++)
            a[i] = a[i] switch { '.' => ',', ',' => '.', _ => a[i] };
        return new string(a);
    }

    /// <summary>Format <paramref name="value"/> (unscaled, with <paramref name="valueScale"/> fraction digits)
    /// into <paramref name="picture"/> — the EXPANDED edited picture (repeats unrolled, uppercased, the implied
    /// decimal point <c>V</c> retained; <c>V</c> occupies no output position).</summary>
    [GeneratedCodeCallable]
    public static string Format(Int128 value, int valueScale, string picture, bool blankWhenZero = false,
        char currency = '$', bool commaMode = false, EditRule[]? edits = null, string? currencyString = null)
    {
        // DECIMAL-POINT IS COMMA: canonicalize the mask (dot = decimal), render, swap the rendered separators
        // back (GR14b). ⛔ The swap is applied to the LOGICAL image and only at the positions whose SYMBOL is a
        // separator, never to the physical one: a currency string or an editing literal may itself hold a '.'
        // or a ',' (§2023:12.3.7.3 SR23 lets literal-7 be any length; SR9 lets a literal be 50 characters), and
        // §2023:13.18.40.3 SR13 exchanges the roles of the two SYMBOLS, not the characters of a literal.
        string mask = commaMode ? SwapSeparators(picture) : picture;
        // The output pattern: V marks the implied point but holds no character position (ISO §2023:13.18.40.3).
        string pattern = mask.Replace("V", "").Replace("P", "");   // V and P hold no output position (§2023:13.18.40.3)
        // The currency STRING replaces the canonical '$' the mask carries whenever it is not that single
        // character — a one-character '#' (§2023:12.3.7.4 GR13) as much as a multi-character "USD" (§2023:12.3.7.3 SR23).
        bool wideCurrency = currencyString is not null && currencyString != currency.ToString();
        var (logical, placedBy, negative) = Render(value, valueScale, mask, pattern, blankWhenZero, currency, edits, wideCurrency);
        if (commaMode)
            for (int i = 0; i < pattern.Length; i++)
                if (pattern[i] is '.' or ',')
                    logical[i] = logical[i] switch { '.' => ',', ',' => '.', _ => logical[i] };
        return Materialize(pattern, logical, placedBy, edits, currency, currencyString, negative);
    }

    /// <summary>⭐ THE LOGICAL RENDER — one character per picture SYMBOL, which is the image every editing rule
    /// of §2023:13.18.40.5 is written about. <see cref="Materialize"/> turns it into the physical image by giving the
    /// two variable-width symbols of §2023:13.18.40.4 GR14 — the currency symbol ('cs', whose currency string "may
    /// have any length") and a PICTURE EDITING character-1 ('es', whose literal may be 50 characters) — the
    /// width GR14 gives them. <paramref name="placedBy"/> is null (and never read) unless some symbol IS wider
    /// than one character, so an ordinary program's render allocates and walks exactly what it did before.
    /// <c>Negative</c> is THE sign every editing path reads (the fixed <c>+ - CR DB</c>, the floating <c>+ -</c>,
    /// the extended editing sign control symbols and <see cref="Materialize"/>), decided ONCE from the value the
    /// receiver ends up holding (see the comment where it is computed).</summary>
    private static (char[] Logical, char[]? PlacedBy, bool Negative) Render(Int128 value, int valueScale, string picture,
        string pattern, bool blankWhenZero, char currency, EditRule[]? edits, bool wideCurrency)
    {
        // ⛔ THE VARIABLE-WIDTH MARKER. `placedBy[i]` names (upper-cased; '\0' for none) the symbol whose whole
        // STRING — the currency string, or literal-1/literal-2/literal-3 — is rendered at position i, as opposed
        // to a digit, a space or a replacement character there. It is the ONE fact Materialize cannot re-derive,
        // because where a FLOATING symbol lands is decided by the suppression walk (§2023:13.18.40.5 GR6a) and
        // not by the mask — and the landing position can be a simple insertion symbol EMBEDDED in the string
        // (rule 6: "part of the string"), whose own character is then NOT the one that lands: the symbol must
        // travel with the position, or Materialize writes the embedded symbol's string where the floating
        // symbol's belongs.
        char[]? placedBy = wideCurrency || HasWideLiteral(edits) ? new char[pattern.Length] : null;

        // Pre-scan (on the full picture): fixed vs floating sign/currency — ONE occurrence is a fixed-insertion
        // character; TWO OR MORE form a floating string whose members are also digit positions (§2023:13.18.40.4).
        // The currency symbol is the program's CURRENCY SIGN PICTURE SYMBOL (ISO §2023:12.3.7.4 GR13; '$' per SR25).
        // ⛔ The digit-position count is MaskFacts' — the ONE derivation Format, TryFormat, MaskCapacity,
        // MaskScale and DeEdit all read — never a loop of this method's own.
        // ⛔ §2023:13.18.40.5 GR6, first sentence: "The currency symbol, the extended editing sign control
        // symbols, if specified, and the fixed editing sign control symbols '+' and '-' are used as the floating
        // insertion symbols" — character-1 under a FOR phrase is one of them, and rule 6's fourth paragraph
        // ("The second floating symbol represents the leftmost limit of the numeric data that may be stored in
        // the item") is what makes its repetitions digit positions, the floating string reserving ONE position
        // for the symbol itself. The rule that decided FLOATING was asked at bind, where the character-string
        // is in hand, and travels on EditRule.Floating.
        var facts = MaskFacts.Of(pattern, edits, currency);
        char currencyChar = facts.CurrencyChar;
        int plusCount = facts.Plus, minusCount = facts.Minus, currencyCount = facts.Currency;
        bool isFixedPlus = facts.FixedPlus, isFixedMinus = facts.FixedMinus, isFixedCurrency = facts.FixedCurrency;
        bool floatingChar1 = facts.FloatingChar1;
        int effectiveDigitCount = facts.Capacity;

        // The decimal point position (V, P, or the '.' insertion) and the mask's fraction scale.
        var point = facts.PointOf(picture);
        int fracDigits = point.Scale;

        // Align the operand to the mask's scale (truncation — §2023:14.9.25 GR: excess fraction digits truncate) and
        // render the absolute digit string at the mask's capacity (excess INTEGER digits truncate high-order).
        // ⛔ The widening is the STORE-CAP form: the digits this mask could never show are
        // dropped decimally BEFORE the multiply, so the high-order truncation two lines below is the LOW-ORDER
        // digits of the true value (§2023:14.6.8.2 GR5: a numeric-edited receiver takes "further alignment, zero fill or truncation"), not the low-order
        // digits of an Int128 wrap. MOVE 10^30 TO PIC Z(8)9.9(9) showed 123822295.304634368 for 0.000000000.
        Int128 scaled = CobolNum.RescaleStoreCap(value, valueScale, fracDigits, CobolRounding.Truncation);
        string digits = DecUnscaled.UAbs(scaled).ToString(System.Globalization.CultureInfo.InvariantCulture);
        if (digits.Length < effectiveDigitCount) digits = digits.PadLeft(effectiveDigitCount, '0');
        else if (digits.Length > effectiveDigitCount) digits = digits[^effectiveDigitCount..];

        // ⛔ THE SIGN IS THE STORED VALUE'S, decided here once, from the digit string above.
        // §2023:13.18.40.5 GR5: "Table 8, Results of fixed insertion editing, shows the character(s) produced by an
        // editing sign control symbol, depending on the value of the data item" — and Table 8's first column is
        // "Positive or zero value". §2023:14.9.25.4 GR6d sends a numeric-edited receiver to §2023:14.6.8.2 GR5: "further
        // alignment, zero fill or truncation, and transfer of digits take place as described in the general rules
        // and editing rules in 13.18.40", so a sending -0.001 into PIC -9.99 stores the value ZERO (§2023:8.8.4.2.4 says
        // the same of comparisons: "Zero is considered a unique value regardless of the sign"): the sign position shows the
        // Positive-or-zero column. The same holds when the HIGH-order digits truncate (-100 into PIC -99 holds
        // 00; a signed numeric receiver keeps the sender's sign there, §2023:14.9.25.4 GR6d.2.a, whose value is zero too;
        // GnuCOBOL's cob_move_display_to_edited tests the digits that land the same way).
        bool negative = value < 0 && digits.AsSpan().IndexOfAnyExcept('0') >= 0;

        // ⛔ BLANK WHEN ZERO (ISO §2023:13.18.8.4 GR1) — "the content of the data item is set to all spaces when the
        // item is a receiving operand and THE VALUE BEING STORED is zero", which is the value the item ENDS UP
        // HOLDING: exactly the digit string above. §2023:14.9.25.4 GR6d closes "Alignment of the numeric value by
        // decimal point, any necessary zero filling, any truncation of digits, and transfer of the algebraic data
        // into the receiving data item, take place as defined in 14.6.8", and §2023:14.6.8.2 GR5 gives a numeric-edited
        // receiver "further alignment, zero fill or truncation" — so a store that truncates to zero at EITHER end (0.4 into
        // PIC 9(3), 100 into PIC 99) stores zero and blanks. §2023:13.18.8.1 says the same in one line: the clause
        // "causes the blanking of an item when a value of zero is being stored in it".
        // ⛔ THE GUARD BELONGS HERE, AFTER THE STORE RESCALE, and nowhere else: every arm reaches this one
        // formatter, but only the arithmetic emitters hand it a value already at the resultant's scale, so a
        // guard on the raw (value, valueScale) pair blanked for COMPUTE and not for MOVE on identical items
        // (MOVE 0.4 TO PIC ZZZ9 BLANK WHEN ZERO rendered '   0'). It is the same "value being
        // stored" that rule 7 b)'s all-suppressed test below already reads.
        if (blankWhenZero && digits.AsSpan().IndexOfAnyExcept('0') < 0)
            return (Filled(' ', pattern.Length), placedBy, false);

        // Pass 1 — right-to-left: fill digit positions, place insertion and fixed characters.
        var output = new char[pattern.Length];
        int digitIdx = digits.Length - 1;
        for (int i = pattern.Length - 1; i >= 0; i--)
        {
            char p = char.ToUpperInvariant(pattern[i]);
            // SIMPLE INSERTION (ISO §2023:13.18.40.5 GR3) — 'B', '0', '/', ',' and every IS-form PICTURE EDITING
            // character-1, from the ONE set (TrySimpleInsertion), resolved BEFORE the metacharacter switch so a
            // literal that happens to be a mask symbol (':', '/', '(', …) is never re-interpreted. Not a digit
            // position (SR8 for character-1; GR14 for the four symbols) — the digit index is untouched.
            if (TrySimpleInsertion(pattern[i], edits, out char simpleIns))
            {
                output[i] = simpleIns;
                if (placedBy is not null && RuleFor(pattern[i], edits) is not null) placedBy[i] = p;
                continue;
            }
            // FIXED INSERTION with an extended editing sign control symbol (rule 5, Table 8): the FOR form selects
            // Neg on a negative value, Pos otherwise (SR12c default = space). A FLOATING one (rule 6) is skipped
            // here and treated below exactly as a floating currency symbol is: its occurrences are DIGIT
            // positions and the literal lands once, at the placement pass.
            if (RuleFor(pattern[i], edits) is { } rule)
            {
                if (!rule.Floating)
                {
                    string lit = negative ? rule.Neg : rule.Pos;
                    output[i] = lit.Length > 0 ? lit[0] : ' ';
                    if (placedBy is not null) placedBy[i] = p;
                    continue;
                }
                output[i] = digitIdx >= 0 ? digits[digitIdx--] : '0';
                continue;
            }
            if (p == currencyChar)
            {
                output[i] = isFixedCurrency ? currencyChar : digitIdx >= 0 ? digits[digitIdx--] : '0';
                if (placedBy is not null && isFixedCurrency) placedBy[i] = p;
                continue;
            }
            switch (p)
            {
                case '9' or 'Z' or '*':
                    output[i] = digitIdx >= 0 ? digits[digitIdx--] : '0';
                    break;
                case '+':
                    output[i] = isFixedPlus ? (negative ? '-' : '+') : digitIdx >= 0 ? digits[digitIdx--] : '0';
                    break;
                case '-':
                    output[i] = isFixedMinus ? (negative ? '-' : ' ') : digitIdx >= 0 ? digits[digitIdx--] : '0';
                    break;
                case '.': output[i] = '.'; break;   // SPECIAL insertion (§2023:13.18.40.5 GR4)
                case 'C':   // CR — spaces when the value is not negative (§2023:13.18.40.4 fixed insertion)
                    if (i + 1 < pattern.Length && char.ToUpperInvariant(pattern[i + 1]) == 'R')
                    {
                        output[i] = negative ? 'C' : ' ';
                        output[i + 1] = negative ? 'R' : ' ';
                    }
                    else output[i] = pattern[i];
                    break;
                case 'R':   // second char of CR — placed by the 'C' case
                    if (!(i > 0 && char.ToUpperInvariant(pattern[i - 1]) == 'C')) output[i] = pattern[i];
                    break;
                case 'D':   // DB
                    if (i + 1 < pattern.Length && char.ToUpperInvariant(pattern[i + 1]) == 'B')
                    {
                        output[i] = negative ? 'D' : ' ';
                        output[i + 1] = negative ? 'B' : ' ';
                    }
                    else output[i] = pattern[i];
                    break;
                default: output[i] = pattern[i]; break;
            }
        }

        // Pass 2 — left-to-right zero suppression/replacement (Z → space, * → asterisk; a floating symbol's zone
        // suppresses like Z). §2023:13.18.40.5 GR7a: "the corresponding replacement character is placed into any
        // character position immediately preceding whichever of the following is encountered first" — the first
        // nonzero numeric character, the first character position for which no zero suppression is specified, or
        // the decimal point position (rule 6 a) is the same walk for a floating string, its landing placed below).
        // ⛔ THE POSITIONS ARE THE STRING'S. Rules 6 and 7 both say "Any of the simple insertion editing symbols
        // embedded in this string or to the immediate right of this string are part of the string" — EMBEDDED or
        // RIGHT, never left, so a simple insertion symbol takes the replacement character only once a member of
        // the string (Z, * or a floating symbol) has been seen. `PIC 0ZZ9` MOVE 1 keeps its leading zero ("0  1")
        // while `PIC ZZ0ZZ` MOVE 12 suppresses the embedded one ("   12"); §2023:13.18.40.4 GR15 says the same from
        // the VALIDATE side — "the character zero if the symbol '0' is neither part of floating insertion editing
        // nor of zero suppression with replacement editing; otherwise, the character zero or, if no significant
        // numeric character appears to its left, the corresponding floating insertion character or replacement
        // character respectively" (the set was the hand-written pair {',', 'B'} and the membership
        // test was missing altogether, so a leading ',' was eaten and an embedded '0' or '/' survived).
        bool suppressing = true;
        bool inString = false;   // a Z / * / floating member has been seen — only then is an insertion "part of the string"
        bool asteriskFill = pattern.Contains('*');
        bool allIntegerSuppressed = true;
        // ⛔ THE DECIMAL POINT ENDS THE WALK, IMPLIED OR WRITTEN. Rules 6 a) and 7 a) both stop at "the decimal
        // point position", and 6 b) / 7 b) read a nonzero value as if the string "were defined only to the left of
        // the decimal point position"; V and P hold no character position, so the point is carried as an index
        // (leading P put it left of every digit position: nothing of PZZ is suppressed unless the value is zero).
        for (int i = 0; i < point.At && suppressing; i++)
        {
            char p = char.ToUpperInvariant(pattern[i]);
            if ((p == currencyChar && !isFixedCurrency) || RuleFor(pattern[i], edits) is { Floating: true })
            {
                inString = true;
                if (output[i] == '0') output[i] = ' ';
                else { suppressing = false; allIntegerSuppressed = false; }
                continue;
            }
            switch (p)
            {
                case 'Z':
                    inString = true;
                    if (output[i] == '0') output[i] = ' ';
                    else { suppressing = false; allIntegerSuppressed = false; }
                    break;
                case '*':
                    inString = true;
                    if (output[i] == '0') output[i] = '*';
                    else { suppressing = false; allIntegerSuppressed = false; }
                    break;
                case '+' when !isFixedPlus:
                case '-' when !isFixedMinus:
                    inString = true;
                    if (output[i] == '0') output[i] = ' ';
                    else { suppressing = false; allIntegerSuppressed = false; }
                    break;
                case '9':
                    suppressing = false;
                    allIntegerSuppressed = false;
                    break;
                default:
                    // Inside the string: a simple insertion symbol is part of it and takes the replacement
                    // character; anything else is "the first character position for which no zero suppression
                    // with replacement is specified" and ends the walk. Outside it (a leading insertion, a
                    // leading fixed sign or currency) nothing is replaced and the string has yet to start.
                    if (!inString) break;
                    if (TrySimpleInsertion(pattern[i], edits, out _))
                    {
                        output[i] = asteriskFill ? '*' : ' ';
                        // The literal is not AT this position — the replacement character is (rule 7 a),
                        // and GR14 'es' still counts the literal's width, so Materialize repeats the
                        // replacement character across it rather than writing literal-1.
                        if (placedBy is not null) placedBy[i] = default;
                    }
                    else suppressing = false;
                    break;
            }
        }

        // Zero + every position suppressible (no fixed 9 anywhere) → the whole field blanks (spaces, or asterisk
        // fill keeping the actual decimal point — §2023:13.18.40.4 zero-suppression rules).
        // ⛔ "If the value is zero and the zero-suppression symbol is the symbol 'Z', all character positions of the
        // item will contain the character space" (§2023:13.18.40.5 GR7b) — the value is the one the item ENDS UP
        // HOLDING — the STORED digit string, the very test the BLANK WHEN ZERO guard above reads,
        // never the pre-truncation `scaled`: 1000 into PIC ***.** stores 00.00 (the high-order digits truncate,
        // §2023:14.6.8.2 GR5 and is all asterisks, decimal point kept.
        bool fullFieldBlanked = false;
        if (allIntegerSuppressed && digits.AsSpan().IndexOfAnyExcept('0') < 0 && !pattern.Contains('9'))
        {
            fullFieldBlanked = true;
            for (int i = 0; i < output.Length; i++)
            {
                char p = char.ToUpperInvariant(pattern[i]);
                output[i] = asteriskFill ? (p == '.' ? '.' : '*') : ' ';
                // "all character positions of the item will contain the character space / asterisk" (rule 7 b)
                // — every position, so no symbol renders its string; Materialize still gives each the width
                // GR14 gives it, so the physical image stays the item's own size.
                if (placedBy is not null) placedBy[i] = default;
            }
        }
        if (fullFieldBlanked && !asteriskFill) return (output, placedBy, negative);

        // Floating symbol placement: the symbol lands at the rightmost suppressed position of its floating zone.
        if (plusCount > 0 && plusCount + minusCount > 1)
        {
            int pos = FindFloatingPlacement(pattern, output, '+', edits, point.At);
            if (pos >= 0) { output[pos] = negative ? '-' : '+'; if (placedBy is not null) placedBy[pos] = '+'; }
        }
        else if (minusCount > 0 && plusCount + minusCount > 1)
        {
            int pos = FindFloatingPlacement(pattern, output, '-', edits, point.At);
            if (pos >= 0) { output[pos] = negative ? '-' : ' '; if (placedBy is not null) placedBy[pos] = '-'; }
        }
        if (currencyCount > 1)
        {
            int pos = FindFloatingPlacement(pattern, output, currencyChar, edits, point.At);
            if (pos >= 0) { output[pos] = currencyChar; if (placedBy is not null) placedBy[pos] = char.ToUpperInvariant(currencyChar); }
        }
        // A FLOATING extended editing sign control symbol lands by the SAME rule 6 a) walk — Table 9 selects
        // literal-2 on a negative value and literal-3 otherwise, the unspecified side being SR12c's spaces.
        // Its other occurrences stay the digits pass 1 wrote.
        if (floatingChar1 && edits is not null)
            foreach (var e in edits)
            {
                if (!e.Floating) continue;
                int pos = FindFloatingPlacement(pattern, output, e.Char1, edits, point.At);
                if (pos < 0) continue;
                string lit = negative ? e.Neg : e.Pos;
                output[pos] = lit.Length > 0 ? lit[0] : ' ';
                if (placedBy is not null) placedBy[pos] = char.ToUpperInvariant(e.Char1);
            }

        return (output, placedBy, negative);
    }

    /// <summary>⛔ ISO §2023:13.18.8.4 GR3's CONTENT TEST — "the content of the sending data item is all spaces",
    /// after which "the value of the sending data item is considered to be zero" wherever the item is a sending
    /// item and the object of the operation is a numeric or numeric-edited data item. The de-editing arm needs
    /// no separate answer: every digit position of an all-spaces image contributes zero, so <see cref="DeEdit"/>
    /// already yields exactly that zero — this predicate exists for the operations that do NOT de-edit by
    /// default, today the relation condition. An EMPTY image answers true vacuously: it has no
    /// character position that is not a space.</summary>
    [GeneratedCodeCallable]
    public static bool IsBlanked(string? image) => image is null || image.AsSpan().IndexOfAnyExcept(' ') < 0;

    /// <summary>DE-EDIT a numeric-edited item's image back to its numeric value (ISO §2023:14.9.25.4 GR5 — a
    /// numeric-edited SENDER moved to a numeric receiver, the COBOL-85 de-editing move): every digit POSITION of
    /// the mask contributes its image digit (a suppressed/replaced position — space, <c>*</c>, a floating symbol's
    /// landing spot — contributes zero), yielding the unscaled value at the mask's fraction scale
    /// (<see cref="MaskScale"/>); the value is negative when the image carries the mask's negative sign
    /// (<c>-</c> anywhere a sign can land, or a non-blank CR/DB). Under EC-DATA-INCOMPATIBLE checking (ISO
    /// §2023:14.6.13.2 GR4: content "not a possible result for any editing operation in that data item" → the
    /// exception, the result undefined) the image is verified to be an editing result — <see cref="Format"/> of the
    /// de-edited value at the mask's scale (with the item's BLANK WHEN ZERO, <paramref name="blankWhenZero"/>) must
    /// reproduce it: Format IS the one editor, so the round trip is the exact test (the
    /// floating-point form's <c>DeEditFloat</c> runs the same round trip through <c>FormatFloatCore</c>); the fatal exception is raised
    /// before any receiver is written. With checking off the digit positions are read as before.</summary>
    [GeneratedCodeCallable]
    public static Int128 DeEdit(string image, string picture, char currency = '$', bool commaMode = false,
        EditRule[]? edits = null, string? currencyString = null, bool blankWhenZero = false)
    {
        Int128 value = DeEditCore(image, picture, currency, commaMode, edits, currencyString, blankWhenZero,
            verify: ExceptionState.IsChecked(CheckedCondition.DataIncompatible), out string? incompatible);
        if (incompatible is not null) ExceptionState.RaiseIfEnabled(CheckedCondition.DataIncompatible, incompatible);
        return value;
    }

    /// <summary>Whether a numeric-edited item's content is one its PICTURE admits (ISO §2023:13.18.40.4 GR15: at the format validation stage of a
    /// VALIDATE statement each symbol's character position "will be checked to contain" what editing places there): the content is a possible
    /// result of editing into the picture, the test <see cref="DeEdit"/> makes under EC-DATA-INCOMPATIBLE checking (§2023:14.6.13.2 GR4), raising
    /// nothing.</summary>
    [GeneratedCodeCallable]
    public static bool ConformsToPicture(string image, string picture, char currency = '$', bool commaMode = false,
        EditRule[]? edits = null, string? currencyString = null, bool blankWhenZero = false)
    {
        DeEditCore(image, picture, currency, commaMode, edits, currencyString, blankWhenZero, verify: true, out string? incompatible);
        return incompatible is null;
    }

    /// <summary>The de-editing walk of <see cref="DeEdit"/>; with <paramref name="verify"/>, <paramref name="incompatible"/> names a content that is
    /// not a possible editing result (null otherwise), and nothing is raised here.</summary>
    private static Int128 DeEditCore(string image, string picture, char currency, bool commaMode, EditRule[]? edits, string? currencyString,
        bool blankWhenZero, bool verify, out string? incompatible)
    {
        incompatible = null;
        string physical = image;
        string rawPicture = picture;
        if (commaMode) picture = SwapSeparators(picture);   // canonicalize (§2023:13.18.40.3 SR13) — digit POSITIONS are unchanged
        string pattern = picture.Replace("V", "").Replace("P", "");   // V and P hold no output position (§2023:13.18.40.3)
        var facts = MaskFacts.Of(pattern, edits, currency);
        char currencyChar = facts.CurrencyChar;
        bool fixedCs = facts.FixedCurrency;
        int csWidth = currencyString is { Length: > 1 } ? currencyString.Length : 1;
        var point = facts.PointOf(picture);   // a floating string lands left of it, so a landing is read back only there

        Int128 value = 0;
        bool negative = false;
        // ⛔ THE PHYSICAL CURSOR. The mask's positions and the image's characters are 1:1 only while every symbol
        // is one character wide; §2023:13.18.40.4 GR14 gives TWO symbols a width of their own — the currency symbol
        // ('cs', whose currency string "may have any length") and a PICTURE EDITING character-1 ('es', whose
        // literal may be 50 characters, SR9) — so the walk advances the image by each symbol's own width. A
        // symbol used with FIXED insertion is unconditionally that wide; a FLOATING one renders its string at
        // exactly one occurrence, so its occurrences are tested against the string and the one that matches is
        // the landing (the others are digit positions, rule 6). This replaces the search-and-collapse pass that
        // served the currency string alone and could not have served the editing literal at all.
        int phys = 0;
        // Whether a DIGIT has been read at a digit position so far: rule 6 a) puts only spaces (and the landed sign)
        // before "the first nonzero numeric character in the item", so a '-' at an embedded character-1 whose literal
        // is itself '-' is the landed sign while no digit precedes it and the literal once one does.
        bool digitSeen = false;
        // The extent of the mask's floating '+'/'-' string: only a character-1 INSIDE it (embedded, or immediately
        // right of its last symbol) can hold the landed sign; one left of it always shows its literal.
        var (signStart, signEnd) = facts.Plus + facts.Minus > 1 && edits is not null
            ? FloatingZone(pattern, facts.Plus > 0 ? '+' : '-', edits, point.At)
            : (-1, -1);
        // The floating strings whose whole landed text (a currency string, an extended sign control literal) can
        // stand on a simple insertion symbol embedded in them, and the sign of a floating extended
        // sign control symbol whose NEGATIVE text is blank: a blank cannot be read at a position, because every
        // suppressed position of the string is a space too, so the item is negative exactly when the POSITIVE
        // text never landed (rule 6 a: a nonzero value always lands one).
        var landings = LandingZones(pattern, edits, currencyChar, !fixedCs && csWidth > 1, currencyString, point.At);
        bool signByAbsence = false;
        if (edits is not null)
            foreach (var fe in edits)
                if (fe.Floating && fe.Neg != fe.Pos && IsBlanked(fe.Neg) && !IsBlanked(fe.Pos)) signByAbsence = true;
        bool positiveLanded = false;
        for (int i = 0; i < pattern.Length && phys < image.Length; i++)
        {
            char p = char.ToUpperInvariant(pattern[i]);
            char c = image[phys];
            // A BLANK landing wider than one space starts a run of spaces that no position can claim alone.
            if (!digitSeen && landings is not null && BlankLandingRun(image, phys, i, pattern, edits, landings) is { } run)
            {
                phys += run.Chars;
                i += run.Positions - 1;
                continue;
            }
            // ⛔ A floating string's landing on a simple insertion symbol embedded in it (rule 6: part of the
            // string; Materialize writes it, see LandedStringAt) holds the landed text, not the symbol's own.
            // Only before the first digit: after one, the symbol shows its own literal.
            if (!digitSeen && landings is not null && TrySimpleInsertion(pattern[i], edits, out _)
                && LandedStringAt(image, phys, RuleFor(pattern[i], edits)?.Width ?? 1, i, landings) is { } landed)
            {
                if (landed.Negative) negative = true;
                if (landed.Positive) positiveLanded = true;
                phys += landed.Width;
                continue;
            }
            // A user EDITING character-1 holds no digit while it renders its literal; a sign-control (FOR)
            // character-1 whose image text is literal-2 recovers the sign (ISO §2023:13.18.40.5 Table 8 / Table 9 —
            // the de-editing MOVE, §2023:14.9.25.4 GR5).
            if (RuleFor(pattern[i], edits) is { } e)
            {
                int w = Math.Max(1, e.Width);
                if (!e.Floating)
                {
                    if (e.Neg != e.Pos && Matches(image, phys, e.Neg)) negative = true;
                    // ⛔ A character-1 EMBEDDED in a floating '+'/'-' string is a landing position of that string
                    // (rule 6: "simple insertion editing symbols embedded in this string ... are part of the string"),
                    // so the sign lands there as '-' when the literal was overwritten: the same read as at a string
                    // member below (FindFloatingPlacement writes it). A literal that is itself '-'
                    // is told from the landed sign by position (digitSeen above). A character-1 outside the string
                    // (left of its first symbol, or past its end) is never a landing position: its '-' is the
                    // literal (FloatingZone is the one extent both walks read).
                    // The landed sign stands at the END of the symbol's slot, the slot's other characters holding the
                    // replacement space (Materialize; GR14 'es' counts the whole literal width).
                    else if (i >= signStart && i < signEnd && phys + w <= image.Length && image[phys + w - 1] == '-'
                             && (!digitSeen || !Matches(image, phys, e.Pos))) negative = true;
                    phys += w;
                    continue;
                }
                // A BLANK text is no evidence at a position (the suppressed positions are spaces too), and a
                // suppressed position is ONE space wide: a blank landing wider than one is read as a whole run
                // by BlankLandingRun above, and signByAbsence reads a blank negative text from the positive
                // text never landing. Only a nonblank text is matched here, at its own width.
                if (!IsBlanked(e.Neg) && Matches(image, phys, e.Neg)) { if (e.Neg != e.Pos) negative = true; phys += w; continue; }
                if (!IsBlanked(e.Pos) && Matches(image, phys, e.Pos)) { if (e.Neg != e.Pos) positiveLanded = true; phys += w; continue; }
                value = value * 10 + (c is >= '0' and <= '9' ? c - '0' : 0);   // a floating repetition — a digit position
                if (c is >= '0' and <= '9') digitSeen = true;
                phys++;
                continue;
            }
            if (p == currencyChar)
            {
                if (fixedCs) { phys += csWidth; continue; }
                if (csWidth > 1 && Matches(image, phys, currencyString!)) { phys += csWidth; continue; }
                value = value * 10 + (c is >= '0' and <= '9' ? c - '0' : 0);
                if (c is >= '0' and <= '9') digitSeen = true;
                phys++;
                continue;
            }
            phys++;
            // The currency symbol and every FLOATING character-1 were answered above, so the digit positions
            // left are 9/Z/* and a floating '+'/'-' — MaskFacts' own predicate, not a copy of it.
            if (facts.IsDigitPosition(pattern[i]))
            {
                value = value * 10 + (c is >= '0' and <= '9' ? c - '0' : 0);
                if (c is >= '0' and <= '9') digitSeen = true;
                // ⛔ A FLOATING '+' or '-' member holds the sign where it LANDS (§2023:13.18.40.5 GR6a): a position of
                // the string holds a digit, a suppression space or the landed sign, so a '-' at one IS the item's
                // negative sign — for the floating '+' string as much as for the floating '-' one (
                // Format writes '-' for a negative value at the landing of either). Read AT the position, never as a
                // scan of the whole image: a '-' inside a currency string or an editing literal is that symbol's
                // text, and the arms above consumed those before this line.
                if (c == '-' && p is '+' or '-') negative = true;
                continue;
            }
            if (c == '-') negative = true;                      // a fixed sign position holding minus
            else if (p == 'C' && c == 'C') negative = true;     // CR rendered (negative value)
            else if (p == 'D' && c == 'D') negative = true;     // DB rendered
        }
        if (signByAbsence && !positiveLanded) negative = true;
        Int128 result = negative ? -value : value;
        if (verify)
        {
            // Re-edit through the PUBLIC entry with the ORIGINAL mask and flag: the comma swap belongs to the
            // logical image (a currency string or an editing literal may itself hold a separator), so it is
            // Format's to apply, never a swap over the physical result.
            string expected = Format(result, point.Scale, rawPicture,
                blankWhenZero, currency, commaMode, edits, currencyString);
            if (expected != physical)
                incompatible = $"the content '{physical}' is not a possible result of editing into {picture} (a de-editing MOVE, ISO §2023:14.6.13.2 GR4)";
        }
        return result;
    }

    /// <summary>Checked numeric→edited conversion for ARITHMETIC stores under ON SIZE ERROR (ISO §2023:14.7.5 — size
    /// error condition case 3: after decimal-point alignment, |value| exceeds the mask's digit positions; storing
    /// rule 2: that resultant is left UNCHANGED and only the flag is set, the statement's other receivers still
    /// store). MOVE keeps the unchecked <see cref="Format"/> — high-order truncation IS the defined MOVE behavior
    /// (§2023:14.9.25).</summary>
    [GeneratedCodeCallable]
    public static bool TryFormat(Int128 value, int valueScale, string picture, out string image,
        bool blankWhenZero = false, char currency = '$', bool commaMode = false, EditRule[]? edits = null,
        string? currencyString = null)
    {
        var (capacity, fracDigits) = MaskCapacity(picture, edits, currency, commaMode);
        // ⛔ The capacity test may never look at a WRAPPED alignment: a widening the Int128
        // carrier cannot form is further from zero than any mask can show (§2023:14.7.5 case 3), and the wrap can
        // land back inside `capacity` — a guard that silently passes exactly the magnitudes it exists to catch.
        if (!CobolNum.WideningFits(value, fracDigits - valueScale)) { image = string.Empty; return false; }
        Int128 scaled = CobolNum.Rescale(value, valueScale, fracDigits, CobolRounding.Truncation);
        if (DecUnscaled.UAbs(scaled) >= (UInt128)CobolNum.Pow10Wide(capacity)) { image = string.Empty; return false; }
        image = Format(value, valueScale, picture, blankWhenZero, currency, commaMode, edits, currencyString);
        return true;
    }

    // ── THE VARIABLE-WIDTH SYMBOLS (§2023:13.18.40.4 GR14 / AR-15.68.3-3) ─────────────────────
    // The editing rules of §2023:13.18.40.5 are written for symbols that each occupy ONE character position, and two
    // symbols do not: the currency symbol, whose currency string "may have any length" (§2023:12.3.7.3 SR23), and a
    // PICTURE EDITING character-1, whose literal may be 50 characters (§2023:13.18.40.3 SR9). Both are handled the
    // same way and in one place — edit the LOGICAL image (one position per symbol, so every editing rule reads
    // as written), then let Materialize give each symbol the width GR14 gives it. DeEdit walks the same widths
    // in reverse. Nothing else in this file knows that a symbol can be wider than one character.

    /// <summary>⭐ LOGICAL → PHYSICAL, the ONE place a picture symbol wider than one character position is
    /// written out. <paramref name="placedBy"/> is null when no symbol is wide, and then the logical image IS the
    /// physical one — an ordinary program pays nothing for this.
    /// <para>The widths are ISO §2023:13.18.40.4 GR14's own:</para>
    /// <list type="bullet">
    ///   <item><b>cs</b> — "The first occurrence of the currency symbol adds the number of characters in the
    ///     currency string to the size of the item. Each subsequent occurrence of the currency symbol adds one."
    ///     Fixed insertion renders the string once, at the symbol's position; floating insertion lands it once,
    ///     wherever rule 6 a) put it, and the other occurrences are digit positions one character wide.</item>
    ///   <item><b>es</b> — "If character-1 is a simple insertion symbol or a fixed insertion symbol, the size of
    ///     literal-1 is counted in the size of the item. … For extended editing sign control symbols with fixed
    ///     insertion, each occurrence of the character(s) specified in the associated literal are counted in the
    ///     size of the item. For floating inserting, one occurrence of literal-2 or literal-3 is counted in the
    ///     size of the item plus one character for each repetition of character-1." So a NON-floating
    ///     character-1 is literal-wide at EVERY occurrence — including one the zero-suppression walk overwrote,
    ///     which then carries that many replacement characters — and a floating one is literal-wide at exactly
    ///     the occurrence it landed on.</item>
    /// </list>
    /// <para>When a floating symbol never landed — §2023:13.18.40.5 GR6b's zero value, or a BLANK WHEN ZERO
    /// image — "all character positions will contain the space character", so the item's own width is still
    /// owed: the FIRST occurrence carries it, and every position is a space either way. This is the shape the
    /// currency string had alone, generalized so the EDITING literal of §2023:13.18.40.3 SR9 — up to
    /// 50 characters, and Annex D.24's own examples — renders by the same mechanism.</para>
    /// </summary>
    private static string Materialize(string pattern, char[] logical, char[]? placedBy, EditRule[]? edits,
        char currency, string? currencyString, bool negative)
    {
        if (placedBy is null) return new string(logical);
        char currencyChar = char.ToUpperInvariant(currency);
        bool wideCurrency = currencyString is not null && currencyString != currency.ToString();
        // One pre-pass over the mask: each wide symbol's FIRST occurrence, and whether any position rendered
        // its string — the two facts the per-position decision needs, so the walk stays linear. The landing
        // position is read from placedBy, not from the mask: a floating string can land on a simple insertion
        // symbol embedded in it.
        int firstCurrency = -1;
        bool anyCurrencyPlaced = false;
        var firstChar1 = new Dictionary<char, int>(2);
        var char1Placed = new HashSet<char>(2);
        for (int i = 0; i < pattern.Length; i++)
        {
            char p = char.ToUpperInvariant(pattern[i]);
            if (wideCurrency && p == currencyChar)
            {
                if (firstCurrency < 0) firstCurrency = i;
            }
            else if (RuleFor(pattern[i], edits) is { Width: > 1 })
                firstChar1.TryAdd(p, i);
            if (placedBy[i] == default) continue;
            if (wideCurrency && placedBy[i] == currencyChar) anyCurrencyPlaced = true;
            else if (RuleFor(placedBy[i], edits) is not null) char1Placed.Add(placedBy[i]);
        }
        var sb = new System.Text.StringBuilder(logical.Length + 16);
        for (int i = 0; i < pattern.Length; i++)
        {
            char p = char.ToUpperInvariant(pattern[i]);
            char by = placedBy[i];
            if (by != default && by != p)
            {
                // ⛔ A FLOATING string landed on a simple insertion symbol EMBEDDED in it (rule 6 a: the sign or
                // currency goes "into the character position(s) immediately preceding" the first nonzero digit,
                // and rule 6 makes the embedded symbols part of the string). The landed string is the FLOATING
                // symbol's, never the embedded symbol's own: it stands immediately before the next position, and
                // the slot's other characters, which GR14 still counts, hold the replacement space.
                // DeEdit reads the same layout (LandedStringAt).
                int slot = RuleFor(pattern[i], edits)?.Width ?? 1;
                sb.Append(' ', slot - 1).Append(LandedText(by, logical[i]));
                continue;
            }
            if (wideCurrency && p == currencyChar)
            {
                if (by != default) sb.Append(currencyString);
                else if (i == firstCurrency && !anyCurrencyPlaced) sb.Append(logical[i], currencyString!.Length);
                else sb.Append(logical[i]);
                continue;
            }
            if (RuleFor(pattern[i], edits) is { Width: > 1 } e)
            {
                if (by != default) sb.Append(negative ? e.Neg : e.Pos);
                else if (!e.Floating || (i == firstChar1[p] && !char1Placed.Contains(p))) sb.Append(logical[i], e.Width);
                else sb.Append(logical[i]);
                continue;
            }
            sb.Append(logical[i]);
        }
        return sb.ToString();

        // The string the symbol `by` renders where it lands: the currency string, literal-2 / literal-3, or the one
        // character the logical image holds there (a floating '+' / '-' sign, or a one-character currency symbol).
        string LandedText(char by, char logicalChar) =>
            wideCurrency && by == currencyChar ? currencyString!
            : RuleFor(by, edits) is { } r ? (negative ? r.Neg : r.Pos)
            : logicalChar.ToString();
    }

    /// <summary>Does the image carry <paramref name="text"/> at <paramref name="at"/>? An empty literal matches
    /// nothing, so a degenerate EDITING literal cannot swallow the walk.</summary>
    private static bool Matches(string image, int at, string text)
        => text.Length > 0 && at + text.Length <= image.Length
           && string.CompareOrdinal(image, at, text, 0, text.Length) == 0;

    /// <summary>Is any EDITING literal wider than the one character position the logical image gives it
    /// (§2023:13.18.40.4 GR14 'es')? The whole variable-width path is skipped when none is.</summary>
    private static bool HasWideLiteral(EditRule[]? edits)
    {
        if (edits is null) return false;
        foreach (var e in edits) if (e.Width > 1) return true;
        return false;
    }

    private static char[] Filled(char c, int n)
    {
        var a = new char[n];
        Array.Fill(a, c);
        return a;
    }

    /// <summary>The mask's total digit-position capacity (9/Z/* plus floating-string members, less the ONE
    /// position the floating symbol itself occupies) and its fraction scale — the §2023:14.7.5 size-error bound. Both
    /// come from <see cref="MaskFacts"/>, the same facts <see cref="Format"/> renders from, so the bound and the
    /// image cannot disagree. <paramref name="edits"/> is required: a FLOATING extended editing
    /// sign control symbol is a digit position (§2023:13.18.40.5 GR6) only when the rules are in hand, and a
    /// caller with no PICTURE EDITING phrase says so with <c>null</c>. Public so the compiler can reuse the ONE
    /// canonical edited digit-position count for the HIGHEST/LOWEST-ALGEBRAIC PICTURE fold (§2023:15.43/§2023:15.58;
    /// singular-pattern).</summary>
    public static (int Capacity, int FracDigits) MaskCapacity(string picture, EditRule[]? edits, char currency = '$',
        bool commaMode = false)
    {
        if (commaMode) picture = SwapSeparators(picture);   // canonicalize (§2023:13.18.40.3 SR13)
        var facts = MaskFacts.Of(picture, edits, currency);
        return (facts.Capacity, facts.PointOf(picture).Scale);
    }

    /// <summary>The mask's fraction scale — the digit positions right of the point (<c>MaskFacts.PointOf</c>). Public so
    /// the compiler can fold the working scale of an edited RECEIVER at emit time (a quotient/ROUNDED result must
    /// be computed and rounded AT this scale before editing, ISO §2023:14.7.4/§2023:14.7.7). <paramref name="edits"/> is
    /// required for the reason <see cref="MaskCapacity"/>'s is.</summary>
    public static int MaskScale(string picture, EditRule[]? edits, char currency = '$', bool commaMode = false)
    {
        if (commaMode) picture = SwapSeparators(picture);   // canonicalize (§2023:13.18.40.3 SR13) — the comma IS the decimal position
        return MaskFacts.Of(picture, edits, currency).PointOf(picture).Scale;
    }

    /// <summary>⭐ THE EDITED CHARACTER CATEGORIES' formatter — ISO §2023:13.18.40.5 <b>Table 7</b> gives category
    /// ALPHANUMERIC-EDITED and category NATIONAL-EDITED the SAME single type of editing, "Simple insertion", and
    /// nothing else, so ONE renderer serves both: every insertion position supplies its character from the ONE
    /// set (<see cref="TrySimpleInsertion"/>) — rule 3, "the insertion character occupying the same character
    /// position in the edited item as the associated symbol occupies in character-string-1" — and every OTHER
    /// position is a data position, filled from <paramref name="source"/> left-to-right and space-padded when the
    /// source is exhausted (§2023:14.6.8.4/§2023:14.6.8.5 alignment).
    /// <para>⛔ THE DATA POSITIONS ARE THE COMPLEMENT OF THE INSERTION POSITIONS, not a symbol list, and that is
    /// what makes this one method rather than two. The alphanumeric-edited mask holds only A X 9 B 0 / and
    /// character-1 (GR7 + Table 10's 'A X' row) and the national-edited mask only N B 0 / and character-1 (GR10 +
    /// the 'N' row), so "not an insertion symbol" IS "a data position" in both, while a symbol list has to name
    /// 'N' in a second arm — the shape that left <c>PIC NNBNN</c> with no renderer at all.</para>
    /// <para>⛔ <paramref name="edits"/> is the same <c>EditRule[]</c> channel the numeric-edited path takes, and
    /// it is not optional in practice: GR7 and GR10 both name character-1 as a constituent, so
    /// <c>PIC XXTXX EDITING T IS ":"</c> renders <c>AB:CD</c> and <c>PIC NNTNN EDITING T IS N":"</c> renders
    /// <c>AB:CD</c> in national characters, never the mask LETTER (this arm of the dispatch had no
    /// rules parameter at all and every emit site dropped <c>PicInfo.EditingRules</c>; the compiler reaches this
    /// method with the value and the picture, and renders the mask and the
    /// rules together from the one <c>PicInfo</c>). A FOR-phrase character-1 cannot occur here — §2023:13.18.40.3 SR12
    /// limits it to numeric and numeric-edited items and SR12 b) to the symbols 9 . cs P V Z — so every rule
    /// reaching this method is simple insertion.</para>
    /// <para>The national arm needs no separate character repertoire: §2023:13.18.40.4 GR2 puts the insertion
    /// characters in "the national character representation" when the item's usage is national, and under the
    /// D-N1 model one national position IS one UTF-16 <c>char</c>, so the space / zero / slant an edit inserts
    /// are the very characters this method writes.</para></summary>
    [GeneratedCodeCallable]
    public static string FormatSimpleInsertion(string source, string picture, EditRule[]? edits = null)
    {
        // The common case — every symbol one character position wide — writes straight into a char[].
        if (!HasWideLiteral(edits))
        {
            var output = new char[picture.Length];
            int n = 0;
            for (int i = 0; i < picture.Length; i++)
                output[i] = TrySimpleInsertion(picture[i], edits, out char ins) ? ins
                    : n < source.Length ? source[n++] : ' ';
            return new string(output);
        }
        // A multi-character literal-1: §2023:13.18.40.4 GR14 'es' — "If character-1 is a simple insertion symbol …
        // the size of literal-1 is counted in the size of the item" — so the position is literal-1 wide, at
        // EVERY occurrence, and `PIC XXTXX EDITING T IS "::"` is a SIX-character item rendering `AB::CD`
        // so the size of the item counts literal-1's full width.
        var sb = new System.Text.StringBuilder(picture.Length + 16);
        int si = 0;
        for (int i = 0; i < picture.Length; i++)
        {
            if (RuleFor(picture[i], edits) is { } e) { sb.Append(e.Pos); continue; }   // rule 3 is sign-independent
            if (TrySimpleInsertion(picture[i], edits, out char ins)) { sb.Append(ins); continue; }
            sb.Append(si < source.Length ? source[si++] : ' ');
        }
        return sb.ToString();
    }

    /// <summary>Whether an alphanumeric-edited or national-edited item's content is one its PICTURE admits (ISO §2023:13.18.40.4 GR15, the format
    /// validation stage of a VALIDATE statement): each simple insertion position holds its insertion character ('B' a space, '0' a zero, '/' a
    /// slant, a PICTURE EDITING character-1 its literal-1, at that literal's width, GR14 'es'), each 'A' position "an alphabetic character" by "the
    /// rules for the ALPHABETIC class condition" (under <paramref name="classification"/>, the coded character set's when null), each '9'
    /// position a digit, and the content is the picture's size; 'X' and 'N' positions admit any character. Neither category has suppression or
    /// floating insertion (§2023:13.18.40.5 GR2, Table 7), so no position depends on another.</summary>
    [GeneratedCodeCallable]
    public static bool SimpleInsertionConforms(string image, string picture, EditRule[]? edits = null,
        Globalization.LocaleFacts? classification = null)
    {
        int phys = 0;
        foreach (char symbol in picture)
        {
            if (RuleFor(symbol, edits) is { SimpleInsertion: true } rule)
            {
                if (!Matches(image, phys, rule.Pos)) return false;
                phys += rule.Pos.Length;
                continue;
            }
            if (phys >= image.Length) return false;
            char c = image[phys];
            if (TrySimpleInsertion(symbol, edits, out char inserted))
            {
                if (c != inserted) return false;
            }
            else
                switch (char.ToUpperInvariant(symbol))
                {
                    case 'A' when !CobolClass.IsAlphabetic(c.ToString(), classification): return false;
                    case '9' when c is not (>= '0' and <= '9'): return false;
                }
            phys++;
        }
        return phys == image.Length;
    }

    /// <summary>The rightmost suppressed position within a floating symbol's string — its own occurrences plus the
    /// SIMPLE INSERTION symbols the string absorbs (ISO §2023:13.18.40.5 GR6: "Any of the simple insertion editing
    /// symbols embedded in this string or to the immediate right of this string are part of the string"), read
    /// from the ONE set (<see cref="TrySimpleInsertion"/>). Rule 6 a) then lands "a single occurrence of the
    /// replacement character(s) … into the character position(s) immediately preceding whichever of the following
    /// is encountered first" — the first nonzero numeric character, the first character position for which no
    /// floating insertion editing is specified, or the decimal point position — which is exactly the rightmost
    /// position of the string that pass 2 left suppressed; "Any character positions preceding this (these)
    /// insertion character(s) will contain the space character", which pass 2 has already done.</summary>
    private static int FindFloatingPlacement(string pattern, char[] output, char floatChar, EditRule[]? edits,
        int pointAt)
    {
        var (start, end) = FloatingZone(pattern, floatChar, edits, pointAt);
        int lastSuppressed = -1;
        for (int i = start; i >= 0 && i < end; i++)
        {
            if (output[i] != ' ') break;   // a digit or a literal ends the suppressed run
            lastSuppressed = i;
        }
        return lastSuppressed;
    }

    /// <summary>⛔ THE EXTENT OF A FLOATING STRING — written ONCE, read by <see cref="FindFloatingPlacement"/> (where
    /// the sign lands) and by <see cref="DeEdit"/> (where a landed sign can be read back). ISO §2023:13.18.40.5 GR6:
    /// "Any of the simple insertion editing symbols embedded in this string or to the immediate right of this
    /// string are part of the string", so the string runs from the first <paramref name="floatChar"/> through
    /// every following occurrence of it or simple insertion symbol (<see cref="TrySimpleInsertion"/>), and ends at
    /// the first other symbol or at the decimal point position <paramref name="pointAt"/>, whichever comes first: rule
    /// 6 a) lands the symbol immediately before "the decimal point position" at the latest, and rule 6 b) treats a
    /// string that goes past the point "as if the floating insertion editing were defined only to the left of the
    /// decimal point position", so <c>$VB$</c> shows its currency symbol left of the B's space. A simple insertion symbol
    /// LEFT of the first occurrence is not part of it and always shows its own character. Returns the half-open range,
    /// <c>Start = -1</c> when the mask holds no occurrence.</summary>
    private static (int Start, int End) FloatingZone(string pattern, char floatChar, EditRule[]? edits, int pointAt)
    {
        char target = char.ToUpperInvariant(floatChar);
        int start = pattern.AsSpan().IndexOfAny(target, char.ToLowerInvariant(target));
        if (start < 0) return (-1, -1);
        int end = start;
        while (end < pointAt
               && (char.ToUpperInvariant(pattern[end]) == target || TrySimpleInsertion(pattern[end], edits, out _)))
            end++;
        return (start, end);
    }

    /// <summary>A floating string whose WHOLE-STRING landing (the currency string, or an extended sign control
    /// symbol's literal-2/literal-3) can stand on a simple insertion symbol embedded in it: its
    /// <see cref="FloatingZone"/> and the text it lands as on a negative (<c>Neg</c>) and a nonnegative
    /// (<c>Pos</c>) value. The floating <c>+</c>/<c>-</c> strings are not here: their landing is the one
    /// character, read at the position.</summary>
    private readonly record struct LandingZone(int Start, int End, string Neg, string Pos)
    {
        /// <summary>The landed text's width (SR12a: both texts occupy the same number of positions).</summary>
        public int Width => Neg.Length;

        /// <summary>Does a landing of this string show only spaces, over more than one position? Then it cannot be
        /// told from the suppression spaces around it by looking at one position.</summary>
        public bool BlankWide => Width > 1 && (IsBlanked(Neg) || IsBlanked(Pos));
    }

    /// <summary>The landing zones of a mask for <see cref="DeEdit"/>: one per FLOATING extended sign control
    /// symbol and one for a floating currency symbol whose currency string is wider than one character; null
    /// when the mask holds none, so the common mask pays nothing. They are the strings
    /// <see cref="Materialize"/> writes with a landing on an embedded symbol.</summary>
    private static List<LandingZone>? LandingZones(string pattern, EditRule[]? edits, char currencyChar,
        bool floatingWideCurrency, string? currencyString, int pointAt)
    {
        List<LandingZone>? zones = null;
        if (edits is not null)
            foreach (var e in edits)
            {
                if (!e.Floating) continue;
                var (start, end) = FloatingZone(pattern, e.Char1, edits, pointAt);
                if (start >= 0) (zones ??= []).Add(new LandingZone(start, end, e.Neg, e.Pos));
            }
        if (floatingWideCurrency)
        {
            var (start, end) = FloatingZone(pattern, currencyChar, edits, pointAt);
            if (start >= 0) (zones ??= []).Add(new LandingZone(start, end, currencyString!, currencyString!));
        }
        return zones;
    }

    /// <summary>The run of spaces a BLANK landing wider than one position belongs to, read at the first symbol of
    /// its floating string (<paramref name="at"/>): a blank text cannot be told from the one-space suppressed
    /// positions around it by looking at one position, so the whole suppressed prefix is read at once. Returns the
    /// physical characters the prefix occupies and the mask positions it covers (the last of them is the landing),
    /// or null when this is not the start of such a prefix: a nonblank landing follows the spaces (the per-position
    /// reads then answer), or the widths do not add up.</summary>
    private static (int Chars, int Positions)? BlankLandingRun(string image, int phys, int at, string pattern,
        EditRule[]? edits, List<LandingZone> zones)
    {
        foreach (var z in zones)
        {
            if (z.Start != at || !z.BlankWide) continue;
            int run = image.AsSpan(phys).IndexOfAnyExcept(' ');
            if (run < 0) return (image.Length - phys, 1);   // the rest is blank: zero, nothing lands, nothing to read
            int next = phys + run;
            // A nonblank landing follows the run: the suppressed positions before it are one space each and
            // the per-position reads answer, the landing itself included.
            if (LandsAt(image, phys, next, z.Neg) || LandsAt(image, phys, next, z.Pos)) return null;
            // Otherwise the run is the string's whole suppressed prefix, and the LAST of its positions is the
            // landing of the blank text (rule 6 a): every position is one space wide (a symbol embedded in the
            // string, its own width) and the landing takes Width - 1 more. Walk the positions until they sum to it.
            int target = run - (z.Width - 1);
            int sum = 0;
            for (int j = at; j < z.End && sum < target; j++)
            {
                sum += j > at && RuleFor(pattern[j], edits) is { Floating: false } r ? r.Width : 1;
                if (sum == target) return (run, j - at + 1);
            }
            // The run outlasts the string: every position of the string is suppressed, the landing is its LAST
            // position (rule 6 a: the rightmost suppressed one) and the spaces past it are the suppressed
            // positions to its right (a Z beside a FOR character-1, SR12b), one space wide each
            // (a simple insertion symbol among them, its own width). They must account for the run exactly.
            for (int j = z.End; j < pattern.Length && sum < target; j++)
            {
                sum += RuleFor(pattern[j], edits) is { Floating: false } r ? r.Width : 1;
                if (sum == target) return (run, j - at + 1);
            }
        }
        return null;
    }

    /// <summary>Does a NONBLANK landed <paramref name="text"/> stand in the image with its first nonspace character
    /// at <paramref name="next"/>, the first nonspace character after the suppressed run that begins at
    /// <paramref name="phys"/>? A literal may begin with spaces (<c>" -"</c>, <c>" CR"</c>: SR9 and SR12 limit only a
    /// literal's kind and width), and those spaces are part of the run, so the text starts that many characters
    /// BEFORE <paramref name="next"/> (never before the run).</summary>
    private static bool LandsAt(string image, int phys, int next, string text)
    {
        if (IsBlanked(text)) return false;
        int start = next - text.AsSpan().IndexOfAnyExcept(' ');
        return start >= phys && Matches(image, start, text);
    }

    /// <summary>⛔ DE-EDITING'S HALF OF A LANDING ON AN EMBEDDED SYMBOL: does the image, at the physical offset
    /// <paramref name="phys"/> of the simple insertion symbol at mask position <paramref name="at"/>, carry the
    /// string a floating string landed there? <see cref="Materialize"/> writes it as the slot's
    /// <paramref name="slot"/> - 1 replacement spaces and then the landed text (ISO §2023:13.18.40.5 GR6a), the
    /// text being literal-2 on a negative value, literal-3 otherwise, and the currency string either way).
    /// Reports which sign text it was (<c>Negative</c>; <c>Positive</c> for a nonnegative text of a zone whose
    /// two texts differ, the evidence <see cref="DeEdit"/> needs when the negative text is blank) and the
    /// physical width the slot occupies, or null when the position is not a landing: a BLANK text cannot be told
    /// from the suppression spaces around it, and a position the caller reaches after a digit shows the
    /// symbol's own literal (rule 6 a puts only spaces and the landed string before the first nonzero digit),
    /// so neither is answered here.</summary>
    private static (bool Negative, bool Positive, int Width)? LandedStringAt(string image, int phys, int slot, int at,
        List<LandingZone> zones)
    {
        int text = phys + slot - 1;
        if (text > image.Length || image.AsSpan(phys, slot - 1).IndexOfAnyExcept(' ') >= 0) return null;
        foreach (var z in zones)
        {
            if (at <= z.Start || at >= z.End) continue;
            if (z.Neg != z.Pos && !IsBlanked(z.Neg) && Matches(image, text, z.Neg)) return (true, false, slot - 1 + z.Neg.Length);
            if (!IsBlanked(z.Pos) && Matches(image, text, z.Pos)) return (false, z.Neg != z.Pos, slot - 1 + z.Pos.Length);
        }
        return null;
    }
}
