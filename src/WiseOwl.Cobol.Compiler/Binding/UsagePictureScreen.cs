// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>Which PICTURE character-strings a USAGE clause admits (ISO §2023:13.18.60.3).</summary>
internal static class UsagePictureScreen
{
    /// <summary>
    /// ⛔ THE §2023:13.18.60.3 USAGE × PICTURE SCREEN — SR3, SR5, SR12 and SR20 — asked ONCE, of an elementary item's
    /// EFFECTIVE usage, for BOTH ways the standard lets an item acquire one:
    /// <list type="number">
    ///   <item>the item's OWN USAGE clause — <see cref="PictureAnalyzer.Analyze"/>, at entry bind; and</item>
    ///   <item>§2023:13.18.60.4 GR1 GROUP INHERITANCE — "If the USAGE clause is specified or implied at a group level,
    ///     it applies only to each elementary item in the group" — <c>UsageInheritancePass</c>, once
    ///     the forest is complete.</item>
    /// </list>
    /// <para>The four rules are written against the item, not against the clause's PLACEMENT: SR3 governs "an
    /// elementary data item whose declaration contains, OR an elementary data item SUBORDINATE TO A GROUP ITEM
    /// whose declaration contains, a USAGE clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL"; SR5 and
    /// SR12 govern "an elementary data item WITH usage bit / national"; SR20 governs "a USAGE clause ASSOCIATED
    /// WITH an elementary data item". GR1 is what associates a group's clause with the item, so every one of
    /// them reaches the inherited spelling, and this screen is reachable from the inherited-clause path as well as the written one.</para>
    ///
    /// <para><paramref name="category"/> is what the PICTURE CHARACTER-STRING DESCRIBES (§2023:13.18.40.6 Table 10 /
    /// §2023:8.5.2 Table 2), which is what all four rules key on — not the item's final category, which a BLANK WHEN
    /// ZERO clause can move (§2023:13.18.8.4 GR2) without changing the string.</para>
    ///
    /// <para>Returns the usage the item BINDS with, or <see langword="null"/> where a violation has been reported. A
    /// refused USAGE × PICTURE pair leaves the item with no category the program declared (the two clauses disagree,
    /// and nothing says which the programmer meant), so every caller binds it as <see cref="PicInfo.Recovery"/>, which no
    /// later rule reads as a description: one mistake, one diagnostic. Binding it as the picture's category with usage
    /// display, as this screen once did, made <c>PIC X(4) USAGE COMP VALUE 5</c> draw COBOL0881 and then COBOL1657
    /// "the item is alphanumeric", and every MOVE or arithmetic statement on it another error (kb/Work PB7360).</para>
    /// </summary>
    internal static Usage? ScreenUsageAgainstPicture(PicCategory category, Usage usage, bool explicitUsage,
        string picture, EditionContext edition, string where, LiteralClass? currencyClass = null)
    {
        // ── §2023:12.3.7.3 SR28 ── "If literal-7 is of class alphanumeric, the associated currency symbol may be used
        // only to define a numeric-edited item with usage display. If literal-7 is of class national, the associated
        // currency symbol may be used only to define a numeric-edited item with usage national." The two classes pair
        // with the two usages crosswise-forbidden, so one comparison asks both sentences.
        // currencyClass is the class of the literal-7 behind the symbol the PICTURE uses, null when it uses none.
        // Asked HERE — the one USAGE × PICTURE screen — so the written clause and a usage acquired from the group
        // (§2023:13.18.60.4 GR1) are screened by the same call; a usage other than display/national is SR3's.
        if (currencyClass is { } literal7Class && category is PicCategory.NumericEdited
            && UsageFamilies.IsDisplayOrNational(usage)
            && (literal7Class is LiteralClass.National) != (usage is Usage.National))
            edition.Error(DiagnosticCatalog.CurrencySymbolClassUsage, $"{where}: the currency symbol of PICTURE {picture} "
                + $"is defined by a{(literal7Class is LiteralClass.National ? " national" : "n alphanumeric")} literal-7 "
                + "of a CURRENCY SIGN clause (written, or implied for '$' from COBOL-2014), so it may be used only to "
                + $"define a numeric-edited item with usage {(literal7Class is LiteralClass.National ? "national" : "display")}"
                + $", not one with USAGE {UsageFamilies.UsageWord(usage)} ("
                + edition.Edition.CiteRuleFrom2002("§2002:12.2.6.2 SR24", "§2023:12.3.7.3 SR28", y2014: "§2014:12.3.6.2 SR28") + ")");

        // ⛔ THE EDITION GATE BEFORE THE USAGE SCREEN. Below the edition that introduced national or boolean data, the
        // symbol 'N' or '1' and the words NATIONAL and BIT are not that edition's language at all: COBOL-85's PICTURE symbols
        // (§1985:VI.5.9.3 SR2, the categories of §1985:VI.5.9.4) and its USAGE clause (§1985:VI.5.14.2) have none of them, so
        // the one fault is the introduction gate's COBOL0900, which the version pass reports from the item's category or
        // written usage (DataDescriptionGates.Of) whenever the registry gives that gate an error here. Asking
        // SR5, SR12 or SR20 of such an item as well would refuse a rule of an edition the program does not target (kb/Work
        // PB7360).
        // Each gated arm returns what keeps the gate's key in place: the national or boolean category, or (for a refused
        // pair) the recovery profile beside the written NATIONAL or BIT usage the gate reads.
        bool nationalGated = edition.GateRefuses(Constructs.NationalData2002);
        bool booleanGated = edition.GateRefuses(Constructs.BooleanData2002);

        // ── §2023:13.18.60.3 SR20 ── "Only the NATIONAL phrase may be specified in a USAGE clause associated with an
        // elementary data item whose explicit or implicit picture character-string contains the symbol 'N'."
        // With no clause associated at all, SR13a supplies NATIONAL — so the rule bites only on a written one.
        if (category is PicCategory.National)
        {
            if (explicitUsage && usage is not Usage.National && !nationalGated)
            {
                edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: a national PICTURE (symbol N) admits only USAGE "
                    + $"NATIONAL, not {UsageFamilies.UsageWord(usage)} ({edition.Edition.CiteRule("§2023:13.18.60.3 SR20", "§2023:13.18.60.3 SR20", y2002: "§2002:13.16.58.2 SR19", y2014: "§2014:13.18.60.2 SR20")}; SR13a implies NATIONAL "
                    + "when no USAGE clause is specified)");
                return null;
            }
            return Usage.National;
        }

