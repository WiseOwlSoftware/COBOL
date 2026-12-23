// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;        // BoundOperand, BoundExpr: a compared operand
using WiseOwl.Cobol.Compiler.Binding.Model;        // PicInfo / Usage / UsageFamilies
using WiseOwl.Cobol.Frontend.Parsing;              // CobolParserCore

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ WHAT A WRITTEN OPERAND IS, ASKED BY PARSE NODE: the parser reads a function-identifier written without the word FUNCTION
/// (§2002:8.4.2.2.2 SR2) as a data reference, so no reader may tell the two apart by the node's shape. The binder answers before a
/// statement binds (<see cref="Procedure.BinderContext"/>), silently, and <see cref="ResolvedOperands"/> after it, from what was bound.
/// </summary>
internal interface IOperandFacts
{
    /// <summary>The data item <paramref name="operand"/> denotes: the one a data reference identifies, or the temporary that holds the value of
    /// an object property, a user-defined function or an inline method invocation. Null when it denotes none.</summary>
    DataItem? OperandItemOf(ParserRuleContext operand);

    /// <summary>The intrinsic function <paramref name="reference"/> references, the word FUNCTION written or omitted, by the name the
    /// &gt;&gt;COBOL-WORDS directive makes of the word; null for a user-defined function, a data item and any other node.</summary>
    IntrinsicSig? IntrinsicOf(ParserRuleContext reference);
}

/// <summary>
/// ⛔ THE ONE RULE OF WHICH OPERATIONS USE NATIVE ARITHMETIC UNDER ARITHMETIC IS STANDARD.
/// §2002:8.8.1.3 (and §2014:8.8.1.3, word for word): "When a data item described with a usage of binary-char, binary-short,
/// binary-long, binary-double, float-short, float-long, or float-extended is an operand in an arithmetic expression, an
/// arithmetic statement, the SUM clause, or certain integer and numeric functions, the techniques used shall be those
/// specified for native arithmetic"; §2002:8.8.1.2: native arithmetic "will also be in effect when the ARITHMETIC IS
/// STANDARD clause is specified and certain operations use data items as indicated in 8.8.1.3".
/// <para>Two readers ask it, over the parse tree: the <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> detector
/// (<c>FlagConformancePass</c>, §2002:7.2.12.3 GR2), one operation at a time, with the items the binder resolved; and
/// <c>StatementBinder.BindStatement</c>, which asks <see cref="StatementUsesNativeArithmetic"/> before the statement binds,
/// with the resolver's silent probe, and puts native arithmetic in force for a statement every operation of which is native
/// (<see cref="OptionsModel.InForce"/>); and the expression and intrinsic binders, which ask <see cref="IsOwnOperation"/> and
/// <see cref="UsesNativeArithmetic"/> of each operation as it binds, so an operation of a statement whose operations disagree
/// is evaluated by its own arithmetic. Each passes what an operand is (<see cref="IOperandFacts"/>); neither restates the
/// operation set.</para>
/// <para>⛔ AN OPERAND IS A DATA ITEM HOWEVER IT IS WRITTEN: a data reference or object property, a user-defined function's
/// function-identifier, or an inline method invocation, each of which denotes a temporary data item whose "description, class, and category"
/// are those of the item in the RETURNING phrase (§2002:8.4.2.2.3 GR1, §2014:8.4.2.2.3 GR1) or of the property.</para>
/// </summary>
internal static class NativeArithmeticOperations
{
    internal static bool IsNativeUsage(Usage usage) =>
        UsageFamilies.IsFixedWidthBinary(usage)
        || usage is Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
            or Usage.Float or Usage.Double;   // COMP-1 / COMP-2: this implementation's float-short / float-long (§2023:13.16.3 comment)

