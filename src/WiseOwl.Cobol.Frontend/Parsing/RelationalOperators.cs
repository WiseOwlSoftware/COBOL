// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The one fold of a written relational operator. The procedure division's conditions, the
/// START KEY phrase, the edition gate of the reverse START operators, the SEARCH ALL Format 2 equality screen and the
/// compile-time directive relation (<c>&gt;&gt;IF</c>, <c>&gt;&gt;EVALUATE</c>) all read the grammar's one rule,
/// <c>comparisonOperator</c>, and all ask this fold, which reads the rule's token types. It lives in the Frontend, the
/// lower layer every consumer may reference.</summary>
public static class RelationalOperators
{
    /// <summary>The relation <paramref name="op"/> states. The grammar's <c>comparisonOperator</c> is the printed
    /// alternative set of §2023:8.8.4.2.2 Format 1 and nothing wider, so each alternative leads with
    /// one relation token (<c>=</c>, <c>&lt;&gt;</c>, <c>&lt;=</c>, <c>&gt;=</c>, <c>&lt;</c>, <c>&gt;</c>, <c>EQUAL</c>,
    /// <c>GREATER</c> or <c>LESS</c>; the last two take <c>OR EQUAL</c> in their extended forms), and a <c>NOT</c>
    /// only before <c>=</c>, <c>&gt;</c>, <c>&lt;</c>, <c>EQUAL</c>, <c>GREATER</c> or <c>LESS</c> (never before <c>&lt;&gt;</c>,
    /// <c>&lt;=</c>, <c>&gt;=</c> or an OR EQUAL form); the fold is total over that set. A node with no relation token is not a <c>comparisonOperator</c> the
    /// grammar admits, so it throws rather than answer a relation nobody wrote.</summary>
    public static RelationalOperator Of(CobolParserCore.ComparisonOperatorContext op)
    {
        // The word forms LESS and GREATER are read before EQUAL: `LESS THAN OR EQUAL TO` carries an EQUAL token too.
        RelationalOperator written =
            op.LESS() is not null ? (op.OR() is not null ? RelationalOperator.LessOrEqual : RelationalOperator.Less)
            : op.GREATER() is not null ? (op.OR() is not null ? RelationalOperator.GreaterOrEqual : RelationalOperator.Greater)
            : op.EQUALS() is not null || op.EQUAL() is not null ? RelationalOperator.Equal
            : op.NOTEQUAL() is not null ? RelationalOperator.NotEqual
            : op.LTEQUAL() is not null ? RelationalOperator.LessOrEqual
            : op.GTEQUAL() is not null ? RelationalOperator.GreaterOrEqual
            : op.LT() is not null ? RelationalOperator.Less
            : op.GT() is not null ? RelationalOperator.Greater
            : throw new ArgumentException($"'{WrittenSource.Of(op)}' carries no relational-operator token of comparisonOperator", nameof(op));
        return op.NOT() is not null ? written.Negated() : written;
    }
}
