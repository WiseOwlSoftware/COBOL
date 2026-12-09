// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>The relation a written relational operator states: the six relations of ISO §2023:8.8.4.2.2 Format 1
/// (<c>GREATER THAN</c>, <c>LESS THAN</c>, <c>EQUAL TO</c>, their <c>NOT</c> forms and the two <c>OR EQUAL</c>
/// operators), with every spelling of one relation folded to one member and a <c>NOT</c> that is part of the operator
/// folded into the relation it makes (§2002:8.7.5.2 SR1).
/// <para>It lives in Frontend.Common, the layer the bound tree may reference, so a bound relation carries the relation and
/// never an operator spelling of one backend (kb/Work PB6490); the fold from the grammar is <c>RelationalOperators.Of</c>, in
/// Parsing beside the rule it reads.</para></summary>
public enum RelationalOperator
{
    Equal,
    NotEqual,
    Less,
    LessOrEqual,
    Greater,
    GreaterOrEqual,
}

/// <summary>The algebra of a <see cref="RelationalOperator"/> that needs no source text.</summary>
public static class RelationalOperatorAlgebra
{
    /// <summary>The relation true exactly when <paramref name="op"/> is false: the operator a <c>NOT</c> that is part of
    /// a relational operator makes (§2002:8.7.5.2 SR1), and the one a 2002 abbreviated tail's <c>NOT</c> before an
    /// IS-led simple operator makes (<c>NegatedAbbreviationForm.IsLedSimpleOperator</c>).</summary>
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
