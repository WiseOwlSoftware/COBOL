// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The provider's re-locate: a located repository file replaced before the provider reads it a
/// second time is located again, and a replacement that does not carry the unit is reported as the REPLACED file it is
/// (REPO-3, COBOL5964), never as a malformed record (REPO-4, COBOL5965). Each test replaces the file between the locator's
/// read and the provider's <c>Load</c>, as a concurrent build would (DESIGN-external-repository §7.4, §7.5).
/// <para>Every replacement keeps the file's length (unit names of one length) and its last write time (set
/// back to the first build's), the case of a build written inside one tick of the file system's clock. The locator's facts
/// are keyed on those two, so the re-locate must read the file, not its cache; before the fix this held only when the host
/// happened to put the two writes in different ticks.</para>
/// </summary>
public sealed class RepositoryRelocateTests : WiseOwlCobolTestBase
{
    private static byte[] Module(params string[] programs)
    {
        string units = string.Join(", ", programs.Select(p => $"\"{RepositoryIndex.EncodeUnit(RepositoryUnitKind.Program, p, p).Replace("\\", "\\\\", StringComparison.Ordinal)}\""));
        return RepositoryIndexTests.Compile(
            $"[assembly: WiseOwl.Cobol.Runtime.Repository.CobolRepository({CobolRepositoryAttribute.CurrentSchemaVersion}, \"{RuntimeAbi.Version}\", "
            + $"{RuntimeAbi.CallAbi}, Registrar = \"Cobol.M.__CobolModule\", Units = new string[] {{ {units} }})]");
    }

    /// <summary>Locate PAY in <paramref name="first"/>, replace the file with <paramref name="replacement"/> at the first build's
    /// last write time, then ask the provider to load the stale entry, which none of these replacements lets it load: the
    /// findings the load reported.</summary>
    private IReadOnlyList<string> LoadAfterReplacing(byte[] first, byte[] replacement)
    {
        string path = Path.Combine(TempDir, "PAY.dll");
        File.WriteAllBytes(path, first);
        DateTime stamp = File.GetLastWriteTimeUtc(path);
        var entry = RepositoryLocator.Find(TempDir, RepositoryUnitKind.Program, "PAY").Entry!;
        File.WriteAllBytes(path, replacement);
        File.SetLastWriteTimeUtc(path, stamp);
        var edition = new EditionContext(EditionInfo.Of(2023));
        var provider = new RepositoryIndexCache(
            new RepositorySearchSpace([TempDir], DirectoriesNamed: true, [], OutputPath: null, Check: false, new Inputs()), edition);
        var load = typeof(RepositoryIndexCache).GetMethod("Load", BindingFlags.Instance | BindingFlags.NonPublic)!;
        Assert.Null(load.Invoke(provider, [entry, true, false]));
        return edition.Records.Select(d => $"{d.Code} {d.Message}").ToList();
    }

    /// <summary>A rebuild that still carries PAY, written in the first build's clock tick at the same length, is located again
    /// and judged as any entry: the module images here carry the index and no signature records, so the new build answers
    /// REPO-8 (COBOL5968), the finding of a READ build. Answered from the stale facts it was REPO-3 (COBOL5964) "replaced while
    /// this compilation read it", a refusal of a file that is fine.</summary>
    [Fact]
    public void AFileRebuiltInOneClockTickThatStillCarriesTheUnit_IsReadAsTheNewBuild()
    {
        byte[] first = Module("PAY", "QQ1"), rebuild = Module("PAY", "QQ2");
        Assert.Equal(first.Length, rebuild.Length);   // the same-tick case: the stamp and the length both match
        var findings = LoadAfterReplacing(first, rebuild);
        string finding = Assert.Single(findings);
        Assert.StartsWith("COBOL5968 ", finding, StringComparison.Ordinal);
        Assert.DoesNotContain("replaced while this compilation read it", finding, StringComparison.Ordinal);
    }

    [Fact]
    public void AFileReplacedByABuildThatNoLongerCarriesTheUnit_IsReportedReplaced_NotMalformed()
    {
        byte[] first = Module("PAY"), other = Module("OTH");
        Assert.Equal(first.Length, other.Length);   // the same-tick case: the stamp and the length both match
        var findings = LoadAfterReplacing(first, other);
        string finding = Assert.Single(findings);
        Assert.StartsWith("COBOL5964 ", finding, StringComparison.Ordinal);   // REPO-3, never REPO-4 (COBOL5965)
        Assert.Contains("does not carry the program PAY", finding, StringComparison.Ordinal);
        Assert.Contains("replaced while this compilation read it", finding, StringComparison.Ordinal);
    }

    [Fact]
    public void AFileReplacedByAnAssemblyWithNoRepositoryRecord_IsReportedUnreadable_NotMalformed()
    {
        var findings = LoadAfterReplacing(Module("PAY"), RepositoryIndexTests.Compile("class Plain { }"));
        string finding = Assert.Single(findings);
        Assert.StartsWith("COBOL5964 ", finding, StringComparison.Ordinal);
        Assert.Contains("cannot be read as a repository entry", finding, StringComparison.Ordinal);
    }

    private sealed class Inputs : WiseOwl.Cobol.Frontend.Common.IRepositoryInputs
    {
        public bool FileExists(string path) => File.Exists(path);

        public bool DirectoryExists(string path) => Directory.Exists(path);

        public void RecordRepositoryRead() { }

        public void RecordRepositoryPlace(string path, bool isDirectory) { }
    }
}
