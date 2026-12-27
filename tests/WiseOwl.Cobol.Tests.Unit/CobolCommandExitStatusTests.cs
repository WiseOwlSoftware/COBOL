// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The <c>cobol</c> command as a process, from its arguments to its exit status: what a build script sees. The statuses are those
/// of the manual's table (<c>docs/manual/user-guide/command-line.md</c>); the parser and the mapping of an outcome to a status are tested
/// in process elsewhere, and neither shows that the command answers with them.</summary>
public sealed class CobolCommandExitStatusTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("cobol-exit-");

    public void Dispose() => ScratchDirectory.Remove(_work);

    private const string Legal =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. EXITOK.\n       PROCEDURE DIVISION.\n           DISPLAY \"RAN\".\n           STOP RUN.\n";

    private const string Illegal =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. EXITBAD.\n       PROCEDURE DIVISION.\n           MOVE 1 TO NOPE.\n           STOP RUN.\n";

    private const string EndsWithSeven =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. EXITSEV.\n       PROCEDURE DIVISION.\n           DISPLAY \"RAN\".\n"
        + "           STOP RUN WITH ERROR STATUS 7.\n";

    private const string Library =
        "       IDENTIFICATION DIVISION.\n       FUNCTION-ID. EXITLIB.\n       DATA DIVISION.\n       LINKAGE SECTION.\n       01 R PIC 9.\n"
        + "       PROCEDURE DIVISION RETURNING R.\n           MOVE 1 TO R.\n       END FUNCTION EXITLIB.\n";

    private const string DisplaysSpaces =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. EXITOUT.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
        + "       01 X PIC X(5) VALUE \"Q\".\n       PROCEDURE DIVISION.\n           DISPLAY \"AB  \".\n           DISPLAY X.\n"
        + "           DISPLAY \"N\" WITH NO ADVANCING.\n           DISPLAY \"O\".\n           STOP RUN.\n";

    private ProcessObservation Cobol(string? source, params string[] arguments)
    {
        Assert.True(File.Exists(TestRepo.CobolCommand), $"the cobol command is not built at {TestRepo.CobolCommand}");
        if (source is not null) File.WriteAllText(Path.Combine(_work, "p.cob"), source);
        var psi = new ProcessStartInfo(TestRepo.CobolCommand) { WorkingDirectory = _work };
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return ProcessObserver.ObserveOrThrow(psi);
    }

    [Fact]
    public void ALegalProgram_IsCompiled_AndTheStatusIs0()
    {
        var run = Cobol(Legal, "p.cob");
        Assert.Equal((0, ""), (run.ExitCode, run.Stderr));
        Assert.True(File.Exists(Path.Combine(_work, "p.dll")));
        Assert.DoesNotContain("RAN", run.Stdout, StringComparison.Ordinal);   // compiled, not run
    }

    [Fact]
    public void ARefusedProgram_IsReported_AndTheStatusIs65()
    {
        var run = Cobol(Illegal, "p.cob");
        Assert.Equal(65, run.ExitCode);
        Assert.Contains("p.cob(4,22): error COBOL1639", run.Stdout + run.Stderr, StringComparison.Ordinal);
        Assert.False(File.Exists(Path.Combine(_work, "p.dll")));
    }

    /// <summary>With <c>--run</c> the status is the program's own: what STOP RUN passes to the operating system (§2023:14.9.42).</summary>
    [Theory]
    [InlineData(Legal, 0)]
    [InlineData(EndsWithSeven, 7)]
    public void Run_AnswersWithTheProgramsOwnStatus(string source, int status)
    {
        var run = Cobol(source, "p.cob", "--run");
        Assert.Equal(status, run.ExitCode);
        Assert.Contains("RAN", run.Stdout, StringComparison.Ordinal);
    }

    /// <summary>What a program displays, character for character: the spaces at the end of an operand are sent (§2023:14.9.11.4 GR4), a DISPLAY
    /// without NO ADVANCING ends its line, the last one of the program included (GR10), and one with it does not (GR9). The goldens of the
    /// conformance suite are compared without the spaces at the end of a line.</summary>
    [Fact]
    public void Run_SendsWhatTheProgramDisplays_WithItsSpacesAndLineEnds()
    {
        var run = Cobol(DisplaysSpaces, "p.cob", "--run");
        Assert.Equal((0, "AB  \nQ    \nNO\n"), (run.ExitCode, run.Stdout.Replace("\r\n", "\n", StringComparison.Ordinal)));
    }

    [Fact]
    public void Run_OfARefusedProgram_RunsNothing_AndTheStatusIs65() => Assert.Equal(65, Cobol(Illegal, "p.cob", "--run").ExitCode);

    [Fact]
    public void Run_OfALibrary_Is64()
    {
        var run = Cobol(Library, "p.cob", "--run");
        Assert.Equal(64, run.ExitCode);
        Assert.Contains("is a library", run.Stderr, StringComparison.Ordinal);
    }

    [Fact]
    public void ASourceThatIsNotThere_Is66() => Assert.Equal(66, Cobol(null, "missing.cob").ExitCode);

    [Fact]
    public void AnOutputThatCannotBeWritten_Is73()
    {
        Directory.CreateDirectory(Path.Combine(_work, "taken.dll"));
        Assert.Equal(73, Cobol(Legal, "p.cob", "--output", "taken.dll").ExitCode);
    }

    /// <summary>A command line the parser refuses compiles nothing. The status is a refusal of the command line, not the 70 of a compiler
    /// fault, and the message names the word that is wrong.</summary>
    [Fact]
    public void AnUnknownOption_Is1_AndNothingIsCompiled()
    {
        var run = Cobol(Legal, "p.cob", "--no-such-option");
        Assert.Equal(1, run.ExitCode);
        Assert.Contains("--no-such-option", run.Stdout + run.Stderr, StringComparison.Ordinal);
        Assert.False(File.Exists(Path.Combine(_work, "p.dll")));
    }
}
