// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>cobol serve</c>, the warm compile worker (DESIGN-test-build-ci.md §3.20): each request is answered as a COLD
/// <c>cobol</c> process would answer it (exit status, both streams, the file written), under the request's OWN working directory and
/// environment, with nothing of one request visible to the next, and a request the worker cannot serve is refused, never run.
/// The worker is driven as a child process (a request is an input line, an answer an output line), because the working directory and
/// the environment are process-global: an in-process call would change them under every other test of this host.
/// </summary>
public sealed class CompileWorkerTests
{
    /// <summary>A compile-time directive reads the environment variable <c>CN-WORKER-PROBE</c> (§2023:7.3.11.4 GR4): the program
    /// compiles only when the compiling process's environment names it, so the probe sees exactly the environment a request carried.</summary>
    private const string Probe =
        ">>DEFINE CN-WORKER-PROBE AS PARAMETER\n>>IF CN-WORKER-PROBE = 42\n>>DISPLAY \"PROBE SEEN\"\n>>END-IF\n"
        + "IDENTIFICATION DIVISION.\nPROGRAM-ID. PROBE1.\nPROCEDURE DIVISION.\n    DISPLAY \"HI\".\n    STOP RUN.\n";

    private static readonly string[] Compile = ["p.cob", "--std", "2023", "--source-format", "free", "-o", "p.dll"];

    private sealed record Answer(int Exit, string Stdout, string Stderr, string? Refused, bool Overflowed);

    private static ProcessStartInfo Cobol(string work, params string[] args)
    {
        string cli = TestRepo.CobolCommand;
        Assert.True(File.Exists(cli), $"{cli} does not exist: the Unit project builds the cobol command (its reference to WiseOwl.Cobol.Cli)");
        var psi = new ProcessStartInfo(cli) { WorkingDirectory = work };
        foreach (string a in args) psi.ArgumentList.Add(a);
        return psi;
    }

    private static string Request(string[] args, string? cwd, Dictionary<string, string>? env, long? limit = null) =>
        JsonSerializer.Serialize(new { args, cwd, env, limit });

    /// <summary>The whole environment a child of this test host has, plus <paramref name="extra"/>: what run.py sends as a request's <c>env</c>.</summary>
    private static Dictionary<string, string> Env(params (string Name, string Value)[] extra)
    {
        var env = new Dictionary<string, string>();
        foreach (System.Collections.DictionaryEntry e in System.Environment.GetEnvironmentVariables())
            if (!((string)e.Key).Contains('=') && ((string)e.Key).Length > 0) env[(string)e.Key] = (string?)e.Value ?? "";
        foreach (var (name, value) in extra) env[name] = value;
        return env;
    }

    /// <summary>Serve every request line in one worker (its input ends after the last), and read the answers in order.</summary>
    private static List<Answer> Serve(params string[] requests)
    {
        string start = ScratchDirectory.Create("pb6808serve");   // where the worker starts: each request sets its own directory
        ProcessObservation run;
        try
        {
            run = ProcessObserver.ObserveOrThrow(Cobol(start, "serve"), string.Concat(requests.Select(r => r + "\n")),
                ObservationBudget.For(ObservationBudget.UnitMs * requests.Length, children: 0, parallel: 1, $"one warm compile worker over {requests.Length} request(s)"));
        }
        finally { ScratchDirectory.Remove(start); }
        Assert.True(run.ExitCode == 0, $"cobol serve ended with {run.ExitCode}:\n{run.Stdout}\n{run.Stderr}");
        var answers = run.Stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(line =>
        {
            using var doc = JsonDocument.Parse(line);
            var root = doc.RootElement;
            return new Answer(root.GetProperty("exit").GetInt32(),
                Encoding.UTF8.GetString(Convert.FromBase64String(root.GetProperty("stdout").GetString()!)),
                Encoding.UTF8.GetString(Convert.FromBase64String(root.GetProperty("stderr").GetString()!)),
                root.TryGetProperty("refused", out JsonElement refused) && refused.ValueKind == JsonValueKind.String ? refused.GetString() : null,
                root.GetProperty("overflowed").GetBoolean());
        }).ToList();
        Assert.Equal(requests.Length, answers.Count);
        return answers;
    }

    private static string Sha(string path) => Convert.ToHexString(SHA256.HashData(File.ReadAllBytes(path)));

