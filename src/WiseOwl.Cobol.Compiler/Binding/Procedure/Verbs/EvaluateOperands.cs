// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The selection-operand facts EVALUATE's two sides share: the one bare-operand
/// classification on Table 15's axes (§2023:14.9.13.3 SR10), which <see cref="EvaluateSubjectBinder"/> maps to a
/// column and <see cref="WhenPhraseBinder"/> reads as a row, and the one binding of a <c>valueOperand</c> subject or
/// object operand. One home, so the subject and the object cannot classify or bind the same shape two ways.</summary>
internal static class EvaluateOperands
{
    /// <summary>The one bare-operand classification, named on Table 15's row axis and mapped to the column
    /// axis for a selection subject. A bare word that resolves to a level-88 (§2023:8.8.4.2.7 GR2) or a switch-status
    /// (§2023:8.8.4.6) condition-name is a condition, not an identifier; a single literal is a literal whatever its class (GR1);
    /// any other boolean operand (§2023:8.8.2) is a boolean expression; everything else is <see cref="OperandKindOf"/>'s
    /// syntactic question. SR6's change for one WHEN phrase is the pair's (<c>WhenPhraseBinder.ClassifyPair</c>).</summary>
    /// <param name="host">The binders of the statement's source element.</param>
    /// <param name="written">The whole operand as written, its parentheses included; <paramref name="vo"/> is what they enclose.</param>
    /// <param name="vo">The operand inside the parentheses.</param>
    /// <param name="bare">What the operand resolved to as a bare word: a condition-name, a switch-status, a boolean
    /// expression or none of them.</param>
    internal static EvaluateObjectOperand? BareOperandKind(StatementBindContext host, Antlr4.Runtime.ParserRuleContext written, Core.ValueOperandContext vo,
        in BareOperandAnalysis bare) =>
        bare.Form switch
        {
            BareOperandForm.ConditionName or BareOperandForm.SwitchStatus => EvaluateObjectOperand.Condition,
            BareOperandForm.Boolean or BareOperandForm.Value when IsSingleLiteral(host, written, vo) => EvaluateObjectOperand.Literal,
            BareOperandForm.Boolean => EvaluateObjectOperand.BooleanExpression,
            // §2023:14.9.13.3 SR5: "a class condition without the identifier": a bare class-name / alphabet-name is a
            // partial-expression by its resolved SYMBOL, the spelling the grammar hands to valueOperand.
            BareOperandForm.ClassName => EvaluateObjectOperand.PartialExpression,
            _ => OperandKindOf(vo),
        };

    /// <summary>§2023:14.9.13.4 GR1 (§2002:14.8.12.3 GR1, §2014:14.9.12.3 GR1): "If an operand of the EVALUATE statement
    /// consists of a single literal, that operand is treated as a literal, not as an expression." The class of the literal does
    /// not matter, so a boolean literal is one although §2023:8.8.2 also lists it among the boolean expressions. A constant-name
    /// is the literal it stands for (§2023:13.10.4 GR1) and a symbolic-character is a figurative constant (§2023:8.3.3.6.2
    /// Format 7), so neither is an identifier. An operand in parentheses is an expression, never a single literal.</summary>
    private static bool IsSingleLiteral(StatementBindContext host, Antlr4.Runtime.ParserRuleContext written, Core.ValueOperandContext vo)
    {
        if (vo.nonNumericLiteral() is { } nn)
            return nn.predefinedNull() is null && written.Start.TokenIndex == vo.Start.TokenIndex;
        return vo.arithmeticExpression() is { } expr && SoleOperand.DataRef(expr) is { } dref && host.Literal.LiteralAliasOf(dref) is not null;
    }

    /// <summary>Classify a bare value operand as identifier / literal / arithmetic-expression, or null when the
    /// shape is not one of those with certainty, §2023:14.9.13.4 GR1's question: "If an operand of the EVALUATE
    /// statement consists of a single literal, that operand is treated as a literal, not as an expression."
    /// <c>SoleOperand.FormOf</c> answers the "consists of a single literal" half, sign included
    /// (§2023:8.3.3.3.2 SR2), which is what makes <c>-5</c> a literal and the separated <c>- 5</c> an arithmetic
    /// expression.</summary>
    private static EvaluateObjectOperand? OperandKindOf(Core.ValueOperandContext vo)
    {
        // NULL is the grammar's `predefinedNull` arm of nonNumericLiteral only as a parse carrier; it is an
        // identifier (ISO §2023:8.4.3.1.2 identifier Format 8, predefined-address), so Table 15 reads it in the Identifier
        // row/column, never as a literal.
        if (vo.nonNumericLiteral() is { } nn)
            return nn.predefinedNull() is not null ? EvaluateObjectOperand.Identifier : EvaluateObjectOperand.Literal;     // GR1
        if (vo.arithmeticExpression() is not { } expr) return null;
        return SoleOperand.FormOf(expr) switch
        {
            SoleOperandForm.DataReference or SoleOperandForm.Function or SoleOperandForm.OoIdentifier or SoleOperandForm.PredefinedObject
                => EvaluateObjectOperand.Identifier,
            SoleOperandForm.NumericLiteral => EvaluateObjectOperand.Literal,   // GR1
            SoleOperandForm.Compound => EvaluateObjectOperand.ArithmeticExpression,
        };
    }

    /// <summary>Bind a <c>valueOperand</c> (an arithmetic expression or a non-numeric literal) as an EVALUATE subject
    /// or object operand. §2023:14.9.13.4 GR4a.6 says the pair "is considered to be a conditional expression" of the
    /// form <c>selection-subject = selection-object</c>, so the binding is the relation operand's, <see cref="RelationConditionBinder.ComparisonOperandOf"/>. This
    /// method is not an arm-for-arm copy of that dispatch (a copy would drift on the HEXLIT arm and on arm order, and
    /// both copies would map a parenthesized operand to the item it encloses); one body answers both. NULL is admitted as on the
    /// relation side: §2023:14.9.13.3 SR7a makes a
    /// selection object "valid operands for comparison … in accordance with 8.8.4.2", a §2023:8.4.3.10.3 SR1 context.</summary>
    internal static BoundOperand BindValueOperand(StatementBindContext host, Core.ValueOperandContext vo) =>
        host.Cond.Relation.ComparisonOperandOf(vo, "EVALUATE operand");

    /// <summary><see cref="BindValueOperand(StatementBindContext, Core.ValueOperandContext)"/> of the operand its classification bound already as a boolean one
    /// (<paramref name="bare"/>). An activation the operand writes has its steps pending from that bind, so the item it references is the operand and nothing is bound again: a
    /// function-identifier is evaluated once where it is written (§2023:8.4.3.2.4 GR1), and a second bind would activate it twice. An operand that activates nothing is bound as the
    /// relation's.</summary>
    internal static BoundOperand BindValueOperand(StatementBindContext host, Core.ValueOperandContext vo, in BareOperandAnalysis bare)
    {
        if (bare.Boolean is not BoundBoolRef { Place: var item } || !host.Window.MayActivate(vo)) return BindValueOperand(host, vo);
        // Parentheses make the operand an expression, whatever they enclose (§2023:8.8.2).
        bool enclosed = vo.arithmeticExpression() is { } whole && !ReferenceEquals(whole, SoleOperand.Unparenthesized(whole));
        return new BoundFieldOperand(item) { ExpressionAsWritten = enclosed };
    }
}
