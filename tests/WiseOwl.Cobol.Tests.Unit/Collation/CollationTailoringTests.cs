// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Runtime.Collation.Locale;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>
/// Locale TAILORING (Runtime/Collation/TailoringRules.cs + CollationTable.WithTailoring): the .tailor format, the
/// shipped en-US / fr-FR / es-ES / es files, locale resolution and fallback, canonical closure of a tailored code
/// point, immutability of the base table, and the version guard.
/// </summary>
[Collection("process-globals")]   // kb/Work PB126 (battery #28's find): Assert.Same on CollationEngine's
                                  // per-locale collator cache races the locale tests' ClearCache under parallel
                                  // xUnit — structurally identical collators, different instances.
public sealed class CollationTailoringTests
{
    [Fact]
    public void ShippedTailorings_AreEmbedded()
    {
        var names = TailoringRules.EmbeddedNames().ToArray();
        Assert.Contains("en-US", names);
        Assert.Contains("fr-FR", names);
        Assert.Contains("es-ES", names);
        Assert.Contains("es", names);
    }

    [Fact]
    public void ForLocale_ResolvesExactThenLanguage_ThenRoot()
    {
        Assert.NotNull(TailoringRules.ForLocale("es-ES"));
        Assert.Equal("es-ES", TailoringRules.ForLocale("es-ES")!.Locale);
        Assert.Equal("es-ES", TailoringRules.ForLocale("es_es")!.Locale);      // underscore and case tolerant
        Assert.Equal("es", TailoringRules.ForLocale("es-MX")!.Locale);         // language fallback
        Assert.Equal("es", TailoringRules.ForLocale("es")!.Locale);
        Assert.Empty(TailoringRules.ForLocale("en-US")!.Entries);              // English: the root order, explicitly
        Assert.Empty(TailoringRules.ForLocale("fr-FR")!.Entries);
        Assert.Null(TailoringRules.ForLocale("de"));                            // no file → the root order
        Assert.Null(TailoringRules.ForLocale("xx-YY"));
        Assert.Null(TailoringRules.ForLocale(null));
        Assert.Equal(["es-MX", "es-419", "es"], TailoringRules.Candidates("es_MX"));   // the CLDR chain (PB6137)
        Assert.Equal(["nb", "no"], TailoringRules.Candidates("nb"));
        Assert.Equal(["sr-Latn-RS", "sr-Latn", "sr"], TailoringRules.Candidates("sr_latn_rs"));
        Assert.Empty(TailoringRules.Candidates("und-u-co-search"));
    }

    [Fact]
    public void ForLocale_SiteFileOfACldrParentApplies()   // kb/Work PB6137: nb -> no, es-MX -> es-419
    {
        string dir = ScratchDirectory.Create("tailor-chain-");
        string? saved = Environment.GetEnvironmentVariable(TailoringRules.EnvDirectory);
        try
        {
            File.WriteAllText(Path.Combine(dir, "no.tailor"), "@locale no\n");
            File.WriteAllText(Path.Combine(dir, "es-419.tailor"), "@locale es-419\n");
            Environment.SetEnvironmentVariable(TailoringRules.EnvDirectory, dir);
            Assert.Equal("no", TailoringRules.ForLocale("nb")!.Locale);
            Assert.Equal("es-419", TailoringRules.ForLocale("es-MX")!.Locale);   // before the shipped es.tailor
            Assert.Equal("es-419", TailoringRules.ForLocale("es-419")!.Locale);
            Assert.Equal("es-ES", TailoringRules.ForLocale("es-ES")!.Locale);    // es-ES has no es-419 parent
        }
        finally
        {
            Environment.SetEnvironmentVariable(TailoringRules.EnvDirectory, saved);
            ScratchDirectory.Remove(dir);
        }
    }

