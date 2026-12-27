// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The W2 loud-guard sweep at the unit level (roadmap Phase 2; architecture rec 2 — every silent misbind is a
/// wrong-answer bug): <see cref="UsageKeywords.ParseUsage"/> recognizes EVERY grammar-accepted usage keyword explicitly
/// (ISO §2023:13.18.60 — the 2002 inventory previously fell through a catch-all to DISPLAY), and
/// <see cref="PictureAnalyzer.Analyze"/> enforces the §2023:13.18.40.3 SR2 PICTURE symbol whitelist (the 2002+ symbols
/// N/1/E previously fell through to "pure numeric, zero digits").
/// <para><b>Edition-gate note (Step 14g.1):</b> the USAGE / PICTURE-category INTRODUCTION gates (national /
/// boolean / pointer / object-reference / binary-char-family / float-trio 2002 introductions) do not fire at
/// the parse layer — they live in the post-bind <c>VersionConformancePass</c> data-attribute enumerator (keyed
/// on the RESOLVED item), which fires on RECOGNITION once per source declaration. So the UNIT facts here assert
/// only <c>ParseUsage</c>'s MAPPING + <c>Analyze</c>'s CLASSIFICATION; the below-2002 rejection is verified by
/// the version matrix (usage-*-2002 rows) + the pipeline exact-count witnesses (<c>UsageDataEditionTests</c>).
/// The E-symbol external-float + national-edited PICTURE skeletons likewise moved their 0900 to <c>GateData</c> at
/// Step 14g.5 — carried on <c>PicInfo.SkeletonGate</c>; <c>Analyze</c> keeps only the ≥2002 not-implemented 0899.</para>
/// </summary>
public sealed class LoudGuardTests
{
    private static EditionContext Ed(int level) => new(EditionInfo.Of(level));

    // ── ParseUsage: the implemented set still maps cleanly (zero-regression, ISO §2023:13.18.60) ────────────────

    [Theory]
    [InlineData(null, Usage.Display)]
    [InlineData("DISPLAY", Usage.Display)]
    [InlineData("COMP", Usage.Computational)]
    [InlineData("COMPUTATIONAL", Usage.Computational)]
    [InlineData("COMP-4", Usage.Binary)]
    [InlineData("BINARY", Usage.Binary)]
    [InlineData("COMP-3", Usage.Packed)]
    [InlineData("COMPUTATIONAL-3", Usage.Packed)]
    [InlineData("PACKED-DECIMAL", Usage.Packed)]
    [InlineData("COMP-5", Usage.Comp5)]
    [InlineData("COMP-1", Usage.Float)]
    [InlineData("COMP-2", Usage.Double)]
    [InlineData("INDEX", Usage.Index)]
    public void ParseUsage_ImplementedKeywords_MapWithoutDiagnostics(string? keyword, Usage expected)
    {
        var ed = Ed(85);
        Assert.Equal(expected, UsageKeywords.ParseUsage(keyword, ed, "data item 'T'"));
        Assert.False(ed.HasErrors);
        Assert.Empty(ed.Warnings);
    }

    /// <summary>Every 2002-introduced USAGE keyword maps to its OWN <see cref="Usage"/> member with NO parse-layer
    /// diagnostic at ANY edition (the introduction gate moved to <c>VersionConformancePass</c>, Step 14g.1 — the
    /// mapping itself is edition-invariant). OBJECT REFERENCE / the BINARY-CHAR family / the float trio /
    /// NATIONAL / BIT / POINTER (ISO §2023:13.18.60.4).</summary>
    [Theory]
    [InlineData("OBJECT REFERENCE", Usage.ObjectReference)]
    [InlineData("BINARY-CHAR", Usage.BinaryChar)]
    [InlineData("BINARY-SHORT", Usage.BinaryShort)]
    [InlineData("BINARY-LONG", Usage.BinaryLong)]
    [InlineData("BINARY-DOUBLE", Usage.BinaryDouble)]
    [InlineData("FLOAT-SHORT", Usage.FloatShort)]
    [InlineData("FLOAT-LONG", Usage.FloatLong)]
    [InlineData("FLOAT-EXTENDED", Usage.FloatExtended)]
    [InlineData("NATIONAL", Usage.National)]
    [InlineData("BIT", Usage.Bit)]
    [InlineData("POINTER", Usage.Pointer)]
    public void ParseUsage_Post85Keywords_MapCleanly_NoParseLayerGate(string keyword, Usage expected)
    {
        foreach (int level in new[] { 85, 2002, 2014, 2023 })
        {
            var ed = Ed(level);
            Assert.Equal(expected, UsageKeywords.ParseUsage(keyword, ed, "data item 'T'"));
            // NO parse-layer diagnostic at any edition — the below-2002 introduction gate is the pass's job now.
            Assert.False(ed.HasErrors, $"USAGE {keyword} @ {level}: ParseUsage must be gate-free (14g.1): "
                + string.Join("; ", ed.Diagnostics));
        }
    }

