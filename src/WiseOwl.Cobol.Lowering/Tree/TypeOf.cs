// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE RUNTIME TYPE OBJECT OF A TYPE (C# <c>typeof(T)</c>; CLI <c>ldtoken T</c> then <c>System.Type.GetTypeFromHandle</c>, ECMA-335 III.4.17; kb/Work PB7251 wave D): the
/// <c>System.Type</c> of <see cref="Operand"/>, a class, interface or value type the module declares or the runtime names (the OO class halves name each other's type,
/// §2023:9.3.6 match rule 3 d) 4./5.). Its operand is no by-reference, nullable-annotated or generic-parameter type (rule B18).
/// </summary>
public sealed record TypeOf(EmitType Operand) : EmitExpr
{
    /// <inheritdoc/>
    public override EmitType Type => RuntimeRefs.Types.Type;
}
