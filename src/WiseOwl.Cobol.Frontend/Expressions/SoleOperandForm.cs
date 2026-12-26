// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>What an operand written in an <c>arithmeticExpression</c> node consists of, read once by <see cref="SoleOperand.FormOf"/>:
/// a single identifier of one of the §2023:8.4.3.1.2 formats the expression rule subsumes, a single numeric literal, or an
/// arithmetic expression. Each position that prints identifier or literal beside arithmetic-expression (the CALL and INVOKE
/// argument, the relation operand, the SET sender, the EVALUATE operand, a sending identifier) switches over this closed set and
/// keeps only its own rule for each form, so an identifier format added to <c>primaryExpression</c> is a case every one of them
/// must answer before the build succeeds.
/// <para>It is the PARSE reading and resolves nothing. What a <see cref="DataReference"/> denotes (a function written without the
/// word FUNCTION, a constant-name, a register, an index-name, a data item) is the binder's question.</para></summary>
public closed record SoleOperandForm
{
    private SoleOperandForm() { }

    /// <summary>A data reference (Format 2), whatever its word denotes.</summary>
    public sealed record DataReference(Core.DataReferenceContext Reference) : SoleOperandForm;

    /// <summary>A function-identifier written with the word FUNCTION (Format 1).</summary>
    public sealed record Function(Core.FunctionCallContext Call) : SoleOperandForm;

    /// <summary>An inline method invocation (Format 4) or an object-view (Format 5): an identifier that references a temporary item.</summary>
    public sealed record OoIdentifier(ParserRuleContext Identifier) : SoleOperandForm;

    /// <summary>SELF or [object-class-name-1 OF] SUPER (Format 6), which some positions' rules treat by name.</summary>
    public sealed record PredefinedObject(Core.SelfAndSuperContext Identifier) : SoleOperandForm;

    /// <summary>A single numeric literal with its contiguous sign, or the figurative constant ZERO as <c>0</c>
    /// (<see cref="SoleOperand.NumericLiteralOrZero"/>).</summary>
    public sealed record NumericLiteral(string Text) : SoleOperandForm;

    /// <summary>An arithmetic expression: an operator, a separated sign, or enclosing parentheses (§2023:8.8.1.1).</summary>
    public sealed record Compound : SoleOperandForm;
}
