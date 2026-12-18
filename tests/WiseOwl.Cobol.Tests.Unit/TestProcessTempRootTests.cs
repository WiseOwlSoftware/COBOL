// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB7255: every test process has ONE temporary root of its own (<see cref="ScratchDirectory.Root"/>), which
/// <see cref="Path.GetTempPath"/> names in the process and in every process it starts, and the root goes when the process
/// ends. The first fact holds it in this process; the next two start a child TEST HOST (<c>dotnet vstest</c> running that
/// first fact alone) and read what it found: a host of its own makes its own root and removes it at exit, and a host this
/// process starts with the root in its environment inherits it and leaves it in place. The last holds it for a Python
/// child, the language of the harness scripts tests run.
/// </summary>
public sealed class TestProcessTempRootTests
{
    /// <summary>The variable that asks <see cref="ThisProcess_HasItsOwnTempRoot_AndTheTempPathNamesIt"/> to write what it
    /// found to a file, for the test that started it as a child.</summary>
    private const string ReportVariable = "WISEOWL_COBOL_TEST_TEMP_ROOT_REPORT";

    [Fact]
    public void ThisProcess_HasItsOwnTempRoot_AndTheTempPathNamesIt()
    {
        string root = ScratchDirectory.Root;
        Assert.True(Directory.Exists(root), $"the root {root} does not exist");
        Assert.Equal(Path.Combine(ScratchDirectory.SystemTemp, "wiseowl-tests"), ScratchDirectory.HostsRoot);
        Assert.Equal(ScratchDirectory.HostsRoot, Path.GetDirectoryName(root));
        Assert.Equal(root + Path.DirectorySeparatorChar, Path.GetTempPath());
        foreach (string variable in ScratchDirectory.TempVariables)
            Assert.Equal(root, Environment.GetEnvironmentVariable(variable));
        Assert.Equal(root, Environment.GetEnvironmentVariable(ScratchDirectory.RootVariable));
        Assert.StartsWith(root + Path.DirectorySeparatorChar, FileHarness.Tmp("root"), StringComparison.Ordinal);
        Assert.True(LockIsHeld(root), $"nothing holds the lock of the root {root}, so the next test process would reap it");

        if (Environment.GetEnvironmentVariable(ReportVariable) is { Length: > 0 } report)
            File.WriteAllLines(report, [root, Path.GetTempPath(), ScratchDirectory.Inherited ? "inherited" : "own"]);
    }

    [Fact]
    public void ATestHostOfItsOwn_MakesItsOwnRoot_AndRemovesItWhenItExits()
    {
        string scratch = ScratchDirectory.Create("temp-root-own-");
        try
        {
            string report = Path.Combine(scratch, "report.txt");
            var (childRoot, childTemp, how) = RunChildHost(report, inherit: false);

            Assert.Equal("own", how);
            Assert.NotEqual(ScratchDirectory.Root, childRoot);
            Assert.Equal(ScratchDirectory.HostsRoot, Path.GetDirectoryName(childRoot));
            Assert.Equal(childRoot + Path.DirectorySeparatorChar, childTemp);
            Assert.False(Directory.Exists(childRoot), $"the child test host's root {childRoot} outlived it");
            Assert.False(File.Exists(childRoot + ".lock"), $"the child test host's lock file {childRoot}.lock outlived it");
        }
        finally { ScratchDirectory.Remove(scratch); }
    }

    [Fact]
    public void ATestHostThisProcessStarts_InheritsTheRoot_AndLeavesItInPlace()
    {
        string scratch = ScratchDirectory.Create("temp-root-inherit-");
        try
        {
            string report = Path.Combine(scratch, "report.txt");
            var (childRoot, childTemp, how) = RunChildHost(report, inherit: true);

            Assert.Equal("inherited", how);
            Assert.Equal(ScratchDirectory.Root, childRoot);
            Assert.Equal(ScratchDirectory.Root + Path.DirectorySeparatorChar, childTemp);
            Assert.True(Directory.Exists(ScratchDirectory.Root), "the child test host removed the root it inherited");
            Assert.True(LockIsHeld(ScratchDirectory.Root), "the child test host released the lock of the root it inherited");
        }
        finally { ScratchDirectory.Remove(scratch); }
    }

