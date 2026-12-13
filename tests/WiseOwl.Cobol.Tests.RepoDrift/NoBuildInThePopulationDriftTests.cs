// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>⛔ NO TEST OF THE POPULATION STARTS A BUILD (docs/rearchitecture/DESIGN-landing-pipeline.md section 3.2).
/// <para>A test that runs <c>dotnet build</c>, <c>publish</c>, <c>pack</c> or <c>msbuild</c> (or MSBuild itself) pays a nested build
/// inside the loaded test phase of every gate, beside hosts that run the population on every processor, to prove a property of the
/// build graph that only a build file can change. Such a test belongs to <c>tests/WiseOwl.Cobol.Tests.BuildGraph/</c>, the
/// <c>build-graph</c> target (scripts/build_targets.json), which is keyed to the build files and runs alone in the gate's exclusive
/// stage. This sweep reads every committed C# source under <c>tests/</c> outside that project and fails on a
/// <c>ProcessStartInfo</c> whose program is MSBuild, or whose program is <c>dotnet</c> and whose first argument
/// (<see cref="ProcessObservationDriftTests.FirstArgument"/>) is a build verb, so the next such test is refused where it is written.</para>
/// <para>An MSBuild EVALUATION is no build: <c>dotnet msbuild</c> with <c>-getProperty:</c> or <c>-getItem:</c> and no target
/// (<c>-t:</c>, <c>-target:</c>, <c>-getTargetResult:</c>) runs no target and writes nothing (AnalyzerWiringDriftTests and
/// ReadyToRunCompilerDriftTests read the properties of the committed projects that way).</para></summary>
[Trait("Sweep", "tree")]
public sealed class NoBuildInThePopulationDriftTests
{
    /// <summary>The project whose tests may start a build: the <c>build-graph</c> target's.</summary>
    private const string BuildGraphProject = "tests/WiseOwl.Cobol.Tests.BuildGraph/";

    /// <summary>The test sources this sweep reads: the committed C# under <c>tests/</c>.</summary>
    private static readonly TreeScope TestSourceScope = new(Under: ["tests/"], Kinds: [".cs"]);

    /// <summary>The <c>dotnet</c> verbs that start a build.</summary>
    private static readonly HashSet<string> BuildVerbs = ["build", "publish", "pack", "msbuild"];

    /// <summary>A <c>ProcessStartInfo</c> declaration: the variable, the program and the constructor's second argument
    /// (<c>ctor</c>, the shape <see cref="ProcessObservationDriftTests.FirstArgument"/> reads).</summary>
    private static readonly Regex Declaration = new(
        @"\b(?<psi>\w+)\s*=\s*new\s+ProcessStartInfo\(\s*(?<file>\$?@?""(?:[^""\\]|\\.)*""|[^,)]+)\s*(?:,\s*(?<ctor>\$?@?""(?:[^""\\]|\\.)*""))?",
        RegexOptions.Compiled);

    /// <summary>An MSBuild program by its file name: <c>msbuild</c> or <c>MSBuild.exe</c>, any case.</summary>
    private static readonly Regex MsBuildProgram = new(@"^""(?:.*[\\/])?msbuild(?:\.exe)?""$", RegexOptions.Compiled | RegexOptions.IgnoreCase);

