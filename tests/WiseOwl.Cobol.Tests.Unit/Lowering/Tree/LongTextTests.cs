// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>Long text in the tree (kb/Work PB8240; <see cref="LongText"/>): the pieces a long constant is cut into are its characters, its runs are found, and a program whose text no assembly holds
/// is refused with the compiler's own diagnostic by every back end. What a program with long repeated text does is the conformance suite's (<c>pb8240_*</c>).</summary>
public sealed class LongTextTests
{
    private static string Joined(IEnumerable<LongText.Piece> pieces) => string.Concat(pieces.Select(p => CobolString.Repeat(p.Unit, p.Count)));

    /// <summary>Text that repeats nothing: numbers of five digits, each different.</summary>
    private static string Different(int from, int count) => string.Concat(Enumerable.Range(from, count).Select(i => (10000 + i).ToString(System.Globalization.CultureInfo.InvariantCulture)));

    public static TheoryData<string, string, int> Texts() => new()
    {
        // name, text, the most characters its pieces may write
        { "one character", new string('Q', 100_000), 1 },
        { "three characters, the last repetition cut", CobolString.FigToWidth("QRS", 100_000), 4 },
        { "a run between two texts", "HEAD" + new string(' ', 50_000) + "TAIL", 9 },
        { "runs of different units", CobolString.FigToWidth("AB", 20_000) + CobolString.FigToWidth("XYZ", 20_001) + new string('0', 5_000), 6 },
        { "a unit longer than a page", CobolString.FigToWidth(Different(0, 1_600), 200_000), 16_000 },
        { "a unit with a run inside it", CobolString.FigToWidth("A" + new string(' ', 60) + "B", 100_000), 124 },
        { "text that repeats nothing", Different(0, 5_000), 25_000 },
        { "short", "SHORT", 5 },
        { "empty", "", 0 },
    };

    [Theory]
    [MemberData(nameof(Texts))]
    public void ThePieces_AreTheText_AndARunIsWrittenOnce(string name, string text, int mostWritten)
    {
        var pieces = LongText.Pieces(text);
        Assert.Equal(text, Joined(pieces));
        Assert.True(pieces.Sum(p => p.Unit.Length) <= mostWritten, $"{name}: {pieces.Sum(p => p.Unit.Length)} characters written");
    }

    [Theory]
    [InlineData("csharp", 85, "\u00a71985:I.1.7")]
    [InlineData("srm", 2014, "\u00a72014:3.5")]
    [InlineData("cecil", 2023, "\u00a72023:4.5")]
    public void ATextNoAssemblyHolds_IsRefusedWithTheCompilersOwnDiagnostic(string backEnd, int edition, string rule)
    {
        // 56,000 different literals of 154 characters (the oldest edition's literal holds 160): 8,624,000 characters, more than 16 MB.
        var source = new StringBuilder("IDENTIFICATION DIVISION.\nPROGRAM-ID. BIGTEXT.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 W PIC X(160).\nPROCEDURE DIVISION.\nMAIN-P.\n");
        for (int literal = 0, number = 1_000_000; literal < 56_000; literal++)
        {
            source.Append("MOVE \"");
            for (int k = 0; k < 22; k++) source.Append(number++);
            source.Append("\" TO W.\n");
        }
        source.Append("STOP RUN.\n");
        string directory = ScratchDirectory.Create("longtext-");
        try
        {
            string path = Path.Combine(directory, "bigtext.cob"), dll = Path.Combine(directory, "bigtext.dll");
            File.WriteAllText(path, source.ToString());
            CodeGenBackend back = backEnd switch { "srm" => new SrmBackend(), "cecil" => new CecilBackend(), _ => new RoslynBackend() };
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), dll, SourceFormat: InitialReferenceFormat.Free), back);
            Assert.Equal(CompilerDriver.Outcome.BindError, result.Status);
            var error = Assert.Single(result.Diagnostics.Errors());
            Assert.Equal("COBOL9740", error.Code);
            Assert.Contains(rule, error.ToString(), StringComparison.Ordinal);
            Assert.False(File.Exists(dll));
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}
