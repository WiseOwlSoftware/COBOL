// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>
/// STANDARD-COMPARE's default ordering table of each edition (Runtime/Collation/DefaultOrderingTable.cs). §2002:15.69.2 AR4,
/// §2014:15.79.2 AR5 and §2023:15.85.3 AR5 each name one table of ISO/IEC 14651, and UTS #10's "Synchronization with ISO/IEC
/// 14651" gives the version of the UCA whose DUCET holds that table's weights. The expected values are therefore those of
/// <c>data/unicode/ducet/&lt;version&gt;/allkeys.txt</c>, read here by code of the test's own and never through the generator.
/// </summary>
[Collection("process-globals")]   // resolves ORDER TABLE names through the resolver whose locale caches other tests clear
public sealed class DefaultOrderingTableTests
{
    /// <summary>Edition, the table name its rule gives, and the UCA version UTS #10 pairs with that name.</summary>
    public static TheoryData<int, string, string> Editions => new()
    {
        { 2002, "ISO14651_2002_TABLE1", "3.1.1" },
        { 2014, "ISO14651_2010_TABLE1", "6.0.0" },
        { 2023, "ISO 14651_2020_TABLE1", "13.0.0" },
    };

    private static Collator At(int edition, int level) => CollationEngine.OrderingAtLevel(DefaultOrderingTable.For(edition).Table, level);

    [Theory]
    [MemberData(nameof(Editions))]
    public void EachEditionNamesItsOwnTable(int edition, string name, string ucaVersion)
    {
        var table = DefaultOrderingTable.For(edition);
        Assert.Equal(edition, table.Edition);
        Assert.Equal(name, table.Name);
        Assert.Equal(ucaVersion, table.UcaVersion);
        Assert.Equal(ucaVersion, table.Table.UcaVersion);
        Assert.Equal(DefaultOrderingTable.All.Count, DefaultOrderingTable.All.Select(t => t.Table).Distinct().Count());
    }

    /// <summary>The name selects the table whichever edition the program is compiled at, in the spellings the standard's own text
    /// uses: §2014:12.3.6.3 GR17's NOTE writes 'ISO_14651_2010_TABLE1' and §2023:12.3.7.4's NOTE 5 'ISO_14651_2020_TABLE1'.</summary>
    [Theory]
    [InlineData("ISO14651_2002_TABLE1", 2002)]
    [InlineData("iso14651_2002_table1", 2002)]
    [InlineData("ISO14651_2010_TABLE1", 2014)]
    [InlineData("ISO_14651_2010_TABLE1", 2014)]
    [InlineData("ISO 14651_2020_TABLE1", 2023)]
    [InlineData("ISO_14651_2020_TABLE1", 2023)]
    public void AnOrderTableName_SelectsTheTableOfTheEditionThatGivesIt(string name, int edition)
    {
        Assert.True(LocaleCollationResolver.TryGetOrderingTable(name, out var table));
        Assert.Same(DefaultOrderingTable.For(edition).Table, table);
    }

    /// <summary>THE POPULATION: every entry of the version's DUCET, single characters and contractions, in the order the DUCET's
    /// weights give at ordering levels 1, 2, 3 and 4 with variable elements shifted (UTS #10, "Variable Weighting"). The entries
    /// are sorted by the weights the file gives, and each neighbouring pair compares as its weights do, equal ones
    /// included; the relation is transitive, so the neighbours decide every pair. The empty text, which has no weight, is
    /// equal to exactly the entries without one at the level.</summary>
    [Theory]
    [MemberData(nameof(Editions))]
    public void EveryEntryOfTheDucet_IsOrderedByItsWeights_AtEveryLevel(int edition, string name, string ucaVersion)
    {
        var entries = DucetEntries(ucaVersion);
        Assert.True(entries.Count > 11_000, $"{entries.Count} entries read");
        var wrong = new List<string>();
        for (int level = 1; level <= 4; level++)
        {
            int through = level;
            Collator collator = At(edition, level);
            entries.Sort((a, b) => CompareWeights(a, b, through));
            for (int i = 0; i < entries.Count; i++)
            {
                int empty = entries[i].Levels.Take(through).All(w => w.Length == 0) ? 0 : 1;
                if (Math.Sign(collator.Compare(entries[i].Text, "")) != empty) wrong.Add($"level {level}: {Show(entries[i].Text)} against the empty text, expected {empty}");
                if (i == 0) continue;
                int expected = Math.Sign(CompareWeights(entries[i - 1], entries[i], through));
                if (Math.Sign(collator.Compare(entries[i - 1].Text, entries[i].Text)) != expected)
                    wrong.Add($"level {level}: {Show(entries[i - 1].Text)} against {Show(entries[i].Text)}, expected {expected}");
            }
        }
        Assert.True(wrong.Count == 0, $"{name}: {wrong.Count} wrong: {string.Join("; ", wrong.Take(20))}");
    }

