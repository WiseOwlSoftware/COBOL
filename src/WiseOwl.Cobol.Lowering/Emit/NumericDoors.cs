// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOOR OF THE NUMERIC RENDERER (DESIGN-emit-tree.md section 7): a value a caller still composes as C# text (the text twins of <c>NumericRenderer.Text.cs</c>, the
/// edited image of a moved record) enters the renderer's nodes here, typed by what the value is. The renderer's own reads are nodes; the door dies with its last text caller.
/// </summary>
internal static class NumericDoors
{
    /// <summary><paramref name="text"/> as an expression of <paramref name="type"/>.</summary>
    public static EmitExpr Text(string text, EmitType type)
    {
        var b = NumNodes.Shared.B;
        using (b.Family(EmitFamily.NumericExpressions))
            return b.Text(text, type);
    }
}
