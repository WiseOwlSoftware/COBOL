// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The body of an emitted member that forwards to a method: the parameters passed through by the one method ABI (<see cref="OoSignatureNodes"/>) and the result returned as the
/// member's type. The interface adapters, the SUPER entries and the method slots are such members.
/// </summary>
internal static class ForwardingNodes
{
    /// <summary>Each parameter of a method declared with <paramref name="parameters"/>, read as the argument of the method it forwards to.</summary>
    public static ImmutableArray<EmitExpr> PassThrough(EmitBuilder b, ImmutableArray<ParameterDecl> parameters) =>
        [.. parameters.Select((p, i) => (EmitExpr)b.Load(b.ParamAt(i, p.Name, p.Type)))];

    /// <summary>The arguments of a call that forwards to one method: <see cref="PassThrough"/>, with no invocation, because the method is already bound.</summary>
    public static ImmutableArray<EmitExpr> PassBound(EmitBuilder b, OoMethodSymbol m, ImmutableArray<ParameterDecl> parameters) =>
        m.TakesInvocation ? PassThrough(b, parameters).SetItem(parameters.Length - 1, OoSignatureNodes.NoInvocation(b)) : PassThrough(b, parameters);

    /// <summary>The read of the invocation parameter of a member declared with <paramref name="parameters"/>.</summary>
    public static EmitExpr InvocationOf(EmitBuilder b, ImmutableArray<ParameterDecl> parameters) =>
        b.Load(b.ParamAt(parameters.Length - 1, parameters[^1].Name, new NullableType(parameters[^1].Type)));

    /// <summary>The value <paramref name="call"/> returns, converted to <paramref name="to"/> where the two types differ: by a cast when the source states one
    /// (<paramref name="cast"/>: an interface-typed value returned as the universal type, §2023:9.3.8.2.3 5a), else implicitly (a class to its base).</summary>
    public static EmitExpr Returned(EmitBuilder b, EmitExpr call, EmitType to, bool cast) =>
        cast ? b.Convert(call, to, ConversionKind.Reference)
        : EmitTypeText.Same(call.Type, to) ? call
        : b.Convert(call, to, ConversionKind.Reference, isImplicit: true);

    /// <summary>A body that returns what <paramref name="call"/> returns (converted by <see cref="Returned"/>), or runs it for a method of no result.</summary>
    public static Block ForwardingBody(EmitBuilder b, EmitExpr call, EmitType returns, bool cast) =>
        EmitTypeText.Is(returns, Primitive.Void) ? b.Block(b.Do(call)) : b.Block(b.Return(Returned(b, call, returns, cast)));
}
