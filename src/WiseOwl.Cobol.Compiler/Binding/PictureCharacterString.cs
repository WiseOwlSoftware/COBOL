// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>character-string-1 of the PICTURE clause as text (ISO §2023:13.18.40.3 SR4 and SR6, §2023:13.18.40.4 GR4): how long it may be
/// written, the case its symbols are read in, the repetition factors and their expansion, and the size its symbols give the item.
/// What the symbols mean together is <see cref="PictureComposition"/>'s and <see cref="PictureAnalyzer"/>'s.</summary>
internal static class PictureCharacterString
{
    /// <summary>
    /// ⛔ ISO §2023:13.18.40.4 GR4 — THE SIZE OF A PICTURE-DESCRIBED ELEMENTARY ITEM, WRITTEN ONCE.
    /// "The size in boolean positions or character positions of an elementary data item that has been defined
    /// with a PICTURE clause is determined by the number of symbols in character-string-1 that represent either
    /// boolean positions or character positions."
    /// <para>GR14 says which symbols represent none, and there are exactly three: <c>'P'</c> — "not counted in
    /// the size of the item, but each symbol 'P' is counted in the maximum number of digit positions";
    /// <c>'V'</c> — "not counted in the size of the item"; and <c>'S'</c> — "counted in the size of the item ONLY
    /// when the subject of the entry is described with a SIGN clause with the SEPARATE phrase" (that one
    /// character is added by the SIGN pass, not here). EVERY other symbol of every category — 'A' 'B' 'E' 'N' 'X'
    /// 'Z' '0' '1' '9' '/' ',' '.' '*', each character of 'CR'/'DB', each currency symbol, each EDITING
    /// character-1 — carries GR14's sentence "is counted in the size of the item".</para>
    /// <para>⛔ THE POINT OF THE EXTRACTION. This count was spelled FOUR ways across five arms: the national and
    /// boolean arms as <c>expanded.Length</c>, the float-edited arm as <c>expanded.Length</c> again, the
    /// numeric-edited arm as this exclusion, the pure-numeric arm as its '9' count, and the alphanumeric arm as
    /// a hard-coded WHITELIST of the symbols it expected (<c>X A 9</c> plus the insertion set). The whitelist
    /// is the dangerous spelling, because it answers a symbol it does not know about by DROPPING it: before the
    /// composition validator existed, <c>PIC XX,XX</c> bound LENGTH 4 and <c>PIC XXCR</c> bound
    /// 2 — an item SHORTER than its picture, which shifts every following member of a group image — where GR4
    /// gives 5 and 4. Stated as an exclusion the rule cannot do that: a symbol nobody anticipated is counted,
    /// because GR14 counts it. <see cref="PictureCategoryDriftTests"/> pins the property over the whole accepted
    /// set rather than over a list of cases.</para>
    /// </summary>
    /// <param name="expanded">The repeat-expanded character-string.</param>
    /// <param name="currencyExtra">GR14's currency widening: "the first occurrence of the currency symbol adds
    /// the number of characters in the currency string to the size of the item. Each subsequent occurrence of the
    /// currency symbol adds one" — i.e. the occurrences are already counted one apiece above, and this is the
    /// first one's string length minus that one. Zero for a one-character currency string and for every category
    /// whose symbols Table 10 will not let stand beside a currency symbol.</param>
    /// <param name="editingExtra">GR14's 'es' widening — <see cref="EditingPhraseAnalyzer.EditingPositions"/>.</param>
    internal static int CharacterPositions(string expanded, int currencyExtra = 0, int editingExtra = 0)
        => CharacterPositions(PictureSymbolRuns.Of(expanded), currencyExtra, editingExtra);

    /// <summary>The same count over the expansion's runs: the one implementation.</summary>
    internal static int CharacterPositions(PictureSymbolRuns runs, int currencyExtra = 0, int editingExtra = 0)
        => runs.Count(c => c is not ('P' or 'S' or 'V')) + currencyExtra + editingExtra;

