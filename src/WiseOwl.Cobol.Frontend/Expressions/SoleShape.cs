// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>⛔ WHAT AN <c>arithmeticExpression</c> OPERAND IS, READ ONCE (<see cref="SoleOperand.Shape"/>): the closed set
/// of sole shapes a position that prints identifier or literal beside arithmetic-expression tells apart before the
/// expression spine. §2023:14.9.4.4 GR8 states the rule for CALL ("consists merely of a single identifier or literal"),
/// and the relation, EVALUATE, SET and INVOKE operands ask the same question; each binder maps the shape to its own
/// operand and keeps only its verb rules, so a new sole identifier format is added here once and every consumer's
/// switch (exhaustive over the closed set, CS8509) names it.
/// <para>The shapes are disjoint: a sole primary is exactly one of a function-identifier, an OO identifier or a data
/// reference, and a numeric literal (sign included, §2023:8.3.3.3.2 SR2) or ZERO is none of them. What a sole data
/// reference DENOTES (a keyword-omitted function, a constant-name, an index-name, a data item) is the binder's
/// classification of the reference, <c>ExpressionBinder.ClassifyBareReference</c> and the detectors it asks; this
/// reduction reads only the parse shape.</para></summary>
public closed record SoleShape
{
    private SoleShape() { }

    /// <summary>A sole function-identifier (§2023:8.4.3.1.2 Format 1's <c>FUNCTION</c> form).</summary>
    public sealed record Function(Core.FunctionCallContext Call) : SoleShape;

    /// <summary>A sole OO identifier: an inline method invocation (Format 4), an object-view (Format 5) or SELF / SUPER
    /// (Format 6). <see cref="Predefined"/> is the SELF / SUPER node for the positions whose rules name it.</summary>
    public sealed record OoIdentifier(ParserRuleContext Node) : SoleShape
    {
        /// <summary>The SELF / [object-class-name-1 OF] SUPER node, or null for an invocation or an object-view.</summary>
        public Core.SelfAndSuperContext? Predefined => Node as Core.SelfAndSuperContext;
    }

    /// <summary>A sole unparenthesized, unsigned data reference.</summary>
    public sealed record Reference(Core.DataReferenceContext Ref) : SoleShape;

    /// <summary>An operand that consists of a single numeric literal, its sign included, or the figurative ZERO, whose
    /// text is <c>"0"</c> (<see cref="SoleOperand.NumericLiteralOrZero"/>).</summary>
    public sealed record NumericLiteral(string Text) : SoleShape;

    /// <summary>Anything else: an operator, a unary sign on a non-literal, or enclosing parentheses make the operand an
    /// arithmetic expression (§2023:8.8.1.1).</summary>
    public sealed record Compound : SoleShape
    {
        private Compound() { }

        /// <summary>The one instance: a compound operand carries nothing the reduction read.</summary>
        public static readonly Compound Instance = new();
    }
}