    [Fact]
    public void Spanish_EnyeIsALetterAfterN()
    {
        var root = CollationEngine.Root;
        var es = LocaleCollationResolver.ForLocale("es-ES");
        Assert.NotSame(root.Table, es.Table);
        Assert.Equal("es-ES", es.Table.Name);
        // Root: ñ is n + tilde (secondary) — "ñu" sorts before "nz" because n < n·z at level 1.
        Assert.True(root.Compare("ñu", "nz") < 0);
        // Spanish: ñ is its own primary after n — "ñu" sorts after "nz" and before "o".
        Assert.True(es.Compare("ñu", "nz") > 0);
        Assert.True(es.Compare("ñ", "n") > 0);
        Assert.True(es.Compare("ñ", "o") < 0);
        Assert.True(es.Compare("ñ", "Ñ") < 0);                                       // tertiary: lowercase first
        Assert.Equal(0, es.With(strength: CollationStrength.Primary).Compare("ñ", "Ñ"));
        // Everything else is the root order.
        Assert.True(es.Compare("a", "b") < 0);
        Assert.True(es.Compare("é", "f") < 0);
        // The tailored weight sits strictly between n and the next root primary.
        var t = es.Table;
        Assert.True(t.Lookup('ñ').Primary > t.Lookup('n').Primary);
        Assert.True(t.Lookup('ñ').Primary < CollationTable.Root.Lookup(0x0274).Primary);   // LATIN LETTER SMALL CAPITAL N: the next root primary
        Assert.NotNull(t.Tailoring);
        // Locale variants share the language file, and the same collator instance is cached per (locale, strength, alternate).
        Assert.Same(es, LocaleCollationResolver.ForLocale("es_ES"));
        Assert.True(LocaleCollationResolver.ForLocale("es-MX").Compare("ñu", "nz") > 0);
    }

    /// <summary>A tailored precomposed code point covers its decomposed spelling too (canonical closure on apply):
    /// n + COMBINING TILDE collates as ñ under Spanish, so the two spellings stay equal after the tailoring.</summary>
    [Fact]
    public void Spanish_CanonicalClosure_CoversTheDecomposedSpelling()
    {
        var es = LocaleCollationResolver.ForLocale("es");
        Assert.Equal(0, es.Compare("n\U00000303", "ñ"));
        Assert.True(es.Compare("n\U00000303u", "nz") > 0);
        Assert.True(es.Compare("N\U00000303", "nz") > 0);
        Assert.True(es.Table.ContractionCount > CollationTable.Root.ContractionCount);
        // The base table is untouched.
        Assert.True(CollationEngine.Root.Compare("ñu", "nz") < 0);
        Assert.Null(CollationTable.Root.Tailoring);
    }

    /// <summary>kb/Work PB2765: a site .tailor layer is canonically closed over composites, exactly as a CLDR
    /// collation is — tailoring a letter moves every precomposed letter built on it, tailoring a mark moves every
    /// letter carrying it, and a contraction keyed by a precomposed first code point matches its decomposed spelling.
    /// The defect left ç at its root weights after c was moved after d, so ç sorted before d while c + cedilla
    /// sorted after it (the two spellings of one text collating apart, contrary to §2023:8.8.4.2.11's single LC_COLLATE
    /// order).</summary>
    [Fact]
    public void SiteTailoring_IsCanonicallyClosed_OverComposites()
    {
        var t = new Collator(CollationTable.Root.WithTailoring(CanonicalClosureDriftTests.SiteTailoring()), CollationOptions.Default);
        // c after d: ç follows c, spelled either way.
        Assert.True(t.Compare("c", "d") > 0);
        Assert.Equal(0, t.Compare("ç", "ç"));
        Assert.True(t.Compare("ç", "d") > 0);
        Assert.True(t.Compare("ç", "d") > 0);
        Assert.True(CollationEngine.Root.Compare("ç", "d") < 0);   // the root order, for contrast
        // acute after grave at level 2: é now follows è (the root puts it before), spelled either way.
        Assert.True(t.Compare("é", "è") > 0);
        Assert.True(t.Compare("é", "è") > 0);
        Assert.Equal(0, t.Compare("é", "é"));
        Assert.True(CollationEngine.Root.Compare("é", "è") < 0);
        // á + dot below (keyed precomposed) is a letter after z, however it is spelled: its NFD a + dot below + acute,
        // and ạ (a + dot below, precomposed) followed by the acute.
        Assert.True(t.Compare("ạ́", "z") > 0);
        Assert.Equal(0, t.Compare("ạ́", "ạ́"));
        Assert.Equal(0, t.Compare("ạ́", "ạ́"));
        Assert.True(t.Compare("ạ́", "z") > 0);
    }

