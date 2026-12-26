// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The floating-point numeric-edited PICTURE (ISO §2023:13.18.40.4 GR13 b), one of the forms <see cref="PictureAnalyzer"/>
/// recognizes.</summary>
internal static class FloatEditedPicture
{
    /// <summary>The floating-point numeric-edited PICTURE (ISO §2023:13.18.40.4 GR13 b; data-model design D21):
    /// <c>significand E exponent</c>. Validated per string (§2023:13.18.40.6 — Table 10 applies to the two strings
    /// separately): the exponent is exactly <c>+9</c>…<c>+9999</c>; the significand an optional leading fixed
    /// sign (SR23 + NOTE 3 sanction the significand's <c>−</c> beside the exponent's <c>+</c>) and then only the
    /// symbols Table 10 row E admits before E — <c>9 B 0 /</c>, the grouping separator and the decimal point (<c>, .</c>, or
/// <c>. ,</c> under DECIMAL-POINT IS COMMA, SR13) (no floating insertion, no zero suppression with
    /// replacement, no S/V/P/CR/DB/currency; an IS-form EDITING character-1 is simple insertion and admitted, a FOR-form
    /// one is barred by SR12's FOR-phrase rules) — with one point at most (SR12 b)
    /// and 1..36 digit positions (SR15 — SR14's 31 does not apply; at COBOL-2002 significand plus exponent digits total 1..31 and the exponent has at most three, §2002:13.16.38.2 SR6 and §2002:13.16.38.3 GR12, <c>DialectBehavior.FloatEditedPictureWideBounds</c>). Every symbol of both parts is a character position
    /// (GR14: E, the point, the insertion symbols and the signs are all counted). Returns a numeric-edited PicInfo
    /// with <see cref="PicInfo.IsFloatEdited"/>; Scale and DigitPositions are 0 (a floating-point item's scale is a
    /// runtime property of its value); the recovery shape on a violation (the compile has failed).</summary>
    internal static PicInfo AnalyzeFloatEdited(string picture, string expanded, Usage usage, bool explicitUsage,
        EditionContext edition, string where, IReadOnlyList<CobolEdit.EditRule>? editRules, HashSet<char> char1Extended,
        int editingExtra, bool decimalPointIsComma)
    {
        // SR13: under DECIMAL-POINT IS COMMA the COMMA is "the symbol period" of SR12 b (the point, once) and the
        // period is the grouping insertion symbol; the runtime renderer already swaps them
        // (CobolEdit.FloatMask.Parse commaMode), so this is the compile-time half of the same rule.
        // ⛔ THE GATE FIRST AND ALONE (kb/Work PB7430). Below COBOL-2002 the floating-point form is no PICTURE of the
        // edition — §1985:VI.5.9.3 SR2's symbols have no E — so none of its rules is asked: the description is refused
        // by its introduction gate (COBOL0900, pic-external-float-2002), which reads the gate this profile names.
        if (edition.GateRefuses(Constructs.PicExternalFloat2002))
            return PicInfo.RefusedByGate(expanded.Length, Constructs.PicExternalFloat2002);
        char point = PictureComposition.DecimalSeparator(decimalPointIsComma);
        char grouping = PictureComposition.GroupingSeparator(decimalPointIsComma);
        void Bad(string why) => edition.Error(DiagnosticCatalog.PictureFloatEdited,
            $"invalid floating-point numeric-edited PICTURE {picture} — {where}: {why}");
        int eCount = expanded.Count(c => c == 'E');
        if (eCount > 1) { Bad("the symbol E may appear only once (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.2 SR10", "§2023:13.18.40.3 SR12 b", y2014: "§2014:13.18.40.2 SR9") + ")"); return PicInfo.Recovery(expanded.Length); }
        // ⛔ §2023:13.18.40.3 SR12 bars only the FOR form here: "Extended editing sign control symbols shall not be
        // specified for a floating-point edited item" is a rule of SR12's FOR-phrase list (printed as that list's
        // SECOND 'a)', after 'c)' — the standard's own lettering, p.442). An IS-form character-1 is
        // a SIMPLE INSERTION symbol (§2023:13.18.40.5 GR3), and Table 7 gives this category "Simple insertion, special
        // insertion, and fixed insertion for the significand part" — so it is admitted in the significand below.
        if (char1Extended.Count > 0)
        {
            Bad($"EDITING {char1Extended.First()} FOR … makes character-1 an extended editing sign control symbol, and "
                + "extended editing sign control symbols shall not be specified for a floating-point edited item (ISO "
                + "§2023:13.18.40.3 SR12, the FOR-phrase rules; an IS-form EDITING phrase is permitted)");
            return PicInfo.Recovery(expanded.Length);
        }
        bool IsChar1(char c) => editRules is not null && editRules.Any(r => r.SimpleInsertion && char.ToUpperInvariant(r.Char1) == c);
        int e = expanded.IndexOf('E');
        string sig = expanded[..e], exp = expanded[(e + 1)..];
        // the exponent: '+' then 1..4 '9's (1..3 at COBOL-2002), nothing else (§2023:13.18.40.4 GR13b; §2002:13.16.38.3 GR12)
        if (exp.Any(IsChar1))
        {
            Bad("a PICTURE EDITING character-1 may not appear in the exponent — Table 7 gives the exponent part no "
                + "editing (ISO §2023:13.18.40.5 Table 7: \"None for the exponent part\")");
            return PicInfo.Recovery(expanded.Length);
        }
        // ⛔ The bounds are one register row: four exponent digits and 36 significand digits from COBOL-2014, three and 31 at 2002
        // (below 2002 the gate refused the form above).
        bool wideBounds = DialectBehaviors.IsActive(DialectBehavior.FloatEditedPictureWideBounds, edition.DialectLevel);
        int maxExponent = wideBounds ? 4 : 3;
        if (exp.Length < 2 || exp[0] != '+' || exp[1..].Any(c => c != '9') || exp.Length - 1 > maxExponent)
        {
            Bad($"the exponent shall be '+' and 1 to {maxExponent} nines (+9, +99, +999 or +9(n)) ("
                + edition.Edition.CiteRuleFrom2002("§2002:13.16.38.3 GR12", "§2023:13.18.40.4 GR13 b", y2014: "§2014:13.18.40.3 GR12") + ")");
            return PicInfo.Recovery(expanded.Length);
        }
        // the significand: an optional leading fixed sign, then Table 10 row E's symbols only
        int start = sig.Length > 0 && sig[0] is '+' or '-' ? 1 : 0;
        bool signed = start == 1;
        int digits = 0, points = 0;
        for (int i = start; i < sig.Length; i++)
        {
            char c = sig[i];
            switch (c)
            {
                case '9': digits++; break;
                case var p when p == point: points++; break;
                case 'B': case '0': case '/': break;
                case var g when g == grouping: break;   // simple insertion (rule 3): the comma, or the period under DECIMAL-POINT IS COMMA
                case var c1 when IsChar1(c1): break;   // an IS-form character-1: simple insertion (§2023:13.18.40.5 GR3)
                case '+': case '-':
                    Bad($"the symbol '{c}' at symbol position {i + 1} is not the leftmost symbol of the significand — the significand admits one leading + or − (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 11 row E; SR21", "§2023:13.18.40.6 Table 10 row E; SR25", y2014: "§2014:13.18.40.5 Table 11 row E; SR22") + " applies per string)");
                    return PicInfo.Recovery(expanded.Length);
                case 'Z': case '*':
                    Bad($"the symbol '{c}' — zero suppression with replacement shall not be specified for the significand (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.3 GR12 b", "§2023:13.18.40.4 GR13 b", y2014: "§2014:13.18.40.3 GR12 b") + $")");
                    return PicInfo.Recovery(expanded.Length);
                case 'V': case 'P': case 'S':
                    Bad($"the symbol '{c}' may not appear in the significand — its point is the real '{point}' (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 11 row E; SR13/SR14/SR16", "§2023:13.18.40.6 Table 10 row E; SR17/SR18/SR20", y2014: "§2014:13.18.40.5 Table 11 row E; SR14/SR15/SR17") + $")");
                    return PicInfo.Recovery(expanded.Length);
                case 'C': case 'D':
                    Bad("CR / DB may not appear in the significand of a floating-point edited item (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 11 row E; SR19", "§2023:13.18.40.6 Table 10 row E; SR23", y2014: "§2014:13.18.40.5 Table 11 row E; SR20") + ")");
                    return PicInfo.Recovery(expanded.Length);
                default:
                    Bad($"the symbol '{c}' may not appear in the significand — a currency symbol or floating insertion is not permitted (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.3 GR12 b", "§2023:13.18.40.4 GR13 b", y2014: "§2014:13.18.40.3 GR12 b") + $"; " + edition.Edition.CiteFrom2002("§2002:13.16.38.5 Table 11", "§2023:13.18.40.6 Table 10", y2014: "§2014:13.18.40.5 Table 11") + $" row E)");
                    return PicInfo.Recovery(expanded.Length);
            }
        }
        if (points > 1)
        {
            Bad($"the decimal point '{point}' may appear only once (ISO " + edition.Edition.CiteFrom2002("§2002:13.16.38.2 SR10", "§2023:13.18.40.3 SR12 b", y2014: "§2014:13.18.40.2 SR9") + $""
                + (decimalPointIsComma ? "; SR13 — the rules for the symbol period apply to the symbol comma)" : ")"));
            return PicInfo.Recovery(expanded.Length);
        }
        // §2002:13.16.38.2 SR6 counts "the number of digit positions described by character-string-1", and a floating-point
        // edited character-string-1 is both parts (§2002:13.16.38.3 GR12b; the exponent's 9s are digit positions, §2002:13.16.38.4 GR8),
        // so at COBOL-2002 significand + exponent digits shall total 1..31. COBOL-2014 split the rule: its SR12 bounds the significand alone.
        int exponentDigits = exp.Length - 1;
        int maxSignificand = wideBounds ? 36 : 31;
        int countedDigits = wideBounds ? digits : digits + exponentDigits;
        if (digits < 1 || countedDigits > maxSignificand)
        {
            // 2002 counts both parts, so the message names the sum of its parts; from 2014 only the significand counts.
            string counted = edition.Edition.Cite(
                $"the PICTURE counts {countedDigits} digit position(s) (significand {digits} + exponent {exponentDigits})",
                $"the PICTURE's significand has {digits} digit position(s)",
                y2002: $"the PICTURE counts {countedDigits} digit position(s) (significand {digits} + exponent {exponentDigits})",
                y2014: $"the PICTURE's significand has {digits} digit position(s)");
            Bad($"{counted} — the limit is 1 to {maxSignificand} ("
                + edition.Edition.CiteRuleFrom2002("§2002:13.16.38.2 SR6", "§2023:13.18.40.3 SR15", y2014: "§2014:13.18.40.2 SR12") + ")");
            return PicInfo.Recovery(expanded.Length);
        }
        // ⛔ THE §2023:13.18.60.3 USAGE × PICTURE SCREEN, asked through the ONE function. Carrying an SR12 half of
        // its own here — a hand-written staging of the national form — and NOTHING else would let
        // a floating-point edited picture under USAGE BINARY/COMP/PACKED slip past SR3 entirely.
        if (UsagePictureScreen.ScreenUsageAgainstPicture(PicCategory.NumericEdited, usage, explicitUsage, picture, edition, where) is not { } floatEditedUsage)
            return PicInfo.Recovery(expanded.Length);
        usage = floatEditedUsage;
        // GR4 through the ONE count. The loop above has already refused 'S', 'V' and 'P' in the
        // significand and the exponent is '+' and '9's, so nothing is excluded here — asking the one function is
        // what keeps that agreement from becoming a fourth reading of GR4 that nobody re-derives.
        // GR14 'es': an IS-form character-1 counts literal-1's size at every occurrence (EditingPositions).
        return new PicInfo(PicCategory.NumericEdited, usage, Length: PictureCharacterString.CharacterPositions(expanded, editingExtra: editingExtra),
            Digits: digits, Scale: 0, Signed: signed)
        { EditMask = expanded, EditingRules = editRules, DigitPositions = 0, IsFloatEdited = true };
    }
}
