// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ONE LIST THE BIND-TIME LANE PREDICTION RESTATES IS THE RENDERER'S OWN.
/// <c>FunctionValueLane.ReturnsBinary64</c> answers, before the code generator has rendered anything, whether a
/// numeric function's value arrives as a binary64 — the fact that decides whether the §2023:14.9.25.4 GR1 intermediate
/// result item is a COMP-2 or a fixed-point item. It restates <c>IntrinsicRenderer.RenderNum</c>'s dispatch, and the
/// ONE piece of it that is a list rather than a rule is the set of functions that have an SDIDI body under NATIVE
/// arithmetic (the SDIDI column of <c>IntrinsicCarrierBodies.Rows</c>): given an SDIDI-carried argument (a
/// floating-point literal), those functions compute on the SDIDI and leave the float lane. A body added to the table without its name in
/// <see cref="IntrinsicCarrierRules.NativeSdidiBodies"/> would send that function's float-literal call to a COMP-2
/// intermediate that rounds its SDIDI value, which is the defect this file holds shut.
/// </summary>
/// <remarks>The matrix that holds the whole prediction against the renderer's actual answer is the
/// <c>pb3268_function_value_lane_matrix</c> golden (a multi-receiver MOVE stores what the single-receiver MOVE stores,
/// over function x argument shape x receiver set); this test holds the list that golden cannot enumerate by itself.</remarks>
[Trait("Sweep", "tree")]
public sealed class FunctionValueLaneDriftTests
{
    /// <summary>The functions with an SDIDI body under NATIVE arithmetic, each with the carrier that body returns its value on: read
    /// from the renderer's carrier-body table itself (<c>IntrinsicCarrierBodies.Rows</c>), the one place a function's
    /// SDIDI body is written, so this holds the bound layer's restatement to the rows and never to a parse of the renderer's text.</summary>
    private static SortedDictionary<string, IntrinsicCarrierBodies.SdidiResult> NativeSdidiRows()
    {
        var native = new SortedDictionary<string, IntrinsicCarrierBodies.SdidiResult>(StringComparer.Ordinal);
        foreach (var (fn, row) in IntrinsicCarrierBodies.Rows)
            if (row.SdidiFor(standard: false) is { } body) native[fn] = body.Result;
        Assert.True(native.Count > 10, "the table names suspiciously few native SDIDI bodies: " + string.Join(", ", native.Keys));
        return native;
    }

    /// <summary>The other function sets the prediction shares with the renderer
    /// (<see cref="IntrinsicCarrierRules.CrossAligningFunctions"/>, <see cref="IntrinsicCarrierRules.ReturnsExactParse"/>,
    /// <see cref="IntrinsicCarrierRules.SdidiQuotientFunctions"/>, <see cref="IntrinsicCarrierRules.SelectionFunctions"/>) route a call
    /// to its SDIDI body, so each member's runtime body needs one in <see cref="IntrinsicCarrierRules.NativeSdidiBodies"/> - else
    /// the prediction would name a lane the renderer cannot take. The sets name functions and
    /// the bodies are runtime methods, so each member meets its body through its catalog row.</summary>
    [Fact]
    public void TheSdidiRoutedSets_AreSubsetsOfNativeSdidiBodies()
    {
        var crossAligned = IntrinsicCarrierRules.CrossAligningFunctions;
        Assert.True(crossAligned.Count > 0);
        foreach (string fn in crossAligned)
            Assert.True(IntrinsicCarrierRules.NativeSdidiBodies.Contains(IntrinsicCarrierRuleKeyDriftTests.KeyOf(fn)),
                $"CrossAligningFunctions names FUNCTION {fn}, which has no native SDIDI body in NativeSdidiBodies");
        foreach (string fn in new[] { "NUMVAL", "NUMVAL-C", "NUMVAL-F" })
        {
            Assert.True(IntrinsicCarrierRules.ReturnsExactParse(fn), $"FUNCTION {fn} returns the exact parse of its argument (§2023:15.67.4 r1 / §2023:15.68.4 r1 by definition, §2023:15.69.4 r2/r3 by the PB3839 determination)");
            Assert.True(IntrinsicCarrierRules.NativeSdidiBodies.Contains(IntrinsicCarrierRuleKeyDriftTests.KeyOf(fn)),
                $"FUNCTION {fn} has no native SDIDI body in NativeSdidiBodies");
        }
        Assert.True(IntrinsicCarrierRules.SdidiQuotientFunctions.Count > 0);
        foreach (string fn in IntrinsicCarrierRules.SdidiQuotientFunctions)
            Assert.True(IntrinsicCarrierRules.NativeSdidiBodies.Contains(IntrinsicCarrierRuleKeyDriftTests.KeyOf(fn)),
                $"SdidiQuotientFunctions names FUNCTION {fn}, which has no native SDIDI body in NativeSdidiBodies (kb/Work PB3860)");
        Assert.True(IntrinsicCarrierRules.SelectionFunctions.Count > 0);
        foreach (string fn in IntrinsicCarrierRules.SelectionFunctions)
            Assert.True(IntrinsicCarrierRules.NativeSdidiBodies.Contains(IntrinsicCarrierRuleKeyDriftTests.KeyOf(fn)),
                $"SelectionFunctions names FUNCTION {fn}, which has no native SDIDI body in NativeSdidiBodies (kb/Work PB6311)");
    }

