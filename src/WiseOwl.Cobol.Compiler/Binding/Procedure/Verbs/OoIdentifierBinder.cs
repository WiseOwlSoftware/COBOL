// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>THE OO IDENTIFIER FORMATS AS OPERANDS</b> — §2023:8.4.3.1.2 Format 4 (the inline
/// method invocation), Format 5 (the object-view) and Format 6's SELF / [object-class-name-1 OF] SUPER, written where
/// the expression tier writes an identifier: a relation operand (§2023:8.8.4.2.15, "An operand of class object may be
/// compared with another operand of class object"), an argument, a SET sender. §2023:8.4.3.1.3 SR1 makes every such slot
/// "any of the formats for an identifier", so the grammar's `primaryExpression` carries all three and every consumer of
/// a SOLE identifier asks ONE door, <see cref="OoBindOoIdentifier"/>, which binds the format to the expression that
/// reads the temporary item it references.
/// <para>Each format's own position rules are asked HERE, once: §2023:8.4.3.8.3 SR1 (SELF and SUPER only in a method
/// definition), SR3 (SUPER only as the object an invocation or an object property applies to — never an operand of
/// its own), §2023:8.4.3.5.3 SR1 (inside <see cref="OoBindObjectView"/>). The object-reference positions that also admit
/// SUPER (the INVOKE receiver, the inline receiver) bind it through <c>OoBindByReceiver</c>, never through here.</para>
/// </summary>
internal sealed class OoIdentifierBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>⛔ AN OBJECT-REFERENCE OPERAND WRITTEN AS A COMPUTED IDENTIFIER — an inline
    /// method invocation (§2023:8.4.3.1.2 Format 4) or a function-identifier (Format 1, including the keyword-omitted
    /// spelling §2023:8.4.3.2.3 SR2 parses as a data reference) — bound ONCE to the expression that reads the temporary item
    /// it references (§2023:8.4.3.4.4 GR1; §2023:8.4.3.2.1). Null when the operand is a data-name, a class-name or a predefined
    /// object reference, which the position's own arms take. Every object-reference position asks it: the INVOKE
    /// receiver, RAISE's identifier-1 and SET Format 5's sender, so no position can admit a format another
    /// refuses.</summary>
    internal BoundExpr? OoBindComputedObjectReference(Core.ObjectReferenceContext operand) =>
        operand.inlineMethodInvocation() is { } imi ? host.InlineInvocation.OoBindInlineInvocation(imi)
        : OoBindComputedAtom(operand.objectReferenceAtom());

    /// <summary>The object-view and function-identifier half of <see cref="OoBindComputedObjectReference"/>, for the
    /// receiver an inline invocation applies its first <c>::</c> segment to (§2023:8.4.3.1.3 SR1 — identifier-1 is any
    /// identifier). An object-view (§2023:8.4.3.1.2 Format 5) is an atom because §2023:8.4.3.1.4 GR1c applies it before the
    /// invocation operator (e): it is computed like a function-identifier, to the temporary it references.</summary>
    internal BoundExpr? OoBindComputedAtom(Core.ObjectReferenceAtomContext atom) =>
        atom.objectView() is { } ov ? host.ObjectView.OoBindObjectView(ov) : OoBindComputedTerm(atom.objectReferenceTerm());

    /// <summary>A function-identifier term (Format 1, including the keyword-omitted spelling §2023:8.4.3.2.3 SR2 parses as a
    /// data reference), bound to its result; null for a data-name, a class-name or a predefined object reference.</summary>
    internal BoundExpr? OoBindComputedTerm(Core.ObjectReferenceTermContext term) =>
        term.functionCall() is { } fc ? host.Intrinsic.BindIntrinsic(fc)
        : term.dataReference() is { } dref ? host.Intrinsic.KeywordOmittedFunction(dref)
        : null;

    /// <summary>The temporary item a computed object-reference operand references, when that item is an object
    /// reference; otherwise null, with the position's own rule reported against the identifier AS WRITTEN — never
    /// against the compiler's temporary, whose name the program never wrote. An intrinsic function has no item and
    /// never an object result (§15), so it is refused by the same rule. A bound error was already reported by the
    /// identifier's own binder.</summary>
    internal Place? OoObjectReferenceTemporary(BoundExpr bound, Antlr4.Runtime.ParserRuleContext written,
                                               string code, string rule)
    {
        using var atReference = ctx.Edition.At(written);
        if (bound is BoundExprError) return null;
        if (IntrinsicBinder.TemporaryItemOf(bound) is { Item.Pic.Category: PicCategory.ObjectReference } temp)
            return temp;
        ctx.Edition.Error(code, $"'{WrittenSource.Of(written)}': {rule}");
        return null;
    }

    /// <summary>Bind one OO-format identifier operand — an inline invocation, an object-view or SELF / SUPER — to the
    /// expression that reads the temporary it references.</summary>
    internal BoundExpr OoBindOoIdentifier(ParserRuleContext id)
    {
        using var _ = ctx.Edition.At(id);   // every refusal below is about this identifier
        return OoIdentifierValue(id).PlacedAt(id);
    }

    private BoundExpr OoIdentifierValue(ParserRuleContext id) => id switch
    {
        Core.InlineMethodInvocationContext imi => host.InlineInvocation.OoBindInlineInvocation(imi),
        Core.ObjectViewContext ov => host.ObjectView.OoBindObjectView(ov),
        Core.SelfAndSuperContext s => OoBindSelfOperand(s),
        _ => throw new InvalidOperationException(
            $"OoBindOoIdentifier serves ISO §2023:8.4.3.1.2 Formats 4, 5 and 6 only, not {id.GetType().Name}"),
    };

    /// <summary><see cref="OoBindOoIdentifier"/> as an operand — the ONE expression→operand mapping
    /// (<see cref="IntrinsicBinder.OperandOf"/>) turns the temporary into a field operand, so a relation's class
    /// dispatch reads the item's class object (§2023:8.8.4.2.15).</summary>
    internal BoundOperand OoIdentifierOperand(ParserRuleContext id) => IntrinsicBinder.OperandOf(OoBindOoIdentifier(id), functionValue: false);

    /// <summary>SELF or SUPER written as an operand. SELF binds to the temporary <see cref="BoundSelfReference"/> fills
    /// (§2023:8.4.3.8.4 GR1: "SELF and SUPER both reference the object that was used to invoke the method"); SUPER is
    /// refused by §2023:8.4.3.8.3 SR3, which admits it only where it selects a method search (the INVOKE receiver, the
    /// inline receiver, the object of an object property).</summary>
    private BoundExpr OoBindSelfOperand(Core.SelfAndSuperContext s)
    {
        if (host.PredefinedObject.UnreservedPredefinedObjectRefusal(s) is { } unreserved) return unreserved;
        string written = WrittenSource.Of(s);
        using var at = ctx.Edition.At(s);   // every refusal below is about the SELF / SUPER word
        if (s.SUPER() is not null)
            return BoundFailure.Report<BoundExprError>(ctx.Edition, DiagnosticCatalog.SuperPosition,
                $"'{written}' is written as an operand: SUPER may be specified only as the object in an object-property "
                + "identifier or as the object used to invoke a method (ISO §2023:8.4.3.8.3 SR3)", "SUPER as an operand");
        if (!host.InMethod || host.OoCurrentClass is not { } cur)
        {
            _ = host.PredefinedObject.RefusePredefinedObjectOutsideMethod(written);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "SELF outside a method");
        }
        if (ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForSelf(cur, host.OoInFactory)) is not { } temp)
            return BoundFailure.Unbuilt<BoundExprError>(ctx.Edition, "SELF's temporary");
        ctx.Data.Procedure.PendingPreOps.Add(new BoundSelfReference(temp));
        return new BoundNumRef(temp);
    }
}
