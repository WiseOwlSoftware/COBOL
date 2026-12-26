// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A COPY in the REPLACING phrase of a COPY statement: one that begins a COPY statement breaks §1985:XII.2.3 SR7,
/// §2002:7.1.2.2 SR1, §2014:7.2.2.2 SR1 and §2023:7.2.3.3 SR1 ("a COPY statement shall not appear within a COPY statement",
/// COBOL2451), and one that stands as an operand breaks the rule of word-1 and word-2 (§1985:XII.2.3 SR6, §2002:7.1.2.2 SR10,
/// §2014:7.2.2.2 SR10, COBOL7006) while the edition has word operands, and is a removed operand form at 2023 (COBOL0902).
/// Every case states all the diagnostics of the statement; <c>^</c> in a source marks the place of each, in order.
/// </summary>
public sealed class CopyWithinReplacingPhraseTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB9609_");

    public CopyWithinReplacingPhraseTests()
    {
        File.WriteAllText(Path.Combine(_dir, "outer.cpy"), "01 AA PIC X.\n");
        File.WriteAllText(Path.Combine(_dir, "inner.cpy"), "01 ZZ PIC X.\n");
        File.WriteAllText(Path.Combine(_dir, "pair.cpy"), "==AA== BY ==BB==\n");
    }

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private (string Text, DiagnosticBag Bag) Run(string source, int edition, bool permissive = false)
    {
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([_dir], bag, dialectLevel: edition, permissive: permissive);
        string text = ConditionalCompilationProcessor.ProcessWithCopy(source, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, diagnostics: bag, sourcePath: "t.cob", dialectLevel: edition);
        return (text, bag);
    }

    /// <summary>The source without its marks, and each expected code at the place of its mark (0-based line and column).</summary>
    private static (string Source, string Expected) Marked(string marked, params string[] codes)
    {
        string[] parts = marked.Split('^');
        Assert.Equal(codes.Length, parts.Length - 1);
        var expected = new List<string>();
        string before = "";
        for (int i = 0; i < codes.Length; i++)
        {
            before += parts[i];
            expected.Add($"{codes[i]}@{before.Count(ch => ch == '\n')}:{before.Length - (before.LastIndexOf('\n') + 1)}");
        }
        return (before + parts[^1], string.Join(" ", expected));
    }

    private static string Found(DiagnosticBag bag)
        => string.Join(" ", bag.Diagnostics.Select(d => $"{d.Code}@{d.Location!.Value.Line}:{d.Location!.Value.Column}"));

    /// <summary>Every place of the REPLACING phrase where a COPY statement can begin.</summary>
    public static TheoryData<string> NestedStatements =>
    [
        "COPY outer REPLACING ^COPY inner.\n",
        "COPY outer REPLACING ^COPY inner BY ==BB==.\n",
        "COPY outer REPLACING ==AA== BY ^COPY inner.\n",
        "COPY outer REPLACING ==AA== BY ^COPY inner OF lib.\n",
        "COPY outer REPLACING ==AA== BY ^COPY inner ==CC== BY ==DD==.\n",
        "COPY outer REPLACING ==AA== BY ^COPY inner REPLACING ==CC== BY ==DD==.\n",
        "COPY outer REPLACING ==AA== BY ==BB== ^COPY inner.\n",
        "COPY outer REPLACING ==AA== BY ==BB==, ^COPY inner.\n",
        "COPY outer REPLACING ==AA== BY ==BB==\n    ^COPY inner.\n",
        "COPY outer REPLACING ==AA== ^COPY inner.\n",
        "COPY outer REPLACING LEADING ^COPY inner.\n",
        "COPY outer REPLACING TRAILING ^COPY inner BY ==BB==.\n",
        "COPY outer REPLACING ==AA== BY ==BB== LEADING ^COPY inner.\n",
        "COPY outer REPLACING ==AA== BY ==^COPY inner.==.\n",
    ];

    [Theory]
    [MemberData(nameof(NestedStatements))]
    public void CopyStatementInTheReplacingPhrase_IsOneCobol2451(string marked)
    {
        var (source, expected) = Marked(marked, "COBOL2451");
        foreach (int edition in (int[])[85, 2002, 2014, 2023])
        {
            var (_, bag) = Run(source + "01 OWN PIC X.\n", edition);
            Assert.Equal($"{edition}: {expected}", $"{edition}: {Found(bag)}");
            string rule = edition switch
            {
                85 => "§1985:XII.2.3 SR7", 2002 => "§2002:7.1.2.2 SR1", 2014 => "§2014:7.2.2.2 SR1", _ => "§2023:7.2.3.3 SR1",
            };
            var only = Assert.Single(bag.Diagnostics);
            Assert.True(only.IsError);
            Assert.Contains(rule, only.Message);
        }
    }

    [Theory] // The phrase is 2002's, so 85 refuses it as well.
    [InlineData("COPY outer REPLACING LEADING ==A== BY ^COPY inner.\n")]
    [InlineData("COPY outer REPLACING TRAILING ==A== ^COPY inner.\n")]
    public void CopyStatementInAPartialWordPhrase_IsOneCobol2451(string marked)
    {
        var (source, expected) = Marked(marked, "COBOL2451");
        foreach (int edition in (int[])[2002, 2014, 2023])
            Assert.Equal($"{edition}: {expected}", $"{edition}: {Found(Run(source, edition).Bag)}");
        Assert.Equal(["COBOL0900", "COBOL2451"], Run(source, 85).Bag.Diagnostics.Select(d => d.Code));
    }

    [Theory] // The word COPY where the format has word-1 (BY follows) or word-2 (the period or another pair follows).
    [InlineData("COPY outer REPLACING ^COPY BY ==BB==.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ==BB== ^COPY BY ==CC==.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ^COPY.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ^COPY ==CC== BY ==DD==.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ^COPY CC BY ==DD==.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ^COPY \"CC\" BY ==DD==.\n")]
    [InlineData("COPY outer REPLACING ==AA== BY ^COPY LEADING ==C== BY ==D==.\n", 2002)]
    public void CopyWordAsAnOperand_IsOneCobol7006(string marked, int from = 85)
    {
        var (source, expected) = Marked(marked, "COBOL7006");
        foreach (int edition in ((int[])[85, 2002, 2014]).Where(e => e >= from))
            Assert.Equal($"{edition}: {expected}", $"{edition}: {Found(Run(source, edition).Bag)}");
        Assert.Equal(expected.Replace("COBOL7006", "COBOL0902"), Found(Run(source, 2023).Bag));
        Assert.Contains(Run(source, 2023, permissive: true).Bag.Diagnostics, d => d.Code == "COBOL7006" && d.IsError);
    }

    [Theory] // §2023:7.2.4.3 has no rule against a COPY statement in a REPLACE statement: step 1 of text manipulation puts the
             // library text there before the REPLACE statement is read (§1985:XII.3.4 GR4; §2023:7.2.1).
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void CopyStatementInAReplaceStatement_SuppliesItsOperands(int edition)
    {
        var (text, bag) = Run("REPLACE COPY pair. ==CC== BY ==DD==.\n01 AA PIC X.\n01 CC PIC X.\n", edition);
        Assert.Equal("", Found(bag));
        Assert.Contains("01 BB PIC X.", text);
        Assert.Contains("01 DD PIC X.", text);
    }
}
