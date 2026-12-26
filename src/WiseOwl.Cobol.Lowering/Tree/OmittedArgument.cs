// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// An argument the call leaves out, whose parameter's declared default is passed (C# leaves an optional argument out of its argument list; ECMA-335 II.22.9 holds the default
/// in metadata, and the caller passes it). It stands only as an argument of a <see cref="Call"/> or of a construction whose method or constructor states a default at its position
/// (<see cref="MethodRef.Defaults"/>, <see cref="CtorRef.Defaults"/>; rule B20), with <see cref="ParameterType"/> the parameter's type. The value is the metadata's, so the node states a fact of the call rather than a style: a call that leaves
/// an argument out before one it passes names every later argument it passes (C#'s <c>areaExtents: x</c> after the skipped <c>advance</c> of <c>CobolFile.WriteShared</c>), and
/// Roslyn, which then evaluates the named arguments into temporaries before the call, compiles that call to other IL than the call that passes the default positionally (the keyed WRITE of a record with an extent table, the indexed registration's <c>primeCollation:</c> after the skipped record-size bounds).
/// The C# printer
/// prints the arguments after the first omitted one by name; an IL emitter pushes the default.
/// </summary>
public sealed record OmittedArgument(EmitType ParameterType) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => ParameterType;
}