    /// <summary>An unrecognized keyword (a compiler defect — the grammar admits nothing outside the map) is a
    /// loud internal error, never a silent Display misbind (ISO §2023:13.18.60).</summary>
    [Fact]
    public void ParseUsage_UnrecognizedKeyword_LoudInternalError()
    {
        var ed = Ed(2023);
        UsageKeywords.ParseUsage("BINARY-CHARSIGNED", ed, "data item 'T'");   // the historical glued-text shape
        Assert.True(ed.HasErrors);
        Assert.Contains(ed.Diagnostics, d => d.Contains("unrecognized USAGE keyword"));
    }

    // ── Analyze: the §2023:13.18.40.3 SR2 whitelist — N / 1 / E gate loud; anything else is invalid ─────────────

    /// <summary>The floating-point numeric-edited PICTURE symbol E (ISO §2023:13.18.40.4 GR13b) — LIVE since data-model
    /// design D21. Its introduction gate (COBOL0900 below 2002) is the post-bind
    /// <c>VersionConformancePass</c> GateData enumerator's, so <c>Analyze</c> at 85 emits NO picture-layer diagnostic. Below
    /// 2002 the form is no PICTURE of the edition, so none of its shape rules is asked (a malformed exponent is silent too)
    /// and the description binds as a refused one naming its gate, which <c>PicInfo.ConstructId</c> answers (kb/Work PB7430);
    /// from 2002 the form is classified. The 0900 firing is verified in <c>EditionGateAloneTests</c> + the version matrix.</summary>
    [Fact]
    public void Analyze_FloatEdited_At85_IsRefusedByItsGateSilently()
    {
        foreach (string picture in (string[])["+9.99E+99", "+9.99E99"])
        {
            var ed = Ed(85);
            var pic = PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
            Assert.False(ed.HasErrors, "the 0900 is GateData's (14g.5) — Analyze is silent at the picture layer below 2002");
            Assert.True(pic.IsRecovery);
            Assert.Equal(WiseOwl.Cobol.Editions.Constructs.PicExternalFloat2002, pic.ConstructId());
        }
        var at2002 = PictureAnalyzer.Analyze("+9.99E+99", Usage.Display, Ed(2002), "data item 'T'");
        Assert.True(at2002.IsFloatEdited);
        Assert.Equal(PicCategory.NumericEdited, at2002.Category);
    }

    /// <summary>NATIONAL-EDITED (ISO §2023:13.18.40.4 GR10 / §2023:8.5.2.11) — LIVE. Like the
    /// external-float form above, its introduction gate (COBOL0900 below 2002) is the post-bind
    /// <c>VersionConformancePass</c> GateData enumerator's, so <c>Analyze</c> at 85 emits NO picture-layer
    /// diagnostic and CLASSIFIES: category national (§2023:8.5.2.1 Table 2 — class national), carrying the edit mask
    /// that Table 7's "Simple insertion" renders through. A loud staged skeleton that RECOVERED its
    /// category to alphanumeric would let no such item be defined at any edition.</summary>
    [Fact]
    public void Analyze_NationalEdited_At85_ClassifiesSilently()
    {
        var ed = Ed(85);
        var pic = PictureAnalyzer.Analyze("NNBNN", Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors, "the 0900 is GateData's (14g.5) — Analyze is silent at the picture layer below 2002");
        Assert.Equal(PicCategory.National, pic.Category);
        Assert.Equal(Usage.National, pic.Usage);
        Assert.Equal("NNBNN", pic.EditMask);
        Assert.Equal(5, pic.Length);
    }

