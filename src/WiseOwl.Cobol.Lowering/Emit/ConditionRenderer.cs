// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Builds a bound condition as an emit-tree boolean expression (DESIGN §11, DESIGN-emit-tree.md): relational
/// comparisons (numeric scale-aligned, or alphanumeric via <c>CobolString.Compare</c>), logical AND/OR/XOR/NOT,
/// level-88 membership over the conditional variable, and sign conditions. An unbound condition fails loud (§1.4).
/// ONE deliberate exception to side-effect freedom: <see cref="BoundUdfEvaluated"/> — a per-evaluation
/// user-function window — is a <c>Func&lt;bool&gt;</c> lambda called at once, whose body runs the
/// activations then returns the inner predicate, so the activation executes exactly when (and only when) the
/// containing condition evaluates (ISO §2023:8.4.3.2.4 GR1/GR6a; §2023:8.8.4.13 GR2 — loop headers re-evaluate it per
/// iteration, a short-circuited <c>&amp;&amp;</c>/<c>||</c> operand skips it entirely).
/// <para>The window's pre-ops are the statements <paramref name="statements"/> lowers: a
/// CALL activation, and a D18 function-bearing subscript's §2023:15.4 temporary STORE, which so gets the ONE arithmetic store path
/// (scale alignment, truncation, the wide tier) rather than a second hand-written renderer. <paramref name="ptr"/> reads an address-identifier
/// relation operand.</para>
/// </summary>
internal sealed partial class ConditionRenderer(NumericRenderer num, EmitContext ctx, IStatementSink statements, PtrEmitter ptr) : IBoundConditionVisitor<EmitExpr>
{
    private static ConditionNodes K => ConditionNodes.Shared;

    /// <summary>The family scope every node of the conditions is made in.</summary>
    private static EmitBuilder.FamilyScope Scope() => K.B.Family(EmitFamily.Conditions);

    private MembershipRenderer? _membership;
    /// <summary>The level-88 condition-name test and the through-range membership tests (ISO §2023:8.8.4.5, §2023:14.9.13).</summary>
    internal MembershipRenderer Membership => _membership ??= new MembershipRenderer(num, ctx, this);

    private ClassConditionRenderer? _class;
    /// <summary>The class condition (ISO §2023:8.8.4.4).</summary>
    internal ClassConditionRenderer Class => _class ??= new ClassConditionRenderer(num, ctx, this);

    /// <summary>Build a bound condition as a boolean expression. Dispatch is the generated exhaustive
    /// <see cref="IBoundConditionVisitor{T}"/> (PHASE-07 Step 6e): every BoundCondition leaf has a Visit below, so a
    /// new leaf is a COMPILE error.</summary>
    public EmitExpr Node(BoundCondition c)
    {
        using var scope = Scope();
        // Each simple condition is a unit of evaluation, where it is reached; a selection subject and its object are two.
        if (c is BoundLogical or BoundNot or BoundUdfEvaluated or BoundRelational { LeftIsSubject: true }) return c.Accept(this);
        using var unit = num.OpenUnit();
        return unit.Evaluated(c.Accept(this));
    }

    public EmitExpr Visit(BoundRelational n) =>
        SizeErrorGuarded(RelationalNode(n), n.Left, n.Right);

    // An EMPTY logical is the tautology (EVALUATE's ANY object composes as an AND over zero terms).
    public EmitExpr Visit(BoundLogical n) => n.Operands.Count == 0
        ? K.Flag(true)
        : n.Operands.Select(Node).Aggregate((left, right) => K.Combine(n.Op, left, right));

    public EmitExpr Visit(BoundNot n) => K.Not(Node(n.Operand));

    public EmitExpr Visit(BoundCondition88 n) => Membership.Condition88(n);

    // A switch-status condition (ISO §2023:8.8.4.6.3 GR1): true when the external switch is at the posited position.
    public EmitExpr Visit(BoundSwitchCondition n) => n.TestsOn ? K.SwitchOn(n.ImplementorName) : K.Not(K.SwitchOn(n.ImplementorName));

    public EmitExpr Visit(BoundSignCondition n) =>
        SizeErrorGuarded(SignNode(n), new BoundComputedOperand(n.Expr));

    /// <summary>⛔ A COBOL-85 CONDITION WHOSE ARITHMETIC EXPRESSION RAISES A SIZE ERROR CONTINUES THE PROGRAM. The
    /// size error ends no statement here (a condition has no resultant to leave undefined), and 1985 says "the program will
    /// continue" (§1985:B.2.2 item 45), so the leaf evaluates to FALSE instead of reaching the run unit's fatal boundary
    /// (<c>CobolSizeError.FalseWhenRaised</c>, the determination and its citations). Only an arithmetic operation can raise
    /// one, and it can sit anywhere in an operand: the operand itself (<c>IF 5 / Z &gt; 1</c>) or an argument of a function
    /// the operand calls, which the 1989 intrinsic function module lets be an arithmetic expression
    /// (<c>IF FUNCTION INTEGER (B / Z) &gt; 1</c>), at any depth (<see cref="ArithmeticReach"/>). A relation none of whose
    /// operands reaches one is the relation itself. From 2002 the condition is a fatal exception condition
    /// (§2023:14.7.5) and nothing is wrapped.</summary>
    private EmitExpr SizeErrorGuarded(EmitExpr rendered, params BoundOperand[] operands) =>
        !DialectBehaviors.IsActive(DialectBehavior.UnphrasedSizeErrorIsFatal, ctx.Data.DialectLevel)
        && operands.Any(ArithmeticReach.Reaches)
            ? K.FalseWhenRaised(rendered)
            : rendered;

    /// <summary>Does an operand's evaluation perform an arithmetic operation (<c>+ - * /</c>, <c>**</c>, unary minus), the only
    /// evaluation that raises a size error (§2023:14.7.5 cases 1, 2, 5, 7), whether written as the operand or inside a
    /// function argument at any depth? A visitor over the generated expression and operand
    /// interfaces, so a bound node added tomorrow is a compile error here rather than a silent "cannot raise".</summary>
    private sealed class ArithmeticReach : IBoundExprVisitor<bool>, IBoundOperandVisitor<bool>
    {
        private static readonly ArithmeticReach Instance = new();

        public static bool Reaches(BoundOperand operand) => operand.Accept(Instance);

        // ── Expressions ─────────────────────────────────────────────────────────────────────────────────────
        public bool Visit(BoundBinary n) => true;
        public bool Visit(BoundNegate n) => true;
        public bool Visit(BoundPower n) => true;
        public bool Visit(BoundIntrinsicCall n) => n.Args.Any(a => a.Accept(this));
        public bool Visit(BoundUdfEvaluatedExpr n) => false;   // a value an earlier activation produced (no 1985 form)
        public bool Visit(BoundHeldValue n) => false;   // a value an earlier step computed
        public bool Visit(BoundNumLiteral n) => false;
        public bool Visit(BoundNumRef n) => false;
        public bool Visit(BoundIndexRef n) => false;
        public bool Visit(BoundLinageCounterRef n) => false;
        public bool Visit(BoundReportCounterRef n) => false;
        public bool Visit(BoundVaryingCounterRef n) => false;
        public bool Visit(BoundOdoExtent n) => false;
        public bool Visit(BoundPositionRead n) => false;
        public bool Visit(BoundExprError n) => false;

        // ── Operands ────────────────────────────────────────────────────────────────────────────────────────
        public bool Visit(BoundComputedOperand n) => n.Expr.Accept(this);
        public bool Visit(BoundNumericLiteral n) => false;
        public bool Visit(BoundFieldOperand n) => false;
        public bool Visit(BoundFigurative n) => false;
        public bool Visit(BoundStringLiteral n) => false;
        public bool Visit(BoundOperandError n) => false;
        public bool Visit(BoundAddressOperand n) => false;
        public bool Visit(BoundCurrentRecord n) => false;
        public bool Visit(BoundPredefinedNull n) => false;
        public bool Visit(BoundAllLiteral n) => false;
        public bool Visit(BoundBoolOperand n) => false;
    }

    /// <summary>§2023:8.8.4.8 — the formal carrier's IsNull IS the omitted-argument
    /// condition; the CA10-checked GR12 raise lives in the carrier's accessors, never here (testing presence
    /// is one of the rule's two sanctioned reference forms).</summary>
    public EmitExpr Visit(BoundOmittedCondition n) => K.Negated(Omitted(n.Probe), n.Negated);

    /// <summary>The formal's presence fact (§2023:8.8.4.8.4 GR1): a program formal's null carrier (<see cref="ActivatedFormalEmitter.CarrierOmitted"/>), a method formal's
    /// presence parameter (<see cref="PlaceTree.MethodPresence"/>).</summary>
    private EmitExpr Omitted(OmittedProbe probe)
    {
        using var scope = Scope();
        var tree = ctx.RequiredTree("an omitted-argument condition");
        return probe switch
        {
            OmittedProbe.Carrier c => ActivatedFormalEmitter.CarrierOmitted(K.B, tree, ctx.Element, c),
            OmittedProbe.MethodFlag m => tree.Places.MethodPresence(m),
        };
    }

