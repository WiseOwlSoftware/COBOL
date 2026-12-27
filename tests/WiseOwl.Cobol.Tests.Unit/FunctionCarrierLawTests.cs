// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE CARRIER LAW'S PROPERTIES (<see cref="FunctionCarrierLaw"/>), over every numeric function of the catalog, every combination of argument
/// carriers up to three arguments, every arithmetic mode and a range of receivers. An argument is a pair of readings: what the bound tree
/// proves of it, and each operand the renderer may then hold it as. The binder asks the law of the first and the renderer of the second, so
/// the properties are what keeps a rendered value on a lane its consumer was told of.
/// </summary>
public sealed class FunctionCarrierLawTests
{
    /// <summary>One argument: its bind-time reading, the lanes the walk gives it, and the renderer's readings of it.</summary>
    private sealed record Argument(string Name, ArgumentCarrier Bound, NumericLane[] Lanes, ArgumentCarrier[] Rendered);

    private static readonly NumericLane[] ExactLanes = [NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact];

    private static IntrinsicCarrierRules.AlignedOperand Digits(int digits, int scale, bool tableAll = false) => new(digits, scale, tableAll);

    private static ArgumentCarrier Exact(NumericLane held, IntrinsicCarrierRules.AlignedOperand? stated, NumericLane lane = NumericLane.Scaled) =>
        new(lane, held, stated, LiftRounds: held == NumericLane.Scaled && stated is not { Digits: >= 1 and <= 34 });

    /// <summary>A data item or literal: both readers state its scale and digits.</summary>
    private static Argument Item(string name, int digits, int scale, bool tableAll = false)
    {
        var stated = Digits(digits, scale, tableAll);
        return new(name, new(NumericLane.Scaled, NumericLane.Scaled, stated), [NumericLane.Scaled], [Exact(NumericLane.Scaled, stated)]);
    }

    private static ArgumentCarrier[] AsExact(NumericLane lane) =>
    [
        Exact(NumericLane.Scaled, Digits(0, 0), lane), Exact(NumericLane.Scaled, Digits(20, 9), lane), Exact(NumericLane.Scaled, Digits(38, 38), lane),
        Exact(NumericLane.Wide, Digits(50, 4), lane), Exact(NumericLane.Wide, Digits(77, 0), lane), Exact(NumericLane.Wide, Digits(70, -3), lane),
        Exact(NumericLane.Exact, new(0, 0, false, RunTimeScaled: true), lane),
    ];

    private static Argument FloatItem(string name, FloatKind kind)
    {
        ArgumentCarrier carrier = new(NumericLane.Binary64, NumericLane.Binary64, Kind: kind);
        return new(name, carrier, [NumericLane.Binary64], [carrier]);
    }

    private static readonly ArgumentCarrier HeldOnSdidi = new(NumericLane.Scaled, NumericLane.Sdidi);

    private static readonly Argument[] Arguments =
    [
        Item("9-digit item", 9, 2),
        Item("31-digit item", 31, 0),
        Item("18 fraction digits", 18, 18),
        Item("P-scaled item", 20, -5),
        Item("P-scaled item past the carrier", 35, -5),
        Item("unsigned 16-byte item", PicInfo.CarrierDigitBound, 0),
        Item("16-byte item bounded by its carrier", 0, 0),
        Item("table (ALL)", 31, 4, tableAll: true),
        new("nested exact value", new(NumericLane.Scaled, NumericLane.Scaled), ExactLanes, AsExact(NumericLane.Scaled)),
        new("nested value that may be on the SDIDI", new(NumericLane.Scaled, NumericLane.Scaled), [.. ExactLanes, NumericLane.Sdidi],
            [.. AsExact(NumericLane.Scaled), HeldOnSdidi]),
        new("wide expression", new(NumericLane.Scaled, NumericLane.Scaled), [NumericLane.Wide], [.. AsExact(NumericLane.Scaled).Where(a => a.Held == NumericLane.Wide)]),
        new("quotient that keeps significance", HeldOnSdidi, [NumericLane.Sdidi], [HeldOnSdidi]),
        new("value proven on the SDIDI", new(NumericLane.Sdidi, NumericLane.Sdidi), [.. ExactLanes, NumericLane.Sdidi],
            [.. AsExact(NumericLane.Sdidi), new(NumericLane.Sdidi, NumericLane.Sdidi)]),
        FloatItem("FLOAT-LONG item", FloatKind.Long),
        FloatItem("FLOAT-SHORT item", FloatKind.Short),
        FloatItem("FLOAT-BINARY item", FloatKind.Standard),
        new("engine approximation", new(NumericLane.Approximation, NumericLane.Approximation), [NumericLane.Approximation],
            [new(NumericLane.Approximation, NumericLane.Approximation)]),
    ];

