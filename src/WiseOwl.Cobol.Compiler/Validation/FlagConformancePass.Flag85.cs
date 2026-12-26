// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Expressions;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;        // BoundOperand: a MOVE's sending operand
using WiseOwl.Cobol.Compiler.Binding.Model;        // DataItem / PicInfo / Usage / OdoModel
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;   // IntrinsicBinder's operand extents
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore; QuotedLiteral
using WiseOwl.Cobol.Frontend.Preprocessor;// FlagOption
using static WiseOwl.Cobol.Compiler.Binding.NativeArithmeticOperations;   // the one operation rule of §2002:8.8.1.3

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The <c>&gt;&gt;FLAG-85</c> (§2002:7.2.11) and <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> (§2002:7.2.12) detectors — the
/// same warning mechanism, the same <see cref="FlagState"/> fold and the same parse-tree walk as the FLAG-02 / FLAG-14
/// detectors of <c>FlagConformancePass.cs</c> (<c>docs/rearchitecture/DESIGN-flag-directives.md</c>).
/// One detector per GR4 sub-rule, each a PARSE-NODE test (or, where §2002:7.2.11.3 names a property of a data item, a test
/// of the item the binder RESOLVED the operand to — never a spelling match), each guarded by the
/// option's fold at the construct's line so that a source with no FLAG-85 directive pays nothing.
/// </summary>
internal sealed partial class FlagConformancePass
{
    // A statement's references to a data item that could be zero-length flag the STATEMENT once (§2002:7.2.11.3 GR4 k:
    // "any statement that references a data item that could be a zero-length item shall be flagged"), however many such
    // references it holds; the walk's nested statements each get their own latch.
    private bool _zeroLengthFlaggedInStatement;

    public override object? VisitStatement(CobolParserCore.StatementContext ctx)
    {
        bool saved = _zeroLengthFlaggedInStatement;
        _zeroLengthFlaggedInStatement = false;
        try { return base.VisitChildren(ctx); }
        finally { _zeroLengthFlaggedInStatement = saved; }
    }

    // ── FLAG-85 g NUMVAL and e FUNCTION-ARGUMENT (§2002:7.2.11.3 GR4 g, e): the INTRINSIC function of that name, so a user-defined
    //    function the REPOSITORY gives it is not flagged, and a >>COBOL-WORDS synonym of it is. ──
    private void FlagFunctionReference85(ParserRuleContext ctx)
    {
        if (_resolved.IntrinsicOf(ctx) is not { } function) return;

        if (function.Id is IntrinsicFunction.Numval or IntrinsicFunction.NumvalC)
            Flag(FlagOption.Flag85Numval, ctx.Start.Line, $"the reference to FUNCTION {function.Name}");

        // e: RANDOM followed IMMEDIATELY by a parenthesized arithmetic expression, written as an argument of a function that
        // allows several arithmetic-expression arguments. The 1985 text read that parenthesized expression as the next
        // argument of the enclosing function; the 2002 text makes the parenthesis RANDOM's own argument list.
        if (function.Id is IntrinsicFunction.Random && HasArgumentList(ctx) && EnclosingFunction(ctx) is { } outer
            && AllowsMultipleArithmeticArguments(outer))
            Flag(FlagOption.Flag85FunctionArgument, ctx.Start.Line,
                "FUNCTION RANDOM followed by a parenthesized arithmetic expression inside a function with several arithmetic arguments");
    }

    private static bool HasArgumentList(ParserRuleContext reference) => reference switch
    {
        CobolParserCore.FunctionCallContext call => call.functionArgList() is not null || call.subscriptPart()?.subscriptList() is not null,
        CobolParserCore.DataReferenceContext dref => dref.dataReferenceSuffix() is [var first, ..] && first.subscriptPart()?.subscriptList() is not null,
        _ => false,
    };