    [Fact]
    public void Parse_TheFormat()
    {
        const string text = """
            # a comment
            @version 17.0.0
            @locale zz
            U+00F1  25718 0020 0002    # single element, U+ form
            00D1    25718 0020 0008 variable
            U+006E U+0303  25718 0020 0002          # contraction
            U+00E6  [23EC0 0020 0004] [0000 011F 0004] [24530 0020 0004]   # expansion
            U+0041 0x23EC0 0x20 0x8
            """;
        var rules = TailoringRules.Parse(new StringReader(text), "test.tailor");
        Assert.Equal("17.0.0", rules.UcaVersion);
        Assert.Equal("zz", rules.Locale);
        Assert.Equal("zz", rules.Name);
        Assert.Equal(5, rules.Entries.Length);
        Assert.Equal(new CollationElement(0x25718, 0x20, 0x02), rules.Find(0x00F1)!.Elements.Single());
        // Tertiary 0008 is an uppercase weight: the case bit follows the DUCET rule the generator applies (CollationElement.IsUpperTertiary).
        Assert.Equal(new CollationElement(0x25718, 0x20, 0x08, IsVariable: true, Case: ElementCase.Upper), rules.Find(0x00D1)!.Elements.Single());
        Assert.Equal<int>([0x006E, 0x0303], rules.Find(0x006E, 0x0303)!.CodePoints);
        Assert.Equal(3, rules.Find(0x00E6)!.Elements.Length);
        Assert.Equal(0x011F, rules.Find(0x00E6)!.Elements[1].Secondary);
        Assert.Equal(new CollationElement(0x23EC0, 0x20, 0x8, Case: ElementCase.Upper), rules.Find(0x41)!.Elements.Single());
        Assert.True(rules.Defines([0x006E, 0x0303]));
        Assert.False(rules.Defines([0x006E]));
    }

    [Theory]
    [InlineData("U+00F1 25718 0020", "an element is")]                       // too few weights
    [InlineData("U+00F1 25718 0020 0002 0004", "an element is")]             // too many
    [InlineData("U+00F1 xyz 0020 0002", "primary weight")]
    [InlineData("U+110000 0001 0020 0002", "not a code point")]
    [InlineData("006E 0303 25718 0020 0002", "an element is")]               // a contraction without U+ prefixes reads as one code point + 4 tokens
    [InlineData("@strength 3", "unknown directive")]
    [InlineData("U+00F1 [25718 0020 0002", "unterminated")]
    [InlineData("U+00F1 25718 0020 0002\nU+00F1 25718 0020 0003", "duplicate mapping")]
    public void Parse_RejectsMalformedLines_NamingTheLine(string text, string message)
    {
        var ex = Assert.Throws<LocaleCollationException>(() => TailoringRules.Parse(new StringReader(text), "bad.tailor"));
        Assert.Contains("bad.tailor(", ex.Message);
        Assert.Contains(message, ex.Message);
    }

    [Fact]
    public void Apply_RefusesAVersionMismatch()
    {
        var rules = TailoringRules.Parse(new StringReader("@version 16.0.0\nU+00F1 25718 0020 0002\n"), "old.tailor");
        var ex = Assert.Throws<LocaleCollationException>(() => rules.Apply(CollationTable.Root));
        Assert.Contains("16.0.0", ex.Message);
        Assert.Contains(CollationTable.Root.UcaVersion, ex.Message);
    }

