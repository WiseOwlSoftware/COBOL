// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ NO HARNESS STARTS A COLD <c>cobol</c> PROCESS PER PROGRAM (kb/Work PB6808; DESIGN-test-build-ci.md §3.20). A cold compile of a 40-line
/// program costs 1.8 s of CPU after ReadyToRun (the JIT of Roslyn, ANTLR and the compiler), a second compile in the same process 0.45 s, and the
/// runner-drift family, which started one cold process per compile, was 59 % of the measured test time. A harness that compiles many programs
/// sends them to a warm worker (<c>cobol serve</c>, <c>conformance-suite/harness/run.py</c>'s <c>compile-server</c>), whose requests are isolated
/// from one another and whose death ends one request only. These tests hold the three places the rule lives: the adapter declares the worker, the
/// harness routes the served operations to it by default, and no other test source starts the command without being named here.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CompileWorkerDriftTests
{
    private static JsonElement WiseOwlAdapter()
    {
        using var doc = JsonDocument.Parse(File.ReadAllText(TestRepo.At("conformance-suite", "adapters", "wiseowl.json")));
        return doc.RootElement.Clone();
    }

    private static string[] Strings(JsonElement array) => [.. array.EnumerateArray().Select(e => e.GetString()!)];

    /// <summary>The WiseOwl adapter declares <c>cobol serve</c> as its compile worker and serves its <c>compile</c> and <c>flag</c> operations from it
    /// and never its <c>run</c> (a program runs as its own process, so its exit, crash or stack overflow cannot touch another test). Each served
    /// operation's command starts with the worker's own command word, so the worker IS the compiler the cold command would start.</summary>
    [Fact]
    public void TheWiseOwlAdapter_ServesItsCompileAndFlagFromAWarmWorker_NeverItsRun()
    {
        JsonElement adapter = WiseOwlAdapter();
        Assert.True(adapter.TryGetProperty("compile-server", out JsonElement server),
            "conformance-suite/adapters/wiseowl.json declares no compile-server, so run.py starts one cold cobol.exe per compile");
        string[] command = Strings(server.GetProperty("command"));
        string[] operations = Strings(server.GetProperty("operations"));
        Assert.Equal(["{cobol}", "serve"], command);
        Assert.Contains("compile", operations);
        Assert.Contains("flag", operations);
        Assert.DoesNotContain("run", operations);
        foreach (string operation in operations)
            Assert.Equal(command[0], Strings(adapter.GetProperty(operation))[0]);
    }

    /// <summary>run.py sends a served operation to its worker (<c>Run.operation</c>), starts the workers unless <c>--compile-workers 0</c> says
    /// otherwise, defaults to at least one, and compiles a flagged test's control once per run; and the runner-drift family, the one caller that
    /// measured the cost, asks for the default.</summary>
    [Fact]
    public void RunPy_RoutesServedOperationsToWorkersByDefault()
    {
        string runPy = File.ReadAllText(TestRepo.At("conformance-suite", "harness", "run.py"));
        Assert.Contains("self.workers.request(", runPy, StringComparison.Ordinal);
        Assert.Contains("op in self.workers.server.operations", runPy, StringComparison.Ordinal);
        Assert.Contains("max(1, args.jobs // 4)", runPy, StringComparison.Ordinal);
        Assert.Contains("def control_compile(", runPy, StringComparison.Ordinal);
        Assert.Contains("self.control_compile(edition, control, control_work,", runPy, StringComparison.Ordinal);

        string drift = File.ReadAllText(TestRepo.At("tests", "WiseOwl.Cobol.Tests.Conformance", "ConformanceSuiteRunnerDriftTests.cs"));
        Assert.DoesNotContain("--compile-workers", drift, StringComparison.Ordinal);
    }

    /// <summary>The test sources that reach the built <c>cobol</c> command (<see cref="StartsTheCommand"/>), and why each may: run.py's
    /// own drift family hands it to the harness (whose compiles are served by workers), and the others observe the command's one start, its
    /// console bytes, its device handling, or the worker's own protocol. A new test source that starts the command is not on this list until its
    /// author says why it starts a bounded number of cold processes or sends its compiles to <c>cobol serve</c>.</summary>
    private static readonly string[] CommandReaders =
    [
        "tests/_shared/TestRepo.cs",                                                           // defines it
        "tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteRunnerDriftTests.cs",           // run.py's compile-server
        "tests/WiseOwl.Cobol.Tests.Conformance/RotatingRealRuns.cs",                           // a few real runs per tree, through run.py's compile-server (kb/Work PB6829)
        "tests/WiseOwl.Cobol.Tests.Conformance/WindowsConsoleDeviceTests.cs",                  // one start per device case
        "tests/WiseOwl.Cobol.Tests.Unit/OemConsoleCli.cs",                                     // one start per console-bytes case
        "tests/WiseOwl.Cobol.Tests.Unit/CompileWorkerTests.cs",                                // the worker itself, and its cold twins
    ];

    /// <summary>The C# test sources, this file aside (it names the command's spellings to refuse them).</summary>
    private static readonly TreeScope TestSources =
        new(Under: ["tests/"], Except: ["tests/WiseOwl.Cobol.Tests.RepoDrift/CompileWorkerDriftTests.cs"], Kinds: [".cs"]);

    /// <summary>Every way a test reaches the built command's executable: <see cref="TestRepo.CobolCommand"/>, the CLI project's build output through
    /// <see cref="TestRepo.SrcBin"/> named by the executable's file name or by the platform test that picks it, the application host's file name
    /// as a literal, or the CLI's assembly started through <c>dotnet</c>. A comment line is not a start.</summary>
    private static readonly Regex StartsTheCommand = new(
        @"\bCobolCommand\b|\bSrcBin\(\s*""WiseOwl\.Cobol\.Cli""\s*,\s*(?:""cobol(?:\.exe)?""|OperatingSystem\.)|""cobol\.exe""|\bWiseOwl\.Cobol\.Cli\.dll\b",
        RegexOptions.NonBacktracking);

    private static bool Starts(string file) =>
        File.ReadLines(Path.Combine(TestRepo.Root, file)).Any(line => !line.TrimStart().StartsWith("//", StringComparison.Ordinal) && StartsTheCommand.IsMatch(line));

    /// <summary>The spellings <see cref="StartsTheCommand"/> must catch, and a read of the CLI's build output that starts nothing.</summary>
    [Theory]
    [InlineData("var p = Process.Start(TestRepo.CobolCommand, args);", true)]
    [InlineData("Process.Start(TestRepo.SrcBin(\"WiseOwl.Cobol.Cli\", \"cobol.exe\"));", true)]
    [InlineData("string cli = SrcBin(\"WiseOwl.Cobol.Cli\", OperatingSystem.IsWindows() ? \"cobol.exe\" : \"cobol\");", true)]
    [InlineData("string exe = Path.Combine(dir, \"cobol.exe\");", true)]
    [InlineData("Process.Start(\"dotnet\", $\"exec {dir}/WiseOwl.Cobol.Cli.dll x.cob\");", true)]
    [InlineData("string shipped = TestRepo.SrcBin(\"WiseOwl.Cobol.Cli\", \"ReadyToRun\", platform, RuntimeFile);", false)]
    public void TheCommandPattern_CatchesEveryWayToStartIt(string line, bool starts) => Assert.Equal(starts, StartsTheCommand.IsMatch(line));

    [Fact]
    public void NoTestSource_StartsTheCobolCommand_WithoutBeingNamedHere()
    {
        var offenders = TrackedTree.Files(TestSources)
            .Where(f => !CommandReaders.Contains(f))
            .Where(Starts)
            .ToList();
        Assert.True(offenders.Count == 0,
            "a test source starts the cobol command; one that compiles many programs sends them to the warm worker (`cobol serve`, "
            + "conformance-suite/harness/run.py's compile-server, kb/Work PB6808) instead of one cold process each, and every other one is named in "
            + "CompileWorkerDriftTests.CommandReaders with its reason:\n" + string.Join("\n", offenders));
        Assert.All(CommandReaders, f => Assert.True(File.Exists(Path.Combine(TestRepo.Root, f)), $"{f} is named in CommandReaders and does not exist"));
    }
}
