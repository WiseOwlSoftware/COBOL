// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ONE LIST THE BIND-TIME LANE PREDICTION RESTATES IS THE RENDERER'S OWN (kb/Work PB3268, review R1-1).
/// <c>FunctionValueLane.ReturnsBinary64</c> answers, before the code generator has rendered anything, whether a
/// numeric function's value arrives as a binary64 — the fact that decides whether the §2023:14.9.25.4 GR1 intermediate
/// result item is a COMP-2 or a fixed-point item. It restates <c>IntrinsicRenderer.RenderNum</c>'s dispatch, and the
/// ONE piece of it that is a list rather than a rule is the set of functions that have an SDIDI body under NATIVE
/// arithmetic (the SDIDI column of <c>IntrinsicCarrierBodies.Rows</c>, kb/Work PB6267): given an SDIDI-carried argument (a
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
    /// from the renderer's carrier-body table itself (<c>IntrinsicCarrierBodies.Rows</c>, kb/Work PB6267), the one place a function's
    /// SDIDI body is written, so this holds the bound layer's restatement to the rows and never to a parse of the renderer's text.</summary>
    private static SortedDictionary<string, IntrinsicCarrierBodies.SdidiResult> NativeSdidiRows()
    {
        var native = new SortedDictionary<string, IntrinsicCarrierBodies.SdidiResult>(StringComparer.Ordinal);
        foreach (var (fn, row) in IntrinsicCarrierBodies.Rows)
            if (row.SdidiFor(standard: false) is { } body) native[fn] = body.Result;
        Assert.True(native.Count > 10, "the table names suspiciously few native SDIDI bodies: " + string.Join(", ", native.Keys));
        return native;
    }

    /// <summary>⛔ THE PREDICTION AND THE RENDERER SHARE THEIR RULES THROUGH compiler.bound, NEVER THROUGH EACH OTHER
    /// (kb/Work PB3268, review R1-2; DESIGN-architecture-review.md §8.1: compiler.codegen reaches compiler.bound and
    /// compiler.model, compiler.binding never reaches compiler.codegen, and no tolerated row covers either direction
    /// between <c>WiseOwl.Cobol.Compiler.Binding.Procedure</c> and <c>WiseOwl.Cobol.Lowering.Emit</c>). The lane once imported
    /// <c>IntrinsicRenderer.CrossAlignedNativeArms</c> and <c>EmitText.UnscaledLit</c> while the renderer imported the
    /// lane's <c>ReturnsExactParse</c> and <c>AlignmentMayLeaveCarrier</c>: a namespace cycle between the binder and
    /// the code generator. The shared rules now live in <see cref="IntrinsicCarrierRules"/> and
    /// <c>NumericLiteral.TryUnscaledParts</c>; this holds every file of both namespaces to it.</summary>
    [Fact]
    public void BindingProcedure_AndCodeGenEmit_DoNotReachEachOther()
    {
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string obj = $"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}";
        var offenders = new List<string>();
        foreach (string file in new[] { compiler, TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            if (file.Contains(obj, StringComparison.Ordinal)) continue;
            string text = File.ReadAllText(file);
            string? forbidden =
                text.Contains("namespace WiseOwl.Cobol.Compiler.Binding.Procedure;", StringComparison.Ordinal) ? "WiseOwl.Cobol.Lowering.Emit"
                : text.Contains("namespace WiseOwl.Cobol.Lowering.Emit;", StringComparison.Ordinal) ? "WiseOwl.Cobol.Compiler.Binding.Procedure"
                : null;
            if (forbidden is null) continue;
            // A comment may name the other layer's member (the cref-free prose that says which rule it restates).
            bool named = text.Split('\n').Any(l =>
                !l.TrimStart().StartsWith("//", StringComparison.Ordinal) && l.Contains(forbidden, StringComparison.Ordinal));
            if (named) offenders.Add($"{Path.GetRelativePath(TestRepo.Src(), file)} names {forbidden}");
        }
        Assert.True(offenders.Count == 0, "a cross-layer edge DESIGN-architecture-review §8.1 does not allow: " + string.Join("; ", offenders));
        // The shared rules depend on nothing above compiler.bound.
        string rules = File.ReadAllText(Path.Combine(compiler, "Binding", "Bound", "IntrinsicCarrierRules.cs"));
        Assert.DoesNotContain("using WiseOwl.Cobol.Backend.CSharp", rules, StringComparison.Ordinal);
        Assert.DoesNotContain("using WiseOwl.Cobol.Compiler.Binding.Procedure", rules, StringComparison.Ordinal);
        Assert.DoesNotContain("using WiseOwl.Cobol.Compiler.Binding;", rules, StringComparison.Ordinal);
    }

    /// <summary>The other function sets the prediction shares with the renderer
    /// (<see cref="IntrinsicCarrierRules.CrossAligningFunctions"/>, <see cref="IntrinsicCarrierRules.ReturnsExactParse"/>,
    /// <see cref="IntrinsicCarrierRules.SdidiQuotientFunctions"/>, <see cref="IntrinsicCarrierRules.SelectionFunctions"/>) route a call
    /// to its SDIDI body, so each member's runtime body needs one in <see cref="IntrinsicCarrierRules.NativeSdidiBodies"/> - else
    /// the prediction would name a lane the renderer cannot take (kb/Work PB3268, review R2-1). The sets name functions and
    /// the bodies are runtime methods, so each member meets its body through its catalog row (kb/Work PB4370).</summary>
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

    /// <summary>⛔ A FUNCTION WITH A WIDE ROW HAS A WORK RULE (kb/Work PB6749): <see cref="IntrinsicCarrierRules.WideWorkRules"/> is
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
    /// routes onto an SDIDI body is handed to its caller on the carrier the renderer's arm really returns (kb/Work PB3268, review R3-1:
    /// an INTEGER function is no longer exempted wholesale; kb/Work PB4980: MAX / MIN / MEDIAN were predicted as scale-0 values, and the
    /// function above them took the float lane in a multi-receiver MOVE where the single-receiver MOVE computed it on the SDIDI).</summary>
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
    /// THE RENDERER (kb/Work PB4622): the floating-math family and a function of approximations only return an approximation, which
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

    [Fact]
    public void BinderAndRenderer_AskTheSameApproximationPredicate()
    {
        string lane = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "Binding", "Bound", "FunctionValueLane.cs"));
        string renderer = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Emit", "IntrinsicRenderer.cs"));
        Assert.Contains("IntrinsicCarrierRules.Binary64ResultIsApproximation(", lane, StringComparison.Ordinal);
        Assert.Contains("IntrinsicCarrierRules.Binary64ResultIsApproximation(", renderer, StringComparison.Ordinal);
        // No other site decides it: the renderer flags a binary64 Approximate only from the predicate's answer.
        Assert.DoesNotContain("Real: true, Approximate: true);", renderer, StringComparison.Ordinal);
    }
    /// <summary>
    /// ⛔ EVERY ARM OF THE ONE LANE WALK DECIDES THE INTAKE'S APPROXIMATION MARK (kb/Work PB5893 review R5-1; kb/Work PB6308 made the walk
    /// one). The delivery of a value to a floating-point receiver asks whether it is an SDIDI approximation
    /// (<c>FunctionValueLane.DeliversByNearest</c>), and the power arm returned an SDIDI carrier without its base's mark, so
    /// <c>ABS ((A / 3 * 3) ** 2)</c> landed 48.99999999999999 by truncation for 49. The visitor interfaces make every node kind an arm of
    /// <c>NumericLanes.LaneWalk</c> (a compile error otherwise); this test, over the kinds those interfaces name by reflection, requires each
    /// arm to be one of the walk's forms, and each form that builds an intake carrier from inputs to decide the mark: <c>Whole</c> (an
    /// integer, never an approximation), <c>LiteralLane(</c> and <c>PlaceLane(</c> (a value read as written or stored, never an
    /// approximation of one), <c>LaneOf(n.Expr, ctx)</c> (the expression's own lane, marks and all), <c>NegateLane(</c> (the operand's intake
    /// kept), and <c>BinaryLane(</c>, <c>PowerLane(</c> and <c>CallLane(</c>, whose bodies carry the marks of their inputs
    /// (<c>Marked(</c>, or <c>FunctionValueLane.Of</c>, which states them for a function).
    /// </summary>
    [Fact]
    public void EveryLaneWalkArm_DecidesTheApproximationMark()
    {
        string source = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Bound", "NumericLaneOf.cs"));
        int walk = source.IndexOf("private sealed class LaneWalk(", StringComparison.Ordinal);
        Assert.True(walk >= 0, "NumericLaneOf.cs declares no LaneWalk - it was renamed; update this test");
        string body = source[walk..];
        var kinds = new[] { typeof(IBoundExprVisitor<>), typeof(IBoundOperandVisitor<>) }
            .SelectMany(i => i.GetMethods())
            .Where(m => m.Name == "Visit")
            .Select(m => m.GetParameters()[0].ParameterType.Name)
            .Distinct().Order(StringComparer.Ordinal).ToList();
        Assert.True(kinds.Count >= 20, $"expected at least 20 visited node kinds, found {kinds.Count}: the reflection is blind");
        string[] forms = ["=> Whole;", "LiteralLane(", "PlaceLane(", "=> LaneOf(n.Expr, ctx);", "NegateLane(", "BinaryLane(", "PowerLane(", "CallLane("];
        var undecided = new List<string>();
        foreach (string kind in kinds)
        {
            var arm = Regex.Match(body, $@"public NodeLane Visit\({kind} n\)(?<body>[^\n]*)");
            if (!arm.Success) { undecided.Add($"{kind}: no arm"); continue; }
            if (!forms.Any(f => arm.Groups["body"].Value.Contains(f, StringComparison.Ordinal))) undecided.Add(kind);
        }
        // The forms that build an intake from inputs carry their inputs' marks.
        foreach (var (helper, decides) in new[]
        {
            ("private static NodeLane BinaryLane(BoundBinary b", "BinaryIntake("),
            ("private static IntakeCarrier BinaryIntake(", "Marked("),
            ("private static NodeLane PowerLane(BoundPower pw", "Marked("),
            ("private static NodeLane NegateLane(", "o.Intake"),
            ("private static NodeLane CallLane(", "FunctionValueLane.Of("),
        })
        {
            int at = source.IndexOf(helper, StringComparison.Ordinal);
            int end = at < 0 ? -1 : source.IndexOf("\n    }", at, StringComparison.Ordinal);
            if (at < 0 || end < 0 || !source[at..end].Contains(decides, StringComparison.Ordinal)) undecided.Add($"{helper}: no {decides}");
        }
        Assert.True(undecided.Count == 0,
            "these LaneWalk arms do not decide the approximation mark (kb/Work PB5893 R5-1):\n  " + string.Join("\n  ", undecided));
    }
}
