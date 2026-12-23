// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The compile-time image of a VALUE clause's numeric operand on a numeric-edited item (ISO §2023:13.18.63.3 SR6): one rule,
/// asked by the binder (SR26 and SR27 compare the values) and by every back end (the item's initial content and a condition-name's
/// value), composed by the runtime's own editor so the baked image is what a MOVE of the literal would store.</summary>
internal static class ValueClauseImage
{
    /// <summary>The compile-time EDITED IMAGE of a numeric-edited item's numeric VALUE — a numeric literal converted
    /// "according to the rules for the MOVE statement" (ISO §2023:13.18.63.3 SR6; formats 1, 2 and 4, so the item VALUE
    /// and a level-88 condition-name value alike), or the figurative ZERO / ZEROES (with or without ALL) at
    /// >= 2023, where SR6 treats it identically to the literal zero (VCR 35 — Annex E.2 item 28: pre-2023 it was
    /// a left-justified zero-fill, which the caller keeps). Null when <paramref name="raw"/> is anything else (an
    /// alphanumeric literal is SR7's edited form as written; SPACE / HIGH-VALUE … are the figurative fill). The
    /// dispatch on the item's FORM lives HERE and nowhere else (D21): a floating-point numeric-edited item
    /// composes through <c>CobolEdit.FormatFloatStore</c> (the floating-point literal, or a zero form), a
    /// fixed-point one through <c>CobolEdit.Format</c> — the SAME runtime the MOVE uses, so the baked
    /// image is what MOVE literal TO item would store (BLANK WHEN ZERO included, NOTE 2).</summary>
    /// <param name="dialectLevel">The compilation's edition (<c>EditionContext.DialectLevel</c>).</param>
    /// <param name="decimalPointIsComma">ISO §2023:12.3.7.4 GR14a's DECIMAL-POINT IS COMMA.</param>
    /// <remarks>⛔ THE PARAMETERS ARE THE TWO FACTS THE RULE NEEDS, NOT AN <c>EmitContext</c>, and that is
    /// deliberate. §2023:13.18.63.3 SR6 is not only a code-generation rule: SR26 and SR27 compare
    /// "<i>the value of</i>" two VALUE-clause operands, and on a numeric-edited subject that value IS this
    /// edited image — so <c>DataBinder</c> has to ask the same question during BINDING, where no
    /// <c>EmitContext</c> exists. An emit-context parameter would have forced a second copy of SR6 into the
    /// binder, which is the defect this method was extracted to end.</remarks>
    internal static string? EditedImageOfNumericValue(int dialectLevel, DataItem item, PicInfo pic, string raw)
    {
        bool decimalPointIsComma = pic.DecimalPointIsComma;   // the DESCRIBING unit's mode (§2023:12.3.7.4 GR14b
        // A format-2 (LOCALE) item has NO compile-time image (the locale is runtime data) — the callers carry
        // their own runtime arm (<c>CobolLocaleEdit</c>, composed at run time); returning null here keeps the EditMask derefs
        // below unreachable for it.
        if (pic.LocaleEdit is not null) return null;
        if (raw.StartsWith('"') || raw.StartsWith('\'')) return null;
        bool zeroFigurative = FigurativeConstants.Classify(raw).Kind == 'Z';
        if (zeroFigurative && !DialectBehaviors.IsActive(DialectBehavior.NumericEditedValueZeroIsEdited, dialectLevel)) return null;
        if (pic.IsFloatEdited)
        {
            // ONE parse of the literal: its significand and power of ten are the operands.
            Int128 sig = Int128.Zero;
            int exp10 = 0;
            if (!zeroFigurative && !TryParseFloatLiteral(raw, out sig, out exp10)) return null;
            return CobolEdit.FormatFloatStore(new CobolDec(sig, exp10), pic.EditMask!, CobolRounding.Truncation, item.BlankWhenZero,
                decimalPointIsComma, pic.EditingRules?.ToArray());
        }
        if (zeroFigurative)
            return CobolEdit.Format(Int128.Zero, pic.Scale, pic.EditMask!, item.BlankWhenZero, '$', decimalPointIsComma,
                pic.EditingRules?.ToArray(), pic.CurrencyString);
        return TryParseNumeric(raw, out var uv, out int sc)
            ? CobolEdit.Format(uv, sc, pic.EditMask!, item.BlankWhenZero, '$', decimalPointIsComma,
                pic.EditingRules?.ToArray(), pic.CurrencyString)
            : null;
    }

    /// <summary>The image SPACES leaves when moved to an alphanumeric-edited or national-edited item (<see cref="PicInfo.IsCharacterEdited"/>):
    /// a space at each data position and the picture's insertion characters at the others (ISO §2023:13.18.40.5 GR3, simple insertion
    /// editing), by the runtime's own editor, so it is the content an INITIALIZE to the default gives the item (§2023:14.9.20.4 GR6c).</summary>
    internal static string EditedImageOfSpaces(PicInfo pic) =>
        CobolEdit.FormatSimpleInsertion("", pic.EditMask!, pic.EditingRules?.ToArray());

    /// <summary>Parse a numeric literal — the FLOATING-POINT form too (ISO §2023:8.3.3.3.3: two fixed-point literals joined by
    /// E, e.g. <c>-1.5E+3</c>) — to a significand and a power of ten; a fixed-point literal is its unscaled
    /// value at −scale, the figurative ZERO / a zero literal 0E0.</summary>
    private static bool TryParseFloatLiteral(string raw, out Int128 sig, out int exp10)
    {
        sig = 0; exp10 = 0;
        string t = raw.Trim().ToUpperInvariant();
        // ⛔ THE §2023:8.3.3.6.2 VOCABULARY IS ASKED, NEVER RESPELLED (a private copy
        // of the Format-1 word list inside the recipe that owns the clause would drift). The WORD map is asked rather
        // than Classify because §2023:8.3.3.6.3 SR1a restricts this context to "ZERO (ZEROS, ZEROES) without the ALL
        // phrase", which is exactly the strip Classify performs and this site must not.
        if (FigurativeConstants.KindOf(t) is 'Z') return true;
        return WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact(t, out sig, out exp10);   // the ONE exact parser
    }

    /// <summary>Parse a canonical (dot-decimal) numeric VALUE text to its unscaled value + scale, for
    /// compile-time editing. False for any non-numeric shape (the caller falls back to verbatim store).</summary>
    internal static bool TryParseNumeric(string text, out Int128 unscaled, out int scale)
    {
        unscaled = 0;
        scale = 0;
        string t = text.Trim();
        bool neg = t.StartsWith('-');
        if (neg || t.StartsWith('+')) t = t[1..];
        int dot = t.IndexOf('.');
        string digits = dot < 0 ? t : t.Remove(dot, 1);
        if (digits.Length == 0 || !digits.All(char.IsAsciiDigit)) return false;
        scale = dot < 0 ? 0 : t.Length - dot - 1;
        foreach (char c in digits) unscaled = unscaled * 10 + (c - '0');
        if (neg) unscaled = -unscaled;
        return true;
    }
}
