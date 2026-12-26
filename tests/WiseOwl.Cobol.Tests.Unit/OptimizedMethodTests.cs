// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Diagnostics;
using System.Globalization;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Every method of the compiler and its runtime can be optimized by the .NET just-in-time compiler. A method that it fails on ends the
/// <c>cobol</c> process, or the COBOL program, with an access violation at the moment the runtime chooses to optimize it: a crash that comes
/// and goes with the timing of the run (kb/Work PB9980). A Debug build's methods are never optimized, so the Release runs carry the proof.
/// </summary>
public sealed class OptimizedMethodTests
{
    private static string DotnetHost() =>
        Environment.GetEnvironmentVariable("DOTNET_HOST_PATH") is { Length: > 0 } host && File.Exists(host) ? host : "dotnet";

    /// <summary>The number of methods compiled from <paramref name="first"/> on, or the number and name of the one that ended the process.</summary>
    private static (int Compiled, (int Number, string Name)? Crash, string Said) Compile(string assembly, int first, string progress)
    {
        var psi = new ProcessStartInfo(DotnetHost());
        psi.ArgumentList.Add(Path.Combine(AppContext.BaseDirectory, "WiseOwl.Cobol.Tests.OptimizeAll.dll"));
        psi.ArgumentList.Add(assembly);
        psi.ArgumentList.Add(first.ToString(CultureInfo.InvariantCulture));
        psi.ArgumentList.Add(progress);
        psi.Environment["DOTNET_TieredCompilation"] = "0";
        psi.Environment["DOTNET_ReadyToRun"] = "0";
        var run = ProcessObserver.ObserveOrThrow(psi, budget: ObservationBudget.ForChildren(1, 1, "optimizing every method of an assembly"));
        if (run.ExitCode == 0) return (int.Parse(run.Stdout.Trim(), CultureInfo.InvariantCulture), null, "");
        string[] at = File.Exists(progress) ? File.ReadAllText(progress).Trim().Split(' ', 2) : [];
        Assert.True(at.Length == 2, $"{assembly} was not read (exit {run.ExitCode}):\n{run.Stdout}\n{run.Stderr}");
        return (0, (int.Parse(at[0], CultureInfo.InvariantCulture), at[1]), $"exit {run.ExitCode} {run.Stderr.Split('\n')[0].Trim()}");
    }

    [Fact]
    public void EveryMethod_OfTheCompilerAndTheRuntime_IsOptimizedByTheJustInTimeCompiler()
    {
        string[] assemblies = [.. Directory.GetFiles(AppContext.BaseDirectory, "WiseOwl.Cobol*.dll")
            .Where(f => !Path.GetFileName(f).Contains(".Tests.", StringComparison.Ordinal)), Path.Combine(AppContext.BaseDirectory, "cobol.dll")];
        Assert.Contains(assemblies, f => Path.GetFileName(f) == "WiseOwl.Cobol.Compiler.dll");
        Assert.Contains(assemblies, f => Path.GetFileName(f) == "WiseOwl.Cobol.Runtime.dll");
        string scratch = ScratchDirectory.Create("optimizeall");
        var crashes = new ConcurrentBag<string>();
        int compiled = 0;
        Parallel.ForEach(assemblies, assembly =>
        {
            string progress = Path.Combine(scratch, Path.GetFileName(assembly) + ".txt");
            for (int first = 0; ;)
            {
                var (count, crash, said) = Compile(assembly, first, progress);
                Interlocked.Add(ref compiled, count);
                if (crash is not { } at) break;
                crashes.Add($"  {at.Name} ({Path.GetFileName(assembly)}): {said}");
                first = at.Number + 1;
            }
        });
        Assert.True(crashes.IsEmpty, $"the just-in-time compiler fails on {crashes.Count} method(s); give each another shape:\n{string.Join('\n', crashes)}");
        Assert.True(compiled > 0, "no method was compiled");
    }
}
