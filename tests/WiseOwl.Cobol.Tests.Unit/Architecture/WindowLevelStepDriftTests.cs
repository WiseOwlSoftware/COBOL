// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE PER-OCCURS-LEVEL LAW OF A TIER-B WINDOW IS ONE STEP (kb/Work PB6314). <c>WindowScope.Cross</c> is the step: a fixed level
/// adds a byte term, a bit term and, in a cell, an ordinal term; a dynamic-capacity level opens its element cell and resets them.
/// It was written twice — <c>PlaceBuilder.WindowScopeOf</c> for a resolved reference and <c>ViewCursor.Indexed</c> for the group
/// walk of INITIALIZE, VALIDATE, the group MOVE and the strong-group comparison — and the two had already drifted (the builder
/// passed each term its subscript bound, the cursor none). A layout change made in one of two copies leaves the other walking the
/// old layout, a silent wrong-offset store; the BIT unit went missing from three window builders at once that way (kb/Work PB203).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class WindowLevelStepDriftTests
{
    /// <summary>Behaviour: a fixed level adds the three terms with the bound it is given (none in a scope with no cell for the
    /// ordinal), and a dynamic-capacity level in a scope with no cell has no window.</summary>
    [Fact]
    public void TheOneStep_AddsAFixedLevelsTerms_AndRefusesADynamicLevelWithoutACell()
    {
        var table = new DataItem
        {
            Level = 5, CobolName = "T", ClrName = "T", Pic = Picture("T", "X(3)"), PictureText = "X(3)", Occurs = 4,
            OccursSpec = new OccursSpec { Min = 4, Max = 4 },
        };
        var scope = new WindowScope(Cell: null, new AccessPath([new RootFieldSegment("_redef_R")]), OrdinalBase: null, Entry: null, ScopeTable: null);
        var index = new PositionConstant(2);
        var bound = new OccurrenceBound(4, null);

        var next = scope.Cross(table, index, bound);
        Assert.NotNull(next);
        var term = Assert.Single(next.Value.Terms);
        Assert.Equal(new OffsetTerm(index, table.ByteWidth, bound), term);
        Assert.Equal(WindowScope.FixedLevelTerm(table, index, bound), term);
        Assert.Equal(new OffsetTerm(index, BitLayout.StrideBits(table), bound), Assert.Single(next.Value.BitTerms));
        Assert.Empty(next.Value.OrdinalTerms);       // a plain REDEFINES class has no cell, so no component ordinal
        Assert.Null(next.Value.ScopeTable);

        var dynamicTable = new DataItem
        {
            Level = 5, CobolName = "D", ClrName = "D", Pic = Picture("D", "X(3)"), PictureText = "X(3)",
            OccursSpec = new OccursSpec { Min = 0, Max = 4, IsDynamic = true },
        };
        Assert.Null(scope.Cross(dynamicTable, index, bound: null));
    }

    /// <summary>Structure: no compiler source but <c>WindowScope.cs</c> builds an <c>OffsetTerm</c> — the subscript term of a window
    /// is made by the one step, so a new stride unit or a change to the ordinal term cannot reach one walker only.</summary>
    [Fact]
    public void NoSecondCopy_BuildsAWindowsOffsetTerms()
    {
        var build = new Regex(@"new\s+OffsetTerm\s*\(", RegexOptions.CultureInvariant);
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string home = Path.Combine(compiler, "Binding", "Model", "WindowScope.cs");
        var offenders = Directory.EnumerateFiles(compiler, "*.cs", SearchOption.AllDirectories)
            .Where(f => !string.Equals(Path.GetFullPath(f), Path.GetFullPath(home), StringComparison.OrdinalIgnoreCase))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => build.IsMatch(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(compiler, f))
            .ToList();
        Assert.True(offenders.Count == 0,
            "an OffsetTerm is built outside WindowScope, the one per-OCCURS-level step of a Tier-B window (kb/Work PB6314):\n  "
            + string.Join("\n  ", offenders));
    }

    /// <summary>The compiler sources that compose a Tier-B window with <c>RedefViewPlace.For</c> other than the one step's
    /// <c>WindowScope.ViewOf</c> — each with the reason it is not a second reading of the per-level law.</summary>
    private static readonly Dictionary<string, string> WindowComposers = new(StringComparer.Ordinal)
    {
        [Path.Combine("Binding", "Procedure", "Verbs", "IntrinsicBinder.cs")] =
            "FUNCTION LENGTH's variable-length composer addresses a dynamic-length component's SLOT in a cell-backed group (its "
            + "window offset is never read; the slot is found by its component ordinal, shifted per fixed occurrence it unrolls) - "
            + "a sibling walk reported with kb/Work PB6327 for the cursor, which it does not yet take",
    };

    /// <summary>Structure: a Tier-B window is composed through <c>WindowScope.ViewOf</c> — by the resolver's walk and by the group
    /// cursor every group walker takes, CORRESPONDING included (kb/Work PB6327: its private <c>CorrAccess</c> re-anchored a view
    /// group's members with its own copy of the class-offset and component-ordinal law). A verb binder that composes a window
    /// itself is a second reading of the layout.</summary>
    [Fact]
    public void NoSecondWalker_ComposesATierBWindow()
    {
        var compose = new Regex(@"RedefViewPlace\s*\.\s*For\s*\(", RegexOptions.CultureInvariant);
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var offenders = Directory.EnumerateFiles(compiler, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Select(f => Path.GetRelativePath(compiler, f))
            .Where(r => r != Path.Combine("Binding", "Model", "WindowScope.cs") && !WindowComposers.ContainsKey(r))
            .Where(r => compose.IsMatch(File.ReadAllText(Path.Combine(compiler, r))))
            .ToList();
        Assert.True(offenders.Count == 0,
            "a Tier-B window is composed outside WindowScope.ViewOf (kb/Work PB6314, PB6327); walk the group through PlaceCursor:\n  "
            + string.Join("\n  ", offenders));
        string[] stale = [.. WindowComposers.Keys.Where(r => !compose.IsMatch(File.ReadAllText(Path.Combine(compiler, r))))];
        Assert.True(stale.Length == 0, "these exemptions no longer compose a window — delete them:\n  " + string.Join("\n  ", stale));
    }

    private static PicInfo Picture(string name, string picture)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return pic;
    }
}
