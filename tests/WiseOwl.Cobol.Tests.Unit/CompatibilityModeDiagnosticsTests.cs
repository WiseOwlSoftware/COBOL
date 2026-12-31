// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What <c>--compat gnucobol</c> reports: each fault once, by the message that is true of it (docs/conformance/3.14). What an accepted program does is
/// the conformance suite's, in the cases <c>compat-*</c>.</summary>
public sealed class CompatibilityModeDiagnosticsTests
{
    private const string Files = """
        identification division.
        program-id. cmd1.
        environment division.
        input-output section.
        file-control.
            select f assign to "f.dat" organization line sequential.
            select g assign to "g.dat".
        """;

    private const string Records = """
        data division.
        file section.
        fd f. 01 fr pic x.
        fd g. 01 gr pic x.
        procedure division.
        main-p.
            stop run.
        """;

    private static List<string> Codes(string source, CompatibilityMode mode = CompatibilityMode.GnuCobol)
    {
        string dir = ScratchDirectory.Create("cobol-compat-");
        try
        {
            string path = Path.Combine(dir, "p.cob");
            File.WriteAllText(path, source);
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023, compatibility: mode), Path.Combine(dir, "p.dll"),
                SourceFormat: WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Free), new RoslynBackend());
            return [.. result.Diagnostics.Select(d => $"{(d.IsError ? 'E' : 'W')} {d.Code}")];
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The I-O-CONTROL paragraph prints a period after its header and one after its clauses, so a paragraph without clauses may have both (§2023:12.4.6.2). One more is surplus.</summary>
    [Theory]
    [InlineData("i-o-control. .", null)]
    [InlineData("i-o-control. apply commit on g. .", null)]
    [InlineData("i-o-control. same area f g. . .", "W COBOL3407")]
    public void ThePeriodsOfIOControl_AreCountedByItsFormat(string paragraph, string? warning) =>
        Assert.Equal(warning is null ? [] : [warning], Codes(Files + "\n" + paragraph + "\n" + Records));

    /// <summary>A RECORD CONTAINS clause with no effect is not measured against the records.</summary>
    [Fact]
    public void RecordContainsOfALineSequentialFile_IsReportedOnce() =>
        Assert.Equal(["W COBOL2605"], Codes(Files + "\n" + Records.Replace("fd f. 01 fr pic x.", "fd f record contains 3. 01 fr pic x(8).")));

    /// <summary>A literal is no word, so the rule for reserved words has nothing to say of it.</summary>
    [Fact]
    public void AProgramNameLiteral_IsNotJudgedAsAWord() =>
        Assert.Equal(["W COBOL3147", "W COBOL3147"], Codes("identification division.\nprogram-id. \"stop\".\nprocedure division.\nmain-p.\n    display \"a\".\nend program \"stop\"."));

    /// <summary>What has no reading as a value is refused, by one message and without the words of acceptance.</summary>
    [Theory]
    [InlineData("\"Z\"", "E COBOL9500")]
    [InlineData("x", "E COBOL9500")]
    [InlineData("function upper-case(x)", "E COBOL9500")]
    [InlineData("n + 1", "E COBOL9500")]
    [InlineData("n", "W COBOL9500")]
    [InlineData("function length(x)", "W COBOL9500")]
    [InlineData("zero", "W COBOL9500")]
    public void AnArgumentByValue_IsAcceptedOrRefusedOnce(string argument, string diagnosis) =>
        Assert.Equal([diagnosis], Codes("identification division.\nprogram-id. cmd2.\ndata division.\nworking-storage section.\n01 x pic x.\n01 n pic 9.\n"
            + $"procedure division.\nmain-p.\n    call \"sub\" using by value {argument}\n    stop run.\n"));

    /// <summary>The mode reads no statement into an empty PERFORM, so a fault of the statement names what the program has.</summary>
    [Fact]
    public void AFaultInAnEmptyPerform_NamesNoWordTheProgramDoesNotHave()
    {
        string dir = ScratchDirectory.Create("cobol-compat-");
        try
        {
            string path = Path.Combine(dir, "p.cob");
            File.WriteAllText(path, "identification division.\nprogram-id. cmd3.\nprocedure division.\nmain-p.\n    perform with test after end-perform\n    stop run.\n");
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023, compatibility: CompatibilityMode.GnuCobol), Path.Combine(dir, "p.dll"),
                SourceFormat: WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Free), new RoslynBackend());
            Assert.NotEmpty(result.Diagnostics.Errors());
            Assert.All(result.Diagnostics, d => Assert.DoesNotContain("continue", d.Message, StringComparison.OrdinalIgnoreCase));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A record of a file that is a table has no reading (a WRITE could not say which element), and nothing follows from the refusal.</summary>
    [Fact]
    public void ATableAsARecord_IsRefused() =>
        Assert.All(Codes(Files + "\n" + Records.Replace("01 fr pic x.", "01 fr pic x occurs 3.")), c => Assert.Equal("E COBOL2404", c));

    /// <summary>The mode sets the default of <c>--sign-encoding</c>, and the option wins over it (Annex A.1 item 177).</summary>
    [Theory]
    [InlineData(CompatibilityMode.None, null, SignEncoding.Ibm)]
    [InlineData(CompatibilityMode.GnuCobol, null, SignEncoding.Ascii)]
    [InlineData(CompatibilityMode.GnuCobol, SignEncoding.Ibm, SignEncoding.Ibm)]
    [InlineData(CompatibilityMode.None, SignEncoding.Ascii, SignEncoding.Ascii)]
    public void TheModeSetsTheDefaultOfTheSignEncoding(CompatibilityMode mode, SignEncoding? asked, SignEncoding inForce) =>
        Assert.Equal(inForce, new CompilerDriver.Options("p.cob", EditionInfo.Of(2023, compatibility: mode), SignEncoding: asked).SignEncodingInForce());
}
