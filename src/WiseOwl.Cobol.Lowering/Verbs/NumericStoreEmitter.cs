// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ONE STORE OF AN ARITHMETIC VALUE INTO A RECEIVER (ISO §2023:14.7.4, §2023:14.7.5, §2023:14.7.7), by the receiver's category: a floating-point numeric-edited,
/// a locale-edited, a masked numeric-edited, a binary floating-point or a fixed-point resultant. Every arithmetic statement stores through it, and so does every verb that
/// stores a count or a length into a receiver of its own (SET, READ, STRING, INSPECT, SORT, the messaging and table-hold verbs). The landing is CHECKED while the statement
/// being built takes EC-SIZE-TRUNCATION (<see cref="SizeScope.LandingFlag"/> of <see cref="EcState.SizeScope"/>, the statement scratch the size-error scope writes), the
/// plain one otherwise; the store reads nothing else of that scope (DESIGN-architecture-review §8.3 (22)).
/// </summary>
internal sealed class NumericStoreEmitter(EmitContext ctx, NumericRenderer num, EcState ecState)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    private EmitBuilder B => ctx.NodeBuilder;
    private NumNodes K => new(B);

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitStmt Assign(Local local, EmitExpr value) => B.Do(B.Store(B.LocalAt(local), value));
    private EmitExpr Not(EmitExpr e) => B.Unary(UnaryOp.Not, e);
    private EmitExpr Mode(CobolRounding mode) => B.Constant(RuntimeRefs.Types.CobolRounding, (int)mode);
    private EmitExpr Int(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    private EmitExpr Str(string? value) => B.Constant(Text, value);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    /// <summary>Store an arithmetic result into a numeric target place, rounding to the receiver scale with
    /// <paramref name="mode"/> (the receiver's ROUNDED phrase, ISO §2023:14.7.4), for the verbs that store a count or a length into a receiver of
    /// theirs (<c>SET</c>, <c>READ</c>, <c>STRING</c>, <c>INSPECT</c>…): <see cref="StoreNodes"/>, built in the arithmetic family's scope. Outside an ON SIZE ERROR
    /// statement it is the plain <c>Store</c>.</summary>
    public ImmutableArray<EmitStmt> StoreArith(Place target, NumX value, CobolRounding mode)
    {
        using var family = B.Family(EmitFamily.Arithmetic);
        return StoreNodes(target, value, mode);
    }

    /// <summary>The place's content plus or minus <paramref name="amount"/>, stored back unchecked: the addition of a statement that is no arithmetic
    /// statement (SET UP or DOWN BY, a PERFORM VARYING augment, the TALLYING counters of INSPECT and UNSTRING). A sum past the native carrier lands with every
    /// digit the place can use, as an arithmetic statement's does.</summary>
    public ImmutableArray<EmitStmt> StoreSum(Place target, string op, NumX amount)
    {
        using var family = B.Family(EmitFamily.Arithmetic);
        NumX sum = num.Combine(num.FieldNum(target), op, amount, ReceiverContext.None, keepWide: true);
        sum = target.Item.Pic is { IsFloatingPointReceiver: true } ? NumericRenderer.ExactWhole(sum)
            : NumericRenderer.TransferWide(sum, ScaleOf(target), CobolRounding.Truncation, checkedTransfer: false,
                target.Item.Pic is { IsUnsignedWideBinary: true }, target.Item.Pic?.NativeBinaryBits ?? 0);
        return StoreNodes(target, sum, CobolRounding.Truncation);
    }

    /// <summary>Store an arithmetic result into a numeric target place, rounding to the receiver scale with
    /// <paramref name="mode"/> (the receiver's ROUNDED phrase, ISO §2023:14.7.4), in the family scope its caller has open (an arithmetic statement's receiver store,
    /// which may stand inside a receiver's object-property accessors). Inside an ON SIZE ERROR statement
    /// (<see cref="SizeScope.LandingFlag"/> set) it uses the checked <c>TryStore</c> — on overflow / PROHIBITED-inexact
    /// it sets the flag and leaves the receiver unchanged (§2023:14.7.5); otherwise the plain <c>Store</c>.</summary>
    internal ImmutableArray<EmitStmt> StoreNodes(Place target, NumX value, CobolRounding mode)
    {
        var item = target.Item;
        // ⛔ A LONE FLOATING-POINT OPERAND IS AN SDIDI TOO. Under a standard-decimal mode every operation
        // yields the SDIDI, so a float ITEM reaches this funnel as a binary64 only when it is the whole expression
        // (`COMPUTE R = F`; ADD Format 2 always writes two addends): §2023:8.8.1.5.1 makes standard-decimal the method of evaluating "an arithmetic
        // expression, an arithmetic statement", and §2023:8.8.1.5.2 GR1 converts "any operand of an arithmetic expression", a
        // lone one included. It lifts through the ONE conversion (CobolDec.FromBinary64) every other float operand uses,
        // instead of landing natively where `F + 0` converted: the two statements then store one value.
        if (num.StandardDecimal && value.Carrier is Binary64Carrier)
            value = new NumX(num.DecOperandNode(value), new SdidiCarrier());
        // ⛔ §2023:14.7.4.3 RULE 7 HAS NO GATE HERE, AND NEEDS NONE. "If the PROHIBITED
        // phrase is specified, and the arithmetic value cannot be represented exactly in the resultant identifier, the
        // EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the content of the
        // resultant identifier is unchanged": every landing an arm below writes asks it in its own rounding decision,
        // checked or not — a Try form answers false, any other raises CobolSizeError.ProhibitedInexact before a value
        // exists to store (RoundingRule over CobolNum.RoundDiv, DecUnscaled.RoundFromRemainder, FloatResultant, CobolEdit's floating
        // store). GuardedStore keeps the receiver of an unchecked statement unchanged (KeepsOnProhibitedInexact). The value is read ONCE.
        //
        // A numeric-edited receiver stores the EDITED image of the result (ISO §2023:14.7.7 — arithmetic results store
        // per the MOVE editing rules). ROUNDED applies BEFORE editing: the value is rescaled to the mask's
        // fraction scale with the receiver's mode (§2023:14.7.4), then formatted.
        if (item.Pic is { Category: PicCategory.NumericEdited, IsFloatEdited: true } fpic)
            return FloatEditedStore(target, fpic, value, mode);
        // A format-2 (LOCALE) numeric-edited resultant: the edit is the locale's LC_MONETARY at
        // store time (§2023:13.18.40.5 GR9–r15) and the scale the PICTURE's. Under ON SIZE ERROR / EC-SIZE the digit
        // CAPACITY (the picture's integer positions) is the size error condition — EC-SIZE-TRUNCATION — while
        // EC-LOCALE-SIZE (r14 b's character truncation into the SIZE-declared item) is a DISTINCT condition the
        // edit itself raises; both can arise on one store. This arm sits BEFORE the mask arm: a locale item has
        // no EditMask.
        if (item.Pic is { LocaleEdit: not null } lpic)
            return EditedStore(target, value, mode, ScaleOf(target), lpic.LocaleEdit);
        if (item.Pic is { Category: PicCategory.NumericEdited, EditMask: not null })
        {
            // The ONE receiver-scale rule (PicInfo.ReceiverScale: the MASK's fraction scale) and the ONE edited
            // landing, NumericRenderer.EditedLandingNode, which the LOCALE arm above shares: under ON SIZE
            // ERROR / EC-SIZE it is the CHECKED landing, so a PROHIBITED-inexact narrowing (ISO §2023:14.7.4.3 GR7) and a
            // value past the carrier are size errors and the receiver stays UNCHANGED, as for every receiver category;
            // the no-phrase landing keeps the low-order digits, as the numeric store does. Under ON SIZE ERROR an edited
            // resultant is capacity-checked too (ISO §2023:14.7.5 case 3 + storing rule 2): an aligned |value| exceeding the mask's
            // digit positions sets the flag and leaves the receiver UNCHANGED — Format's silent high-order truncation is MOVE behavior
            // only (§2023:14.9.25).
            return EditedStore(target, value, mode, ScaleOf(target), null);
        }
        // A FLOATING-POINT resultant identifier (COMP-1/2, FLOAT-*, D16) — the float arm of THIS store, sharing the
        // fixed arm's two rules rather than restating them: the receiver's §2023:14.7.4.3 mode rounds
        // the value into the binary format (rule 10's implied TRUNCATION, rules 3–9, rule 7's PROHIBITED as an
        // exactness test), and under ON SIZE ERROR / EC-SIZE checking a value further from zero than the format
        // permits is the §2023:14.7.5 case-3 size error, receiver unchanged, EC-SIZE-TRUNCATION (no-phrase rule 4), one nearer
        // to zero the case-4 one where the edition says so (FloatUnderflow) —
        // the SAME condition name the fixed arm latches below. It is not a bare IEEE round-to-nearest cast, which
        // would ignore the mode and never raise. The rounding itself is ONE runtime rule, FloatResultant.
        if (item.Pic is { IsFloat: true } floatPic)
            return FloatStore(target, floatPic, value, mode);
        if (item.Pic is not { Category: PicCategory.Numeric, IsFloat: false })
            throw new InvalidOperationException($"arithmetic into a non-fixed-point target '{item.CobolName}'");
        return FixedStore(target, value, mode);
    }

    /// <summary>The statement the failed checked landing runs: the flag set, and under EC-SIZE checking the Table 13 condition latched — "significant digits truncated in
    /// store" is EC-SIZE-TRUNCATION (§2023:14.7.5 case 3).</summary>
    private EmitStmt OnFail(SizeScope scope) =>
        scope.Ec is { } ecn
            ? B.Block(Assign(scope.LandingFlag!, Flag(true)), Assign(ecn, Str("EC-SIZE-TRUNCATION")))
            : Assign(scope.LandingFlag!, Flag(true));

    /// <summary>The checked landing of a FLOATING-POINT resultant (<paramref name="floatPic"/>): <paramref name="tried"/> is the <c>bool</c> call for an answer of
    /// <see cref="FloatUnderflow"/>, the value and the local it lands in. ⛔ UNDER <c>NOT ON SIZE ERROR</c> ALONE an underflow is the size error condition, so the resultant
    /// is unchanged and the phrase is ignored, but "a SIZE ERROR phrase is not specified", and §2023:14.7.5's no-phrase rule 5 sets EC-SIZE-TRUNCATION only while rounding is
    /// PROHIBITED. The failure then latches the name only for a value that a landing without the underflow refuses too; the value is held once for the two.</summary>
    private ImmutableArray<EmitStmt> FloatLanding(SizeScope scope, PicInfo floatPic, NumX value, EmitType landedType, Func<NumX, bool, EmitExpr, EmitExpr> tried,
        Func<EmitExpr, EmitStmt> store)
    {
        bool underflow = FloatUnderflow.IsSizeError(ctx, floatPic, scope.Phrase);
        var landed = NewLocal(ctx.Names.Next(NameStems.StoredValue), landedType);
        if (!underflow || scope is not { NotPhraseOnly: true, Ec: { } ecn } || FloatUnderflow.IsSizeError(ctx, floatPic, phrase: false))
            return CheckedLanding(scope, landed, at => tried(value, underflow, at), store);
        var held = NewLocal(ctx.Names.Next(NameStems.StoredValue), value.Node.Type);
        var heldValue = value with { Node = Load(held) };
        var retried = NewLocal(ctx.Names.Next(NameStems.StoredValue), landedType);
        EmitExpr Out(Local local) => B.AddressOf(B.LocalAt(local), EmitRefKind.Out);
        var failure = B.Block(Assign(scope.LandingFlag!, Flag(true)), B.LocalDecl(retried),
            Assign(ecn, B.Conditional(tried(heldValue, false, Out(retried)), Str(""), Str("EC-SIZE-TRUNCATION"))));
        var success = store(Load(landed));
        return [B.LocalDecl(held, value.Node), B.LocalDecl(landed), B.If(Not(tried(heldValue, true, Out(landed))), failure, B.Block(success))];
    }

    /// <summary>The checked landing's shape: a <c>bool</c> call <paramref name="tried"/> that declares <paramref name="landed"/>, the failure arm, and the store on success.</summary>
    private ImmutableArray<EmitStmt> CheckedLanding(SizeScope scope, Local landed, Func<EmitExpr, EmitExpr> tried, Func<EmitExpr, EmitStmt> store)
    {
        var declaration = B.LocalDecl(landed);
        var success = store(Load(landed));
        return [declaration, B.If(Not(tried(B.AddressOf(B.LocalAt(landed), EmitRefKind.Out))), B.Block(OnFail(scope)), B.Block(success))];
    }

    // ── a fixed-point receiver ────────────────────────────────────────────────────────────────────────────────────────────────

    private ImmutableArray<EmitStmt> FixedStore(Place target, NumX value, CobolRounding mode)
    {
        var item = target.Item;
        var profile = ctx.RequiredTree("an arithmetic store").Places.Profile(item);
        // A float (Real) arithmetic result lands into this FIXED receiver via the runtime's ToScaled at the receiver
        // scale with the receiver's ROUNDED mode (D16), then flows through the ordinary store funnel (rescale
        // identity ⇒ no double-rounding; capacity + SIZE ERROR still apply). A STANDARD-DECIMAL intermediate stores
        // through the SDIDI overloads (the §2023:14.7 final transfer). The ONE carrier switch; the landing's form is the statement's —
        // CHECKED under ON SIZE ERROR / EC-SIZE checking (the branch below), the low-order digits for the no-phrase store.
        int recvScale = item.Pic!.Scale;
        if (ecState.SizeScope is { LandingFlag: not null } scope)
        {
            // Intermediate long-engine overflow is detected upstream by the checked multiply the renderer emits in a size-error
            // context (the checked multiply → OverflowException, caught by the statement's try, §2023:14.7.5 case 5). The value is not
            // wrapped in checked(...) here: a constant subexpression would then overflow at COMPILE time (CS0220) and reject valid COBOL.
            // ROUNDED MODE PROHIBITED and an inexact transfer is a size error that leaves the receiver UNCHANGED
            // (§2023:14.7.4.3 GR7 — the ROUNDED phrase's rule, not §2023:14.7.5's): TryStore answers false for a scaled value,
            // and a float or SDIDI value's landing raises it inside the statement's catch.
            return CheckedLanding(scope, NewLocal(ctx.Names.Next(NameStems.StoredValue), Wide),
                landed => value.Carrier switch
                {
                    SdidiCarrier => B.Call(RuntimeRefs.FixedPointStore.TryStore_CobolDec_RefNumProfile_CobolRounding_RefInt128, null, value.Node, profile, Mode(mode), landed),
                    Binary64Carrier real => B.Call(RuntimeRefs.FixedPointStore.TryStore_Int128_Int32_RefNumProfile_CobolRounding_RefInt128, null,
                        K.FloatToScaled(value.Node, real.Approximate, recvScale, mode, true), Int(recvScale), profile, Mode(mode), landed),
                    UnsignedWideCarrier => B.Call(RuntimeRefs.FixedPointStore.TryStoreU, null, value.Node, Int(value.Scale), profile, Mode(mode), landed),
                    ScaledCarrier => B.Call(RuntimeRefs.FixedPointStore.TryStore_Int128_Int32_RefNumProfile_CobolRounding_RefInt128, null,
                        NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale), profile, Mode(mode), landed),
                    WideCarrier or ExactCarrier => throw value.Carrier.Unsettled(),
                },
                stored => WriteCarrier(target, stored));
        }
        var store = value.Carrier switch
        {
            SdidiCarrier => B.Call(RuntimeRefs.FixedPointStore.Store_CobolDec_RefNumProfile_CobolRounding, null, value.Node, profile, Mode(mode)),
            Binary64Carrier real => B.Call(RuntimeRefs.FixedPointStore.Store_Int128_Int32_RefNumProfile_CobolRounding, null,
                K.FloatToScaled(value.Node, real.Approximate, recvScale, mode, false), Int(recvScale), profile, Mode(mode)),
            UnsignedWideCarrier => B.Call(RuntimeRefs.FixedPointStore.StoreU, null, value.Node, Int(value.Scale), profile, Mode(mode)),
            ScaledCarrier => B.Call(RuntimeRefs.FixedPointStore.Store_Int128_Int32_RefNumProfile_CobolRounding, null,
                NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale), profile, Mode(mode)),
            WideCarrier or ExactCarrier => throw value.Carrier.Unsettled(),
        };
        return [WriteCarrier(target, store)];
    }

    /// <summary>The store of the <c>Int128</c> a store returned, or a float carrier, into its receiver: <see cref="PlaceTree.WriteCarrier"/>, the one carrier store.</summary>
    private EmitStmt WriteCarrier(Place target, EmitExpr carrier) => Places.WriteCarrier(target, carrier);

    /// <summary>The store of <paramref name="value"/>, already in the receiver's own form (an edited image, a boolean image), into <paramref name="target"/>.</summary>
    private EmitStmt WritePlace(Place target, EmitExpr value) => Places.Write(target, value);

    /// <summary>The places of the unit's tree, which every arithmetic store writes through.</summary>
    private PlaceTree Places => ctx.RequiredTree("NumericStoreEmitter").Places;

    // ── a floating-point receiver ─────────────────────────────────────────────────────────────────────────────────────────────

    private ImmutableArray<EmitStmt> FloatStore(Place target, PicInfo floatPic, NumX value, CobolRounding mode)
    {
        // A WINDOWED float receiver (Tier-B / image-stored) re-encodes the landed value as its IEEE window bytes; a native
        // receiver keeps the bare cast.
        var carrier = new PrimitiveType(floatPic.IsSingle ? Primitive.Single : Primitive.Double);
        EmitStmt Store(EmitExpr landed) =>
            WriteCarrier(target, B.Convert(landed, carrier, carrier.Kind == Primitive.Double ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked));
        var (entry, tryEntry, _, leading) = K.FloatResultantEntry(value);
        if (ecState.SizeScope is { LandingFlag: not null } scope)
            return FloatLanding(scope, floatPic, value, new PrimitiveType(Primitive.Double),
                (v, underflow, landed) => B.Call(tryEntry, null, [.. K.FloatResultantEntry(v).Leading, Mode(mode), Flag(floatPic.IsSingle), Flag(underflow), landed]), Store);
        return [Store(B.Call(entry, null, [.. leading, Mode(mode), Flag(floatPic.IsSingle)]))];
    }

    // ── a numeric-edited receiver ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A FLOATING-POINT numeric-edited resultant (D21): the exact result normalizes into the mask, and the
    /// receiver's §2023:14.7.4.3 mode rounds the SIGNIFICAND to the mask's digits — a fixed-point
    /// receiver rounds at its fraction scale, this one at its significand's last digit, by the same rules 3 to
    /// 10 (rule 4: "rounded to the nearest value that can be represented in the resultant identifier"). The
    /// PROHIBITED test (rule 7) is the same question asked of the same significand: TryFormatFloat answers it
    /// false, and the unchecked FormatFloatStore raises it. Under ON SIZE ERROR / EC-SIZE a value further from zero than the mask
    /// permits, one nearer to zero where the edition says so (<see cref="FloatUnderflow"/>), and an inexact PROHIBITED, are the size error
    /// condition (§2023:14.7.5 cases 3 and 4 — the receiver unchanged; EC-SIZE-TRUNCATION like every sibling arm); without them the MOVE disposition (overflow → the
    /// pinned image, underflow → zero) stands, rounded, and an inexact PROHIBITED keeps the receiver (rule 7).</summary>
    private ImmutableArray<EmitStmt> FloatEditedStore(Place target, PicInfo pic, NumX value, CobolRounding mode)
    {
        value = NumericMove.RoundedWithinIntermediate(ctx, value, pic, mode);
        if (ecState.SizeScope is { LandingFlag: not null } scope)
            return FloatLanding(scope, pic, value, Text,
                (v, underflow, landed) => NumericMove.TryEditedFloat(ctx, B, v, target.Item, mode, underflow, landed), image => WritePlace(target, image));
        return [WritePlace(target, NumericMove.EditedFloat(ctx, B, value, target.Item, mode))];
    }

    /// <summary>A fixed-point numeric-edited resultant (a mask's, or a format-2 LOCALE picture's when <paramref name="locale"/> is set) stores the EDITED image of the
    /// value landed at the receiver's scale (<see cref="NumericRenderer.EditedLandingNode"/>, the checked landing under ON SIZE ERROR / EC-SIZE checking, where the
    /// capacity-checked <c>TryFormat</c> answers false for a value the mask cannot hold). Without checking the mask keeps the low-order digits, except under
    /// ROUNDED MODE IS PROHIBITED, whose rule 7 refuses a value the mask cannot hold (<see cref="NumericMove.EditedOrProhibited"/>).</summary>
    private ImmutableArray<EmitStmt> EditedStore(Place target, NumX value, CobolRounding mode, int scale, LocaleEditSpec? locale)
    {
        var item = target.Item;
        var pic = item.Pic!;
        if (ecState.SizeScope is { LandingFlag: not null } scope)
        {
            var landed = new NumValue(NumericRenderer.EditedLandingNode(value, scale, mode, checkedLanding: true), scale);
            return CheckedLanding(scope, NewLocal(ctx.Names.Next(NameStems.StoredValue), Text), image => NumericMove.TryEdited(ctx, B, landed, item, image), shown => WritePlace(target, shown));
        }
        var landedValue = new NumValue(NumericRenderer.EditedLandingNode(value, scale, mode, checkedLanding: false), scale);
        return [WritePlace(target, mode == CobolRounding.Prohibited ? NumericMove.EditedOrProhibited(ctx, B, landedValue, item) : NumericMove.Edited(ctx, B, landedValue, item))];
    }

    /// <summary>The receiver's working scale: a masked edited receiver's is its MASK's fraction scale (a `.`-pointed
    /// mask has PicInfo.Scale 0 — the point lives in the mask, not in V); a LOCALE-edited or numeric item's is its PIC
    /// scale. The edited landing of the store aligns at it.</summary>
    internal static int ScaleOf(Place p) =>
        // The ONE receiver-scale rule (PicInfo.ReceiverScale, shared with ReceiverContext.SendingTo, so a LOCALE item does not fall to pic.Scale = 0).
        p.Item.Pic is { } pic ? pic.ReceiverScale() : 0;
}
