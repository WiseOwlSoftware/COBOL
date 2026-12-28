// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The match a replacing action takes at each text-word: the first operand, in the order they are written, that matches the text there (§2023:7.2.3.4 GR9d, §2023:7.2.4.4 GR8d), asked here of
/// each operand one after the other, against the scan that compares a word of the text once.
/// </summary>
public sealed class ReplacementScanTests
{
    private static List<TextWord> Words(IEnumerable<string> words) => [.. TextWordScanner.Scan(string.Join(' ', words), directiveLines: true).Where(w => !w.IsSpaceForMatching)];

    private static ReplacementSet Set(IEnumerable<List<TextWord>> operands) =>
        ReplacementSet.Of([.. operands.Select(from => new Replacement(from, MappedText.Identity("", ""), true, ReplaceKind.Whole, null))]);

    /// <summary>Texts and operands of a few words, so that operands repeat, begin, end and contain each other and nearly match all the time.</summary>
    [Fact]
    public void TheScan_TakesTheFirstOperandThatMatches()
    {
        string[] alphabet = ["A", "B", "a", "\"q\"", "'q'"];
        int matched = 0;
        for (int seed = 1; seed <= 1500; seed++)
        {
            var random = new Random(seed);
            int letters = random.Next(1, alphabet.Length + 1), longest = random.Next(2, 30);
            List<TextWord> Text(int length) => Words(Enumerable.Range(0, length).Select(_ => alphabet[random.Next(random.Next(1, letters + 1))]));
            var operands = Enumerable.Range(0, random.Next(1, 7)).Select(_ => Text(random.Next(1, longest))).ToList();
            var words = Text(random.Next(1, 300));
            var barred = words.Where(_ => random.Next(40) == 0).Select(w => w.Start).ToHashSet();
            var scan = Set(operands).Over(words, barred.Contains);
            for (int at = 0; at < words.Count;)
            {
                var first = operands.FirstOrDefault(o => at + o.Count <= words.Count
                    && Enumerable.Range(0, o.Count).All(k => !barred.Contains(words[at + k].Start) && words[at + k].MatchesForReplacing(o[k])));
                var found = scan.At(at)?.Pair.From;
                Assert.True(ReferenceEquals(first, found) || first is not null && found is not null && first.Zip(found).All(p => p.First.MatchesForReplacing(p.Second)) && first.Count == found.Count,
                    $"seed {seed}, word {at}");
                at += found is null ? 1 : random.Next(4) == 0 ? 1 : found.Count;   // a caller may go on inside the match too
                if (found is not null) matched++;
            }
        }
        Assert.True(matched > 10_000);
    }

    /// <summary>A text of 8,000 words that an operand of 4,000 nearly matches at every one of its first words: each word is compared about once in the text, and no more than the operand is
    /// long before the scan knows the operand's inside. Compared from every word anew it would be 16 million.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void AnOperandThatNearlyMatchesEverywhere_CostsTheTextAndTheOperand(bool alsoAWord)
    {
        var operand = Words(Enumerable.Repeat("A", 4000).Append("Z"));
        var words = Words(Enumerable.Repeat("A", 8000));
        var scan = Set(alsoAWord ? [operand, Words(["A"])] : [operand]).Over(words, null);
        for (int at = 0; at < words.Count; at++) Assert.Equal(alsoAWord, scan.At(at) is not null);
        Assert.InRange(scan.Compared, 8000, 40_000);
    }
}