    /// <summary>The operands of an operation that denote a data item: every data reference, user-defined function-identifier and
    /// inline method invocation under it, except the ones inside a conditional phrase (ON SIZE ERROR …), which are the statements
    /// nested there and are flagged on their own, and the ones in a function argument or selector that is no arithmetic operand
    /// (<see cref="IsArithmeticOperand"/>). An operand is not entered: what is written in its subscripts or its arguments is an
    /// operand of the reference or the activation, not of this operation (<see cref="IsCoveredArithmetic"/> says the same).</summary>
    internal static IEnumerable<ParserRuleContext> OperandsOf(IParseTree operation, IOperandFacts facts)
    {
        for (int i = 0; i < operation.ChildCount; i++)
        {
            var child = operation.GetChild(i);
            if (child is CobolParserCore.ConditionalPhrasesContext) continue;
            // A SUM clause's RESET operand and a group's UPON detail are no addends (§2023:13.18.54.2): they are named, not added.
            if (child is CobolParserCore.ReportSumResetContext
                || child is CobolParserCore.DataReferenceContext && operation is CobolParserCore.ReportSumGroupContext) continue;
            if (child is CobolParserCore.FunctionArgumentContext arg && !IsArithmeticOperand(arg, facts)) continue;
            if (IsOperandReference(child, facts)) yield return (ParserRuleContext)child;
            else foreach (var nested in OperandsOf(child, facts)) yield return nested;
        }
    }

    /// <summary>Whether <paramref name="node"/> is an operand that denotes one data item: a data reference (an object property is one to the
    /// parser), a user-defined function's function-identifier, or an inline method invocation; a reference to an intrinsic function,
    /// the word FUNCTION written or omitted, is none.</summary>
    private static bool IsOperandReference(IParseTree node, IOperandFacts facts) =>
        node is CobolParserCore.InlineMethodInvocationContext
        || node is CobolParserCore.DataReferenceContext or CobolParserCore.FunctionCallContext
            && facts.IntrinsicOf((ParserRuleContext)node) is null;

    // The ONE query for "is this an arithmetic operation of its own". §2002:8.8.1.3 makes an operation use
    // native arithmetic when a native-usage item "is an operand in an arithmetic expression, an arithmetic statement, the SUM
    // clause, or certain integer and numeric functions"; the operations asked are therefore
    //   - the arithmetic statements and the report SUM clause;
    //   - an arithmetic expression outside them: one with an operator, or a sole operand that
    //     is compared (§2002:8.8.1.3.1, the NOTE of its first rule: "an arithmetic expression that contains only one operand and no
    //     operator. For example, IF (A = 1)"; §2002:8.8.4.1.1.3 "the comparison proceeds by the rules of native arithmetic" when
    //     an operand is a native item) or is an argument of a function;
    //   - a numeric or integer function outside them, asked over the
    //     arguments the function's argument schema makes arithmetic operands (IntrinsicArgumentRules.FlagsAsArithmetic).
    // A sole operand written as a subscript or reference-modification position selects an occurrence or a character and
    // performs no arithmetic, so it is no operation. The outermost operation asks for all of its nested operands.

    /// <summary>Whether <paramref name="node"/> references a numeric or integer intrinsic function.</summary>
    internal static bool IsArithmeticFunction(IParseTree node, IOperandFacts facts) =>
        node is CobolParserCore.DataReferenceContext or CobolParserCore.FunctionCallContext
        && facts.IntrinsicOf((ParserRuleContext)node) is { Type: IntrinsicType.Numeric or IntrinsicType.Integer };

    /// <summary>Whether the expression is an arithmetic operation: it carries an operator, or it is a sole operand that a
    /// relation or EVALUATE compares, or it is an arithmetic argument of a function.</summary>
    internal static bool IsOperation(CobolParserCore.ArithmeticExpressionContext expression, IOperandFacts facts) =>
        HasOperator(expression)
        || expression.Parent switch
        {
            CobolParserCore.FunctionArgumentContext arg => IsArithmeticOperand(arg, facts),
            CobolParserCore.ValueOperandContext { Parent: CobolParserCore.ComparisonOperandContext compared } =>
                IsComparedOperand(compared),
            CobolParserCore.ValueOperandContext { Parent: CobolParserCore.EvaluateSubjectContext
                or CobolParserCore.EvaluateWhenItemContext or CobolParserCore.ValueRangeContext } => true,
            _ => false,
        };

    /// <summary>Whether a comparison operand is compared: the operand of a relation, of an abbreviated relation or of a sign
    /// condition (§2002:8.8.4.1.1.3 and §2002:8.8.4.1.6 compare it with a value). The class condition and the omitted-argument
    /// condition compare nothing and perform no arithmetic (§2002:7.2.12.3 GR2).</summary>
    internal static bool IsComparedOperand(CobolParserCore.ComparisonOperandContext operand) =>
        operand.Parent switch
        {
            CobolParserCore.AbbreviatedRelationContext => true,
            // A comparisonExpression with no operator, class name or OMITTED is a bare operand: a condition-name (no native
            // item, so nothing to flag) or the object of an abbreviated combined relation (IF N = 1 OR B), whose subject and
            // operator §2002:8.8.4.2.4 SR1 insert, so it IS compared.
            CobolParserCore.ComparisonExpressionContext expression =>
                expression.OMITTED() is null && expression.refClassConditionName1 is null,
            _ => false,
        };

