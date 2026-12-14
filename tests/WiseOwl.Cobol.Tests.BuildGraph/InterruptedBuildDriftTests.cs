// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.BuildGraph;

/// <summary>⛔ A BUILD STOPPED WHILE A STEP WROTE ITS OUTPUT LEAVES NOTHING THE NEXT BUILD TRUSTS (DESIGN-test-build-ci.md section
/// 3.16).
/// <para>THE FAILURE IT REPLAYS. A build stopped while a step writes (a kill, a cancelled gate) leaves the step's output torn, at 0
/// bytes, cut short or whole in length with bytes never written, and newer than every input. A build that trusts an output by its
/// write time keeps it and hands it on: a torn ReadyToRun image of the runtime reaches every referencing project, and every program
/// fails to compile with an error on every runtime name and no message naming the file; a torn compile output fails every compile
/// that reads it; a generated attribute file stopped at 0 bytes compiles, without a word, into an assembly with no version.</para>
/// <para>THE TEST stages the runtime and the build files that configure it, as committed, in a scratch git repository, with a minimal
/// executable beside them (the probe: the runtime is a library, with no application host and no runtime configuration), and builds
/// both in Release. A second build of the unchanged tree runs no compile and no crossgen, writes no output again, rewrites no
/// completion record and calls the records' reader and writer not once (what keeps an unchanged build's cost). Then each output in turn is torn as a stopped writer leaves it, with a write time newer than every input, after
/// every output a case before it left torn is put back as it was finished, and its project is built again. Every output, and every
/// copy of it, must then be the finished file:</para>
/// <list type="number">
/// <item>The runtime's ReadyToRun image: crossgen's at 0 bytes, the publish's copy cut short, the output's copy with its second half
/// never written; and the dependency file the runtime's publish writes for itself, cut short.</item>
/// <item>The probe's compile outputs: its assembly cut short, its symbols with their second half never written, its reference
/// assembly cut short, and the copy of it that referencing projects compile against cut short (that copy compares the MVID alone,
/// which a reference assembly carries in its first section).</item>
/// <item>The probe's generated attribute files (the project's at 0 bytes, the target framework's cut short), its application host
/// cut short, its deps.json with its second half never written and its runtimeconfig.json cut short.</item>
/// <item>The runtime's publish copy, cut short, handed to a copy with no publish before it (what a referencing project's build with
/// BuildProjectReferences=false asks of the runtime: <c>GetCopyToOutputDirectoryItems</c>): an error that names the file.</item>
/// </list>
/// <para>Every case's finding is collected and reported together, so a build that trusts torn files names each output it trusts. A
/// build that trusts an output by its write time alone fails every case.</para></summary>
[Trait("Sweep", "tree")]
public sealed class InterruptedBuildDriftTests
{
    /// <summary>What the staged build reads: the runtime, the analyzer every src project builds with, and the build files that configure
    /// them (the repository's and the src tree's <c>Directory.Build.props</c> and <c>Directory.Build.targets</c> among them), as
    /// committed. Of the Markdown under them only the analyzer's release-tracking record is a build input (an AdditionalFile, RS2008),
    /// and only it is read.</summary>
    private static readonly TreeScope Staged = new(
        Under: ["src/WiseOwl.Cobol.Runtime/", "src/WiseOwl.Cobol.Analyzers/", "src/Directory.Build.", "Directory.Build.",
            "Directory.Packages.props", "global.json", "nuget.config"],
        Kinds: [".cs", ".csproj", ".props", ".targets", ".json", ".config", ".txt", ".pin", ".bin", ".tailor", ".zip",
            "AnalyzerReleases.Shipped.md", "AnalyzerReleases.Unshipped.md"]);

    private const string Image = "WiseOwl.Cobol.Runtime.dll";

    /// <summary>The probe: a minimal executable at the staged repository's root, so the repository's own build files are its only
    /// ones.</summary>
    private const string Probe = "Probe";

    private static readonly Dictionary<string, string> ProbeFiles = new()
    {
        [$"{Probe}/{Probe}.csproj"] = "<Project Sdk=\"Microsoft.NET.Sdk\">\n  <PropertyGroup>\n    <OutputType>Exe</OutputType>\n  </PropertyGroup>\n</Project>\n",
        [$"{Probe}/Program.cs"] = "return 0;\n",
    };

    /// <summary>The steps whose work a build of the unchanged tree must not run again.</summary>
    private static readonly string[] Steps = ["CoreCompile", "_CreateR2RImages"];

    /// <summary>The completion records' one reader and writer, the target of the repository's <c>Directory.Build.targets</c> every
    /// record hook calls.</summary>
    private const string RecordTarget = "CompletionRecord";

