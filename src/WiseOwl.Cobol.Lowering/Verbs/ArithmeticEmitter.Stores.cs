// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

internal sealed partial class ArithmeticEmitter
{
    /// <summary>Store an arithmetic result into a numeric target place, rounding to the receiver scale with
    /// <paramref name="mode"/> (the receiver's ROUNDED phrase, ISO §2023:14.7.4), for the verbs that store a count or a length into a receiver of
    /// theirs (<c>SET</c>, <c>READ</c>, <c>STRING</c>, <c>INSPECT</c>…). Outside an ON SIZE ERROR statement it is the plain <c>Store</c>.</summary>
    public void StoreArith(Place target, NumX value, CobolRounding mode) => Top(() => StoreNodes(target, value, mode));

    /// <summary>Store an arithmetic result into a numeric target place, rounding to the receiver scale with
    /// <paramref name="mode"/> (the receiver's ROUNDED phrase, ISO §2023:14.7.4). Inside an ON SIZE ERROR statement
    /// (<see cref="SizeScope.LandingFlag"/> set) it uses the checked <c>TryStore</c> — on overflow / PROHIBITED-inexact
    /// it sets the flag and leaves the receiver unchanged (§2023:14.7.5); otherwise the plain <c>Store</c>.</summary>
    private void StoreNodes(Place target, NumX value, CobolRounding mode)
    {
        var item = target.Item;
        // ⛔ A LONE FLOATING-POINT OPERAND IS AN SDIDI TOO. Under a standard-decimal mode every operation
        // yields the SDIDI, so a float ITEM reaches this funnel as a binary64 only when it is the whole expression
        // (`COMPUTE R = F`; ADD Format 2 always writes two addends): §2023:8.8.1.5.1 makes standard-decimal the method of evaluating "an arithmetic
        // expression, an arithmetic statement", and §2023:8.8.1.5.2 GR1 converts "any operand of an arithmetic expression", a
        // lone one included. It lifts through the ONE conversion (CobolDec.FromBinary64) every other float operand uses,
        // instead of landing natively where `F + 0` converted: the two statements then store one value.
        if (num.StandardDecimal && value.Real)
            value = new NumX(num.DecOperandNode(value), 0, Dec: true);
        // ⛔ §2023:14.7.4.3 RULE 7 HAS NO GATE HERE, AND NEEDS NONE. "If the PROHIBITED
        // phrase is specified, and the arithmetic value cannot be represented exactly in the resultant identifier, the
        // EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the content of the
        // resultant identifier is unchanged": every landing an arm below writes asks it in its own rounding decision,
        // checked or not — a Try form answers false, any other raises CobolSizeError.ProhibitedInexact before a value
        // exists to store (RoundingRule over CobolNum.RoundDiv, CobolDec.RoundFromRemainder, FloatResultant, CobolEdit's floating
        // store). GuardedStore keeps the receiver of an unchecked statement unchanged (KeepsOnProhibitedInexact). The value is read ONCE.
        //
        // A numeric-edited receiver stores the EDITED image of the result (ISO §2023:14.7.7 — arithmetic results store
        // per the MOVE editing rules). ROUNDED applies BEFORE editing: the value is rescaled to the mask's
        // fraction scale with the receiver's mode (§2023:14.7.4), then formatted.
        if (item.Pic is { Category: PicCategory.NumericEdited, IsFloatEdited: true } fpic)
        {
            FloatEditedStore(target, fpic, value, mode);
            return;
        }
        // A format-2 (LOCALE) numeric-edited resultant: the edit is the locale's LC_MONETARY at
        // store time (§2023:13.18.40.5 GR9–r15) and the scale the PICTURE's. Under ON SIZE ERROR / EC-SIZE the digit
        // CAPACITY (the picture's integer positions) is the size error condition — EC-SIZE-TRUNCATION — while
        // EC-LOCALE-SIZE (r14 b's character truncation into the SIZE-declared item) is a DISTINCT condition the
        // edit itself raises; both can arise on one store. This arm sits BEFORE the mask arm: a locale item has
        // no EditMask.
        if (item.Pic is { LocaleEdit: not null } lpic)
        {
            EditedStore(target, value, mode, ScaleOf(target), lpic.LocaleEdit);
            return;
        }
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
            EditedStore(target, value, mode, ScaleOf(target), null);
            return;
        }
        // A FLOATING-POINT resultant identifier (COMP-1/2, FLOAT-*, D16) — the float arm of THIS store, sharing the
        // fixed arm's two rules rather than restating them: the receiver's §2023:14.7.4.3 mode rounds
        // the value into the binary format (rule 10's implied TRUNCATION, rules 3–9, rule 7's PROHIBITED as an
        // exactness test), and under ON SIZE ERROR / EC-SIZE checking a value further from zero than the format
        // permits is the §2023:14.7.5 case-3 size error, receiver unchanged, EC-SIZE-TRUNCATION (no-phrase rule 4) —
        // the SAME condition name the fixed arm latches below. It is not a bare IEEE round-to-nearest cast, which
        // would ignore the mode and never raise. The rounding itself is ONE runtime rule, FloatResultant.
        if (item.Pic is { IsFloat: true } floatPic)
        {
            FloatStore(target, floatPic, value, mode);
            return;
        }
        if (item.Pic is not { Category: PicCategory.Numeric, IsFloat: false })
            throw new InvalidOperationException($"arithmetic into a non-fixed-point target '{item.CobolName}'");
        FixedStore(target, value, mode);
    }

    /// <summary>The statement the failed checked landing runs: the flag set, and under EC-SIZE checking the Table 13 condition latched — "significant digits truncated in
    /// store" is EC-SIZE-TRUNCATION (§2023:14.7.5 case 3).</summary>
    private EmitStmt OnFail(SizeScope scope) =>
        scope.Ec is { } ecn
            ? B.Block(Assign(scope.LandingFlag!, Flag(true)), Assign(ecn, Str("EC-SIZE-TRUNCATION")))
            : Assign(scope.LandingFlag!, Flag(true));

    /// <summary>The checked landing's shape: a <c>bool</c> call <paramref name="tried"/> that declares <paramref name="landed"/>, the failure arm, and the store on success.</summary>
    private void CheckedLanding(SizeScope scope, Local landed, Func<EmitExpr, EmitExpr> tried, Action<EmitExpr> store)
    {
        Add(B.LocalDecl(landed));
        var success = Capture(() => store(Load(landed)));
        Add(B.If(Not(tried(B.AddressOf(B.LocalAt(landed), EmitRefKind.Out))), B.Block(OnFail(scope)), B.Block(success)));
    }

    // ── a fixed-point receiver ────────────────────────────────────────────────────────────────────────────────────────────────

    private void FixedStore(Place target, NumX value, CobolRounding mode)
    {
        var item = target.Item;
        var profile = NumericDoors.Profile(ctx, item);
        // A float (Real) arithmetic result lands into this FIXED receiver via the runtime's ToScaled at the receiver
        // scale with the receiver's ROUNDED mode (D16), then flows through the ordinary store funnel (rescale
        // identity ⇒ no double-rounding; capacity + SIZE ERROR still apply). A STANDARD-DECIMAL intermediate stores
        // through the SDIDI overloads (the §2023:14.7 final transfer). The ONE carrier switch; the landing's form is the statement's —
        // CHECKED under ON SIZE ERROR / EC-SIZE checking (the branch below), the low-order digits for the no-phrase store.
        int recvScale = item.Pic!.Scale;
        if (_scope is { LandingFlag: not null } scope)
        {
            // Intermediate long-engine overflow is detected upstream by the checked multiply the renderer emits in a size-error
            // context (the checked multiply → OverflowException, caught by the statement's try, §2023:14.7.5 case 5). The value is not
            // wrapped in checked(...) here: a constant subexpression would then overflow at COMPILE time (CS0220) and reject valid COBOL.
            // ROUNDED MODE PROHIBITED and an inexact transfer is a size error that leaves the receiver UNCHANGED
            // (§2023:14.7.4.3 GR7 — the ROUNDED phrase's rule, not §2023:14.7.5's): TryStore answers false for a scaled value,
            // and a float or SDIDI value's landing raises it inside the statement's catch.
            CheckedLanding(scope, NewLocal($"__sv{ctx.Names.NextStoreTmp()}", Wide),
                landed => value.Dec ? B.Call(RuntimeRefs.CobolNum.TryStore_CobolDec_RefNumProfile_CobolRounding_RefInt128, null, value.Node, profile, Mode(mode), landed)
                    : value.Real ? B.Call(RuntimeRefs.CobolNum.TryStore_Int128_Int32_RefNumProfile_CobolRounding_RefInt128, null,
                        K.FloatToScaled(value.Node, value.Approximate, recvScale, mode, true), Int(recvScale), profile, Mode(mode), landed)
                    : value.U ? B.Call(RuntimeRefs.CobolNum.TryStoreU, null, value.Node, Int(value.Scale), profile, Mode(mode), landed)
                    : B.Call(RuntimeRefs.CobolNum.TryStore_Int128_Int32_RefNumProfile_CobolRounding_RefInt128, null,
                        NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale), profile, Mode(mode), landed),
                stored => WriteCarrier(target, stored));
            return;
        }
        var store = value.Dec ? B.Call(RuntimeRefs.CobolNum.Store_CobolDec_RefNumProfile_CobolRounding, null, value.Node, profile, Mode(mode))
            : value.Real ? B.Call(RuntimeRefs.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding, null,
                K.FloatToScaled(value.Node, value.Approximate, recvScale, mode, false), Int(recvScale), profile, Mode(mode))
            : value.U ? B.Call(RuntimeRefs.CobolNum.StoreU, null, value.Node, Int(value.Scale), profile, Mode(mode))
            : B.Call(RuntimeRefs.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding, null,
                NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale), profile, Mode(mode));
        WriteCarrier(target, store);
    }

    /// <summary>⛔ THE ONE STORE OF AN <c>Int128</c> A STORE RETURNED INTO ITS RECEIVER (<c>PlaceRenderer.WriteCarrier</c>): a place that holds its storage image
    /// (<see cref="PlaceRenderer.HoldsNumericImage"/>) takes the image the ONE encoder makes of that value (<see cref="NumValue.ImageOfCarrier"/>), every other place the
    /// carrier, narrowed (<see cref="Narrow(EmitBuilder, EmitExpr, DataItem)"/>). No verb asks the storage question itself.</summary>
    private void WriteCarrier(Place target, EmitExpr wide) =>
        WritePlace(target, PlaceRenderer.HoldsNumericImage(target)
            ? NumValue.ImageOfCarrier(B, wide, target.Item, NumericDoors.Profile(ctx, target.Item))
            : Narrow(B, wide, target.Item));

    /// <summary>The store of <paramref name="value"/> into <paramref name="target"/>: the tree's write where the place builds, else the text the place family still
    /// writes (<see cref="WriteText"/>).</summary>
    private void WritePlace(Place target, EmitExpr value)
    {
        if (target is MemberPlace or DynTablePlace && ctx.Tree is { } tree && tree.Places.TryWrite(target, value, out var statement)) Add(statement);
        else Add(Door(() => WriteText(target, value)));
    }

    // ── a floating-point receiver ─────────────────────────────────────────────────────────────────────────────────────────────

    private void FloatStore(Place target, PicInfo floatPic, NumX value, CobolRounding mode)
    {
        // A WINDOWED float receiver (Tier-B / image-stored) re-encodes the landed value as its IEEE window bytes; a native
        // receiver keeps the bare cast.
        var carrier = new PrimitiveType(floatPic.IsSingle ? Primitive.Single : Primitive.Double);
        void Store(EmitExpr landed)
        {
            var cast = B.Convert(landed, carrier, carrier.Kind == Primitive.Double ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked);
            WritePlace(target, PlaceRenderer.HoldsNumericImage(target) ? NumValue.ImageOfCarrier(B, cast, target.Item, NumericDoors.Profile(ctx, target.Item)) : cast);
        }
        var (entry, tryEntry, leading) = FloatResultantEntry(value);
        if (_scope is { LandingFlag: not null } scope)
        {
            CheckedLanding(scope, NewLocal($"__sv{ctx.Names.NextStoreTmp()}", new PrimitiveType(Primitive.Double)),
                landed => B.Call(tryEntry, null, [.. leading, Mode(mode), Flag(floatPic.IsSingle), landed]), Store);
            return;
        }
        Store(B.Call(entry, null, [.. leading, Mode(mode), Flag(floatPic.IsSingle)]));
    }

    /// <summary>The <c>FloatResultant</c> entry (unchecked, checked and its leading value arguments) for a value's carrier — ONE choice for both forms.</summary>
    private (MethodRef Store, MethodRef Try, EmitExpr[] Leading) FloatResultantEntry(NumX value) => value switch
    {
        { Real: true } => (RuntimeRefs.FloatResultant.FromReal, RuntimeRefs.FloatResultant.TryFromReal, [value.Node]),
        { Dec: true } => (RuntimeRefs.FloatResultant.FromDec, RuntimeRefs.FloatResultant.TryFromDec, [value.Node]),
        { U: true } => (RuntimeRefs.FloatResultant.FromUnsignedScaled, RuntimeRefs.FloatResultant.TryFromUnsignedScaled, [value.Node, Int(value.Scale)]),
        _ => (RuntimeRefs.FloatResultant.FromScaled, RuntimeRefs.FloatResultant.TryFromScaled,
            [NumValue.Widened(B, value.Node) ?? throw new InvalidOperationException("a floating-point resultant of a value no Int128 holds"), Int(value.Scale)]),
    };

    // ── a numeric-edited receiver ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A FLOATING-POINT numeric-edited resultant (D21): the exact result normalizes into the mask, and the
    /// receiver's §2023:14.7.4.3 mode rounds the SIGNIFICAND to the mask's digits — a fixed-point
    /// receiver rounds at its fraction scale, this one at its significand's last digit, by the same rules 3 to
    /// 10 (rule 4: "rounded to the nearest value that can be represented in the resultant identifier"). The
    /// PROHIBITED test (rule 7) is the same question asked of the same significand: TryFormatFloat answers it
    /// false, and the unchecked FormatFloatStore raises it. Under ON SIZE ERROR / EC-SIZE both directions out of
    /// range, and an inexact PROHIBITED, are the size error condition (§2023:14.7.5 cases 3 AND 4 — the receiver
    /// unchanged; EC-SIZE-TRUNCATION like every sibling arm); without them the MOVE disposition (overflow → the
    /// pinned image, underflow → zero) stands, rounded, and an inexact PROHIBITED keeps the receiver (rule 7).</summary>
    private void FloatEditedStore(Place target, PicInfo pic, NumX value, CobolRounding mode)
    {
        var (store, tryStore, leading) = FloatEditEntry(value);
        var tail = new[] { Flag(target.Item.BlankWhenZero), Flag(pic.DecimalPointIsComma), NumericMove.EditRules(B, pic) };
        if (_scope is { LandingFlag: not null } scope)
        {
            CheckedLanding(scope, NewLocal($"__sv{ctx.Names.NextStoreTmp()}", Text),
                landed => B.Call(tryStore, null, [.. leading, Str(pic.EditMask!), landed, Mode(mode), .. tail]), image => WritePlace(target, image));
            return;
        }
        WritePlace(target, B.Call(store, null, [.. leading, Str(pic.EditMask!), Mode(mode), .. tail]));
    }

    /// <summary>The floating-point numeric-edited form's entry (unchecked and checked members and the leading value arguments) for a value's carrier — ONE choice for the
    /// two stores, total over <see cref="NumXCarrier"/>. The unsigned-wide carrier takes its own distinctly named entries (so a <c>UInt128</c> is never handed to the
    /// <c>Int128</c> overload). An engine-produced approximation (a function's returned value, a non-integer power) is its SHORTEST ROUND-TRIP decimal - 0.3 is
    /// +3.0000000000000000E-01, not the binary expansion's +2.9999999999999998E-01 - exactly as beside an operator (<c>CobolDec.FromApproximation</c>); only a
    /// floating-point DATA ITEM is read by its exact binary value.</summary>
    private (MethodRef Store, MethodRef Try, EmitExpr[] Leading) FloatEditEntry(NumX value) => value.Carrier switch
    {
        NumXCarrier.Binary64 when value.Approximate => (RuntimeRefs.CobolEdit.FormatFloatStore_CobolDec_String_CobolRounding_Boolean_Boolean_EditRuleArray,
            RuntimeRefs.CobolEdit.TryFormatFloat_CobolDec_String_RefString_CobolRounding_Boolean_Boolean_EditRuleArray, [B.Call(RuntimeRefs.CobolDec.FromApproximation, null, value.Node)]),
        NumXCarrier.Binary64 => (RuntimeRefs.CobolEdit.FormatFloatStore_Double_String_CobolRounding_Boolean_Boolean_EditRuleArray,
            RuntimeRefs.CobolEdit.TryFormatFloat_Double_String_RefString_CobolRounding_Boolean_Boolean_EditRuleArray, [value.Node]),
        NumXCarrier.Sdidi => (RuntimeRefs.CobolEdit.FormatFloatStore_CobolDec_String_CobolRounding_Boolean_Boolean_EditRuleArray,
            RuntimeRefs.CobolEdit.TryFormatFloat_CobolDec_String_RefString_CobolRounding_Boolean_Boolean_EditRuleArray, [value.Node]),
        NumXCarrier.UnsignedWide => (RuntimeRefs.CobolEdit.FormatFloatStoreU, RuntimeRefs.CobolEdit.TryFormatFloatU, [value.Node, Int(value.Scale)]),
        _ => (RuntimeRefs.CobolEdit.FormatFloatStore_Int128_Int32_String_CobolRounding_Boolean_Boolean_EditRuleArray,
            RuntimeRefs.CobolEdit.TryFormatFloat_Int128_Int32_String_RefString_CobolRounding_Boolean_Boolean_EditRuleArray,
            [NumValue.Widened(B, value.Node) ?? throw new InvalidOperationException("a floating-point edited resultant of a value no Int128 holds"), Int(value.Scale)]),
    };

    /// <summary>A fixed-point numeric-edited resultant (a mask's, or a format-2 LOCALE picture's when <paramref name="locale"/> is set) stores the EDITED image of the
    /// value landed at the receiver's scale (<see cref="NumericRenderer.EditedLandingNode"/>, the checked landing under ON SIZE ERROR / EC-SIZE checking, where the
    /// capacity-checked <c>TryFormat</c> answers false for a value the mask cannot hold).</summary>
    private void EditedStore(Place target, NumX value, CobolRounding mode, int scale, LocaleEditSpec? locale)
    {
        var item = target.Item;
        var pic = item.Pic!;
        if (_scope is { LandingFlag: not null } scope)
        {
            var edited = NumericRenderer.EditedLandingNode(value, scale, mode, checkedLanding: true);
            var landed = NumValue.Widened(B, edited) ?? edited;
            CheckedLanding(scope, NewLocal($"__sv{ctx.Names.NextStoreTmp()}", Text),
                image => locale is { } le
                    ? B.Call(RuntimeRefs.CobolLocaleEdit.TryFormat, null, landed, Int(scale), Str(le.Picture), Str(le.Locale.Tag), Int(le.Size), image, Flag(item.BlankWhenZero))
                    : B.Call(RuntimeRefs.CobolEdit.TryFormat, null, landed, Int(scale), Str(pic.EditMask!), image, Flag(item.BlankWhenZero),
                        DefaultCurrency(RuntimeRefs.CobolEdit.TryFormat), Flag(pic.DecimalPointIsComma), NumericMove.EditRules(B, pic), Str(pic.CurrencyString)),
                shown => WritePlace(target, shown));
            return;
        }
        WritePlace(target, NumericMove.Edited(B, new NumValue(NumericRenderer.EditedLandingNode(value, scale, mode, checkedLanding: false), scale), item));
    }

    /// <summary>The default the method <paramref name="method"/> declares for its <c>char</c> parameter, the currency symbol an edit takes when the item names none.</summary>
    private EmitExpr DefaultCurrency(MethodRef method)
    {
        for (int i = 0; i < method.ParameterTypes.Length; i++)
            if (method.ParameterTypes[i] is PrimitiveType { Kind: Primitive.Char })
                return B.Constant(method.ParameterTypes[i], method.Defaults.Single(d => d.Position == i).Value);
        throw new InvalidOperationException($"{method.Name} takes no currency symbol");
    }
}
