// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The rules <see cref="FunctionCarrierLaw"/> asks of a function's <see cref="ValueShape"/> and family: the work its wide body needs and the kind
/// of its binary64 value.
/// </summary>
/// <remarks><c>FunctionCarrierLawTests</c> holds the columns; the <c>pb3268_function_value_lane_matrix</c> golden holds the
/// prediction against the renderer's answer over function x argument shape x receiver set.</remarks>
[Trait("Sweep", "tree")]
public sealed class FunctionValueLaneDriftTests
{
    /// <summary>The work bound's values at the 77-digit boundary, derived from what each function adds: INTEGER of a value with a fraction
    /// keeps its digits left of the point plus the one a floor of a negative carries, so 77 digits at scale 1 need 77; a scale-0 value is its
    /// own floor; RANGE adds one, MEDIAN two, SUM the digits of the count (and nine for a table(ALL) argument).</summary>
    [Theory]
    [InlineData(IntrinsicFunction.Integer, 1, 77, 77)]
    [InlineData(IntrinsicFunction.Integer, 0, 77, 77)]
    [InlineData(IntrinsicFunction.Integer, 77, 77, 1)]
    [InlineData(IntrinsicFunction.Integer, -3, 70, 73)]
    [InlineData(IntrinsicFunction.IntegerPart, -3, 70, 73)]
    [InlineData(IntrinsicFunction.Range, 0, 77, 78)]
    [InlineData(IntrinsicFunction.Median, 0, 75, 77)]
    [InlineData(IntrinsicFunction.Midrange, 0, 76, 78)]
    [InlineData(IntrinsicFunction.Sum, 0, 76, 77)]
    [InlineData(IntrinsicFunction.Mod, 0, 77, 77)]
    public void WideWork_StatesWhatTheFunctionAdds(IntrinsicFunction function, int scale, int digits, int expected) =>
        Assert.Equal(expected, IntrinsicCarrierRules.WideWork(NumericProfiles.Required(function).Shape, [new(scale, digits, false)]));

    /// <summary>⛔ A FUNCTION'S BINARY64 VALUE IS AN APPROXIMATION OR A FLOAT ITEM'S CONTENT BY ONE PREDICATE, ASKED BY THE BINDER AND BY
    /// THE RENDERER: the floating-math family and a function of approximations only return an approximation, which
    /// lands by its shortest round-trip decimal; ABS, MAX, FRACTION-PART, SUM ... over a float ITEM return a value derived from the
    /// item's exact binary64 (§2023:15.59.4 RV1 "the content of the argument"), which lands as the item does.</summary>
    [Theory]
    [InlineData(true, true, true)]
    [InlineData(true, false, true)]
    [InlineData(false, false, true)]
    [InlineData(false, true, false)]
    public void Binary64ResultIsApproximation_IsTheFloatFamilyOrAFunctionOfApproximationsOnly(
        bool floatFamily, bool anyFloatItemArgument, bool approximation) =>
        Assert.Equal(approximation, IntrinsicCarrierRules.Binary64ResultIsApproximation(floatFamily, anyFloatItemArgument));
}