    /// <summary>A receiver that takes no scale of its own, one with room for every scale, and two whose integer digits cut a fraction.</summary>
    private static readonly ReceiverFacts[] Receivers = [ReceiverFacts.Unknown, new(38), new(7), new(0)];

    private static readonly ArithmeticMode[] Modes = [ArithmeticMode.Native, ArithmeticMode.Standard, ArithmeticMode.StandardDecimal];

    /// <summary>Every numeric function the renderer evaluates (the ALGEBRAIC family is folded in every call; LENGTH and BYTE-LENGTH fold where the length is known when the program is compiled), with each value of the facts of a call the arguments' carriers do not give.</summary>
    private static IEnumerable<CarrierProfile> Functions(int count)
    {
        foreach (var sig in IntrinsicCatalog.All)
        {
            bool numeric = sig.Type is IntrinsicType.Numeric or IntrinsicType.Integer || (NumericProfiles.Of(sig.Id)?.Shape.Selects() ?? false);
            if (!numeric || (sig.Bind != IntrinsicBind.Runtime && sig.Id is not (IntrinsicFunction.Length or IntrinsicFunction.ByteLength)) || count < sig.MinArgs || (sig.MaxArgs >= 0 && count > sig.MaxArgs)) continue;
            bool outgrows = sig.Id is IntrinsicFunction.Factorial or IntrinsicFunction.IntegerOfBoolean;
            foreach (bool mayLeave in outgrows ? new[] { false, true } : [false])
                foreach (bool strings in sig.Id is IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin ? new[] { false, true } : [false])
                    foreach (var (mean, runTimeCount) in sig.Id is IntrinsicFunction.Median ? new[] { (false, false), (true, false), (false, true) } : [(false, false)])
                        yield return new(new IntrinsicCarrierFacts(sig.Id, sig.Type is IntrinsicType.Integer,
                            [.. Enumerable.Range(0, count).Select(i => sig.IsIntegerPosition(i))], mayLeave), strings, mean, runTimeCount);
        }
    }

    /// <summary>Every list of arguments <paramref name="function"/> can be given: at an integer position a binary64 is an integer already, and
    /// arguments compared as strings are characters.</summary>
    private static IEnumerable<Argument[]> Lists(CarrierProfile function)
    {
        Argument[] At(int position) => function.ComparesStrings ? [Arguments[0]]
            : function.Facts.IsIntegerPosition(position) ? [.. Arguments.Where(a => !NumericLanes.IsBinary64(a.Bound.Lane))] : Arguments;
        IEnumerable<Argument[]> lists = [[]];
        for (int i = 0; i < function.Facts.IntegerPositions.Count; i++)
        {
            var here = At(i);
            lists = lists.SelectMany(l => here.Select(a => (Argument[])[.. l, a]));
        }
        return lists;
    }

    private static IEnumerable<ArgumentCarrier[]> Rendered(Argument[] list)
    {
        IEnumerable<ArgumentCarrier[]> all = [[]];
        foreach (var argument in list) all = all.SelectMany(l => argument.Rendered.Select(r => (ArgumentCarrier[])[.. l, r]));
        return all;
    }

