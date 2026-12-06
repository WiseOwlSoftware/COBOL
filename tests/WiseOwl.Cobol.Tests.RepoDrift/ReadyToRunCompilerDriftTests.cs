// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.PortableExecutable;
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE <c>cobol</c> PROCESS EVERY HARNESS, GATE AND USER STARTS RUNS PRECOMPILED CODE (kb/Work PB6808; DESIGN-test-build-ci
/// §3.19). Every compile starts a new process, and in a process of IL assemblies the JIT compiles the compiler again: Roslyn,
/// ANTLR, System.CommandLine and the WiseOwl assemblies were ~3 s of a 4.1 s CPU cost on a 40-line program (2.2 s once they were
/// ReadyToRun, 1.8 s with dynamic PGO off). A broken build step would not fail a single compile: the compiler would run,
/// correctly, JIT-compiled, and only these checks see it. They read the PE headers (a ReadyToRun image carries a managed native
/// header), as <see cref="ReadyToRunRuntimeDriftTests"/> does for the runtime, and count: no assembly of the CLI's closure is IL-only.
/// </summary>
public sealed class ReadyToRunCompilerDriftTests
{
    /// <summary>Every managed assembly beside <c>cobol.exe</c> (the closure it loads), found by listing the CLI's output so a new
    /// dependency is covered with no second edit. The runtime's ReadyToRun images under <c>ReadyToRun/</c> are the other test's.</summary>
    private static IReadOnlyList<string> ClosureAssemblies() =>
        [.. Directory.EnumerateFiles(TestRepo.SrcBin("WiseOwl.Cobol.Cli"), "*.dll", SearchOption.TopDirectoryOnly)
            .Where(IsManaged)];

    private static bool IsManaged(string path)
    {
        using var pe = new PEReader(File.OpenRead(path));
        return pe.HasMetadata;
    }

    private static bool IsReadyToRun(string path)
    {
        using var pe = new PEReader(File.OpenRead(path));
        var cor = pe.PEHeaders.CorHeader!;
        return cor.ManagedNativeHeaderDirectory.Size > 0 && (cor.Flags & CorFlags.ILLibrary) != 0;
    }

    /// <summary>Arm 1: the compiler's own closure is ReadyToRun, assembly by assembly (a count of the IL-only ones is zero).</summary>
    [Fact]
    public void EveryManagedAssemblyBesideTheCompilerCommand_IsReadyToRun()
    {
        var closure = ClosureAssemblies();
        string[] expected = ["cobol.dll", "Microsoft.CodeAnalysis.dll", "Microsoft.CodeAnalysis.CSharp.dll", "Antlr4.Runtime.Standard.dll",
            "System.CommandLine.dll", "WiseOwl.Cobol.Compiler.dll", "WiseOwl.Cobol.Frontend.dll", "WiseOwl.Cobol.Editions.dll"];
        foreach (string name in expected)
            Assert.Contains(name, closure.Select(Path.GetFileName));
        string[] ilOnly = [.. closure.Where(p => !IsReadyToRun(p)).Select(p => Path.GetFileName(p)!)];
        Assert.True(ilOnly.Length == 0, $"{ilOnly.Length} assemblies beside cobol.exe are JIT-compiled in every compile: {string.Join(", ", ilOnly)}. "
            + "WiseOwl.Cobol.Cli.csproj CobolCliReadyToRunImages produces them (kb/Work PB6808).");
    }

    /// <summary>Arm 2: the command's runtime configuration turns dynamic PGO off: a process that lives seconds pays for the
    /// instrumentation and never reaches the tier that profits from it (measured -0.4 s CPU of 2.2 s).</summary>
    [Fact]
    public void TheCompilerCommandRuns_WithoutDynamicPgo()
    {
        using var json = JsonDocument.Parse(File.ReadAllText(TestRepo.SrcBin("WiseOwl.Cobol.Cli", "cobol.runtimeconfig.json")));
        var options = json.RootElement.GetProperty("runtimeOptions").GetProperty("configProperties");
        Assert.False(options.GetProperty("System.Runtime.TieredPGO").GetBoolean());
    }

    /// <summary>Arm 3: the CLI's ReadyToRun publish runs under a RuntimeIdentifier and builds no references, so it must compile
    /// against the portable assemblies the outer build made. The SDK hands a referencer's RuntimeIdentifier to any library that
    /// names RuntimeIdentifiers unless it says <c>IsRidAgnostic</c>; such a library is then looked for at
    /// <c>obj/&lt;configuration&gt;/&lt;tfm&gt;/&lt;rid&gt;/ref/</c>, which no build makes (CS0006 in merge group 47590423133, a clean
    /// checkout's first build). So every src library that names RuntimeIdentifiers (for its own per-platform publish) is RID-agnostic.</summary>
    [Fact]
    public void EverySrcLibraryNamingRuntimeIdentifiers_IsRidAgnostic()
    {
        var libraries = Directory.EnumerateFiles(Path.Combine(TestRepo.Root, "src"), "*.csproj", SearchOption.AllDirectories)
            .Select(path => (Path: path, Properties: System.Xml.Linq.XDocument.Load(path).Descendants()
                .Where(e => e.Parent?.Name.LocalName == "PropertyGroup")
                .GroupBy(e => e.Name.LocalName).ToDictionary(g => g.Key, g => g.Last().Value.Trim())))
            .Where(p => p.Properties.ContainsKey("RuntimeIdentifiers") && p.Properties.GetValueOrDefault("OutputType") != "Exe")
            .ToList();
        Assert.Contains(libraries, p => Path.GetFileName(p.Path) == "WiseOwl.Cobol.Runtime.csproj");
        string[] offenders = [.. libraries.Where(p => p.Properties.GetValueOrDefault("IsRidAgnostic") != "true")
            .Select(p => Path.GetRelativePath(TestRepo.Root, p.Path))];
        Assert.True(offenders.Length == 0, $"{string.Join(", ", offenders)} name RuntimeIdentifiers without <IsRidAgnostic>true</IsRidAgnostic>: "
            + "the CLI's ReadyToRun publish would look for a RID-specific reference assembly no build makes (kb/Work PB6808).");
    }
}
