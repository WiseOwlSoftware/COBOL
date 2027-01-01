// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE §2023:4.2.10 REGISTER OF NONSTANDARD EXTENSIONS IS ONE TABLE, AND EVERYTHING THAT SAYS WHAT AN EXTENSION IS READS
/// IT. ISO/IEC 1989:2023 §2023:4.2.10 owes the user three things — documentation that identifies the
/// extensions for which support is claimed and specifies the reserved words added for them, and a compile-time
/// warning mechanism that flags only syntactically distinguishable ones — and
/// <see cref="NonstandardExtensionRegister"/> is where they are answered. This class keeps the places that speak of an
/// extension from drifting apart: the reserved-word table (<c>cobol-words.json</c> <c>extensionReserved</c>); the usage
/// funnel, which finds a vendor spelling BY ROW and flags it; and the grammar's <c>usageKeyword</c> alternatives.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class NonstandardExtensionRegisterDriftTests
{
    private static NonstandardExtension[] Rows => [.. NonstandardExtensionRegister.Entries];

    /// <summary>§2023:4.2.10: "documentation … shall specify any reserved words added for nonstandard extensions" — the
    /// words the lexer reserves on an extension's account (<c>cobol-words.json</c> <c>extensionReserved</c>) are
    /// exactly the words the register's rows carry, each on one row.</summary>
    [Fact]
    public void TheReservedWordsOfTheRows_AreTheLexersExtensionReservedTable()
    {
        using var doc = JsonDocument.Parse(File.ReadAllText(TestRepo.VersionMatrix("cobol-words.json")));
        var table = doc.RootElement.GetProperty("extensionReserved").EnumerateArray()
            .Select(e => e.GetProperty("word").GetString()!).ToList();
        var carried = Rows.SelectMany(r => r.ReservedWords).ToList();
        Assert.Equal(carried.Count, carried.Distinct(StringComparer.Ordinal).Count());
        Assert.True(table.ToHashSet(StringComparer.Ordinal).SetEquals(carried),
            $"extensionReserved [{string.Join(",", table.Order())}] != the register's ReservedWords [{string.Join(",", carried.Order())}]");
    }

    /// <summary>The fourth consumer: <c>&gt;&gt;COBOL-WORDS</c>'s SR3 and SR4 ask the register whether a word
    /// is reserved for an extension, by the keyword fold (basic letters only), so every row's every reserved word answers
    /// yes in any case, and a word written with an extended letter (U+0130 in COMP-İ) or a user word answers no.</summary>
    [Fact]
    public void EveryReservedWordOfAnyRow_IsReservedForTheDirectivesCategoryRules()
    {
        foreach (var word in Rows.SelectMany(r => r.ReservedWords))
        {
            Assert.True(NonstandardExtensionRegister.ReservesWord(word), word);
            Assert.True(NonstandardExtensionRegister.ReservesWord(word.ToLowerInvariant()), word);
        }
        Assert.False(NonstandardExtensionRegister.ReservesWord("JSÖN"));
        Assert.False(NonstandardExtensionRegister.ReservesWord("ZQXWORD"));
        Assert.False(NonstandardExtensionRegister.ReservesWord("MOVE"));   // a standard word: §2023:8.9's, not an extension's
    }

    /// <summary>The usage funnel (<c>UsageKeywords.ParseUsage</c>) recognizes a vendor spelling BY ROW, so a row's
    /// every spelling is flagged under <c>--flag-extensions</c> and none is flagged without it — adding a spelling to
    /// a row needs no edit at the funnel.</summary>
    [Fact]
    public void EveryUsageSpelling_IsFlaggedByTheOneUsageFunnel_OnlyWhenAsked()
    {
        foreach (var row in Rows.Where(r => r.Spellings.Count > 0))
            foreach (string spelling in row.Spellings)
            {
                var on = new EditionContext(EditionInfo.Of(2023)) { FlagExtensions = true };
                UsageKeywords.ParseUsage(spelling, on, "data item 'T'");
                Assert.True(on.Warnings.Any(w => w.Contains("COBOL2894") && w.Contains(spelling)),
                    $"{spelling} ({row.Id}) was not flagged: [{string.Join(" | ", on.Warnings)}]");
                var off = new EditionContext(EditionInfo.Of(2023));
                UsageKeywords.ParseUsage(spelling, off, "data item 'T'");
                Assert.Empty(off.Warnings);
            }
    }

    /// <summary>The other direction: a vendor usage word the GRAMMAR accepts (<c>COMP_n</c> / <c>COMPUTATIONAL_n</c>
    /// alternatives of <c>usageKeyword</c>) that no row spells is an extension compiled in silence — the defect this
    /// register exists to end.</summary>
    [Fact]
    public void EveryVendorUsageTokenTheGrammarAccepts_IsASpellingOfARow()
    {
        string g4 = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar", "Core", "CobolData.g4"));
        var rule = Regex.Match(g4, @"usageKeyword\r?\n\s*:(.*?)\r?\n\s*;\s*\r?\n", RegexOptions.Singleline);
        Assert.True(rule.Success, "CobolData.g4 lost its usageKeyword rule");
        var vendor = Regex.Matches(rule.Groups[1].Value, @"\b(COMP(?:UTATIONAL)?_\d)\b")
            .Select(m => m.Groups[1].Value.Replace('_', '-')).ToHashSet(StringComparer.Ordinal);
        // A spelling without a reserved word is no token: it becomes COMP-5's where a usage stands (VendorWordRewriter).
        var spelled = Rows.SelectMany(r => r.Spellings).Except(NonstandardExtensionRegister.ContextualUsages).ToHashSet(StringComparer.Ordinal);
        Assert.NotEmpty(vendor);
        Assert.True(vendor.SetEquals(spelled),
            $"usageKeyword vendor tokens [{string.Join(",", vendor.Order())}] != register Spellings [{string.Join(",", spelled.Order())}]");
    }

    [Fact]
    public void ARowThatIsNotFlaggable_IsRefusedBytheSeam_NotSilentlyIgnored()
    {
        var ed = new EditionContext(EditionInfo.Of(2023)) { FlagExtensions = true };
        foreach (string id in new[] { ExtensionIds.SourceFormatAuto, ExtensionIds.VendorStatementWords })
            Assert.Throws<InvalidOperationException>(() => ed.Extension(id, "x"));
        Assert.Throws<ArgumentException>(() => ed.Extension("no-such-extension", "x"));
        Assert.Empty(ed.Warnings);
    }
}