    [Fact]
    public void ABuildStoppedWhileAStepWroteItsOutput_LeavesNothingTheNextBuildTrusts()
    {
        using var staged = StagedRepository.Stage("interrupted-build-", TrackedTree.Files(Staged), atLeast: 250, written: ProbeFiles);
        string runtime = staged.At("src", "WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.csproj");
        string probe = staged.At(Probe, Probe + ".csproj");
        string Work(string project) => project == runtime ? "a Release build of the runtime" : "a Release build of a minimal executable";
        foreach (string project in (string[])[runtime, probe])
        {
            var (exit, log) = staged.Build(project, Work(project));
            Assert.True(exit == 0, $"{Path.GetFileName(project)} does not build in Release from a scratch copy:\n" + StagedRepository.Tail(log));
        }
        RuntimeOutputs images = RuntimeOutputs.Of(Path.GetDirectoryName(runtime)!);
        Outputs outputs = Outputs.Of(Path.GetDirectoryName(probe)!);
        var finished = images.All.Concat(outputs.All).ToDictionary(p => p, p => (Bytes: File.ReadAllBytes(p), Written: File.GetLastWriteTimeUtc(p)));
        byte[] image = finished[images.Crossgen].Bytes;
        Assert.All(images.Images, p => Assert.True(image.AsSpan().SequenceEqual(finished[p].Bytes), $"{p} is not crossgen's image"));

        var records = Records(staged.Root);
        foreach (string project in (string[])[runtime, probe])
        {
            var (exit, log) = staged.Build(project, Work(project));
            string[] ran = [.. Steps.Where(step => StagedRepository.Ran(log, step) > 0)];
            Assert.True(exit == 0 && ran.Length == 0, $"a build of the unchanged tree ran {string.Join(" and ", ran)} in "
                + $"{Path.GetFileName(project)} again (exit {exit}): an output does not match its completion record, so no build is "
                + "incremental\n" + StagedRepository.Tail(log));
            int calls = StagedRepository.Called(log, RecordTarget);
            Assert.True(calls == 0, $"a build of the unchanged tree called {RecordTarget} {calls} times in {Path.GetFileName(project)}: "
                + "a hook found an output newer than its record, or one missing, so every build pays for the record's reader or writer\n"
                + StagedRepository.Tail(log));
        }
        string[] rewritten = [.. finished.Keys.Where(p => File.GetLastWriteTimeUtc(p) != finished[p].Written)
            .Concat(Records(staged.Root).Where(r => !records.TryGetValue(r.Key, out DateTime w) || w != r.Value).Select(r => r.Key))];
        Assert.True(rewritten.Length == 0, "a build of the unchanged tree wrote again: " + string.Join(", ", rewritten));

        var findings = new List<string>();
        void Replay(string output, string project, string torn, byte[] tornBytes, string[] arguments, Func<int, string, string?> judge)
        {
            foreach (var (path, done) in finished)
                if (!File.Exists(path) || !done.Bytes.AsSpan().SequenceEqual(File.ReadAllBytes(path)))
                {
                    File.WriteAllBytes(path, done.Bytes);
                    File.SetLastWriteTimeUtc(path, done.Written);
                }
            File.WriteAllBytes(torn, tornBytes);
            File.SetLastWriteTimeUtc(torn, DateTime.UtcNow);   // newer than every input, as a stopped writer leaves it
            var (code, text) = staged.Build(project, Work(project), arguments);
            if (judge(code, text) is { } finding)
                findings.Add($"{output}: {finding}");
        }
        string? Whole(int code, string text) =>
            code != 0 ? $"the build failed (exit {code}):\n{StagedRepository.Tail(text)}"
            : finished.Where(f => !File.Exists(f.Key) || !f.Value.Bytes.AsSpan().SequenceEqual(File.ReadAllBytes(f.Key))).Select(f => f.Key)
                .ToList() is { Count: > 0 } torn
                ? "the build kept a torn file: " + string.Join(", ", torn.Select(p =>
                    $"{p} ({(File.Exists(p) ? new FileInfo(p).Length : 0)} of {finished[p].Bytes.Length} bytes)"))
                : null;
        byte[] CutShort(string path) => finished[path].Bytes[..(finished[path].Bytes.Length / 2)];
        byte[] SecondHalfUnwritten(string path)
        {
            byte[] bytes = [.. finished[path].Bytes];
            Array.Clear(bytes, bytes.Length / 2, bytes.Length - bytes.Length / 2);
            return bytes;
        }

        Replay("crossgen's image, 0 bytes", runtime, images.Crossgen, [], [], Whole);
        Replay("the publish's copy of the image, cut short", runtime, images.Published, CutShort(images.Published), [], Whole);
        Replay("the output's copy of the image, its second half never written", runtime, images.Output, SecondHalfUnwritten(images.Output), [], Whole);
        Replay("the publish's own deps.json file, cut short", runtime, images.PublishDependencies, CutShort(images.PublishDependencies), [], Whole);
        Replay("the compiled assembly, cut short", probe, outputs.Assembly, CutShort(outputs.Assembly), [], Whole);
        Replay("its symbols, their second half never written", probe, outputs.Symbols, SecondHalfUnwritten(outputs.Symbols), [], Whole);
        Replay("its reference assembly, cut short", probe, outputs.ReferenceAssembly, CutShort(outputs.ReferenceAssembly), [], Whole);
        Replay("the reference assembly's copy, cut short", probe, outputs.ReferenceCopy, CutShort(outputs.ReferenceCopy), [], Whole);
        Replay("the project's generated attributes, 0 bytes", probe, outputs.AssemblyInfo, [], [], Whole);
        Replay("the target framework's generated attribute, cut short", probe, outputs.FrameworkAttribute, CutShort(outputs.FrameworkAttribute), [], Whole);
        Replay("the application host, cut short", probe, outputs.AppHost, CutShort(outputs.AppHost), [], Whole);
        Replay("the deps.json file, its second half never written", probe, outputs.Dependencies, SecondHalfUnwritten(outputs.Dependencies), [], Whole);
        Replay("the runtimeconfig.json file, cut short", probe, outputs.RuntimeConfiguration, CutShort(outputs.RuntimeConfiguration), [], Whole);
        Replay("the publish's copy of the image, cut short, handed to a copy with no publish before it", runtime, images.Published,
            CutShort(images.Published), ["-t:GetCopyToOutputDirectoryItems"], (code, text) =>
                code != 0 && text.Contains($"The ReadyToRun runtime image {images.Published} is not one its publish finished", StringComparison.Ordinal)
                    ? null
                    : $"no error named the torn image (exit {code}): a referencing build copies it on\n{StagedRepository.Tail(text)}");

        Assert.True(findings.Count == 0, "a build after one stopped while a step wrote its output trusted the torn file:\n" + string.Join("\n", findings));
    }

