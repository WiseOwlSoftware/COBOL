// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Listing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A file the host does not let the compiler read, or a path that names no file, is a message with the file's name, whoever reads it, and ends
/// no other entry of a batch. What makes a file unreadable here is another opening of it that shares nothing: every host refuses the second one.
/// </summary>
public sealed class UnusableFileTests : WiseOwlCobolTestBase
{
    private const string Good = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. UNUSABLE.\n       PROCEDURE DIVISION.\n       MAIN-P.\n           STOP RUN.\n";

    private string Write(string name, string text)
    {
        string path = Path.Combine(TempDir, name);
        File.WriteAllText(path, text);
        return path;
    }

    private static FileStream Held(string path) => new(path, FileMode.Open, FileAccess.ReadWrite, FileShare.None);

    private CompilerDriver.Result Compile(string source, Func<CompilerDriver.Options, CompilerDriver.Options>? with = null)
    {
        var options = new CompilerDriver.Options(source, EditionInfo.Latest, Path.Combine(TempDir, "out", "u.dll"), CopyPaths: [TempDir]);
        return CompilerDriver.Compile(with is null ? options : with(options), new RoslynBackend());
    }

    [Fact]
    public void ASourceThatCannotBeRead_IsNamed()
    {
        string source = Write("held.cob", Good);
        using (Held(source))
        {
            var result = Compile(source);
            Assert.Equal(CompilerDriver.Outcome.SourceNotFound, result.Status);
            Assert.Contains($"cannot read the source file '{source}': ", Assert.Single(result.Diagnostics.Errors()).ToString(), StringComparison.Ordinal);
        }
        Assert.True(Compile(source).Success);
    }

    [Fact]
    public void AResourceOrKeyFileThatCannotBeRead_IsNamed()
    {
        string source = Write("res.cob", Good), data = Write("data.bin", "x");
        using (Held(data))
        {
            Assert.Contains($"cannot read the resource file '{data}': ",
                Assert.Single(Compile(source, o => o with { Resources = [data] }).Diagnostics.Errors()).ToString(), StringComparison.Ordinal);
            Assert.Contains($"cannot read the key file '{data}': ",
                Assert.Single(Compile(source, o => o with { KeyFile = data }).Diagnostics.Errors()).ToString(), StringComparison.Ordinal);
        }
        Assert.True(Compile(source, o => o with { Resources = [data] }).Success);
    }

    /// <summary>The library text is there, so the message says that it cannot be read, at the COPY statement.</summary>
    [Fact]
    public void ALibraryTextThatCannotBeRead_IsReportedAtItsCopyStatement()
    {
        string source = Write("cop.cob", Good.Replace("STOP RUN.", "COPY HELDTEXT.", StringComparison.Ordinal)), text = Write("HELDTEXT.cpy", "           STOP RUN.\n");
        using (Held(text))
        {
            string error = Assert.Single(Compile(source).Diagnostics.Errors()).ToString();
            Assert.Contains("cop.cob(5,17): error COBOL3620: COPY copybook 'HELDTEXT' is found but cannot be read", error, StringComparison.Ordinal);
            Assert.Contains(text, error, StringComparison.Ordinal);
        }
        Assert.True(Compile(source).Success);
    }

    /// <summary>A NUL character in the literal of a COPY statement, in the name of the text and in the name of the library, names no file.</summary>
    [Theory]
    [InlineData("COPY \"K\0x\".")]
    [InlineData("COPY \"K\" OF \"a\0b\".")]
    public void ACopyLiteralWithANulCharacter_FindsNoText(string statement)
    {
        var result = Compile(Write("nul.cob", Good.Replace("STOP RUN.", statement, StringComparison.Ordinal)));
        Assert.Equal(CompilerDriver.Outcome.FrontendError, result.Status);
        Assert.Contains(result.Diagnostics.Errors(), e => e.Code == "COBOL3620" && e.ToString().Contains("nul.cob(5,17)", StringComparison.Ordinal));
    }