    [Fact]
    public void Apply_HeaderOnlyRules_AreTheBaseTable()
    {
        var rules = TailoringRules.Parse(new StringReader("@locale en-US\n"), "en-US.tailor");
        Assert.Same(CollationTable.Root, rules.Apply(CollationTable.Root));
        Assert.Same(CollationTable.Root, LocaleCollationResolver.ResolveLocale("en-US").Table);
        Assert.Same(CollationEngine.Root, LocaleCollationResolver.ForLocale("fr-FR"));
    }

    /// <summary>A number's lead (<see cref="CollationTable.NumericLead"/>) stands at the digit zero's primary - 1, which no
    /// character may carry; a hand-written <c>.tailor</c> weight at exactly that value is refused, naming the file and the
    /// line, the way the CLDR builder keeps the value free (kb/Work PB4264). The neighbouring values stay legal.</summary>
    [Fact]
    public void Apply_RefusesAWeightAtTheNumericLeadPrimary()
    {
        int lead = CollationTable.Root.NumericLead.Primary;
        Assert.Equal(CollationTable.Root.Lookup('0').Primary - 1, lead);
        var rules = TailoringRules.Parse(new StringReader($"@locale zz\nU+00F1 {lead - 1:X} 0020 0002\nU+E000 {lead:X} 0020 0002\n"), "lead.tailor");
        var ex = Assert.Throws<LocaleCollationException>(() => rules.Apply(CollationTable.Root));
        Assert.Equal("lead.tailor", ex.DataSource);
        Assert.Equal(3, ex.Line);
        Assert.Contains("numeric", ex.Reason);
        var below = TailoringRules.Parse(new StringReader($"U+E000 {lead - 1:X} 0020 0002\n"), "below.tailor").Apply(CollationTable.Root);
        Assert.Equal(lead - 1, below.Lookup(0xE000).Primary);
    }

    /// <summary>The lead follows the table the tailoring PRODUCES: a <c>.tailor</c> that moves the digit zero itself
    /// moves the reserved value with it, so the value below the NEW zero is the one refused (and the old one is free).</summary>
    [Fact]
    public void Apply_RefusesAWeightAtTheLeadOfTheTailoredZero()
    {
        int zero = CollationTable.Root.Lookup('0').Primary;
        int moved = zero + 3;
        var collides = TailoringRules.Parse(new StringReader($"U+0030 {moved:X} 0020 0002\nU+E000 {moved - 1:X} 0020 0002\n"), "zero.tailor");
        var ex = Assert.Throws<LocaleCollationException>(() => collides.Apply(CollationTable.Root));
        Assert.Equal(2, ex.Line);
        var free = TailoringRules.Parse(new StringReader($"U+0030 {moved:X} 0020 0002\nU+E000 {zero - 1:X} 0020 0002\n"), "zero.tailor").Apply(CollationTable.Root);
        Assert.Equal(moved - 1, free.NumericLead.Primary);
    }

    /// <summary>A <c>.tailor</c> that moves the digit zero to just after 'a' (the natural root + 1, the value the README's
    /// own example uses) puts the lead on 'a', an UNTAILORED character: numbers would sort inside the a-words. The
    /// check reads the produced table, not only the entries, so the file is refused, naming the line that moved the
    /// zero (kb/Work PB4264). One value further on, the lead is a free value and the file is legal.</summary>
    [Fact]
    public void Apply_RefusesATailoredZeroWhoseLeadIsAnUntailoredCharacter()
    {
        int a = CollationTable.Root.Lookup('a').Primary;
        var collides = TailoringRules.Parse(new StringReader($"@locale zz\nU+0030 {a + 1:X} 0020 0002\n"), "zero-after-a.tailor");
        var ex = Assert.Throws<LocaleCollationException>(() => collides.Apply(CollationTable.Root));
        Assert.Equal("zero-after-a.tailor", ex.DataSource);
        Assert.Equal(2, ex.Line);
        Assert.Contains("digit zero", ex.Reason);
        var free = TailoringRules.Parse(new StringReader($"U+0030 {a + 2:X} 0020 0002\n"), "zero-free.tailor").Apply(CollationTable.Root);
        Assert.Equal(a + 1, free.NumericLead.Primary);
        var numeric = new Collator(free).With(numericOrdering: true);
        Assert.True(numeric.Compare("ab", "1") < 0);
        Assert.True(numeric.Compare("1", "b") < 0);
    }

