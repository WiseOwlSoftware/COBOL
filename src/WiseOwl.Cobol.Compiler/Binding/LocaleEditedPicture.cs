// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The PICTURE clause's format 2, the LOCALE phrase (ISO §2023:13.18.40.2), one of the forms <see cref="PictureAnalyzer"/>
/// recognizes.</summary>
internal static class LocaleEditedPicture
{
    /// <summary>The format-2 (LOCALE) PICTURE analysis (ISO §2023:13.18.40.3 SR33–SR36 + §2023:13.18.40.6 Table 11).
    /// The symbol alphabet is EXACTLY <c>{ '+', cs, 'Z', '9', '.' }</c> (§2023:13.18.40.4 GR18
    /// defines meanings for exactly those five) and Table 11's non-adjacent precedence closes to the shape
    /// <c>[+] [cs] Z{a} 9{b} [ '.' Z{c} 9{d} ]</c> with fraction Z's only when no 9 precedes (row Z's 9 column is
    /// BLANK: no '9' may precede ANY 'Z', so all Z's form one leading run over the digit sequence). ⛔ DECIMAL-POINT
    /// IS COMMA IS INERT HERE — §2023:12.3.7.4 GR14: "The DECIMAL-POINT IS COMMA clause has no effect on the editing or
    /// de-editing of a data item described with the locale format of the PICTURE clause" (its NOTE 3: the character
    /// written for the decimal separator "is always the period"); SR13's swap is printed under FORMAT 1. ',' is not
    /// a format-2 symbol under any setting. ⛔ NO compile-time relation between integer-1 and the digit count is
    /// checked — the hypothetical item's width is a RUNTIME quantity (the currency string's length is the locale's,
    /// §2023:13.18.40.5 GR9) and §2023:13.18.40.5 GR14 reconciles the two at each edit. Violations are COBOL1673 with the
    /// sub-rule named; the item recovers at the SIZE length (the compile has failed). The returned PicInfo: category
    /// numeric-edited (GR16), Length = integer-1 (GR17 — never the mask width), Digits/Scale/DigitPositions from
    /// character-string-1, EditMask NULL, <see cref="PicInfo.LocaleEdit"/> carrying the canonical picture.</summary>
    internal static PicInfo AnalyzeLocaleEdited(string picture, string expanded, char cs, Usage usage,
        bool explicitUsage, EditionContext edition, string where, bool blankWhenZero, LocaleEditSpec locale2,
        bool hasEditingPhrase)
    {
        PicInfo Bad(string why)
        {
            edition.Error(DiagnosticCatalog.PictureLocaleFormat2Violation,
                $"invalid format 2 (LOCALE) PICTURE {picture} — {where}: {why}");
            return PicInfo.Recovery(Math.Max(1, locale2.Size));
        }
        if (hasEditingPhrase)
            return Bad("an EDITING phrase is specified beside the LOCALE phrase; format 2 has no EDITING phrase "
                + "(ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.1", "§2023:13.18.40.2", y2014: "§2014:13.18.40.1") + " — the EDITING phrase belongs to format 1)");
        // The SAME implementor maximum the format-1 expansion obeys, asked at the ONE place the limit lives
        // §2023:13.18.40.4 GR17 — "The number of character positions in the item is
        // specified by integer-1" — so format 2's SIZE is a character-position count exactly like format 1's
        // expansion, and `SIZE IS 2000000000` would otherwise bind an item whose emitted initializer allocates two
        // billion characters at run time.
        if (locale2.Size > RecordLayout.MaxCharacterPositions)
        {
            PictureCharacterString.ReportTooLarge(edition, where, picture, locale2.Size);
            return PicInfo.Recovery(1);
        }
        // Canonicalize the program's currency symbol to '$' (the ONE symbol kind the picture may use — the set
        // membership was classified by the caller) and uppercase is already folded by ExpandRepeats.
        string canonical = string.Concat(expanded.Select(c => c == cs ? '$' : c));
        int plus = 0, dots = 0, csCount = 0, digitsLeft = 0, digitsRight = 0, zRun = 0;
        bool zOpen = true, sawDot = false;
        for (int i = 0; i < canonical.Length; i++)
        {
            char c = canonical[i];
            switch (c)
            {
                case '+':
                    plus++;
                    if (i != 0) return Bad("the symbol '+' shall be the first symbol (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 12", "§2023:13.18.40.6 Table 11", y2014: "§2014:13.18.40.5 Table 12") + " — no symbol may precede it)");
                    break;
                case '$':
                    csCount++;
                    if (i > (canonical[0] == '+' ? 1 : 0))
                        return Bad("the currency symbol may follow only a leading '+' (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 12", "§2023:13.18.40.6 Table 11", y2014: "§2014:13.18.40.5 Table 12") + ")");
                    break;
                case '.':
                    dots++;
                    sawDot = true;
                    break;
                case 'Z':
                    if (!zOpen) return Bad("a 'Z' follows a '9' — no '9' may precede any 'Z', so every 'Z' precedes every '9' (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 12", "§2023:13.18.40.6 Table 11", y2014: "§2014:13.18.40.5 Table 12") + ", row Z)");
                    zRun++;
                    if (sawDot) digitsRight++; else digitsLeft++;
                    break;
                case '9':
                    zOpen = false;
                    if (sawDot) digitsRight++; else digitsLeft++;
                    break;
                default:
                    return Bad($"the symbol '{c}' is not a format-2 picture symbol — character-string-1 may contain "
                        + "only '+', the currency symbol, 'Z', '9' and '.' (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.3 GR17", "§2023:13.18.40.4 GR18", y2014: "§2014:13.18.40.3 GR17") + " defines exactly those; "
                        + "" + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 12", "§2023:13.18.40.6 Table 11", y2014: "§2014:13.18.40.5 Table 12") + ")");
            }
            // §2023:13.18.40.3 SR36 (cs and '+' only left of the decimal point position) is subsumed by the Table 11
            // position checks above — a cs or '+' past position 0/1 is rejected there, dot or no dot.
        }
        if (plus > 1 || dots > 1 || csCount > 1)
            return Bad("each of the symbols '+', '.', the currency symbol may appear only once in character-string-1 (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.2 SR29", "§2023:13.18.40.3 SR34", y2014: "§2014:13.18.40.2 SR31") + ")");
        int digits = digitsLeft + digitsRight;
        if (digits == 0)
            return Bad("character-string-1 shall contain at least one of the symbols 'Z' or '9' (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.2 SR28", "§2023:13.18.40.3 SR33", y2014: "§2014:13.18.40.2 SR30") + ")");
        if (digits > 31)
            return Bad($"character-string-1 describes {digits} digit positions — the number shall range from 1 through 31 (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.2 SR6", "§2023:13.18.40.3 SR35", y2014: "§2014:13.18.40.2 SR32") + $")");
        // ⛔ THE §2023:13.18.60.3 USAGE × PICTURE SCREEN, asked through the ONE function — §2023:13.18.40.4
        // GR1 admits USAGE NATIONAL for format 2 (each position a national character position) and SR12 admits a
        // numeric-edited picture, so there is ONE national posture, never a locale-specific fork. A hand-written
        // SR12 staging alone here would leave SR3 unasked of a format-2 picture.
        if (UsagePictureScreen.ScreenUsageAgainstPicture(PicCategory.NumericEdited, usage, explicitUsage, picture, edition, where) is not { } localeUsage)
            return PicInfo.Recovery(locale2.Size);
        return new PicInfo(PicCategory.NumericEdited, localeUsage, Length: locale2.Size, Digits: digits,
            Scale: digitsRight, Signed: plus > 0)
        { DigitPositions = digits, LocaleEdit = locale2 with { Picture = canonical } };
    }
}