    /// <summary>Whether a <c>functionArgument</c> (the grammar's one operand rule for function arguments, subscripts and
    /// reference-modification positions) is an operand of arithmetic. An argument of an intrinsic function is one when the
    /// function's argument schema makes its WRITTEN position an arithmetic operand. A user-defined function's argument is passed to
    /// the function and is an operand of no arithmetic here; a subscript or reference-modification position is one only when it
    /// carries an operator.</summary>
    internal static bool IsArithmeticOperand(CobolParserCore.FunctionArgumentContext arg, IOperandFacts facts)
    {
        if (arg.fnArgPhraseWord() is not null) return false;   // LEADING, LAST, START …: a word of the function's format, no operand
        (ParserRuleContext? reference, int position, int count) = ArgumentPosition(arg);
        if (reference is not null && facts.IntrinsicOf(reference) is { } function) return IntrinsicArgumentRules.FlagsAsArithmetic(function, position, count);
        // A subscript is a position of the data reference that writes it; an argument of a user-defined function is none.
        return reference is not CobolParserCore.FunctionCallContext && HasOperator(arg);
    }

    /// <summary>The reference a <c>functionArgument</c> is the Nth argument or subscript of — a function call through its argument list, or
    /// through the subscript list of the reserved-word forms LENGTH / SIGN / SUM and RANDOM; a data reference, which is a function
    /// written without the word FUNCTION or a subscripted item, through its list — or null for a reference-modification
    /// position — with the number of arguments the list writes. N counts the arguments the way the function's schema does
    /// (<see cref="ArgSchema.WrittenAt"/>): a phrase word of the format (<c>fnArgPhraseWord</c>: TRIM's LEADING, FIND-STRING's
    /// LAST and START AFTER, §2023:15.96.2, §2023:15.37.2) is written among the arguments but is no position of the schema,
    /// so it is not counted. A phrase word that arrives as a plain name (ANYCASE, HEX …) is not skipped here:
    /// each follows every operand of the function it belongs to, or (SUBSTITUTE's ANYCASE) precedes a pair of a uniform tail.</summary>
    internal static (ParserRuleContext? Reference, int Position, int Count) ArgumentPosition(CobolParserCore.FunctionArgumentContext arg)
    {
        switch (arg.Parent)
        {
            case CobolParserCore.FunctionArgListContext { Parent: CobolParserCore.FunctionCallContext call } list:
                return (call, OperandsBefore(list.functionArgument(), arg), OperandsBefore(list.functionArgument(), null));
            case CobolParserCore.SubscriptItemContext
                { Parent: CobolParserCore.SubscriptListContext { Parent: CobolParserCore.SubscriptPartContext { Parent: CobolParserCore.FunctionCallContext call } } list } item:
                return (call, SubscriptsBefore(list, item), SubscriptsBefore(list, null));
            case CobolParserCore.SubscriptItemContext
                { Parent: CobolParserCore.SubscriptListContext { Parent: CobolParserCore.SubscriptPartContext
                    { Parent: CobolParserCore.DataReferenceSuffixContext { Parent: CobolParserCore.DataReferenceContext reference } } } list } item:
                return (reference, SubscriptsBefore(list, item), SubscriptsBefore(list, null));
            default:
                return (null, 0, 0);
        }
    }

    // The same count over a parenthesized list the parser read as subscripts: a phrase word (TRIM (X LEADING)) is no position of the schema.
    // With no item, the whole list is counted.
    private static int SubscriptsBefore(CobolParserCore.SubscriptListContext list, CobolParserCore.SubscriptItemContext? item)
    {
        int position = 0;
        foreach (var each in list.subscriptItem())
        {
            if (each == item) return position;
            if (each.functionArgument()?.fnArgPhraseWord() is null) position++;
        }
        return item is null ? position : throw new InvalidOperationException("a subscript is not in the list its parent names");
    }

