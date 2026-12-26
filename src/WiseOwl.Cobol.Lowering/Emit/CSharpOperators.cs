// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE ROSLYN BACKEND'S SPELLING OF A BOUND RELATION AND A BOUND LOGICAL OPERATION. The bound tree carries the
/// relation (<see cref="RelationalOperator"/>) and the operation (<see cref="LogicalOperator"/>), never C# text; this backend
/// spells them here, once, for the condition renderer and for the run-time START call, whose relation argument is the same
/// spelling (<c>RelativeConnector.Start</c>, <c>IndexedConnector.Start</c>). A member added to either enum is an exception here,
/// never a silent spelling.
/// </summary>
internal static class CSharpOperators
{
    /// <summary>The C# comparison operator of <paramref name="op"/>.</summary>
    internal static string Spell(RelationalOperator op) => op switch
    {
        RelationalOperator.Equal => "==",
        RelationalOperator.NotEqual => "!=",
        RelationalOperator.Less => "<",
        RelationalOperator.LessOrEqual => "<=",
        RelationalOperator.Greater => ">",
        RelationalOperator.GreaterOrEqual => ">=",
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a relational operator"),
    };
}