    /// <summary>A request is answered as a cold process answers it: the same exit status, the same two streams, the same assembly,
    /// whether the compile succeeds (the probe variable is set) or is refused (it is not), and in a directory of its own.</summary>
    [Fact]
    public void ARequest_IsAnsweredAsAColdProcessAnswersIt()
    {
        string cold = ScratchDirectory.Create("pb6808cold"), warm = ScratchDirectory.Create("pb6808warm");
        try
        {
            File.WriteAllText(Path.Combine(cold, "p.cob"), Probe);
            File.WriteAllText(Path.Combine(warm, "p.cob"), Probe);

            var seen = Cobol(cold, Compile);
            seen.Environment["CN-WORKER-PROBE"] = "42";
            var coldSeen = ProcessObserver.ObserveOrThrow(seen);
            string coldAssembly = Sha(Path.Combine(cold, "p.dll"));

            var refusedPsi = Cobol(cold, Compile);
            refusedPsi.Environment.Remove("CN-WORKER-PROBE");
            var coldRefused = ProcessObserver.ObserveOrThrow(refusedPsi);

            var answers = Serve(
                Request(Compile, warm, Env(("CN-WORKER-PROBE", "42"))),
                Request(Compile, warm, Env()));
            Assert.Equal(0, coldSeen.ExitCode);
            Assert.Equal((coldSeen.ExitCode, coldSeen.Stdout, coldSeen.Stderr), (answers[0].Exit, answers[0].Stdout, answers[0].Stderr));
            Assert.Contains("PROBE SEEN", answers[0].Stdout, StringComparison.Ordinal);
            Assert.Equal(coldAssembly, Sha(Path.Combine(warm, "p.dll")));

            Assert.NotEqual(0, coldRefused.ExitCode);
            Assert.Equal((coldRefused.ExitCode, coldRefused.Stdout, coldRefused.Stderr), (answers[1].Exit, answers[1].Stdout, answers[1].Stderr));
        }
        finally
        {
            ScratchDirectory.Remove(cold);
            ScratchDirectory.Remove(warm);
        }
    }

    /// <summary>Nothing of a request is visible to the next: its working directory (a relative source is the request's own, and an
    /// absent one is not found though an earlier request had it) and its environment (a variable the first request carried is gone from the second,
    /// and a request that names no environment gets the worker's own).</summary>
    [Fact]
    public void ARequest_SeesItsOwnDirectoryAndEnvironment_AndNoOthers()
    {
        string a = ScratchDirectory.Create("pb6808a"), b = ScratchDirectory.Create("pb6808b");
        try
        {
            File.WriteAllText(Path.Combine(a, "p.cob"), Probe);
            string[] fromB = ["q.cob", "--std", "2023", "--source-format", "free", "-o", "q.dll"];
            File.WriteAllText(Path.Combine(b, "q.cob"), Probe.Replace("PROBE1", "PROBE2", StringComparison.Ordinal));
            var answers = Serve(
                Request(Compile, a, Env(("CN-WORKER-PROBE", "42"))),     // compiles, in a
                Request(Compile, a, Env()),                             // the variable is gone: refused
                Request(Compile, a, null),                              // no environment named: the worker's own, which has none
                Request(fromB, b, Env(("CN-WORKER-PROBE", "42"))),      // compiles, in b
                Request(fromB, a, Env(("CN-WORKER-PROBE", "42"))));     // q.cob is not in a: not found
            Assert.Equal(0, answers[0].Exit);
            Assert.NotEqual(0, answers[1].Exit);
            Assert.Contains("COBOL1619", answers[1].Stderr + answers[1].Stdout, StringComparison.Ordinal);
            Assert.NotEqual(0, answers[2].Exit);
            Assert.Equal(0, answers[3].Exit);
            Assert.True(File.Exists(Path.Combine(a, "p.dll")) && File.Exists(Path.Combine(b, "q.dll")));
            Assert.False(File.Exists(Path.Combine(a, "q.dll")), "a request wrote into another request's directory");
            Assert.Equal(66, answers[4].Exit);   // CompilerDriver.Outcome.SourceNotFound
        }
        finally
        {
            ScratchDirectory.Remove(a);
            ScratchDirectory.Remove(b);
        }
    }

