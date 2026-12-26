// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>A data reference written as a sending operand: which of its forms the word names (<see cref="ClassifyBareReference"/>: a data item, an
/// index-name, a special register, a literal's name, a function), the operand it binds to, and the screens of an operand's class.</summary>
internal sealed class OperandBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The C# <c>long</c> index cell when <paramref name="reference"/> is an INDEXED BY index-name reference
    /// — bare or QUALIFIED (§2023:8.4.2.2.2 Format 3; §2023:8.4.2.2.3 SR6 — <c>SET IX OF T TO 1</c>) — else
    /// <see langword="null"/>. Index-names are a separate name class (<see cref="ForestSlice.IndexNames"/>), not the
    /// data-item tree; the ONE resolution <see cref="NameResolution.ResolveIndexName"/> counts the candidates, so
    /// a duplicated spelling written without the qualifiers that settle it is §2023:8.4.2.2.3 SR1's error — reported
    /// there, and still answered with an (inert) cell so the caller keeps the index-name shape instead of
    /// re-resolving the word as a data-name.</summary>
    public string? IndexFieldOf(WrittenReference reference) => IndexRefOf(reference)?.Cell;

    /// <summary>The resolved index-name reference behind <see cref="IndexFieldOf"/> (cell and declaring table), or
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
    /// <see langword="null"/> when it is no index-name (<see cref="IndexFieldOf"/>).</summary>
    public SetIndexTarget? IndexTargetOf(Core.DataReferenceContext dref) =>
        IndexRefOf(dref) is { } ix ? ctx.Refs.Linked(new SetIndexTarget(ix.Cell, ix.Decl?.Table.Occurs), dref.Start) : null;

    /// <summary>A Format-1 / Format-2 SET receiving operand or a PERFORM VARYING induction variable: an INDEXED BY
    /// index-name (<see cref="IndexTargetOf"/>, its <c>long</c> field) or a resolvable data item (an index data item or an
    /// integer item — the emitter dispatches on its usage).
    /// <para>It applies NO class screen, and that is deliberate: SET's receiver and PERFORM VARYING's induction
    /// variable take different class rules. Each caller asks the ONE operand-class screen for its OWN position —
    /// <c>SetIndexBinder.BindIndexAssignment</c> for §2023:14.9.39.3 SR1, the varying phrase for §2023:14.9.28.3 SR2 /
    /// SR5 a). The FORMAT question is not carried here either — for SET, <see cref="SetFormatSelection"/> has already
    /// established that every receiver belongs to Format 1's or Format 2's brace.</para></summary>
    internal BoundSetTarget? SetTargetOf(Core.DataReferenceContext dref) =>
        host.Operand.IndexTargetOf(dref) is { } ix ? ix
        : host.Receiving.ResolveReceivingAtStore(dref) is { } p ? new SetPlaceTarget(p)   // a SET receiver IS a receiving operand, identified as it is set (GR2)
        : null;

    public BoundOperand FieldOperand(WrittenReference reference)
    {
        // ⛔ A DIAGNOSTIC ABOUT A REFERENCE STANDS AT THE REFERENCE, FOR EVERY ARM BELOW (the
        // post-resolution half): ReferenceResolver.ResolveImpl positions what the resolution reports,
        // and this scope positions what the mapping reports after it (the LINAGE-COUNTER refusal, a keyword-omitted
        // function's COBOL1543), so an operand on a continuation line is never reported at the statement's first token.
        using var _ = ctx.Edition.At(reference.Node);
        return (ClassifyBareReference(reference) switch
        {
            BareDataReference.KeywordOmittedFunction k => IntrinsicBinder.OperandOf(k.Function, functionValue: true),
            BareDataReference.LinageCounter { File: { } lcf } => new BoundComputedOperand(new BoundLinageCounterRef(lcf)) { CounterRegisterValue = true },
            BareDataReference.LinageCounter l => BoundFailure.Refused<BoundOperandError>(ctx.Edition, l.Refusal),
            // A register read inside the computed wrapper; a BoundExprError there stays loud (§1.4).
            BareDataReference.ReportRegister rr => new BoundComputedOperand(rr.Value) { CounterRegisterValue = AlgebraicRanges.IsCounterRegister(rr.Value) },
            BareDataReference.IndexName ix => new BoundComputedOperand(new BoundIndexRef(ix.Field)),
            BareDataReference.LiteralAlias a => host.Literal.AliasOperand(a.Alias),
            BareDataReference.Resolved { Resolution: var r } => r.Place is { } p ? new BoundFieldOperand(p) : r.OperandError(ctx.Edition),
        }).PlacedAt(reference.Node);
    }

    /// <summary>The operand of a SENDING reference to a counter register (LINE-COUNTER, PAGE-COUNTER, LINAGE-COUNTER), or null when
    /// <paramref name="dref"/> references none. Each is a "temporary unsigned integer data item" (§2023:8.4.3.15.4 GR1,
    /// §2023:8.4.3.14.4 GR1) that no program storage holds and no data description entry describes, so what a sending position reads is
    /// the register's value: an argument position that takes the operand's storage when there is some (CALL, INVOKE) asks this first.
    /// The place <see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/> builds for PAGE-COUNTER is a receiver's; its carrier is the runtime's own and no
    /// description of the register a conformance rule may read.</summary>
    internal BoundOperand? SendingRegisterOperand(Core.DataReferenceContext dref) =>
        dref.Register() is SpecialRegister.None ? null : FieldOperand(dref);

    /// <summary>⛔ THE ONE CLASSIFIER OF A BARE DATA REFERENCE: the special forms a <c>dataReference</c> may
    /// denote, asked in this one precedence, else the resolved place. <see cref="FieldOperand"/> and <see cref="ArithmeticExpressionBinder.RefExpr"/>
    /// project its answer; neither asks a form itself. Each probe that matches binds or reports exactly as it did when the
    /// two paths asked it, so the order IS the rule: a keyword-omitted function (§2023:8.4.3.2.3 SR2) before the LINAGE-COUNTER
    /// register (§2023:8.4.3.14), the report writer's LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15) and VARYING counter
    /// (§2023:13.18.64.3 SR2) ahead of name resolution, then an index-name (§2023:13.18.38), then a constant-name or
    /// symbolic-character that stands for a literal, and only then the reference resolver.</summary>
    internal BareDataReference ClassifyBareReference(WrittenReference reference) =>
        host.Intrinsic.KeywordOmittedFunction(reference) is { } kof ? new BareDataReference.KeywordOmittedFunction(kof)
        : reference.Whole is { } linage && linage.LINAGE_COUNTER() is not null ? new BareDataReference.LinageCounter(ctx.Refs.Counters.LinageFileOf(linage), reference.Text)
        : reference.Whole is { } whole && host.Rw.CounterExpr(whole) is { } rcx ? new BareDataReference.ReportRegister(rcx)
        : host.Rw.VaryingExpr(reference) is { } rvx ? new BareDataReference.ReportRegister(rvx)
        : IndexFieldOf(reference) is { } ix ? new BareDataReference.IndexName(ix)
        : host.Literal.LiteralAliasOf(reference) is { } alias ? new BareDataReference.LiteralAlias(alias)
        : new BareDataReference.Resolved(ctx.Refs.Resolve(reference));

    /// <summary>Whether <paramref name="reference"/> names one of the forms <see cref="ClassifyBareReference"/> asks for after a function and before a data item: a
    /// report's VARYING counter, an index-name, a constant-name or a symbolic-character. Such a declared word is no intrinsic function's name unless the REPOSITORY
    /// paragraph makes it one (ISO §2023:8.3.2.1 SR5: "Intrinsic-function-names may be used as user-defined words").</summary>
    internal bool NamesAnotherForm(WrittenReference reference) =>
        host.Rw.VaryingExpr(reference) is not null || IndexFieldOf(reference) is not null || host.Literal.LiteralAliasOf(reference) is not null;

    /// <summary>The §2023:13.18.38.3 SR7 screen for an operand slot OUTSIDE the five contexts that may reference an
    /// index-name (a subscript · PERFORM VARYING · SEARCH VARYING · SET · a relation-condition operand) — kb/Work
    /// R16. <see cref="FieldOperand"/> deliberately still BINDS the index-name (the r7-legal consumers share it),
    /// so each ILLEGAL slot screens the result: before this, DISPLAY/STRING/MOVE-to-string aborted at RUN TIME
    /// ("computed expression in a string context") and MOVE-to-numeric silently computed — against the same
    /// judgment COBOL0809 already applies to class-index DATA ITEMS in MOVE. Returns true when the operand
    /// was an index-name (the caller substitutes its own error operand or continues; the diagnostic is
    /// emitted here, once).
    /// <para>⛔ NO <c>--permissive</c> LANE HERE, AND THE REASON IS WRITTEN DOWN RATHER THAN INFERRED (kb/Work
    /// r7's four enforcement sites take ONE of two postures, chosen by what the SLOT IS: an ARITHMETIC
    /// position (<see cref="ArithmeticOperandScreen.IndexNameExpr"/>, and <see cref="ReferenceResolver"/>'s ref-mod bound per §2023:8.4.3.3.3
    /// SR4) carries the GnuCOBOL occurrence-number coercion under <c>--permissive</c>; an IDENTIFIER slot — this
    /// screen's callers (DISPLAY, MOVE, STRING, the STOP RUN / GOBACK status operand) and
    /// <c>InspectBinder</c>'s — rejects in BOTH lanes, because the slot needs an IDENTIFIER and an occurrence
    /// number is not one, so there is no coercion to offer. <c>dialect_two_axes</c> constrains the leniencies
    /// this compiler implements; it does not require inventing one.</para></summary>
    public bool ScreenIndexNameOperand(BoundOperand op, string sourceText, string where)
    {
        using var _ = ctx.Edition.On(op);
        if (op is not BoundComputedOperand { Expr: BoundIndexRef }) return false;
        ctx.Edition.Error(DiagnosticCatalog.IndexNameContext,
            $"{where} references the index-name '{sourceText}', which is not an identifier "
            + $"({EditionInfo.Designated(ctx.Edition.Edition.NotAnIdentifier())}); {ctx.Edition.Edition.AdmitsIndexNameOnly()} as a subscript, in PERFORM/SEARCH "
            + "VARYING, in SET, or in a relation condition. SET a data item to the index first "
            + $"(SET data-item TO {sourceText}) and reference the data item");
        return true;
    }

    /// <summary>The reusable operand-CLASS screen: a statement operand slot whose syntax rule
    /// closes a class list ("shall not reference a data item of class …", or a closed reference list like
    /// §2023:13.18.60.3 SR10's for an index DATA item) rejects here, over the ONE classifier
    /// (<see cref="OperandClass.ClassOf"/> — so "class pointer" spans data-, function- and
    /// program-pointer, class object the object references, class index the index data items, and the
    /// grammar-carried NULL word (class pointer via its CandidateClasses singleton — NULL is NOT a §2023:8.3.3.6.2
    /// figurative constant) rejects through the same gate). A figurative whose class the context would choose
    /// (ZERO, SPACE …) has no singleton class and passes untouched. Returns true when rejected.</summary>
    public bool ScreenOperandClass(BoundOperand op, IReadOnlyList<Table2Class> excluded, string sourceText,
        string where, string cite)
    {
        using var _ = ctx.Edition.On(op);
        if (OperandClass.ClassOf(op) is not { } cls || !excluded.Contains(cls)) return false;
        ctx.Edition.Error(DiagnosticCatalog.OperandClassExcluded,
            $"{where} operand '{sourceText}' is {(cls is Table2Class.Index ? ctx.Edition.Edition.Choose("an index data item", "of class index") : $"of class {OperandClass.ClassNameOf(op, cls)}")}, which the "
            + $"statement's rules exclude — {cite}");
        return true;
    }

    // ── The RECEIVING chokepoint (hoisted from the ReportWriter partial at 10f; HOME here since 10q —
    //    the shared receiving spine the arithmetic/MOVE/SET pipelines consume). ──

    /// <summary>Resolve a data reference that the statement does NOT store into — a sending operand, a key or
    /// record NAME, a CALL/INVOKE target, a pointer or object reference that is only read — to its
    /// <see cref="Place"/>: the demanding reference resolver (<see cref="ReferenceResolver.Resolve"/>) and
    /// nothing else, because every screen <see cref="ReceivingOperandBinder.ResolveReceiving"/> adds is a RECEIVING-operand rule
    /// (§2023:13.18.15.3 SR2, §2023:8.4.3.15.3 SR3, §2023:8.4.3.6.3 SR1, §2023:13.10.4 GR1) and would be a false rejection here.
    /// <para>⛔ WHY A VERB BINDER NEVER CALLS <c>ctx.Refs.Resolve</c> ITSELF. The resolver answers
    /// only "where does this live", so a binder that reached it directly for a RECEIVING operand opted out of every
    /// receiving-operand prohibition in silence: <c>INSPECT CA REPLACING …</c> and <c>READ … INTO CA</c> rewrote a
    /// CONSTANT RECORD that the identical MOVE refuses (§2023:13.18.15.3 SR2: "Neither the data item described by the
    /// subject of the entry nor any data item subordinate to the subject of the entry shall be specified as a
    /// receiving data item" — a rule over the OPERAND ROLE, never over a statement). Two named entries make the
    /// role a decision written at every site — this one or <see cref="ReceivingOperandBinder.ResolveReceiving"/> — and
    /// no binder under <c>Verbs/</c> bypasses both.</para></summary>
    /// <para>⛔ IT RETURNS THE RESOLVER'S CLOSED ANSWER, so a caller chooses its refusal node FROM
    /// it — <see cref="RefResolution.Refusal"/> and its operand/expression/condition twins — instead of guessing
    /// whether a null was reported or unbuilt, or reporting an "unresolvable" error of its own on top.</para>
    /// <para>⛔ A REPORT'S PAGE-COUNTER RESOLVES HERE AS IT DOES ON THE RECEIVING SIDE (the sending twin
    /// of the receiving side). §2023:8.4.3.15.3 SR1 admits it "in any context where an integer data item may appear", and the ordinary
    /// resolver builds no place for a special register, so a position that needs the SENDING operand's Place was
    /// deferred as "a special register in a position that does not yet read it". The place is the one
    /// <see cref="ReceivingOperandBinder.ResolveReceiving"/> builds, through the ONE counter-to-report resolution (a null there has already
    /// reported the qualification rule, so it is a refusal, never a deferral).</para>
    public RefResolution ResolveSending(Core.DataReferenceContext dref) =>
        dref.PAGE_COUNTER() is null ? ctx.Refs.Resolve(dref)
        : host.Rw.CounterPlace(dref) is { } counter ? RefResolution.Resolved(counter, WrittenSource.Of(dref))
        : RefResolution.Refused(WrittenSource.Of(dref));
}
