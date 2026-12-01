// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB6618 — the provider's re-locate (PB6296): a located repository file replaced before the provider reads it a
/// second time is located again, and a replacement that no longer carries the unit is reported as the REPLACED file it is
/// (REPO-3, COBOL5964), never as a malformed record (REPO-4, COBOL5965). Each test replaces the file between the locator's
/// read and the provider's <c>Load</c>, as a concurrent build would (DESIGN-external-repository §7.4, §7.5).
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

    /// <summary>Locate PAY in a file, replace the file with <paramref name="replacement"/>, then ask the provider to load the
    /// stale entry; the findings the load reported.</summary>
    private IReadOnlyList<string> LoadAfterReplacing(byte[] replacement)
    {
        string path = Path.Combine(TempDir, "PAY.dll");
        File.WriteAllBytes(path, Module("PAY"));
        var entry = RepositoryLocator.Find(TempDir, RepositoryUnitKind.Program, "PAY").Entry!;
        File.WriteAllBytes(path, replacement);
        var edition = new EditionContext(2023);
        var provider = new MetadataRepositoryProvider(
            new RepositorySearchSpace([TempDir], DirectoriesNamed: true, [], OutputPath: null, Check: false, new Inputs()), edition);
        var load = typeof(MetadataRepositoryProvider).GetMethod("Load", BindingFlags.Instance | BindingFlags.NonPublic)!;
        Assert.Null(load.Invoke(provider, [entry, true, false]));
        return edition.Records.Select(d => $"{d.Code} {d.Message}").ToList();
    }

    [Fact]
    public void AFileReplacedByABuildThatNoLongerCarriesTheUnit_IsReportedReplaced_NotMalformed()
    {
        var findings = LoadAfterReplacing(Module("OTHER"));
        string finding = Assert.Single(findings);
        Assert.StartsWith("COBOL5964 ", finding, StringComparison.Ordinal);   // REPO-3, never REPO-4 (COBOL5965)
        Assert.Contains("does not carry the program PAY", finding, StringComparison.Ordinal);
        Assert.Contains("replaced while this compilation read it", finding, StringComparison.Ordinal);
    }

    [Fact]
    public void AFileReplacedByAnAssemblyWithNoRepositoryRecord_IsReportedUnreadable_NotMalformed()
    {
        var findings = LoadAfterReplacing(RepositoryIndexTests.Compile("class Plain { }"));
        string finding = Assert.Single(findings);
        Assert.StartsWith("COBOL5964 ", finding, StringComparison.Ordinal);
        Assert.Contains("cannot be read as a repository entry", finding, StringComparison.Ordinal);
    }

    private sealed class Inputs : WiseOwl.Cobol.Frontend.Common.IRepositoryInputs
    {
        public bool FileExists(string path) => File.Exists(path);

        public bool DirectoryExists(string path) => Directory.Exists(path);

        public void RecordRepositoryRead() { }
    }
}
