// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>ONE TOKEN PER RESERVED WORD</b> and the §2023:13.18.40.3 SR7 separator-period rule —
/// the two places where the lexer must keep a distinction the standard draws.
/// <para>The lexer folded ZERO/ZEROS/ZEROES (and each figurative singular/plural pair) into one token, so every
/// general format that prints ONE of them as a keyword (§2023:5.2.2) — BLANK WHEN ZERO (§2023:13.18.8.2), the sign
/// condition's ZERO (§2023:8.8.4.7.2), OPTIONS INITIALIZE's BINARY ZEROES / HIGH-VALUES / LOW-VALUES / SPACES
/// (§2023:11.9.10.2) — accepted every spelling. The spellings are now distinct tokens and their interchangeability is
/// written ONCE, in the grammar's figurative-word rules; these tests keep that shape from regrowing and prove the
/// refusal is live in both directions (a gate that can only go green is not evidence).</para>
/// </summary>
public sealed class KeywordSpellingDriftTests
{
    /// <summary>⛔ THE DRIFT GATE, derived from the spec tables and the LEXER ITSELF: no two §2023:8.9 ∪ §2023:8.10 words
    /// share a token type, except PIC / PICTURE — the one pair the standard makes equivalent everywhere it is
    /// written (§2023:13.18.40.3 SR5 "PIC is an abbreviation for PICTURE"). A lexer rule that folds two reserved words
    /// again lands here, naming the words.</summary>
    [Fact]
    public void NoTwoReservedWords_ShareATokenType_ExceptPicAndPicture()
    {
        var byType = new Dictionary<int, List<string>>();
        foreach (string w in CobolWordsReachDriftTests.SpecWords())
            if (CobolKeywordTokens.TryTokenType(w, out int t) && t != CobolKeywordTokens.IdentifierType)
                (byType.TryGetValue(t, out var l) ? l : byType[t] = []).Add(w.ToUpperInvariant());
        Assert.True(byType.Count > 400, $"only {byType.Count} keyword token types reached — the probe broke");

        var folded = byType.Values.Where(ws => ws.Count > 1)
            .Select(ws => string.Join("/", ws.Order(StringComparer.Ordinal))).Order(StringComparer.Ordinal).ToList();
        Assert.Equal(["PIC/PICTURE"], folded);
    }

    /// <summary>The interchangeability is written ONCE per family — the FIRST set of its grammar rule is exactly
    /// the §2023:8.3.3.6.2 alternatives. The error strategy's COBOL2418 arm reads the families from here, so a
    /// family rule that lost a spelling would silently stop naming it.</summary>
    [Fact]
    public void FigurativeWordRules_AreTheSpecFamilies()
    {
        var families = ParserGrammarFacts.FigurativeFamilies
            .Select(f => string.Join("|", f.ToIntegerList().Select(t => CobolLexer.DefaultVocabulary.GetLiteralName(t)!.Trim('\''))
                .Order(StringComparer.Ordinal)))
            .ToList();
        Assert.Equal(["ZERO|ZEROES|ZEROS", "SPACE|SPACES", "HIGH-VALUE|HIGH-VALUES", "LOW-VALUE|LOW-VALUES", "QUOTE|QUOTES"],
            families);
    }

    public static TheoryData<string, string, string> KeywordPositions => new()
    {
        // position, written, expected diagnostic ("" = compiles)
        { "BLANK WHEN ZERO", "01 B PIC 9(3) BLANK WHEN ZERO.", "" },
        { "BLANK ZERO", "01 B PIC 9(3) BLANK ZERO.", "" },
        { "BLANK WHEN ZEROS", "01 B PIC 9(3) BLANK WHEN ZEROS.", "COBOL2418" },
        { "BLANK ZEROES", "01 B PIC 9(3) BLANK ZEROES.", "COBOL2418" },
    };