    // A simple boolean condition (ISO §2023:8.8.4.3.4 GR1): true iff the boolean value is 1.
    public EmitExpr Visit(BoundBooleanCondition n) => K.IsTrue(BooleanRenderer.Node(n.Expr, num));

    public EmitExpr Visit(BoundClassCondition n) => Class.Node(n);

    // An EVALUATE WHEN alphanumeric/national THRU range (§2023:14.7.8): ThruMember sets EC-RANGE-INVALID (nonfatal) for an
    // inverted range (Lo collating after Hi) and returns false (empty range), else the inclusive-bound membership.
    // Produced under EC-RANGE-INVALID checking OR when the range names its own sequence with an IN phrase — the
    // plain BoundLogical of two relations has no slot for a per-range collating sequence, and is the same test
    // for every other range.
    public EmitExpr Visit(BoundRangeMembership n)
    {
        // The range test is a PAIR of relation conditions (§2023:14.7.8 GR2 over §2023:8.8.4.2), so its collating
        // sequence comes from the ONE comparison-class rule over BOTH operands — not from a local "is either
        // side national" test, which would read `Place.Item.Pic` and so miss a national GROUP (Pic null, the
        // §2023:13.18.29.4 GR2b as-if PICTURE lives on OperandPic), a national ref-mod slice and a national function
        // result, handing all three the alphanumeric 256-entry weight table.
        // §2023:14.7.8 GR2 — an IN alphabet-name-1 phrase names the sequence OUTRIGHT ("the collating sequence used
        // for range evaluation is the collating sequence defined by that alphabet"), so it displaces the
        // categories' own answer, PROGRAM COLLATING SEQUENCE included: a range written `IN STANDARD-1` collates
        // natively inside a program whose PCS reorders the alphabet. An identity alphabet is no carrier and
        // is the native two-argument overload, which IS its sequence.
        PicCategory? subjectCat = StringCategoryOf(n.Left);
        Weights collate = Membership.RangeWeights(n.Collation, subjectCat, StringCategoryOf(n.Lo));
        // ⛔ A FIGURATIVE RANGE END IS A SEED, NOT A VALUE (ISO §2023:8.3.3.6.4 GR2 — it is materialized to "the
        // associated data item"'s size, which for both ends of a range is the item being tested). It is built
        // through the SAME producer the figurative relation uses — <see cref="FigSeed"/>, so HIGH-/LOW-VALUE is
        // the tested category's own collating extreme — and SIZED by the runtime, which is the only place the
        // width is known when the tested operand is a ref-mod slice with computed bounds. A ONE-CHARACTER seed would make `EVALUATE X WHEN LOW-VALUE THRU
        // "AA"` over PIC X(2) LOW-VALUES answer the OPPOSITE of the identical relation pair, whenever EC
        // checking or an IN phrase routes it here.
        static bool IsFigSeed(BoundOperand o) => o is BoundFigurative or BoundAllLiteral;
        bool loFig = IsFigSeed(n.Lo), hiFig = IsFigSeed(n.Hi);
        // ⛔ deSign, EXACTLY AS THE DIRECT STRING RELATION DOES IT. §2023:14.9.13.4 GR4a.5
        // lowers this node to "selection-subject >= left-part AND selection-subject <= right-part", i.e. to the
        // very relation pair <see cref="RelationalNode"/> builds, and that pair drops a signed numeric
        // operand's operational sign when the comparison is alphanumeric (§2023:8.8.4.2.5 → §2023:14.9.25.4 GR6a). This arm
        // never did, so `EVALUATE S9-ITEM WHEN "A" THRU "Z"` compared an OVERPUNCHED image here and a plain one
        // one lowering over — the two-arm shape, and reachable the moment the EC gate stopped demanding a
        // literal pair. A no-op for every non-signed-numeric operand, which is why it is unconditional there too.
        // ⛔ NO --std 85 ARM HERE, ON PURPOSE. A range membership is built only for an IN alphabet-name phrase
        // or EC-RANGE-INVALID checking (EvaluateBinder), and both are COBOL-2002 constructs that --std 85 refuses with COBOL0900
        // (pb1015-range-in-alphabet-85; the >>TURN directive), so this node never reaches DropsOperationalSign's 1985 case: the
        // 85 EVALUATE range lowers to the relation pair, which RelationalCore builds. The subject is read ONCE for both
        // ends, so a per-end 1985 group exemption would be wrong for a mixed pair; if an 85 route ever appears, the range must
        // read the subject per end first.
        EmitExpr read = ComparisonText(n.Left, deSign: true);
        var lo = new MembershipRenderer.MembershipOperand(loFig ? FigSeed(n.Lo, subjectCat) : ComparisonText(n.Lo, deSign: true), loFig);
        ImmutableArray<EmitStmt>? highSteps = n.HighSteps is { } beforeHigh ? Steps(beforeHigh) : null;   // lowered before the high end, which reads the values they hold
        var hi = new MembershipRenderer.MembershipOperand(hiFig ? FigSeed(n.Hi, subjectCat) : ComparisonText(n.Hi, deSign: true), hiFig);
        return MembershipRenderer.StringRange(read, lo, hi, n.CheckInvalid, collate, highSteps is { } steps ? test => Window(steps, test) : null);
    }

    // A user-defined class (§2023:8.8.4.4 / §2023:12.3.7): operand consists entirely of the class's member characters.
    public EmitExpr Visit(BoundUserClassCondition n) =>
        K.Negated(K.InClass(new OperandCharacters(num).AsString(n.Operand, sending: SendingRef.ClassCondition), n.Members), n.Negated);

    // An alphabet-name class (§2023:8.8.4.4.4 GR3a): membership of the alphabet's coded character set.
    public EmitExpr Visit(BoundCodedSetClassCondition n) =>
        K.Negated(K.InCodedSet(new OperandCharacters(num).AsString(n.Operand, sending: SendingRef.ClassCondition), (int)Enum.Parse<WiseOwl.Cobol.Runtime.CobolClass.CodedSetKind>(n.Kind)), n.Negated);

    // VALIDATE's format check of an edited or mixed alphanumeric item (§2023:13.18.40.4 GR15, GR19): the content is one its PICTURE admits. Read as a class
    // condition reads its operand, so the check itself raises no EC-DATA-INCOMPATIBLE (§2023:14.6.13.2: the content is inspected to classify it).
    public EmitExpr Visit(BoundPictureConformance n)
    {
        var pic = n.Operand.Place.Item.Pic!;
        var b = K.B;
        EmitExpr read = new OperandCharacters(num).AsString(n.Operand, sending: SendingRef.ClassCondition);
        bool blankWhenZero = n.Operand.Place.Item.BlankWhenZero;
        if (pic.LocaleEdit is { } le)
            return b.Call(RuntimeRefs.CobolLocaleEdit.ConformsToPicture, null, read, K.S(le.Picture), b.Constant(new PrimitiveType(Primitive.String), le.Locale.Tag), K.Flag(blankWhenZero));
        if (n.Positions is not { } positions)
            return pic.IsFloatEdited
                ? b.Call(RuntimeRefs.CobolEdit.FloatConformsToPicture, null, read, K.S(pic.EditMask!), K.Flag(pic.DecimalPointIsComma), NumericMove.EditRules(b, pic), K.Flag(blankWhenZero))
                : b.Call(RuntimeRefs.CobolEdit.ConformsToPicture, null, read, K.S(pic.EditMask!), K.C('$'), K.Flag(pic.DecimalPointIsComma), NumericMove.EditRules(b, pic),
                    b.Constant(new PrimitiveType(Primitive.String), pic.CurrencyString), K.Flag(blankWhenZero));
        // an alphanumeric, alphanumeric-edited or national-edited item: its 'A' positions are asked of the ALPHABETIC class test under the classification, null for the coded character set's
        EmitExpr classification = ctx.Data.Configuration.Classification is not null
            ? ObjectComputerEmit.Classification(b, ctx.RequiredTree("an item's conformance to its PICTURE"), n.Operand)
            : b.Constant(RuntimeRefs.Types.LocaleFacts, null);
        return b.Call(RuntimeRefs.CobolEdit.SimpleInsertionConforms, null, read, K.S(positions), NumericMove.EditRules(b, pic), classification);
    }

    public EmitExpr Visit(BoundConditionError n) => K.Loud(new PrimitiveType(Primitive.Boolean), n.Feature);

    // A per-evaluation user-function window (ISO §2023:8.4.3.2.4 GR1/GR6a; §2023:8.8.4.13 GR2): the activations run each
    // time THIS condition evaluates — a lambda called at once, so a while-header re-runs them per iteration and a
    // short-circuited &&/|| operand position skips them exactly when COBOL's rule 1 skips the operand.
    public EmitExpr Visit(BoundUdfEvaluated n) => Window(Steps(n.Activations), Node(n.Inner));   // the steps are lowered first: the condition reads the values they hold

