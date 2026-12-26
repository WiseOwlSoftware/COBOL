// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>
/// The statement site of a unit (<see cref="IStatementSite"/>): what the procedure resolver asks of the statement it resolves for. The
/// procedure resolver is constructed with it (<see cref="StatementBindContext.Ctx"/>), so it is a procedure resolver from its first
/// resolution; the DATA-division resolvers are constructed with no site. Two of the answers are its own, the §2023:15.4 temporary of a
/// position the resolver cannot read and the pin of an occurs-depending extent; the object, intrinsic and EC binders give the others.
///
/// <para>D18 — a FUNCTION-IDENTIFIER in a SUBSCRIPT or REFERENCE-MODIFIER position.</para>
///
/// <para><b>The problem.</b> <c>MOVE W-E(FUNCTION INTEGER(3)) TO W-R</c> and
/// <c>MOVE W-A(FUNCTION INTEGER(3):2) TO W-R</c> are LEGAL SOURCE that compiled clean and threw
/// <c>NotImplementedCobolFeatureException</c> at run time — the PB7/DA7 wrong-stage family. The chain, every
/// link mechanically checked: <b>§2023:8.4.3.1.2</b> Format 1 makes a function-identifier an identifier →
/// <b>§2023:15.4</b> "the evaluation of a function produces a returned value in a temporary elementary data item" →
/// <b>§2023:15.2</b> items 5–6 put integer and numeric functions "of the class and category numeric" →
/// <b>§2023:8.8.1.1</b> "an arithmetic expression may be an identifier referencing a numeric data item" →
/// <b>§2023:8.4.2.3.2</b> + <b>§2023:8.4.2.3.4 GR1b</b> admit <c>arithmetic-expression-1</c> as a subscript, and
/// <b>§2023:8.4.3.3.3 SR4</b> as a leftmost-position/length.</para>
///
/// <para>⚠ <b>§2023:8.4.3.2.3 SR11/SR12 do NOT bar it.</b> They bar functions where an <i>integer</i> or
/// <i>unsigned integer</i> is REQUIRED, and a subscript is neither: GR1b sets EC-BOUND-SUBSCRIPT when the
/// expression does not evaluate to an integer, a RUN-TIME condition that would be pointless if the position
/// required one syntactically (SR14 confirms it from the other side, having to impose that restriction
/// <i>specially</i> for a BY REFERENCE bit item).</para>
///
/// <para><b>The decision.</b> Materialize what §2023:15.4 already describes, rather than teaching the resolver's direct
/// position walk to read function calls, which would make it a THIRD expression compiler beside
/// <c>ArithmeticExpressionBinder</c> and <c>IntrinsicRenderer</c>. The position's PARSE NODE — its
/// <c>arithmeticExpression</c>, where the grammar parsed it — binds through the ONE
/// <c>ArithmeticExpressionBinder.BindExpr</c> (documented as the entry "for COMPUTE, the arithmetic verbs, subscripts,
/// reference-modifier offsets"), so a USER-defined function, a nested function, and a keyword-omitted reference
/// all fall out of the same route. The value lands in a compiler temp via <c>CompilerTemps.Create</c> —
/// "THE ONE synthesized-compiler-temp constructor" — whose store registers as a statement-scoped pending PRE-op on
/// the shared <c>ProcedureBindState.PendingPreOps</c>, drained at the <c>BindStatement</c> chokepoint by the mark-on-entry /
/// drain-own-suffix protocol that already served the UDF and object-property clients.</para>
///
/// <para>⛔ <b>One parse, one tree (D10's second half).</b> The route does not recover the
/// segment's verbatim TEXT and re-parse it through a second, isolated grammar entry, which would parse one position
/// twice and name its temporary for the fragment's line 1. The node is bound where it was parsed, and the resolver reads the temporary back as a typed <c>PositionItemRead</c>
/// (DESIGN-binder-bound-tree.md §3.9): the route is the general arm of the typed position carrier, not a
/// transitional one.</para>
/// </summary>
internal sealed class StatementSite(DataBinder data, StatementBindContext host) : IStatementSite
{
    /// <summary>Read at each question: the context is built over the resolver this site is handed to.</summary>
    private BinderContext Ctx => host.Ctx;