    /// <summary>The intrinsic function in whose argument <paramref name="ctx"/> is written, or null: the nearest enclosing reference is a
    /// subscripted item, whose subscript it is, or a user-defined function, or there is none.</summary>
    private IntrinsicSig? EnclosingFunction(ParserRuleContext ctx)
    {
        for (RuleContext? c = ctx.Parent; c is not null; c = c.Parent)
            if (c is CobolParserCore.FunctionCallContext or CobolParserCore.DataReferenceContext) return _resolved.IntrinsicOf((ParserRuleContext)c);
        return null;
    }

    /// <summary>§2002:7.2.11.3 GR4 e: "a function that allows multiple arithmetic expressions as arguments" — an
    /// intrinsic function whose catalog row admits more than one argument and whose argument schema makes its first two
    /// arithmetic operands (<see cref="IntrinsicArgumentRules.FlagsAsArithmetic"/>: numeric, integer, or the
    /// category-polymorphic MAX/MIN family).</summary>
    private static bool AllowsMultipleArithmeticArguments(IntrinsicSig function) =>
        function.MaxArgs >= 2
        && IntrinsicArgumentRules.FlagsAsArithmetic(function.Id, 0, function.MaxArgs) && IntrinsicArgumentRules.FlagsAsArithmetic(function.Id, 1, function.MaxArgs);

    // ── FLAG-85 b CORRESPONDING (§2002:7.2.11.3 GR4b): an ADD, MOVE or SUBTRACT with the CORRESPONDING phrase, when
    //    "subscripting with other than a constant is specified on any of the operands". A constant is a numeric literal or a
    //    constant-name, "used anywhere that a format specifies a literal" (§2002:13.9.2 SR2). ──
    private void FlagCorresponding(int line, params CobolParserCore.DataReferenceContext?[] operands)
    {
        if (!_flag.IsOnAt(line, FlagOption.Flag85Corresponding)) return;
        if (operands.Any(o => o is not null && _resolved.ItemOf(o) is not null && HasNonConstantSubscript(o)))   // `F (X)` with the word FUNCTION omitted has no subscript
            Flag(FlagOption.Flag85Corresponding, line, "the CORRESPONDING statement with a non-constant subscript on an operand");
    }

    private bool HasNonConstantSubscript(CobolParserCore.DataReferenceContext dref)
    {
        foreach (var part in Descendants<CobolParserCore.SubscriptPartContext>(dref))
            foreach (var item in part.subscriptList()?.subscriptItem() ?? [])
                if (!IsIntegerLiteralText(item.GetText()) && !IsConstantName(item))
                    return true;   // ALL, a data-name, an index-name, an expression
        return false;
    }

    /// <summary>Whether a subscript is a constant-name written alone, as the subscript renderer identified it.</summary>
    private bool IsConstantName(CobolParserCore.SubscriptItemContext item)
        => item.functionArgument()?.arithmeticExpression() is { } expression
           && SoleOperand.DataRef(expression) is { } name && _resolved.IsConstant(name);

    private static bool IsIntegerLiteralText(string text)
    {
        int i = text.Length > 0 && text[0] is '+' or '-' ? 1 : 0;
        if (i == text.Length) return false;
        for (; i < text.Length; i++)
            if (!char.IsAsciiDigit(text[i])) return false;
        return true;
    }