    /// <summary>A floating-point numeric-edited picture whose significand carries a symbol Table 10 (§2023:13.18.40.6, row
    /// E) does not admit before the E — V, Z, *, P, S, CR, DB, the currency symbol — is COBOL1658;
    /// the legal shape classifies numeric-edited silently at 2002+.</summary>
    [Theory]
    [InlineData("9V99E+99")]
    [InlineData("ZZ9.99E+99")]
    [InlineData("$9.99E+99")]
    [InlineData("9.99E99")]
    public void Analyze_FloatEdited_IllegalSignificandOrExponent_1658(string picture)
    {
        var ed = Ed(2023);
        PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
        Assert.True(ed.HasErrors, $"PIC {picture} must be rejected (§2023:13.18.40.4 GR13 b / §2023:13.18.40.6 Table 10)");
        Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL1658"));
    }

    [Theory]
    [InlineData("+9.99E+99", 3, 2, '+', 2)]
    [InlineData("-9(3).9(2)E+999", 5, 2, '-', 3)]
    [InlineData("9(3)E+9", 3, 0, '\0', 1)]
    [InlineData("9,999.99E+9999", 6, 2, '\0', 4)]
    public void Analyze_FloatEdited_LegalShape_ClassifiesNumericEdited(string picture, int sigDigits, int sigScale, char sigSign, int expDigits)
    {
        var ed = Ed(2023);
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors, string.Join("; ", ed.Diagnostics));
        Assert.True(pic.IsFloatEdited);
        Assert.Equal(PicCategory.NumericEdited, pic.Category);
        var m = new WiseOwl.Cobol.Runtime.FloatEdit.FloatMask(pic.EditMask!);
        Assert.Equal((sigDigits, sigScale, sigSign, expDigits), (m.SigDigits, m.SigScale, m.SigSign, m.ExpDigits));
        Assert.Equal(pic.EditMask!.Length, pic.Length);
    }

    /// <summary>PIC N classifies category NATIONAL with the SR13a IMPLIED usage NATIONAL (no USAGE clause;
    /// ISO §2023:13.18.60.3 SR13a / §2023:13.18.40.4 GR9) — silent at 2002+, one character position per N.</summary>
    [Fact]
    public void Analyze_PicN_ClassifiesNational_UsageImplied()
    {
        var ed = Ed(2002);
        var pic = PictureAnalyzer.Analyze("N(4)", Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors, string.Join("; ", ed.Diagnostics));
        Assert.Equal(PicCategory.National, pic.Category);
        Assert.Equal(Usage.National, pic.Usage);
        Assert.Equal(4, pic.Length);
    }

    /// <summary>PIC 1 without a USAGE clause classifies category BOOLEAN at usage DISPLAY (ISO §2023:13.18.60.4
    /// SR13b / §2023:13.18.40.4 GR8) — silent at 2002+, one boolean position per 1; PIC 1 USAGE BIT takes
    /// <see cref="Usage.Bit"/> over the SAME representation (GR14 R14, D-B1).</summary>
    [Fact]
    public void Analyze_Pic1_ClassifiesBoolean_UsageDisplay()
    {
        var ed = Ed(2002);
        var pic = PictureAnalyzer.Analyze("1(8)", Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors, string.Join("; ", ed.Diagnostics));
        Assert.Equal(PicCategory.Boolean, pic.Category);
        Assert.Equal(Usage.Display, pic.Usage);
        Assert.Equal(8, pic.Length);

        var edBit = Ed(2002);
        var bit = PictureAnalyzer.Analyze("1(4)", Usage.Bit, edBit, "data item 'T'", explicitUsage: true);
        Assert.False(edBit.HasErrors, string.Join("; ", edBit.Diagnostics));
        Assert.Equal(PicCategory.Boolean, bit.Category);
        Assert.Equal(Usage.Bit, bit.Usage);
    }

    /// <summary>The usage×picture conformance screen's REFUSALS (ISO §2023:13.18.60.3): SR20 — "Only the NATIONAL
    /// phrase may be specified in a USAGE clause associated with an elementary data item whose explicit or
    /// implicit picture character-string contains the symbol 'N'" — and SR5 — "An elementary data item with
    /// usage bit shall be specified only with a picture character-string that describes a boolean data item" —
    /// are declaration errors, COBOL0881.
    /// <para>⛔ The 0899 half of this fact is GONE, and it was a GREEN TEST HOLDING A GAP OPEN:
    /// it pinned the "national-form numeric"/"national-form boolean" staging as though it were a decision, so
    /// the screen's refusal of legal source read as covered. Its replacement is the sibling below — the same
    /// two shapes asserted to BIND, with the usage and category the standard gives them.</para></summary>
    [Fact]
    public void Analyze_UsagePictureConformance_0881Shapes()
    {
        var ed = Ed(2002);
        PictureAnalyzer.Analyze("N(4)", Usage.Display, ed, "data item 'T'", explicitUsage: true);   // SR20
        Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL0881"));

        var ed2 = Ed(2002);
        PictureAnalyzer.Analyze("X(4)", Usage.Bit, ed2, "data item 'T'", explicitUsage: true);      // SR5
        Assert.Contains(ed2.Diagnostics, d => d.Contains("COBOL0881"));
    }

    /// <summary>The screen's ADMISSIONS: ISO §2023:13.18.60.3 SR12 — "An elementary data item with usage national
    /// shall be described with a picture character-string that describes a boolean, national, national-edited,
    /// numeric, or numeric-edited data item" — names FIVE picture shapes, and the screen must pass every one of
    /// them with the usage INTACT. Three of them (numeric, numeric-edited, boolean) are not refused by name at
    /// COBOL0899; the category each carries is its ordinary one (§2023:13.18.40.4 GR1 makes
    /// the usage a statement about the item's CHARACTER POSITIONS, not about its category), which is precisely
    /// why the data model needed no national-only category: design D-N7.</summary>
    [Theory]
    [InlineData("9(4)", PicCategory.Numeric)]
    [InlineData("ZZ9", PicCategory.NumericEdited)]
    [InlineData("1(4)", PicCategory.Boolean)]
    [InlineData("N(4)", PicCategory.National)]
    [InlineData("NNBNN", PicCategory.National)]     // national-EDITED: category National with an EditMask
    public void Analyze_Sr12Shapes_BindUnderUsageNational(string picture, PicCategory category)
    {
        var ed = Ed(2002);
        var pic = PictureAnalyzer.Analyze(picture, Usage.National, ed, "data item 'T'", explicitUsage: true);
        Assert.False(ed.HasErrors, $"PIC {picture} USAGE NATIONAL is admitted by §2023:13.18.60.3 SR12: "
            + string.Join("; ", ed.Diagnostics));
        Assert.DoesNotContain(ed.Diagnostics, d => d.Contains("COBOL0899"));
        Assert.Equal(category, pic.Category);
        Assert.Equal(Usage.National, pic.Usage);
    }

    /// <summary>A symbol outside the §2023:13.18.40.3 SR2 set is an invalid PICTURE (COBOL0808) at every
    /// edition — previously it fell through to "pure numeric, zero digits".</summary>
    [Theory]
    [InlineData("9Q9", 'Q')]
    [InlineData("9R", 'R')]     // a lone 'R' — legal only as the second half of the CR pair (SR12 NOTE 2)
    [InlineData("D9", 'D')]     // a lone 'D' — legal only opening the DB pair
    public void Analyze_InvalidSymbol_0808AtEveryEdition(string picture, char bad)
    {
        foreach (int level in new[] { 85, 2002, 2014, 2023 })
        {
            var ed = Ed(level);
            PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
            Assert.True(ed.HasErrors, $"PIC {picture} must be rejected at COBOL-{level} (§2023:13.18.40.3 SR2)");
            Assert.Contains(ed.Diagnostics, d => d.Contains("COBOL0808") && d.Contains($"'{bad}'"));
        }
    }

    // ── Analyze: zero-regression classification facts (the '85 corpus symbol repertoire, §2023:13.18.40.4) ──────

    [Fact]
    public void Analyze_Alphanumeric_Unchanged()
    {
        var ed = Ed(85);
        var pic = PictureAnalyzer.Analyze("X(4)", Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors);
        Assert.Equal(PicCategory.Alphanumeric, pic.Category);
        Assert.Equal(4, pic.Length);
    }

    [Fact]
    public void Analyze_SignedScaledNumeric_Unchanged()
    {
        var ed = Ed(85);
        var pic = PictureAnalyzer.Analyze("S9(4)V99", Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors);
        Assert.Equal(PicCategory.Numeric, pic.Category);
        Assert.Equal(6, pic.Digits);
        Assert.Equal(2, pic.Scale);
        Assert.True(pic.Signed);
    }

    /// <summary>CR/DB are single two-character symbols (§2023:13.18.40.3 SR12 NOTE 2) — the whitelist scan must
    /// consume the pair, and the classification stays NUMERIC-EDITED (NC104A MOVE-TEST-F1-14).</summary>
    [Theory]
    [InlineData("9(5)CR")]
    [InlineData("9(5)DB")]
    public void Analyze_CrDbPairs_StillNumericEdited(string picture)
    {
        var ed = Ed(85);
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors);
        Assert.Equal(PicCategory.NumericEdited, pic.Category);
    }

    /// <summary>A custom currency PICTURE symbol (ISO §2023:12.3.7.4 GR13 — NC107A's <c>W</c>, NC108M's <c>&lt;</c>)
    /// stays legal and classifies NUMERIC-EDITED exactly as before the whitelist landed (§2023:13.18.40.4).</summary>
    [Theory]
    [InlineData("WWWW9", 'W')]
    [InlineData("<<<<9", '<')]
    public void Analyze_CustomCurrencySymbol_StillNumericEdited(string picture, char currency)
    {
        var ed = Ed(85);
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'", currency: currency);
        Assert.False(ed.HasErrors);
        Assert.Equal(PicCategory.NumericEdited, pic.Category);
    }

    [Theory]
    [InlineData("ZZ9.99")]
    [InlineData("$$$9")]
    [InlineData("****")]
    [InlineData("+999")]
    [InlineData("B(3)X(5)")]
    [InlineData("P(4)9")]
    [InlineData("A(6)")]
    [InlineData("99/99/99")]
    public void Analyze_85CorpusShapes_NoDiagnostics(string picture)
    {
        var ed = Ed(85);
        PictureAnalyzer.Analyze(picture, Usage.Display, ed, "data item 'T'");
        Assert.False(ed.HasErrors, string.Join("; ", ed.Diagnostics));
        Assert.Empty(ed.Warnings);
    }

    // ── The skeleton enum members fail LOUD if a storage-mapping switch is ever reached (item-4 audit) ─────

    /// <summary>By construction nothing creates a PicInfo carrying a skeleton usage/category (the bind-time
    /// gates reject first, ISO §2023:13.18.60/§2023:13.18.40) — if a future phase starts constructing them without
    /// implementing the storage mapping, every derived member throws instead of silently defaulting.</summary>
    [Fact]
    public void FloatTrio_StorageMappingMembers_Live()
    {
        // The float trio LEFT the skeleton set at Phase 6a (LIVE, D16): the storage-mapping members now answer the
        // native IEEE shapes (float/double, 0f/0d) instead of throwing the skeleton guard. IsUnimplementedSkeleton
        // is now always false — no USAGE is a skeleton — so the loud guard shell is retained only for the 6b family.
        var single = PicInfo.FloatItem(Usage.FloatShort);
        Assert.Equal("float", single.Carrier.KeyText);
        Assert.Equal(new InitialState(InitialStateKind.Zero, 0, Carrier.Single), single.InitialState);
        Assert.True(single.IsFloat);
        Assert.True(single.IsSingle);
        foreach (var u in new[] { Usage.FloatLong, Usage.FloatExtended })
        {
            var dbl = PicInfo.FloatItem(u);
            Assert.Equal("double", dbl.Carrier.KeyText);
            Assert.Equal(new InitialState(InitialStateKind.Zero, 0, Carrier.Double), dbl.InitialState);
            Assert.True(dbl.IsFloat);
            Assert.False(dbl.IsSingle);
        }
    }

    /// <summary>National/boolean LEFT the skeleton set at Phase 4a (M2-DATA-3/4): the storage-mapping members
    /// now answer the LIVE shapes — a C# string field, national space / boolean-zero defaults (D-N1/D-B1;
    /// §2023:13.18.63) — instead of throwing the skeleton guard.</summary>
    [Fact]
    public void NationalBoolean_StorageMappingMembers_Live()
    {
        var national = new PicInfo(PicCategory.National, Usage.National, Length: 4, Digits: 0, Scale: 0, Signed: false);
        Assert.Equal("string", national.Carrier.KeyText);
        Assert.Equal(new InitialState(InitialStateKind.Spaces, 4, Carrier.String), national.InitialState);
        var boolean = new PicInfo(PicCategory.Boolean, Usage.Bit, Length: 8, Digits: 0, Scale: 0, Signed: false);
        Assert.Equal("string", boolean.Carrier.KeyText);
        Assert.Equal(new InitialState(InitialStateKind.BooleanZeros, 8, Carrier.String), boolean.InitialState);
    }
}