    /// <summary>Both directions at the data-division keyword position: the printed spelling compiles (with and
    /// without the optional WHEN), a sibling spelling is refused BY NAME rather than as a bare syntax error.</summary>
    [Theory]
    [MemberData(nameof(KeywordPositions))]
    public void BlankWhenZero_AdmitsOnlyThePrintedSpelling(string _, string entry, string expected)
    {
        var (ok, errors) = Compile($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. KSD1.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   {entry}
                   PROCEDURE DIVISION.
                       MOVE 0 TO B
                       STOP RUN.
            """, 2023);
        if (expected.Length == 0) Assert.True(ok, string.Join("\n", errors));
        else Assert.Contains(errors, e => e.ToString().Contains(expected, StringComparison.Ordinal));
    }

    /// <summary>The procedure-division keyword position, where ANTLR's fallback reports the failure at the IS /
    /// NOT before the word, or at the word with no ZERO in the expected set — the COBOL2418 sign arm must name
    /// the misspelled keyword in both shapes; the relation spelled with the figurative constant still compiles.</summary>
    [Theory]
    [InlineData("N IS ZERO", "")]
    [InlineData("N IS NOT ZERO", "")]
    [InlineData("N = ZEROS", "")]
    [InlineData("N NOT = ZEROES", "")]
    [InlineData("N IS ZEROS", "COBOL2418")]
    [InlineData("N IS NOT ZEROES", "COBOL2418")]
    [InlineData("N NOT ZEROS", "COBOL2418")]
    public void SignCondition_AdmitsOnlyZero(string condition, string expected)
    {
        var (ok, errors) = Compile($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. KSD2.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 N PIC S9(3) VALUE 0.
                   PROCEDURE DIVISION.
                       IF {condition} DISPLAY "Y" END-IF
                       STOP RUN.
            """, 2023);
        if (expected.Length == 0) Assert.True(ok, string.Join("\n", errors));
        else Assert.Contains(errors, e => e.ToString().Contains(expected, StringComparison.Ordinal));
    }

    /// <summary>§2023:13.18.40.3 SR7 in both directions: a trailing ',' or '.' followed immediately
    /// by the separator period is legal wherever the clause sits last; followed by a separator comma or
    /// semicolon it is refused — the ',' arm AND the '.' arm, which the refutation had called structural.</summary>
    [Theory]
    [InlineData("01 W PIC 999,.", "")]
    [InlineData("01 W PIC 999..", "")]
    [InlineData("01 W USAGE DISPLAY PIC 999,.", "")]
    [InlineData("01 W PIC 999, VALUE ZERO.", "")]
    [InlineData("01 W PIC 999,, USAGE DISPLAY.", "COBOL2419")]
    [InlineData("01 W PIC 999,; VALUE ZERO.", "COBOL2419")]
    [InlineData("01 W PIC 999., VALUE ZERO.", "COBOL2419")]
    [InlineData("01 W PIC 999.; VALUE ZERO.", "COBOL2419")]
    // Of a run of periods the last is the separator period: 99.. and 99... are strings with two and three symbols '.'.
    [InlineData("01 W PIC 99...", "the symbol '.' appears 2 times")]
    [InlineData("01 W PIC 99....", "the symbol '.' appears 3 times")]
    // A ';' no space follows is no separator but a character of the string, and no picture symbol.
    [InlineData("01 W PIC 99; VALUE ZERO.", "")]
    [InlineData("01 W PIC 99;.", "COBOL0808")]
    public void PictureTrailingSymbol_IsFollowedByTheSeparatorPeriod(string entry, string expected)
    {
        var (ok, errors) = Compile($"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. KSD3.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   {entry}
                   PROCEDURE DIVISION.
                       STOP RUN.
            """, 2023);
        if (expected.Length == 0) Assert.True(ok, string.Join("\n", errors));
        else Assert.Contains(errors, e => e.ToString().Contains(expected, StringComparison.Ordinal));
    }

    private static (bool Ok, IReadOnlyList<Diagnostic> Errors) Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Ksd_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return (r.Success, r.Success ? [] : [.. r.Diagnostics.Errors()]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