    /// <summary>A path no file can have is not there, and an output cannot have it.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("a\0b")]
    public void APathNoFileCanHave_IsNoPlace(string path)
    {
        Assert.Null(CompilationInputs.FullPathOf(path));
        Assert.False(new CompilationInputs().FileExists(path));
        Assert.False(new CompilationInputs().DirectoryExists(path));
        Assert.Contains("names no file in a directory", CompilerDriver.Options.PlaceFault("--build-report", path), StringComparison.Ordinal);
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, Compile(Write("p.cob", Good), o => o with { OutputPath = path, ReferencePaths = ["none.dll"] }).Status);
    }

    [Fact]
    public void ADeviceOfWindows_IsNoPlaceForAnOutput()
    {
        if (!OperatingSystem.IsWindows()) return;
        Assert.Contains("names no file in a directory", CompilerDriver.Options.PlaceFault("--build-report", "NUL"), StringComparison.Ordinal);
    }

    /// <summary>An empty source has no line a diagnostic could be on: a fault of the command line stands at the source file.</summary>
    [Fact]
    public void ADiagnosticOfAnEmptySource_NamesTheSource()
    {
        string source = Write("empty.cob", "");
        var errors = Compile(source, o => o with { RepositoryPaths = [Path.Combine(TempDir, "nodir")] }).Diagnostics.Errors().ToList();
        Assert.Contains(errors, e => e.Code == "COBOL5970");
        Assert.All(errors, e => Assert.Contains("empty.cob(", e.ToString(), StringComparison.Ordinal));
    }

    /// <summary>An entry that cannot be read is a FAIL of its own, and the lines of the others stand in the order of the manifest. Each repeats the fields that
    /// tell two entries of one source and edition apart: HIGH-VALUE in a condition that COBOL-2023 removed is accepted under permissive only.</summary>
    [Fact]
    public void ABatch_AnswersEveryEntryInTheOrderOfItsManifest()
    {
        string good = Write("good.cob", Good), held = Write("inuse.cob", Good);
        string removed = Write("removed.cob", Good.Replace("PROCEDURE DIVISION", "AUTHOR. ME.\n       PROCEDURE DIVISION", StringComparison.Ordinal));
        var lines = new List<(string Entry, string Verdict)>();
        for (int i = 0; i < 12; i++)
            lines.AddRange([($"{good}\t2023", $"{good}\t2023\tPASS"), ($"{held}\t85", $"{held}\t85\tFAIL"), ("a\0b\t85", "a\0b\t85\tFAIL"),
                ($"{removed}\t2023\t\t0", $"{removed}\t2023\tFAIL\t\t0"), ($"{removed}\t2023\t\t1", $"{removed}\t2023\tPASS\t\t1")]);
        string manifest = Write("m.tsv", string.Concat(lines.Select(l => l.Entry + "\n")));
        var console = Console.Out;
        var printed = new StringWriter();
        using (Held(held))
        {
            try
            {
                Console.SetOut(printed);
                Assert.Equal(0, Program.RunGuarded(["check-batch", manifest], () => Program.Parse(["check-batch", manifest]).Invoke(), Console.Error));
            }
            finally { Console.SetOut(console); }
        }
        Assert.Equal(lines.Select(l => l.Verdict), printed.ToString().Split(Environment.NewLine, StringSplitOptions.RemoveEmptyEntries));
    }

    /// <summary>The value of an option is judged by the option's own rule beside --version too, and is a fault of the command line in any case, never an exception.</summary>
    [Fact]
    public void AVersionResourceThatWindowsCannotHold_IsAnErrorOfTheCommandLine()
    {
        string company = "Company=" + new string('x', 40_000);
        Assert.Contains(Program.Parse(["a.cob", "--assembly-attribute", company]).Errors, e => e.Message.Contains("too long together", StringComparison.Ordinal));
        Assert.Empty(Program.Parse(["a.cob", "--assembly-attribute", "Company=" + new string('x', 1_000)]).Errors);
    }

    /// <summary>A match of a REPLACE statement that begins in one library text and ends in a later one leaves one line that several texts share. The listing holds
    /// every line of each text, at its place, whatever the texts are: two, three, or one text copied twice.</summary>
    [Theory]
    [InlineData("LT1", "LT2")]
    [InlineData("LT1", "LT0", "LT2")]
    [InlineData("LT3", "LT3")]
    public void AMatchOverSeveralLibraryTexts_LeavesEachInTheListing(params string[] texts)
    {
        Write("LT0.cpy", "           MIDDLE-MARK\n");
        Write("LT1.cpy", "           FIRST-MARK\n");
        Write("LT2.cpy", "           LAST-MARK\n");
        Write("LT3.cpy", "           SAME-MARK\n");
        string matched = string.Join(' ', texts.Select(t => t switch { "LT0" => "MIDDLE-MARK", "LT1" => "FIRST-MARK", "LT2" => "LAST-MARK", _ => "SAME-MARK" }));
        string source = Write("list.cob", $"       IDENTIFICATION DIVISION.\n       PROGRAM-ID. LISTJOIN.\n       PROCEDURE DIVISION.\n       REPLACE =={matched}== BY ====.\n       MAIN-P.\n"
            + string.Concat(texts.Select(t => $"           COPY {t}.\n")) + "           STOP RUN.\n");
        string listing = Path.Combine(TempDir, "joined");
        var result = Compile(source, o => o with { Listing = new ListingRequest(OutputBase: listing) });
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        string text = File.ReadAllText(listing + ".lst");
        int at = 0;
        foreach (string word in texts.Select(t => t switch { "LT0" => "MIDDLE-MARK", "LT1" => "FIRST-MARK", "LT2" => "LAST-MARK", _ => "SAME-MARK" }))
        {
            at = text.IndexOf("           " + word + "\n", at + 1, StringComparison.Ordinal) is >= 0 and int found ? found
                : text.IndexOf("           " + word + "\r\n", at + 1, StringComparison.Ordinal);
            Assert.True(at > 0, $"{word} is not in its place in the listing:\n{text}");
        }
    }

    /// <summary>The expression that finds the entry of a SELECT in a CCVS source reads each character once: an entry with no period and hundreds of comments
    /// after it is not found, and the search ends.</summary>
    [Fact]
    public void ASelectEntryWithoutAPeriod_IsSearchedOnce()
    {
        string source = "       SELECT A ASSIGN TO XXXXX001\n" + string.Concat(Enumerable.Repeat("      *>   ORGANIZATION SEQUENTIAL\n", 400));
        Assert.Contains("ORGANIZATION SEQUENTIAL", NistPreprocessor.Process(MappedText.Identity(source, "n.cob"), "N1").Text, StringComparison.Ordinal);
    }
}