        // ── A BOOLEAN picture ── SR5 admits usage bit, SR13b implies display, SR12 admits national.
        if (category is PicCategory.Boolean)
            switch (usage)
            {
                case Usage.Display or Usage.Bit or Usage.National:
                    // display-form (SR13b), bit-form (SR5) and NATIONAL-form (SR12) — one D-B1 '0'/'1'
                    // character per boolean position in every one of them. What usage NATIONAL changes is the
                    // STORAGE representation, not the carrier: §2023:13.18.60.4 GR8 puts the item in "a national
                    // coded character set", so each of those characters occupies a national character position
                    // (two bytes under D-N1) — applied once, by the one national byte transform, at every byte
                    // boundary (D-N7).
                    return usage;
                default:
                    if (booleanGated) return Usage.Display;
                    edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: a boolean PICTURE (symbol 1) admits only USAGE "
                        + $"DISPLAY, BIT, or NATIONAL, not {UsageFamilies.UsageWord(usage)} "
                        + $"({edition.Edition.CiteRule("§2023:13.18.60.3 SR5", "§2023:13.18.60.3 SR5", y2002: "§2002:13.16.58.2 SR4", y2014: "§2014:13.18.60.2 SR5")}/SR12/SR13b)");
                    return null;
            }

        // ── §2023:13.18.60.3 SR5 ── "An elementary data item with usage bit shall be specified only with a picture
        // character-string that describes a boolean data item" — and this one describes none.
        if (usage is Usage.Bit)
        {
            if (booleanGated) return null;
            edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: USAGE BIT requires a boolean PICTURE (symbol 1 only) — "
                + $"PICTURE {picture} is not boolean ({edition.Edition.CiteRule("§2023:13.18.60.3 SR5", "§2023:13.18.60.3 SR5", y2002: "§2002:13.16.58.2 SR4", y2014: "§2014:13.18.60.2 SR5")})");
            return null;
        }

        // ── §2023:13.18.60.3 SR12 ── usage national "shall be described with a picture character-string that
        // describes a boolean, national, national-edited, numeric, or numeric-edited data item". FIVE shapes,
        // and all five are LIVE: the two category-national forms returned above, the boolean
        // form in the switch above, and the NUMERIC / NUMERIC-EDITED forms here. The ONLY picture SR12 refuses
        // is an alphabetic/alphanumeric one, which §2023:13.18.40.3 SR30 refuses from the other side as well.
        if (usage is Usage.National)
        {
            if (category is PicCategory.Alphanumeric)
            {
                if (nationalGated) return null;
                edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: USAGE NATIONAL may not be specified with an "
                    + $"alphabetic or alphanumeric PICTURE ({picture}) — it admits boolean, national, "
                    + $"national-edited, numeric, and numeric-edited pictures only ({edition.Edition.CiteRule("§2023:13.18.60.3 SR12", "§2023:13.18.60.3 SR12", y2002: "§2002:13.16.58.2 SR11", y2014: "§2014:13.18.60.2 SR12")}; "
                    + $"{edition.Edition.Cite("§2023:13.18.40.3 SR30", "§2023:13.18.40.3 SR30", y2002: "§2002:13.16.38.2 SR27", y2014: "§2014:13.18.40.2 SR28")})");
                return null;
            }
            // A national-form NUMERIC or NUMERIC-EDITED item. §2023:13.18.40.4 GR1 — "When the usage of the subject
            // of the entry is national, each symbol representing a character position defines a national
            // character position" — so its digits, its sign and its insertion characters are NATIONAL
            // characters; §2023:13.18.60.4 GR8 pins their storage size (two bytes, D-N1). Its VALUE is the same
            // number its DISPLAY twin holds and its CHARACTER IMAGE is the same digit run, so the carrier and
            // the numeric pipeline are shared verbatim and only the BYTE serialization differs — design D-N7.
            return Usage.National;
        }

        // ── §2023:13.18.60.3 SR3 ── BINARY / COMPUTATIONAL / PACKED-DECIMAL "shall be specified only with a picture
        // character-string that describes a NUMERIC item". §2023:8.5.2 Table 2 puts category numeric alone in class
        // numeric — numeric-EDITED is class alphanumeric (usage display) or national — so an edited mask is as
        // nonconforming here as an alphanumeric one, and silently accepting it would produce an item whose declared
        // width disagrees with its own character image (`PIC ZZ9 USAGE COMP` would measure 1 byte against a 3-character
        // image). Without the screen a `PIC XX COMP` bound as category Alphanumeric with the
        // numeric usage DROPPED. The picture-LESS BINARY-CHAR/-SHORT/-LONG/-DOUBLE usages take no PICTURE at all
        // — that is §2023:13.16.3 SR8, screened in DataBinder against UsageFamilies.IsPictureless.
        if (usage is Usage.Binary or Usage.Computational or Usage.Comp5 or Usage.Packed && category is not PicCategory.Numeric)
        {
            // ⛔ UsageFamilies.UsageWord is THE spelling table (it has the drift test) — a three-member copy here would render
            // the C# enum name in its default arm.
            edition.Error(DiagnosticCatalog.UsageClauseCompatibility, $"{where}: USAGE {UsageFamilies.UsageWord(usage)} requires a PICTURE that describes a numeric "
                + $"item — PICTURE {picture} is "
                + (category is PicCategory.NumericEdited ? "numeric-edited" : "alphabetic/alphanumeric")
                + " (" + edition.Edition.CiteRuleByChain("§2023:13.18.60.3 SR3",
                    y2002: "§2002:13.16.58.2 SR3",
                    y2014: "§2014:13.18.60.2 SR3") + ")");
            return null;
        }

        return usage;
    }
}