    private static CarrierColumns ColumnOf(CarrierChoice choice) => choice switch
    {
        OnScaled => CarrierColumns.Scaled,
        OnWide or OnPastWide => CarrierColumns.Wide,
        OnWholeAligned => CarrierColumns.WholeAligned,
        OnExactUnary => CarrierColumns.ExactUnary,
        OnSdidi { Standard: true } => CarrierColumns.StandardSdidi,
        OnSdidi => CarrierColumns.NativeSdidi,
        OnStandardExpression => CarrierColumns.StandardExpression,
        OnBinary64 => CarrierColumns.Binary64,
    };

    private static string Describe(CarrierProfile function, IEnumerable<ArgumentCarrier> arguments, ArithmeticMode mode, CarrierChoice choice) =>
        $"{IntrinsicFunctionNames.NameOf(function.Id)} ({string.Join(", ", arguments)}) under {mode} is {choice}";

    /// <summary>⛔ THE RENDERED CARRIER LIES IN THE PREDICTED ONES (the invariant of DESIGN-intrinsic-functions.md §5.4), and the two askers give
    /// one answer to whether the call is a binary64, and of which kind.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void WhatTheRendererDecides_IsWhatTheBinderPredicted(int count)
    {
        long decided = 0;
        // The binder's reader without a statement states no checked range, whatever the renderer's statement does.
        foreach (var (boundChecks, checks) in new[] { (false, false), (false, true), (true, true) })
        foreach (var function in Functions(count))
            foreach (var list in Lists(function))
            {
                ArgumentCarrier[] bound = [.. list.Select(a => a.Bound)];
                var predicted = FunctionCarrierLaw.Decide(function, bound, ArithmeticMode.Native, ReceiverFacts.Unknown, boundChecks);
                var lanes = FunctionCarrierLaw.Widen(function, bound, [.. list.Select(a => a.Lanes.ToHashSet())], ArithmeticMode.Native, predicted, boundChecks).Lanes;
                foreach (var rendered in Rendered(list))
                    foreach (var receiver in function.LandsTheSelection ? Receivers : [ReceiverFacts.Unknown])
                    {
                        var choice = FunctionCarrierLaw.Decide(function, rendered, ArithmeticMode.Native, receiver, checks);
                        decided++;
                        if (choice is OnBinary64 || predicted is OnBinary64)
                            Assert.True(choice == predicted, $"{Describe(function, rendered, ArithmeticMode.Native, choice)}, predicted {predicted}");
                        Assert.True(lanes.Contains(FunctionCarrierLaw.ValueLane(function, choice)),
                            $"{Describe(function, rendered, ArithmeticMode.Native, choice)}, predicted on {string.Join(" or ", lanes)}");
                    }
            }
        Assert.True(decided > 0);
    }

    /// <summary>A selection keeps the kind of the argument it returns (docs/conformance D-FLOAT-TO-FIXED): arguments of one kind give the binary64 body that kind, and
    /// arguments of several are held on the exact carrier, where the value returned states its own. An ordinal and a mean of the middle pair return no argument's content.</summary>
    [Fact]
    public void ASelectionAmongSeveralKinds_IsHeldWhereTheArgumentStatesItsKind()
    {
        foreach (var function in Functions(2).Where(f => f.Selects))
            foreach (var first in Arguments.Where(a => a.Bound.Lane == NumericLane.Binary64))
                foreach (var second in Arguments.Where(a => a.Bound.Lane == NumericLane.Binary64))
                {
                    ArgumentCarrier[] list = [first.Bound, second.Bound];
                    var choice = FunctionCarrierLaw.Decide(function, list, ArithmeticMode.Native, ReceiverFacts.Unknown, checksIntermediateRange: false);
                    string what = Describe(function, list, ArithmeticMode.Native, choice);
                    if (function.Shape is ValueShape.Ordinal) continue;
                    FloatKind one = first.Bound.Kind;
                    if (function.MeanOfMiddlePair)
                        Assert.True(choice == new OnBinary64(one == FloatKind.Standard || second.Bound.Kind == FloatKind.Standard ? FloatKind.Standard : FloatKind.Long), what);
                    else if (one != second.Bound.Kind || (function.CountIsRunTime && one == FloatKind.Short)) Assert.True(choice is OnSdidi, what);
                    else Assert.True(choice == new OnBinary64(one), what);
                }
    }

