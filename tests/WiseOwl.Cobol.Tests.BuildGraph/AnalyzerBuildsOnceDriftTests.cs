// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.BuildGraph;

/// <summary>⛔ THE BUILD'S ANALYZER IS BUILT ONCE PER BUILD, AND NOT AGAIN ON AN UNCHANGED TREE.
/// <para>THE FAILURE IT GUARDS. <c>src/WiseOwl.Cobol.Analyzers</c> is an analyzer of every src project (<c>src/Directory.Build.props</c>). The
/// runtime builds its ReadyToRun images with a nested publish per platform (<c>CobolRuntimeReadyToRunImages</c>), and that publish adds
/// global properties of its own: Configuration, RuntimeIdentifier, PublishDir, EnableSourceControlManagerQueries and
/// IncludeSourceRevisionInInformationalVersion. MSBuild hands a referenced project every global property of the build that references
/// it, and can drop only a named list of them. So each nested publish would build the analyzer AGAIN, as another configuration, into the
/// same <c>obj</c>. Two builds would write one assembly at once (CS2012), and the two configurations write different assembly
/// attributes, so every Release build would recompile the analyzer and none on an unchanged tree would be incremental.</para>
/// <para>THE TEST stages the runtime and the analyzer, with the repository files that configure their build, as committed, in a
/// scratch git repository. The repository is what makes the attributes differ: a Release build in one stamps the commit, and the
/// nested publishes do not. It builds the runtime in Release twice at detailed verbosity; that build runs the nested publishes and the
/// analyzer reference together.</para>
/// <list type="number">
/// <item>The first build runs the analyzer's CoreCompile under exactly one configuration.</item>
/// <item>The second build, on an unchanged tree, does not recompile the analyzer, and its assembly in obj is untouched.</item>
/// </list>
/// <para>With a named removal list and nested publishes that build references both are RED: CoreCompile runs in two
/// requests, and both recompile on the second build.</para>
/// <para>WHY HERE, IN ITS OWN TARGET (docs/rearchitecture/DESIGN-landing-pipeline.md section 3.2). The property can
/// change only when a build file or the analyzer changes, so the <c>build-graph</c> target (scripts/build_targets.json) is keyed to
/// those alone and is up to date for every other change. When its key moves the gate runs it in the EXCLUSIVE stage: after the
/// solution build, alone, with every gate slot held, so its two nested Release builds (about 12 s, the first with restore and two
/// crossgen images) never wait on a host loaded by a population.</para></summary>
[Trait("Sweep", "tree")]
public sealed class AnalyzerBuildsOnceDriftTests
{
    /// <summary>What the staged build reads: the two projects and the build files that configure them (the repository's and the
    /// src tree's <c>Directory.Build.props</c> and <c>Directory.Build.targets</c> among them), as committed. Of the Markdown under them
    /// only the analyzer's release-tracking record is a build input (an AdditionalFile, RS2008), and only it is read.</summary>
    private static readonly TreeScope Staged = new(
        Under: ["src/WiseOwl.Cobol.Runtime/", "src/WiseOwl.Cobol.Analyzers/", "src/Directory.Build.", "Directory.Build.",
            "Directory.Packages.props", "global.json", "nuget.config"],
        Kinds: [".cs", ".csproj", ".props", ".targets", ".json", ".config", ".txt", ".pin", ".bin", ".tailor", ".zip",
            "AnalyzerReleases.Shipped.md", "AnalyzerReleases.Unshipped.md"]);

    private const string Analyzers = "WiseOwl.Cobol.Analyzers";

    /// <summary>The start of the analyzer project's CoreCompile, and the request (node:request) that runs it.</summary>
    private static readonly Regex CoreCompile = new(
        @"^\s*(\d+:\d+)>Target ""CoreCompile"" in file ""[^""]*"" from project ""[^""]*" + Regex.Escape(Analyzers) + @"\.csproj""",
        RegexOptions.Multiline | RegexOptions.Compiled);

    [Fact]
    public void OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll()
    {
        using var staged = StagedRepository.Stage("analyzer-once-", TrackedTree.Files(Staged), atLeast: 250);
        string project = staged.At("src", "WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.csproj");
        string dll = staged.At("src", Analyzers, "obj", "Release", "netstandard2.0", Analyzers + ".dll");
        const string work = "a Release build of the runtime";
        var (first, firstLog) = staged.Build(project, work);
        Assert.True(first == 0, "the runtime does not build in Release from a scratch copy:\n" + StagedRepository.Tail(firstLog));
        var (requests, _) = AnalyzerCompiles(firstLog);
        Assert.True(requests.Count == 1, "one Release build ran the analyzer's CoreCompile under " + requests.Count
            + " configurations (requests " + string.Join(", ", requests) + "); a nested build builds it again under its own global "
            + "properties (src/Directory.Build.props, kb/Work PB4950)");
        DateTime before = File.GetLastWriteTimeUtc(dll);
        var (second, secondLog) = staged.Build(project, work);
        var (again, compiled) = AnalyzerCompiles(secondLog);
        Assert.True(second == 0 && compiled == 0 && File.GetLastWriteTimeUtc(dll) == before,
            $"a second Release build on an unchanged tree recompiled the analyzer in {compiled} of requests {string.Join(", ", again)} "
            + "(exit " + second + "): its configurations differ, so no Release build is incremental (kb/Work PB4950)");
    }

    /// <summary>The judge of a build log, on planted logs: a skipped CoreCompile is no compile.</summary>
    [Fact]
    public void TheLogJudge_CountsConfigurationsAndCompiles()
    {
        const string log = """
             2:9>Target "CoreCompile" in file "C:\sdk\Microsoft.CSharp.Core.targets" from project "C:\x\src\WiseOwl.Cobol.Analyzers\WiseOwl.Cobol.Analyzers.csproj" (target "Compile" depends on it):
                 Building target "CoreCompile" completely.
                 Done building target "CoreCompile" in project "WiseOwl.Cobol.Analyzers.csproj".
             2:12>Target "CoreCompile" in file "C:\sdk\Microsoft.CSharp.Core.targets" from project "C:\x\src\WiseOwl.Cobol.Analyzers\WiseOwl.Cobol.Analyzers.csproj" (target "Compile" depends on it):
                 Skipping target "CoreCompile" because all output files are up-to-date with respect to the input files.
                 Done building target "CoreCompile" in project "WiseOwl.Cobol.Analyzers.csproj".
             3:4>Target "CoreCompile" in file "C:\sdk\Microsoft.CSharp.Core.targets" from project "C:\x\src\WiseOwl.Cobol.Runtime\WiseOwl.Cobol.Runtime.csproj" (target "Compile" depends on it):
                 Building target "CoreCompile" completely.
            """;
        var (requests, compiled) = AnalyzerCompiles(log);
        Assert.Equal(["2:9", "2:12"], requests);
        Assert.Equal(1, compiled);
    }

    private static (List<string> Requests, int Compiled) AnalyzerCompiles(string log)
    {
        var requests = new List<string>();
        int compiled = 0;
        foreach (Match m in CoreCompile.Matches(log))
        {
            requests.Add(m.Groups[1].Value);
            string target = log.Substring(m.Index + m.Length, Math.Min(2000, log.Length - m.Index - m.Length));
            int done = target.IndexOf("Done building target", StringComparison.Ordinal);
            if (Regex.IsMatch(done < 0 ? target : target[..done], @"Building target ""CoreCompile"" (completely|partially)")) compiled++;
        }
        return (requests, compiled);
    }
}
