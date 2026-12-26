// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>⛔ THE SENDING OPERAND OF A <c>SET … TO</c> (ISO §2023:14.9.39.2), AS WHAT IT IS — an identifier — and not as
/// "a bare data reference or nothing".
/// <para>Every sending brace of §2023:14.9.39.2's To-formats names an <i>identifier</i> (identifier-2, -4, -6, -8, -13),
/// and §2023:8.4.3.1.3 SR1 makes that "any of the formats for an identifier". Three of those formats are not a data-name
/// reference: a function-identifier (§2023:8.4.3.1.2 Format 1),
/// an inline method invocation (§2023:8.4.3.1.2 Format 4) and the keyword-omitted function (§2023:8.4.3.2.3 SR2, which the
/// grammar parses as a subscripted data reference). §2023:8.4.3.2.1
/// ("a function-identifier references the unique data item that results from the evaluation of a function") and
/// §2023:8.4.3.4.4 GR1 ("an inline method invocation references a temporary data item with the same class, category, and
/// content as the temp-identifier") make each of them a reference to a DATA ITEM, so the sender's class and category
/// are properties of that item and every format's sending rule asks them of it.</para>
/// <para>ONE KIND OF SENDER ARRIVES, three shapes: <see cref="Ref"/> (a data reference, still to be resolved by the
/// format that takes it), <see cref="Identifier"/> (a function-identifier or inline invocation, BOUND ONCE here — its
/// activation registers a statement pre-op, so binding it a second time would run a user function twice), or neither
/// (a literal or an arithmetic expression, which each format's own syntax rule refuses).</para></summary>
internal sealed record SetSender(string Text, Core.DataReferenceContext? Ref, BoundExpr? Bound, ParserRuleContext? Syntax,
    ParserRuleContext? Predefined = null)
{
    /// <summary>The sender is an identifier of some format — a data reference, a function-identifier, an inline
    /// method invocation, an object-view or SELF / SUPER — rather than a literal or an arithmetic expression.</summary>
    public bool IsIdentifierOperand => Ref is not null || Bound is not null || Predefined is not null;

    /// <summary>Where the sender is written: a rule about it stands there (<see cref="WrittenPositions"/>).</summary>
    public ParserRuleContext? Written { get; init; } = Syntax ?? Ref;

    /// <summary>The sender is SELF (§2023:8.4.3.8). §2023:14.9.39.3 names it in its own rules (SR10 d), SR12 c), SR14 b) — the
    /// SELF sender against each receiving description), so it is carried by name and never bound to a temporary.</summary>
    public bool IsSelf => Predefined is Core.SelfAndSuperContext p && p.SELF() is not null;

    /// <summary>The sender is [object-class-name-1 OF] SUPER, which §2023:14.9.39.3 SR9 refuses by name.</summary>
    public bool IsSuper => Predefined is not null && !IsSelf;

    /// <summary>The bound operand of a function-identifier / invocation sender (null for a <see cref="Ref"/> or a
    /// non-identifier sender). <see cref="IntrinsicBinder.OperandOf"/> is the ONE expression→operand mapping: a user
    /// function's or invocation's result temporary is a <see cref="BoundFieldOperand"/> over its own data item.</summary>
    public BoundOperand? Operand => Bound is { } b ? IntrinsicBinder.OperandOf(b, functionValue: false) : null;

    /// <summary>The temporary data item a user function or inline invocation RETURNS — the item whose class and
    /// category §2023:8.4.3.2.1 / §2023:8.4.3.4.4 GR1 give the identifier. Null for an intrinsic function (a computed value
    /// with no item of its own) and for every non-identifier sender.</summary>
    public Place? TemporaryItem => Bound is { } b ? IntrinsicBinder.TemporaryItemOf(b) : null;

    /// <summary>The §2023:8.5.2.1 CLASS of a function-identifier / invocation sender (null when not statically decidable,
    /// and for a <see cref="Ref"/>, whose class the resolved item answers). An INDEX function (§2023:15.2 GR6) is class
    /// index here — the storage model folds it into category numeric, which is why the class, never the category,
    /// answers (<see cref="OperandClass.ClassOf"/>).</summary>
    public Table2Class? IdentifierClass => Operand is { } o ? OperandClass.ClassOf(o) : null;

    /// <summary>A sender that is not an identifier at all: a literal or an arithmetic expression.</summary>
    public static SetSender OfExpression(Core.ArithmeticExpressionContext expression) =>
        new(WrittenSource.Of(expression), null, null, null) { Written = expression };

    /// <summary>A bare data reference sender, still to be resolved by the format that takes it.</summary>
    public static SetSender OfReference(Core.DataReferenceContext dref) => new(WrittenSource.Of(dref), dref, null, null);
}