    // The arguments written before arg, the phrase words not counted; with no arg, all of them.
    internal static int OperandsBefore(CobolParserCore.FunctionArgumentContext[] written, CobolParserCore.FunctionArgumentContext? arg)
    {
        int position = 0;
        foreach (var each in written)
        {
            if (each == arg) return position;
            if (each.fnArgPhraseWord() is null) position++;
        }
        return arg is null ? position : throw new InvalidOperationException("a function argument is not in the argument list its parent names");
    }

    /// <summary>True when the node sits inside an enclosing arithmetic operation — an arithmetic expression, an arithmetic
    /// function or one of the arithmetic statements asked as a whole — whose operands include it.</summary>
    internal static bool IsCoveredArithmetic(ParserRuleContext node, IOperandFacts facts)
    {
        for (RuleContext? c = node.Parent; c is not null; c = c.Parent)
            switch (c)
            {
                // An argument OperandsOf skips is asked by no enclosing operation, so nothing above it covers what it holds.
                case CobolParserCore.FunctionArgumentContext arg when !IsArithmeticOperand(arg, facts):
                case var operand when IsOperandReference(operand, facts):
                    return false;
                case CobolParserCore.ArithmeticExpressionContext outer when IsOperation(outer, facts):
                case var function when IsArithmeticFunction(function, facts):
                case var statement when IsArithmeticStatement(statement):
                    return true;
                // The SUM clause is one operation over its addends (§2002:8.8.1.3 names "the SUM clause"; GR9 sums them together).
                case CobolParserCore.ReportSumGroupContext:
                    return true;
                case CobolParserCore.ConditionalPhrasesContext:
                case CobolParserCore.StatementContext:
                    return false;
            }
        return false;
    }

    internal static bool HasOperator(IParseTree expression)
    {
        for (int i = 0; i < expression.ChildCount; i++)
        {
            var child = expression.GetChild(i);
            if (child is CobolParserCore.AddOpContext or CobolParserCore.MulOpContext
                || child is ITerminalNode { Symbol.Type: CobolParserCore.POWER } || HasOperator(child)) return true;
        }
        return false;
    }

    /// <summary>Whether an operand of this description makes its operation use native arithmetic (§2002:8.8.1.3).</summary>
    internal static bool IsNativeOperand(PicInfo? pic) => pic is { } p && IsNativeUsage(p.Usage);

    /// <summary>⛔ WHETHER A COMPARED OPERAND IS ONE "FOR WHICH NATIVE ARITHMETIC APPLIES": "one or both of the operands is an
    /// operand for which native arithmetic applies, the comparison proceeds by the rules of native arithmetic regardless of the mode
    /// of arithmetic in effect" (§2002:8.8.4.1.1.3, §2014:8.8.4.1.1.3). It is an item of a native usage
    /// (<see cref="IsNativeOperand(PicInfo?)"/>), an expression or function evaluated by native arithmetic
    /// (<see cref="BoundExpr.NativeArithmeticOperation"/>), or the intermediate item that holds the value of one
    /// (<see cref="DataItem.HoldsNativeArithmeticValue"/>). An item of a standard floating-point usage (FLOAT-BINARY-64 ...) is none:
    /// §2014:8.8.1.3 does not name it. Asked by the one numeric comparison of the emitter
    /// (<c>ConditionRenderer.NumericRelationalNode</c>), so a relation, an EVALUATE pair and a condition-name share the answer.</summary>
    public static bool IsNativeOperand(BoundOperand operand) => operand switch
    {
        BoundFieldOperand { Place.Item: var item } => item.HoldsNativeArithmeticValue || IsNativeOperand(item.OperandPic),
        BoundComputedOperand { Expr: var expression } =>
            expression.NativeArithmeticOperation is true || expression is BoundNumRef { Place.Item: var item } && IsNativeOperand(item.OperandPic),
        _ => false,
    };

    /// <summary>Whether the ADD or SUBTRACT of one pair of corresponding items uses native arithmetic: each pair is a separate statement
    /// (§2002:14.8.2.3 GR5, §2002:14.8.40.3 GR5), whose two operands are the pair's items.</summary>
    internal static bool PairUsesNativeArithmetic(DataItem sending, DataItem receiving) =>
        IsNativeOperand(sending.OperandPic) || IsNativeOperand(receiving.OperandPic);

