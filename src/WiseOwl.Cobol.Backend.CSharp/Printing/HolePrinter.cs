// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE TEXT OF A RECORDED LINE WITH ITS HOLES PRINTED (kb/Work PB6863; <see cref="EmitHole"/>): each marker of the line stands for the node the operation holds at that number, and
/// the printer puts the node's C# there. An expression is its text as an operand (<see cref="CSharpExprPrinter.Operand"/>): parenthesized unless it is an atom, since the text around
/// the marker may be any operator (<c>{x + 1} * 2</c> must print <c>(x + 1) * 2</c>, never <c>x + 1 * 2</c>); a statement (the writer captured one into a text) is its one line.
/// </summary>
internal static class HolePrinter
{
    /// <summary>The line <paramref name="operation"/> records, its markers replaced by the text of the nodes it holds.</summary>
    public static string Splice(RecordedOperation operation, CSharpExprPrinter expressions)
    {
        string text = operation.Text!;
        if (operation.Holes.IsDefaultOrEmpty)
            return EmitHole.Has(text) ? throw new InvalidOperationException("a recorded line carries a hole marker and no hole") : text;
        var spliced = new StringBuilder();
        foreach (var (literal, hole) in EmitHole.Split(text))
        {
            spliced.Append(literal);
            if (hole is not { } ordinal) continue;
            spliced.Append(operation.Holes[ordinal] switch
            {
                EmitExpr expression => expressions.Operand(expression),
                EmitStmt statement => CSharpStmtPrinter.OneLine(statement, expressions),
                var other => throw new InvalidOperationException($"a hole holds a {other.GetType().Name}"),
            });
        }
        return spliced.ToString();
    }
}