/// <summary>⛔ THE ONE CLASSIFIER OF A SET SENDER ("fix both through one sender
/// classifier"). It reads the PARSE shape of the sending <c>arithmeticExpression</c> once, and binds a sole
/// function-identifier / inline invocation / keyword-omitted function once, so the format that takes the sender
/// asks its own syntax rule of a <see cref="SetSender"/> and never re-reads the tree.
/// <para>The reading is the relation operand's (<c>RelationConditionBinder.ComparisonOperandOf</c>): a SOLE identifier is
/// short-circuited BEFORE the expression spine, because the spine's §2023:8.8.1.1 numeric-class screen would otherwise
/// refuse every non-numeric identifier at a position that is not arithmetic at all. A PARENTHESIZED function is
/// deliberately not a sole identifier — "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1) — and keeps
/// the arithmetic screen.</para></summary>
internal sealed class SetSenders(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Classify the sending operand of <c>SET … TO <paramref name="amount"/></c>. A refused identifier (one
    /// whose own binder reported) comes back with <see cref="SetSender.Bound"/> an error expression, which the caller
    /// stops on through <see cref="IsRefused"/>.</summary>
    public SetSender Classify(Core.ArithmeticExpressionContext amount)
    {
        // As written: GetText() prints a bare ZERO as its rewritten ZERO_ARITH token "0".
        string text = WrittenSource.Of(amount);
        return SoleOperand.FormOf(amount) switch
        {
            SoleOperandForm.Function f => Identified(f.Call, host.Intrinsic.BindIntrinsic(f.Call)),
            SoleOperandForm.PredefinedObject p => OfPredefinedObject(p.Identifier),
            // An inline invocation or an object-view (Formats 4 and 5) references a temporary item, bound once here.
            SoleOperandForm.OoIdentifier o => Identified(o.Identifier, host.OoIdentifier.OoBindOoIdentifier(o.Identifier)),
            SoleOperandForm.DataReference d => OfDataReference(d.Reference),
            SoleOperandForm.NumericLiteral or SoleOperandForm.Compound => SetSender.OfExpression(amount),
        };

        // SELF / SUPER (Format 6) are carried by NAME: the SET rules speak of them as such. They parse
        // here, through setToSender's arithmeticExpression arm, since the expression tier carries them.
        SetSender OfPredefinedObject(Core.SelfAndSuperContext predefined)
        {
            // Where §2023:8.9 leaves the word free it is an undeclared name, not the predefined object reference;
            // it is reported once here, so no SET format meets a sender of a facility the edition does not have.
            if (host.PredefinedObject.UnreservedPredefinedObjectRefusal(predefined) is { } refused)
                return Identified(predefined, refused);
            return new SetSender(text, null, null, predefined, predefined);
        }

        SetSender OfDataReference(Core.DataReferenceContext dref)
        {
            // A counter register references a temporary integer item (§2023:8.4.3.14.4 GR1): a number no data reference resolves.
            if (dref.Register() != SpecialRegister.None) return SetSender.OfExpression(amount);
            // `object-class-name-1 OF SUPER` parses as a data reference and is the predefined object reference (§2023:8.4.3.8.2).
            if (ctx.Refs.ObjectProperties.QualifiedSuperClass(dref) is not null)
                return new SetSender(text, null, null, dref, dref);
            // §2023:8.4.3.2.3 SR2 — a REPOSITORY function name written without the word FUNCTION parses as a subscripted
            // data reference; the binder's ONE detector tells the two apart (a declared data item wins).
            return host.Intrinsic.KeywordOmittedFunction(dref) is { } kof
                ? Identified(dref, kof)
                : SetSender.OfReference(dref);
        }

        // The identifier's own text is spelled as written ("FUNCTION MAX (IA IB)"), never run together.
        SetSender Identified(ParserRuleContext syntax, BoundExpr bound) =>
            new(text, null, bound, syntax);
    }

    /// <summary>True when the identifier's own binder already reported — the statement stops there, with no second
    /// diagnostic about a sender nobody could read (the R30 posture).</summary>
    public static bool IsRefused(SetSender sender) => sender.Bound is BoundExprError;
}