    /// <summary>What the versions order differently, each expectation the relation of the weights in that version's
    /// allkeys.txt: ø has a primary of its own in 3.1.1 (0B53, after o 0B4B) and is o with a second element from 6.0.0 on;
    /// ^ precedes - in 3.1.1 (020F, 0221) and 6.0.0 (020F, 0230) and follows it in 13.0.0 (04B7, 020D); yogh follows z in 3.1.1
    /// (0C37, 0C13) and 6.0.0 (1873, 1844) and precedes it in 13.0.0 (2282, 2286); BENGALI CURRENCY NUMERATOR ONE has a primary,
    /// below a's, in 3.1.1 (0A0C) and is variable in 6.0.0 and 13.0.0; ARABIC SMALL HIGH LIGATURE SAD WITH LAM WITH ALEF MAKSURA has
    /// a weight at level 2 in 3.1.1 (00CF) and none later.</summary>
    [Theory]
    [InlineData("oz", "\u00F8a", 4, -1, 1, 1)]
    [InlineData("o", "\u00F8", 1, -1, 0, 0)]
    [InlineData("a^b", "a-b", 4, -1, -1, 1)]
    [InlineData("z", "\u021D", 4, -1, -1, 1)]
    [InlineData("a\u09F4b", "ab", 3, -1, 0, 0)]
    [InlineData("a\u06D6b", "ab", 3, 1, 0, 0)]
    public void TheVersionsDiffer(string a, string b, int level, int in2002, int in2014, int in2023)
    {
        Assert.Equal((in2002, in2014, in2023), (Sign(2002), Sign(2014), Sign(2023)));
        int Sign(int edition) => Math.Sign(At(edition, level).Compare(a, b));
    }

    /// <summary>A character the table does not list is weighed by code point after every listed one, the CJK ideographs of the
    /// version's own repertoire first (UTS #10, "Implicit Weights"): U+9FA6 is no assigned character of Unicode 3.1, so there it
    /// follows the ideographs of Extension A, and is an ideograph of the main block from 6.0.0 on. Hangul syllables
    /// weigh as their jamo.</summary>
    [Fact]
    public void UnlistedCharacters_WeighByTheVersionsRepertoire()
    {
        Assert.True(At(2002, 1).Compare("\u9FA6", "\u3400") > 0);
        Assert.True(At(2014, 1).Compare("\u9FA6", "\u3400") < 0);
        Assert.True(At(2023, 1).Compare("\u9FA6", "\u3400") < 0);
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            Collator c = At(edition, 4);
            Assert.True(c.Compare("z", "\u4E00") < 0);
            Assert.True(c.Compare("\u4E00", "\u4E01") < 0);
            Assert.True(c.Compare("\u9FA5", "\u3400") < 0);
            Assert.True(c.Compare("\U00020000", "\U00020001") < 0);
            Assert.True(c.Compare("\uAC00", "\uAC01") < 0);
            Assert.Equal(0, c.Compare("\uAC01", "\u1100\u1161\u11A8"));
        }
    }

    /// <summary>UTS #10 revision 9 (UCA 3.1.1), S1.2: a Thai or Lao prevowel is swapped with the character that follows it. So
    /// "เข" is weighed as KHO KHAI, SARA E and precedes "คก", as KHO KHAI precedes KHO KHWAI; the later versions list the pair
    /// as a contraction with the same effect.</summary>
    [Fact]
    public void AThaiPrevowel_WeighsAfterItsConsonant()
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            Collator c = At(edition, 4);
            Assert.True(c.Compare("\u0E40\u0E02", "\u0E04\u0E01") < 0);
            Assert.True(c.Compare("\u0E40\u0E02", "\u0E02\u0E01") > 0);
            Assert.True(c.Compare("\u0EC0\u0E82", "\u0E84\u0E81") < 0);
        }
    }

    // ---- the DUCET, read by the test ---------------------------------------------------------------------------------

    private sealed record Entry(string Text, int[][] Levels);

    private static List<Entry> DucetEntries(string ucaVersion)
    {
        var entries = new List<Entry>();
        foreach (string line in File.ReadLines(TestRepo.At("data", "unicode", "ducet", ucaVersion, "allkeys.txt")))
        {
            int semicolon = line.IndexOf(';');
            if (semicolon <= 0 || line[0] is '#' or '@') continue;
            string text = string.Concat(line[..semicolon].Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(c => char.ConvertFromUtf32(Hex(c))));
            int comment = line.IndexOf('#');
            string elements = line[(semicolon + 1)..(comment < 0 ? line.Length : comment)].Trim();
            var levels = new List<int>[] { [], [], [], [] };
            bool afterVariable = false;
            foreach (string element in elements.Trim('[', ']').Split("]["))
            {
                int[] w = element[1..].Split('.').Take(3).Select(Hex).ToArray();
                if (element[0] == '*')                                     // variable: its primary at level 4 alone
                {
                    afterVariable = true;
                    levels[3].Add(w[0]);
                    continue;
                }
                if (w is [0, 0, 0] || (w[0] == 0 && afterVariable)) continue;   // ignorable, or ignorable after a variable
                if (w[0] != 0) afterVariable = false;
                for (int i = 0; i < 3; i++)
                    if (w[i] != 0) levels[i].Add(w[i]);
                levels[3].Add(0xFFFF);
            }
            entries.Add(new Entry(text, levels.Select(l => l.ToArray()).ToArray()));
        }
        return entries;
    }

    private static int CompareWeights(Entry a, Entry b, int through)
    {
        for (int i = 0; i < through; i++)
            if (a.Levels[i].AsSpan().SequenceCompareTo(b.Levels[i]) is var c and not 0) return c;
        return 0;
    }

    private static int Hex(string s) => int.Parse(s, NumberStyles.HexNumber, CultureInfo.InvariantCulture);

    private static string Show(string s) => string.Join(" ", s.EnumerateRunes().Select(r => $"U+{r.Value:X4}"));
}
