// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>EVALUATE's selection subjects:
/// one <see cref="SubjectSlot"/> per subject for the whole statement, its bare-operand resolution, its assigned value or
/// truth value (§2023:14.9.13.4 GR3) and its Table 15 column before §2023:14.9.13.3 SR6. The pairing with a WHEN
/// phrase's objects is <see cref="WhenPhraseBinder"/>'s, which reads a subject only through its slot.</summary>
internal sealed class EvaluateSubjectBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind the statement's selection subjects: one slot each, every slot's value (and a condition-1 subject's
    /// truth value) bound before any WHEN arm binds.</summary>
    public SubjectSlot[] Bind(Core.EvaluateStatementContext ev)
    {
        var subjects = ev.evaluateSubject();
        // One slot per selection subject, for the whole statement (ISO §2023:14.9.13.4 GR3): "At the
        // beginning of the execution of the EVALUATE statement, each selection subject is evaluated and assigned
        // a value, a range of values, or a truth value". A subject re-BOUND inside BindWhenItem would be bound
        // per selection pair, and therefore per WHEN, so the subject expression would be emitted once per relational
        // use, twice for a THRU arm. A slot binds it once and every pair reads the same node.
        var slots = new SubjectSlot[subjects.Length];
        var usages = SubjectUsages(ev, subjects);
        for (int i = 0; i < subjects.Length; i++) slots[i] = new SubjectSlot(this, subjects[i], usages[i]);
        // GR3 is an obligation of the statement, not of whichever arm happens to READ the subject.
        // "At the beginning of the execution of the EVALUATE statement, each selection subject is
        // evaluated and assigned a value, a range of values, or a truth value" (ISO §2023:14.9.13.4 GR3). Slots
        // bound lazily, from inside the pair binder, would leave a statement no arm reads the subject in never
        // evaluating it: `WHEN ANY` against every subject, and an
        // EVALUATE whose only clause is WHEN OTHER, would compile the subject away entirely, so an
        // undefined selection subject would lose its COBOL1639 (§2023:8.4.2.1), `EVALUATE R (9)` over `OCCURS 3` would lose
        // EC-BOUND-SUBSCRIPT, and `EVALUATE A / B` with B = 0 would lose EC-SIZE-ZERO-DIVIDE, all three fatal on the
        // identical program with one dead WHEN arm added. Touching every slot here, before any arm binds, both
        // resolves the operand and (through SubjectUsage.NeedsIntermediate, which is true for every shape but
        // "one use, in the first arm, read before any other pair can end that arm") registers the evaluation as the statement's PRE-op, which is the
        // generated-code position of "the beginning of the execution".
        // And the same for a truth value: a subject that is condition-1 by its form
        // (a written condition, or a bare level-88 / switch-status condition-name) is assigned its truth value here,
        // once, before any arm binds (GR3 e). SR6 b)'s one-boolean-character boolean subject is condition-1 only
        // for a TRUE/FALSE pairing (a per-WHEN reclassification), so its truth value binds on first demand.
        // The subjects are evaluated left to right (§2023:14.6.4 GR7): a property's GET runs ahead of every pre-op, so one that a subject
        // after the first makes takes its subject's own place among them (OperandOrder.Sequence.Bound).
        int first = ctx.Data.Procedure.PendingPreOps.Mark();
        for (int i = 0; i < slots.Length; i++)
        {
            var slot = slots[i];
            slot.PlacesGetsFrom = i > 0 ? host.Window.Mark : null;
            _ = slot.Value;
            if (slot.IsCondition1ByForm) _ = slot.Truth;
            slot.PlacesGetsFrom = null;
        }
        if (slots.Length > 1) OperatorsAfterOperands(first);
        return slots;
    }

    /// <summary>The selection subjects are evaluated together, "at the beginning of the execution of the EVALUATE statement" (§2023:14.9.13.4 GR3): the operands of every
    /// subject, from left to right, and then the operators of each, so <c>EVALUATE 1 / Z ALSO T (I)</c> is ended by the subscript. The pre-ops from
    /// <paramref name="first"/> on that hold the value of an arithmetic expression keep the evaluation of its operands and have its operators after the last subject's
    /// operands. Only a compilation group that checks a condition of an operand can tell.</summary>
    private void OperatorsAfterOperands(int first)
    {
        var pending = ctx.Data.Procedure.PendingPreOps;
        if (!ctx.Data.OperandChecking) return;
        var operators = new List<BoundStatement>();
        pending.Change(first, pending.Mark() - first, step =>
        {
            if (step is not BoundHoldValue { Held.Source: BoundBinary or BoundPower or BoundNegate } hold) return step;
            operators.Add(hold with { Part = HoldPart.Operators });
            return hold with { Part = HoldPart.Operands };
        });
        pending.AddRange(operators);
    }

    /// <summary>The subject's Table-15 column before SR6, or null when the shape cannot be named with
    /// certainty. The two subject-only forms are grammatical (TRUE/FALSE, and a written condition, condition-1
    /// per §2023:14.9.13.4 GR3e); everything else is the shared bare-operand classification.</summary>
    private EvaluateSubjectOperand? SubjectKind(Core.EvaluateSubjectContext subject, in BareOperandAnalysis bare)
    {
        if (subject.booleanLiteral() is not null) return EvaluateSubjectOperand.TrueOrFalse;
        if (subject.condition() is not null) return EvaluateSubjectOperand.Condition;  // EVALUATE X > 1, NOT BW, X NUMERIC
        // An address-identifier is identifier-1 (§2023:8.4.3.1.2 Format 9): Table 15's Identifier column.
        if (subject.addressIdentifier() is not null) return EvaluateSubjectOperand.Identifier;
        // §2023:14.9.13.2's boolean-expression-1 (Table 15's Boolean-expression column) before SR6 reclassifies it by its
        // result length.
        if (BooleanOperatorBearing(subject) is not null)
            return EvaluateOperandCombinations.AsSubjectOperand(EvaluateObjectOperand.BooleanExpression);
        if (BareOperand(subject) is not { } vo) return null;
        return EvaluateOperands.BareOperandKind(host, subject, vo, bare) is { } row ? EvaluateOperandCombinations.AsSubjectOperand(row) : null;
    }

    /// <summary>§2023:14.9.13.3 SR6e's antecedent: "the selection subject is a data item of the class boolean or
    /// numeric". A data item, so a literal, an arithmetic expression, a function result and a condition-name are
    /// all excluded by construction (the reference must reduce to one data reference); the CLASS is read from the
    /// one category reader, <c>DataItem.OperandPic</c>, so a bit GROUP or a national group's §2023:13.18.29.4 GR1b/GR2b
    /// as-if PICTURE answers exactly as its elementary twin does: reading raw <c>Pic</c> would return null for
    /// every group and silently drop them.</summary>
    private bool IsDataItemOfClassBooleanOrNumeric(Core.EvaluateSubjectContext subject, in BareOperandAnalysis bare)
    {
        if (bare.IsConditionName) return false;   // a condition-name is not a data item in this position
        if (subject.condition() is not null || subject.booleanLiteral() is not null) return false;
        if (subject.valueOperand()?.arithmeticExpression() is not { } expr) return false;
        if (SoleOperand.DataRef(expr) is not { } dref) return false;
        // Probe: a routing predicate is diagnostic-free; an unresolvable subject reports through the bind.
        return ctx.Refs.Probe(dref) is { Item.OperandPic.Category: PicCategory.Boolean or PicCategory.Numeric };
    }

    // A selection operand has two parse spellings, asked through one pair of readers per side. The
    // grammar's `valueOperand` alternative takes every operand it can; its `{boolExprAhead()}? booleanExpression` one
    // takes an operand carrying a boolean operator (`A B-AND C`), and a parenthesized boolean literal (`(B"1")`), which
    // carries none and is the bare operand it encloses. So the
    // bare operand is `valueOperand`, or the one an operator-free booleanExpression reduces to; the operator-bearing
    // expression is the booleanExpression when it has an operator. The subject and the object are different parse
    // contexts with the same two members, so each side has its own pair (WhenPhraseBinder holds the object's).
    private static Core.ValueOperandContext? BareOperand(Core.EvaluateSubjectContext subject) =>
        subject.valueOperand() ?? ConditionBinder.BareOperandOf(subject.booleanExpression());

    private static Core.BooleanExpressionContext? BooleanOperatorBearing(Core.EvaluateSubjectContext subject) =>
        ConditionBinder.OperatorBearing(subject.booleanExpression());

    /// <summary>Bind (and, when more than one pair reads it, materialize) one selection subject's assigned
    /// truth value: ISO §2023:14.9.13.4 GR3e, "Any selection subject specified by condition-1 is assigned a truth
    /// value according to the rules for evaluating conditional expressions". Null when the subject has no
    /// condition form (a value subject that is not SR6 b)'s one-boolean-character boolean).
    /// <para>The condition is a written <c>condition</c>, bound by the one condition binder, so a class test, a
    /// relation, a sign test, <c>NOT</c> over a boolean item (§2023:8.8.4.3.2) and every combined condition mean here
    /// exactly what they mean in an IF, or, through the shared bare-operand resolution the classifier already
    /// made, a level-88 condition-name (§2023:8.8.4.2.7 GR2), a switch-status condition-name (§2023:8.8.4.6), or SR6 b)'s
    /// boolean subject as a §2023:8.8.4.3 simple boolean condition (one resolution, consulted twice).</para>
    /// <para>bound once, never per when. Running inside the pair binder would re-bind (and re-emit) the
    /// condition once per WHEN arm, and a user-defined function inside it would be
    /// refused (COBOL1509) because a per-WHEN re-bind over-activates it. With the truth value in an
    /// intermediate there is neither re-bind nor refusal. The intermediate is taken on the same
    /// <see cref="SubjectUsage.NeedsIntermediate"/> test as a value subject's: a single read that the first arm always makes is
    /// itself the one evaluation at "the beginning of the execution of the EVALUATE statement".</para>
    /// <para>A class test reads the original operand's character content here (the condition is bound over the
    /// written operand, never over a value intermediate), so <c>IS NUMERIC</c> still sees invalid content that a
    /// numeric intermediate would have normalized (§2023:8.8.4.4), only the resulting truth value is stored.</para></summary>
    private BoundCondition? BindSubjectTruth(SubjectSlot slot)
    {
        var truth = slot.Node.condition() is { } cond ? host.Cond.BindCondition(cond)
            : host.Cond.AsCondition(slot.Bare);
        PlacePropertyGets(slot);
        if (truth is null) return null;
        // SR6 b)'s boolean subject is condition-1 only where a TRUE or FALSE object asks, and the slot has assigned its value already
        // (GR3): the truth value is that value's.
        if (!slot.IsCondition1ByForm && slot.Value is BoundFieldOperand { Place: var assigned } && !ReferenceEquals(slot.Value, slot.InPlaceValue))
            return new BoundBooleanCondition(new BoundBoolRef(assigned));
        return slot.NeedsIntermediate ? host.SendingValue.MaterializeTruth(truth, "evaluate") : truth;
    }

    /// <summary>
    /// One selection subject, bound once for the whole statement: ISO §2023:14.9.13.4 GR3, "At the beginning of
    /// the execution of the EVALUATE statement, each selection subject is evaluated and assigned a value, a
    /// range of values, or a truth value".
    /// <para>The chained-selection lowering pairs the subject against every WHEN's object, and a RANGE object
    /// pairs against it twice (GR4 a) 5.: "selection-subject &gt;= left-part AND selection-subject &lt;=
    /// right-part"). Binding the subject inside that loop would emit the subject expression once per
    /// relational use, so a value-varying subject would give each use a different value (an EVALUATE with
    /// two THRU arms would consume four values of <c>FUNCTION RANDOM</c> and could print a branch no single subject
    /// value selects). The slot binds it once and hands the same node to every pair.</para>
    /// <para><b>Both halves are lazy on purpose.</b> The bare-operand analysis is the resolution
    /// <c>ClassifyPair</c> would otherwise redo per pair; the VALUE is bound only if some pair actually asks for one, so
    /// a condition-name / class-test / TRUE-FALSE subject never runs a value bind (which would be a symbol
    /// lookup no rule asks for, and a diagnostic no rule licenses).</para>
    /// </summary>
    internal sealed class SubjectSlot(EvaluateSubjectBinder owner, Core.EvaluateSubjectContext node, SubjectUsage usage)
    {
        private BareOperandAnalysis _bare;
        private bool _bareBound;
        private BoundOperand? _value;
        private bool _valueBound;
        private BoundCondition? _truth;
        private bool _truthBound;
        private BoundOperand? _inPlace;

        /// <summary>The mark from before this subject, while the statement binds it as one after the first; null at any other time.</summary>
        public OperandEvaluationWindow.PendingMark? PlacesGetsFrom { get; set; }

        /// <summary>The subject's parse node: the classifier and the condition path still read it.</summary>
        public Core.EvaluateSubjectContext Node => node;

        /// <summary>Whether GR3's evaluation needs the implementor's intermediate result item, the
        /// §2023:14.9.25.4 GR1 argument applied to GR3: at one use in the first arm, with every earlier pair of that arm ANY, the single render already is the
        /// one evaluation, so no intermediate is created. EVALUATE is a hot verb. Every other shape (no use at
        /// all, a use behind a pair that can be false, a use only in a later arm, more than one use) needs the store. See <see cref="SubjectUsage"/>.</summary>
        public bool NeedsIntermediate => usage.NeedsIntermediate;

        /// <summary>Whether §2023:14.9.13.4 GR3a assigns the subject its value at the beginning of the statement, a reference to that value (<see cref="SubjectUsage.AssignedItsValue"/>).</summary>
        public bool IsAssignedItsValue => usage.AssignedItsValue;

        /// <summary>Whether nothing stores into the subject's storage while the statement compares it (<see cref="SubjectUsage.StandsUnchanged"/>).</summary>
        public bool StandsUnchanged => usage.StandsUnchanged;

        /// <summary>The subject's §2023:14.9.13.3 SR6 bare-operand resolution, made once for the statement.</summary>
        public BareOperandAnalysis Bare
        {
            get
            {
                if (!_bareBound) { _bare = owner.AnalyzeSubjectBare(node); _bareBound = true; }
                return _bare;
            }
        }

        /// <summary>The subject's assigned value (GR3 a/b/c/d): materialized into the implementor's
        /// intermediate result item when more than one pair reads it. Null when the subject has no value form
        /// (TRUE/FALSE, or a condition-name this classifier already resolved as condition-1).</summary>
        public BoundOperand? Value
        {
            get
            {
                if (!_valueBound) { _value = owner.BindSubjectValue(this, out _inPlace); _valueBound = true; }
                return _value;
            }
        }

        /// <summary>The subject's operand as bound, before any materialization: the one bind of the written
        /// operand, read by a shape that must see the item's own content (a partial-expression class test).
        /// Null when the subject has no value form.</summary>
        public BoundOperand? InPlaceValue { get { _ = Value; return _inPlace; } }

        /// <summary>The subject's Table-15 column before §2023:14.9.13.3 SR6 (<see cref="SubjectKind"/>), from the
        /// statement's one bare-operand resolution.</summary>
        public EvaluateSubjectOperand? Kind => owner.SubjectKind(node, Bare);

        /// <summary>§2023:14.9.13.3 SR6e's antecedent, "the selection subject is a data item of the class boolean or
        /// numeric" (<see cref="IsDataItemOfClassBooleanOrNumeric"/>).</summary>
        public bool IsDataItemOfClassBooleanOrNumeric => owner.IsDataItemOfClassBooleanOrNumeric(node, Bare);

        /// <summary>The subject's bare value operand: its <c>valueOperand</c>, or the one an operator-free boolean
        /// expression reduces to (null for a boolean-EXPRESSION subject, which has none).</summary>
        public Core.ValueOperandContext? BareValueOperand => BareOperand(node);

        /// <summary>The subject's operator-bearing boolean expression (boolean-expression-1), or null.</summary>
        public Core.BooleanExpressionContext? OperatorBearingExpression => BooleanOperatorBearing(node);

        /// <summary>True when the subject is condition-1 by its form, whatever it is paired with: a written
        /// condition, or a bare level-88 / switch-status condition-name. (SR6 b)'s boolean subject is condition-1
        /// only for a TRUE/FALSE pairing, so it is not included.)</summary>
        public bool IsCondition1ByForm =>
            node.condition() is not null || Bare.Form is BareOperandForm.ConditionName or BareOperandForm.SwitchStatus;

        /// <summary>The subject's assigned truth value (GR3 e): bound once, materialized into a one-position
        /// boolean intermediate when more than one pair reads it. Null when the subject has no condition form.</summary>
        public BoundCondition? Truth
        {
            get
            {
                if (!_truthBound) { _truth = owner.BindSubjectTruth(this); _truthBound = true; }
                return _truth;
            }
        }
    }

    /// <summary>The subject's bare-operand analysis (§2023:14.9.13.3 SR6), analyzed only when the subject really is
    /// a bare operand: under a written condition-1 the operands belong to the condition, and resolving one as a
    /// condition-name would be a symbol lookup no rule asks for (and a diagnostic no rule licenses).</summary>
    private BareOperandAnalysis AnalyzeSubjectBare(Core.EvaluateSubjectContext subject) =>
        BooleanOperatorBearing(subject) is { } be ? host.Cond.AnalyzeBooleanExpression(be)
        : BareOperand(subject) is { } svo ? host.Cond.AnalyzeBareOperand(svo)
        : default;

    /// <summary>Bind (and, when more than one pair reads it, materialize) one selection subject's assigned value:
    /// ISO §2023:14.9.13.4 GR3a-GR3d. Null when the subject has no value form.
    /// <para>A written CONDITION-1 subject's operands are not materialized, and that is a rule, not an
    /// omission: GR3 e) assigns the subject <b>condition-1</b> a truth value, not its operand a data value, and a
    /// class test reads the operand's character content, copying a numeric-DISPLAY item through an intermediate
    /// would normalize content that <c>IS NUMERIC</c> exists to find invalid (§2023:8.8.4.4). The truth value is what
    /// is held once (<see cref="BindSubjectTruth"/>).</para>
    /// <para>A bare condition-name / switch-status subject has no value form at all (§2023:8.8.4.2.7 GR2 /
    /// §2023:8.8.4.6 make it condition-1), so it returns null rather than being bound as an operand.</para></summary>
    private BoundOperand? BindSubjectValue(SubjectSlot slot, out BoundOperand? inPlace)
    {
        inPlace = null;
        var subject = slot.Node;
        // Boolean-expression-1 (§2023:14.9.13.4 GR3d): "assigned a boolean value according to the rules for evaluating
        // boolean expressions". The slot's one bound tree is the value, held in a boolean intermediate of
        // its §2023:8.8.2 GR10 result length through the same store a boolean function argument takes
        // (SendingValueTemp.MaterializeBoolean) when more than one pair reads it. A length no intermediate item can
        // describe (positionless, or a run-time function length) stays un-held, as OperandOrder.StoreAt leaves it.
        if (BooleanOperatorBearing(subject) is not null && slot.Bare.Boolean is { } boolean)
        {
            // ExpressionAsWritten: an operator-bearing boolean expression is not identifier-1 of a class partial (§2023:8.8.4.4.2).
            var written = inPlace = new BoundBoolOperand(boolean) { ExpressionAsWritten = true };
            PlacePropertyGets(slot);
            int? positions = BooleanLengths.BoolResultLength(boolean);
            if (!slot.NeedsIntermediate || positions is not > 0
                || host.SendingValue.MaterializeBoolean(boolean, positions.Value, "evaluate") is not { } held)
                return written;
            return new BoundFieldOperand(held) { ExpressionAsWritten = true };
        }
        BoundOperand value;
        // An address-identifier subject is a VALUE subject of class pointer, through the one
        // address-identifier operand binder the relation operand uses; GR3's materialization below applies to it as
        // to any identifier (a pointer the intermediate cannot model stays the bound operand).
        if (subject.addressIdentifier() is { } sai)
            value = inPlace = host.AddressId.AddressIdentifierOperand(sai, "an EVALUATE selection subject");
        else
        {
            if (BareOperand(subject) is not { } vo) return null;
            if (slot.Bare.Form is BareOperandForm.ConditionName or BareOperandForm.SwitchStatus) return null;
            value = inPlace = EvaluateOperands.BindValueOperand(host, vo, slot.Bare);
        }
        PlacePropertyGets(slot);
        // NeedsIntermediate, not `Uses > 1`. The §2023:14.9.25.4 GR1 argument (at one use the single render
        // is the one evaluation, so nothing is observable and no intermediate is created) holds only when
        // that use is the first arm's. At ZERO uses (every object
        // paired with this subject is ANY) it has no premise at all: nothing renders the subject, so without
        // the intermediate GR3's evaluation never happens. And at one use in a later arm the render sits in an
        // `else if` an earlier arm can skip, which is not "the beginning of the execution of the EVALUATE
        // statement". Materializing gives it the one PRE-op store §2023:14.9.13.4 GR3 requires, at the head.
        if (!slot.NeedsIntermediate || host.SendingValue.HoldSubject(value, WrittenSource.Of(subject), slot.IsAssignedItsValue, ChecksContent(subject), slot.StandsUnchanged) is not { } once)
            return value;
        // The intermediate is the implementor's device; every §2023:8.8.4.2 operand rule is about the operand written,
        // so the relation checkpoint is told which one this stands for (an index-name subject's
        // intermediate is a numeric item, and `EVALUATE I1 WHEN I2 WHEN IDA` would be refused as numeric-vs-index).
        // ExpressionAsWritten follows the written operand: the intermediate stands for it, and an arithmetic or
        // parenthesized subject is not identifier-1 of a class partial (§2023:8.8.4.4.2).
        var intermediate = once with { ExpressionAsWritten = value.ExpressionAsWritten };
        host.Cond.Relation.RecordIntermediate(intermediate, value);
        return intermediate;
    }

    /// <summary>Give the property GETs of the subject being bound its place among the pre-ops, before the store of its value
    /// (<see cref="SubjectSlot.PlacesGetsFrom"/>).</summary>
    private void PlacePropertyGets(SubjectSlot slot)
    {
        if (slot.PlacesGetsFrom is { } before) host.Window.PlacePropertyGetsAtArgument(before);
    }

    /// <summary>How the statement's WHEN phrases USE each selection subject, read in one walk of their selection objects: the two facts that
    /// together decide whether §2023:14.9.13.4 GR3's evaluation needs the implementor's intermediate result item.
    /// <para><c>Uses</c> counts the relational uses: GR4 a) 5.'s range form pairs the subject against both
    /// bounds, so it counts twice, and <c>WHEN OTHER</c> pairs with nothing at all. <c>ANY</c> counts ZERO:
    /// GR4 a) 1. makes the result true without consulting the subject, so an ANY object emits
    /// no render of it. Counting ANY as a use would not merely over-materialize: an EVALUATE whose only object
    /// is ANY would count one use, skip the intermediate, and then evaluate the subject nowhere.</para>
    /// <para><c>ReadByFirstPhrase</c> (the use is in the first phrase and every earlier pair of it is ANY) is the other half, and it is what makes a single use safe to leave
    /// un-hoisted: the one render then sits in the first arm's condition, which the emitted if/else-if chain
    /// always executes, so it happens "at the beginning of the execution of the EVALUATE statement". A single
    /// use in a later arm does not (an earlier arm can select and the render is skipped) so that shape takes
    /// the intermediate too.</para>
    /// <para><c>Overtaken</c>: the value is assigned at the beginning, left to right (§2023:14.6.4 GR7), and the first arm would read the operand
    /// after a later subject's activation or after its own object's, which runs before the relation; or after a later subject's evaluation, which the statement makes at the
    /// beginning, where the compilation group checks a condition of an operand (<see cref="OperatorsAfterOperands"/>).</para>
    /// <para><c>AssignedItsValue</c>: some object is compared with the subject as the subject is written, or none reads it at all, so GR3a's assignment refers to its value at
    /// the beginning. A partial expression is not such an object: with it the subject "is treated as though it were specified by the word TRUE" (§2023:14.9.13.3 SR8).</para>
    /// <para><c>StandsUnchanged</c>: no later subject and no selection object runs code of the program's, a declarative for a condition of an operand included, so the subject's
    /// characters stay as they are at the beginning until a phrase is selected.</para></summary>
    private SubjectUsage[] SubjectUsages(Core.EvaluateStatementContext ev, Core.EvaluateSubjectContext[] subjects)
    {
        int n = subjects.Length;
        var uses = new int[n];
        bool[] readByFirst = new bool[n], overtaken = new bool[n], partial = new bool[n], otherwiseRead = new bool[n];
        // Overtaken by a later subject: one that activates, or any at all where the group checks a condition of an operand.
        bool later = false, activates = false;
        var unchanged = new bool[n];
        for (int i = n - 1; i >= 0; i--)
        {
            unchanged[i] = !later && !ctx.Data.OperandChecking;
            overtaken[i] = later || (ctx.Data.OperandChecking && i < n - 1);
            later = later || host.Window.MayActivate(subjects[i]);
        }
        bool first = true;
        foreach (var clause in ev.evaluateWhenClause())
            foreach (var phrase in clause.evaluateWhenPhrase())
            {
                var objects = phrase.evaluateWhenItem();
                // The pairs of a phrase are AND-ed and stop at the first false one (GR4 c), so the render of a subject
                // runs unconditionally only when every pair before it is ANY, which is true without a render.
                bool allAnyBefore = true;
                for (int i = 0; i < n && i < objects.Length; i++)
                {
                    var item = objects[i];
                    if (item.ANY() is not null) continue;
                    bool runsCode = host.Window.MayActivate(item);
                    activates |= runsCode;
                    if (first)
                    {
                        readByFirst[i] = allAnyBefore;
                        overtaken[i] |= runsCode;
                    }
                    allAnyBefore = false;
                    uses[i] += item.valueRange() is not null ? 2 : 1;
                    if (WhenPhraseBinder.IsPartialExpression(host, item)) partial[i] = true;
                    else otherwiseRead[i] = true;
                }
                first = false;
            }
        var usages = new SubjectUsage[n];
        for (int i = 0; i < n; i++) usages[i] = new SubjectUsage(uses[i], readByFirst[i], overtaken[i], AssignedItsValue: otherwiseRead[i] || !partial[i], StandsUnchanged: unchanged[i] && !activates);
        return usages;
    }

    /// <summary>Whether checking is enabled, at the statement <paramref name="subject"/> belongs to, for a condition a reference to an item's content sets (§2023:14.6.13.2 GR1 to GR3).</summary>
    private bool ChecksContent(Core.EvaluateSubjectContext subject)
    {
        int line = (subject.Parent as Antlr4.Runtime.ParserRuleContext ?? subject).Start.Line;
        return ctx.EcState.Turn.Enabled("EC-DATA-INCOMPATIBLE", null, line) || ctx.EcState.Turn.Enabled("EC-DATA-NOT-FINITE", null, line);
    }

    /// <summary>The §2023:14.9.13.4 GR3 usage profile of one selection subject, see <see cref="SubjectUsages"/>.</summary>
    internal readonly record struct SubjectUsage(int Uses, bool ReadByFirstPhrase, bool Overtaken, bool AssignedItsValue, bool StandsUnchanged)
    {
        /// <summary>True unless the subject's one relational use is the first arm's, every earlier pair of that arm is ANY, and nothing activates before it, which is the only
        /// shape in which the un-hoisted render is itself GR3's evaluation.</summary>
        public bool NeedsIntermediate => !(Uses == 1 && ReadByFirstPhrase && !Overtaken);
    }
}
