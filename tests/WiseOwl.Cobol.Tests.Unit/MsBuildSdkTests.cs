// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Xml.Linq;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The MSBuild SDK (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md §6.1): COBOL projects outside the repository, built by the dotnet command
/// from the packages of this build and compiled by its compiler. The projects and what is required of them are
/// scripts/release/prove_msbuild.py's, which the release runs in full on the release's own packages.</summary>
public sealed class MsBuildSdkTests
{
    /// <summary>What a change of the compiler, the targets or the tasks can break in a build. The proofs left to the release (packing, templates,
    /// published folders of referencing projects) are of what the .NET SDK does with the files this one makes.</summary>
    private static readonly string[] Proofs = ["one-program", "several-sources", "main-program", "options", "statement", "references", "errors-and-warnings", "up-to-date", "project-changes", "repository", "listing", "single-file", "framework", "design-time"];

    /// <summary>The dotnet commands the proofs start, at most, and how many run side by side.</summary>
    private const int Commands = 140, Parallel = 4;

    [Fact]
    public void CobolProjects_BuildAsTheManualSays()
    {
        string packages = ScratchDirectory.Create("cobol-sdk-packages-");
        try
        {
            foreach (string project in new[] { "WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Sdk" })
            {
                var pack = new ProcessStartInfo("dotnet") { WorkingDirectory = TestRepo.Root };
                foreach (string argument in new[] { "pack", TestRepo.Src(project), "--no-build", "-c", TestRepo.Configuration, "-o", packages, "-nodeReuse:false" })
                    pack.ArgumentList.Add(argument);
                var packed = ProcessObserver.ObserveOrThrow(pack, budget: ObservationBudget.ForChildren(4, 1, $"pack {project}"));
                Assert.True(packed.ExitCode == 0, packed.Stdout + packed.Stderr);
            }

            string compiler = Path.Combine(Path.GetDirectoryName(TestRepo.CobolCommand)!, "cobol.dll");
            var run = PythonInstrument.Run(ObservationBudget.ForChildren(Commands, Parallel, "prove_msbuild.py"),
                TestRepo.Scripts("release", "prove_msbuild.py"), ["--packages", packages, "--compiler", compiler, .. Proofs.SelectMany(p => new[] { "--only", p })]);

            Assert.True(run.ExitCode == 0, run.Stdout + run.Stderr);
            foreach (string proof in Proofs) Assert.Contains($"MSBuild, {proof}: proven", run.Stdout, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(packages); }
    }

    /// <summary>Every option of the command that says how a program is compiled has its property, by the one rule for the names: <c>Cobol</c> and the
    /// option's name. The others are the targets' own business, or .NET has a property for them (the design's §6.1).</summary>
    [Fact]
    public void EveryOption_HasItsProperty()
    {
        string[] ownBusiness = ["--output", "--main", "--library", "--run", "--nist", "--reference", "--build-report", "--assembly-attribute", "--resource", "--key-file", "--public-sign", "--delay-sign", "--warning-as-error", "--warning-not-as-error", "--help", "--version"];
        var targets = XDocument.Load(TestRepo.Src("WiseOwl.Cobol.Sdk", "targets", "WiseOwl.COBOL.targets"));
        var given = targets.Descendants("_CobolOption").Select(o => (Option: o.Attribute("Include")!.Value, Property: o.Attribute("Value")!.Value))
            .Where(o => o.Property.StartsWith("$(Cobol", StringComparison.Ordinal)).ToList();

        Assert.Equal(Program.BuildParser().Command.Options.Where(o => !o.Hidden).Select(o => o.Name.StartsWith("--", StringComparison.Ordinal) ? o.Name : o.Aliases.Single(a => a.StartsWith("--", StringComparison.Ordinal)))
            .Except(ownBusiness).Order(StringComparer.Ordinal), given.Select(o => o.Option).Order(StringComparer.Ordinal));
        Assert.All(given, o => Assert.Equal($"$(Cobol{o.Option.Replace("-", "", StringComparison.Ordinal)})", o.Property, ignoreCase: true));
    }
}
