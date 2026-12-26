// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The INSPECT verb binder (P7 Step 10c — the FIRST real binder collaborator over
/// <see cref="BinderContext"/>, extracted from the <c>StatementBinder.Inspect</c> partial; the census's
/// cleanest file proves the Step-9-style pattern: ctx + transitional host edges for the shared operand
/// spine). The edition-invariant SR error-halves live in <see cref="InspectRules"/> (pure checks — the
/// SR6/SR9 figurative-expansion operand REWRITE is bind logic and stays here); the 0845 BACKWARD gate moved
/// VERBATIM (the pass-folding is Exec Step E's scope). The <c>BoundInspect*</c> records/enums stayed in
/// <c>Binding/Bound/BoundInspect.cs</c> — the Tally/Replace enum ordinals are runtime ABI.</summary>
internal sealed class InspectBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly InspectRules _rules = new(ctx.Edition, ctx.Data.Procedure);

    /// <summary>Bind INSPECT (ISO §2023:14.9.22): resolve identifier-1 (SR1 — an alphanumeric or national group or an elementary
    /// usage display or national item), flatten the TALLYING/REPLACING operands across all counters in SOURCE order (the GR8a
    /// shared-cycle order), and bind CONVERTING to its from/to maps (GR20). BACKWARD is 2023-only
    /// (VERSION_CHANGE_REFERENCE row 77 / E.3.3 item 34); TRAILING and tallying FIRST are not in any ISO format —
    /// both fail loud rather than silently aliasing to ALL.</summary>
    public BoundStatement Bind(Core.InspectStatementContext ins)
    {
        using var atIdentifier1 = ctx.Edition.At(ins.sendingIdentifier());
        // ── identifier-1 may be a FUNCTION-IDENTIFIER, but only where the statement does not MODIFY it.
        // §2023:8.4.3.1.2 Format 1 makes a function-identifier an IDENTIFIER, so this position admits one; §2023:8.4.3.2.3
        // SR1 bars it from a RECEIVING operand. INSPECT splits BY FORMAT, and the split is derived, not assumed:
        // §2023:14.9.22.4 GR1 concedes only that "for purposes of determining its length, identifier-1 is treated as a
        // sending data item" (a scoped concession that would be pointless if it were generally sending); GR7 has
        // each match "tallied (format 1) or replaced by literal-3 (format 2)"; and GR20 makes format 4 execute AS
        // a format 2 over the same identifier-1. So Format 1 (TALLYING alone) SENDS and Formats 2/3/4 RECEIVE.
        // ⚠ The screen keys on the PHRASES PRESENT rather than on a format number, because that is what the
        // grammar gives us and it is the same predicate the emitter already computes as `mutated` — one fact,
        // not two representations of it.
        bool modifies = ins.inspectReplacingPhrase() is not null || ins.inspectConvertingPhrase() is not null;
        // Both function-identifier SPELLINGS funnel here — the keyword form (`FUNCTION F(…)`) and the
        // §2023:8.4.3.2.3 SR2 keyword-OMITTED form (kb/Work R15): SR2 makes them ONE reference, so they share one
        // SR1 screen and one bind. The omitted form does not fall through name resolution into the loud stage
        // ("INSPECT of unresolvable item"), which would compile clean and die at run time.
        // KeywordOmittedFunction itself yields to a declared data
        // item, so a genuine subscripted reference still resolves as data below.
        BoundStatement BindFunctionTarget(BoundOperand fnOperand, string spelling, bool inlineInvocation = false)
        {
            if (modifies)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.FunctionIdentifierReceiving,
                    $"INSPECT identifier-1 is the {(inlineInvocation ? "inline method invocation" : "function-identifier")} '{spelling}', but this INSPECT "
                    + (ins.inspectConvertingPhrase() is not null
                        ? "CONVERTS it (" + ctx.Edition.Edition.Cite("§1985:VI.6.18.4 GR18",
                              "ISO §2023:14.9.22.2 Format 4, which §2023:14.9.22.4 GR20 executes as a Format 2 over the same identifier-1",
                              y2002: "ISO §2002:14.8.21.1 Format 4, which §2002:14.8.21.3 GR19 executes as a Format 2 over the same identifier-1",
                              y2014: "ISO §2014:14.9.21.1 Format 4, which §2014:14.9.21.3 GR20 executes as a Format 2 over the same identifier-1") + ")"
                        : "REPLACES characters in it (" + ctx.Edition.Edition.CiteRule("§1985:VI.6.18.4 GR6",
                              "§2023:14.9.22.2 Format 2/3, §2023:14.9.22.4 GR7",
                              y2002: "§2002:14.8.21.1 Format 2/3, §2002:14.8.21.3 GR6",
                              y2014: "§2014:14.9.21.1 Format 2/3, §2014:14.9.21.3 GR7") + ")")
                    + (inlineInvocation
                        ? $" — a receiving operand, which {ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.4.2 SR1", "§2023:8.4.3.4.3 SR1", y2014: "§2014:8.4.2.4.2 SR1")} bars an inline method invocation from. An "
                          + "inline method invocation IS legal as INSPECT identifier-1 in Format 1 (TALLYING only)"
                        : $" — a receiving operand, which {ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR3a", "§2023:8.4.3.2.3 SR1", y2002: "§2002:8.4.2.2.2 SR1", y2014: "§2014:8.4.2.2.2 SR1")} bars a function-identifier from. A "
                          + "function-identifier IS legal as INSPECT identifier-1 in Format 1 (TALLYING only)"));
            }
            if (fnOperand is BoundFieldOperand { Place: var item } && RefuseIdentifier1(item, spelling) is { } refused) return refused;
            // Format 1: identifier-1 is only READ. It binds as an ordinary sending operand and flows to the
            // emitter's AsString read; nothing stores back, so no Place is needed. ⛔ SR1's usage constraint is NOT
            // satisfied by construction: a function is described by its §2023:15.2 type, and a numeric,
            // integer, index or boolean one (FUNCTION LENGTH folded to a literal included) is not usage display or
            // national, so identifier-1 asks the same ONE function reader identifier-3 ... identifier-n do (SR2).
            if (!_rules.CheckInspectIdentifier1FunctionUsage(fnOperand, spelling))
                return BoundRejected.Reported(ctx.Edition);
            return BindPhrases(fnOperand, ins);
        }
        // identifier-1 that references a temporary item is a sending operand for TALLYING; REPLACING and CONVERTING
        // make it a receiving one, which each identifier format's own rule forbids.
        var identifier1 = ins.sendingIdentifier();
        var dref1 = identifier1.dataReference();
        if (modifies && ReceivingOperandForms.FormOf(identifier1) is { } form)
        {
            _ = host.Receiving.RefuseNonReceivable(form, identifier1);
            return BoundRejected.Reported(ctx.Edition);
        }
        if (identifier1.dataReference()?.Register() is null or SpecialRegister.None && host.SendingId.Temporary(identifier1, "INSPECT") is { } temporary)
            return BindFunctionTarget(temporary, WrittenSource.Of(identifier1), inlineInvocation: identifier1.inlineMethodInvocation() is not null);
        // An INDEX-NAME as identifier-1 (kb/Work R16): INSPECT is none of §2023:13.18.38.3 SR7's five index-name
        // contexts — a compile diagnostic, not the unresolvable-item runtime stage below.
        // ⛔ Both lanes, deliberately: identifier-1 is an IDENTIFIER SLOT, so there is no occurrence-number
        // coercion to offer under --permissive (the r7 lane split is written down at
        // OperandBinder.ScreenIndexNameOperand and PositionBinder.IndexNameInPositionError).
        if (host.Operand.IndexFieldOf(dref1) is not null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IndexNameContext,
                $"INSPECT identifier-1 is the index-name '{WrittenSource.Of(dref1)}', which is not an "
                + $"identifier ({EditionInfo.Designated(ctx.Edition.Edition.NotAnIdentifier())}); {ctx.Edition.Edition.AdmitsIndexNameOnly()} as a subscript, in "
                + "PERFORM/SEARCH VARYING, in SET, or in a relation condition");
        }
        // ⛔ IDENTIFIER-1 IS A RECEIVING OPERAND EXACTLY WHEN THE STATEMENT MODIFIES IT. §2023:14.9.22.3
        // SR8 makes it "a sending operand" in Format 1 (TALLYING only); REPLACING and CONVERTING store into it, so
        // it is then a receiving data item and every receiving-operand prohibition applies — §2023:13.18.15.3 SR2 above
        // all: `INSPECT CA REPLACING ALL "a" BY "b"` over a CONSTANT RECORD rewrote the constant, where the
        // identical MOVE is refused. The SAME `modifies` fact BindFunctionTarget partitions on selects the entry,
        // so the function-identifier arm and the data-reference arm cannot disagree (feedback_two_arm_dispatch).
        Place? target;
        if (modifies)
        {
            if ((target = host.Receiving.ResolveReceiving(dref1)) is null)   // the receiving chokepoint reported it — not a deferral
                return BindPhrases(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"INSPECT identifier-1 '{WrittenSource.Of(dref1)}'"), ins);
        }
        else if (CounterRegisterOperand(dref1) is { } register)
        {
            // Format 1 only READS identifier-1: the register's digits, as identifier-3's are, when SR1 admits its usage.
            if (InspectRules.CounterOutsideDisplay(register, ctx.Edition.Edition) is not { } counterUsage) return BindPhrases(register, ins);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandUsage,
                $"INSPECT identifier-1 '{WrittenSource.Of(dref1)}' {counterUsage}; SR1 admits " + Identifier1Admits());
        }
        else if (host.Operand.ResolveSending(dref1) is var sent && (target = sent.Place) is null)
            return BindPhrases(sent.OperandError(ctx.Edition), ins);   // the resolver's answer
        // SR1: identifier-1 is an alphanumeric/national group or an elementary usage DISPLAY/NATIONAL item — a
        // binary/packed/float/index elementary item has no character image to inspect. USAGE NATIONAL joined
        // the admitted set at Phase 4a (M2-DATA-3): a national item is a plain string under D-N1, so the
        // character-based INSPECT machinery applies unchanged (the cross-class operand-MIX validation across
        // the whole operand set is SR4, enforced in BindPhrases). Display-form boolean items pass the Display arm.
        // ⛔ DA7 — A COMPILE-TIME DIAGNOSTIC, not a run-time stage. SR1 bars
        // an elementary binary/packed/float/index identifier-1, and returning BoundUnsupported would let the illegal
        // program COMPILE CLEAN and throw only when control reached the INSPECT. The standard promises a syntax
        // error, so the user is owed a diagnostic. Edition-invariant — SR1 is
        // unchanged at 85/2002/2014/2023, so this is deliberately NOT gated. Note the rule constrains only an
        // ELEMENTARY operand: `target.Item.Pic is { }` is false for a GROUP, so an alphanumeric group — including
        // one holding a BINARY/PACKED leaf, which SR1 admits outright as "an alphanumeric or national group item" —
        // never reaches this check.
        // SR1's elementary arm is SR2's, read from the ONE predicate both rules share, and its group
        // arm names exactly two kinds — so a bit, strongly-typed or variable-length group is refused too.
        if (RefuseIdentifier1(target, target.Item.DisplayName) is { } refusedTarget) return refusedTarget;
        BoundStatement? RefuseIdentifier1(Place item, string written)
        {
            if (InspectRules.IsInspectIdentifier1(item)) return null;
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandUsage,
                $"INSPECT identifier-1 '{written}' is "
                + (ItemCategory.IsGroupItem(item.Item)
                    ? $"one of the {ItemCategory.Spell(ItemCategory.GroupKindsOf(item.Item))}"
                    : $"an elementary item of USAGE {(ItemCategory.UsageOf(item.Item) is { } usage ? UsageFamilies.UsageWord(usage) : "(none)")}")
                + "; SR1 admits " + Identifier1Admits());
        }

        // ⛔ A FORMAT 3 WHOSE IDENTIFIER-1 READS AN OCCURS DEPENDING ON OBJECT: WHEN IS IT READ (DialectBehavior
        // InspectFormat3LengthIdentifiedOnce, VCR row 7.57)? The TALLYING half may store into the object (`INSPECT G
        // TALLYING N ... REPLACING ...`). From 2002 item identification of the format 2 statement "is done only once before
        // executing the format 1 statement" (§2023:14.9.22.4 GR19) and identification includes the "length evaluation for an
        // occurs-depending group item" (§2023:14.6.4 step 6), so every object identifier-1's identification reads is pinned
        // for the whole statement, WHATEVER ITS FORM: the group, a reference-modified group (whose omitted length is the
        // group's), the record above it, a table element whose reference tests the bound (OdoDependence, the one walk).
        // Each copy is a pre-op taken right after identifier-1's own subscripts, ahead of every later operand.
        // §1985:VI.6.18.4 GR17 fixes only the subscripting, so at --std 85 the REPLACING half is the second of two successive
        // statements and takes the length at its own start (§1985:VI.5.8.4 GR3): the emitter re-reads identifier-1 there.
        bool lengthAnew = false;
        if (ins.inspectTallyingPhrase() is not null && ins.inspectReplacingPhrase() is not null
            && OdoDependence.ReadsDependingObject(target))
        {
            if (DialectBehaviors.IsActive(DialectBehavior.InspectFormat3LengthIdentifiedOnce, ctx.Edition.Edition.Year))
                target = host.Site.FreezeOdoExtentForStatement(target, ins.Start.Line);
            else
                lengthAnew = true;
        }
        var bound = BindPhrases(new BoundFieldOperand(target), ins);
        return lengthAnew && bound is BoundInspect inspect ? inspect with { ReplacingTakesLengthAnew = true } : bound;
    }

    /// <summary>Bind the TALLYING / REPLACING / CONVERTING phrases over an already-bound identifier-1. Split out
    /// from <see cref="Bind"/> so the DATA-REFERENCE and FUNCTION-IDENTIFIER targets share one body rather than
    /// two copies of the phrase walk — the target's SHAPE is the only thing that differs, and it differs
    /// only in whether a Place exists to store back into. An identifier-1 that was refused or is not built
    /// (<see cref="BoundOperandError"/>) refuses the statement, after the phrases are bound: their operands are
    /// other operands, and a fault of theirs is reported beside its.</summary>
    private BoundStatement BindPhrases(BoundOperand targetOperand, Core.InspectStatementContext ins)
    {
        // ⛔ ISO §2023:14.9.22.3 SR4: "If any of identifier-1,
        // identifier-3, identifier-4, identifier-5, identifier-6, identifier-7, literal-1, literal-2, literal-3,
        // literal-4, or literal-5 references an elementary data item or literal of class boolean or national,
        // then all shall reference a data item or literal of class boolean or national, respectively." The
        // TALLYING counter (identifier-2) is not named. The rule shape STRING SR1 and UNSTRING SR3 share, asked of
        // the ONE predicate (AllOrNothingClass).
        _sr4Operands = [Sr4Entry(targetOperand)];
        _identifier1IsBoolean = OperandClass.ClassOf(targetOperand) == Table2Class.Boolean;
        try
        {
            var bound = BindPhraseOperands(targetOperand, ins);
            if (bound is BoundInspect or BoundUnsupported)   // a refused operand has no class, and leaves the others theirs
            {
                var all = _sr4Operands.Select(e => e.Class).ToArray();
                var triggers = _sr4Operands.Where(e => e.Triggers).Select(e => e.Class).ToArray();
                foreach (var governing in (ReadOnlySpan<Table2Class>)[Table2Class.Boolean, Table2Class.National])
                    if (AllOrNothingClass.Violated(ctx.Edition.Edition, governing, all, triggers))
                    {
                        string rule = ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.21.2 SR4", "§2023:14.9.22.3 SR4", y2014: "§2014:14.9.21.2 SR4");
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CharacterOperandClassMix, $"INSPECT '{WrittenSource.Of(ins.sendingIdentifier(), "identifier-1")}' "
                            + AllOrNothingClass.Offence(governing, rule) + $" ({rule})");
                    }
            }
            return bound;
        }
        finally { _sr4Operands = null; _identifier1IsBoolean = false; }
    }

    private BoundStatement BindPhraseOperands(BoundOperand targetOperand, Core.InspectStatementContext ins)
    {
        // The operands as written, left to right (§2023:14.6.4 GR7). Identifier-1 is bound already; it is a sending operand where the
        // statement does not store into it (§2023:14.9.22.3 SR8).
        var order = host.OperandOrder.Operands(identificationStep: true);
        if (ins.inspectReplacingPhrase() is null && ins.inspectConvertingPhrase() is null) order.Operand(() => targetOperand);
        else order.Receiving(() => (targetOperand as BoundFieldOperand)?.Place);
        BoundStatement? refusal = targetOperand is BoundOperandError ? new BoundUnsupported("INSPECT identifier-1") : null;
        bool backward = ins.BACKWARD() is not null;   // inspect-backward-2023: the pass owns the edition gate (Exec Step E)

        var tallying = new List<BoundInspectTally>();
        if (ins.inspectTallyingPhrase() is { } tallyPhrase)
            foreach (var item in tallyPhrase.inspectTallyingItem())
            {
                // ⛔ THE TALLYING COUNTER IS A RECEIVING OPERAND, SO IT RESOLVES AT THE RECEIVING CHOKEPOINT.
                // §2023:14.9.22.4 GR12a: "the content of the data item referenced by identifier-2
                // is incremented by one for each occurrence of literal-1 matched" — which makes identifier-2 a
                // receiver, and ReceivingOperandBinder.ResolveReceiving is where every receiver-side
                // rule is written down ONCE: §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER here ("any context where an
                // integer data item may appear") and SR3 refuses LINE-COUNTER, a constant-name is refused by
                // §2023:13.10.4 GR1, EXCEPTION-OBJECT by §2023:8.4.3.6.3 SR1. The sending resolver used here before knew
                // none of them, so a legal PAGE-COUNTER counter fell out as an unresolved name and became a
                // COBOL1756 run-time abort — the chokepoint's other arm, unfixed.
                if (order.Receiving(() => host.Receiving.ResolveReceiving(item.receivingIdentifier())) is not { } counter)
                {
                    refusal ??= new BoundUnsupported("INSPECT TALLYING count operand");   // the chokepoint reported it — not a deferral
                    foreach (var phrase in item.inspectCountPhrase())   // the phrase's other operands report their own faults
                    {
                        _ = InspectDelimiters(order, phrase.inspectDelimiters());
                        foreach (var operand in phrase.inspectCountOperand())
                        {
                            _ = InspectCharOperand(order, operand.sendingOperand());
                            _ = InspectDelimiters(order, operand.inspectDelimiters());
                        }
                    }
                    continue;
                }
                using var atCounter = ctx.Edition.At(item.receivingIdentifier());
                _rules.CheckInspectTallyCounter(counter);   // SR5 — pure check; binding continues
                // The grammar spells the printed phrase: ONE FOR per counter, each CHARACTERS / ALL / LEADING
                // phrase carrying its adjective once and then its operands — GR10, ALL and LEADING are transitive
                // across the operands that follow them, so each operand below inherits the phrase's adjective.
                foreach (var cp in item.inspectCountPhrase())
                {
                    if (cp.CHARACTERS() is not null)
                    {
                        var (cBefore, cAfter) = InspectDelimiters(order, cp.inspectDelimiters());
                        tallying.Add(new BoundInspectTally(counter, InspectTallyKind.Characters, null, cBefore, cAfter));
                        continue;
                    }
                    using var atPhrase = ctx.Edition.At(cp);
                    if (cp.FIRST() is not null || cp.TRAILING() is not null)
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "INSPECT TALLYING FOR "
                            + (cp.FIRST() is not null ? "FIRST" : "TRAILING")
                            + ": the tallying-phrase of "
                            + ctx.Edition.Edition.CiteRule("§1985:VI.6.18.2 Format 1", "§2023:14.9.22.2", y2002: "§2002:14.8.21.1", y2014: "§2014:14.9.21.1")
                            + " prints only CHARACTERS, ALL and LEADING");
                    InspectTallyKind kind = cp.ALL() is not null ? InspectTallyKind.All : InspectTallyKind.Leading;
                    foreach (var operand in cp.inspectCountOperand())
                    {
                        var comparand = InspectCharOperand(order, operand.sendingOperand()).Op;
                        var (before, after) = InspectDelimiters(order, operand.inspectDelimiters());
                        tallying.Add(new BoundInspectTally(counter, kind, comparand, before, after));
                    }
                }
            }

        var replacing = new List<BoundInspectReplace>();
        if (ins.inspectReplacingPhrase() is { } replPhrase)
        {
            // GR16: ALL, FIRST, and LEADING are transitive across the pairs that follow them until the next adjective
            // — the grammar nests them under their adjective, so each pair inherits its item's kind.
            foreach (var item in replPhrase.inspectReplacingItem())
            {
                using var atItem = ctx.Edition.At(item);
                if (item.CHARACTERS() is not null)
                {
                    var (rep, repFigurative) = InspectCharOperand(order, item.sendingOperand());
                    var (cBefore, cAfter) = InspectDelimiters(order, item.inspectDelimiters());
                    _rules.CheckInspectCharactersReplacement(rep);   // SR7 — pure check
                    replacing.Add(new BoundInspectReplace(InspectReplaceKind.Characters, null, rep, cBefore, cAfter, repFigurative));
                    continue;
                }
                if (item.TRAILING() is not null)
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "INSPECT REPLACING TRAILING: the replacing-phrase of "
                        + ctx.Edition.Edition.CiteRule("§1985:VI.6.18.2 Format 2", "§2023:14.9.22.2", y2002: "§2002:14.8.21.1", y2014: "§2014:14.9.21.1")
                        + " prints only CHARACTERS, ALL, LEADING and FIRST");
                InspectReplaceKind kind = item.ALL() is not null ? InspectReplaceKind.All
                    : item.FIRST() is not null ? InspectReplaceKind.First
                    : InspectReplaceKind.Leading;

                foreach (var pair in item.inspectReplacingPair())
                {
                    var pattern = InspectCharOperand(order, pair.sendingOperand(0));
                    var replacement = InspectCharOperand(order, pair.sendingOperand(1));
                    var (before, after) = InspectDelimiters(order, pair.inspectDelimiters());
                    // SR6 / GR14: a figurative literal-3 "is expanded or contracted to be the size of literal-1", and
                    // GR14 says the same of identifier-3 — whose size is a RUN-TIME fact for a function-identifier or a
                    // dynamic-length item. So the runtime sizes it, for every pattern shape alike (a
                    // bind-time expansion that answers only a static width would leave `ALL FUNCTION TRIM(P) BY SPACES` a
                    // one-character replacement the size check then skips). Only two LITERALS are checked here, and
                    // BOTH figurative flags go with them: a figurative literal-1 is SR3's one-character item, which
                    // SR6 measures like any literal.
                    _rules.CheckInspectLiteralSizes(pattern, replacement, converting: false);   // SR6 — pure check
                    replacing.Add(new BoundInspectReplace(kind, pattern.Op, replacement.Op, before, after, replacement.Figurative));
                }
            }
        }

        BoundInspectConvert? converting = null;
        if (ins.inspectConvertingPhrase() is { } conv)
        {
            // §2023:14.9.22.2 Format 4 (kb/Work R38): CONVERTING's operands are
            // {identifier-6 | literal-4} TO {identifier-7 | literal-5} — an ALPHABET-name is NEITHER (a
            // SPECIAL-NAMES name is not an identifier), so GnuCOBOL's CONVERTING-alphabet extension
            // (`INSPECT X CONVERTING BETA TO ALPHA` over `ALPHABET BETA IS EBCDIC`) is not ISO in any
            // edition. The reference kept the honest declared-as-alphabet-name STAGING pending this
            // adjudication (R32/R38's diagnostic half); the adjudicated posture is the R37-family
            // compile-time rejection, at the position whose format decides.
            foreach (var ch in conv.sendingOperand())
            {
                using var atOperand = ctx.Edition.At(ch);
                if (ch.sendingIdentifier()?.dataReference()?.cobolWord()?.GetText() is { } w
                    && !ctx.Symbols.DeclaresDataName(w, ctx.ActiveScope)
                    && ctx.Data.SpecialNames.IsAlphabetName(w))
                    ctx.Edition.Error(DiagnosticCatalog.UndefinedReference,
                        $"INSPECT CONVERTING references the ALPHABET-name '{w}' — Format 4's operands are "
                        + $"an identifier or a literal ({ctx.Edition.Edition.CiteRule("§1985:VI.6.18.3 SR3", "§2023:14.9.22.2", y2002: "§2002:14.8.21.1", y2014: "§2014:14.9.21.1")}), and an alphabet-name is neither "
                        + "(the CONVERTING-alphabet form is a GnuCOBOL extension). Write the character "
                        + "strings, or a data item holding them");
            }
            var from = InspectCharOperand(order, conv.sendingOperand(0));
            // Literal-5 is the ONE INSPECT literal SR3 does not bar from beginning with the word ALL.
            var to = InspectCharOperand(order, conv.sendingOperand(1), literal5: true);
            // SR9 / GR22: a figurative literal-5 takes literal-4's / identifier-6's size — at RUN time, the same
            // reason as SR6 above; a figurative literal-4 is SR3's one character.
            _rules.CheckInspectLiteralSizes(from, to, converting: true);   // SR9 — pure check
            _rules.CheckInspectConvertingRepeatedCharacter(from.Op);   // §1985 SR10 — pure check, --std 85 only
            // The after-before-phrase is the ONE inspectDelimiters rule the other two formats use.
            var (before, after) = InspectDelimiters(order, conv.inspectDelimiters());
            converting = new BoundInspectConvert(from.Op, to.Op, before, after, to.Figurative);
        }

        // §2023:14.9.22.4 GR9 b measures BEFORE from the first ELIGIBLE position; §1985:VI.6.18.4 GR8 b (and the 2002 and
        // 2014 texts) from the leftmost one, whatever the AFTER phrase says.
        bool beforeFromLeftmost = !DialectBehaviors.IsActive(
            DialectBehavior.InspectBeforeFromFirstEligiblePosition, ctx.Edition.Edition.Year);
        if (refusal is not null) return refusal;
        // ⛔ GR6 — ITEM IDENTIFICATION IS THE FIRST OPERATION, AND IT IS DONE ONCE (§2023:14.9.22.4 GR6; GR19 extends it across a format 3's two
        // passes): every operand's subscripts / reference modifier are identified here, left to right, ahead of the statement (BoundIdentify), so a
        // subscript that names a TALLYING counter (`YE(J) … TALLYING J`) still addresses the item the statement identified when the replaced image
        // is stored, and a REPLACING operand `T(ND)` reads the occurrence ND named BEFORE the tally incremented it.
        var identification = new OperandIdentification(ctx.Data);
        var identifiedTarget = identification.Identify(order.Of(targetOperand));
        var identifiedTallying = new List<BoundInspectTally>(tallying.Count);
        foreach (var t in tallying)
        {
            var counter = identification.Identify(t.Counter);
            var pattern = identification.IdentifyOptional(order.Of(t.Pattern));
            var before = identification.IdentifyOptional(order.Of(t.Before));
            var after = identification.IdentifyOptional(order.Of(t.After));
            identifiedTallying.Add(t with { Counter = counter, Pattern = pattern, Before = before, After = after });
        }
        var identifiedReplacing = new List<BoundInspectReplace>(replacing.Count);
        foreach (var r in replacing)
        {
            var pattern = identification.IdentifyOptional(order.Of(r.Pattern));
            var replacement = identification.Identify(order.Of(r.Replacement));
            var before = identification.IdentifyOptional(order.Of(r.Before));
            var after = identification.IdentifyOptional(order.Of(r.After));
            identifiedReplacing.Add(r with { Pattern = pattern, Replacement = replacement, Before = before, After = after });
        }
        BoundInspectConvert? identifiedConverting = null;
        if (converting is { } cv)
        {
            var from = identification.Identify(order.Of(cv.From));
            var to = identification.Identify(order.Of(cv.To));
            var before = identification.IdentifyOptional(order.Of(cv.Before));
            var after = identification.IdentifyOptional(order.Of(cv.After));
            identifiedConverting = cv with { From = from, To = to, Before = before, After = after };
        }
        identification.Queue();
        return new BoundInspect(identifiedTarget, identifiedTallying, identifiedReplacing, identifiedConverting, backward, beforeFromLeftmost);
    }

    /// <summary>Bind a per-operand BEFORE/AFTER delimiter pair (ISO §2023:14.9.22.2 after-before-phrase; both may
    /// appear on one operand, in either order — disambiguated by token index, since the grammar's two alternatives
    /// share the merged BEFORE/AFTER accessors). INITIAL is a noise word.</summary>
    private (BoundOperand? Before, BoundOperand? After) InspectDelimiters(OperandOrder.Sequence order, Core.InspectDelimitersContext? c)
    {
        if (c is null) return (null, null);
        var chars = c.sendingOperand();
        if (c.BEFORE() is { } b && c.AFTER() is { } a)
        {
            var first = InspectCharOperand(order, chars[0]).Op;
            var second = InspectCharOperand(order, chars[1]).Op;
            return b.Symbol.TokenIndex < a.Symbol.TokenIndex ? (first, second) : (second, first);
        }
        if (c.BEFORE() is not null) return (InspectCharOperand(order, chars[0]).Op, null);
        if (c.AFTER() is not null) return (null, InspectCharOperand(order, chars[0]).Op);
        return (null, null);
    }

    /// <summary>What SR1 admits as identifier-1, in the words and with the citation of the edition compiled for.</summary>
    private string Identifier1Admits() => ctx.Edition.Edition.Cite(
        "a group item or an elementary item described implicitly or explicitly as USAGE IS DISPLAY (§1985:VI.6.18.3 SR1)",
        InspectIdentifier1Rule("ISO §2023:14.9.22.3 SR1"),
        y2002: InspectIdentifier1Rule("ISO §2002:14.8.21.2 SR1"),
        y2014: InspectIdentifier1Rule("ISO §2014:14.9.21.2 SR1"));

    /// <summary>INSPECT's identifier-1 rule as the 2002 text and later word it, closed by the edition's own
    /// <paramref name="designator"/>.</summary>
    private static string InspectIdentifier1Rule(string designator) =>
        "an alphanumeric or national GROUP item or an ELEMENTARY item described implicitly "
        + $"or explicitly as usage display or national ({designator})";

    /// <summary>Bind an INSPECT operand (identifier-3..7 / literal-1..5 / figurative): a figurative constant is an
    /// implicit ONE-character item (ISO §2023:14.9.22.3 SR3 — and a figurative beginning with ALL is forbidden there);
    /// an identifier reads its FULL raw image at run time (GR5/GR6 — no trimming; GR4d de-signs a signed numeric
    /// operand at the read). <c>Figurative</c> reports the figurative origin so SR6/SR9 can expand a replacement
    /// to the pattern size.</summary>
    private (BoundOperand Op, bool Figurative) InspectCharOperand(OperandOrder.Sequence order, Core.SendingOperandContext c, bool literal5 = false)
    {
        using var atOperand = ctx.Edition.At(c);
        bool figurative = false;
        var op = order.Operand(() => { (var read, figurative) = InspectCharOperandOf(c, literal5); return read; });
        var bound = (Op: op, Figurative: figurative);
        // ⛔ SR3: "when identifier-1 is of class boolean, the figurative constant is of class boolean and only the
        // figurative constant ZERO may be specified" — every other figurative, a symbolic-character
        // and the ALL-literal literal-5 included, is a syntax error, not a character the runtime then guesses at.
        if (_identifier1IsBoolean && bound.Figurative && bound.Op is not BoundFigurative { Kind: 'Z' })
            return (BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                $"INSPECT operand '{WrittenSource.Of(c)}' is a figurative constant other than ZERO, but identifier-1 is of "
                + "class boolean, and only the figurative constant ZERO may be specified there (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.21.2 SR3", "§2023:14.9.22.3 SR3", y2014: "§2014:14.9.21.2 SR3") + ")",
                $"INSPECT operand '{WrittenSource.Of(c)}' (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.21.2 SR3", "§2023:14.9.22.3 SR3", y2014: "§2014:14.9.21.2 SR3") + $")"), false);
        // SR4's operand record. A FIGURATIVE operand (and a bare symbolic character, which IS one)
        // takes identifier-1's class by SR3 — "When identifier-1 is of class national, the class of the figurative
        // constant is national; when identifier-1 is of class boolean, the figurative constant is of class
        // boolean" — so it is never recorded and can never be the mismatch. The ALL-literal figurative literal-5
        // is the exception: SR3's class sentence is written over "literal-1, literal-2, or literal-4", and an
        // `ALL N"…"` carries the class of the LITERAL written in it, so SR4 asks it like any literal. The BARE symbolic
        // character is a BoundAllLiteral too (its fill semantics), but no word ALL is written and it is not recorded.
        if (!bound.Figurative || bound.Op is BoundAllLiteral { BeginsWithAll: true })
            _sr4Operands?.Add(Sr4Entry(bound.Op));
        return bound;
    }

    /// <summary>The operand classes of the INSPECT statement being bound, for ISO §2023:14.9.22.3 SR4 — set for the
    /// duration of <see cref="BindPhrases"/> and read once at its end. Every sending-operand position funnels
    /// through <see cref="InspectCharOperand"/>, so recording there reaches all of them without a per-phrase copy.</summary>
    private List<(Table2Class? Class, bool Triggers)>? _sr4Operands;

    /// <summary>True while binding an INSPECT whose identifier-1 is of class boolean — SR3's "only the figurative
    /// constant ZERO may be specified" is asked of every operand against it. Set and cleared with
    /// <see cref="_sr4Operands"/>.</summary>
    private bool _identifier1IsBoolean;

    /// <summary>One SR4 entry: the operand's §2023:8.5.2.1 class, and whether it can TRIGGER the rule — SR4 is written
    /// over an operand that "references an ELEMENTARY data item or literal of class boolean or national", while
    /// "all shall reference a data item or literal" of that class, so an alphanumeric group conforms by its class but never
    /// triggers. A bit group and a national group are treated as elementary items (§2023:13.18.29.4 GR1b / GR2b), so they
    /// trigger it (a national-group identifier-1 with an alphanumeric literal violates it).</summary>
    private static (Table2Class? Class, bool Triggers) Sr4Entry(BoundOperand op) =>
        (OperandClass.ClassOf(op), op is not BoundFieldOperand { Place: var place } || ItemCategory.IsElementaryOrBitNationalGroupReference(place));

    /// <summary>⛔ SR3's last sentence, asked of every literal position: "Literal-1, literal-2,
    /// literal-3, literal-4, or literal-5 shall not be a zero-length literal" — a zero-length literal has no
    /// character to tally, replace or convert, and as a BEFORE/AFTER delimiter it silently changed the answer
    /// (BEFORE '' counted the whole item). The sentence begins in SR3 with §2014:14.9.21.2; at 2002 no alphanumeric literal is
    /// of zero length (§2002:8.3.1.2.1.2 SR1), and at 1985 a nonnumeric one is not (§1985:IV.4.2.2.2.1).</summary>
    private BoundOperand ScreenZeroLength(BoundOperand literal, Core.SendingOperandContext c) =>
        literal is BoundStringLiteral { IsZeroLength: true }
            ? BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                $"INSPECT operand '{WrittenSource.Of(c)}' is a zero-length literal, which "
                + ctx.Edition.Edition.Cite(
                    "a nonnumeric literal is not: it is 1 through 160 characters in length (§1985:IV.4.2.2.2.1)",
                    "literal-1 through literal-5 shall not be (ISO §2023:14.9.22.3 SR3)",
                    y2002: "an alphanumeric literal is not: its length \"shall be greater than zero\" (ISO §2002:8.3.1.2.1.2 SR1)",
                    y2014: "literal-1 through literal-5 shall not be (ISO §2014:14.9.21.2 SR3)"),
                $"INSPECT operand '{WrittenSource.Of(c)}' ({EditionInfo.Designated(InspectLiteralRule)})")
            : literal;

    /// <summary>The syntax rule that bars a numeric literal and a figurative constant beginning with ALL from an INSPECT literal position, in
    /// the edition in force (kb/Work PB4950): §1985:VI.6.18.3 SR3 or §2023:14.9.22.3 SR3.</summary>
    private string InspectLiteralRule => ctx.Edition.Edition.CiteByChain("§2023:14.9.22.3 SR3", y2002: "§2002:14.8.21.2 SR3", y2014: "§2014:14.9.21.2 SR3");

    /// <summary>A counter register written as an INSPECT identifier — LINAGE-COUNTER (§2023:8.4.3.14.4 GR1; §1985:VII.1.3.7), LINE-COUNTER or
    /// PAGE-COUNTER (§2023:8.4.3.15.4 GR1) — bound through the ONE bare-reference classifier
    /// (<see cref="OperandBinder.FieldOperand"/>), or null for any other reference. Each register "references a temporary unsigned integer data item"
    /// whose usage SR1 and SR2 read: LINAGE-COUNTER is usage display (its size is the page size's digits) and the emitter reads its digits, zero-filled
    /// to the description's size; PAGE-COUNTER and LINE-COUNTER are binary (determination D-COUNTER-REGISTERS, docs/conformance/3) and are refused, as
    /// STRING and an alphanumeric relation refuse them (<see cref="InspectRules.CounterOutsideDisplay"/>). Only a SENDING position asks this: a
    /// REPLACING or CONVERTING identifier-1 is a receiving operand (§2023:8.4.3.14.3 SR2 refuses LINAGE-COUNTER there).</summary>
    private BoundOperand? CounterRegisterOperand(Core.DataReferenceContext dref) =>
        dref.Register() == SpecialRegister.None ? null : host.Operand.FieldOperand(dref);

    /// <summary>An operand whose identifier references a temporary item, with SR2's usage rule asked of what describes the item: a
    /// function's §2023:15.2 type, or the description of a user-defined function's or a method's returning item, of an object
    /// reference or of a pointer.</summary>
    private (BoundOperand Op, bool Figurative) TemporaryOperand(BoundOperand operand, Core.SendingOperandContext written)
    {
        if (operand is BoundFieldOperand { Place: var place }) _rules.CheckInspectOperandUsage(place, WrittenSource.Of(written));
        else _rules.CheckInspectFunctionUsage(operand, WrittenSource.Of(written));
        return (operand, false);
    }

    private (BoundOperand Op, bool Figurative) InspectCharOperandOf(Core.SendingOperandContext c, bool literal5)
    {
        var fig = c.literal()?.nonNumericLiteral()?.figurativeConstant();
        if (fig is not null)
        {
            // ⛔ SR3: "Literal-1, literal-2, literal-3, and literal-4 shall not be a figurative constant that begins
            // with the word ALL" — EVERY form beginning with the word (ALL literal-1, ALL symbolic-character-1,
            // and ALL ZERO/SPACE/HIGH-VALUE/LOW-VALUE/QUOTE, which are not read as the
            // bare word), and ONLY those four: literal-5 is not named, so `CONVERTING "ABC" TO ALL "Q"` is legal and
            // accepted.
            if (fig.ALL() is not null)
            {
                if (!literal5)
                    return (BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                        $"INSPECT operand '{ConcatFolder.Spelling(fig)}' is a figurative constant that begins with the "
                        + ctx.Edition.Edition.Cite("word ALL, which each literal must not be",
                            "word ALL, which literal-1, literal-2, literal-3 and literal-4 shall not be",
                            y2002: "word ALL, which literal-1, literal-2, literal-3 and literal-4 shall not be",
                            y2014: "word ALL, which literal-1, literal-2, literal-3 and literal-4 shall not be")
                        + $" ({EditionInfo.Designated(InspectLiteralRule)})",
                        $"INSPECT operand ALL figurative ({EditionInfo.Designated(InspectLiteralRule)})"), false);
                // Literal-5's ALL literal-1 / ALL symbolic-character-1, through THE ONE figurative binder (it folds a
                // concatenated or constant-name literal-1 and reports §2023:8.3.3.6.3 SR2/SR4): a BoundAllLiteral whose
                // value the runtime repeats to identifier-6's / literal-4's size (GR22), exactly as §2023:8.3.3.6.4 GR2
                // repeats any ALL literal to its associated size. ALL ZERO / SPACE / … binds as the bare word's
                // BoundFigurative and takes the one-character arm below — the same figurative, filled to size.
                var allFig = host.Literal.FigurativeOperand(fig);
                if (allFig is BoundAllLiteral or BoundOperandError) return (allFig, allFig is BoundAllLiteral);
            }
            // A one-character figurative stays a BoundFigurative, so the emitter reads HIGH-/LOW-VALUE from the
            // collating sequence of identifier-1's category (§2023:8.3.3.6.4 GR6/GR7) — not the native pin.
            return (host.Literal.FigurativeOperand(fig), true);
        }
        // ⛔ A FUNCTION-IDENTIFIER OPERAND (ISO §2023:8.4.3.1.2 Format 1). §2023:14.9.22.2 writes these as
        // `identifier-n | literal-n` and every one is a SENDING operand, so `INSPECT S TALLYING N FOR ALL
        // FUNCTION UPPER-CASE(P)` is conforming. Without this arm the operand would fall through to the
        // not-implemented tail, which reports a MISLEADING reason — "a numeric literal is not a valid
        // INSPECT literal" — for something that is neither numeric nor a literal.
        // Routed through the ONE intrinsic-operand entry the other verbs use.
        // ⛔ SR2 reaches it as it reaches a data item: the function is described by its §2023:15.2 type, and a
        // numeric, integer, index or boolean one (FUNCTION LENGTH folded to a literal included) is not usage display
        // or national — `INSPECT … FOR ALL FUNCTION INTEGER(N)` would otherwise examine the value's digits.
        // The alias of a word is asked below, before the word is read as a function's.
        var written = c.sendingIdentifier();
        if (written is not null && written.dataReference() is null) return TemporaryOperand(host.SendingId.Bind(written, "INSPECT"), c);
        // ⛔ THE ONE nonNumericLiteral MAPPING (kb/Work DA3), not a private copy of it. A private
        // decode of concatenation / STRINGLIT / NATLIT / BOOLLIT would lack a HEXLIT arm, so
        // `INSPECT … FOR ALL X"41"` (§2023:8.3.3.2 Format 2 is the ALPHANUMERIC literal) would fall to the tail below and be
        // refused as "a numeric literal", and, lacking a NULL arm, the predefined NULL — which is no INSPECT
        // operand (§2023:8.4.3.10.3 SR1) — would draw the same wrong reason. The mapping folds a concatenation (§2023:8.8.3.3
        // GR3), decodes each literal class char-correct (the SR4 class mix is recorded by InspectCharOperand and
        // enforced in BindPhrases), and refuses NULL by the ONE SR1 screen (COBOL2576).
        if (host.Literal.NonNumericLiteralOperand(c.literal()?.nonNumericLiteral()) is { } litOp)
            return (ScreenZeroLength(litOp, c), false);
        if (written?.dataReference() is { } dref)
        {
            // ⛔ A LITERAL ALIAS IS A LITERAL HERE, through the ONE alias resolution. A
            // constant-name: §2023:13.10.3 SR2 "may be used anywhere that a format specifies a literal", §2023:13.10.4 GR1 "as if
            // literal-1 ... were written" — so it substitutes BEFORE the identifier arm below, which would refuse it as
            // an undefined data-name, in the SAME bound shape the written literal produces, so SR3's class/zero-length
            // screens and SR4/SR6/SR7/SR9 all see it as one. A bare symbolic-character IS a figurative constant
            // (§2023:12.3.7.4 GR11a) — the bare figurative operand, one character, with the SR6 / GR14 figurative expansion
            // the literal figuratives get, and identifier-1's class (SR3), so SR4 does not record it.
            if (host.Literal.LiteralAliasOf(dref) is { } alias)
                return alias.IsNumeric
                    ? (BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
                        $"INSPECT operand '{WrittenSource.Of(dref)}' is a numeric constant-name; each INSPECT literal shall be an "
                        + "alphanumeric, boolean, or national literal (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.21.2 SR3", "§2023:14.9.22.3 SR3", y2014: "§2014:14.9.21.2 SR3") + ", " + ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + ")",
                        $"INSPECT operand '{WrittenSource.Of(dref)}' (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.21.2 SR3", "§2023:14.9.22.3 SR3", y2014: "§2014:14.9.21.2 SR3") + $")"), false)
                    : alias.Constant is not null
                        ? (ScreenZeroLength(host.Literal.AliasOperand(alias), c), false)
                        : (host.Literal.AliasOperand(alias), true);
            // ⛔ A KEYWORD-OMITTED FUNCTION-IDENTIFIER IS A FUNCTION HERE TOO (§2023:8.4.3.2.3 SR2), as it is at identifier-1 above: SR2 makes `UPPER-CASE("b")` and `FUNCTION UPPER-CASE("b")` ONE
            // reference, and resolving it as a data name would refuse legal source as undefined (COBOL1639).
            // The keyword-omitted reading yields to a declared data item, so a genuine subscripted reference still binds as data.
            if (CounterRegisterOperand(dref) is { } register)
            {
                _rules.CheckInspectCounterUsage(register, WrittenSource.Of(dref));   // SR2
                return (register, false);
            }
            if (host.SendingId.Temporary(written, "INSPECT") is { } omitted) return TemporaryOperand(omitted, c);
            if (host.Operand.ResolveSending(dref) is var pr && pr.Place is not { } p)
                return (pr.OperandError(ctx.Edition), false);   // the resolver's answer
            _rules.CheckInspectOperandUsage(p, WrittenSource.Of(dref));   // SR2 — pure check
            return (new BoundFieldOperand(p), false);
        }
        // The grammar admits a numeric literal here; SR3 does not (alphanumeric/boolean/national literals only).
        return (BoundFailure.Report<BoundOperandError>(ctx.Edition, DiagnosticCatalog.StatementOperandRule,
            $"INSPECT operand '{WrittenSource.Of(c)}' is a numeric literal; each INSPECT literal "
            + ctx.Edition.Edition.Cite("must be a nonnumeric literal", "shall be an alphanumeric, boolean, or national literal",
                y2002: "shall be an alphanumeric, boolean, or national literal", y2014: "shall be an alphanumeric, boolean, or national literal")
            + $" ({EditionInfo.Designated(InspectLiteralRule)})",
            $"INSPECT operand '{WrittenSource.Of(c)}' ({EditionInfo.Designated(InspectLiteralRule)})"), false);
    }
}
