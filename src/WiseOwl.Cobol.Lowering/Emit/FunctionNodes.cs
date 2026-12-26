// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

using Named = WiseOwl.Cobol.Lowering.Emit.IntrinsicNodes.Named;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The node kernels the function renderers build their calls from (DESIGN-emit-tree.md section 4): constants, the runtime body calls
/// (<see cref="IntrinsicNodes"/>) and the types a body takes. Every member runs under the <see cref="EmitFamily.IntrinsicFunctions"/> scope its caller
/// holds (<see cref="Own"/>).</summary>
internal static class FunctionNodes
{
    internal static NumNodes K => NumNodes.Shared;

    internal static EmitBuilder B => K.B;

    internal static IntrinsicNodes N => new(B);

    /// <summary>The family scope every node of this renderer is stamped under.</summary>
    internal static EmitBuilder.FamilyScope Own() => B.Family(EmitFamily.IntrinsicFunctions);

    internal static EmitExpr Int(int value) => K.I(value);

    internal static EmitExpr Lng(long value) => K.L(value);

    internal static EmitExpr Txt(string value) => K.S(value);

    internal static EmitExpr Flg(bool value) => K.Flag(value);

    internal static EmitExpr Body(RuntimeBody body, params EmitExpr[] arguments) => N.Body(body, arguments);

    /// <summary>A body call of the helpers the renderer wrote as plain text and never folded (the integer intakes, the domain screens): folded only as a part of the call that holds them, as the text twin did.</summary>
    internal static EmitExpr Plain(RuntimeBody body, params EmitExpr[] arguments) => N.StaticUnfolded(body.Type, body.Method, arguments);

    internal static EmitExpr BodyN(RuntimeBody body, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.BodyNamed(body, arguments, [.. named.SelectMany(n => n)]);

    internal static EmitExpr DateB(RuntimeBody body, params EmitExpr[] arguments) => N.Date(body, arguments);

    internal static EmitExpr DateN(RuntimeBody body, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.DateNamed(body, arguments, [.. named.SelectMany(n => n)]);

    internal static EmitExpr LocaleB(string method, params EmitExpr[] arguments) => N.Locale(method, arguments);

    internal static EmitExpr LocaleN(string method, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.LocaleNamed(method, arguments, [.. named.SelectMany(n => n)]);

    internal static EmitExpr EcB(string method, params EmitExpr[] arguments) => N.Ec(method, arguments);

    internal static IEnumerable<Named> Flag(string parameter, bool when) => when ? [new Named(parameter, Flg(true))] : [];

    internal static EmitType DecType => RuntimeRefs.Types.CobolDec;

    internal static EmitType ExactType => RuntimeRefs.Types.CobolExact;

    internal static EmitType WideType => RuntimeRefs.Types.CobolWide;

    internal static EmitType NullableOf(EmitType inner) => new GenericInstance(RuntimeRefs.Types.Nullable_1, [inner]);

    /// <summary>The span of the written <paramref name="items"/> of <paramref name="element"/> (the array a <c>ReadOnlySpan</c> parameter converts from).</summary>
    internal static EmitExpr ArrayOfItems(EmitType element, IEnumerable<EmitExpr> items) => N.Array(element, items);
}
