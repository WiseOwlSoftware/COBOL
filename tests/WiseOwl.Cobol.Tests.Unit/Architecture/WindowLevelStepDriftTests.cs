// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE PER-OCCURS-LEVEL LAW OF A TIER-B WINDOW IS ONE STEP. <c>WindowScope.Cross</c> is the step: a fixed level
/// adds a byte term, a bit term and, in a cell, an ordinal term; a dynamic-capacity level opens its element cell and resets them.
/// It was written twice — <c>PlaceBuilder.WindowScopeOf</c> for a resolved reference and <c>ViewCursor.Indexed</c> for the group
/// walk of INITIALIZE, VALIDATE, the group MOVE and the strong-group comparison — and the two had already drifted (the builder
/// passed each term its subscript bound, the cursor none). A layout change made in one of two copies leaves the other walking the
/// old layout, a silent wrong-offset store; the BIT unit went missing from three window builders at once that way.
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
        var scope = new WindowScope(Cell: null, new AccessPath([TestSegments.RootField("_redef_R", StorageType.Characters)]), OrdinalBase: null, Entry: null, ScopeTable: null);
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

    private static PicInfo Picture(string name, string picture)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return pic;
    }
}