    /// <summary>What the worker cannot serve is refused with the usage status and a message, never run: <c>--run</c> (its program would
    /// inherit the protocol's pipes), a nested <c>serve</c>, and a line that is no request. The worker goes on to the next request.</summary>
    [Fact]
    public void WhatTheWorkerCannotServe_IsRefused_AndTheNextRequestIsServed()
    {
        string dir = ScratchDirectory.Create("pb6808refuse");
        try
        {
            File.WriteAllText(Path.Combine(dir, "p.cob"), Probe);
            var answers = Serve(
                Request([.. Compile, "--run"], dir, Env(("CN-WORKER-PROBE", "42"))),
                Request(["serve"], dir, null),
                "this is not a request",
                Request([.. Compile, "--run=true"], dir, Env(("CN-WORKER-PROBE", "42"))),
                Request(Compile, Path.Combine(dir, "no-such-directory"), null),
                "{\"args\":[null]}",
                Request(Compile, dir, Env(("CN-WORKER-PROBE", "42"))),
                Request(["p.cob", "--listing-format", "nope", "--version"], dir, null),
                Request(["p.cob", "--listing-format", "nope", "--help"], dir, null),
                Request(["--version"], dir, null));
            Assert.All(answers.Take(6), x => { Assert.Equal(64, x.Exit); Assert.False(string.IsNullOrEmpty(x.Refused), "a refusal says it is one, so no harness reads it as a compile's status"); });
            Assert.Contains("--run is not served", answers[0].Stderr, StringComparison.Ordinal);
            Assert.Equal("", answers[0].Stdout);   // nothing compiled, so no compile-time output (the last request makes p.dll, so its file is no witness)
            Assert.Contains("nested serve", answers[1].Stderr, StringComparison.Ordinal);
            Assert.Contains("not a JSON object", answers[2].Stderr, StringComparison.Ordinal);
            Assert.Contains("--run is not served", answers[3].Stderr, StringComparison.Ordinal);   // every spelling of the option
            Assert.Contains("cannot enter", answers[4].Stderr, StringComparison.Ordinal);
            Assert.Contains("an argument of the request is null", answers[5].Stderr, StringComparison.Ordinal);
            // Beside --help and --version the other words are not judged, and the request after such a one is served.
            Assert.All(answers.Skip(6), x => { Assert.Equal(0, x.Exit); Assert.Null(x.Refused); });
            Assert.Equal(answers[9].Stdout, answers[7].Stdout);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A request whose output passes its limit is ended there and says so (<c>overflowed</c>), as the harness ends a cold process that
    /// prints without end, and the worker serves the next request.</summary>
    [Fact]
    public void ARequest_WhoseOutputPassesItsLimit_IsEndedAndSaysSo()
    {
        string dir = ScratchDirectory.Create("pb6808limit");
        try
        {
            File.WriteAllText(Path.Combine(dir, "p.cob"), Probe);
            var answers = Serve(
                Request(Compile, dir, Env(), limit: 20),                                  // refused for the unset variable: a diagnostic longer than 20 bytes
                Request(Compile, dir, Env(("CN-WORKER-PROBE", "42"))));
            Assert.True(answers[0].Overflowed);
            Assert.Null(answers[0].Refused);
            Assert.False(answers[1].Overflowed);
            Assert.Equal(0, answers[1].Exit);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A compiler with a heap too small for the work says that it is out of memory, with status 71, on every back end and at every size of the heap: never an internal compiler
    /// error and never nothing. The limit is the .NET runtime's own setting, so the machine's memory does not matter.</summary>
    [Theory]
    [InlineData("csharp", 8)]
    [InlineData("csharp", 12)]
    [InlineData("srm", 8)]
    [InlineData("srm", 12)]
    [InlineData("cecil", 12)]
    public void ACompileWithoutMemory_SaysSo_WithStatus71(string backend, int megabytes)
    {
        string work = ScratchDirectory.Create("nomemory");
        try
        {
            File.WriteAllText(Path.Combine(work, "p.cob"), Probe);
            var limited = Cobol(work, [.. Compile, "--backend", backend]);
            limited.Environment["CN-WORKER-PROBE"] = "42";
            limited.Environment["DOTNET_GCHeapHardLimit"] = $"0x{megabytes * 1024 * 1024:X}";
            var run = ProcessObserver.ObserveOrThrow(limited);
            Assert.True(run.ExitCode == 71, $"exit {run.ExitCode}:\n{run.Stdout}\n{run.Stderr}");
            Assert.StartsWith("cobol: out of memory: ", run.Stderr, StringComparison.Ordinal);
            Assert.False(File.Exists(Path.Combine(work, "p.dll")));
        }
        finally { ScratchDirectory.Remove(work); }
    }

    /// <summary>A worker that ran out of memory answers the request with status 71 and <c>last</c>, and ends: what a type initializer that failed would make of the next request says nothing of its
    /// source.</summary>
    [Fact]
    public void AWorkerWithoutMemory_AnswersThatItIsItsLast_AndEnds()
    {
        string work = ScratchDirectory.Create("nomemoryworker");
        try
        {
            File.WriteAllText(Path.Combine(work, "p.cob"), Probe);
            var limited = Cobol(work, "serve");
            limited.Environment["DOTNET_GCHeapHardLimit"] = "0xC00000";
            var run = ProcessObserver.ObserveOrThrow(limited, Request(Compile, work, Env(("CN-WORKER-PROBE", "42"))) + "\n" + Request(Compile, work, Env(("CN-WORKER-PROBE", "42"))) + "\n",
                ObservationBudget.For(ObservationBudget.UnitMs, children: 0, parallel: 1, "one warm compile worker with a small heap"));
            Assert.Equal(0, run.ExitCode);
            string answer = Assert.Single(run.Stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries));
            using var doc = JsonDocument.Parse(answer);
            Assert.Equal(71, doc.RootElement.GetProperty("exit").GetInt32());
            Assert.True(doc.RootElement.GetProperty("last").GetBoolean());
        }
        finally { ScratchDirectory.Remove(work); }
    }
}