    /// <summary>The law returns only a column the function declares, and each declared column is one some call takes: a body nothing reaches,
    /// or a call no body serves, is a fault of the declaration.</summary>
    [Fact]
    public void EveryDeclaredColumn_AndNoOther_IsReached()
    {
        var declared = new SortedDictionary<IntrinsicFunction, CarrierColumns>();
        var reached = new SortedDictionary<IntrinsicFunction, CarrierColumns>();
        for (int count = 0; count <= 2; count++)
            foreach (var function in Functions(count))
            {
                declared[function.Id] = declared.GetValueOrDefault(function.Id) | function.Columns;
                foreach (var list in Lists(function))
                    foreach (var rendered in Rendered(list))
                        foreach (var mode in Modes)
                        {
                            var choice = FunctionCarrierLaw.Decide(function, rendered, mode, ReceiverFacts.Unknown, checksIntermediateRange: false);
                            Assert.True(function.Has(ColumnOf(choice)), Describe(function, rendered, mode, choice) + $", which declares {function.Columns}");
                            reached[function.Id] = reached.GetValueOrDefault(function.Id) | ColumnOf(choice);
                        }
            }
        Assert.Equal(declared, reached);
        Assert.Equal(Enum.GetValues<CarrierColumns>().Aggregate((a, b) => a | b), reached.Values.Aggregate((a, b) => a | b));
    }

    /// <summary>⛔ A CARRIER HOLDS THE ARGUMENTS IT IS CHOSEN FOR. A function that has an exact body for a value past the Int128 carrier never takes
    /// the scaled one over it: a 39-digit unsigned item is past it for a list (the unary bodies have an unsigned form), and so is a value whose
    /// digits pass it at the list's common scale. A wide body's work fits the wide form. (INTEGER-OF-BOOLEAN's argument is no number: its body
    /// takes the characters.)</summary>
    [Fact]
    public void AnExactCarrier_HoldsEveryDigitOfItsArguments()
    {
        for (int count = 1; count <= 2; count++)
            foreach (var function in Functions(count).Where(f => f.Has(CarrierColumns.NativeSdidi) && f.Function.Bound is not ValueBound.ByBooleanPositions))
                foreach (var list in Lists(function))
                    foreach (var rendered in Rendered(list))
                    {
                        var choice = FunctionCarrierLaw.Decide(function, rendered, ArithmeticMode.Native, ReceiverFacts.Unknown, checksIntermediateRange: false);
                        string what = Describe(function, rendered, ArithmeticMode.Native, choice);
                        if (choice is OnScaled)
                        {
                            Assert.True(rendered.All(a => a.Held == NumericLane.Scaled), what);
                            if (function.Selects) Assert.True(rendered.All(a => a.Stated!.Value.Digits <= PicInfo.ScaledCarrierDigits), what);
                            if (function.Has(CarrierColumns.WholeAligned))
                            {
                                int common = rendered.Max(a => a.Stated!.Value.Scale);
                                Assert.True(rendered.All(a => a.Stated!.Value.Digits <= PicInfo.ScaledCarrierDigits), what);
                                Assert.True(rendered.All(a => a.Stated!.Value is var s && s.Digits + (common - s.Scale) <= PicInfo.ScaledCarrierDigits), what);
                            }
                        }
                        else if (choice is OnWide { WorkDigits: var work })
                            Assert.True(work <= CobolWide.MaxDigits && rendered.All(a => a.Held is NumericLane.Wide or NumericLane.Scaled), what);
                    }
    }