    /// <summary>Whether <paramref name="operation"/>'s own operands (<see cref="OperandsOf"/>) include one that denotes an item of a
    /// native usage.</summary>
    internal static bool UsesNativeArithmetic(IParseTree operation, IOperandFacts facts) =>
        OperandsOf(operation, facts).Any(operand => IsNativeOperand(facts.OperandItemOf(operand)?.OperandPic));

    /// <summary>Whether the SUM clause of one report entry uses native arithmetic (§2002:8.8.1.3: the clause is itself an operation,
    /// its addends summed together by §2023:13.18.54.4 GR9): true when an addend that is written in the clause
    /// (<paramref name="written"/>, each a <c>reportValueOperand</c>) or a rolled addend's source operand
    /// (<paramref name="sources"/>, an identifier or a SOURCE expression) has an operand of a native usage.</summary>
    internal static bool SumClauseUsesNativeArithmetic(IEnumerable<IParseTree> written, IEnumerable<IParseTree> sources, IOperandFacts facts) =>
        written.Any(w => UsesNativeArithmetic(w, facts))
        || sources.Any(s => IsOperandReference(s, facts)
            ? IsNativeOperand(facts.OperandItemOf((ParserRuleContext)s)?.OperandPic) : UsesNativeArithmetic(s, facts));

    /// <summary>The arithmetic statements (§2002:14.6.6): ADD, COMPUTE, DIVIDE, MULTIPLY and SUBTRACT.</summary>
    internal static bool IsArithmeticStatement(IParseTree node) =>
        node is CobolParserCore.AddStatementContext or CobolParserCore.SubtractStatementContext
            or CobolParserCore.MultiplyStatementContext or CobolParserCore.DivideStatementContext
            or CobolParserCore.ComputeStatementContext;

    /// <summary>Whether <paramref name="node"/> is an operation of its own (§2002:8.8.1.3): an arithmetic statement, or an
    /// arithmetic expression or numeric or integer function that no enclosing operation covers
    /// (<see cref="IsCoveredArithmetic"/>). The arithmetic in force is decided for each such operation, over its own operands.</summary>
    internal static bool IsOwnOperation(ParserRuleContext node, IOperandFacts facts) =>
        IsOperationRoot(node, facts) && !IsCoveredArithmetic(node, facts);

    /// <summary>The arithmetic in force for <paramref name="statement"/> as a whole: true when it performs at least one operation
    /// of its own and EVERY one uses native arithmetic (each operation decided over its own operands, §2002:8.8.1.3: "When a data
    /// item described with a usage of binary-char ... is an operand in an arithmetic expression, an arithmetic statement ... the
    /// techniques used shall be those specified for native arithmetic"). An arithmetic statement is one operation. A statement
    /// whose operations disagree (<c>IF FL &gt; 1 AND D / 3 * 3 = 20</c>) is false: standard as a statement, and each of its
    /// native operations puts native arithmetic in force for itself where it binds and renders (
    /// <c>BinderContext.OperationArithmetic</c>, <c>BoundExpr.NativeArithmeticOperation</c>). The statements nested in it (an IF's
    /// branches, a conditional phrase's statements) are not its own: each is asked when it binds.</summary>
    internal static bool StatementUsesNativeArithmetic(CobolParserCore.StatementContext statement, IOperandFacts facts)
    {
        bool anyNative = false, anyStandard = false;
        Visit(statement);
        return anyNative && !anyStandard;

        void Visit(IParseTree node)
        {
            for (int i = 0; i < node.ChildCount && !anyStandard; i++)
            {
                var child = node.GetChild(i);
                if (child is CobolParserCore.StatementContext or CobolParserCore.ConditionalPhrasesContext) continue;
                if (child is ParserRuleContext rule && IsOwnOperation(rule, facts))
                {
                    if (UsesNativeArithmetic(rule, facts)) anyNative = true; else anyStandard = true;
                    if (IsArithmeticStatement(rule)) continue;   // its expressions are its operands, covered by it
                }
                Visit(child);
            }
        }
    }

    private static bool IsOperationRoot(IParseTree node, IOperandFacts facts) =>
        IsArithmeticStatement(node)
        || node is CobolParserCore.ArithmeticExpressionContext expression && IsOperation(expression, facts)
        || IsArithmeticFunction(node, facts);
}
