// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE BINDING OF AN IDENTIFIER IN A SENDING POSITION — the grammar's <c>sendingIdentifier</c>, and
/// <c>sendingOperand</c>, which writes a literal beside it. ISO §2023:8.4.3.1.3 SR1 makes such an identifier "any of the formats
/// for an identifier", so the format it is written in is resolved here, once, and never by a statement: a function-identifier
/// with or without the word FUNCTION (§2023:8.4.3.2.3 SR2 makes the two spellings one reference), an inline method invocation,
/// an object-view, SELF, an address-identifier, and every form of data reference.
/// <para>What a position ADMITS is not asked here. A statement's syntax rule names a class, a category or an integer, so
/// it is asked of the bound operand (<see cref="OperandClassScreen"/>, or the statement's own screen) and refused there with the
/// statement's own message and citation. The operand is one the screens already read: an address-identifier, like a user-defined
/// function's or a method's result, "creates a unique data item" (§2023:8.4.3.11.4 GR1), so it is that item's field operand, of
/// class pointer, and a rule that refuses a pointer data item refuses it.</para>
/// <para>A position whose rules give a BARE WORD another meaning first (CALL's program-prototype-name, SET LOCALE's locale-name,
/// INSPECT's receiving identifier-1) asks <see cref="Temporary(Core.SendingIdentifierContext, string)"/>, which answers only an
/// identifier that references a temporary item, and reads the data reference itself.</para></summary>
internal sealed class SendingIdentifierBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The operand of <c>identifier-n | literal-n</c>. <paramref name="site"/> names the operand's statement in a refusal of
    /// the identifier's own format rules.</summary>
    internal BoundOperand Bind(Core.SendingOperandContext? operand, string site) =>
        operand?.literal() is { } literal ? host.Literal.LiteralOperand(literal) : Bind(operand?.sendingIdentifier(), site);

    /// <summary>The operand of <c>identifier-n</c>.</summary>
    internal BoundOperand Bind(Core.SendingIdentifierContext? identifier, string site) =>
        identifier is null ? BoundFailure.Refused<BoundOperandError>(ctx.Edition, site) : BindFormat(FormatOf(identifier), site);

    /// <summary>The operand of <c>identifier-n</c> from the node of the format it is written in, for the rule that lists the formats itself
    /// (<c>displayStatement</c>).</summary>
    internal BoundOperand BindFormat(ParserRuleContext format, string site) =>
        format is Core.DataReferenceContext dref ? host.Operand.FieldOperand(dref) : OfFormat(format, site);

    /// <summary>The operand of an identifier that references a TEMPORARY item — a function-identifier in either spelling, an inline method
    /// invocation, an object-view, SELF, an address-identifier, a counter register — or null when it is a reference to a declared item.</summary>
    internal BoundOperand? Temporary(Core.SendingIdentifierContext identifier, string site) =>
        identifier.dataReference() is { } dref ? TemporaryNamed(dref) : OfFormat(FormatOf(identifier), site);

    /// <summary><see cref="Temporary(Core.SendingIdentifierContext, string)"/> for a position the grammar writes as an expression: the
    /// expression's sole primary, or null when it consists of anything but an identifier that references a temporary item.</summary>
    internal BoundOperand? Temporary(Core.ArithmeticExpressionContext? expression) =>
        expression is null ? null : SoleOperand.FormOf(expression) switch
        {
            SoleOperandForm.DataReference d => TemporaryNamed(d.Reference),
            SoleOperandForm.Function f => OfFormat(f.Call, ""),
            SoleOperandForm.OoIdentifier o => OfFormat(o.Identifier, ""),
            SoleOperandForm.PredefinedObject p => OfFormat(p.Identifier, ""),
            SoleOperandForm.NumericLiteral or SoleOperandForm.Compound => null,
        };

    /// <summary>The two data references that name a temporary item: a function-identifier written without the word FUNCTION
    /// (§2023:8.4.3.2.3 SR2), and a counter register, "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1).
    /// Null for every other.</summary>
    private BoundOperand? TemporaryNamed(Core.DataReferenceContext dref) =>
        dref.Register() != SpecialRegister.None ? host.Operand.FieldOperand(dref)
        : host.Intrinsic.KeywordOmittedFunction(dref) is { } function ? IntrinsicBinder.OperandOf(function, functionValue: true) : null;

    /// <summary>Whether <see cref="Temporary(Core.ArithmeticExpressionContext)"/> has an operand for the data reference <paramref name="dref"/>,
    /// asked before anything is bound and with no diagnostic: an argument or an operand it is true of is no item an arm about declared
    /// items may resolve.</summary>
    internal bool NamesTemporary(Core.DataReferenceContext dref) =>
        dref.Register() != SpecialRegister.None || host.Intrinsic.KeywordOmittedFunctionName(dref) is not null;

    /// <summary><see cref="Bind(Core.SendingOperandContext, string)"/>, with the name of the function the operand is a
    /// function-identifier of (null for every other operand) for a statement whose rule is written about "a function-identifier".</summary>
    internal BoundOperand Bind(Core.SendingOperandContext operand, string site, out IToken? functionName)
    {
        functionName = null;
        if (operand.sendingIdentifier() is not { } identifier || Temporary(identifier, site) is not { } temporary) return Bind(operand, site);
        functionName = identifier.functionCall()?.functionName()?.Start ?? identifier.dataReference()?.cobolWord()?.Start;
        return temporary;
    }

    /// <summary>The program, function or method name an identifier that references a temporary item holds: the item itself when it has
    /// one (a user-defined function's or a method's result, §2023:8.4.3.2.4 GR1, §2023:8.4.3.4.4 GR1), an intrinsic function's
    /// alphanumeric or national value as the §2023:15.4 returned-value item (<see cref="SendingValueTemp"/>), or the literal such a
    /// function folded to. Both null for a value that is no name; the position's category rule is asked of the item by the caller.</summary>
    internal (string? Literal, Place? Place) NameOf(BoundOperand temporary, string tag) => temporary switch
    {
        BoundStringLiteral { Category: PicCategory.Alphanumeric or PicCategory.National } folded => (folded.Value, null),
        BoundFieldOperand { Place: var place } => (null, place),
        _ when OperandClass.OperandCategory(temporary) is PicCategory.Alphanumeric or PicCategory.National =>
            (null, host.SendingValue.Materialize(temporary, tag)),
        _ => (null, null),
    };

    private static ParserRuleContext FormatOf(Core.SendingIdentifierContext identifier) => (ParserRuleContext)identifier.GetChild(0);

    private BoundOperand OfFormat(ParserRuleContext format, string site)
    {
        using var _ = ctx.Edition.At(format);   // every refusal of this identifier stands at it
        return FormatOperand(format, site).PlacedAt(format);
    }

    private BoundOperand FormatOperand(ParserRuleContext format, string site) => format switch
    {
        Core.FunctionCallContext function => host.Intrinsic.IntrinsicOperand(function),
        Core.InlineMethodInvocationContext or Core.ObjectViewContext or Core.SelfAndSuperContext => host.OoIdentifier.OoIdentifierOperand(format),
        Core.AddressIdentifierContext address => host.AddressId.AddressItemOperand(address, site),
        // A syntax error inside the identifier leaves no format, and was reported by the parser.
        _ => BoundFailure.Refused<BoundOperandError>(ctx.Edition, site),
    };
}