    /// <summary>D18: <see cref="BindPositionTemporary"/>.</summary>
    SegmentValue IStatementSite.MaterializeSegment(Core.ArithmeticExpressionContext expression, SegmentPosition position,
        int line) => BindPositionTemporary(expression, position, line);

    /// <summary>§2023:14.6.4 steps 6 → 7: <see cref="FreezeOdoExtentBeforeRefMod"/>.</summary>
    Place IStatementSite.FreezeOdoExtent(Place inner, int preOpMark, int line) =>
        FreezeOdoExtentBeforeRefMod(inner, preOpMark, line);

    /// <summary>The literal reference-modification range screen's question, read through
    /// <c>Ctx.EcState.Turn</c> AT CALL TIME, so an exception-checking PERFORM's GR14 overlay is the state it sees.</summary>
    bool IStatementSite.RefModCheckingAt(int line) => Ctx.EcState.Turn.Enabled("EC-BOUND-REF-MOD", null, line);

    /// <summary>The object of an object property that a word cannot spell — SELF, SUPER, a view, a function (§2023:8.4.3.1.2
    /// Format 7): bound by the OO binder, which owns the method context and the view's temporaries.</summary>
    PropertyReceiver? IStatementSite.BindPropertyObject(Core.PropertyObjectContext propertyObject,
        Core.CobolWordContext? superQualifier, bool probe) => host.PropertyObject.OoBindPropertyObject(propertyObject, superQualifier, probe);

    bool IStatementSite.TryBindPropertyFunction(WrittenReference written, bool probe, out PropertyReceiver? receiver) =>
        host.PropertyObject.OoTryBindPropertyFunction(written, probe, out receiver);

    /// <summary>The view of a qualified data item written as one chain (<c>A OF G AS C</c>, §2023:8.4.3.1.4 GR1a before c)),
    /// bound by the OO binder like every object view.</summary>
    Place? IStatementSite.ApplyObjectView(Place subject, Core.ObjectViewContext view, WrittenReference written, int subjectProperties) =>
        host.ObjectView.OoApplyObjectView(subject, view, written, subjectProperties);

    /// <summary>The signature probe of the binder that owns each activation.</summary>
    DataItem? IStatementSite.ProbeActivationResult(Antlr4.Runtime.ParserRuleContext activation) => activation switch
    {
        Core.FunctionCallContext call => host.Intrinsic.SignatureOf(call)?.Returning,
        Core.DataReferenceContext { } reference when reference.cobolWord() is { } word => host.Intrinsic.SignatureOf(word.Start)?.Returning,
        Core.InlineMethodInvocationContext invocation => host.InvokedMethods.InvocationResultOf(invocation),
        _ => null,
    };

    IntrinsicSig? IStatementSite.ProbeIntrinsic(Antlr4.Runtime.ParserRuleContext reference) => host.Intrinsic.IntrinsicReferencedBy(reference);

