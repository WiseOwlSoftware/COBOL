// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;              // IntrinsicCatalog
using WiseOwl.Cobol.Compiler.Binding.Model;        // DataItem / PicInfo / Usage / OdoModel
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;   // ConditionBinder.SoleDataRef (the canonical bare-operand unwrap)
using WiseOwl.Cobol.Frontend.Common;               // LiteralClass
using WiseOwl.Cobol.Editions;             // CobolKeywords
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore; QuotedLiteral
using WiseOwl.Cobol.Frontend.Preprocessor;// FlagOption

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The <c>&gt;&gt;FLAG-85</c> (§2002:7.2.11) and <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> (§2002:7.2.12) detectors — the
/// same warning mechanism, the same <see cref="FlagState"/> fold and the same parse-tree walk as the FLAG-02 / FLAG-14
/// detectors of <c>FlagConformancePass.cs</c> (kb/Work PB5600; <c>docs/rearchitecture/DESIGN-flag-directives.md</c>).
/// One detector per GR4 sub-rule, each a PARSE-NODE test (or, where §2002:7.2.11.3 names a property of a data item, a test
/// of the item the binder RESOLVED the operand to — never a spelling match, kb/Work PB3288, PB6388), each guarded by the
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

    // ── FLAG-85 g NUMVAL and e FUNCTION-ARGUMENT (§2002:7.2.11.3 GR4 g, e). ──
    private void FlagFunctionCall85(CobolParserCore.FunctionCallContext ctx)
    {
        string? name = ctx.functionName()?.GetText() ?? ctx.RANDOM()?.GetText();
        if (name is null) return;

        if (CobolKeywords.Same(name, "NUMVAL") || CobolKeywords.Same(name, "NUMVAL-C"))
            Flag(FlagOption.Flag85Numval, ctx.Start.Line, $"the reference to FUNCTION {CobolKeywords.Spelling(name)}");

        // e: RANDOM followed IMMEDIATELY by a parenthesized arithmetic expression, written as an argument of a function that
        // allows several arithmetic-expression arguments. The 1985 text read that parenthesized expression as the next
        // argument of the enclosing function; the 2002 text makes the parenthesis RANDOM's own argument list.
        if (CobolKeywords.Same(name, "RANDOM") && RandomHasParenthesizedArgument(ctx)
            && EnclosingFunction(ctx) is { } outer
            && AllowsMultipleArithmeticArguments(outer))
            Flag(FlagOption.Flag85FunctionArgument, ctx.Start.Line,
                "FUNCTION RANDOM followed by a parenthesized arithmetic expression inside a function with several arithmetic arguments");
    }

    private static bool RandomHasParenthesizedArgument(CobolParserCore.FunctionCallContext ctx) =>
        ctx.FNARG_LPAREN() is not null
            ? ctx.functionArgList()?.functionArgument().Length > 0
            : ctx.subscriptPart()?.subscriptList()?.subscriptItem().Length > 0;

    /// <summary>The function call whose argument list holds <paramref name="ctx"/> (the nearest enclosing call), or null.</summary>
    private static CobolParserCore.FunctionCallContext? EnclosingFunction(ParserRuleContext ctx)
    {
        for (RuleContext? c = ctx.Parent; c is not null; c = c.Parent)
            if (c is CobolParserCore.FunctionCallContext outer) return outer;
        return null;
    }

    /// <summary>§2002:7.2.11.3 GR4 e: "a function that allows multiple arithmetic expressions as arguments" — an
    /// intrinsic function whose catalog row admits more than one argument and whose argument schema makes its first two
    /// arithmetic operands (<see cref="IntrinsicArgumentRules.FlagsAsArithmetic"/>: numeric, integer, or the
    /// category-polymorphic MAX/MIN family).</summary>
    private static bool AllowsMultipleArithmeticArguments(CobolParserCore.FunctionCallContext call) =>
        IntrinsicOf(call) is { MaxArgs: >= 2 } sig
        && IntrinsicArgumentRules.FlagsAsArithmetic(sig, 0) && IntrinsicArgumentRules.FlagsAsArithmetic(sig, 1);

    /// <summary>The catalog row of the intrinsic function a call names (the <c>FUNCTION</c> form, the reserved-word
    /// forms LENGTH / SIGN / SUM and RANDOM), or null for a user-defined function.</summary>
    private static IntrinsicSig? IntrinsicOf(CobolParserCore.FunctionCallContext call)
    {
        string? name = call.functionName()?.GetText() ?? call.reservedIntrinsicArgFn()?.GetText() ?? call.RANDOM()?.GetText();
        return name is not null && IntrinsicCatalog.TryGet(name, out var sig) ? sig : null;
    }

    // ── FLAG-85 b CORRESPONDING (§2002:7.2.11.3 GR4b): an ADD, MOVE or SUBTRACT with the CORRESPONDING phrase, when
    //    "subscripting with other than a constant is specified on any of the operands". A constant is a numeric literal or a
    //    constant-name, "used anywhere that a format specifies a literal" (§2002:13.9.2 SR2; kb/Work PB5745). ──
    private void FlagCorresponding(int line, params CobolParserCore.DataReferenceContext?[] operands)
    {
        if (!_flag.IsOnAt(line, FlagOption.Flag85Corresponding)) return;
        if (operands.Any(o => o is not null && HasNonConstantSubscript(o)))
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
           && ConditionBinder.SoleDataRef(expression) is { } name && _resolved.IsConstant(name);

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
            FlagCorresponding(ctx.Start.Line, ctx.dataReference(), ctx.receivingIdentifier()?.dataReference());
        FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitSubtractStatement(CobolParserCore.SubtractStatementContext ctx)
    {
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)
            FlagCorresponding(ctx.Start.Line, ctx.dataReference(), ctx.receivingIdentifier()?.dataReference());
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
    //    whichever of INTO / BY names them. ──
    public override object? VisitDivideStatement(CobolParserCore.DivideStatementContext ctx)
    {
        int line = ctx.Start.Line;
        if (ctx.divideRemainderPhrase() is not null && _flag.IsOnAt(line, FlagOption.Flag85Divide)
            && ctx.arithmeticGivingPhrase()?.receivingArithmeticOperand() is [{ } quotient, ..]
            && quotient.receivingIdentifier()?.dataReference() is { } quotientRef
            && _resolved.ItemOf(quotientRef)?.OperandPic is { } quotientPic && !quotientPic.HoldsSign)
        {
            var operands = new List<CobolParserCore.DataReferenceContext?> { ctx.sendingOperand()?.dataReference() };
            var phrase = ctx.divideIntoPhrase()?.arithmeticPhraseOperand() ?? ctx.divideByPhrase()?.arithmeticPhraseOperand() ?? [];
            operands.AddRange(phrase.Select(p => p.receivingIdentifier()?.dataReference()));
            if (operands.Any(o => o is not null && _resolved.ItemOf(o)?.OperandPic is { } pic && pic.HoldsSign))
                Flag(FlagOption.Flag85Divide, line, "the DIVIDE … REMAINDER with an unsigned quotient and a signed divisor or dividend");
        }
        FlagNativeArithmetic(ctx, line);
        return base.VisitChildren(ctx);
    }

    // ── FLAG-85 c DE-EDITING and f MOVE (§2002:7.2.11.3 GR4 c, f), and b CORRESPONDING for MOVE CORRESPONDING. ──
    private void FlagMove85(CobolParserCore.MoveStatementContext ctx)
    {
        int line = ctx.Start.Line;
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)
        {
            FlagCorresponding(line, ctx.dataReference(), ctx.receivingIdentifier()?.dataReference());
            return;
        }
        if (ctx.sendingOperand() is not { } send) return;
        var receivers = ctx.moveReceivingPhrase()?.receivingIdentifier()
            .Select(r => r.dataReference()).OfType<CobolParserCore.DataReferenceContext>().Select(_resolved.ItemOf)
            .OfType<DataItem>().Select(i => i.OperandPic).OfType<PicInfo>().ToList() ?? [];

        // c: §2002:14.8.24.3 GR3 — "De-editing takes place only when the sending operand is a numeric-edited data item and the
        // receiving item is a numeric or a numeric-edited data item."
        if (_flag.IsOnAt(line, FlagOption.Flag85DeEditing)
            && send.dataReference() is { } sendRef && _resolved.ItemOf(sendRef)?.OperandPic is { Category: PicCategory.NumericEdited }
            && receivers.Any(p => p.Category is PicCategory.Numeric or PicCategory.NumericEdited))
            Flag(FlagOption.Flag85DeEditing, line, "the de-editing MOVE");

        // f: an alphanumeric literal or data item of more than 31 characters moved to a numeric data item.
        if (_flag.IsOnAt(line, FlagOption.Flag85Move) && receivers.Any(p => p.Category == PicCategory.Numeric)
            && SendingCharacterCount(send) > 31)
            Flag(FlagOption.Flag85Move, line, "the MOVE of an alphanumeric operand longer than 31 characters to a numeric item");
    }

    /// <summary>The character count of an ALPHANUMERIC sending operand — an alphanumeric (plain or hexadecimal) literal or
    /// an alphanumeric / group data item — else 0 (numeric, national and every other operand are not §2002:7.2.11.3 GR4 f's).</summary>
    private int SendingCharacterCount(CobolParserCore.SendingOperandContext send)
    {
        if (send.literal()?.nonNumericLiteral() is { } literal)
            return QuotedLiteral.In(literal) is { Class: LiteralClass.Alphanumeric } quoted ? quoted.Value.Length : 0;
        if (send.dataReference() is { } dref && _resolved.ItemOf(dref) is { } item
            && (item.IsPlainGroup || item.OperandPic is { Category: PicCategory.Alphanumeric }))
            return item.ImageWidth;
        return 0;
    }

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

    private static bool IsVariableLengthGroup(DataItem item) => item.IsGroup && DataItem.OdoTableBeneath(item) is not null;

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
    //    length of zero (DataItem.MinimumLengthIsZero, the first half of §2023:8.5.4) — and a file whose smallest record
    //    could have no character positions (FileModel.VaryMin). ──
    private void FlagZeroLengthReference(CobolParserCore.DataReferenceContext ctx)
    {
        int line = ctx.Start.Line;
        if (_zeroLengthFlaggedInStatement || !_flag.IsOnAt(line, FlagOption.Flag85ZeroLength)) return;
        if (_resolved.ItemOf(ctx) is { MinimumLengthIsZero: true })
        {
            _zeroLengthFlaggedInStatement = true;
            Flag(FlagOption.Flag85ZeroLength, line, "the statement that references a data item that could be zero-length");
        }
    }

    private void FlagReadZeroLength(FileModel? file, int line)
    {
        if (file is { VaryMin: 0 } && !_zeroLengthFlaggedInStatement && _flag.IsOnAt(line, FlagOption.Flag85ZeroLength))
        {
            _zeroLengthFlaggedInStatement = true;
            Flag(FlagOption.Flag85ZeroLength, line, "the READ of a file whose record could be zero-length");
        }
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
        if (OperandsOf(operation).Any(UsesNativeArithmetic))
            Flag(FlagOption.FlagNativeArithmeticOperation, line, "the arithmetic operation with an operand that uses native arithmetic");
    }

    /// <summary>Whether the unit — or the method — has standard arithmetic specified: its effective OPTIONS paragraph names
    /// ARITHMETIC IS STANDARD; absent or NATIVE is native arithmetic in effect (§2002:8.8.1.2), and the 2014 modes
    /// STANDARD-BINARY / STANDARD-DECIMAL use no native arithmetic (§2014:7.3.13.3 GR2).</summary>
    private bool StandardArithmeticInEffect() => _procedure?.Options.Arithmetic == ArithmeticMode.Standard;

    private static bool IsNativeUsage(Usage usage) =>
        UsageFamilies.IsFixedWidthBinary(usage)
        || usage is Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
            or Usage.Float or Usage.Double;   // COMP-1 / COMP-2: this implementation's float-short / float-long (§2023:13.16.3 comment)

    private bool UsesNativeArithmetic(CobolParserCore.DataReferenceContext dref) =>
        _resolved.ItemOf(dref)?.OperandPic is { } pic && IsNativeUsage(pic.Usage);

    /// <summary>The data references an operation's own operands are — every reference under it, except the ones inside a
    /// conditional phrase (ON SIZE ERROR …), which are the statements nested there and are flagged on their own, and the
    /// ones in a function argument or selector that is no arithmetic operand (<see cref="IsArithmeticOperand"/>).</summary>
    private static IEnumerable<CobolParserCore.DataReferenceContext> OperandsOf(IParseTree operation)
    {
        for (int i = 0; i < operation.ChildCount; i++)
        {
            var child = operation.GetChild(i);
            if (child is CobolParserCore.ConditionalPhrasesContext) continue;
            if (child is CobolParserCore.FunctionArgumentContext arg && !IsArithmeticOperand(arg)) continue;
            if (child is CobolParserCore.DataReferenceContext dref) yield return dref;
            foreach (var nested in OperandsOf(child)) yield return nested;
        }
    }

    // The ONE query for "is this an arithmetic operation of its own" (kb/Work PB5744). §2002:8.8.1.3 makes an operation use
    // native arithmetic when a native-usage item "is an operand in an arithmetic expression, an arithmetic statement, the SUM
    // clause, or certain integer and numeric functions"; the operations asked are therefore
    //   - the arithmetic statements and the report SUM clause (their own Visit methods);
    //   - an arithmetic expression outside them (VisitArithmeticExpression): one with an operator, or a sole operand that
    //     is compared (§2002:8.8.1.3.1, the NOTE of its first rule: "an arithmetic expression that contains only one operand and no
    //     operator. For example, IF (A = 1)"; §2002:8.8.4.1.1.3 "the comparison proceeds by the rules of native arithmetic" when
    //     an operand is a native item) or is an argument of a function;
    //   - a numeric or integer function outside them (VisitFunctionCall → FlagNativeArithmeticFunction), asked over the
    //     arguments the function's argument schema makes arithmetic operands (IntrinsicArgumentRules.FlagsAsArithmetic).
    // A sole operand written as a subscript or reference-modification position selects an occurrence or a character and
    // performs no arithmetic, so it is no operation. The outermost operation asks for all of its nested operands.

    /// <summary>An arithmetic expression that is not part of one of the flagged operations (a condition's, a subscript's, a
    /// function argument's …) is an arithmetic operation of its own when it is an <see cref="IsOperation"/>; only the
    /// OUTERMOST is asked, its operands including every nested one.</summary>
    public override object? VisitArithmeticExpression(CobolParserCore.ArithmeticExpressionContext ctx)
    {
        if (_flag.IsOnAt(ctx.Start.Line, FlagOption.FlagNativeArithmeticOperation)
            && IsOperation(ctx) && !IsCoveredArithmetic(ctx))
            FlagNativeArithmetic(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>A numeric or integer intrinsic function (§2002:15.3.1) is an arithmetic operation whose operands are its
    /// arithmetic arguments; asked when it is not inside another flagged operation.</summary>
    private void FlagNativeArithmeticFunction(CobolParserCore.FunctionCallContext call)
    {
        if (_flag.IsOnAt(call.Start.Line, FlagOption.FlagNativeArithmeticOperation)
            && IsArithmeticFunction(call) && !IsCoveredArithmetic(call))
            FlagNativeArithmetic(call, call.Start.Line);
    }

    private static bool IsArithmeticFunction(CobolParserCore.FunctionCallContext call) =>
        IntrinsicOf(call) is { Type: IntrinsicType.Numeric or IntrinsicType.Integer };

    /// <summary>Whether the expression is an arithmetic operation: it carries an operator, or it is a sole operand that a
    /// relation or EVALUATE compares, or it is an arithmetic argument of a function.</summary>
    private static bool IsOperation(CobolParserCore.ArithmeticExpressionContext expression) =>
        HasOperator(expression)
        || expression.Parent switch
        {
            CobolParserCore.FunctionArgumentContext arg => IsArithmeticOperand(arg),
            CobolParserCore.ValueOperandContext { Parent: CobolParserCore.ComparisonOperandContext compared } =>
                IsComparedOperand(compared),
            CobolParserCore.ValueOperandContext { Parent: CobolParserCore.EvaluateSubjectContext
                or CobolParserCore.EvaluateWhenItemContext or CobolParserCore.ValueRangeContext } => true,
            _ => false,
        };

    /// <summary>Whether a comparison operand is compared: the operand of a relation, of an abbreviated relation or of a sign
    /// condition (§2002:8.8.4.1.1.3 and §2002:8.8.4.1.6 compare it with a value). The class condition and the omitted-argument
    /// condition compare nothing and perform no arithmetic (§2002:7.2.12.3 GR2).</summary>
    private static bool IsComparedOperand(CobolParserCore.ComparisonOperandContext operand) =>
        operand.Parent switch
        {
            CobolParserCore.AbbreviatedRelationContext => true,
            // A comparisonExpression with no operator, class name or OMITTED is a bare operand: a condition-name (no native
            // item, so nothing to flag) or the object of an abbreviated combined relation (IF N = 1 OR B), whose subject and
            // operator §2002:8.8.4.2.4 item 1 insert, so it IS compared.
            CobolParserCore.ComparisonExpressionContext expression =>
                expression.OMITTED() is null && expression.refClassConditionName1 is null,
            _ => false,
        };

    /// <summary>Whether a <c>functionArgument</c> (the grammar's one operand rule for function arguments, subscripts and
    /// reference-modification positions) is an operand of arithmetic. An argument of an intrinsic function is one when the
    /// function's argument schema makes its WRITTEN position an arithmetic operand (a user-defined function's, never typed by the catalog, is
    /// assumed one: "has the potential", §2002:7.2.12.3 GR2); a subscript or reference-modification position is one only
    /// when it carries an operator.</summary>
    private static bool IsArithmeticOperand(CobolParserCore.FunctionArgumentContext arg)
    {
        if (arg.fnArgPhraseWord() is not null) return false;   // LEADING, LAST, START …: a word of the function's format, no operand
        (CobolParserCore.FunctionCallContext? call, int position) = ArgumentPosition(arg);
        if (call is null) return HasOperator(arg);
        return IntrinsicOf(call) is not { } sig || IntrinsicArgumentRules.FlagsAsArithmetic(sig, position);
    }

    /// <summary>The function call a <c>functionArgument</c> is the Nth argument of — through its argument list, or through
    /// the subscript list of the reserved-word forms LENGTH / SIGN / SUM and RANDOM — or a null call for a subscript or
    /// reference-modification position of a data reference. N counts the arguments the way the function's schema does
    /// (<see cref="ArgSchema.WrittenAt"/>): a phrase word of the format (<c>fnArgPhraseWord</c>: TRIM's LEADING, FIND-STRING's
    /// LAST and START AFTER, §2023:15.96.2, §2023:15.37.2) is written among the arguments but is no position of the schema,
    /// so it is not counted (kb/Work PB6648). A phrase word that arrives as a plain name (ANYCASE, HEX …) is not skipped here:
    /// each follows every operand of the function it belongs to, or (SUBSTITUTE's ANYCASE) precedes a pair of a uniform tail.</summary>
    internal static (CobolParserCore.FunctionCallContext? Call, int Position) ArgumentPosition(CobolParserCore.FunctionArgumentContext arg)
    {
        switch (arg.Parent)
        {
            case CobolParserCore.FunctionArgListContext { Parent: CobolParserCore.FunctionCallContext call } list:
                return (call, OperandsBefore(list.functionArgument(), arg));
            case CobolParserCore.SubscriptItemContext
                { Parent: CobolParserCore.SubscriptListContext { Parent: CobolParserCore.SubscriptPartContext { Parent: CobolParserCore.FunctionCallContext call } } list } item:
                return (call, Array.IndexOf(list.subscriptItem(), item));
            default:
                return (null, 0);
        }
    }

    private static int OperandsBefore(CobolParserCore.FunctionArgumentContext[] written, CobolParserCore.FunctionArgumentContext arg)
    {
        int position = 0;
        foreach (var each in written)
        {
            if (each == arg) return position;
            if (each.fnArgPhraseWord() is null) position++;
        }
        throw new InvalidOperationException("a function argument is not in the argument list its parent names");
    }

    /// <summary>True when the node sits inside an enclosing arithmetic operation — an arithmetic expression, an arithmetic
    /// function or one of the arithmetic statements the pass asks as a whole — whose operands include it.</summary>
    private static bool IsCoveredArithmetic(ParserRuleContext node)
    {
        for (RuleContext? c = node.Parent; c is not null; c = c.Parent)
            switch (c)
            {
                // An argument OperandsOf skips is asked by no enclosing operation, so nothing above it covers what it holds.
                case CobolParserCore.FunctionArgumentContext arg when !IsArithmeticOperand(arg):
                    return false;
                case CobolParserCore.ArithmeticExpressionContext outer when IsOperation(outer):
                case CobolParserCore.FunctionCallContext call when IsArithmeticFunction(call):
                case CobolParserCore.AddStatementContext:
                case CobolParserCore.SubtractStatementContext:
                case CobolParserCore.MultiplyStatementContext:
                case CobolParserCore.DivideStatementContext:
                case CobolParserCore.ComputeStatementContext:
                    return true;
                case CobolParserCore.ConditionalPhrasesContext:
                case CobolParserCore.StatementContext:
                    return false;
            }
        return false;
    }

    private static bool HasOperator(IParseTree expression)
    {
        for (int i = 0; i < expression.ChildCount; i++)
        {
            var child = expression.GetChild(i);
            if (child is CobolParserCore.AddOpContext or CobolParserCore.MulOpContext
                || child is ITerminalNode { Symbol.Type: CobolParserCore.POWER } || HasOperator(child)) return true;
        }
        return false;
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
