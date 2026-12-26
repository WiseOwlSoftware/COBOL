// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>How many character positions an operand has, as far as the compiler can know it: the one reader for the argument rules that state
/// a width and for the statements that compare one.</summary>
internal static class OperandWidth
{
    /// <summary>The statically knowable width (character positions) of an operand. It answers every operand whose width is fixed
    /// at compile time, a group, a reference-modified view, an ALL literal and a figurative included, because a caller reads null
    /// as "there is no width to check": a null for one of those would let a six-position group or <c>ALL "QQ"</c> as a
    /// substitution character pass the one-position rule (§2023:15.26.3 AR2, §2023:15.66.3 AR2) with no diagnostic, while the
    /// equal plain literal is rejected. Null is the answer where the length exists only at run time, and where there is no declared
    /// width to read (a literal with no value, an item whose description was refused, NULL).</summary>
    /// <remarks>The category counterpart (<see cref="OperandClass.OperandCategory"/>) answers every static shape too: a group its
    /// §2023:8.5.2.1 class, an ALL literal its literal's category, and a reference-modified view the §2023:8.4.3.3.4 GR6 rewrite.
    /// MAX and MIN resolve their type and choose their body from that one classifier.</remarks>
    internal static int? KnownWidth(BoundOperand op) => op switch
    {
        BoundStringLiteral sl => sl.NoValue ? null : sl.Value.Length,
        // §2023:8.4.3.3: a ref-mod view with a literal length has that static width, and so has one whose length is omitted
        // over an identifier-1 of static length with a literal leftmost position (the positions from the leftmost to the end,
        // §2023:8.4.3.3.4 GR5c); a computed position is genuinely runtime.
        // A table(ALL) argument is its element as a static classifier sees it (TableAllPlace's own contract), so
        // `N-EL (ALL) (1:1)` has the reference-modified element's width, not the numeric element's.
        BoundFieldOperand { Place: TableAllPlace all } => KnownWidth(new BoundFieldOperand(all.Element)),
        BoundFieldOperand { Place: RefModPlace rm } => rm.StaticLength(rm.StaticInnerPositions),
        // A function-identifier whose definition fixes its returned value's length (IntrinsicSig.Length).
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => ResultWidth(call),
        BoundFieldOperand { Place.Item: { IsAnyLength: true } or { IsDynamicLength: true } } => null,
        // An item whose description (or a subordinate's) was refused has no width the program declared.
        BoundFieldOperand { Place.Item: { } refused } when RecordTree.HasRefusedDescription(refused) => null,
        // A group's width is static exactly when nothing beneath it varies at run time: the §2023:15.50.4 RV7
        // dynamic guards plus an ODO subordinate's varying current length (§2023:13.18.38.4 GR7/GR8).
        BoundFieldOperand { Place.Item: { IsGroup: true } g } => LengthBinder.HasRuntimeLength(g) ? null : g.ImageWidth,
        BoundFieldOperand { Place.Item: { } item } => item.ImageWidth,
        BoundAllLiteral a => a.NoValue ? null : a.Literal.Length,   // §2023:8.3.3.6.4 GR3c: a length-unspecified context takes the literal once
        BoundFigurative => 1,                    // §2023:8.3.3.6.4 GR3b: a bare figurative is one character
        BoundPredefinedNull => null,             // §2023:8.4.3.10.1: an address of class pointer: no character width
        _ => null,   // computed results / error operands: genuinely runtime
    };

    /// <summary>The static character positions of a function call's returned value, or of its reference-modified part: the catalog's
    /// <see cref="IntrinsicResultLength"/> (a fixed count, or argument-1's own static width), then a modifier's literal length, or
    /// with the length omitted the positions from a literal leftmost position to the end; null for a length only the run time knows.</summary>
    private static int? ResultWidth(BoundIntrinsicCall call)
    {
        int? whole = WholeResultWidth(call);
        if (call.RefMod is not { } rm) return whole;
        if (rm.Length is { } length) return length is PositionConstant { Value: >= 0 and <= int.MaxValue } n ? (int)n.Value : null;
        return whole is { } size && rm.Start is PositionConstant { Value: >= 1 and <= int.MaxValue } left ? size - (int)left.Value + 1 : null;
    }

