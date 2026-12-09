// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The relation a written relational operator states: the six relations of ISO §2023:8.8.4.2.2 Format 1
/// (<c>GREATER THAN</c>, <c>LESS THAN</c>, <c>EQUAL TO</c>, their <c>NOT</c> forms and the two <c>OR EQUAL</c>
/// operators), with every spelling of one relation folded to one member and a <c>NOT</c> that is part of the operator
/// folded into the relation it makes (§2002:8.7.5.2 SR1).</summary>
public enum RelationalOperator
{
    Equal,
    NotEqual,
    Less,
    LessOrEqual,
    Greater,
    GreaterOrEqual,
}

/// <summary>⛔ THE ONE FOLD OF A WRITTEN RELATIONAL OPERATOR (kb/Work PB6334). The procedure division's conditions, the
/// START KEY phrase, the edition gate of the reverse START operators, the SEARCH ALL Format 2 equality screen and the
/// compile-time directive relation (<c>&gt;&gt;IF</c>, <c>&gt;&gt;EVALUATE</c>) all read the grammar's one rule,
/// <c>comparisonOperator</c>, and all ask THIS fold, which reads the rule's token TYPES. It lives in the Frontend, the
/// lower layer every consumer may reference; two text scrapes of <c>GetText()</c> (one per layer) preceded it.</summary>
public static class RelationalOperators
{
    /// <summary>The relation <paramref name="op"/> states. The grammar's <c>comparisonOperator</c> is the printed
    /// alternative set of §2023:8.8.4.2.2 Format 1 and nothing wider (kb/Work PB1034), so each alternative leads with
    /// one relation token (<c>=</c>, <c>&lt;&gt;</c>, <c>&lt;=</c>, <c>&gt;=</c>, <c>&lt;</c>, <c>&gt;</c>, <c>EQUAL</c>,
    /// <c>GREATER</c> or <c>LESS</c>; the last two take <c>OR EQUAL</c> in their extended forms), and a <c>NOT</c>
    /// only before the first six; the fold is total over that set. A node with no relation token is not a <c>comparisonOperator</c> the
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

    /// <summary>The relation true exactly when <paramref name="op"/> is false: the operator a <c>NOT</c> that is part of
    /// a relational operator makes (§2002:8.7.5.2 SR1), and the one a 2002 abbreviated tail's <c>NOT</c> before an
    /// IS-led simple operator makes (<see cref="NegatedAbbreviationForm.IsLedSimpleOperator"/>).</summary>
    public static RelationalOperator Negated(this RelationalOperator op) => op switch
    {
        RelationalOperator.Equal => RelationalOperator.NotEqual,
        RelationalOperator.NotEqual => RelationalOperator.Equal,
        RelationalOperator.Less => RelationalOperator.GreaterOrEqual,
        RelationalOperator.GreaterOrEqual => RelationalOperator.Less,
        RelationalOperator.Greater => RelationalOperator.LessOrEqual,
        RelationalOperator.LessOrEqual => RelationalOperator.Greater,
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a relational operator"),
    };
}
