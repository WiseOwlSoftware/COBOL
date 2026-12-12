// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ WHICH RECORD A DATA ITEM IS PART OF HAS ONE ANSWER, <c>DataItem.Root</c> (DESIGN-architecture-review.md §5.2, one rule in
/// one place). The climb to the top of the parent chain (<c>while (x.Parent is { } p) x = p;</c>) is written once, in that
/// property; every other reader asks it, so a change to what a root is (a level-66 alias, an inherited GLOBAL record) is made in
/// one place. A climb of another tree (a parse tree) is no root of a data item and is listed with its reason.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DataItemRootClimbDriftTests
{
    /// <summary>The one home of the climb.</summary>
    private const string Home = "WiseOwl.Cobol.Compiler/Binding/Model/DataItem.cs";

    /// <summary>File → why its climb is not a data item's root.</summary>
    private static readonly Dictionary<string, string> OtherTrees = new(StringComparer.Ordinal)
    {
        ["WiseOwl.Cobol.Compiler/Binding/StorageClaimScan.cs"] = "the climb of a parse tree region to its root context, no data item",
    };

    private static readonly Regex Climb = new(@"while\s*\(\s*(\w+)\.Parent\s+is\s*\{\s*\}\s*(\w+)\s*\)\s*\1\s*=\s*\2\s*;", RegexOptions.Compiled);

    private static readonly string[] Projects = ["WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp"];

    /// <summary>Only the home and the listed files climb a parent chain to its top, and each listed file still does (a stale entry
    /// is red); the scan is proven able to see a climb, because the home's is found.</summary>
    [Fact]
    public void TheClimbToTheRecord_IsWrittenOnlyInDataItemRoot()
    {
        string src = TestRepo.Src();
        var climbing = Projects
            .SelectMany(p => Directory.EnumerateFiles(Path.Combine(src, p), "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => File.ReadLines(f).Any(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal) && Climb.IsMatch(l)))
            .Select(f => Path.GetRelativePath(src, f).Replace('\\', '/'))
            .ToHashSet(StringComparer.Ordinal);
        Assert.Contains(Home, climbing);
        climbing.Remove(Home);
        Assert.True(climbing.SetEquals(OtherTrees.Keys),
            "A data item's record is DataItem.Root; ask it instead of climbing the parent chain. Climbing outside the home: "
            + string.Join(", ", climbing.Except(OtherTrees.Keys)) + "; listed but no longer climbing: "
            + string.Join(", ", OtherTrees.Keys.Except(climbing)));
    }
}