    /// <summary>The log rules the second build is judged by, on planted lines: a target MSBuild finds up to date is no run, and each
    /// batch of a batched target it runs is one; a call of another project's target is one line where it starts, not the line where
    /// it ends, and a call of another target is none.</summary>
    [Fact]
    public void TheLogRules_CountTheRunsAndCallsOfATarget()
    {
        const string log = """
             1:7>Target "CoreCompile" in file "C:\sdk\Microsoft.CSharp.Core.targets" from project "C:\x\Probe\Probe.csproj" (target "Compile" depends on it):
                 Skipping target "CoreCompile" because all output files are up-to-date with respect to the input files.
             3:5>Target "_CreateR2RImages" in file "C:\sdk\Microsoft.NET.Publish.targets" from project "C:\x\src\WiseOwl.Cobol.Runtime\WiseOwl.Cobol.Runtime.csproj" (target "CreateReadyToRunImages" depends on it):
                 Building target "_CreateR2RImages" partially, because some output files are out of date with respect to their input files.
                 Building target "_CreateR2RImages" completely.
             4:2>Target "CoreCompile" in file "C:\sdk\Microsoft.CSharp.Core.targets" from project "C:\x\src\WiseOwl.Cobol.Runtime\WiseOwl.Cobol.Runtime.csproj" (target "Compile" depends on it):
                 Building target "CoreCompile" completely.
             1:7>Project "C:\x\Probe\Probe.csproj" (1:7) is building "C:\x\Directory.Build.targets" (1:8) on node 1 (CompletionRecord target(s)).
             1:8>Done Building Project "C:\x\Directory.Build.targets" (CompletionRecord target(s)).
             1:7>Project "C:\x\Probe\Probe.csproj" (1:7) is building "C:\x\Directory.Build.targets" (1:9) on node 1 (CompletionRecordWrite target(s)).
            """;
        Assert.Equal(1, StagedRepository.Ran(log, "CoreCompile"));
        Assert.Equal(2, StagedRepository.Ran(log, "_CreateR2RImages"));
        Assert.Equal(0, StagedRepository.Ran(log, "_CreateAppHost"));
        Assert.Equal(1, StagedRepository.Called(log, RecordTarget));
        Assert.Equal(0, StagedRepository.Called(log, "Publish"));
    }

    /// <summary>Every completion record under <paramref name="root"/> and its write time.</summary>
    private static Dictionary<string, DateTime> Records(string root) =>
        Directory.EnumerateFiles(root, "*.completion", SearchOption.AllDirectories).ToDictionary(p => p, p => File.GetLastWriteTimeUtc(p));

