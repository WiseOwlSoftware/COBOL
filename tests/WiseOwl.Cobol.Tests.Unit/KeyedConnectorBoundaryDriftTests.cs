// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE KEYED LIFECYCLE'S HOST PRIMITIVES EACH HAVE ONE HOME (kb/Work PB6431; docs/rearchitecture/DESIGN-architecture-review.md
/// §8.3, census R0-0039 at 9e65164eb): <c>KeyedConnector</c> decides WHEN its handle is taken, kept and given back, when a
/// statement enters the store mutex and when a dead owner is settled; <c>StoreHandle</c> is the handle that is its §2023:9.1.15
/// file lock (kb/Work PB6433), <c>StoreStatementMutex</c> the run unit's statement count and mutex hold on one
/// <c>KeyedStore</c>, and <c>DeadOwnerSettle</c> the scratch-handle settle of a connector with no writable handle.
/// <para>The C# types say who may CALL whom; they cannot say that the connector does not grow a second handle open, a second
/// mutex hold or its partial back. So this test says it, by a scan of the runtime's I/O source:</para>
/// <list type="bullet">
/// <item>a keyed store handle is opened (<c>HostFile.OpenConnectorStore(</c>) in the connector layer only by <c>StoreHandle</c>,
/// which <c>DeadOwnerSettle</c> takes as every keyed OPEN does;</item>
/// <item>the store mutex is held for a statement (<c>HostRegionLocks.HoldStoreMutex(</c>) only by <c>StoreStatementMutex</c>, and
/// <c>KeyedStore</c> declares no statement depth or mutex holder of its own;</item>
/// <item><c>KeyedConnector</c> is one file, no partial, at or below the size this extraction measured.</item>
/// </list>
/// </summary>
public sealed class KeyedConnectorBoundaryDriftTests
{
    /// <summary>The ceiling of <c>KeyedConnector.cs</c>'s lines: the 1,381 the extraction left it (kb/Work PB6431: the 1,315 of the
    /// file and the 128 of its DeadOwners partial before, less the statement mutex, the settle and <c>StoreStatement</c>) plus a
    /// fix's headroom, below the 1,443 of the type and its partial, so no extracted concern can come back whole. A change that needs
    /// more extracts the concern it adds; the next extraction (kb/Work PB6432's kept state) lowers it.</summary>
    private const int KeyedConnectorLineCeiling = 1420;

    private static string Io(params string[] segments) => TestRepo.Src(["WiseOwl.Cobol.Runtime", "IO", .. segments]);

    private static IEnumerable<(string File, string Code)> IoSources() =>
        Directory.EnumerateFiles(Io(), "*.cs", SearchOption.AllDirectories)
            .Select(f => (Path.GetRelativePath(Io(), f).Replace('\\', '/'),
                string.Join('\n', File.ReadAllLines(f).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)))));

    [Theory]
    [InlineData(@"\bHostFile\.OpenConnectorStore\(", "StoreHandle.cs")]
    [InlineData(@"\bHostRegionLocks\.HoldStoreMutex\(", "StoreStatementMutex.cs")]
    [InlineData(@"\bStoreHandle\.Take\(", "DeadOwnerSettle.cs,KeyedConnector.cs")]
    public void TheKeyedHostPrimitive_HasOneHome(string pattern, string homes)
    {
        var rx = new Regex(pattern);
        var sites = IoSources().Where(s => rx.IsMatch(s.Code)).Select(s => s.File).Order(StringComparer.Ordinal).ToList();
        Assert.Equal(homes.Split(','), sites);
    }

    [Fact]
    public void TheKeyedStore_DeclaresNoStatementStateOfItsOwn()
    {
        string store = File.ReadAllText(Io("KeyedStore.cs"));
        Assert.Contains("internal StoreStatementMutex Statement { get; } = new();", store, StringComparison.Ordinal);
        foreach (string gone in new[] { "StatementDepth", "MutexHolder" })
            Assert.False(store.Contains(gone, StringComparison.Ordinal),
                $"KeyedStore.cs names {gone}: the run unit's statement count and mutex hold are StoreStatementMutex's (kb/Work PB6431)");
    }

    [Fact]
    public void TheKeyedConnector_IsOneFileAtOrBelowItsMeasuredSize()
    {
        Assert.Equal(["KeyedConnector.cs"], Directory.EnumerateFiles(Io(), "KeyedConnector*.cs").Select(Path.GetFileName));
        string[] lines = File.ReadAllLines(Io("KeyedConnector.cs"));
        Assert.DoesNotContain(lines, l => l.Contains("partial class KeyedConnector", StringComparison.Ordinal));
        Assert.True(lines.Length <= KeyedConnectorLineCeiling,
            $"KeyedConnector.cs has {lines.Length} lines, over its ceiling of {KeyedConnectorLineCeiling} (kb/Work PB6431): extract the concern that grew it");
    }
}
