// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>A data reference written as a sending operand: which of its forms the word names (<see cref="ClassifyBareReference"/>: a data item, an
/// index-name, a special register, a literal's name, a function), the operand it binds to, and the screens of an operand's class.</summary>
internal sealed class OperandBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Whether <paramref name="reference"/> is an INDEXED BY index-name reference,
    /// bare or qualified (§2023:8.4.2.2.2 Format 3; §2023:8.4.2.2.3 SR6, <c>SET IX OF T TO 1</c>). Index-names are a separate name class (<see cref="NameTables.IndexNames"/>), not the
    /// data-item tree; the one resolution <see cref="NameResolution.ResolveIndexName"/> counts the candidates, so
    /// a duplicated spelling written without the qualifiers that settle it is §2023:8.4.2.2.3 SR1's error: reported
    /// there, and still an index-name reference, so the caller keeps the index-name shape instead of
    /// re-resolving the word as a data-name.</summary>
    public bool IsIndexName(WrittenReference reference) => IndexRefOf(reference) is not null;

    /// <summary>The index-name reference <paramref name="reference"/> is, with the declaration it identifies, or
    /// <see langword="null"/> when <paramref name="reference"/> is no index-name reference.</summary>
    private IndexRef? IndexRefOf(WrittenReference reference)
    {
        if (WrittenQualifiedName.Of(reference) is not { } written) return null;
        // Only qualification: an index-name is never subscripted or reference-modified (§2023:8.4.2.2.2 Format 3
        // has neither), so such a reference is not an index-name reference.
        foreach (var part in reference.Parts)
            if (part.Node is not Core.CobolWordContext) return null;
        var ix = ctx.Refs.Names.ResolveIndexName(written, reference.Whole ?? (object)reference.Head!.Start);
        return ix.Outcome is IndexRefOutcome.NotAnIndexName ? null : ix;
    }

    /// <summary>The receiver an INDEXED BY index-name written as <paramref name="dref"/> is (SET, PERFORM VARYING, SEARCH VARYING), linked to
    /// the index-name's occurrence so the cross-reference finds the store (<see cref="ReferenceResolver.Linked(Bound.SetIndexTarget, Antlr4.Runtime.IToken)"/>);
    /// <see langword="null"/> when it is no index-name (<see cref="IsIndexName"/>).</summary>
    public SetIndexTarget? IndexTargetOf(Core.DataReferenceContext dref) =>
        IndexRefOf(dref) is { } ix ? ctx.Refs.Linked(new SetIndexTarget(ix.Decl), dref.Start) : null;

    /// <summary>A Format-1 / Format-2 SET receiving operand or a PERFORM VARYING induction variable: an INDEXED BY
    /// index-name (<see cref="IndexTargetOf"/>) or a resolvable data item (an index data item or an
    /// integer item, the emitter dispatches on its usage).
    /// <para>It applies no class screen, and that is deliberate: SET's receiver and PERFORM VARYING's induction
    /// variable take different class rules. Each caller asks the one operand-class screen for its own position:
    /// <c>SetIndexBinder.BindIndexAssignment</c> for §2023:14.9.39.3 SR1, the varying phrase for §2023:14.9.28.3 SR2 /
    /// SR5 a). The FORMAT question is not carried here either, for SET, <see cref="SetFormatSelection"/> has already
    /// established that every receiver belongs to Format 1's or Format 2's brace.</para></summary>
    internal BoundSetTarget? SetTargetOf(Core.DataReferenceContext dref) =>
        host.Operand.IndexTargetOf(dref) is { } ix ? ix
        : host.Receiving.ResolveReceivingAtStore(dref) is { } p ? new SetPlaceTarget(p)   // a SET receiver is a receiving operand, identified as it is set (GR2)
        : null;

    public BoundOperand FieldOperand(WrittenReference reference)
    {
        // A diagnostic about a reference stands at the reference, for every arm below:
        // ReferenceResolver.ResolveImpl positions what the resolution reports,
        // and this scope positions what the mapping reports after it (the LINAGE-COUNTER refusal, a keyword-omitted
        // function's COBOL1543), so an operand on a continuation line is never reported at the statement's first token.
        using var _ = ctx.Edition.At(reference.Node);
        return (ClassifyBareReference(reference) switch
        {
            BareDataReference.KeywordOmittedFunction k => IntrinsicBinder.OperandOf(k.Function, functionValue: true),
            BareDataReference.LinageCounter { File: { } lcf } => new BoundComputedOperand(new BoundLinageCounterRef(lcf)) { CounterRegisterValue = true },
            BareDataReference.LinageCounter l => BoundFailure.Refused<BoundOperandError>(ctx.Edition, l.Refusal),
            // A register read inside the computed wrapper; a BoundExprError there stays an error.
            BareDataReference.ReportRegister rr => new BoundComputedOperand(rr.Value) { CounterRegisterValue = AlgebraicRanges.IsCounterRegister(rr.Value) },
            BareDataReference.IndexName ix => new BoundComputedOperand(new BoundIndexRef(ix.Index)),
            BareDataReference.LiteralAlias a => host.Literal.AliasOperand(a.Alias),
            BareDataReference.Resolved { Resolution: var r } => r.Place is { } p ? new BoundFieldOperand(p) : r.OperandError(ctx.Edition),
        }).PlacedAt(reference.Node);
    }

    /// <summary>The operand of a sending reference to a counter register (LINE-COUNTER, PAGE-COUNTER, LINAGE-COUNTER), or null when
    /// <paramref name="dref"/> references none. Each is a "temporary unsigned integer data item" (§2023:8.4.3.15.4 GR1,
    /// §2023:8.4.3.14.4 GR1) that no program storage holds and no data description entry describes, so what a sending position reads is
    /// the register's value: an argument position that takes the operand's storage when there is some (CALL, INVOKE) asks this first.
    /// The place <see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/> builds for PAGE-COUNTER is a receiver's; its carrier is the runtime's own and no
    /// description of the register a conformance rule may read.</summary>
    internal BoundOperand? SendingRegisterOperand(Core.DataReferenceContext dref) =>
        dref.Register() is SpecialRegister.None ? null : FieldOperand(dref);

    /// <summary>The one classifier of a bare DATA reference: the special forms a <c>dataReference</c> may
    /// denote, asked in this one precedence, else the resolved place. <see cref="FieldOperand"/> and <see cref="ArithmeticExpressionBinder.RefExpr"/>
    /// project its answer; neither asks a form itself. A probe that matches binds or reports, so the order is the rule: a keyword-omitted function (§2023:8.4.3.2.3 SR2) before the LINAGE-COUNTER
    /// register (§2023:8.4.3.14; under a reference modifier the reference resolver's place, like every modified identifier), the report writer's LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15) and VARYING counter
    /// (§2023:13.18.64.3 SR2) ahead of name resolution, then an index-name (§2023:13.18.38), then a constant-name or
    /// symbolic-character that stands for a literal, and only then the reference resolver.</summary>
    internal BareDataReference ClassifyBareReference(WrittenReference reference) =>
        host.Intrinsic.KeywordOmittedFunction(reference) is { } kof ? new BareDataReference.KeywordOmittedFunction(kof)
        : reference.Whole is { } linage && linage.LINAGE_COUNTER() is not null && !reference.IsReferenceModified ? new BareDataReference.LinageCounter(ctx.Refs.Counters.LinageFileOf(linage), reference.Text)
        : reference.Whole is { } whole && host.Rw.CounterExpr(whole) is { } rcx ? new BareDataReference.ReportRegister(rcx)
        : host.Rw.VaryingExpr(reference) is { } rvx ? new BareDataReference.ReportRegister(rvx)
        : IndexRefOf(reference) is { } ix ? new BareDataReference.IndexName(ix.Decl)
        : host.Literal.LiteralAliasOf(reference) is { } alias ? new BareDataReference.LiteralAlias(alias)
        : new BareDataReference.Resolved(ctx.Refs.Resolve(reference));

    /// <summary>Whether <paramref name="reference"/> names one of the forms <see cref="ClassifyBareReference"/> asks for after a function and before a data item: a
    /// report's VARYING counter, an index-name, a constant-name or a symbolic-character. Such a declared word is no intrinsic function's name unless the REPOSITORY
    /// paragraph makes it one (ISO §2023:8.3.2.1 SR5: "Intrinsic-function-names may be used as user-defined words").</summary>
    internal bool NamesAnotherForm(WrittenReference reference) =>
        host.Rw.VaryingExpr(reference) is not null || IsIndexName(reference) || host.Literal.LiteralAliasOf(reference) is not null;

    /// <summary>The §2023:13.18.38.3 SR7 screen for an operand slot outside the five contexts that may reference an
    /// index-name (a subscript, PERFORM VARYING, SEARCH VARYING, SET, a relation-condition operand).
    /// <see cref="FieldOperand"/> deliberately binds the index-name (the legal consumers share it),
    /// so each illegal slot screens the result, matching the judgment COBOL0809 applies to class-index data items in
    /// MOVE. Returns true when the operand was an index-name (the caller substitutes its own error operand or
    /// continues; the diagnostic is emitted here, once).
    /// <para>There is no <c>--permissive</c> leniency here. An arithmetic position
    /// (<see cref="ArithmeticOperandScreen.IndexNameExpr"/>, and <see cref="ReferenceResolver"/>'s ref-mod bound per
    /// §2023:8.4.3.3.3 SR4) carries the GnuCOBOL occurrence-number coercion under <c>--permissive</c>; an identifier
    /// slot, such as this screen's callers (DISPLAY, MOVE, STRING, the STOP RUN / GOBACK status operand) and
    /// <c>InspectBinder</c>'s, rejects with or without it, because the slot needs an identifier and an occurrence
    /// number is not one, so there is no coercion to offer.</para></summary>
    public bool ScreenIndexNameOperand(BoundOperand op, string sourceText, string where)
    {
        using var _ = ctx.Edition.On(op);
        if (op is not BoundComputedOperand { Expr: BoundIndexRef }) return false;
        ctx.Edition.Error(DiagnosticArms.IndexNameContext.ReferencesIndexNameNotIdentifierSubscript, where, sourceText,
            ctx.Edition.Edition.AdmitsIndexNameOnly());
        return true;
    }

    /// <summary>An index-name written as the operand of DISPLAY or MOVE, once <see cref="ScreenIndexNameOperand"/>'s rule has been asked: refused, or in a
    /// compatibility mode (<see cref="RelaxedRules.IndexNameAsOperand"/>) the occurrence number the index holds, in a signed binary item of its own. Null
    /// when the operand is no index-name.</summary>
    internal BoundOperand? IndexNameOperand(BoundOperand op, string sourceText, string where)
    {
        if (op is not BoundComputedOperand { Expr: BoundIndexRef }) return null;
        using var _ = ctx.Edition.On(op);
        if (ctx.Edition.Relaxed(RelaxedRules.IndexNameAsOperand, DiagnosticArms.IndexNameContext.ReferencesIndexNameNotIdentifierSubscript.With(
                where, sourceText, ctx.Edition.Edition.AdmitsIndexNameOnly()))
            && host.Move.InItem(op, ctx.Data.Temps.ForIndexOccurrence(sourceText)) is { } item)
            return new BoundFieldOperand(item);
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"{where}: the index-name '{sourceText}' (ISO §2023:13.18.38.3 r7)");
    }

    /// <summary>The reusable operand-CLASS screen: a statement operand slot whose syntax rule
    /// closes a class list ("shall not reference a data item of class …", or a closed reference list like
    /// §2023:13.18.60.3 SR10's for an index DATA item) rejects here, over the one classifier
    /// (<see cref="OperandClass.ClassOf"/>, so "class pointer" spans data-, function- and
    /// program-pointer, class object the object references, class index the index data items, and the
    /// grammar-carried NULL word (class pointer via its CandidateClasses singleton, NULL is not a §2023:8.3.3.6.2
    /// figurative constant) rejects through the same gate). A figurative whose class the context would choose
    /// (ZERO, SPACE …) has no singleton class and passes untouched. Returns true when rejected.</summary>
    public bool ScreenOperandClass(BoundOperand op, IReadOnlyList<Table2Class> excluded, string sourceText,
        string where, string cite)
    {
        using var _ = ctx.Edition.On(op);
        if (OperandClass.ClassOf(op) is not { } cls || !excluded.Contains(cls)) return false;
        if (cls is Table2Class.Index)
            ctx.Edition.Error(DiagnosticArms.OperandClassExcluded.OperandClassIndexStatementRulesExclude, where, sourceText, cite);
        else
            ctx.Edition.Error(DiagnosticArms.OperandClassExcluded.OperandClassStatementRulesExclude, where, sourceText,
                OperandClass.ClassNameOf(op, cls), cite);
        return true;
    }

    // ── Resolving a sending reference (the receiving counterpart is ReceivingOperandBinder.ResolveReceiving). ──

    /// <summary>Resolve a data reference that the statement does not store into (a sending operand, a key or
    /// record NAME, a CALL/INVOKE target, a pointer or object reference that is only read) to its
    /// <see cref="Place"/>: the demanding reference resolver (<see cref="ReferenceResolver.Resolve"/>) and
    /// nothing else, because every screen <see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/> adds is a RECEIVING-operand rule
    /// (§2023:13.18.15.3 SR2, §2023:8.4.3.15.3 SR3, §2023:8.4.3.6.3 SR1, §2023:13.10.4 GR1) and would be a false rejection here.
    /// <para>Why a verb binder never calls <c>ctx.Refs.Resolve</c> itself. The resolver answers
    /// only "where does this live", so a binder that reached it directly for a receiving operand opted out of every
    /// receiving-operand prohibition in silence: <c>INSPECT CA REPLACING …</c> or <c>READ … INTO CA</c> could rewrite a
    /// CONSTANT RECORD that the identical MOVE refuses (§2023:13.18.15.3 SR2: "Neither the data item described by the
    /// subject of the entry nor any data item subordinate to the subject of the entry shall be specified as a
    /// receiving data item", a rule over the operand role, never over a statement). Two named entries make the
    /// role a decision written at every site, this one or <see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/>, and
    /// no binder under <c>Verbs/</c> bypasses both.</para>
    /// <para>It returns the resolver's closed answer, so a caller chooses its refusal node from
    /// it, <see cref="RefResolution.Refusal"/> and its operand/expression/condition twins, instead of guessing
    /// whether a null was reported or unbuilt, or reporting an "unresolvable" error of its own on top.</para>
    /// <para>A report's PAGE-COUNTER resolves here as it does on the receiving side. §2023:8.4.3.15.3 SR1 admits it
    /// "in any context where an integer data item may appear", and the ordinary resolver builds no place for a
    /// special register, so a position that needs the sending operand's Place gets it here. The place is the one
    /// <see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/> builds, through the one counter-to-report resolution (a null there has already
    /// reported the qualification rule, so it is a refusal, never a deferral).</para></summary>
    public RefResolution ResolveSending(Core.DataReferenceContext dref) =>
        dref.PAGE_COUNTER() is null ? ctx.Refs.Resolve(dref)
        : host.Rw.CounterPlace(dref) is { } counter ? RefResolution.Resolved(counter, WrittenSource.Of(dref))
        : RefResolution.Refused(WrittenSource.Of(dref));
}
