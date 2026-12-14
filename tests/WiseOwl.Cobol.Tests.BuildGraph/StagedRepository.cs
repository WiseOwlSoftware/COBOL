// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.BuildGraph;

/// <summary>A SCRATCH GIT REPOSITORY HOLDING PART OF THIS ONE, AS COMMITTED, AND THE BUILDS RUN IN IT: where every test of this
/// assembly builds. Each test names the files it stages (<c>TrackedTree.Files</c> of a scope its own class declares, so the drift-rule
/// index and the build-graph target's audit read each test's reads), and the copy is a git repository because a Release build
/// stamps its commit.</summary>
internal sealed class StagedRepository : IDisposable
{
    private StagedRepository(string root) => Root = root;

    /// <summary>The repository's directory.</summary>
    public string Root { get; }

    /// <summary>Copy <paramref name="files"/> (repository-relative, as the working tree holds them) into a new scratch repository,
    /// write <paramref name="written"/> (repository-relative path and text: a project the test declares itself), and commit them.
    /// Fewer than <paramref name="atLeast"/> copied is a broken scope, never a smaller build.</summary>
    public static StagedRepository Stage(string prefix, IReadOnlyList<string> files, int atLeast,
        IReadOnlyDictionary<string, string>? written = null)
    {
        var staged = new StagedRepository(ScratchDirectory.Create(prefix));
        try
        {
            Assert.True(files.Count >= atLeast, $"only {files.Count} file(s) staged — the scope is broken");
            foreach (string rel in files)
            {
                string to = staged.At(rel.Split('/'));
                Directory.CreateDirectory(Path.GetDirectoryName(to)!);
                File.Copy(TestRepo.At(rel.Split('/')), to);
            }
            foreach (var (rel, text) in written ?? new Dictionary<string, string>())
            {
                string to = staged.At(rel.Split('/'));
                Directory.CreateDirectory(Path.GetDirectoryName(to)!);
                File.WriteAllText(to, text);
            }
            Directory.CreateDirectory(staged.At("nuget-feed"));   // nuget.config names this local source
            staged.Git("init", "-q");
            staged.Git("add", "-A");
            staged.Git("-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false", "commit", "-q", "-m", "staged");
            return staged;
        }
        catch
        {
            staged.Dispose();
            throw;
        }
    }

    /// <summary>The staged path of the repository path whose segments are <paramref name="segments"/>.</summary>
    public string At(params string[] segments) => Path.Combine([Root, .. segments]);

    /// <summary>Every file of the staged repository whose name matches <paramref name="pattern"/>, and its last write time.</summary>
    public Dictionary<string, DateTime> WriteTimes(string pattern) =>
        Directory.EnumerateFiles(Root, pattern, SearchOption.AllDirectories).ToDictionary(p => p, File.GetLastWriteTimeUtc);

    /// <summary>A Release build of the staged <paramref name="project"/> (its full path), as the merge group's Release leg builds
    /// it, at detailed verbosity, with no MSBuild setting of the test host's own build leaking into it; <paramref name="arguments"/>
    /// follow the build's own. <paramref name="work"/> says what it builds, for its observation budget.</summary>
    public (int ExitCode, string Log) Build(string project, string work, params string[] arguments)
    {
        var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = Path.GetDirectoryName(project)! };
        Isolate(psi);
        foreach (string arg in (string[])["build", project, "-c", "Release", "--nologo", "-nodeReuse:false", "-v:detailed",
                     "-p:UseSharedCompilation=false", .. arguments])
            psi.ArgumentList.Add(arg);
        var run = ProcessObserver.ObserveOrThrow(psi, budget: ObservationBudget.ForChildren(4, 2, work), runDirectory: Root);
        return (run.ExitCode, run.Stdout + run.Stderr);
    }

    /// <summary>How many times the build whose detailed log is <paramref name="log"/> ran the work of <paramref name="target"/>:
    /// MSBuild says <c>Building target "X" completely</c> (or <c>partially</c>, for one batch of a batched target) when it runs a
    /// target because an output is missing or older than an input, and <c>Skipping target "X"</c> when it finds every output up to
    /// date.</summary>
    public static int Ran(string log, string target) =>
        Regex.Count(log, "Building target \"" + Regex.Escape(target) + "\" (completely|partially)");

    /// <summary>How many times the build whose detailed log is <paramref name="log"/> called <paramref name="target"/> of another
    /// project through the MSBuild task: MSBuild says <c>Project "A" (1:7) is building "B" (1:8) on node 1 (X target(s))</c> once for
    /// each call.</summary>
    public static int Called(string log, string target) =>
        Regex.Count(log, "is building \"[^\"]+\" \\([^)]*\\) on node \\d+ \\(" + Regex.Escape(target) + " target\\(s\\)\\)");

    /// <summary>The last lines of a build's log, for a failure's message.</summary>
    public static string Tail(string log) => string.Join("\n", log.Split('\n').TakeLast(25));

    public void Dispose() => ScratchDirectory.Remove(Root);

    private void Git(params string[] args)
    {
        var psi = new ProcessStartInfo("git") { WorkingDirectory = Root };
        Isolate(psi);
        foreach (string arg in args) psi.ArgumentList.Add(arg);
        var run = ProcessObserver.ObserveOrThrow(psi, runDirectory: Root);
        Assert.True(run.ExitCode == 0, $"git {string.Join(' ', args)} failed in the scratch repository: {run.Stderr}");
    }

    /// <summary>The child sees no MSBuild or git setting of the test host (the outer <c>dotnet test</c> sets MSBuild's paths, and a
    /// git variable would point git at the checkout), no telemetry, and no package audit: the tree's own restore audits its packages,
    /// and a staged copy has no reason to ask the network anything (a build that tests the audit turns it on with
    /// <c>-p:NuGetAudit=true</c>, which a property from the environment yields to).</summary>
    private static void Isolate(ProcessStartInfo psi)
    {
        foreach (string name in psi.Environment.Keys.Where(k => k.StartsWith("MSBUILD", StringComparison.OrdinalIgnoreCase)   // not a COBOL word: an environment variable name
                     || k.StartsWith("GIT_", StringComparison.Ordinal)).ToList())
            psi.Environment.Remove(name);
        psi.Environment["MSBUILDDISABLENODEREUSE"] = "1";
        psi.Environment["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1";
        psi.Environment["DOTNET_NOLOGO"] = "1";
        psi.Environment["NuGetAudit"] = "false";
    }
}
