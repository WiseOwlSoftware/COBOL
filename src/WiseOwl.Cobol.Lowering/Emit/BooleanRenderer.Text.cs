// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT TWINS OF THE BOOLEAN RENDERER (not a listed source of <c>ConvertedFamilySources.txt</c>): the callers that still compose C# (operand text, the intrinsic functions, COMPUTE,
/// CALL) take a boolean expression as one hole of its node (<see cref="EmitHole.Text"/>). Each twin dies with its last text caller, at the switchover.
/// </summary>
internal static partial class BooleanRenderer
{
    /// <summary><see cref="Node"/> as text.</summary>
    public static string Render(BoundBoolExpr e, NumericRenderer num, SendingRef sending = SendingRef.Normal) => EmitHole.Text(Node(e, num, sending));

    /// <summary><see cref="NodeAtItemWidth"/> as text.</summary>
    public static string RenderAtItemWidth(BoundBoolExpr e, NumericRenderer num, SendingRef sending = SendingRef.Normal) => EmitHole.Text(NodeAtItemWidth(e, num, sending));
}