    /// <summary>The arguments that make an MSBuild run an evaluation, and those that make it run a target.</summary>
    private static readonly Regex Evaluation = new(@"""-get(?:Property|Item):", RegexOptions.Compiled);
    private static readonly Regex Target = new(@"""-(?:t|target|getTargetResult):", RegexOptions.Compiled | RegexOptions.IgnoreCase);

    [Fact]
    public void NoTestOutsideTheBuildGraphTarget_StartsABuild()
    {
        var offenders = new List<string>();
        foreach (string rel in TrackedTree.Files(TestSourceScope))
        {
            if (rel.StartsWith(BuildGraphProject, StringComparison.Ordinal)
                || rel.EndsWith("/NoBuildInThePopulationDriftTests.cs", StringComparison.Ordinal)) continue;   // the needles' own home
            foreach (string offence in BuildsStarted(File.ReadAllText(TestRepo.At(rel.Split('/')))))
                offenders.Add($"{rel}: {offence}");
        }
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} test(s) outside {BuildGraphProject} start a build, which then runs inside the loaded test phase of "
            + "every gate (DESIGN-landing-pipeline.md section 3.2): move each to that project, the build-graph target keyed to the build files and run alone "
            + "in the gate's exclusive stage (scripts/build_targets.json):\n" + string.Join("\n", offenders.Select(o => "    " + o)));
    }

    /// <summary>The judge, on planted sources: each shape that starts a build is named, and an evaluation, a test run and a
    /// compiled program's launch are not.</summary>
    [Fact]
    public void TheJudge_NamesEveryBuildStarter_AndNothingElse()
    {
        Assert.Equal(["psi runs dotnet build"],
            BuildsStarted("var psi = new ProcessStartInfo(\"dotnet\");\nforeach (string arg in (string[])[\"build\", project, \"-c\", \"Release\"])\n    psi.ArgumentList.Add(arg);\n"));
        Assert.Equal(["p runs dotnet publish"], BuildsStarted("var p = new ProcessStartInfo(\"dotnet\", \"publish x.csproj -c Release\");"));
        Assert.Equal(["p runs dotnet pack"], BuildsStarted("var p = new ProcessStartInfo(\"dotnet\");\np.ArgumentList.Add(\"pack\");"));
        Assert.Equal(["p runs dotnet msbuild with a target"],
            BuildsStarted("var p = new ProcessStartInfo(\"dotnet\");\nforeach (string arg in (string[])[\"msbuild\", x, \"-t:Build\"])\n    p.ArgumentList.Add(arg);"));
        Assert.Equal(["p runs MSBuild itself (\"MSBuild.exe\")"], BuildsStarted("var p = new ProcessStartInfo(\"MSBuild.exe\", \"x.sln\");"));
        Assert.Empty(BuildsStarted("var p = new ProcessStartInfo(\"dotnet\");\np.ArgumentList.Add(dll);"));
        Assert.Empty(BuildsStarted("var p = new ProcessStartInfo(\"dotnet\");\nforeach (string arg in (string[])[\"msbuild\", x, \"-getProperty:NoWarn\"])\n    p.ArgumentList.Add(arg);"));
        Assert.Empty(BuildsStarted("var p = new ProcessStartInfo(\"dotnet\", $\"\\\"{dll}\\\"\");"));
        Assert.Empty(BuildsStarted("var p = new ProcessStartInfo(\"git\", \"ls-files -z\");"));
        Assert.Empty(BuildsStarted("var p = new ProcessStartInfo(\"dotnet\");\np.ArgumentList.Add(\"test\");"));
    }

    /// <summary>Each <c>ProcessStartInfo</c> of <paramref name="body"/> that starts a build, named by its variable and how. A
    /// declaration's arguments are read up to the next declaration (or the end of the source).</summary>
    private static List<string> BuildsStarted(string body)
    {
        var found = new List<string>();
        var declarations = Declaration.Matches(body);
        for (int i = 0; i < declarations.Count; i++)
        {
            Match d = declarations[i];
            string psi = d.Groups["psi"].Value, file = d.Groups["file"].Value.Trim();
            int until = i + 1 < declarations.Count ? declarations[i + 1].Index : body.Length;
            if (MsBuildProgram.IsMatch(file))
            {
                found.Add($"{psi} runs MSBuild itself ({file})");
                continue;
            }
            if (file != "\"dotnet\"") continue;
            // A first argument the source does not spell is a compiled program's assembly (`psi.ArgumentList.Add(dll)`), the
            // launch every behaviour test makes; a build verb is always spelled.
            string? first = ProcessObservationDriftTests.FirstArgument(body, d, psi, until, out _);
            if (first is null || !BuildVerbs.Contains(first)) continue;
            if (first == "msbuild")
            {
                string span = body[d.Index..until];
                if (Evaluation.IsMatch(span) && !Target.IsMatch(span)) continue;   // an evaluation: no target runs
                found.Add($"{psi} runs dotnet msbuild with a target");
                continue;
            }
            found.Add($"{psi} runs dotnet {first}");
        }
        return found;
    }
}
