// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>
/// Every collation table is CANONICALLY CLOSED, whichever front-end built it: each code point with a canonical
/// decomposition collates EQUAL to its NFD at every level but the code point tie-break, in the root table, in a table
/// a CLDR rule set derived, in a table a numeric <c>.tailor</c> file derived, and in a <c>.tailor</c> layered over a
/// CLDR table. <see cref="Collator"/> walks a text holding no combining mark as it is (a precomposed ç is looked up
/// whole) and normalizes one that holds a mark, so a table that is not closed makes two canonically equivalent texts
/// compare apart. The closure is ONE step, <c>CollationTable.Rebuild</c>, that every tailoring goes through
/// (a front-end that skipped it would leave ç at its root weights after tailoring c).
/// </summary>
[Collection("process-globals")]   // resolves locales, which read WISEOWL_COBOL_CLDR_DIR / WISEOWL_COBOL_COLLATION_DIR; LocaleCollationFailureTests sets them
public sealed class CanonicalClosureDriftTests
{
    private static readonly CollationOptions AllLevels = CollationOptions.Default with { Strength = CollationStrength.Quaternary };

    /// <summary>The root primary of <paramref name="cp"/> plus one, as a .tailor weight (free room right after it).</summary>
    private static string After(int cp) => (CollationTable.Root.Lookup(cp).Primary + 1).ToString("X");

    /// <summary>A .tailor file that tailors a base letter (c after d), a mark (acute right after grave at level 2,
    /// where the root puts it before), and a contraction keyed by a PRECOMPOSED first code point (á + dot below
    /// after z) — the three shapes that must stay closed.</summary>
    internal static TailoringRules SiteTailoring() => TailoringRules.Parse(new StringReader($"""
        @locale zz
        U+0063         {After('d')} 0020 0002
        U+0301         0000 {CollationTable.Root.Lookup(0x0300).Secondary + 1:X} 0002
        U+00E1 U+0323  {After('z')} 0020 0002
        """), "closure.tailor");

    public static IEnumerable<object[]> Tables()
    {
        yield return ["root"];
        yield return ["tailor"];
        yield return ["cldr:es+tailor"];
        yield return ["cldr:vi+tailor"];
    }

    private static CollationTable Build(string which) => which switch
    {
        "root" => CollationTable.Root,
        "tailor" => CollationTable.Root.WithTailoring(SiteTailoring()),
        _ when which.EndsWith("+tailor", StringComparison.Ordinal) => Build(which[..^"+tailor".Length]).WithTailoring(SiteTailoring()),
        _ => CldrTailoringBuilder.Build(CldrLocaleLoader.ResolveCollation(which["cldr:".Length..]), which).Table,
    };

    [Theory]
    [MemberData(nameof(Tables))]
    public void EveryDecomposableCodePoint_CollatesEqualToItsNfd(string which) => AssertClosed(which, Build(which));

    /// <summary>The locales of the embedded CLDR pack: whatever it ships is held, so a new tailoring needs no line here.</summary>
    public static IEnumerable<object[]> PackLocales() => CldrLocaleLoader.PackLocales.Select(name => new object[] { name });

    /// <summary>The collation types the pack ships are all built by <see cref="EveryCollationOfThePack_IsCanonicallyClosed"/>; this holds that
    /// the enumeration reaches them.</summary>
    [Fact]
    public void ThePackShipsTailorings()
    {
        int tailored = CldrLocaleLoader.PackLocales.Sum(name => CldrLocaleLoader.LoadExact(name)!.Collations.Count(c => c.RuleCount > 0));
        Assert.True(tailored > 100, $"only {tailored} tailored collations enumerated");
        foreach (string name in new[] { "ko", "sr", "mk", "cu" }) Assert.Contains(name, CldrLocaleLoader.PackLocales);
    }

    [Theory]
    [MemberData(nameof(PackLocales))]
    public void EveryCollationOfThePack_IsCanonicallyClosed(string locale)
    {
        CldrLocaleData data = CldrLocaleLoader.LoadExact(locale)!;
        foreach (CldrCollation collation in data.Collations)
        {
            if (collation.RuleCount == 0 && collation.Imports.Count == 0) continue;   // the root order
            string name = $"{locale}/{collation.Type}";
            AssertClosed(name, CldrTailoringBuilder.Build(new CldrCollationSelection(CldrLocaleTag.Parse(locale), data, collation, collation.Type, []), name).Table);
        }
    }

    private static void AssertClosed(string which, CollationTable table)
    {
        var collator = new Collator(table, AllLevels);
        var apart = new List<string>();
        int checkedCount = 0;
        foreach (var (cp, nfd) in table.CanonicalDecompositions())
        {
            checkedCount++;
            string composite = char.ConvertFromUtf32(cp);
            string decomposed = Text(nfd);
            if (collator.Compare(composite, decomposed) != 0) apart.Add($"U+{cp:X4} vs its NFD {string.Join(" ", nfd.Select(c => $"U+{c:X4}"))}");
        }
        Assert.True(checkedCount > 2000, $"{which}: only {checkedCount} decompositions enumerated");
        Assert.True(apart.Count == 0, $"{which}: {apart.Count} precomposed character(s) collate apart from their NFD:\n" + string.Join("\n", apart.Take(30)));
    }

    /// <summary>A tailored precomposed Hangul syllable keeps its canonical equivalence with its jamo spelling: the
    /// engine decomposes a syllable to its jamo before the table, so the closure must not give the jamo spelling
    /// alone the syllable's tailored weights.</summary>
    [Fact]
    public void TailoredHangulSyllable_CollatesEqualToItsJamoSpelling()
    {
        var tailoring = TailoringRules.Parse(new StringReader($"""
            @locale zz
            U+AC00         {After('z')} 0020 0002
            U+AC01         {After('z')} 0020 0003
            """), "hangul.tailor");
        var collator = new Collator(CollationTable.Root.WithTailoring(tailoring), AllLevels);
        Assert.Equal(0, collator.Compare("가", "가"));         // 가 = L V
        Assert.Equal(0, collator.Compare("각", "각"));   // 각 = L V T
    }

    private static string Text(int[] codePoints)
    {
        var sb = new StringBuilder();
        foreach (int cp in codePoints) sb.Append(char.ConvertFromUtf32(cp));
        return sb.ToString();
    }
}
