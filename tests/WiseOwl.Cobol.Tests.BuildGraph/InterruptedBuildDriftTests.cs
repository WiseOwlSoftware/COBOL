// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.BuildGraph;

/// <summary>⛔ A BUILD STOPPED WHILE IT WROTE AN OUTPUT LEAVES NOTHING THE NEXT BUILD TRUSTS (DESIGN-test-build-ci.md section 3.16).
/// <para>THE FAILURE IT REPLAYS. A build stopped while crossgen writes the runtime's ReadyToRun image (a kill, a cancelled gate)
/// leaves the image torn, at 0 bytes or cut short, newer than every input. A build that trusts an output by its write time finds
/// every output up to date, keeps the torn image, copies it into the runtime's <c>bin/ReadyToRun/&lt;rid&gt;/</c> and every
/// referencing project's <c>ReadyToRun/&lt;rid&gt;/</c>, and the compiler references it: every program fails to compile with an
/// error on every runtime name, and no message names the file.</para>
/// <para>THE TEST stages the runtime and the build files that configure it, as committed, in a scratch git repository, builds it in
/// Release, and keeps the three images that build finished: crossgen's, the publish's copy in <c>bin/ReadyToRun/&lt;rid&gt;/</c> and
/// the output's copy in <c>ReadyToRun/&lt;rid&gt;/</c>. A build of the unchanged tree writes no image again. Then each image in turn is
/// torn as a stopped writer leaves one, with a write time newer than every input, after every image is put back as it was
/// finished, and the runtime built again:</para>
/// <list type="number">
/// <item>Crossgen's image, 0 bytes: crossgen compiles it again, and each copy is the finished image.</item>
/// <item>The publish's copy, cut short: the publish copies it again, and so does the output.</item>
/// <item>The output's copy, whole in length with its second half never written: the build copies it again.</item>
/// <item>The publish's copy, cut short, handed to a copy with no publish before it (what a referencing project's build with
/// BuildProjectReferences=false asks of the runtime: <c>GetCopyToOutputDirectoryItems</c>): an error that names the file.</item>
/// </list>
/// <para>Every step's finding is collected and reported together, so a build that trusts torn files names each step that does.
/// A build that trusts an output by its write time alone fails all four.</para></summary>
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
    private const string Work = "a Release build of the runtime";

    [Fact]
    public void ABuildStoppedWhileItWroteAnImage_LeavesNoTornImageTheNextBuildTrusts()
    {
        using var staged = StagedRepository.Stage("interrupted-build-", TrackedTree.Files(Staged), atLeast: 250);
        string project = staged.At("src", "WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Runtime.csproj");
        var (exit, log) = staged.Build(project, Work);
        Assert.True(exit == 0, "the runtime does not build in Release from a scratch copy:\n" + StagedRepository.Tail(log));
        Images images = Images.Of(Path.GetDirectoryName(project)!);
        var finished = images.All.ToDictionary(p => p, p => (Bytes: File.ReadAllBytes(p), Written: File.GetLastWriteTimeUtc(p)));
        byte[] image = finished[images.Crossgen].Bytes;
        Assert.All(images.All, p => Assert.True(image.AsSpan().SequenceEqual(finished[p].Bytes), $"{p} is not crossgen's image"));

        (exit, log) = staged.Build(project, Work);
        Assert.True(exit == 0 && File.GetLastWriteTimeUtc(images.Crossgen) == finished[images.Crossgen].Written,
            $"a build of the unchanged tree wrote crossgen's image again (exit {exit}): the completion record does not match the "
            + "image it recorded, so no build is incremental\n" + StagedRepository.Tail(log));

        var findings = new List<string>();
        void Replay(string step, string torn, byte[] tornBytes, string[] arguments, Func<int, string, string?> judge)
        {
            foreach (var (path, done) in finished)
            {
                File.WriteAllBytes(path, done.Bytes);
                File.SetLastWriteTimeUtc(path, done.Written);
            }
            File.WriteAllBytes(torn, tornBytes);
            File.SetLastWriteTimeUtc(torn, DateTime.UtcNow);   // newer than every input, as a stopped writer leaves it
            var (code, text) = staged.Build(project, Work, arguments);
            if (judge(code, text) is { } finding)
                findings.Add($"{step}: {finding}");
        }
        string? Whole(int code, string text) =>
            code != 0 ? $"the build failed (exit {code}):\n{StagedRepository.Tail(text)}"
            : images.All.Where(p => !image.AsSpan().SequenceEqual(File.ReadAllBytes(p))).ToList() is { Count: > 0 } torn
                ? "the build kept a torn image: " + string.Join(", ", torn.Select(p => $"{p} ({new FileInfo(p).Length} of {image.Length} bytes)"))
                : null;

        Replay("crossgen's image, 0 bytes", images.Crossgen, [], [], Whole);
        Replay("the publish's copy, cut short", images.Published, image[..(image.Length / 2)], [], Whole);
        byte[] unwritten = [.. image];
        Array.Clear(unwritten, unwritten.Length / 2, unwritten.Length - unwritten.Length / 2);
        Replay("the output's copy, its second half never written", images.Output, unwritten, [], Whole);
        Replay("the publish's copy, cut short, handed to a copy with no publish before it", images.Published,
            image[..(image.Length / 2)], ["-t:GetCopyToOutputDirectoryItems"], (code, text) =>
                code != 0 && text.Contains($"The ReadyToRun runtime image {images.Published} is not one its publish finished", StringComparison.Ordinal)
                    ? null
                    : $"no error named the torn image (exit {code}): a referencing build copies it on\n{StagedRepository.Tail(text)}");

        Assert.True(findings.Count == 0, "a build after one stopped while it wrote an image trusted the torn file:\n" + string.Join("\n", findings));
    }

    /// <summary>The images a Release build of the runtime finished for its first platform: crossgen's
    /// (<c>obj/Release/&lt;tfm&gt;/&lt;rid&gt;/R2R/</c>), the publish's copy (<c>bin/ReadyToRun/&lt;rid&gt;/</c>) and the output's copy
    /// (<c>bin/Release/&lt;tfm&gt;/ReadyToRun/&lt;rid&gt;/</c>). Each is found, never assumed: a layout the build does not make fails
    /// here by name.</summary>
    private sealed record Images(string Crossgen, string Published, string Output)
    {
        public IEnumerable<string> All => [Crossgen, Published, Output];

        public static Images Of(string runtime)
        {
            string published = Directory.GetDirectories(Path.Combine(runtime, "bin", "ReadyToRun")).Order(StringComparer.Ordinal)
                .Select(d => Path.Combine(d, Image)).First(File.Exists);
            string rid = Path.GetFileName(Path.GetDirectoryName(published)!);
            string tfm = Path.GetFileName(Assert.Single(Directory.GetDirectories(Path.Combine(runtime, "bin", "Release"))));
            Images found = new(Path.Combine(runtime, "obj", "Release", tfm, rid, "R2R", Image), published,
                Path.Combine(runtime, "bin", "Release", tfm, "ReadyToRun", rid, Image));
            Assert.All(found.All, p => Assert.True(File.Exists(p), $"the Release build made no {p}"));
            return found;
        }
    }
}