    /// <summary><paramref name="test"/> evaluated after <paramref name="steps"/>, both each time the condition is reached. A value a step holds
    /// (<see cref="BoundHoldValue"/>) is in a local of this window.</summary>
    private EmitExpr Window(ImmutableArray<EmitStmt> steps, EmitExpr test)
    {
        var b = ctx.RequiredTree("a condition's evaluation window").Builder;
        using var family = b.Family(EmitFamily.Conditions);
        return K.Evaluated(b.Block([.. steps, b.Return(test)]));
    }

    /// <summary>One pending PRE-op as statements for EXPRESSION position (inside the window above), through the ONE
    /// statement emitter — a user-function activation exactly as a hoisted one is emitted, with
    /// its exception arms and its §2023:14.9.18.4 GR1b propagation pickup.
    /// <para>⛔ THERE IS NO SECOND ACTIVATION TEXT. A function activation is built
    /// through the statement emitter, never through a dedicated single-statement form without a propagation pickup (a
    /// RESUME is a <c>__pc</c>-anchored statement surface a lambda cannot hold, but a pickup that throws is not): a
    /// boundary default would DISCARD every condition a function propagated from a PERFORM UNTIL, a SEARCH WHEN, an EVALUATE
    /// object or a short-circuited operand, although §2023:14.9.18.4 GR1b raises it in the activating element. The
    /// activation is marked <c>OperandEvaluation</c> at bind, so its pickup leaves by throwing to the carrying
    /// statement's <c>BoundActivationSite</c> — never by a <c>goto</c> — and it can run inside the lambda.</para></summary>
    private ImmutableArray<EmitStmt> PreOps(BoundStatement s) => statements.EmitStatement(s).Statements;

    /// <summary>Operand-evaluation steps as statements, in order, through the ONE statement emitter (<see cref="PreOps"/>): the steps a per-evaluation window (<see cref="Visit(BoundUdfEvaluated)"/>)
    /// runs, and every report-section clause operand the report section evaluates in a compose, a presence probe, a sum addition, a VARYING setting or a CODE read
    /// (<c>ReportSectionEmitter.Steps</c>) — one emission, never a second.</summary>
    internal ImmutableArray<EmitStmt> Steps(IEnumerable<BoundStatement> steps) => [.. steps.SelectMany(s => PreOps(s))];

    internal EmitExpr RelationalNode(BoundRelational r)
    {
        using var scope = Scope();
        // Object relations FIRST (D-U8; §2023:8.8.4.2.15 :9769 — reference IDENTITY): the figurative branch
        // below would materialize NULL against a width — nonsense for references. The only legal operand
        // shapes reached here are an object-reference field and the NULL figurative (bind-checked, 0868);
        // C# implicit upcasts cover typed-vs-universal mixes (both are CobolObject-rooted).
        // ⛔ THE ONE CATEGORY READER (DataItem.OperandPic) here as everywhere in this file — never raw `Pic`,
        // which is NULL for every group and so silently answers "no category" for a bit / national GROUP
        //. For the three reference categories the two readers agree BY CONSTRUCTION, and that is
        // stated rather than assumed: `OperandPic` is `Pic ?? AsIfPic`, and the only as-if pictures that exist
        // are §2023:13.18.29.4 GR1b/GR2b's — a BIT group's (category boolean) and a NATIONAL group's (category
        // national) — so no group can carry ObjectReference, Pointer, ProgramPointer or FunctionPointer. Reading the ONE reader
        // here is therefore uniformity, not a behaviour change, and it is what lets the drift rule
        // (scripts/semgrep, wiseowl-cobol-condition-category-from-raw-picture) forbid a raw PICTURE read outright in
        // this file, with CollatingComparisonClassDriftTests pinning the comparison-class matrix beside it.
        static bool IsObj(BoundOperand o) =>
            o is BoundFieldOperand f && f.Place.Item.OperandPic?.Category == PicCategory.ObjectReference;
        if (IsObj(r.Left) || IsObj(r.Right))
        {
            EmitExpr ObjRead(BoundOperand o) => o is BoundFieldOperand f
                ? num.PlaceValue(f.Place) : K.B.Constant(ConditionNodes.ObjectType, null);
            return K.Identity(r.Op, K.ReferenceEquals(ObjRead(r.Left), ObjRead(r.Right)));
        }
        // Data-pointer relations (Phase-4b; §2023:8.8.4.2.16 — ManagedPointer.SameTarget: both-NULL / same-storage;
        // the NULL figurative is the null carrier). Before the figurative branch (NULL must not
        // width-materialize against a pointer).
        // ⛔ An ADDRESS-IDENTIFIER operand is one of each pair's operand kinds: §2023:8.4.3.11.4 GR1 /
        // §2023:8.4.3.13.4 GR1 make it "a unique data item of class pointer" of the data- or program-pointer category,
        // so it rides the SAME category arm a pointer data item does, read through the ONE value reader.
        static bool IsPtr(BoundOperand o) =>
            o is BoundFieldOperand f && f.Place.Item.OperandPic?.Category == PicCategory.Pointer
            || o is BoundAddressOperand { Data: not null };
        if (IsPtr(r.Left) || IsPtr(r.Right))
        {
            EmitExpr PtrRead(BoundOperand o) => o switch
            {
                BoundFieldOperand f => num.PlaceValue(f.Place),
                BoundAddressOperand ao => ptr.AddressOperand(ao),
                _ => K.DataPointerNull(),
            };
            return K.Identity(r.Op, K.SameDataTarget(PtrRead(r.Left), PtrRead(r.Right)));
        }
        // Program-pointer relations (P10 Step 7; §2023:8.8.4.2.16 — ProgramPointer.SameTarget: both-NULL / the same
        // program's identity; the NULL figurative is the Null carrier — a struct, never C# null).
        static bool IsPp(BoundOperand o) =>
            o is BoundFieldOperand f && f.Place.Item.OperandPic?.Category == PicCategory.ProgramPointer
            || o is BoundAddressOperand { Program: not null };
        if (IsPp(r.Left) || IsPp(r.Right))
        {
            EmitExpr PpRead(BoundOperand o) => o switch
            {
                BoundFieldOperand f => num.PlaceValue(f.Place),
                BoundAddressOperand ao => ptr.AddressOperand(ao),
                _ => K.ProgramPointerNull(),
            };
            return K.Identity(r.Op, K.SameProgramTarget(PpRead(r.Left), PpRead(r.Right)));
        }
        // Function-pointer relations — the ProgramPointer arm's twin over the SEPARATE FunctionPointer carrier
        // (§2023:8.8.4.2.16 compares pointers only within a category, and §2023:8.4.3.10.4 GR2/GR3 keep the predefined NULL
        // function address distinct from the NULL program address).
        static bool IsFp(BoundOperand o) =>
            o is BoundFieldOperand f && f.Place.Item.OperandPic?.Category == PicCategory.FunctionPointer;
        if (IsFp(r.Left) || IsFp(r.Right))
        {
            EmitExpr FpRead(BoundOperand o) =>
                o is BoundFieldOperand f ? num.PlaceValue(f.Place) : K.FunctionPointerNull();
            return K.Identity(r.Op, K.SameFunctionTarget(FpRead(r.Left), FpRead(r.Right)));
        }
        // Message-tag relations (§2023:8.8.4.2.14: "The operands are equal if they reference the same message requestor or
        // message server of the same name or one is NULL and the other is NULL" — MessageTag.SameParty; the NULL
        // figurative is the null content, a struct, never C# null).
        static bool IsMt(BoundOperand o) =>
            o is BoundFieldOperand f && f.Place.Item.OperandPic?.Category == PicCategory.MessageTag;
        if (IsMt(r.Left) || IsMt(r.Right))
        {
            EmitExpr MtRead(BoundOperand o) =>
                o is BoundFieldOperand f ? num.PlaceValue(f.Place) : K.MessageTagNull();
            return K.Identity(r.Op, K.SameParty(MtRead(r.Left), MtRead(r.Right)));
        }
        // Boolean-EXPRESSION relations (ISO §2023:8.8.4.2.2 Format 2): when either side is a boolean expression
        // (a B-op tier, BoundBoolOperand), build BOTH sides as '0'/'1' strings and compare by VALUE with
        // right-zero-extension (§2023:8.8.4.2.8) via CobolBool.Equal. A bare boolean item/literal mixed with an
        // expression reads the same '0'/'1' form. Equality-only + boolean purity are bind-enforced (1511).
        // (Bare item↔item boolean compares — no expression — ride the CobolString.Compare(pad:'0') branch
        // below, which is the identical zero-extension under D-B1.)
        if (r.Left is BoundBoolOperand || r.Right is BoundBoolOperand)
            return K.Identity(r.Op, K.BoolEqual(BoolRead(r.Left), BoolRead(r.Right)));
        // ⛔ A VARIABLE-LENGTH GROUP HAS NO IMAGE TO COMPARE. The pair's comparison is asked of the
        // ONE classifier the binder's screen asked (RelationPair — which also lowered every strongly-typed pair to
        // its elementary relations before this node was built), and §2023:8.8.4.2.17's compatible pair compares
        // component by component. The screen refused every other operand opposite such a group (§2023:8.5.1.12.1), so
        // both operands here are groups.
        if (RelationPair.Classify(r.Left, r.Right, Editions.EditionInfo.Of(ctx.Data.DialectLevel)) is RelationPairShape.VariableLengthGroup)
            return VariableLengthGroupRelational(r);
        // A figurative operand (a single-character constant OR an ALL "literal") is materialized against the OTHER
        // operand's width (ISO §2023:8.3.3.6.4 GR2), so it routes through the width-aware figurative path.
        if (r.Left is BoundFigurative or BoundAllLiteral || r.Right is BoundFigurative or BoundAllLiteral)
            return FigurativeRelational(r);
        // ⛔ WHICH §2023:8.8.4.2 comparison rule this relation selects is asked ONCE, from BOTH operands' categories,
        // through the ONE comparison-class rule — the same call the figurative-relation, level-88-membership and
        // EVALUATE-THRU surfaces make. Reading the class off ONE operand is wrong.
        var (leftCat, rightCat) = RelationCategories(r.Left, r.Right);
        CollatingClass cmp = CollatingSelection.ForComparison(leftCat, rightCat);
        // ⛔ A BLANK WHEN ZERO ITEM COMPARES BY ITS CHARACTERS, blanked or not. It is numeric-edited (§2023:8.5.2.13),
        // and "All comparisons involving numeric-edited data items are alphanumeric or national comparisons"
        // (§2023:8.8.4.2.1, NOTE): opposite a numeric integer, §2023:8.8.4.2.5 moves the integer to characters. Its
        // §2023:13.18.8.4 GR3 zero ("the object of an operation is a numeric or numeric-edited data item") is the
        // de-editing MOVE's: the object is the receiving item, as in the CURRENCY SIGN clause's own wording, "a
        // sending item that has a numeric or numeric-edited receiving item" (§2023:12.3.7.4 GR13). A relation's
        // object is no receiver, so GR3 changes nothing here (kb/Work PB7480).
        return RelationalCore(r, cmp, leftCat, rightCat);
    }