    [Fact]
    public void APythonChild_MakesItsTemporaryFilesUnderTheRoot()
    {
        var psi = new ProcessStartInfo(PythonInstrument.Interpreter.Value);
        psi.ArgumentList.Add("-c");
        psi.ArgumentList.Add("import tempfile; print(tempfile.gettempdir())");
        var run = ProcessObserver.ObserveOrThrow(psi);
        Assert.Equal(0, run.ExitCode);
        Assert.Equal(ScratchDirectory.Root, Path.TrimEndingDirectorySeparator(run.Stdout.Trim()),
            OperatingSystem.IsWindows() ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal);
    }

    /// <summary>Run <see cref="ThisProcess_HasItsOwnTempRoot_AndTheTempPathNamesIt"/> alone in a child test host and
    /// return what it wrote to <paramref name="report"/>. With <paramref name="inherit"/> the child gets this process's
    /// environment; without it, the environment of a test run started from outside (no root variable, the temp variables
    /// naming the system temp directory). Either way the variables that narrow a <c>dotnet test</c> run are removed, as
    /// <c>scripts/test_population.py</c>'s scrub removes them (a CI shard number would deal the one test to another
    /// shard).</summary>
    private static (string Root, string Temp, string How) RunChildHost(string report, bool inherit)
    {
        var psi = new ProcessStartInfo(DotnetHost()) { WorkingDirectory = Path.GetDirectoryName(report)! };
        psi.ArgumentList.Add("vstest");
        psi.ArgumentList.Add(typeof(TestProcessTempRootTests).Assembly.Location);
        psi.ArgumentList.Add($"--TestCaseFilter:FullyQualifiedName={typeof(TestProcessTempRootTests).FullName}.{nameof(ThisProcess_HasItsOwnTempRoot_AndTheTempPathNamesIt)}");
        foreach (string name in psi.Environment.Keys.ToList())
            if (name.StartsWith("VSTEST", StringComparison.OrdinalIgnoreCase)
                || name.Equals("RUNSETTINGSFILEPATH", StringComparison.OrdinalIgnoreCase)
                || name.Equals(WiseOwl.Cobol.Tests.Shared.Gate.GateShard.Variable, StringComparison.OrdinalIgnoreCase))
                psi.Environment.Remove(name);
        if (!inherit)
        {
            psi.Environment.Remove(ScratchDirectory.RootVariable);
            foreach (string variable in ScratchDirectory.TempVariables)
                psi.Environment[variable] = ScratchDirectory.SystemTemp;
        }
        psi.Environment[ReportVariable] = report;

        var run = ProcessObserver.ObserveOrThrow(psi, budget: ObservationBudget.ForChildren(1, 1, "a child test host"));
        Assert.True(run.ExitCode == 0, $"the child test host failed (exit {run.ExitCode}):\n{run.Stdout}\n{run.Stderr}");
        Assert.True(File.Exists(report), $"the child test host ran no test that wrote {report}:\n{run.Stdout}");
        string[] lines = File.ReadAllLines(report);
        Assert.Equal(3, lines.Length);
        return (lines[0], lines[1], lines[2]);
    }

    /// <summary>Whether the lock file of <paramref name="root"/> is held: an exclusive open is refused while its owner lives.</summary>
    private static bool LockIsHeld(string root)
    {
        try
        {
            using var probe = new FileStream(root + ".lock", FileMode.Open, FileAccess.ReadWrite, FileShare.None, bufferSize: 1);
            return false;
        }
        catch (FileNotFoundException) { return false; }
        catch (IOException) { return true; }
    }

    /// <summary>The <c>dotnet</c> host the test run was started by (<c>DOTNET_HOST_PATH</c>), else the one on <c>PATH</c>.</summary>
    private static string DotnetHost() =>
        Environment.GetEnvironmentVariable("DOTNET_HOST_PATH") is { Length: > 0 } host && File.Exists(host) ? host : "dotnet";
}
