// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary><c>variable++</c>: the <c>int</c> or <c>long</c> variable <paramref name="Place"/> names (a local, a parameter, or a captured variable, <see cref="CapturedPlace"/>) is increased by one,
/// and the expression's value is what it held before (ECMA-334 12.8.16). A walk that reads a record back in the order it was written takes its next entry this way,
/// <c>record[cursor++]</c> (VALIDATE's later stages reading what stage one held, §2023:14.9.50.4 GR7c), and a loop steps its variable by it, a statement expression whose value is
/// discarded. The IL is C#'s: for a local, <c>ldloc</c>, <c>dup</c> where the value is kept, the constant one, <c>add</c>, <c>stloc</c>. The checker holds the place to a local, a parameter or a
/// captured variable of type <c>int</c> or <c>long</c>.</summary>
public sealed record PostIncrement(EmitPlace Place) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => Place.Type;
}
