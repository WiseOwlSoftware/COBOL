// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a replacing action may make of a word (<see cref="ReplacedWords"/>): §2023:7.2.3.4 GR9 and §2023:7.2.4.4 GR8 replace a
/// whole text-word, or the LEADING or TRAILING part of one.</summary>
public sealed class ReplacedWordsTests
{
    private static Replacement Operand(string from, string to, ReplaceKind kind) =>
        new(TextWordScanner.MatchWords(from, true), MappedText.Identity(to, "r.cob"), ToIsPseudoText: true, kind);

    private static bool MayBecomeThePhrase(string word, params Replacement[] operands) =>
        new ReplacedWords(operands, EditionInfo.Of(2023, false)).MayBecome(word, w => w.Equals("END-PERFORM", StringComparison.OrdinalIgnoreCase));

    [Fact]
    public void AWordNoOperandNames_StaysWhatItIs()
    {
        Assert.False(MayBecomeThePhrase("ENDPERF"));
        Assert.False(MayBecomeThePhrase("OTHER", Operand("ENDPERF", "END-PERFORM", ReplaceKind.Whole)));
    }

    [Theory]
    [InlineData("endperf")]
    [InlineData("ENDPERF")]
    public void AWholeWord_InAnyCase(string word) =>
        Assert.True(MayBecomeThePhrase(word, Operand("ENDPERF", "CONTINUE END-PERFORM", ReplaceKind.Whole)));

    [Fact]
    public void TheFirstWordOfPseudoTextOfSeveral()
    {
        var operand = Operand("CLOSE THAT ONE", "END-PERFORM", ReplaceKind.Whole);
        Assert.True(MayBecomeThePhrase("CLOSE", operand));
        Assert.False(MayBecomeThePhrase("THAT", operand));
    }

    [Fact]
    public void APartOfAWord()
    {
        Assert.True(MayBecomeThePhrase("FIN-PERFORM", Operand("FIN", "END", ReplaceKind.Leading)));
        Assert.True(MayBecomeThePhrase("END-BOUCLE", Operand("BOUCLE", "PERFORM", ReplaceKind.Trailing)));
        Assert.False(MayBecomeThePhrase("FIN-PERFORM", Operand("FIN", "END", ReplaceKind.Trailing)));
    }

    /// <summary>COPY REPLACING writes a word that a REPLACE statement replaces again; two operands that write each other's word end.</summary>
    [Fact]
    public void AWordReplacedAgain()
    {
        Assert.True(MayBecomeThePhrase("A1", Operand("ENDPERF", "END-PERFORM", ReplaceKind.Whole), Operand("A1", "ENDPERF", ReplaceKind.Whole)));
        Assert.False(MayBecomeThePhrase("A1", Operand("A1", "B1", ReplaceKind.Whole), Operand("B1", "A1", ReplaceKind.Whole)));
    }
}
