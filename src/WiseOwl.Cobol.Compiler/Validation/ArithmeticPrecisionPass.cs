// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using static WiseOwl.Cobol.Compiler.Binding.NativeArithmeticOperations;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The operands a standard arithmetic mode rounds (COBOL3150). An intermediate data item keeps 34 digits under ARITHMETIC IS STANDARD-DECIMAL
/// (§2023:8.8.1.5.2 GR1) and 32 under ARITHMETIC IS STANDARD (§2002:8.8.1.3.1.1), which is rounded to 31 when it is compared or stored without ROUNDED (§2002:8.8.1.3.1.3); the standard's items and fixed-point literals have 31 digits at most, so
/// only a compatibility mode (<c>RelaxedRules.MoreThan31Digits</c>) lets one have more. The pass names the first such operand or resultant of each
/// operation, and no walk is made where no item can have more.
/// </summary>
internal sealed class ArithmeticPrecisionPass : CursorFollowingVisitor
{
    private readonly EditionContext _edition;
    private readonly ResolvedOperands _resolved;

    /// <summary>The arithmetic of the source element being walked (its OPTIONS paragraph's, or its container's).</summary>
    private ArithmeticMode _mode = ArithmeticMode.Native;

    private ArithmeticPrecisionPass(EditionContext edition, ResolvedOperands resolved) : base(edition) => (_edition, _resolved) = (edition, resolved);

    /// <summary>Warn of each operation of <paramref name="group"/> that names a wider item or literal than its arithmetic keeps.</summary>
    public static void Run(GroupBindContext group, EditionContext edition)
    {
        if (edition.Edition.MaxAcceptedDigits <= edition.Edition.MaxDigits) return;
        new ArithmeticPrecisionPass(edition, ResolvedOperands.Union(group.AllBindersAndInterfaces().Select(static binder => binder.State.ResolvedOperands)))
            .VisitPositioned(group.Tree);
    }

    public override object? VisitProgramUnit(CobolParserCore.ProgramUnitContext ctx) => VisitElement(ctx, ctx.identificationDivision());

    public override object? VisitNestedProgram(CobolParserCore.NestedProgramContext ctx) => VisitElement(ctx, ctx.identificationDivision());

    public override object? VisitMethodDefinition(CobolParserCore.MethodDefinitionContext ctx) => VisitElement(ctx, ctx);

    private object? VisitElement(ParserRuleContext ctx, ParserRuleContext recordedAt)
    {
        var enclosing = _mode;
        if (_resolved.ElementOf(recordedAt) is { } element) _mode = element.Options.Arithmetic;
        try { return base.VisitChildren(ctx); }
        finally { _mode = enclosing; }
    }

    public override object? VisitChildren(IRuleNode node)
    {
        if (ArithmeticModes.IsDecimalEngine(_mode) && node is ParserRuleContext operation && IsOwnOperation(operation, _resolved)
            // A native operand makes the operation native under ARITHMETIC IS STANDARD (§2002:8.8.1.3).
            && !(_mode == ArithmeticMode.Standard && UsesNativeArithmetic(operation, _resolved)))
            // STANDARD's 32nd digit does not outlast the operation (§2002:8.8.1.3.1.3 rules 1 and 3), so there the standard's own 31 are what is safe.
            Check(operation, Math.Min(ArithmeticModes.IntermediateSignificantDigits(_mode)!.Value,
                _mode == ArithmeticMode.Standard ? _edition.Edition.MaxDigits : int.MaxValue));
        return base.VisitChildren(node);
    }

    private void Check(ParserRuleContext operation, int kept)
    {
        foreach (var item in ItemsOf(operation))
            if (item.OperandPic is { Category: PicCategory.Numeric or PicCategory.NumericEdited, IsFloat: false, IsFloatEdited: false } pic && pic.Digits > kept)
            {
                Report(item.DisplayName, pic.Digits);
                return;
            }
        foreach (string literal in LiteralsOf(operation))
            if (NumericLiteral.TryParse(literal, out var parts) && !parts.IsFloating && parts.Digits.TrimStart('0').Length is var digits && digits > kept)
            {
                Report(literal, digits);
                return;
            }
    }

    /// <summary>The items the operation names, resultants included, and the ones an ADD or SUBTRACT CORRESPONDING pairs (§2002:14.6.5).</summary>
    private IEnumerable<DataItem> ItemsOf(ParserRuleContext operation) =>
        OperandsOf(operation, _resolved).Select(_resolved.OperandItemOf).OfType<DataItem>()
            .Concat(_resolved.PairsOf(operation).SelectMany(static pair => pair.Sending is BoundFieldOperand { Place.Item: var sending }
                ? new[] { sending, pair.Receiving.Item } : [pair.Receiving.Item]));

    private static IEnumerable<string> LiteralsOf(IParseTree node) =>
        node is CobolParserCore.NumericLiteralContext literal ? [literal.GetText()]
        : node is CobolParserCore.ConditionalPhrasesContext ? []
        : Enumerable.Range(0, node.ChildCount).SelectMany(i => LiteralsOf(node.GetChild(i)));

    private void Report(string operand, int digits) =>
        _edition.Warning(_mode == ArithmeticMode.StandardDecimal
            ? DiagnosticArms.ArithmeticKeepsFewerDigits.OperandHasMoreDigitsThanStandardDecimal.With(operand, digits)
            : DiagnosticArms.ArithmeticKeepsFewerDigits.OperandHasMoreDigitsThanStandard.With(operand, digits));
}