    /// <summary>ISO §2023:8.8.4.2.17 — "A comparison of two compatible groups, one or both of which is a variable-length
    /// group, proceeds from left to right as described under 8.8.4.2.7, Comparison of alphanumeric operands",
    /// with corresponding tables compared by §2023:14.6.9.3 and dynamic-length items at their current length. Each operand
    /// is its ONE §2023:8.5.1.12 carrier in its own shape (<see cref="PlaceTree.VarGroupOperand"/> — the MOVE's GR9
    /// reader), and <c>VarGroupComparison.Compare</c> walks the PAIR's correspondence over the two shapes (a
    /// fixed table opposite a dynamic-capacity one, a table of variable-length elements compared element by element),
    /// under the alphanumeric program collating sequence §2023:8.8.4.2.7 names. A USAGE BIT member is laid by §2023:8.5.1.6.3's
    /// bit runs in both shapes, so a group holding one is compared by the same walk.</summary>
    private EmitExpr VariableLengthGroupRelational(BoundRelational r)
    {
        // The test of a variable-length group's containing all spaces that a VALIDATE statement asks (§2023:13.18.17.4 GR1 b, c; GR4), which no
        // relation a program writes is (§2023:8.5.1.12.1 refuses one): the group compared with the empty carrier of its own shape, every part
        // of which compares as spaces (VarGroupComparison.Compare), in the native sequence, since a space is a character and not a weight.
        if (r is { Left: BoundFieldOperand { Place: var only }, Right: BoundFigurative { Kind: 'S' }, Op: RelationalOperator.Equal })
            return VarGroupOperand(only, "a variable-length group tested for spaces", "a fixed-length group tested for spaces") is var (gc, gs)
                ? K.Against0(r.Op, K.VarGroupCompare(gc, ctx.Atoms.RefNode(K.B, gs), K.B.Load(K.B.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty)),
                    ctx.Atoms.RefNode(K.B, gs), null))
                : K.Loud(new PrimitiveType(Primitive.Boolean), TierCIsland.Reason(only.Item, "the §2023:13.18.17.4 GR1 spaces test of"));
        if (r.Left is not BoundFieldOperand { Place: var lp } || r.Right is not BoundFieldOperand { Place: var rp })
            return K.Loud(new PrimitiveType(Primitive.Boolean), "a variable-length group compared with an operand that is not a group");
        var left = VarGroupOperand(lp, "a compared variable-length group",
                       "a fixed-length group compared with a variable-length group");
        var right = VarGroupOperand(rp, "a compared variable-length group",
                        "a fixed-length group compared with a variable-length group");
        if (left is not var (lc, ls) || right is not var (rc, rs))
            return K.Loud(new PrimitiveType(Primitive.Boolean), TierCIsland.Reason((left is null ? lp : rp).Item,
                "the §2023:8.8.4.2.17 comparison of"));
        // The sequence is the PAIR's, from the ONE pair reader — for two groups, the
        // alphanumeric program collating sequence §2023:8.8.4.2.7 names.
        var (leftCat, rightCat) = RelationCategories(r.Left, r.Right);
        EmitExpr? collation = WeightsFor(leftCat, rightCat).Collation;
        return K.Against0(r.Op, K.VarGroupCompare(lc, ctx.Atoms.RefNode(K.B, ls), rc, ctx.Atoms.RefNode(K.B, rs), collation));
    }

    /// <summary>The §2023:8.8.4.2 comparison rules for a relation whose operands are neither references, boolean
    /// expressions nor figuratives — the collating-class dispatch and, by exhaustion, the numeric comparison.</summary>
    private EmitExpr RelationalCore(BoundRelational r, CollatingClass cmp, PicCategory? leftCat, PicCategory? rightCat)
    {
        // BOOLEAN relations (§2023:8.8.4.2.2 Format 2 / §2023:8.8.4.2.8): a VALUE comparison, usage-independent, the
        // shorter operand right-extended with boolean ZEROS — never the alphanumeric program collating
        // sequence (equality-only + class purity are bind-enforced, 0844).
        if (cmp is CollatingClass.Boolean)
            return K.Against0(r.Op, K.Compare(new OperandCharacters(num).AsString(r.Left), new OperandCharacters(num).AsString(r.Right), Weights.Boolean));
        // NATIONAL relations (§2023:8.8.4.2.9/.10): full ordering under the NATIONAL collating sequence — the
        // default is the UTF-16 code-unit ordinal (D-N3; NATIVE/UCS-4 are that same identity), and a
        // NON-native ALPHABET … FOR NATIONAL sequence rides the national carrier (§2023:12.3.6.4 GR11). The
        // ALPHANUMERIC program collating sequence never applies (its 256-entry weight
        // table would alias national chars through `& 0xFF` — is deliberately absent). A mixed alphanumeric
        // operand converts to national by the D-N4 Latin-1 identity (§2023:8.8.4.2.6).
        if (cmp is CollatingClass.National)
            return K.Against0(r.Op, K.Compare(new OperandCharacters(num).AsString(r.Left, deSign: true), new OperandCharacters(num).AsString(r.Right, deSign: true), NationalWeights));
        if (OperandCharacters.IsString(r.Left) || OperandCharacters.IsString(r.Right))
        {
            // An ALPHANUMERIC comparison (§2023:8.8.4.2.7) under the alphanumeric program collating sequence. `cmp` is
            // necessarily Alphanumeric here — an IsString operand's category is never Numeric, so ForComparison's
            // both-numeric arm cannot be reached under this guard.
            // A signed numeric compared against an alphanumeric operand drops its sign (ISO §2023:8.8.4.2.5 → §2023:14.9.25.4 GR6a),
            // except where DropsOperationalSign says the pair is a 1985 numeric-with-group one.
            bool deSign = DropsOperationalSign(r.Left, r.Right);
            return K.Against0(r.Op, K.Compare(ComparisonText(r.Left, deSign), ComparisonText(r.Right, deSign), WeightsFor(leftCat, rightCat)));
        }
        return NumericRelationalNode(r);
    }

    /// <summary>⛔ THE CHARACTER IMAGE OF AN OPERAND OF A CHARACTER COMPARISON, for every string-relation surface (the direct
    /// relation, the figurative relation and the EVALUATE range): the operand's sending image, except at --std 85 where the
    /// numeric operand is "treated as though it were moved to an elementary alphanumeric data item of the same size as the
    /// numeric data item (in terms of standard data format characters)" (§1985:VI.6.3.1.1.2 GR1), which has no room for a
    /// scaling position and has one for a SIGN SEPARATE position:
    /// the 1985 comparison temporary. From 2002 the temporary is the number
    /// of digits in the integer long (§2023:8.8.4.2.5), the sending image whole.
    /// <para>⛔ A NUMERIC LITERAL IS ITS DIGITS WHATEVER <paramref name="deSign"/> SAYS: <paramref name="deSign"/> keeps an
    /// ITEM's own sign character opposite a 1985 group (<see cref="DropsOperationalSign"/>), but a literal has no stored image to
    /// keep, and its size "in standard data format characters is equal to the number of digits" (§1985:IV.4.2.2.2.2 GR4), so the
    /// operand "treated as though it were moved to a group item of the same size" (§1985:VI.6.3.1.1.2 GR2) is the digits a
    /// MOVE of the literal to a group stores (<c>MoveEmitter</c>, D-B4), never the source text with its sign.</para></summary>
    private EmitExpr ComparisonText(BoundOperand op, bool deSign) => new OperandCharacters(num).AsComparisonString(op, deSign, ctx.Data.DialectLevel);

    /// <summary>⛔ WHETHER A CHARACTER COMPARISON OF THE PAIR (<paramref name="a"/>, <paramref name="b"/>) READS A SIGNED
    /// NUMERIC OPERAND WITHOUT ITS OPERATIONAL SIGN — the ONE answer for the direct string relation (the EVALUATE range
    /// lowers to that relation at --std 85, and its own membership node has no 85 route). True, §2023:8.8.4.2.5 → §2023:14.9.25.4 GR6a, except at --std 85 opposite a GROUP:
    /// §1985:VI.6.3.1.1.2 GR2 moves the numeric operand "to a group item of the same size", and a move to a group is
    /// "exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion of
    /// data" (§1985:VI.6.19.4 GR3 item 5), so the operand's own character image, a SEPARATE sign character
    /// included, is what is compared. From 2002 a group "shall be treated as an elementary alphanumeric data item"
    /// (§2002:8.8.4.1.1), so the elementary rule applies.</summary>
    private bool DropsOperationalSign(BoundOperand a, BoundOperand b) =>
        DialectBehaviors.IsActive(DialectBehavior.GroupComparisonIsElementaryAlphanumeric, ctx.Data.DialectLevel)
        || (RelationPair.GroupItemOf(a) is null && RelationPair.GroupItemOf(b) is null);

    /// <summary>The comparison of NUMERIC operands (ISO §2023:8.8.4.2.4 — "a comparison is made with respect to the
    /// algebraic value of the operands regardless of the manner in which their usage is described"), reached by
    /// exhaustion from the collating dispatch and directly from §2023:13.18.8.4 GR3's blanked-sender arm.</summary>
    internal EmitExpr NumericRelationalNode(BoundRelational r)
    {
        // ⛔ THE COMPARISON HAS AN ARITHMETIC OF ITS OWN UNDER ARITHMETIC IS STANDARD: native when either operand is one native
        // arithmetic applies to, else standard (§2002:8.8.4.1.1.3, §2014:8.8.4.1.1.3), whatever the statement's other operations
        // use. An operand that is an operation of its own still renders by the arithmetic the binder stamped on it (AsNum): in
        // `IF D / T * T = BL` the quotient is standard, and the comparison, native for the BINARY-LONG, does not round it to 31 digits.
        using var arithmetic = ctx.NativeArithmeticOperation.Push(
            NativeArithmeticOperations.IsNativeOperand(r.Left) || NativeArithmeticOperations.IsNativeOperand(r.Right));
        using var scope = Scope();
        var nodes = K;
        // Each side renders knowing the OTHER side's static scale (RV-15.68.4-1 half 2):
        // §2023:8.8.4.2.4 compares ALGEBRAIC VALUES, so `IF FUNCTION NUMVAL-C(A) = 0.123456789` must see the
        // function's value at (at least) the literal's 9 fraction digits — the bare receiver-less context
        // floored the exact family at 6 and the relation agreed with a TRUNCATED value no channel should
        // hold. Receiverless STAYS TRUE (the float family keeps its deliberate binary64 compare above);
        // only the working-scale request carries the comparand.
        // ⛔ KEEP AN EXACT WIDE OPERAND: `IF A * B = C * D` over operands whose products pass the Int128
        // carrier compares the EXACT products — §2023:8.8.4.2.4 compares algebraic values, and two products that differ below the
        // SDIDI's 34th digit are not equal; nor are `P - 1` and `FUNCTION NUMVAL ("2") + P`, an exact wide value beside an SDIDI-carried operand
        // (NumX.Exact). A pair with no exact form to compare on lowers to the SDIDI as before.
        // A held value was computed for its own working scale, and a quotient beside it on either side is computed for the same one, so equal expressions are equal values.
        int held = Math.Max(HeldScaleOf(r.Left), HeldScaleOf(r.Right));
        NumX l = num.AsNum(r.Left, ReceiverContext.None with { Scale = Math.Max(held, StaticScaleOf(r.Right)) }, keepWide: true),
             rr = num.AsNum(r.Right, ReceiverContext.None with { Scale = Math.Max(held, StaticScaleOf(r.Left)) }, keepWide: true);
        if (num.CompareWideNode(l, rr) is { } wideCompare)
            return nodes.Against0(r.Op, wideCompare);
        // A float operand under NATIVE arithmetic (D16): compare the algebraic values natively in IEEE double
        // (§2023:8.8.4.2.4 — "When native arithmetic is in effect, comparison proceeds by the rules of native
        // arithmetic."). IEEE NaN-unordered (every relation but != is false) and +0.0 == -0.0 fall out of C# —
        // spec-conformant, no epsilon. A value that may be past the range of binary64 is ordered beside an infinity by
        // OrderBesideBinary64. Under STANDARD-DECIMAL this branch is SKIPPED so the float lifts to SDIDI below.
        // ⛔ NATIVE ARITHMETIC IS A 2002+ RULE: §2002:8.8.4.1.1.3 says "the comparison proceeds by the rules of native
        // arithmetic" of an operand "for which native arithmetic applies", §2014:8.8.4.1.1.3 and §2023:8.8.4.2.4 "comparison proceeds by
        // the rules of native arithmetic" "when native arithmetic is in effect"; §1985:VI.6.3.1.1.1 knows only "a comparison is made
        // with respect to the algebraic value of the operands", so at --std 85 a float operand is lifted and compared decimally below:
        // a float item to its exact value, an engine-produced approximation to its shortest round-trip decimal (NumericRenderer.DecOperand).
        if ((l.Real || rr.Real) && !num.StandardDecimal && DialectBehaviors.IsActive(DialectBehavior.NativeArithmeticComparison, ctx.Data.DialectLevel))
            return num.OrderBesideBinary64(l, rr) is { } order
                ? nodes.CompareValues(r.Op, order, NumNodes.Shared.B.Constant(new PrimitiveType(Primitive.Double), 0.0))
                : nodes.CompareValues(r.Op, NumericRenderer.RealOf(l), NumericRenderer.RealOf(rr));
        l = NumericRenderer.LowerWide(l);
        rr = NumericRenderer.LowerWide(rr);
        // Under standard-decimal, §2023:8.8.4.2.4 requires EACH operand converted to standard-decimal intermediate form
        // and compared decimally — a float lifts via the §2023:8.8.1.5.1 float→SDIDI conversion (DecOperand →
        // CobolDec.FromBinary64: its exact value, so a COMP-2 holding 0.1 is NOT equal to the literal 0.1) and a fixed operand lifts EXACTLY (CobolDec.From), preserving decimal precision that a
        // native (double)-rounded compare would lose. A native STANDARD-DECIMAL intermediate (.Dec) also lands here.
        // So does a fixed-point operand the intermediate may not hold (a floating-point literal of 35 digits, a 16-byte binary item): the
        // comparison is of the converted values (§2023:8.8.4.2.4, §2014:8.8.4.1.1.3), 2.0 for 1.99999999999999999999999999999999999E+0.
        bool convertsLeft = num.StandardConversionRounds(l.Shape), convertsRight = num.StandardConversionRounds(rr.Shape);
        if (l.Dec || rr.Dec || l.Real || rr.Real || convertsLeft || convertsRight)
            return DecRelation(r.Op, num.SidiRoundedNode(l with { Node = num.DecOperandNode(l), Dec = l.Dec || convertsLeft }),
                num.SidiRoundedNode(rr with { Node = num.DecOperandNode(rr), Dec = rr.Dec || convertsRight }));   // §2002:8.8.1.3.1.3 situation 1
        // An UNSIGNED-WIDE operand (a 16-byte unsigned COMP-5 read or the HIGHEST-ALGEBRAIC fold literal —
        // kb/Work R10) compares by algebraic VALUE over the full [0, 2^128) range: CobolNum.CompareU's overload
        // set covers U-vs-U and either mixed order, so the comparison never narrows through the Int128 funnel
        // (which would be loud for exactly the values this relation exists to test).
        if (l.U || rr.U)
            return nodes.Against0(r.Op, CompareU(l, rr));
        int s = Math.Max(l.Scale, rr.Scale);
        // ⛔ DIFFERING SCALES COMPARE WITHOUT WIDENING (§2023:8.8.4.2.4): aligning to the common scale first
        // wraps silently past 38 aligned digits, and IF BIGV > SMLV over legal in-range items would answer FALSE.
        // A comparison has a defined answer for every legal pair (§2023:8.8.4.2.4), so it rides the exact
        // sign-split/magnitude compare — the same shape the unsigned lane above always used.
        if (l.Scale != rr.Scale)
            return nodes.Against0(r.Op, nodes.B.Call(RuntimeRefs.CobolNum.Compare, null, NumNodes.Shared.W(NumericRenderer.AlignNode(l, l.Scale)), nodes.I(l.Scale),
                NumNodes.Shared.W(NumericRenderer.AlignNode(rr, rr.Scale)), nodes.I(rr.Scale)));
        return nodes.CompareValues(r.Op, NumericRenderer.AlignNode(l, s), NumericRenderer.AlignNode(rr, s));
    }

    /// <summary>The relation of two decimal intermediates: <c>CobolDec.CompareEquality</c> for = and &lt;&gt;, <c>CobolDec.CompareOrder</c>
    /// for the four ordering operators, told the three-way result that makes this relation false when an operand is a NaN.</summary>
    private static EmitExpr DecRelation(RelationalOperator op, EmitExpr left, EmitExpr right)
    {
        var nodes = K;
        return nodes.Against0(op, op is RelationalOperator.Equal or RelationalOperator.NotEqual
            ? nodes.B.Call(RuntimeRefs.CobolDec.CompareEquality, null, left, right)
            : nodes.B.Call(RuntimeRefs.CobolDec.CompareOrder, null, left, right,
                nodes.I(op is RelationalOperator.Less or RelationalOperator.LessOrEqual ? 1 : -1)));
    }

    /// <summary><c>CobolNum.CompareU</c> of two scaled values one of which is unsigned-wide: each operand with its own scale, the signed side typed <c>Int128</c> (a bare int literal converts
    /// implicitly to BOTH Int128 and UInt128, so CompareU's (UInt128, Int128) and (UInt128, UInt128) overloads would be ambiguous).</summary>
    private static EmitExpr CompareU(NumX l, NumX rr)
    {
        var b = K.B;
        EmitExpr Signed(NumX x) => NumNodes.Shared.W(x.Node);
        MethodRef method = l.U && rr.U ? RuntimeRefs.CobolNum.CompareU_UInt128_Int32_UInt128_Int32
            : l.U ? RuntimeRefs.CobolNum.CompareU_UInt128_Int32_Int128_Int32
            : RuntimeRefs.CobolNum.CompareU_Int128_Int32_UInt128_Int32;
        return b.Call(method, null, l.U ? l.Node : Signed(l), K.I(l.Scale), rr.U ? rr.Node : Signed(rr), K.I(rr.Scale));
    }

    /// <summary>A relational comparison where one side is a figurative constant — it materializes to the other
    /// operand's category and width (ISO §2023:8.3.3.6.4 GR2 sizes it from the associated operand; §2023:8.8.4.2.1
    /// treats a group anchor as an elementary alphanumeric item): a numeric anchor → ZERO is 0; an alphanumeric/group anchor →
    /// the figurative is a string as long as the anchor's own value is.
    /// <para>⛔ THE WIDTH IS THE ANCHOR'S OWN RUNTIME LENGTH, NEVER A COMPILE-TIME TABLE.
    /// An <c>AnchorWidth</c> switch over operand KINDS is wrong for every arm that is not an
    /// unmodified elementary field: a <c>RefModPlace</c> field would report the BASE item's width where
    /// §2023:8.4.3.3.4 GR5 makes the slice "a unique data item" of the ref-mod's own length (so <c>X(1:1) =
    /// LOW-VALUE</c> over <c>PIC X(2)</c> would compare <c>"\0\0"</c> with <c>"\0"</c> → space-padded → FALSE), a
    /// computed operand would fall through to the <c>_ =&gt; 1</c> default (so <c>FUNCTION UPPER-CASE(A) = ALL "AB"</c>
    /// would compare one character), and with figuratives on BOTH sides each would be sized to the OTHER's length instead
    /// of the §2023:8.3.3.6.4 GR3 b/c length of its own. A ref-mod with computed bounds has no compile-time width at
    /// all, which is why no table can be complete: the sizing belongs where the length is known, in
    /// <c>CobolString.CompareFig</c>.</para></summary>
    internal EmitExpr FigurativeRelational(BoundRelational r)
    {
        using var scope = Scope();
        static bool IsFig(BoundOperand o) => o is BoundFigurative or BoundAllLiteral;
        // A NON-NUMERIC figurative (SPACE/QUOTE/HIGH/LOW-VALUE — anything but ZERO) or an ALL "literal" makes the
        // comparison ALPHANUMERIC even against a numeric item (ISO §2023:8.8.4.2.1 — the figurative is alphanumeric
        // class, so the numeric operand participates via its character image, at its own width).
        static bool NonNumericFig(BoundOperand o) => o is BoundFigurative { Kind: not 'Z' } or BoundAllLiteral;
        BoundOperand anchor = IsFig(r.Left) ? r.Right : r.Left;
        if (IsFig(anchor) || OperandCharacters.IsString(anchor) || NonNumericFig(r.Left) || NonNumericFig(r.Right))
        {
            // ⛔ ONE COMPARISON-CLASS DECISION, MADE FROM BOTH OPERANDS, SHARED WITH THE NON-FIGURATIVE LEG
            // (see RelationalNode's caller — the same call). Deriving the pair's class
            // from the ANCHOR alone and handing the same answer back as the figurative's category
            // would ask CollatingSelection.ForComparison a two-operand question with one operand's answer
            // twice. With an ALPHANUMERIC anchor opposite a NATIONAL figurative that would choose the
            // ALPHANUMERIC program collating sequence: under `ALPHABET AL IS "ZYX…A"` as the PCS,
            // `IF ALL N"AB" < XA` answered 0 while `IF NB < XA` over the identical values answered 1 — the
            // same comparison, opposite answers, because §2023:8.8.4.2.6 ("the alphanumeric operand is treated as
            // though it were converted and moved … to a temporary elementary data item of class national")
            // makes ONE national operand enough to make the whole comparison national.
            var (leftCat, rightCat) = RelationCategories(r.Left, r.Right);
            // A boolean/national comparison exempts the ALPHANUMERIC program collating sequence: boolean
            // comparisons are value comparisons (§2023:8.8.4.2.8) and national comparisons order under the NATIONAL
            // sequence (§2023:8.8.4.2.9 — the D-N3 ordinal identity, or __COLLATE_NAT under a non-native
            // ALPHABET … FOR NATIONAL; the alphanumeric 256-entry weight table would alias national chars
            // through `& 0xFF`). WeightsFor asks ForComparison over the SAME pair, so the collation and the
            // class cannot disagree. A boolean comparison right-extends the shorter operand with boolean ZEROS (§2023:8.8.4.2.8).
            // The figurative materializes category-aware (national/boolean
            // HIGH/LOW-VALUE = the category's own sequence — the explicit national PCS extremes when one is
            // declared, else the D-N3 pin — never the alphanumeric PCS extreme).
            Weights weights = WeightsFor(leftCat, rightCat);
            // BOTH sides figurative — there is no associated data item, so §2023:8.3.3.6.4 GR2 does not apply and
            // GR3 gives each operand its OWN length: one character for a plain figurative word (GR3 b) and
            // literal-1's length for ALL literal-1 (GR3 c). That is exactly each side's SEED, unrepeated.
            // Each side is seeded in ITS OWN category: §2023:8.3.3.6.3 SR2 gives ALL literal-1 its literal's class,
            // and a plain figurative word takes its context's, which RelationCategories resolved.
            if (IsFig(r.Left) && IsFig(r.Right))
                return K.Against0(r.Op, K.Compare(FigSeed(r.Left, leftCat), FigSeed(r.Right, rightCat), weights));
            // ⛔ A LITERAL IS NOT A DATA ITEM BEFORE 2002. §1985:IV.4.2.2.2.3 GRL2.1 repeats a figurative constant only to "the
            // number of character positions in the associated data item" and GRL2.2 and GRL2.3 give one that "is not associated with
            // another data item" its own length: one character, or the length of the literal for ALL literal. §2002:8.3.1.2.5.3 GR2b
            // (VCR row 7.144) extends the association to "a data item, literal, or intermediate result", so only from
            // 2002 is a figurative constant opposite a literal repeated to the literal's size; at --std 85 `ALL "AB"`
            // against "ABAB" is the two characters "AB", compared by the shorter-operand-padded rule.
            if (!DialectBehaviors.IsActive(DialectBehavior.FigurativeAssociatesWithLiteral, ctx.Data.DialectLevel)
                && anchor is BoundStringLiteral or BoundNumericLiteral { FunctionValue: false })
            {
                bool figFirst = IsFig(r.Left);
                EmitExpr seed = FigSeed(figFirst ? r.Left : r.Right, figFirst ? leftCat : rightCat),
                         literal = ComparisonText(anchor, deSign: true);
                return K.Against0(r.Op, K.Compare(figFirst ? seed : literal, figFirst ? literal : seed, weights));
            }
            // Exactly one side figurative — GR2 repeats its seed to the ASSOCIATED operand's own character-position
            // count, which the runtime reads off that operand's own value (§2023:8.4.3.3.4 GR5: a ref-modified
            // operand's positions are the slice's, and with computed bounds they exist only at runtime).
            bool figLeft = IsFig(r.Left);
            // ⛔ deSign, exactly as the direct string relation above does it — the SAME §2023:8.8.4.2.5 comparison,
            // and this arm was the one that never got it (the two-arm dispatch shape sweep).
            // §2023:8.8.4.2.5 moves the numeric integer operand to an item "of the same length in terms of character
            // positions as the NUMBER OF DIGITS in the integer", and §2023:14.9.25.4 GR6a governs that move: "If the
            // sending operand is described as being signed numeric, the operational sign is not moved; if the
            // operational sign occupies a separate character position, that character is not moved and the size
            // of the sending operand is considered to be one less than its actual size." So `IF S9 < SPACE` over
            // PIC S9 compares "9", never an overpunched or sign-carrying image. A no-op for every non-signed-
            // numeric anchor (alphanumeric, numeric-edited — whose EDITED sign is part of its image and stays,
            // §2023:8.8.4.2.1 NOTE — national, boolean), which is why it is unconditional here as it is above.
            EmitExpr fig = FigSeed(figLeft ? r.Left : r.Right, figLeft ? leftCat : rightCat),
                     other = ComparisonText(anchor, deSign: true);
            return K.Against0(r.Op, K.CompareFig(figLeft ? fig : other, figLeft ? other : fig, figLeft, weights));
        }
        // ⛔ ZERO OPPOSITE A NUMERIC ANCHOR IS THE NUMERIC LITERAL 0 — §2023:8.3.3.6.4 GR4 makes ZERO "the numeric value" 0 in a numeric
        // context, and §2023:8.8.4.2.4 compares algebraic values, so `IF X = ZERO` and `IF X = 0` are ONE comparison and take the ONE
        // numeric renderer: its exact-wide, SDIDI, unsigned-wide and native-arithmetic arms (a second,
        // partial copy would raise EC-SIZE-OVERFLOW past the Int128 carrier and truncate an SDIDI operand to scale 0).
        // The numeric renderer reads a ZERO operand as the unscaled integer 0 (NumericRenderer.Visit(BoundFigurative)).
        return NumericRelationalNode(r);
    }

    /// <summary>An operand's STRING data category for the relation dispatch. ⛔ THE BODY LIVES IN
    /// <see cref="CollatingSelection.OperandCategory"/>: §2023:14.9.13.3 SR3 asks the SAME question at
    /// BIND time — "the literals or identifiers specified in the THROUGH phrase are of class alphabetic,
    /// alphanumeric, or national" — and a second copy in the binder would be two readings of one category rule.
    /// This alias lets the renderer's many call sites
    /// read as the renderer's own question.</summary>
    internal static PicCategory? StringCategoryOf(BoundOperand o) => CollatingSelection.OperandCategory(o);

    /// <summary>⛔ THE PAIR OF CATEGORIES A RELATION'S COMPARISON CLASS IS CHOSEN FROM — written down ONCE and
    /// consumed by BOTH relation legs (<see cref="RelationalCore"/>'s caller and
    /// <see cref="FigurativeRelational"/>), so neither can decide half of §2023:8.8.4.2 from one operand.
    /// <para>The only operand shape with no category of its own is a plain figurative WORD, and ISO §2023:8.3.3.6.4
    /// GR1 gives it exactly THREE readings, not its neighbour's category: "When a figurative constant is used
    /// in a context requiring national characters, the figurative constant represents a national character
    /// value … Otherwise, when a figurative constant represents a character value, the figurative constant
    /// represents an alphanumeric character value" — plus GR4's boolean reading of ZERO, the one figurative
    /// with a boolean form. So <see cref="FigurativeCategory"/> maps the context to National, Boolean or
    /// ALPHANUMERIC, and a NUMERIC neighbour yields alphanumeric, which is precisely §2023:8.8.4.2.5's case: the
    /// numeric integer operand is moved to an item "of the same class and usage as the alphanumeric … operand"
    /// and §2023:8.8.4.2.7 then collates the pair under the alphanumeric program collating sequence.
    /// ⛔ Inheriting the raw category instead would make <c>IF N9 &lt; SPACE</c> a NUMERIC comparison and drop
    /// the program collating sequence from it — NIST NC215A SEQ-TEST-GF-6/-7.</para>
    /// <para>⚠ <c>ALL literal-1</c> does NOT take its context: §2023:8.3.3.6.3 SR2 — "Literal-1 shall be an
    /// alphanumeric, boolean, or national literal" — gives it its literal's own class, which
    /// <see cref="StringCategoryOf"/> already reports, and treating it as context-less is exactly how
    /// <c>ALL N"AB"</c> would be compared under the ALPHANUMERIC program collating sequence.</para>
    /// <para>⚠ A NON-figurative operand with no category — an error node, a picture-less leaf — is left null
    /// and NOT given its neighbour's: <c>CollatingSelection.ForComparison</c> reads null as the alphanumeric
    /// branch, which is the documented fail-open direction.</para></summary>
    private static (PicCategory? Left, PicCategory? Right) RelationCategories(BoundOperand left, BoundOperand right)
    {
        PicCategory? l = StringCategoryOf(left), r = StringCategoryOf(right);
        return (l ?? (left is BoundFigurative ? FigurativeCategory(r) : null),
                r ?? (right is BoundFigurative ? FigurativeCategory(l) : null));
    }

    /// <summary>ISO §2023:8.8.4.2's category of a figurative constant WORD standing opposite an operand of
    /// <paramref name="context"/> — §2023:8.3.3.6.4 GR1's national-or-alphanumeric split, with GR4's boolean reading
    /// of ZERO (the class mix is bind-rejected COBOL0844, so only ZERO reaches a boolean context).</summary>
    private static PicCategory FigurativeCategory(PicCategory? context) =>
        context is PicCategory.National or PicCategory.Boolean ? context.Value : PicCategory.Alphanumeric;

    /// <summary>The collating argument a relation between operands of categories <paramref name="leftCategory"/> and <paramref name="rightCategory"/> takes —
    /// the program's alphanumeric carrier, the national one, boolean zero padding or the native sequence — chosen through the ONE comparison-class rule
    /// (<c>CollatingSelection.ForComparison</c>): §2023:8.8.4.2.7 collates an alphanumeric comparison, §2023:8.8.4.2.9 a national one under the national sequence, and
    /// §2023:8.8.4.2.8 / §2023:8.8.4.2.4 collate NEITHER a boolean nor a numeric comparison — a boolean operand under the alphanumeric weight table would let an alphabet that
    /// reorders '0' and '1' invert a boolean test.
    /// <para>⛔ BOTH operands, always. A comparison's rule is not a property of one side: §2023:8.8.4.2.5 makes a numeric-DISPLAY operand compared with an alphanumeric one an
    /// ALPHANUMERIC comparison, so asking only the numeric side returns "no sequence" and silently drops the PROGRAM COLLATING SEQUENCE (NIST NC215A
    /// <c>IF NINE-DU-9V0-1 &lt; SPACE</c>). Pass each item's OPERAND picture's (<c>DataItem.OperandPic</c>) category, so a bit / national GROUP is classified as the elementary
    /// operand §2023:13.18.29.4 GR1b/GR2b makes it; a figurative constant has no category of its own and takes its context's (§2023:8.3.3.6.4 GR1).</para></summary>
    internal Weights WeightsFor(PicCategory? leftCategory, PicCategory? rightCategory) =>
        CollatingSelection.ForComparison(leftCategory, rightCategory) switch
        {
            CollatingClass.National => NationalWeights,
            CollatingClass.Alphanumeric => ProgramWeights,
            CollatingClass.Boolean => Weights.Boolean,
            _ => Weights.Native,
        };

    /// <summary>The program's alphanumeric collating carrier (§2023:12.3.6.4 GR11), or the native sequence when no PROGRAM COLLATING SEQUENCE is declared.</summary>
    internal Weights ProgramWeights => ctx.Data.Configuration.Collating is null ? Weights.Native : new(CollationField(national: false));

    /// <summary>The NATIONAL twin of <see cref="ProgramWeights"/> (§2023:12.3.6.4 GR9/GR11): a non-native NATIONAL sequence's carrier, else the native one (the D-N3 ordinal identity).</summary>
    internal Weights NationalWeights => ctx.Data.Configuration.NationalCollating is null ? Weights.Native : new(CollationField(national: true));

    /// <summary>The unit's <c>CobolCollation</c> carrier field (<see cref="ObjectComputerEmit.CollationCarrier"/>), the national one when <paramref name="national"/>.</summary>
    private EmitExpr CollationField(bool national)
    {
        using var scope = Scope();   // a carrier is asked for outside a condition's build too (the report section's CONTROL break test)
        return ObjectComputerEmit.CollationCarrier(K.B, ctx.RequiredTree("a collating carrier"), national);
    }

    /// <summary>The §2023:8.5.1.12 carrier of a group operand that meets a variable-length group, in its own shape (<see cref="PlaceTree.VarGroupOperand"/>), or null when the
    /// operand cannot be composed.</summary>
    private (EmitExpr Carrier, GroupAtom[] Shape)? VarGroupOperand(Place group, string variableContext, string fixedContext)
    {
        var tree = ctx.RequiredTree("a variable-length group comparison");
        using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
        return tree.Places.VarGroupOperand(group, variableContext, fixedContext);
    }

    /// <summary>Read a relation operand as a '0'/'1' boolean string (for a boolean-expression relation): a
    /// boolean expression via <see cref="BooleanRenderer"/>, a boolean field via its <c>Place.Read()</c>, a
    /// boolean literal via its value, and figurative ZERO as "0" (CobolBool.Equal zero-extends it to the other
    /// operand's width — §2023:8.3.3.6.4 GR4 boolean zeros).</summary>
    private EmitExpr BoolRead(BoundOperand o) => o switch
    {
        BoundBoolOperand b => BooleanRenderer.Node(b.Expr, num),
        // A bit GROUP's boolean value is its bit string (AsBits), not the struct.
        BoundFieldOperand f => new OperandCharacters(num).BooleanItemRead(f.Place),
        BoundStringLiteral { Category: PicCategory.Boolean } s => K.S(s.Value),
        BoundFigurative { Kind: 'Z' } => K.S("0"),
        // A boolean-result function reference — its '0'/'1' image through the ONE string channel.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Boolean } } => new OperandCharacters(num).AsString(o),
        _ => K.Loud(new PrimitiveType(Primitive.String), $"boolean relation operand '{o.GetType().Name}'"),
    };

    /// <summary>A figurative operand's SEED — the string §2023:8.3.3.6.4 GR2 repeats to the associated operand's
    /// character-position count, and (unrepeated) the whole of its GR3 b/c value when nothing sizes it: ONE fill
    /// character for a figurative word, literal-1 for <c>ALL literal-1</c>. PCS-aware for alphanumeric anchors —
    /// HIGH-/LOW-VALUE are the program sequence's extreme characters (§2023:8.3.3.6.4 GR6/GR7) — while a
    /// national/boolean anchor reads its OWN sequence (the D-N3 pin), through the ONE fill service.
    /// ⛔ No width here by construction: sizing is <c>CobolString.CompareFig</c>'s.</summary>
    private EmitExpr FigSeed(BoundOperand op, PicCategory? anchorCat) => op switch
    {
        BoundFigurative f => K.S(MoveClassifier.FillFor(f, anchorCat ?? PicCategory.Alphanumeric).ToString()),
        BoundAllLiteral a => K.S(a.Literal),
        // Unreachable by construction — both call sites select an operand that already satisfied IsFig. Loud
        // rather than a silent fall-through to the operand's own text, which would look like a working
        // comparison while sizing nothing (the failure shape this whole change exists to remove).
        _ => K.Loud(new PrimitiveType(Primitive.String), $"figurative seed for '{op.GetType().Name}'"),
    };

    private EmitExpr SignNode(BoundSignCondition s)
    {
        using var scope = Scope();
        var nodes = K;
        var b = nodes.B;
        // §2023:14.6.13.2 GR3 dash-2: a float sending item referenced in a SIGN condition is EXEMPT from
        // EC-DATA-NOT-FINITE — render the whole operand sub-tree with the finiteness wrap suppressed (a NaN/±Inf
        // sign test is well-defined: NaN is neither >0, <0, nor ==0, so a compound sibling like `AND Y > 0.0`
        // still raises on its own read).
        // ⛔ RULE 2 HAS NO SUCH DASH, and SendingRef is what lets the two lists differ: a
        // FIXED-POINT sending item in a sign condition IS still checked for EC-DATA-INCOMPATIBLE. The asymmetry
        // is the standard's own — §2023:8.8.4.7.4 GR2 gives a float sign test a defined answer for NaN by reading the
        // IEEE sign bit, and there is no corresponding rule making `IF N IS POSITIVE` meaningful over digits that
        // are not digits.
        NumX v = num.Render(s.Expr, ReceiverContext.None with { Scale = HeldScaleOf(s.Expr) }, SendingRef.SignCondition);
        // The relation of the sign test: the sign of the value against zero (POSITIVE: > 0, NEGATIVE: < 0, ZERO: == 0).
        RelationalOperator op = s.Kind switch { 'P' => RelationalOperator.Greater, 'N' => RelationalOperator.Less, _ => RelationalOperator.Equal };
        EmitExpr test;
        // §2023:8.8.4.7.4 GR2 (Format 2 — a bare standard-float name): POSITIVE/NEGATIVE test the IEEE sign BIT, not the
        // algebraic value, "regardless of whether the content would evaluate to true in a NUMERIC class test or a
        // ZERO sign test" — so +0.0 IS POSITIVE and −0.0 IS NEGATIVE. double.IsNegative reads the sign bit (true for
        // −0.0 and a negative-signed NaN; false for +0.0). ZERO (GR2c) is sign-agnostic. Format 1 keeps the algebraic
        // test. Widening FLOAT-SHORT→double preserves the sign of zero and NaN, so the single-precision case is covered.
        if (s.Format2Float)
        {
            EmitExpr real = NumericRenderer.RealOf(v);
            test = s.Kind switch
            {
                'P' => nodes.Not(b.Call(RuntimeRefs.Double.IsNegative, null, real)),
                'N' => b.Call(RuntimeRefs.Double.IsNegative, null, real),
                _ => b.Binary(BinaryOp.Equal, real, b.Constant(new PrimitiveType(Primitive.Double), 0.0)),
            };
        }
        // An unsigned-wide operand (kb/Work R10) tests its sign by VALUE over the full range via CompareU —
        // C# defines no UInt128-vs-int operator, and the Widen funnel would be loud for exactly the large
        // values a sign test must accept. (NEGATIVE is structurally false for an unsigned item; the compare
        // form keeps the three kinds one mechanism.)
        // (The zero is typed Int128 — an int constant converts implicitly to BOTH Int128 and UInt128, and the
        // untyped form is a CS0121 ambiguity in the generated code.)
        else if (v.U)
            test = nodes.Against0(op, b.Call(RuntimeRefs.CobolNum.CompareU_UInt128_Int32_Int128_Int32, null, v.Node, nodes.I(0), NumNodes.Shared.W(nodes.I(0)), nodes.I(0)));
        // An SDIDI intermediate (§2023:8.8.1.5.2 — every STANDARD-DECIMAL arithmetic expression, and under native
        // arithmetic an integer power) is compared with zero as the relation is, a NaN included (DecRelation): exact at every
        // exponent, and never a landing that could overflow (`IF 9 ** TWO + (180 - 90) IS
        // NOT POSITIVE`, NIST NC250A, must not be a Roslyn CS0019 on `CobolDec > 0`).
        // A sign test compares the item to zero: §2002:8.8.1.3.1.3 situation 1
        else if (v.Dec)
            test = DecRelation(op, num.SidiRoundedNode(v), NumNodes.Shared.DecFrom(nodes.I(0), 0));
        else
            test = nodes.CompareValues(op, v.Node, v.Node.Type switch
            {
                PrimitiveType { Kind: Primitive.Int64 } => b.Constant(ConditionNodes.LongType, 0L),
                PrimitiveType { Kind: Primitive.Double } => b.Constant(new PrimitiveType(Primitive.Double), 0.0),   // a float intermediate (D16) compares natively
                _ => nodes.I(0),
            });
        return nodes.Negated(test, s.Negated);
    }

    /// <summary>The statically known fraction-digit count of a relation operand — a numeric literal's digits
    /// right of the decimal point in either notation (<c>1.0E-20</c> has twenty-one: the exponent moves the point, §2023:8.3.3.3.3 GR5), a field's declared scale (a numeric-edited comparand cannot appear in a
    /// NUMERIC relation, so the bare <c>PicInfo</c> scale suffices) — 0 when the shape carries no static scale,
    /// which is the blanket default. Feeds the OTHER side's working-scale request (RV-15.68.4-1):
    /// over-asking is safe (the Int128-headroom cap binds), under-asking makes the relation agree with a
    /// truncated value.</summary>
    private static int StaticScaleOf(BoundOperand op) => op switch
    {
        BoundNumericLiteral nl => NumericLiteral.TryUnscaledParts(nl.Text, out _, out int scale) ? Math.Max(scale, 0) : 0,
        BoundFieldOperand f => f.Place.Item.OperandPic?.Scale ?? 0,
        _ => 0,
    };

    /// <summary>The working scale of the held values an operand or expression reads (<see cref="BoundHeldValue.WorkingScale"/>), at any depth; 0 when it reads none.</summary>
    private static int HeldScaleOf(object operand) =>
        BoundValueWalk.SelfAndDescendants(operand).OfType<BoundHeldValue>().Select(held => held.WorkingScale).DefaultIfEmpty(0).Max();
}
