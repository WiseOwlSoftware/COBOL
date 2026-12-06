// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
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
[Trait("Sweep", "tree")]
public sealed class ReadyToRunCompilerDriftTests
{
    /// <summary>The project files under <c>src/</c> (declared, kb/Work PB3531, so the drift-rule index names this class for each).</summary>
    private static readonly TreeScope SrcProjects = new(Under: ["src/"], Kinds: [".csproj"]);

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
            "System.CommandLine.dll", "WiseOwl.Cobol.Compiler.dll", "WiseOwl.Cobol.Backend.CSharp.dll", "WiseOwl.Cobol.Frontend.dll",
            "WiseOwl.Cobol.Editions.dll", "WiseOwl.Cobol.Listing.dll", "WiseOwl.Cobol.Runtime.dll"];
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
    /// against the portable assemblies the outer build made. The SDK hands a referencer's RuntimeIdentifier to every project whose
    /// evaluated <c>IsRidAgnostic</c> is false (an executable, or a library naming RuntimeIdentifiers), and such a library is then
    /// looked for at <c>obj/&lt;configuration&gt;/&lt;tfm&gt;/&lt;rid&gt;/ref/</c>, which no build makes (CS0006 in merge group 47590423133,
    /// a clean checkout's first build). So MSBuild's own evaluation of every src library says IsRidAgnostic true.</summary>
    [Fact]
    public void EverySrcLibrary_IsRidAgnostic()
    {
        IReadOnlyList<string> projects = TrackedTree.Files(SrcProjects);
        Assert.Contains("src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj", projects);
        var evaluations = new (string Project, string OutputType, string IsRidAgnostic)[projects.Count];
        Parallel.For(0, projects.Count, i => evaluations[i] = Evaluate(projects[i]));
        Assert.Contains(evaluations, e => e.OutputType == "Exe");   // the CLI: the one project the rule does not bind
        string[] offenders = [.. evaluations
            .Where(e => e.OutputType != "Exe" && !e.IsRidAgnostic.Equals("true", StringComparison.OrdinalIgnoreCase))   // not a COBOL word: an MSBuild boolean
            .Select(e => $"{e.Project} (IsRidAgnostic '{e.IsRidAgnostic}')")];
        Assert.True(offenders.Length == 0, $"{string.Join(", ", offenders)}: a src library the CLI's ReadyToRun publish would hand its "
            + "RuntimeIdentifier, looking for a RID-specific reference assembly no build makes; set <IsRidAgnostic>true</IsRidAgnostic> (kb/Work PB6808).");
    }

    /// <summary>Arm 4: the CLI packs as the <c>WiseOwl.COBOL</c> tool whose command is <c>cobol</c> (kb/Work PB5532;
    /// DESIGN-USER-DOCUMENTATION §6), one RID-specific tool package per platform the compiler and the runtime are precompiled for.
    /// <c>PackAsTool</c> packs the publish, so each package carries the closure arm 1 lists (the C# back end
    /// <c>WiseOwl.Cobol.Backend.CSharp</c> among it, kb/Work PB6832) ReadyToRun for its platform, once, and depends on no other
    /// package. The SDK makes the RID-specific packages from <c>RuntimeIdentifiers</c> unless <c>ToolPackageRuntimeIdentifiers</c>
    /// names others; a list of its own would ship a platform whose runtime image the build never made.</summary>
    [Fact]
    public void TheCompilerCommand_PacksAsTheToolPackage_PerReadyToRunPlatform()
    {
        var p = Evaluate("src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj",
            "PackAsTool", "PackageId", "ToolCommandName", "ToolPackageRuntimeIdentifiers", "RuntimeIdentifiers", "CobolRuntimeReadyToRunIdentifiers");
        Assert.Equal("true", p["PackAsTool"], ignoreCase: true);   // an MSBuild boolean, not a COBOL word
        Assert.Equal("WiseOwl.COBOL", p["PackageId"]);
        Assert.Equal("cobol", p["ToolCommandName"]);
        Assert.Equal("", p["ToolPackageRuntimeIdentifiers"]);
        Assert.Equal(p["CobolRuntimeReadyToRunIdentifiers"], p["RuntimeIdentifiers"]);
    }

    private static (string Project, string OutputType, string IsRidAgnostic) Evaluate(string project)
    {
        var p = Evaluate(project, "OutputType", "IsRidAgnostic");
        return (project, p["OutputType"], p["IsRidAgnostic"]);
    }

    /// <summary>MSBuild's own evaluation of the properties <paramref name="names"/> of <paramref name="project"/> (unset is "").</summary>
    private static Dictionary<string, string> Evaluate(string project, params string[] names)
    {
        var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = TestRepo.Root };
        psi.Environment["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1";
        psi.Environment["DOTNET_NOLOGO"] = "1";
        foreach (string arg in (string[])["msbuild", TestRepo.At(project.Split('/')), "-nologo", .. names.Select(n => "-getProperty:" + n)])
            psi.ArgumentList.Add(arg);
        var run = ProcessObserver.ObserveOrThrow(psi);   // a tool, not a compiled program: dotnet msbuild evaluating a project
        Assert.True(run.ExitCode == 0, $"MSBuild could not evaluate {project}: exit {run.ExitCode}\n{run.Stdout}\n{run.Stderr}");
        using var json = JsonDocument.Parse(run.Stdout);
        var properties = json.RootElement.GetProperty("Properties");
        return names.ToDictionary(n => n, n => properties.GetProperty(n).GetString() ?? "", StringComparer.Ordinal);
    }
}
