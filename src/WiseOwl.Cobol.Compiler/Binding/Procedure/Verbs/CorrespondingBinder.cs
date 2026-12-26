// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The MOVE/ADD/SUBTRACT CORRESPONDING binder (P7 Step 10e — a real collaborator over
/// <see cref="BinderContext"/>): the ONE <c>_corrCounter</c> owner — hoist-local numbering spans all three
/// verbs' statements of the unit, so exactly ONE instance exists per unit (the byte-exact-snapshot hazard
/// the census flagged). The four bound types stayed in <c>Binding/Bound/BoundCorresponding.cs</c>.</summary>
internal sealed class CorrespondingBinder(BinderContext ctx, StatementBindContext host)
{
    private readonly CorrespondingRules _rules = new(ctx.Edition);

    private int _corrCounter;   // the statement ordinal of its two anchor locals (StatementLocalRole.Corresponding*Anchor)

    /// <summary>Bind <c>ADD {CORRESPONDING|CORR} id-4 TO id-5 [ROUNDED] [ON SIZE ERROR …] [END-ADD]</c>
    /// (ISO §2023:14.9.2.2 Format 3; SR5 — CORR and CORRESPONDING are equivalent, BOTH tokens tested). The one
    /// rounded-phrase follows the receiving group and applies to every implied statement; <c>ROUNDED MODE IS</c>
    /// is edition-gated inside <c>RoundingOf</c> (2014+, §2023:14.7.4). Reached from <see cref="ArithmeticBinder.BindAdd"/> when
    /// the operand-list alternative is absent — i.e. exactly the Format-3 parse.</summary>
    public BoundStatement BindAddCorresponding(Core.AddStatementContext add) =>
        add.CORRESPONDING() is not null || add.CORR() is not null
            ? Bind(CorrVerb.Add, add.sendingIdentifier(), add.receivingIdentifier(), host.Resultant.RoundingOf(add.roundedPhrase()),
                add.roundedPhrase() is not null, host.Statements.BindSizeError(add.conditionalPhrases()))
            : BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "ADD: the statement matches no ADD format (ISO §2023:14.9.2.2)");

    /// <summary>Bind <c>SUBTRACT {CORRESPONDING|CORR} id-4 FROM id-5 [ROUNDED] [ON SIZE ERROR …] [END-SUBTRACT]</c>
    /// (ISO §2023:14.9.44.2 Format 3; SR5 — CORR ≡ CORRESPONDING).</summary>
    public BoundStatement BindSubtractCorresponding(Core.SubtractStatementContext sub) =>
        sub.CORRESPONDING() is not null || sub.CORR() is not null
            ? Bind(CorrVerb.Subtract, sub.sendingIdentifier(), sub.receivingIdentifier(), host.Resultant.RoundingOf(sub.roundedPhrase()),
                sub.roundedPhrase() is not null, host.Statements.BindSizeError(sub.conditionalPhrases()))
            : BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "SUBTRACT: the statement matches no SUBTRACT format (ISO §2023:14.9.44.2)");

    /// <summary>
    /// Bind a CORRESPONDING statement (ISO §2023:14.7.6): resolve both group operands ONCE, hoist their anchors (item
    /// identification at statement start), compute the corresponding pairs at BIND time, and expand to a
    /// <see cref="BoundCorresponding"/> the backend renders as the per-pair implied statements (MOVE GR11 §2023:14.9.25.4 /
    /// ADD GR5 §2023:14.9.2.4 / SUBTRACT GR5 §2023:14.9.44.4 — "the same as if the user had referred to each pair … in
    /// separate statements"). The entire Format-2/Format-3 surface is COBOL-85 (no edition gate on the forms
    /// themselves).
    /// <para>⛔ THE "NO REPRESENTATION IN THIS DATA MODEL YET" CLAIM THAT STOOD HERE WAS FALSE.
    /// It covered the SR6/SR12 operand categories AND "the rule-4 object/pointer/message-tag exclusion classes",
    /// and the model carries all of them: <see cref="GroupUsage"/> for bit and national groups,
    /// <see cref="StrongTypeModel"/> and <see cref="VariableLengthCompatibility"/> for the other two kinds, and
    /// <see cref="PicCategory"/>'s Pointer / ProgramPointer / FunctionPointer / ObjectReference members plus
    /// <c>Usage.MessageTag</c> for rule 4's classes. Rule 4's class leg is now in <see cref="CorrEligible"/>; the
    /// SR6/SR12 operand-kind screen is <c>CorrespondingRules.CheckCorrespondingGroupOperand</c>.</para>
    /// </summary>
    public BoundStatement Bind(
        CorrVerb verb, Core.SendingIdentifierContext? sending, Core.ReceivingIdentifierContext? receiving,
        CobolRounding rounding, bool rounded, SizeErrorPhrase? sizeErr)
    {
        // ⛔ EACH VERB ASKS ITS OWN RULE, NOT A SHARED APPROXIMATION. What stood here was a
        // verb-NAME switch here and a CLAUSE-STRING switch below, so the three rules differed only in the
        // citation the message printed while the predicate — a boolean `IsGroup` — was the intersection of none
        // of them: it admitted a GROUP-USAGE BIT group to ADD and SUBTRACT, whose SR6 names four group kinds and
        // not that one. The row carries the verb's spelling AND the clause AND the admitted kind set AND whether
        // the rule's text names level-66, so the three cannot drift apart again.
        CorrespondingOperandRule rule = verb switch
        {
            CorrVerb.Move => CorrespondingOperandRule.Move,
            CorrVerb.Add => CorrespondingOperandRule.Add,
            _ => CorrespondingOperandRule.Subtract,
        };
        string verbName = rule.Verb;
        if (sending is null || receiving is null)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, $"{verbName} CORRESPONDING: its general format prints exactly two group "
                + "operands, the sending group and the receiving group");
        // ⛔ WHEN THE GROUP OPERANDS ARE IDENTIFIED IS AN EDITION RULE, AND A VERB RULE BELOW 2002.
        // §1985:VI.6.19.4 GR1 makes MOVE CORRESPONDING "the same as if the user had referred to each pair of
        // corresponding identifiers in separate MOVE statements", and GR2 evaluates "Any length evaluation or subscripting
        // associated with identifier-2 ... immediately before the data is moved to the respective data item", so at 85 each MOVE
        // pair identifies the groups afresh. ADD and SUBTRACT CORRESPONDING state no exception, so the general sentence of
        // §1985:IV.4.3.8 as amended governs them: "any subscripting and reference modification are evaluated only once as the
        // first operation of the execution of that statement" (docs/conformance/3/D-CORR85.md). From 2002 every verb is
        // identified once, at the start (§2023:14.9.25.4 GR11, §2023:14.7.6).
        bool perPair = verb is CorrVerb.Move && !DialectBehaviors.IsActive(DialectBehavior.CorrespondingMoveIdentifiesOnce, ctx.Edition.DialectLevel);
        var identificationMark = host.Window.Mark;
        // Both groups are identified once, left to right (§2023:14.7.6, §2023:14.6.4 GR7); the values of their items are read by the pairs.
        var order = host.OperandOrder.Operands();
        Place? src;
        BoundStatement? refusal = null;   // a refused operand refuses the statement, after the other one is judged
        using var atSending = ctx.Edition.At(sending);
        if (host.SendingId.Temporary(sending, $"{verbName} CORRESPONDING") is { } computed)
        {
            // An identifier that references a temporary item: a function's or a method's result is the group when its RETURNING item is
            // one (§2023:8.4.3.2.4 GR1), evaluated once, at the start of the statement (§2023:14.7.6). An operand with no item is an
            // intrinsic function's value or a counter register, both elementary; the item of an address-identifier, an object-view or
            // SELF is elementary too, and the group screen below refuses it as it refuses a declared one.
            if (computed is not BoundFieldOperand { Place: var temporary })
            {
                if (computed is not BoundOperandError)
                    _rules.ReportElementaryCorrespondingOperand(WrittenSource.Of(sending), rule);
                return BoundRejected.Reported(ctx.Edition);
            }
            src = temporary;
        }
        else
        {
            if (host.Operand.ResolveSending(sending.dataReference()) is var srcR && (src = srcR.Place) is null)
                refusal = srcR.Refusal(ctx.Edition);
        }
        if (src is not null) order.Identified(identificationMark, src);
        using var atReceiving = ctx.Edition.At(receiving);
        var dst = order.Receiving(() => host.Receiving.ResolveReceiving(receiving));
        if (dst is null) refusal ??= BoundRejected.Reported(ctx.Edition);   // the receiving chokepoint reported it — not a deferral
        // ⛔ BOTH OPERANDS SHALL BE GROUP ITEMS, AND THAT IS A SYNTAX RULE, SO IT IS DECIDED AT BIND TIME
        // (row SR-14.9.2.3-6). MOVE §2023:14.9.25.3 SR12 — "Identifier-3 and identifier-4 shall
        // specify group data items and shall not be reference-modified" — and ADD §2023:14.9.2.3 SR6 / SUBTRACT
        // §2023:14.9.44.3 SR6 — "Identifier-4 and identifier-5 shall be alphanumeric group items, national group
        // items, variable-length groups, or strongly-typed group items and shall not be described with
        // level-number 66". The refusal is a compile-time diagnostic, as ISO §2023:4.2.2 ¶2 requires a compile-time
        // mechanism: a BoundUnsupported would let `ADD CORR ELEM TO GRP` compile clean and throw
        // NotImplementedCobolFeatureException only if the statement was reached.
        // ⛔ A LEVEL-66 ENTRY IS NOT A GROUP HERE. A RENAMES entry does not "already fail the resolves above":
        // RenamesEntryBinder.BindRenames builds it with Pic null and
        // no Children into `_lastRoot.Renames66`, so DataItem.IsGroup is false for it and it lands in the
        // elementary-operand arm — which would reject it for a reason the rule does not give. SR6 excludes it BY NAME, and
        // CorrespondingRules says so. MOVE's SR12 names no level number, and a THROUGH alias IS an
        // alphanumeric group item (§2023:13.18.45.4 GR2), so it is admitted there and its members are
        // the elementary items GR2 says it includes (CorrMembers).
        // ⛔ SR12's SECOND HALF IS CHECKED, NOT ASSUMED. Its "not reference-modified" half does not hold
        // structurally: reference modification does not resolve only over
        // elementary character items — a group item IS reference-modifiable and has its own
        // golden (conformance-suite/cases/8.4.3.3-Reference-modification/pb70_group_reference_modification.cob). Unchecked,
        // the shape would be refused only by an accident of CorrOperand.Create's default arm, under a storage-shape
        // message naming neither the rule nor reference modification — and, since that factory switches on
        // Place.Undecorated, not refused at all, so `MOVE CORRESPONDING
        // G1(1:3) TO G2` would move the WHOLE group with the modifier silently discarded. The screen below reads the
        // PLACE, decorations intact, which is the only level at which a reference modifier is visible.
        // Both operands are screened before the verdict — a statement with two bad operands reports two
        // diagnostics, not the first one only (a short-circuit here would hide the second).
        bool srcOk = src is not null && _rules.CheckCorrespondingGroupOperand(src, WrittenSource.Of(sending), rule);
        bool dstOk = dst is not null && _rules.CheckCorrespondingGroupOperand(dst, WrittenSource.Of(receiving), rule);
        if (refusal is not null) return refusal;
        if (src is null || dst is null || !srcOk || !dstOk) return BoundRejected.Reported(ctx.Edition);

        // A per-pair MOVE re-runs the identification steps the two group operands registered while they resolved (a subscript
        // the direct walk cannot read, here a data-name in a redefined record, becomes a statement pre-op that stores a
        // temporary): they are taken off the statement's queue, so they do not run once before the first pair,
        // and run again before EACH pair (BoundCorresponding.PairIdentification).
        IReadOnlyList<BoundStatement> pairIdentification = (perPair ? host.Window.TakeOperandSteps(identificationMark) : null) ?? [];
        // From 2002, and for ADD and SUBTRACT at 85, "all item identification for the data items participating" is done once, before the first
        // pair (§2023:14.7.6). A member group is anchored by CorrOperand's alias of its storage; a group in a dynamic-capacity table or in a
        // redefined area has no storage to alias, so its subscripts are evaluated here and every pair names the same occurrence.
        if (!perPair)
        {
            order.Settle();
            var identification = new OperandIdentification(ctx.Data);
            if (src.Undecorated is DynTablePlace or RedefViewPlace) src = identification.Identify(src);
            if (dst.Undecorated is DynTablePlace or RedefViewPlace) dst = identification.Identify(dst);
            identification.Queue();
        }
        int id = _corrCounter++;
        var hoists = new List<CorrespondingHoist>();
        if (CorrOperand.Create(src, new StatementLocal(StatementLocalRole.CorrespondingSendingAnchor, id), hoists, ctx.Refs, perPair) is not { } srcAcc
            || CorrOperand.Create(dst, new StatementLocal(StatementLocalRole.CorrespondingReceivingAnchor, id), hoists, ctx.Refs, perPair) is not { } dstAcc)
            return new BoundUnsupported($"{verbName} CORRESPONDING group operand storage shape "
                + $"('{src.Item.DisplayName}' / '{dst.Item.DisplayName}' is not a storage form a pair item can be reached in)");

        var pairs = new List<CorrespondingPair>();
        if (CorrMatch(verb, verbName, src.Item, dst.Item, srcAcc, dstAcc, [], [], pairs, rounding, rounded) is { } fail)
            return new BoundUnsupported(fail);
        ctx.Data.State.ResolvedOperands.RecordPairs((Antlr4.Runtime.ParserRuleContext)sending.Parent,
            [.. pairs.Select(pair => new OperandPair(new BoundFieldOperand(pair.Source), pair.Target))]);
        // Zero pairs is a legal EMPTY implied set (§2023:14.7.6 selects none silently): MOVE does nothing; an arithmetic
        // statement raises no size error, so a NOT ON SIZE ERROR phrase still runs (§2023:14.7.5 rule 3).
        return new BoundCorresponding(verb, hoists, pairs, rounding, rounded, sizeErr, src, dst) { PairIdentification = pairIdentification };
    }

    /// <summary>
    /// The pair matcher (ISO §2023:14.7.6, one source level per call): index D2's ELIGIBLE members by name
    /// (<see cref="CorrMembers"/>: the children, and the items under a nameless group, which no qualifier separates
    /// from this level), iterate D1's members in DECLARATION order (the implied-statement execution order), and for
    /// each name present and unique on BOTH sides descend matched group×group levels (rule 1 — identical relative
    /// qualification paths) or yield the pair, filtered per verb (rule 2 move-validity / rule 3 both-numeric). Rule 5
    /// holds by construction: the recursion never descends into an ineligible (OCCURS/REDEFINES) child, and
    /// <see cref="CorrMembers"/> never walks through a FILLER group carrying either clause. Returns a loud-failure
    /// reason for an unreachable storage shape, else <see langword="null"/>.
    /// </summary>
    private string? CorrMatch(CorrVerb verb, string verbName, DataItem src, DataItem dst,
        CorrOperand srcAcc, CorrOperand dstAcc, List<DataItem> sChain, List<DataItem> dChain,
        List<CorrespondingPair> pairs, CobolRounding rounding, bool rounded)
    {
        var dstByName = new CorrespondingMembers<CorrMember>(CorrMembers(dst), d => d.Item);
        // Rule 6 is SYMMETRIC ("the name … is unique after application of the implied qualifiers"): a duplicated
        // name on EITHER side makes the implied qualified reference ambiguous — excluded, not an error. The count is
        // over EVERY namesake the qualified reference could identify, not over the rule-1/4/5
        // eligible set: an OCCURS / REDEFINES / class-excluded twin still defeats uniqueness, because the rule's
        // subject is the eligible item and its predicate is the uniqueness of that item's NAME.
        List<CorrMember> srcMembers = CorrMembers(src);
        var srcCount = NamesakeCounts(src);
        var dstCount = NamesakeCounts(dst);

        foreach (var sm in srcMembers)
        {
            DataItem s = sm.Item;
            if (srcCount.Of(s) > 1) continue;                                  // rule 6, source side
            if (dstByName.NamedAs(s) is not { } cands) continue;               // rule 1: no same-named target
            if (dstCount.Of(s) > 1) continue;                                  // rule 6, target side
            CorrMember dm = cands[0];
            DataItem d = dm.Item;

            // A group × group namesake pair DESCENDS, and that is true of a bit group and a national group too:
            // NOTE 5 under §2023:14.9.25.4 GR11 — "For purposes of MOVE CORRESPONDING, bit group items and national
            // group items are processed as group items, rather than as elementary items" — which is the one
            // place the MOVE statement does NOT treat them as the elementary items §2023:14.9.25.4 GR4 makes them.
            if (s.IsGroup && d.IsGroup)
            {
                sm.EnterOn(sChain); dm.EnterOn(dChain);
                string? fail = CorrMatch(verb, verbName, s, d, srcAcc, dstAcc, sChain, dChain, pairs, rounding, rounded);
                sm.LeaveOn(sChain); dm.LeaveOn(dChain);
                if (fail is not null) return fail;
                continue;
            }
            if (verb is CorrVerb.Move)
            {
                // Rule 2: at least one elementary (guaranteed — not both groups) AND the move valid per the MOVE
                // rules; an invalid combination means the pair simply does NOT correspond (silent skip, never an
                // error). The question goes to the ONE Table 16 — see CorrRule2MoveValid, which is a delegation.
                if (!CorrRule2MoveValid(s, d, ctx.Edition.Edition)) continue;
            }
            // Rule 3: BOTH shall be numeric data items — a group never is (its §2023:8.5.2.1 class is alphanumeric,
            // boolean, national or its type-name) and numeric-edited is
            // category numeric-edited (§2023:8.4.2), so only elementary-numeric × elementary-numeric qualifies; every
            // other namesake silently does not correspond. (The legacy matcher lacked this filter; spec governs.)
            else if (s.Pic?.Category is not PicCategory.Numeric || d.Pic?.Category is not PicCategory.Numeric)
                continue;

            sm.EnterOn(sChain); dm.EnterOn(dChain);
            Place? sp = srcAcc.ChildPlace(sChain);
            Place? dp = dstAcc.ChildPlace(dChain);
            sm.LeaveOn(sChain); dm.LeaveOn(dChain);
            if (sp is null || dp is null)
                return $"{verbName} CORRESPONDING pair '{s.DisplayName}' (the pair item's storage is not "
                    + "reachable from the group operand's cursor)";
            // The per-edition composite of operands is per PAIR — §2023:14.9.2.3 SR1c / §2023:14.9.44.3 SR1c: "the two
            // corresponding operands for each separate pair".
            // Each pair is a separate ADD or SUBTRACT statement (§2023:14.9.2.4 GR5), so its own two items put its arithmetic in force
            // (§2002:8.8.1.3), whatever the other pairs' do.
            bool? native = verb is not CorrVerb.Move && ctx.ArithmeticIsStandard
                ? NativeArithmeticOperations.PairUsesNativeArithmetic(s, d) : null;
            using var arithmetic = native is { } ofThePair ? ctx.InOperationArithmetic(ofThePair) : (Scoped<bool>.RestoreScope?)null;
            if (verb is not CorrVerb.Move)
                ctx.Composite.CheckComposite(verbName, [new BoundNumRef(sp)], [new Receiver(dp, rounding, rounded)]);
            // MOVE CORRESPONDING's implied MOVE is BOUND here, with the pair — §2023:14.9.25.4 GR11
            // makes it "the same as if the user had referred to each pair … in separate MOVE statements".
            pairs.Add(new CorrespondingPair(sp, dp)
            {
                NativeArithmeticOperation = native,
                Move = verb is CorrVerb.Move
                    ? host.Move.BindMoveOf(new BoundFieldOperand(sp), [dp], ImplicitMovePhrase.MoveCorresponding)
                    : null,
            });
        }
        return null;
    }

    /// <summary>One data item "in" one level of a CORRESPONDING operand (<see cref="CorrMembers"/>) and the entries
    /// that lead to it from that level: the nameless (FILLER) groups it stands under, then the item itself. The
    /// steps are what the pair's storage path walks (<see cref="CorrOperand.ChildPlace"/>, one struct member per
    /// step); the qualification the match compares is the item's NAME alone, because a FILLER group is no
    /// qualifier.</summary>
    private readonly record struct CorrMember(DataItem Item, DataItem[] Steps)
    {
        /// <summary>Extend a relative chain by this member's steps (descending into it, or naming it as a pair).</summary>
        public void EnterOn(List<DataItem> chain) => chain.AddRange(Steps);

        /// <summary>Undo <see cref="EnterOn"/>.</summary>
        public void LeaveOn(List<DataItem> chain) => chain.RemoveRange(chain.Count - Steps.Length, Steps.Length);
    }

    /// <summary>⛔ THE DATA ITEMS "IN" ONE LEVEL OF A CORRESPONDING OPERAND, rule 1/4/5-eligible, in declaration
    /// order — the ONE place the matcher asks, so both operands (D1 AND D2) answer the same way.
    /// For an ordinary group they are its eligible subordinate entries, and the eligible entries of every
    /// nameless group subordinate to it, which stand at this level (below). For a level-66 THROUGH alias —
    /// §2023:13.18.45.4 GR2, "data-name-1 defines an alphanumeric group item that includes all elementary items
    /// starting with data-name-2 … and concluding with data-name-3" — they are those ELEMENTARY items
    /// (<see cref="RenamesInfo.IncludedElementaryItems"/>).
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md §3 D-CORRFILLER): A FILLER GROUP IS WALKED THROUGH,
    /// NOT CUT OFF. §2023:14.7.6 GR1 asks of the two data items themselves that they "are not implicitly or explicitly
    /// described with the keyword FILLER and have the same data-name and the same qualifiers, if any, up to, but not
    /// including, D1 and D2", and §2023:8.4.2.2.1 defines the qualifiers as "superordinate names from the hierarchy to
    /// which a user-defined name belongs". A FILLER group has no name to be one (§2023:13.18.20.4: "Under no circumstances
    /// shall a FILLER item be referred to explicitly"), so an item under it has exactly the qualifiers it would have
    /// beside it, and corresponds with a namesake standing there on the other side. Rule 5 is where the standard
    /// names the intermediate groups whose subordinates are excluded — "when the group item contains an OCCURS or
    /// REDEFINES clause" — and a FILLER group carrying one of those is cut off by it, like any other. Excluding
    /// every FILLER group's whole subtree on "the legacy/NIST-proven reading" would follow an oracle and not the rule;
    /// <c>ADD CORRESPONDING</c> would silently skip such an item. The rule-6 universe
    /// (<see cref="NamesakeCounts"/>) stands FILLER subordinates at this level, so the two agree.</para>
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md §3 D-CORR66): §2023:14.7.6 GR1 compares "the same
    /// qualifiers, if any, up to, but not including, D1 and D2", and an alias is in no included item's
    /// qualifier chain — the items are subordinate to the renamed RECORD, not to the alias. Read with GR2's own
    /// wording, the alias includes elementary items and no groups, so each included item stands directly in D1
    /// with NO qualifier between it and D1: it corresponds by data-name alone with an item at the first level of
    /// the other operand, and a name included twice falls to rule 6. Rejected: reading the record's intermediate
    /// groups inside the window as qualifiers — GR2 does not include them in the alias. Rules 4 and 5 still apply,
    /// to the included item and to every group between it and the window's enclosing group (the lowest group
    /// containing both endpoints): an item under an OCCURS or a REDEFINES entry inside the window is excluded
    /// exactly as it would be under a group subordinate to D1.</para></summary>
    private static List<CorrMember> CorrMembers(DataItem group)
    {
        var members = new List<CorrMember>();
        if (group.Renames is not { IsAlias: false } ren)
        {
            Walk(group.Children, []);
            return members;
        }
        DataItem? enclosing = EnclosingGroup(ren);
        foreach (var e in ren.IncludedElementaryItems)
        {
            if (!CorrEligible(e)) continue;
            bool excluded = false;
            for (DataItem? a = e.Parent; a is not null && !ReferenceEquals(a, enclosing); a = a.Parent)
                if (RuleFiveExcludesSubordinates(a)) { excluded = true; break; }
            if (!excluded) members.Add(new CorrMember(e, [e]));
        }
        return members;

        void Walk(IEnumerable<DataItem> items, DataItem[] via)
        {
            foreach (var item in items)
            {
                if (item.CobolName is null && item.IsGroup)
                {
                    if (!RuleFiveExcludesSubordinates(item)) Walk(item.Children, [.. via, item]);
                }
                else if (CorrEligible(item)) members.Add(new CorrMember(item, [.. via, item]));
            }
        }
    }

    /// <summary>§2023:14.7.6 GR5 — "Neither data item is subordinate to a group item that is subordinate to D1 or D2
    /// when the group item contains an OCCURS or REDEFINES clause" — asked of one intermediate group: ANY OCCURS
    /// (fixed or a Format-4 dynamic table, D9) or a REDEFINES. The matcher never descends into such a group (it fails
    /// <see cref="CorrEligible"/>); this is the same question for the groups it walks THROUGH rather than into: a
    /// FILLER group, and the groups inside a THROUGH alias's window.</summary>
    private static bool RuleFiveExcludesSubordinates(DataItem group) =>
        group.IsTable || group.RedefinesTargetName is not null;

    /// <summary>⛔ THE RULE-6 UNIVERSE (§2023:14.7.6 GR6): how many data items answer to each name
    /// AT THIS QUALIFICATION LEVEL of one CORRESPONDING operand — every subordinate item named so, ELIGIBLE OR NOT
    /// (an OCCURS or REDEFINES entry, a level-66 alias), because "DU OF G1" identifies each of them. A nameless
    /// group (FILLER) contributes no qualifier, so its subordinates stand at THIS level too and are counted; a
    /// named group is a qualifier of its own subordinates, which therefore stand one level down. A THROUGH alias
    /// counts its included elementary items, the same universe <see cref="CorrMembers"/> filters. ONE reader for both
    /// operands, so the two sides of the rule answer alike.</summary>
    private static NamesakeCounts NamesakeCounts(DataItem group)
    {
        var counts = new NamesakeCounts();
        void Count(IEnumerable<DataItem> items)
        {
            foreach (var item in items)
            {
                if (!(item.IsGroup || item.IsElementary || item.Renames is not null)) continue;   // not a data item
                if (item.CobolName is { } name) counts.Count(name);
                else Count(item.Children);   // FILLER: no qualifier — its subordinates stand at this level
            }
        }
        Count(group.Renames is { IsAlias: false } ren ? ren.IncludedElementaryItems : group.Children);
        return counts;
    }

    /// <summary>The lowest group containing both of a THROUGH alias's endpoints — the groups strictly below it
    /// are the ones the window spans, so they are the ones rule 5 is asked of (see <see cref="CorrMembers"/>).</summary>
    private static DataItem? EnclosingGroup(RenamesInfo ren)
    {
        if (ren.From is not { } from || ren.Thru is not { } thru) return null;
        var ancestors = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        for (DataItem? a = from.Parent; a is not null; a = a.Parent) ancestors.Add(a);
        for (DataItem? a = thru.Parent; a is not null; a = a.Parent)
            if (ancestors.Contains(a)) return a;
        return null;
    }

    /// <summary>A data item participates in correspondence matching unless excluded (ISO §2023:14.7.6): rule 1 — an item
    /// described with FILLER (a FILLER GROUP is no pair member either, but <see cref="CorrMembers"/> walks through it
    /// to the items it holds: no qualifier stands between them and this level); rule 4 — <i>"Neither data item
    /// contains an OCCURS, REDEFINES, or RENAMES clause or is of class index, message-tag, object, or pointer"</i>.
    /// Level-66 entries never join <see cref="DataItem.Children"/>, so rule 4's RENAMES leg is structural; the
    /// <see cref="DataItem.Renames"/> test is defensive.
    /// <para>⛔ RULE 4'S CLASS LEG IS THE WHOLE FOUR-CLASS SET, THROUGH THE ONE PREDICATE. What
    /// stood here was <c>Pic?.Usage is not Usage.Index</c> under a comment claiming "the 2002+/2014 exclusion
    /// classes (object, pointer, message-tag) have no representation in this data model yet" — a premise
    /// <see cref="PicInfo"/> contradicts (it carries Pointer / ProgramPointer / FunctionPointer /
    /// ObjectReference categories and a MessageTag usage). A POINTER namesake pair was excluded only by the
    /// ACCIDENT of the private Table-16 copy's <c>_ =&gt; false</c> default, measured: with that copy deleted and
    /// this leg absent, <c>MOVE CORRESPONDING</c> over two <c>TYPE PT</c> groups would have silently copied a
    /// pointer. <see cref="ItemCategory.IsIndexMessageTagObjectOrPointer"/> is §2023:13.16.3 SR24e's and
    /// §2023:13.18.60.3 SR11's population too — one class test, three rules.</para>
    /// <para>⛔ AND "IS IT A DATA ITEM AT ALL" IS SCREENED HERE, not inside the rule-2 filter.
    /// A PICTURE-less entry with no subordinates is neither elementary (§2023:8.5.1.3.1 — "The most basic
    /// subdivisions of a record, that is, those not further subdivided, are called elementary items") nor a group item — an
    /// error-recovery artifact (a refused MESSAGE-TAG or staged FUNCTION-POINTER entry, a picture-less
    /// <c>USAGE NATIONAL</c> awaiting COBOL0881) — and §2023:14.7.6 speaks only of "a data item in D1". Keeping it
    /// in a MOVE-validity filter would make the exclusion invisible to ADD and SUBTRACT CORRESPONDING, which would reach
    /// it only through rule 3's numeric test by luck of ordering.</para></summary>
    private static bool CorrEligible(DataItem item) =>
        item.CobolName is not null
        && (item.IsGroup || item.IsElementary)
        && !item.IsTable   // rule 4 — ANY OCCURS: fixed OR Format-4 DYNAMIC (Occurs is null for a dynamic table, D9)
        && item.RedefinesTargetName is null
        && item.Renames is null
        && !ItemCategory.IsIndexMessageTagObjectOrPointer(item);

    /// <summary>
    /// ⛔ ISO §2023:14.7.6 GR2's move-validity filter, WHICH IS NOT A RULE WRITTEN HERE — it is a DELEGATION, and
    /// must stay one. Rule 2 reads <i>"In a MOVE statement, at least one of the data items is an elementary data
    /// item and the resulting move is valid according to the rules for the MOVE statement"</i>, so the question
    /// belongs to <see cref="MoveTable16"/> — the ONE home of §2023:14.9.25.3 SR10, Table 16 — and asking it a second
    /// time here is how the two answers drift. The "at least one elementary" half is structural: the caller
    /// descends every group × group namesake pair (NOTE 5 under §2023:14.9.25.4 GR11) and only reaches this filter
    /// when one side is elementary.
    /// <para>⛔ THEY HAD DRIFTED, IN BOTH DIRECTIONS AT ONCE, WHICH IS WHY THIS IS ONE LINE.
    /// The private copy that stood here had no alphabetic row or column, no national and no boolean row (its
    /// sender switch ended <c>_ =&gt; false</c>), and a receiver axis that was ONE boolean folding National and
    /// Boolean receivers into Table 16's "Numeric, Numeric-edited" column. Five cells were measured wrong
    /// against the SAME compiler's direct-MOVE answer: <c>9(5)</c>→<c>A(5)</c>, <c>A(5)</c>→<c>9(5)</c> and
    /// <c>9(4)</c>→<c>1(4) BIT</c> were paired where Table 16 says No, and <c>N(3)</c>→<c>N(3)</c> and
    /// <c>1(4) BIT</c>→<c>1(4) BIT</c> were silently dropped where it says Yes.</para>
    /// <para>⚠ A REFUSAL IS A SILENT NON-SELECTION, NEVER A DIAGNOSTIC. §2023:14.7.6 defines which pairs CORRESPOND;
    /// a pair whose implied move would be invalid simply is not one, so the receiving item keeps its prior
    /// content and the direct-MOVE COBOL0819 must not fire from here. That is why this reads
    /// <see cref="MoveValidity.Table16Refusal"/>'s null-ness and discards its message.</para>
    /// <para>⚠ THE ≥2002 DE-EDITING GATE THE PRIVATE COPY CARRIED IS GONE, DELIBERATELY. It admitted a
    /// numeric-edited sender into a numeric receiver only at <c>--std</c> 2002 and above, with no citation and
    /// no row in <c>docs/VERSION_CHANGE_REFERENCE.md</c>, while the direct MOVE through this same table admits
    /// it at every edition. Two answers to one question is the defect; if the edition axis is real it belongs in
    /// <see cref="MoveTable16"/>, where BOTH askers would get it, behind a sourced VCR row.</para>
    /// <para>⛔ AND IT ASKS THE WHOLE QUESTION, NOT ONLY TABLE 16. Rule 2 says
    /// "the rules for the MOVE statement", and §2023:14.9.25.3 SR10 — the rule that routes to Table 16 — governs only
    /// <i>"all other cases not described in Syntax rules 8 and 9"</i>. Asking <see cref="MoveValidity.Table16Refusal"/>
    /// alone therefore skipped SR8 (a <c>BINARY-CHAR</c>/<c>-SHORT</c>/<c>-LONG</c>/<c>-DOUBLE</c> sender needs a
    /// numeric or numeric-edited receiver) and SR9 (a variable-length group operand needs a compatible group on
    /// the other side), both MEASURED wrong: <c>MOVE CORRESPONDING</c> over a <c>BINARY-LONG</c> K and a
    /// <c>PIC X(5)</c> K paired them and overwrote the receiver, while the written <c>MOVE K OF G1 TO K OF G2</c>
    /// was refused COBOL0819 by the same compiler; and a variable-length-group namesake paired with an
    /// elementary one reached the run time as a <c>NotImplementedCobolFeatureException</c>. Both are asked now
    /// through the ONE composite entry <see cref="MoveTable16.DataItemRefusal"/> — a single call, so the next
    /// MOVE syntax rule lands here without an edit.</para>
    /// </summary>
    private static bool CorrRule2MoveValid(DataItem src, DataItem dst, EditionInfo edition) =>
        MoveTable16.DataItemRefusal(src, dst, edition) is null;   // only the verdict is read: no reason is shown

    /// <summary>
    /// One resolved group operand of a CORRESPONDING statement and how its pair items are reached. What is CORRESPONDING's
    /// own is WHEN the group is identified: at 1985 a MOVE has no anchor (<c>perPair</c>: each pair's place carries the
    /// group's own subscripts, as a separate MOVE does, §1985:VI.6.19.4 GR1); elsewhere §2023:14.7.6 requires all item
    /// identification (including the group's subscripts) at statement START, so the group is anchored exactly once — a
    /// member-path group by a <c>ref var</c> local, hoisted lazily on first use so no unused local is emitted, and a REDEFINES view
    /// group or a group in a dynamic-capacity table by the statement's identification step, which leaves its place with no subscript
    /// left to evaluate. WHERE a pair item lives is not its own:
    /// the anchor is a <see cref="PlaceCursor"/> over the group — re-anchored on the hoisted local of a member group — and
    /// a pair item is that cursor walked down the relative chain, the ONE walk INITIALIZE, VALIDATE, the group MOVE and the
    /// strong-group comparison take, so a member path, a view's class-offset delta and its cell scope and component
    /// ordinal are read from one layout law. The chain never crosses an OCCURS level (rules 4/5 exclude
    /// them).
    /// </summary>
    private sealed class CorrOperand
    {
        private readonly Place _group;                  // the operand's storage form (undecorated)
        private readonly PlaceCursor? _anchor;          // a member or view group's cursor; null for an alias or DEBUG-ITEM group
        private readonly CorrespondingHoist? _hoist;    // the anchor's statement-start identification; null per pair (1985 MOVE)
        private readonly List<CorrespondingHoist> _hoists;
        private readonly ReferenceResolver _refs;
        private bool _hoisted;

        private CorrOperand(Place group, PlaceCursor? anchor, CorrespondingHoist? hoist, List<CorrespondingHoist> hoists, ReferenceResolver refs)
        {
            _group = group; _anchor = anchor; _hoist = hoist; _hoists = hoists; _refs = refs;
        }

        /// <summary>The operand over a resolved group place, or <see langword="null"/> for a storage shape no CORRESPONDING
        /// pair can be reached in (the caller fails loud — a genuine DEFERRAL: this factory is about storage forms a pair
        /// item can be reached in). A <see cref="RefModPlace"/> operand never arrives, because §2023:14.9.25.3 SR12's second
        /// half REFUSES it at bind in the syntax-rule catalog — not because
        /// a group "cannot" be reference-modified. It can, and this switch's <see cref="Place.Undecorated"/> would let
        /// it straight through.
        /// <para>⛔ THE SWITCH IS OVER THE STORAGE FORM, SO IT ASKS <see cref="Place.Undecorated"/>. An
        /// occurs-depending group operand resolves to an <c>OdoGroupPlace</c> WRAPPING the member place, and a decoration
        /// answers a question about the group's whole-group IMAGE EXTENT — a question CORRESPONDING never asks, because
        /// §2023:14.7.6 GR4 excludes every OCCURS item from correspondence, so the pairs are exactly the fixed members at
        /// their fixed offsets. Switching on the decorated place sent the operand to the default arm, and
        /// `SUBTRACT CORRESPONDING` over two occurs-depending groups — §2023:14.9.44.3 SR6 admits the kind by name —
        /// aborted the run unit.</para></summary>
        public static CorrOperand? Create(Place group, MethodLocal local, List<CorrespondingHoist> hoists, ReferenceResolver refs, bool perPair)
            => group.Undecorated switch
            {
                MemberPlace m => perPair
                    ? new CorrOperand(m, PlaceCursor.Over(m), hoist: null, hoists, refs)
                    // The anchor is the group's `ref var` local: a pair's path is the member path off it.
                    : new CorrOperand(m, PlaceCursor.Over(new MemberPlace(new AccessPath([LocalRootSegment.ForElement(local, m.MemberItem)]), m.MemberItem)),
                        new CorrespondingHoist(local, m), hoists, refs),
                // The group's window: every pair's window is a displacement from its offset (ISO §2023:13.18.44 — a redefined table lays its
                // occurrences end-to-end in the one backing).
                RedefViewPlace v => new CorrOperand(v, ViewCursor.Over(v), hoist: null, hoists, refs),
                // An element of a dynamic-capacity table, or a group inside one: every pair goes through the table's own accessors, a sending one within the
                // current capacity (§2023:8.5.1.9.2) and a receiving one creating the element (§2023:8.5.1.9.3), as the pair's separate statement would. An
                // alias of the element would be neither, and a pair that raises the capacity may move the elements' storage.
                DynTablePlace d => new CorrOperand(d, PlaceCursor.Over(d), hoist: null, hoists, refs),
                // A level-66 THROUGH alias: its members are the elementary items §2023:13.18.45.4 GR2
                // says it includes, none subject to an OCCURS clause (§2023:13.18.45.3 SR3 keeps both endpoints out of
                // one, and CorrMembers excludes an item under an OCCURS inside the window), so each is identified
                // by its own unsubscripted reference — there is nothing to anchor at statement start.
                RenamesPlace n => new CorrOperand(n, anchor: null, hoist: null, hoists, refs),
                // The X3.23-1985 DEBUG-ITEM group: a VIEW over the program instance's register, whose
                // members are the entries X3.23-1985 USE FOR DEBUGGING general rule 10 lists, each reached as the register
                // member that entry is, not as a struct member path, and with nothing to anchor at statement start.
                DebugRegisterPlace { Member: DebugRegisterMember.Item } d => new CorrOperand(d, anchor: null, hoist: null, hoists, refs),
                _ => null,
            };

        /// <summary>The pair item's <see cref="Place"/> for the relative <paramref name="chain"/> (group-exclusive,
        /// pair item last), or <see langword="null"/> for an unreachable shape (the caller fails loud).</summary>
        public Place? ChildPlace(IReadOnlyList<DataItem> chain)
        {
            DataItem leaf = chain[^1];
            switch (_group)
            {
                // An alias member is ELEMENTARY (GR2 includes no groups), so its chain is the member alone.
                case RenamesPlace:
                    return chain.Count == 1 ? _refs.Places.ResolveItem(leaf) : null;
                // The DEBUG-ITEM entries are elementary and direct (general rule 10 has no subordinate group).
                case DebugRegisterPlace:
                    return chain.Count == 1 ? _refs.DebugRegisterPlaceOf(leaf) : null;
            }
            PlaceCursor? at = _anchor;
            foreach (var step in chain) at = at?.Child(step);
            // A pair item is an operand of the implied statement: a group holding an occurs-depending table is read and written at its current
            // length, as a reference the program wrote would be (§2023:14.7.6 rule 4 excludes only an item whose own entry has an OCCURS clause).
            if (at is null || _refs.Places.AsOperand(at.ToPlace()) is not { } place) return null;
            if (_hoist is { } hoist && !_hoisted)
            {
                _hoists.Add(hoist);
                _hoisted = true;
            }
            return place;
        }
    }
}