    /// <summary>The description of the temporary that holds a materialized segment's ORDINAL POSITION — an
    /// integer, because the integrality rule has already been asked by the time anything is stored in it.
    /// <para>⛔ <b>WHY THE TEST RUNS BEFORE THE STORE, NOT AT THE POSITION READ</b>. GR1b says a
    /// subscript whose expression "does not result in an integer" SETS EC-BOUND-SUBSCRIPT, and §2023:8.4.3.3.4 GR5)c)
    /// says the same for a ref-mod position. This temp is not the §2023:15.4 function-value item (21 integer + 9
    /// fraction digits, TRUNCATION) with the test left to the position read, because a value whose fraction lay past the
    /// 9th digit would be an integer by the time it was asked: <c>T(IX + 0.0000000001)</c> and <c>T(F)</c> with
    /// <c>F COMP-2 2.0000000001</c> would select occurrence 2 with checking on. No fixed fraction width is exact for an
    /// arbitrary native intermediate, an SDIDI or a binary64, so <see cref="BoundPositionValue"/> asks the question
    /// of the value on its own carrier (docs/CONFORMANCE.md DOC-A.1-124) and stores only the answer.</para>
    /// <para>38 digits, signed: the intake (<c>CobolPosition&lt;use&gt;.Value</c>,
    /// <c>ValueDec</c> and <c>ValueReal</c>, one per carrier of the expression's value) stores the position's EXACT integer, saturating by sign at this item's own
    /// capacity (10^38 − 1) — an out-of-range position must stay out of range, never wrap back into 1..n, so a
    /// saturated value is stored as the capacity and never truncated modulo it. The item does not hold a
    /// <c>long</c>-saturated position (the subscript read would name 9223372036854775807 in EC-BOUND-SUBSCRIPT's
    /// detail for <c>EL(A + 5)</c> with <c>A PIC 9(21)</c> holding 10^20): the narrowing to <c>long</c> happens only
    /// at the subscript read (<c>CobolPosition&lt;PositionUse.Subscript&gt;.Read</c>, which carries the exact value to the diagnostic). The item takes
    /// the <c>Int128</c> wide tier (<c>PicInfo.IsWide</c>, &gt;18 digits), which the position
    /// read accepts (a carrier <c>PositionBinder.HasDirectRead</c> admits). The temp is synthetic and never enters
    /// <c>DataForests.ConformanceForest</c>, so the edition digit-capacity gates do not apply to it.</para></summary>
    private static readonly PicInfo SegmentTempPic =
        new(PicCategory.Numeric, Usage.Display, Length: 38, Digits: 38, Scale: 0, Signed: true);

    /// <summary>Materialize one position the resolver's direct walk cannot read — a function-bearing subscript or
    /// ref-mod bound, a division, an exponentiation, a decimal literal (the D18 route; the
    /// statement site's <see cref="IStatementSite.MaterializeSegment"/>), given the position's own <c>arithmeticExpression</c> parse
    /// node (the node is bound where the grammar parsed it). Returns the §2023:15.4 temporary the value
    /// lands in, or none to leave the caller's loud posture untouched (marked <see cref="SegmentValue.Unbuilt"/> when an
    /// operand of the position is a deferred shape). A position that is not an
    /// arithmetic expression never arrives: the resolver refuses it by name (COBOL2363).
    ///
    /// <para><b>Ordering is why this binds HERE and not at the drain.</b> A nested segment
    /// (<c>W-E(FUNCTION INTEGER(W-F(FUNCTION INTEGER(2))))</c>) resolves its inner reference while THIS bind
    /// descends, so the inner temp's store registers on <c>PendingPreOps</c> BEFORE this one — exactly the
    /// property UdfBinder relies on ("a nested call registers while its consumer's arguments bind, so it precedes
    /// the consumer in the sequence"). Deferring the bind to the drain would append them in the wrong order.</para>
    ///
    /// <para><b>The store is a <see cref="BoundPositionValue"/></b>: the expression renders through the ONE
    /// numeric renderer and the ONE arithmetic store path, but the integrality question is asked of the value on
    /// its own carrier BEFORE the store, which a <c>BoundCompute</c> into a fixed-scale temp could not do. The temp is the saturated integer position, so a size error at the store is unreachable.</para></summary>
    private SegmentValue BindPositionTemporary(Core.ArithmeticExpressionContext expr,
        SegmentPosition position, int line)
    {
        // ⛔ THE POSITION DECIDES THE CONTEXT. ISO §2023:13.18.38.3 SR7 lists five contexts in
        // which an index-name may be referenced — "as a subscript; in the VARYING phrase of a PERFORM statement;
        // in the VARYING phrase of a SEARCH statement; in the SET statement; as an operand in a relation
        // condition" — and a REFERENCE-MODIFICATION position is not among them. A SUBSCRIPT is an
        // r7 window; a ref-mod bound is not, so `W(IX:2)` is refused. §2023:8.4.3.3.3
        // SR4 makes both ref-mod bounds plain arithmetic expressions, so they bind under Arithmetic, where the
        // r7 screen fires.
        int properties = data.Procedure.PropertyOps.Mark();
        var value = position == SegmentPosition.Subscript
            ? host.Expr.BindIndexNameWindowExpr(expr)   // a SUBSCRIPT: r7 yes, SR10 no (R29)
            : host.Expr.BindExpr(expr);             // a ref-mod bound is NOT (§2023:8.4.3.3.3 SR4)
        if (value is BoundExprError err)
        {
            // Refused: the expression binder reported it. Unbuilt: an operand of the segment is a deferred shape, so
            // the REFERENCE is deferred too, not refused — the answer tells the resolver so.
            return new SegmentValue(null, Unbuilt: err.IsUnbuilt);
        }

        // The MODEL is a description carrier only: Temps.Create clones its Pic (and, for a group, its
        // subtree) and mints the temp's own names, so the model's own names are never emitted or registered.
        var model = new DataItem { Level = 1, CobolName = "__SUBEXPR-MODEL", ClrName = "__subexprModel",
                                  Pic = SegmentTempPic };
        var temp = data.Temps.Create(model, "__SUBEXPR-", "__subexpr", $"L{line}");
        if (Ctx.Refs.Places.ResolveItem(temp) is not { } place) return default;

        data.Procedure.PendingPreOps.AddRange(host.PropertyAccess.OoDrainPropertyGets(properties));   // a property the position names has its value before the store
        data.Procedure.PendingPreOps.Add(new BoundPositionValue(value, place, RefMod: position == SegmentPosition.RefMod));
        return new SegmentValue(temp, Unbuilt: false);
    }

