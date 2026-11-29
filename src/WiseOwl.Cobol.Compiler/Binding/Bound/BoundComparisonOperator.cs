// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The spelling a relation takes in the bound tree: the comparison <see cref="BoundRelational.Op"/> and
/// <see cref="BoundKeyedStart.Op"/> carry. The relation itself is decided once, by
/// <see cref="RelationalOperators.Of"/> (kb/Work PB6334); this is the one place it is spelled for the bound tree.</summary>
public static class BoundComparisonOperator
{
    public static string Of(RelationalOperator op) => op switch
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