    /// <summary>ISO §2023:13.18.40.3 SR4 — "The maximum number of characters allowed in character-string-1 is 63." The
    /// 2023 text's bound, in force from COBOL-2014; measured on character-string-1 AS WRITTEN; see
    /// <see cref="PictureAnalyzer.Analyze"/>'s prologue.</summary>
    internal const int MaxPictureStringLength = 63;

    /// <summary>The bound at COBOL-2002 — 50 characters. QUOTED: §2002:13.16.38.2 SR4 reads "The maximum
    /// number of characters allowed in character-string-1 is 50" and its Annex F.2 item 94 records the increase "from 30
    /// to 50" (docs/VERSION_CHANGE_REFERENCE.md row 7.46).</summary>
    internal const int MaxPictureStringLength2002 = 50;

    /// <summary>The bound at COBOL-85 — 30 characters (§1985:VI.5.9.3 SR4: "The maximum number of characters allowed in the
    /// character-string is 30."; the "from 30 to 50" of §2002:F.2 item 94).</summary>
    internal const int MaxPictureStringLength85 = 30;

    /// <summary>⭐ THE EDITION-KEYED CHARACTER-STRING BOUND, in one place beside <see cref="CobolWordRule.MaxLength"/> and
    /// <see cref="CobolLiteral.MaxPositions"/>: how many characters character-string-1 of <paramref name="dialectLevel"/> may
    /// hold. Two RELAXATIONS, 30 to 50 and 50 to 63, each with the edge its construct registry row carries
    /// (<see cref="ConstructRegistry.IsAvailable"/>: <see cref="Constructs.PictureString502002"/>,
    /// <see cref="Constructs.PictureString632014"/>), so the number of an edition and the matrix that samples it can never
    /// name different editions. A longer string is a LENGTH error at the older edition, so it draws COBOL2146, also under
    /// <c>--permissive</c> (the word-length ceiling's posture). Above 63 is refused at every edition.</summary>
    public static int MaxStringLength(int dialectLevel)
    {
        var edition = EditionInfo.Of(dialectLevel);
        return ConstructRegistry.IsAvailable(edition, Constructs.PictureString632014) ? MaxPictureStringLength
            : ConstructRegistry.IsAvailable(edition, Constructs.PictureString502002) ? MaxPictureStringLength2002
            : MaxPictureStringLength85;
    }

    /// <summary>The tail a COBOL2146 message shares: empty where the 2023 text's bound is in force; before it, where the
    /// 2023 text's 63 begins (<c> at COBOL-2002 (63 from COBOL-2014)</c>), so the diagnostic says why a string ISO/IEC
    /// 1989:2023 allows is refused.</summary>
    internal static string BoundProvenance(int dialectLevel) =>
        MaxStringLength(dialectLevel) == MaxPictureStringLength ? ""
            : $" at COBOL-{dialectLevel} ({MaxPictureStringLength} from COBOL-{ConstructRegistry.Find(Constructs.PictureString632014)!.IntroducedIn})";