    /// <summary>⛔ A VALUE THAT MAY PASS ITS ARGUMENTS' CARRIER IS FORMED ON AN EXACT CARRIER THAT HOLDS IT, unless the statement checks the range of its
    /// native intermediate, where the Int128 body raises the size error condition (DOC-A.1-179) and the choice is the one made without the
    /// growth. INTEGER and INTEGER-PART form no value their argument is not, so they are held in either statement.</summary>
    [Fact]
    public void AValueThatMayPassTheCarrier_IsHeldUnlessItsRangeIsChecked()
    {
        var grown = new SortedSet<IntrinsicFunction>();
        for (int count = 1; count <= 2; count++)
            foreach (var function in Functions(count).Where(f => f.Has(CarrierColumns.NativeSdidi) && f.Function.Bound is not ValueBound.ByBooleanPositions && !f.ComparesStrings))
                foreach (var list in Lists(function))
                    foreach (var rendered in Rendered(list).Where(r => r.All(a => a is { Held: NumericLane.Scaled, Lane: NumericLane.Scaled, Stated: not null })))
                    {
                        bool passes = IntrinsicCarrierRules.ValueMayPassTheLane(function.Shape, [.. rendered.Select(a =>
                            new IntrinsicCarrierRules.WideArgument(a.Stated!.Value.Scale,
                                NumericLanes.DigitBound(new ExactFacts(NumericLane.Scaled, a.Stated!.Value.Scale, a.Stated!.Value.Digits, null)), a.Stated!.Value.TableAll))]);
                        var free = FunctionCarrierLaw.Decide(function, rendered, ArithmeticMode.Native, ReceiverFacts.Unknown, checksIntermediateRange: false);
                        var held = FunctionCarrierLaw.Decide(function, rendered, ArithmeticMode.Native, ReceiverFacts.Unknown, checksIntermediateRange: true);
                        if (passes) Assert.True(free is OnWide or OnPastWide or OnWholeAligned, Describe(function, rendered, ArithmeticMode.Native, free));
                        if (free == held) continue;
                        Assert.True(passes && held is OnScaled, Describe(function, rendered, ArithmeticMode.Native, held) + $" and {free} unchecked");
                        grown.Add(function.Id);
                        ArgumentCarrier[] unsigned = [.. rendered.Select(a => a with { Unsigned = true })];
                        Assert.Equal(held, FunctionCarrierLaw.Decide(function, unsigned, ArithmeticMode.Native, ReceiverFacts.Unknown, checksIntermediateRange: false));
                    }
        Assert.Equal([IntrinsicFunction.Abs, IntrinsicFunction.Median, IntrinsicFunction.Midrange, IntrinsicFunction.Range, IntrinsicFunction.Sum], grown);
    }

    /// <summary>The argument states above cover every lane there is, so a lane added to <see cref="NumericLane"/> fails here until the law is
    /// asked about it.</summary>
    [Fact]
    public void TheArgumentStates_CoverEveryLane()
    {
        Assert.Equal(Enum.GetValues<NumericLane>().Order(), Arguments.SelectMany(a => a.Rendered).Select(r => r.Held).Distinct().Order());
        foreach (var argument in Arguments.Where(a => a.Lanes is not [NumericLane.Binary64] and not [NumericLane.Approximation]))
            Assert.Subset(argument.Lanes.ToHashSet(), argument.Rendered.Select(r => r.Held).ToHashSet());
    }

    /// <summary>⛔ THE COLUMNS THE LAW CHOOSES FROM ARE THE BODIES THE LOWERING HAS: the recipe table is built, which refuses a recipe whose
    /// bodies are not the columns its function's <see cref="NumericProfile"/> declares (<see cref="FunctionRecipe.Checked"/>), and a recipe
    /// that lacks one is refused.</summary>
    [Fact]
    public void ARecipe_HasABodyForEachColumnItsProfileDeclares()
    {
        foreach (var function in FunctionTable<FunctionRecipe>.Functions)
            Assert.Equal(NumericProfiles.Of(function) is not null, FunctionRecipes.Recipe(function) is NumericRecipe or FoldedRecipe);
        var sum = (NumericRecipe)FunctionRecipes.Recipe(IntrinsicFunction.Sum);
        Assert.Throws<System.Diagnostics.UnreachableException>(() => FunctionRecipe.Checked(IntrinsicFunction.Sum, sum with { Wide = null }));
        Assert.Throws<System.Diagnostics.UnreachableException>(() => FunctionRecipe.Checked(IntrinsicFunction.UpperCase, sum));
    }
}