    /// <summary>What a Release build of the runtime finished for its first platform. Its images: crossgen's
    /// (<c>obj/Release/&lt;tfm&gt;/&lt;rid&gt;/R2R/</c>), the publish's copy (<c>bin/ReadyToRun/&lt;rid&gt;/</c>) and the output's copy
    /// (<c>bin/Release/&lt;tfm&gt;/ReadyToRun/&lt;rid&gt;/</c>). And the dependency file its publish writes for itself
    /// (<c>obj/Release/&lt;tfm&gt;/&lt;rid&gt;/</c>) with the publish's copy of it. Each is found, never assumed: a layout the build does
    /// not make fails here by name.</summary>
    private sealed record RuntimeOutputs(string Crossgen, string Published, string Output, string PublishDependencies,
        string PublishedDependencies)
    {
        public IEnumerable<string> Images => [Crossgen, Published, Output];

        public IEnumerable<string> All => [.. Images, PublishDependencies, PublishedDependencies];

        public static RuntimeOutputs Of(string runtime)
        {
            string published = Directory.GetDirectories(Path.Combine(runtime, "bin", "ReadyToRun")).Order(StringComparer.Ordinal)
                .Select(d => Path.Combine(d, Image)).First(File.Exists);
            string rid = Path.GetFileName(Path.GetDirectoryName(published)!);
            string tfm = Path.GetFileName(Assert.Single(Directory.GetDirectories(Path.Combine(runtime, "bin", "Release"))));
            string dependencies = Path.ChangeExtension(Image, ".deps.json");
            RuntimeOutputs found = new(Path.Combine(runtime, "obj", "Release", tfm, rid, "R2R", Image), published,
                Path.Combine(runtime, "bin", "Release", tfm, "ReadyToRun", rid, Image),
                Path.Combine(runtime, "obj", "Release", tfm, rid, dependencies), Path.Combine(Path.GetDirectoryName(published)!, dependencies));
            Assert.All(found.All, p => Assert.True(File.Exists(p), $"the Release build made no {p}"));
            return found;
        }
    }

    /// <summary>The files a Release build of the probe finished. In <c>obj/Release/&lt;tfm&gt;/</c>: the compile's assembly, symbols
    /// and reference assembly (<c>refint/</c>), the copy of the reference assembly referencing projects compile against (<c>ref/</c>),
    /// the two generated attribute files and the application host, whose name is the platform's. In <c>bin/Release/&lt;tfm&gt;/</c>: the
    /// deps.json and runtimeconfig.json files and the output's copies of the assembly, its symbols and its host. Each is found, never
    /// assumed (the host by its name without the platform's extension): a layout the build does not make fails here by name.</summary>
    private sealed record Outputs(string Assembly, string Symbols, string ReferenceAssembly, string ReferenceCopy, string AssemblyInfo,
        string FrameworkAttribute, string AppHost, string Dependencies, string RuntimeConfiguration, string OutputAssembly,
        string OutputSymbols, string OutputAppHost)
    {
        public IEnumerable<string> All => [Assembly, Symbols, ReferenceAssembly, ReferenceCopy, AssemblyInfo, FrameworkAttribute, AppHost,
            Dependencies, RuntimeConfiguration, OutputAssembly, OutputSymbols, OutputAppHost];

        public static Outputs Of(string probe)
        {
            string tfm = Path.GetFileName(Assert.Single(Directory.GetDirectories(Path.Combine(probe, "bin", "Release"))));
            string obj = Path.Combine(probe, "obj", "Release", tfm), bin = Path.Combine(probe, "bin", "Release", tfm);
            string host = Assert.Single(Directory.GetFiles(obj, "apphost*"), p => Path.GetFileNameWithoutExtension(p) == "apphost");
            Outputs found = new(Path.Combine(obj, Probe + ".dll"), Path.Combine(obj, Probe + ".pdb"),
                Path.Combine(obj, "refint", Probe + ".dll"), Path.Combine(obj, "ref", Probe + ".dll"),
                Path.Combine(obj, Probe + ".AssemblyInfo.cs"), Assert.Single(Directory.GetFiles(obj, "*.AssemblyAttributes.cs")), host,
                Path.Combine(bin, Probe + ".deps.json"), Path.Combine(bin, Probe + ".runtimeconfig.json"), Path.Combine(bin, Probe + ".dll"),
                Path.Combine(bin, Probe + ".pdb"), Path.Combine(bin, Probe + Path.GetExtension(host)));
            Assert.All(found.All, p => Assert.True(File.Exists(p), $"the Release build made no {p}"));
            return found;
        }
    }
}
