// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>THE §2023:14.9.49.4 GR3 SELECTION TIERS ARE DECIDED ONCE AND RENDERED ONCE.</b> §2023:14.9.28.4 GR17
/// makes a Format-3 PERFORM's WHEN match the USE rule ("The rules for determining a match are specified in General rules 3a
/// to 3g of the USE statement"), and the code generator wrote the tier tests twice: <c>EcEmitter.EmitDispatchSelector</c> for
/// USE Format 3 and <c>ControlFlowEmitter.ClassifyOperand</c> for the WHEN operands, the second kept equal to the first by a
/// comment, and the two disagreed about a name the catalog does not resolve. The tier is the bound operand's
/// (<see cref="BoundExceptionSelector.Tier"/>, one type for both operand lists) and the C# test is
/// <c>ExceptionSelectionEmitter</c>'s alone. These tests pin the tier a name takes and the GR3 order of the tiers.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ExceptionSelectionTierDriftTests
{
    /// <summary>The tier of an unpaired exception-name follows its catalog level (§2023:14.6.13.1.1's three levels), and the
    /// enum order is GR3's a) to g) order, which both selectors sort by.</summary>
    [Theory]
    [InlineData("EC-SIZE-OVERFLOW", ExceptionSelectionTier.Level3)]
    [InlineData("EC-SIZE", ExceptionSelectionTier.Level2)]
    [InlineData("EC-ALL", ExceptionSelectionTier.EcAll)]
    public void UnpairedName_TakesTheTierOfItsLevel(string name, ExceptionSelectionTier expected)
    {
        Assert.True(ExceptionCatalog.TryGet(name, out var info));
        var selector = BoundExceptionSelector.ForName(info, null);
        Assert.Equal(expected, selector.Tier);
        Assert.Equal(name, selector.Ec);
        Assert.Null(selector.File);
    }

    [Fact]
    public void TierOrder_IsGr3Order() =>
        Assert.Equal(
            [ExceptionSelectionTier.FileName, ExceptionSelectionTier.OpenMode, ExceptionSelectionTier.FileLevel3,
             ExceptionSelectionTier.FileLevel2, ExceptionSelectionTier.Level3, ExceptionSelectionTier.Level2,
             ExceptionSelectionTier.EcAll],
            Enum.GetValues<ExceptionSelectionTier>().OrderBy(t => (int)t));
}