    /// <summary>The static character positions of a function call's whole returned value, before any reference modification: the
    /// catalog's <see cref="IntrinsicResultLength"/>, a fixed count or argument-1's own static width; null for a length only the run
    /// time knows.</summary>
    internal static int? WholeResultWidth(BoundIntrinsicCall call) => call.Sig.Length switch
    {
        { Positions: { } n } => n,
        { OfArgument1: true } when call.Args is [{ } argument1, ..] => KnownWidth(argument1),
        _ => null,
    };

    /// <summary>The most character positions <paramref name="op"/> can have when it is read: <see cref="KnownWidth"/> where the length is
    /// static, and where it exists only at run time the bound its description, its reference modification or its function's
    /// definition (<see cref="IntrinsicResultLength"/>) gives. Null when nothing bounds it.</summary>
    internal static int? GreatestWidth(BoundOperand op) => KnownWidth(op) ?? op switch
    {
        BoundFieldOperand { Place: TableAllPlace all } => GreatestWidth(new BoundFieldOperand(all.Element)),
        BoundFieldOperand { Place: RefModPlace slice } => PartOf(GreatestWidth(new BoundFieldOperand(slice.Inner)), slice.Start),
        BoundComputedOperand { Expr: BoundIntrinsicCall { RefMod: { } modifier } call } =>
            PartOf(GreatestWidth(new BoundComputedOperand(call with { RefMod = null })), modifier.Start),
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => call.Sig.Length switch
        {
            { AtMost: { } most } => most,
            { LongestOf: IntrinsicLengthBound.Argument1 } when call.Args is [{ } argument1, ..] => GreatestWidth(argument1),
            { LongestOf: IntrinsicLengthBound.EveryArgument } when call.Args.Select(GreatestWidth).ToList() is var widths
                && widths.All(w => w is not null) => widths.Max(),
            _ => null,
        },
        BoundFieldOperand { Place.Item: { IsDynamicLength: true } dynamic } => dynamic.DynMaxSize,
        BoundFieldOperand { Place.Item: { IsGroup: true } group } when !VariableLengthCompatibility.IsVariableLength(group) => group.ImageWidth,   // an OCCURS DEPENDING table at its most occurrences
        _ => null,
    };

    // The positions left of a whole of at most `whole` from the leftmost position, one when it is not a literal.
    private static int? PartOf(int? whole, Position start) =>
        whole is { } most ? start is PositionConstant { Value: >= 1 and <= int.MaxValue } left ? most - (int)left.Value + 1 : most : null;

    /// <summary>Whether <paramref name="op"/> can be a zero-length item (§2014:8.5.4, §2002:8.5.4): an item whose minimum length is zero, or an
    /// intrinsic function that can return a zero-length value (§2014:8.5.4 GR6, §2002:8.5.4 GR5): TRIM, and a function whose returned value is as
    /// long as an argument that can be one.</summary>
    internal static bool CanBeZeroLength(BoundOperand op) => op switch
    {
        BoundStringLiteral literal => literal.IsZeroLength,
        BoundFieldOperand { Place.Item: var item } => item.MinimumLengthIsZero,
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => call.Sig.Length switch
        {
            { CanBeEmpty: true } => true,
            { LongestOf: IntrinsicLengthBound.Argument1 } => call.Args is [{ } argument1, ..] && CanBeZeroLength(argument1),
            { LongestOf: IntrinsicLengthBound.EveryArgument } => call.Args.Any(CanBeZeroLength),
            _ => false,
        },
        _ => false,
    };
}