    [Fact]
    public void Load_FromDisk_AndAppliedOverrides_AreIndependentOfTheRoot()
    {
        string dir = ScratchDirectory.Create("wiseowl-cobol-collation-");
        try
        {
            // Put 'z' before 'a' (a nonsense tailoring that is easy to observe): z takes a primary just below a's.
            int aPrimary = CollationTable.Root.Lookup('a').Primary;
            string path = Path.Combine(dir, "zz-ZZ.tailor");
            File.WriteAllText(path, $"@locale zz-ZZ\nU+007A {aPrimary - 1:X} 0020 0002\nU+005A {aPrimary - 1:X} 0020 0008\n");
            var rules = TailoringRules.Load(path);
            Assert.Equal("zz-ZZ", rules.Locale);
            var table = rules.Apply(CollationTable.Root);
            var c = new Collator(table);
            Assert.True(c.Compare("z", "a") < 0);
            Assert.True(c.Compare("Z", "a") < 0);
            Assert.True(c.Compare("z", "Z") < 0);
            Assert.True(CollationEngine.Root.Compare("z", "a") > 0);   // the root is untouched
            Assert.Equal(CollationTable.Root.MappingCount, table.MappingCount);
        }
        finally
        {
            ScratchDirectory.Remove(dir);
        }
    }

    [Fact]
    public void OrderingTableNames_ResolveTheStandardsDefault_AndLocales()
    {
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("ISO 14651_2020_TABLE1", out var t1));
        Assert.Same(CollationTable.Root, t1);
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("iso_14651_2020_table1", out _));
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("ISO  14651 2020 TABLE1", out _));
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("es-ES", out var es));
        Assert.Equal("es-ES", es.Name);
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("de-DE", out var de));   // a known locale, root order
        Assert.Same(CollationTable.Root, de);
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("NO SUCH TABLE", out _));
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("", out _));
        Assert.True(LocaleCollationResolver.IsDefaultOrderingTableName("ISO 14651_2020_TABLE1"));
        Assert.False(LocaleCollationResolver.IsDefaultOrderingTableName("ISO 14651_2016_TABLE1"));
    }

    /// <summary>The default ordering table has a name in each edition's own text (kb/Work PB5720): §2002:15.69.2 AR4
    /// 'ISO14651_2002_TABLE1', §2014:15.79.2 AR5 'ISO14651_2010_TABLE1' (its SPECIAL-NAMES NOTE 'ISO_14651_2010_TABLE1'), §2023:15.85.3
    /// AR5 'ISO 14651_2020_TABLE1' — and each resolves to the one derived root table.</summary>
    [Theory]
    [InlineData("ISO14651_2002_TABLE1")]
    [InlineData("iso14651_2002_table1")]
    [InlineData("ISO14651_2010_TABLE1")]
    [InlineData("ISO_14651_2010_TABLE1")]
    [InlineData("ISO 14651_2020_TABLE1")]
    [InlineData("ISO_14651_2020_TABLE1")]
    public void OrderingTableNames_EveryEditionsDefaultTableNameResolvesToTheRootTable(string name)
    {
        Assert.True(LocaleCollationResolver.IsDefaultOrderingTableName(name));
        Assert.True(LocaleCollationResolver.TryGetOrderingTable(name, out var table));
        Assert.Same(CollationTable.Root, table);
    }
}