    public override object? VisitAddStatement(CobolParserCore.AddStatementContext ctx)
    {
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)
            FlagCorresponding(ctx.Start.Line, ctx.sendingIdentifier()?.dataReference(), ctx.receivingIdentifier()?.dataReference());
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitSubtractStatement(CobolParserCore.SubtractStatementContext ctx)
    {
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)
            FlagCorresponding(ctx.Start.Line, ctx.sendingIdentifier()?.dataReference(), ctx.receivingIdentifier()?.dataReference());
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitMultiplyStatement(CobolParserCore.MultiplyStatementContext ctx)
    {
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitComputeStatement(CobolParserCore.ComputeStatementContext ctx)
    {
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    // ── FLAG-85 d DIVIDE (§2002:7.2.11.3 GR4d): a DIVIDE with the REMAINDER phrase, "if the quotient data item is not
    //    described with a sign … and either the divisor or dividend is described with a sign". The quotient is the GIVING
    //    item (REMAINDER is a GIVING-format phrase); the dividend and the divisor are the statement's other two operands,
    //    whichever of INTO / BY names them. A numeric or integer function "has an operational sign" (§2002:15.1 GR4 and GR5). ──
    public override object? VisitDivideStatement(CobolParserCore.DivideStatementContext ctx)
    {
        int line = ctx.Start.Line;
        if (ctx.divideRemainderPhrase() is not null && _flag.IsOnAt(line, FlagOption.Flag85Divide)
            && ctx.arithmeticGivingPhrase()?.receivingArithmeticOperand() is [{ } quotient, ..]
            && quotient.receivingIdentifier()?.dataReference() is { } quotientRef
            && _resolved.OperandItemOf(quotientRef)?.OperandPic is { } quotientPic && !quotientPic.HoldsSign)
        {
            IEnumerable<ParserRuleContext?> operands =
                [ctx.sendingOperand(), .. ctx.divideIntoPhrase()?.arithmeticPhraseOperand() ?? ctx.divideByPhrase()?.arithmeticPhraseOperand() ?? []];
            if (operands.Any(o => o is not null && Reference(o) is { } written
                    && (IsArithmeticFunction(written, _resolved) || _resolved.OperandItemOf(written)?.OperandPic is { HoldsSign: true })))
                Flag(FlagOption.Flag85Divide, line, "the DIVIDE … REMAINDER with an unsigned quotient and a signed divisor or dividend");
        }
        FlagNativeArithmetic(ctx, line);
        return base.VisitChildren(ctx);
    }

    /// <summary>The reference a statement's operand is: the first data reference, function call or inline method invocation in it, or null (a literal).</summary>
    private static ParserRuleContext? Reference(ParserRuleContext operand) =>
        operand as CobolParserCore.DataReferenceContext ?? operand as CobolParserCore.FunctionCallContext
        ?? operand as CobolParserCore.InlineMethodInvocationContext
        ?? (ParserRuleContext?)operand.GetRuleContexts<ParserRuleContext>().Select(Reference).FirstOrDefault(r => r is not null);

    // ── FLAG-85 c DE-EDITING and f MOVE (§2002:7.2.11.3 GR4 c, f), and b CORRESPONDING for MOVE CORRESPONDING. ──
    private void FlagMove85(CobolParserCore.MoveStatementContext ctx)
    {
        int line = ctx.Start.Line;
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)
            FlagCorresponding(line, ctx.sendingIdentifier()?.dataReference(), ctx.receivingIdentifier()?.dataReference());

        // Every sending and receiving operand pair the binder moved: a MOVE CORRESPONDING is one MOVE for each pair of corresponding
        // items (§2002:14.8.24.3 GR6, §2014:14.9.24.3 GR11). The operands are read as bound: a reference-modified operand
        // is the data item the modification creates, with its own length and category (§2002:8.4.2.3.3 GR5 and GR6).
        var pairs = _resolved.PairsOf(ctx);

        // c: §2002:14.8.24.3 GR3 — "De-editing takes place only when the sending operand is a numeric-edited data item and the
        // receiving item is a numeric or a numeric-edited data item."
        if (pairs.Any(pair => CategoryOf(pair.Sending) is PicCategory.NumericEdited
                && CategoryOf(new BoundFieldOperand(pair.Receiving)) is PicCategory.Numeric or PicCategory.NumericEdited))
            Flag(FlagOption.Flag85DeEditing, line, "the de-editing MOVE");

        // f: an alphanumeric literal or data item of more than 31 characters moved to a numeric data item. A length only the run time
        // knows counts at the most it can be: GR1 asks for the "incompatibilities potentially affecting existing programs".
        if (pairs.Any(pair => CategoryOf(new BoundFieldOperand(pair.Receiving)) is PicCategory.Numeric
                && pair.Sending is BoundStringLiteral or BoundFieldOperand or BoundComputedOperand
                && CategoryOf(pair.Sending) is PicCategory.Alphanumeric
                && IntrinsicBinder.GreatestWidth(pair.Sending) is not <= 31))
            Flag(FlagOption.Flag85Move, line, "the MOVE of an alphanumeric operand longer than 31 characters to a numeric item");

        // k: the corresponding items are operands of the MOVE without being written in it.
        if (pairs.Any(pair => IntrinsicBinder.CanBeZeroLength(pair.Sending) || pair.Receiving.Item.MinimumLengthIsZero))
            FlagZeroLength(line, "the statement that references a data item that could be zero-length");
    }

    private static PicCategory? CategoryOf(BoundOperand operand) => IntrinsicResultType.OperandCategory(operand);

    // ── FLAG-85 h SET (§2002:7.2.11.3 GR4h): "If a condition-setting format SET statement references a variable length
    //    group item". The condition-name's conditional variable is the item the statement references; a variable-length
    //    group is a group holding an OCCURS … DEPENDING ON table. ──
    public override object? VisitSetBooleanStatement(CobolParserCore.SetBooleanStatementContext ctx)
    {
        int line = ctx.Start.Line;
        if (_flag.IsOnAt(line, FlagOption.Flag85Set)
            && ctx.setConditionPhrase().SelectMany(p => p.dataReference()).Any(dref =>
                _resolved.ConditionOf(dref) is { } condition && IsVariableLengthGroup(condition.Parent)))
            Flag(FlagOption.Flag85Set, line, "the condition-setting SET of a variable-length group item");
        return base.VisitChildren(ctx);
    }

    private static bool IsVariableLengthGroup(DataItem item) => item.IsGroup && RecordTree.OdoTableBeneath(item) is not null;

    // ── FLAG-85 i STANDARD-1 and j STANDARD-2 (§2002:7.2.11.3 GR4 i, j): the ALPHABET clause that specifies it. ──
    public override object? VisitAlphabetClause(CobolParserCore.AlphabetClauseContext ctx)
    {
        if (ctx.alphabetDefinition() is { } definition)
        {
            if (definition.STANDARD_1() is not null)
                Flag(FlagOption.Flag85Standard1, ctx.Start.Line, "the ALPHABET clause that specifies STANDARD-1");
            else if (definition.STANDARD_2() is not null)
                Flag(FlagOption.Flag85Standard2, ctx.Start.Line, "the ALPHABET clause that specifies STANDARD-2");
        }
        return base.VisitChildren(ctx);
    }

    // ── FLAG-85 k ZERO-LENGTH (§2002:7.2.11.3 GR4k): "A READ statement that could return a zero-length item or any statement
    //    that references a data item that could be a zero-length item". "Could be" is the DESCRIPTION's answer — a minimum
    //    length of zero (DataItem.MinimumLengthIsZero, the first half of §2023:8.5.4) — or the function's: "an intrinsic function
    //    that returns a zero-length value" is a zero-length item too (§2002:8.5.4 GR5, §2014:8.5.4 GR6), and a function-identifier
    //    references the data item that holds the value (§2002:8.4.2.2.3 GR1). A condition-name references its conditional variable.
    //    A file could return one whose smallest record has no character positions (FileModel.VaryMin). ──
    private void FlagZeroLengthReference(ParserRuleContext reference)
    {
        if (_zeroLengthFlaggedInStatement || !_flag.IsOnAt(reference.Start.Line, FlagOption.Flag85ZeroLength)) return;
        if (_resolved.OperandItemOf(reference) is { MinimumLengthIsZero: true }
            || _resolved.IntrinsicReferenceOf(reference) is { Value: var value } && IntrinsicBinder.CanBeZeroLength(value)
            || reference is CobolParserCore.DataReferenceContext dref && _resolved.ConditionOf(dref) is { Parent.MinimumLengthIsZero: true })
            FlagZeroLength(reference.Start.Line, "the statement that references a data item that could be zero-length");
    }

    private void FlagZeroLength(int line, string where)
    {
        if (_zeroLengthFlaggedInStatement || !_flag.IsOnAt(line, FlagOption.Flag85ZeroLength)) return;
        _zeroLengthFlaggedInStatement = true;
        Flag(FlagOption.Flag85ZeroLength, line, where);
    }

    private void FlagReadZeroLength(FileModel? file, int line)
    {
        if (file is { VaryMin: 0 }) FlagZeroLength(line, "the READ of a file whose record could be zero-length");
    }

    // ── FLAG-NATIVE-ARITHMETIC (§2002:7.2.12.3 GR1–GR4). "If standard arithmetic has been specified or implied for the
    //    source unit and ON is explicitly or implicitly specified, flagging is enabled for any operation that uses or has the
    //    potential to use native arithmetic" (GR2); "If native arithmetic is in effect, no flagging … occurs" (GR4). Under
    //    standard arithmetic an operation uses native arithmetic when an operand is described with usage binary-char,
    //    binary-short, binary-long, binary-double, float-short, float-long or float-extended (§2002:8.8.1.3). The
    //    operations are the arithmetic statements (§2002:14.6.6), an arithmetic expression anywhere else, and the report
    //    SUM clause (§2002:8.8.1.1 lists the same three). ──
    private void FlagNativeArithmetic(ParserRuleContext operation, int line)
    {
        if (!_flag.IsOnAt(line, FlagOption.FlagNativeArithmeticOperation) || !StandardArithmeticInEffect()) return;
        // The items an ADD or SUBTRACT CORRESPONDING adds are operands of it without being written in it (§2002:14.6.5).
        if (UsesNativeArithmetic(operation, _resolved)
            || _resolved.PairsOf(operation).Any(pair => pair.Sending is BoundFieldOperand { Place.Item: var sending } && PairUsesNativeArithmetic(sending, pair.Receiving.Item)))
            Flag(FlagOption.FlagNativeArithmeticOperation, line, "the arithmetic operation with an operand that uses native arithmetic");
    }

    /// <summary>Whether the unit — or the method — has standard arithmetic specified: its effective OPTIONS paragraph names
    /// ARITHMETIC IS STANDARD; absent or NATIVE is native arithmetic in effect (§2002:8.8.1.2), and the 2014 modes
    /// STANDARD-BINARY / STANDARD-DECIMAL use no native arithmetic (§2014:7.3.13.3 GR2).</summary>
    private bool StandardArithmeticInEffect() => _procedure?.Options.Arithmetic == ArithmeticMode.Standard;

    /// <summary>An arithmetic expression that is not part of one of the flagged operations (a condition's, a subscript's, a
    /// function argument's …) is an arithmetic operation of its own when it is an <see cref="IsOperation"/>; only the
    /// OUTERMOST is asked, its operands including every nested one.</summary>
    public override object? VisitArithmeticExpression(CobolParserCore.ArithmeticExpressionContext ctx)
    {
        if (_flag.IsOnAt(ctx.Start.Line, FlagOption.FlagNativeArithmeticOperation)
            && IsOwnOperation(ctx, _resolved))
            FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>A numeric or integer intrinsic function (§2002:15.3.1) is an arithmetic operation whose operands are its
    /// arithmetic arguments; asked when it is not inside another flagged operation.</summary>
    private void FlagNativeArithmeticFunction(ParserRuleContext call)
    {
        if (_flag.IsOnAt(call.Start.Line, FlagOption.FlagNativeArithmeticOperation) && IsOwnOperation(call, _resolved))
            FlagNativeArithmetic(call, call.Start.Line);
    }

    public override object? VisitReportSumClause(CobolParserCore.ReportSumClauseContext ctx)
    {
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    private static IEnumerable<T> Descendants<T>(IParseTree node) where T : IParseTree
    {
        for (int i = 0; i < node.ChildCount; i++)
        {
            var child = node.GetChild(i);
            if (child is T match) yield return match;
            foreach (var nested in Descendants<T>(child)) yield return nested;
        }
    }
}