    /// <summary>⛔ THE OCCURS DEPENDING ON OBJECTS AN OPERAND'S IDENTIFICATION READS, PINNED AT ITS IDENTIFICATION (ISO
    /// §2023:14.6.4 step 6, §2023:13.18.38.4 GR7 and GR8). Every DEPENDING ON place
    /// <paramref name="place"/>'s identification reads (the extent of an occurs-depending group at any depth of
    /// decoration: a reference modifier with or without a length, an image view; the bound test of a table step in its
    /// access path) is copied into a compiler temp of its own description by a pre-op INSERTED at
    /// <paramref name="preOpMark"/>, and the place returned reads the temps (<see cref="OdoDependence.Rebind"/>, the one
    /// walk over every place kind). A DEPENDING ON place the walk meets twice is copied once. The copy is a plain MOVE, so the value it pins is exactly the one the operand site would
    /// have read at <paramref name="preOpMark"/>.
    /// <para>Two callers: the statement site's <see cref="IStatementSite.FreezeOdoExtent"/>, when a reference modifier's position
    /// registered pre-ops (a function activation that may change the object runs after the length, steps 6 then 7), and
    /// <see cref="FreezeOdoExtentForStatement"/>.</para></summary>
    private Place FreezeOdoExtentBeforeRefMod(Place place, int preOpMark, int line)
    {
        var pinned = new Dictionary<Place, Place>();
        int at = preOpMark;
        return OdoDependence.Rebind(place, depending =>
        {
            if (pinned.TryGetValue(depending, out var known)) return known;
            var temp = data.Temps.Create(depending.Item, "__REFODO-", "__refodo", $"L{line}");
            if (Ctx.Refs.Places.ResolveItem(temp) is not { } frozen) return depending;
            data.Procedure.PendingPreOps.InsertAt(at++, new BoundMove(new BoundFieldOperand(depending), [frozen]));
            return pinned[depending] = frozen;
        });
    }

    /// <summary>The same pin for a STATEMENT whose item identification fixes the operand for the whole statement (a format
    /// 3 INSPECT's identifier-1, §2023:14.9.22.4 GR19 with §2023:14.6.4 step 6): the copies are pre-ops
    /// placed NOW, after the pre-ops identifier-1's own subscripts registered and before those of every later
    /// operand.</summary>
    internal Place FreezeOdoExtentForStatement(Place place, int line) =>
        FreezeOdoExtentBeforeRefMod(place, data.Procedure.PendingPreOps.Mark(), line);
}
