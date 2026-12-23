// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Emit;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The facts <see cref="FunctionCarrierLaw"/> reads of a function beside its columns: the carrier its native SDIDI body returns its value on,
/// held to the row of <c>IntrinsicCarrierBodies.Rows</c> that names the body, the work its wide body needs, and the kind of its binary64 value.
/// </summary>
/// <remarks><c>FunctionCarrierLawTests</c> holds the columns themselves; the <c>pb3268_function_value_lane_matrix</c> golden holds the
/// prediction against the renderer's answer over function x argument shape x receiver set.</remarks>
[Trait("Sweep", "tree")]
public sealed class FunctionValueLaneDriftTests
{
    /// <summary>The functions with an SDIDI body under NATIVE arithmetic, each with the carrier that body returns its value on: read
    /// from the renderer's carrier-body table itself (<c>IntrinsicCarrierBodies.Rows</c>), the one place a function's
    /// SDIDI body is written, so this holds the bound layer's restatement to the rows and never to a parse of the renderer's text.</summary>
    private static SortedDictionary<IntrinsicFunction, IntrinsicCarrierBodies.SdidiResult> NativeSdidiRows()
    {
        var native = new SortedDictionary<IntrinsicFunction, IntrinsicCarrierBodies.SdidiResult>();
        foreach (var (fn, row) in IntrinsicCarrierBodies.Rows)
            if (row.SdidiFor(standard: false) is { } body) native[fn] = body.Result;
        Assert.True(native.Count > 10, "the table names suspiciously few native SDIDI bodies: " + string.Join(", ", native.Keys));
        return native;
    }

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
        Assert.Equal(expected, IntrinsicCarrierRules.WideWork(function, [new(scale, digits, false)]));

    /// <summary>The native SDIDI bodies whose value the renderer returns as an EXACT scale-0 value (SIGN, ORD-MAX, ORD-MIN:
    /// built by <c>new NumX(...)</c>) are exactly <see cref="IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult"/>, and those it
    /// returns as a run-time-scaled <c>Exact(...)</c> value its consumer lowers to the SDIDI (SUM, RANGE, MEAN, MIDRANGE, MAX, MIN,
    /// MEDIAN) are exactly <see cref="IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult"/> — so a nested call the lane prediction
    /// routes onto an SDIDI body is handed to its caller on the carrier the renderer's arm really returns (an INTEGER function is not exempted wholesale: MAX / MIN / MEDIAN are not predicted as scale-0 values, or the
    /// function above them would take the float lane in a multi-receiver MOVE where the single-receiver MOVE computes it on the SDIDI).</summary>
    [Fact]
    public void NativeSdidiBodiesWithExactResult_AreTheTablesRowsNotReturnedOnTheSdidi()
    {
        var arms = NativeSdidiRows();
        foreach ((IntrinsicCarrierBodies.SdidiResult kind, string name, IReadOnlySet<IntrinsicFunction> restated) in new[]
        {
            (IntrinsicCarrierBodies.SdidiResult.Scalar, "NativeSdidiBodiesWithExactResult", (IReadOnlySet<IntrinsicFunction>)IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult),
            (IntrinsicCarrierBodies.SdidiResult.Whole, "NativeSdidiBodiesWithWholeResult", IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult),
        })
        {
            var built = new SortedSet<IntrinsicFunction>(arms.Where(a => a.Value == kind).Select(a => a.Key));
            Assert.NotEmpty(built);
            Assert.True(built.SetEquals(restated),
                $"IntrinsicCarrierRules.{name} must be exactly the table's native SDIDI bodies returned as {kind}.\n"
                + "  in the table only: [" + string.Join(", ", built.Except(restated)) + "]\n"
                + $"  in {name} only: [" + string.Join(", ", restated.Except(built)) + "]");
        }
    }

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