    /// <summary>
    /// Expand <c>symbol(n)</c> repetition factors into a flat symbol run (uppercased), VALIDATING every factor
    /// against ISO §2023:13.18.40.3 SR6 — "An unsigned nonzero integer that is enclosed in parentheses indicates the
    /// number of consecutive occurrences of the symbol that immediately precedes the left parenthesis. The
    /// integer may be specified by a constant-name, in which case the length of the integer, not the length of
    /// the constant-name, is counted toward the maximum number of characters in character-string-1."
    /// <para>⛔ THIS IS THE ONE PLACE A REPETITION FACTOR IS READ, and it is why it validates rather than
    /// parses. Both spellings of the factor arrive here: the literal one, and the constant-name one that
    /// <c>DataBinder.IntegerOperands.ExpandPicConstants</c> rewrites to <c>(integer)</c> in the SOURCE string before
    /// calling <see cref="PictureAnalyzer.Analyze"/> — two arms that must share the factor's own syntax rule. Reading the factor
    /// with a bare <c>int.TryParse</c> (which accepts a LEADING SIGN and zero, and whose FAILURE on an
    /// overflowing factor would silently fall through to "these are ordinary picture characters", reporting SR2's
    /// invalid-symbol '(' instead of the rule that was broken) and feeding it straight to
    /// <c>StringBuilder.Append(char, int)</c> would let <c>PIC X(-3)</c> leave the binder as an unhandled
    /// <c>ArgumentOutOfRangeException</c> and <c>PIC X(2000000000)</c> as an <c>OutOfMemoryException</c> — a
    /// compiler crash with no diagnostic and no source location, by either arm.</para>
    /// <para>A '(' can never be anything BUT a repetition factor's left parenthesis: it is not a picture symbol
    /// (SR2), and §2023:12.3.7.3 SR27c excludes '(' and ')' from literal-8, so no CURRENCY SIGN clause can make one
    /// a currency symbol either. That is what lets an unclosed or unparsable factor be reported as the SR6
    /// violation it is instead of being handed on as ordinary text.</para>
    /// </summary>
    /// <returns><see langword="false"/> when a factor violates SR6 or the expansion would exceed
    /// <see cref="RecordLayout.MaxCharacterPositions"/>; the diagnostic has been reported and the caller recovers.</returns>
    internal static bool TryExpandRepeats(string picture, EditionContext edition, string where, Func<char, bool> isCurrencySymbol,
        bool decimalPointIsComma, out string expanded)
    {
        var sb = new System.Text.StringBuilder();
        string p = FoldPictureCase(picture, edition.DialectLevel);
        expanded = "";
        for (int i = 0; i < p.Length; i++)
        {
            char c = p[i];
            if (c is ' ') continue;
            if (i + 1 < p.Length && p[i + 1] == '(')
            {
                int close = p.IndexOf(')', i + 2);
                string factor = close > 0 ? p[(i + 2)..close] : p[(i + 2)..];
                if (!TryRepetitionFactor(factor, close > 0, out int n))
                {
                    edition.Error(DiagnosticCatalog.PictureRepetitionFactor, $"{where}: the repetition factor "
                        + $"'({factor}{(close > 0 ? ")" : "")}' after the symbol '{c}' in PICTURE {picture} is not "
                        + $"an unsigned nonzero integer ({edition.Edition.CiteRule("§1985:VI.5.9.4 GR7", "§2023:13.18.40.3 SR6",
                            y2002: "§2002:13.16.38.2 SR7",
                            y2014: "§2014:13.18.40.2 SR6")})");
                    return false;
                }
                if (!RepeatableSymbol(c, edition.DialectLevel, isCurrencySymbol, decimalPointIsComma))
                {
                    edition.Error(DiagnosticCatalog.PictureRepetitionSymbol85, $"{where}: the repetition factor '({factor})' "
                        + $"follows the symbol '{c}' in PICTURE {picture}; at COBOL-85 an unsigned nonzero integer enclosed in "
                        + "parentheses may follow only the symbols A , X 9 P Z * B / 0 + - or the currency symbol "
                        + "(§1985:VI.5.9.4 GR7)");
                    return false;
                }
                if ((long)sb.Length + n > RecordLayout.MaxCharacterPositions)
                {
                    ReportTooLarge(edition, where, picture, (long)sb.Length + n);
                    return false;
                }
                sb.Append(c, n);
                i = close;
                continue;
            }
            if (sb.Length + 1 > RecordLayout.MaxCharacterPositions) { ReportTooLarge(edition, where, picture, sb.Length + 1L); return false; }
            sb.Append(c);
        }
        expanded = sb.ToString();
        return true;
    }

    /// <summary>Whether a parenthesized repetition factor may follow the symbol <paramref name="symbol"/> (case already folded) at
    /// <paramref name="dialectLevel"/>. COBOL-2002 and later give the factor to "the symbol that immediately
    /// precedes the left parenthesis", whatever it is (§2002:13.16.38.2 SR7, §2023:13.18.40.3 SR6). COBOL-85 lists the symbols:
    /// "An unsigned nonzero integer which is enclosed in parentheses following the symbols 'A', ',', 'X', '9', 'P', 'Z', '*',
    /// 'B', '/', '0', '+', '-', or the currency symbol indicates the number of consecutive occurrences of the symbol"
    /// (§1985:VI.5.9.4 GR7), so S, V, the decimal point, CR and DB take none. The comma of that list is the comma's role, the
    /// insertion one: under DECIMAL-POINT IS COMMA "the functions of comma and period are exchanged in the character-string
    /// of the PICTURE clause" (§1985:VI.4.5.4 GR12), so it is the period there
    /// (<see cref="PictureComposition.GroupingSeparator"/>).
    /// <para>So the 1985 symbols the list leaves out are S, V, the decimal point and the letters of CR and DB (a factor follows
    /// the symbol's last letter, R or B; DB(n) repeats a B, whose string the precedence walk then refuses). A character that
    /// is no COBOL-85 PICTURE symbol at all (N, 1, E, a lowercase letter SR3 does not fold) is not this rule's: its own gate
    /// or the SR2 whitelist refuses it, by name (the national and boolean introduction gates, COBOL0900), and a currency
    /// symbol is in the list whatever letter it is (E and N may be the 1985 currency symbol).</para></summary>
    private static bool RepeatableSymbol(char symbol, int dialectLevel, Func<char, bool> isCurrencySymbol, bool decimalPointIsComma) =>
        EditionInfo.Of(dialectLevel).PictureFactorFollowsAnySymbol || isCurrencySymbol(symbol)
        || !(symbol is 'S' or 'V' or 'C' or 'R' or 'D' || symbol == PictureComposition.DecimalSeparator(decimalPointIsComma));

    /// <summary>The character-string with the case equivalence of <paramref name="dialectLevel"/> applied, the one fold every
    /// symbol is read through. From COBOL-2002 every letter of a character-string is its uppercase letter
    /// (§2023:8.1.3.2 GR3 for the symbols; a currency symbol is matched in the folded string). COBOL-85 folds only the
    /// letters of its symbols: "The lowercase letters corresponding to the uppercase letters representing the PICTURE
    /// symbols A, B, P, S, V, X, Z, CR, and DB are equivalent to their uppercase representations in a PICTURE
    /// character-string. All other lowercase letters are not equivalent to their corresponding uppercase representations."
    /// (§1985:VI.5.9.3 SR3) — so under CURRENCY SIGN IS "W" the letter w is no symbol, and the SR2 whitelist refuses it.
    /// SR3 is about the letters of the COBOL character set; every other character (a currency symbol such as é) folds by
    /// <see cref="CurrencySymbolEquivalence.Fold"/>, the one case equivalence of a currency symbol. The picture symbols are
    /// basic letters, which no character but their own small letters folds to, so <c>ſ</c> is never <c>S</c>.</summary>
    internal static string FoldPictureCase(string picture, int dialectLevel)
    {
        return string.Create(picture.Length, (picture, dialectLevel), static (span, state) =>
        {
            var (source, level) = state;
            for (int i = 0; i < source.Length; i++) span[i] = FoldPictureCase(source[i], level);
        });
    }

    /// <summary><see cref="FoldPictureCase(string, int)"/> of one character.</summary>
    internal static char FoldPictureCase(char c, int dialectLevel) =>
        EditionInfo.Of(dialectLevel).PictureFoldsEveryLetter || c is (< 'a' or > 'z') or 'a' or 'b' or 'p' or 's' or 'v' or 'x' or 'z' or 'c' or 'r' or 'd'
            ? CurrencySymbolEquivalence.Fold(c, dialectLevel) : c;

    /// <summary>SR6's integer, read ONCE: the digits of the factor with no sign, no space and no other
    /// character, denoting a value of at least one. <paramref name="closed"/> is false for a '(' the string
    /// never closes.</summary>
    private static bool TryRepetitionFactor(string factor, bool closed, out int n)
    {
        n = 0;
        if (!closed || factor.Length == 0) return false;
        long value = 0;
        foreach (char d in factor)
        {
            if (d is < '0' or > '9') return false;                // a sign, a space or any non-digit — not "an unsigned … integer"
            value = value * 10 + (d - '0');
            // SATURATE rather than overflow: SR4 bounds the factor to 60-odd digits, which still overruns
            // Int64. One past the cap is all the caller needs to report the limit, and it keeps an
            // arbitrarily long run of digits from wrapping back INSIDE the cap.
            if (value > RecordLayout.MaxCharacterPositions) value = RecordLayout.MaxCharacterPositions + 1L;
        }
        if (value == 0) return false;                             // "an unsigned NONZERO integer"
        n = (int)value;
        return true;
    }

    /// <summary>⛔ THE ONE "one instance of the picture symbol" PREDICATE — asked by §2023:13.18.2.3 SR1
    /// (ANY LENGTH: "shall be one instance of the picture symbol 'N', 'X', or '1'") and §2023:13.18.19.3 SR1 (DYNAMIC
    /// LENGTH: 'N' or 'X'); the symbol set is the caller's, the COUNT rule is here. A character-string is one
    /// instance when it is a single symbol of <paramref name="symbols"/>, bare or followed by a repetition factor
    /// whose value is 1 — SR6 of §2023:13.18.40.3: the parenthesized integer "indicates the number of consecutive
    /// occurrences of the symbol", so <c>X</c>, <c>X(1)</c>, <c>X(01)</c> and <c>N(001)</c> all denote one. The
    /// factor is read by <see cref="TryRepetitionFactor"/>, the ONE reader of a factor, so a constant-name factor
    /// (rewritten to its integer by <c>IntegerOperandConstants.ExpandPicConstants</c> before any caller asks) is covered too.
    /// The two clauses share one spelling of this test: separate ones (a closed list of strings for ANY
    /// LENGTH, a count-1 regex for DYNAMIC LENGTH) would refuse <c>PIC X(01) ANY LENGTH</c> while its DYNAMIC
    /// LENGTH twin compiled.</summary>
    /// <param name="picture">The PICTURE character-string (constant-name factors already expanded), or null.</param>
    /// <param name="symbols">The admissible symbols, upper case (e.g. <c>"NX1"</c>).</param>
    internal static bool IsSingleInstance(string? picture, string symbols)
    {
        string p = picture?.Trim().ToUpperInvariant() ?? "";
        if (p.Length == 0 || !symbols.Contains(p[0])) return false;
        if (p.Length == 1) return true;
        return p.Length >= 4 && p[1] == '(' && p[^1] == ')'
            && TryRepetitionFactor(p[2..^1], closed: true, out int n) && n == 1;
    }

    internal static void ReportTooLarge(EditionContext edition, string where, string picture, long positions)
        => edition.Error(DiagnosticCatalog.PictureItemTooLarge, $"{where}: PICTURE {picture} describes "
            + $"{(positions > RecordLayout.MaxCharacterPositions ? "more than " : "")}{Math.Min(positions, (long)RecordLayout.MaxCharacterPositions)} "
            + $"character positions — WiseOwl COBOL's maximum for one elementary item is {RecordLayout.MaxCharacterPositions} "
            + "(⚠ implementor-defined: "
            + edition.Edition.CiteRule("§1985:VI.5.9.3 SR4 bounds only the WRITTEN character-string",
                "§2023:13.18.40.3 SR4 bounds only the WRITTEN character-string and SR14 "
                + "only a numeric item's digit positions, and Annex A.1 carries no maximum-item-size item",
                y2002: "§2002:13.16.38.2 SR4 bounds only the WRITTEN character-string and SR14 "
                + "only a numeric item's digit positions, and Annex A.1 carries no maximum-item-size item",
                y2014: "§2014:13.18.40.2 SR4 bounds only the WRITTEN character-string and SR14 "
                + "only a numeric item's digit positions, and Annex A.1 carries no maximum-item-size item") + ")");
}