    /// <summary>⛔ A FUNCTION WITH A WIDE ROW HAS A WORK RULE: <see cref="IntrinsicCarrierRules.WideWorkRules"/> is
    /// exactly the functions whose carrier-body row has a wide body, so <c>IntrinsicRenderer.RenderWide</c> never asks the work bound of a
    /// function it does not name.</summary>
    [Fact]
    public void WideWorkRules_AreTheTablesWideRows()
    {
        var wide = new SortedSet<string>(IntrinsicCarrierBodies.Rows.Where(r => r.Value.Wide is not null).Select(r => r.Key), StringComparer.Ordinal);
        var ruled = new SortedSet<string>(IntrinsicCarrierRules.WideWorkRules.Keys, StringComparer.Ordinal);
        Assert.True(wide.SetEquals(ruled),
            "IntrinsicCarrierRules.WideWorkRules must name exactly the functions with a wide body in IntrinsicCarrierBodies.Rows.\n"
            + "  in the table only: [" + string.Join(", ", wide.Except(ruled)) + "]\n"
            + "  in WideWorkRules only: [" + string.Join(", ", ruled.Except(wide)) + "]");
    }

    /// <summary>The work bound's values at the 77-digit boundary, derived from what each function adds: INTEGER of a value with a fraction
    /// keeps its digits left of the point plus the one a floor of a negative carries, so 77 digits at scale 1 need 77; a scale-0 value is its
    /// own floor; RANGE adds one, MEDIAN two, SUM the digits of the count (and nine for a table(ALL) argument).</summary>
    [Theory]
    [InlineData("INTEGER", 1, 77, 77)]
    [InlineData("INTEGER", 0, 77, 77)]
    [InlineData("INTEGER", 77, 77, 1)]
    [InlineData("INTEGER", -3, 70, 73)]
    [InlineData("INTEGER-PART", -3, 70, 73)]
    [InlineData("RANGE", 0, 77, 78)]
    [InlineData("MEDIAN", 0, 75, 77)]
    [InlineData("MIDRANGE", 0, 76, 78)]
    [InlineData("SUM", 0, 76, 77)]
    [InlineData("MOD", 0, 77, 77)]
    public void WideWork_StatesWhatTheFunctionAdds(string function, int scale, int digits, int expected) =>
        Assert.Equal(expected, IntrinsicCarrierRules.WideWork(function, [new(scale, digits, false)]));

    [Fact]
    public void NativeSdidiBodies_AreTheTablesNativeSdidiRows()
    {
        var native = new SortedSet<string>(NativeSdidiRows().Keys, StringComparer.Ordinal);
        var restated = new SortedSet<string>(IntrinsicCarrierRules.NativeSdidiBodies, StringComparer.Ordinal);
        Assert.True(native.SetEquals(restated),
            "IntrinsicCarrierRules.NativeSdidiBodies must be exactly the functions with a native SDIDI body in IntrinsicCarrierBodies.Rows (kb/Work PB3268, PB6267).\n"
            + "  in the table only: [" + string.Join(", ", native.Except(restated)) + "]\n"
            + "  in NativeSdidiBodies only: [" + string.Join(", ", restated.Except(native)) + "]");
    }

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
        foreach ((IntrinsicCarrierBodies.SdidiResult kind, string name, IReadOnlySet<string> restated) in new[]
        {
            (IntrinsicCarrierBodies.SdidiResult.Scalar, "NativeSdidiBodiesWithExactResult", (IReadOnlySet<string>)IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult),
            (IntrinsicCarrierBodies.SdidiResult.Whole, "NativeSdidiBodiesWithWholeResult", IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult),
        })
        {
            var built = new SortedSet<string>(arms.Where(a => a.Value == kind).Select(a => a.Key), StringComparer.Ordinal);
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
