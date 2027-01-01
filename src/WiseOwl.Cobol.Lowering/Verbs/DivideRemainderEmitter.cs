// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// DIVIDE ... REMAINDER and its subsidiary quotient (ISO §2023:14.9.12.4 GR6, GR7; §1985:VI.6.11.4 GR6): the statement's body, the shape of identifier-3 under
/// truncation (<see cref="SubsidiaryShapeOf"/>), the native and the carried lane, the subsidiary quotient of each form of identifier-3, the exact-sender test and the
/// 1985 sign rule (<see cref="UnsignedSubsidiary"/>). The quotient is the one <see cref="ArithmeticEmitter.FinalQuotient"/> forms for DIVIDE ... GIVING too, and every
/// held sender is <see cref="ArithmeticEmitter.Snapshot"/>'s: the dependency runs from this emitter to the statements' emitter, never back.
/// </summary>
internal sealed class DivideRemainderEmitter(EmitContext ctx, NumericRenderer num, ArithmeticEmitter arith, SizeErrorScope scope, NumericStoreEmitter store)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    private EmitBuilder B => ctx.NodeBuilder;
    private NumNodes K => new(B);

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitExpr Mode(CobolRounding mode) => B.Constant(RuntimeRefs.Types.CobolRounding, (int)mode);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    /// <summary><c>DIVIDE … GIVING q REMAINDER r</c> (ISO §2023:14.9.12.4 GR6 and GR7): the remainder is defined from the
    /// intermediate quotient truncated into identifier-3's shape (<see cref="SubsidiaryShapeOf"/>) - even when the stored
    /// quotient is ROUNDED - as <c>remainder = dividend − (subsidiary quotient × divisor)</c>; the subtraction aligns
    /// scales exactly. The quotient stores with its own rounding (recomputed at the receiver's mode when not truncation),
    /// formed by the very <see cref="ArithmeticEmitter.FinalQuotient"/> the statement without REMAINDER stores.
    /// <para>Each lane has its own kernel, and the SDIDI lane's is the SDIDI's. GR1 makes the quotient "the
    /// result of the arithmetic expression (dividend / divisor)" under standard-decimal arithmetic and GR7 makes the
    /// remainder "(dividend - (subsidiary-quotient * divisor))", both SDIDI expressions, and GR6 c) derives the
    /// subsidiary quotient from that quotient by truncation. The SDIDI lane forms the quotient, the subsidiary quotient and the remainder on
    /// <c>CobolDec</c>, from the operands as they are (<see cref="NumericRenderer.DecOperandNode"/> lifts each); the native
    /// lane keeps the exact Int128 kernel for two scaled operands and a fixed-point identifier-3, whose intermediate range
    /// is checked (§2023:14.7.5 case 5), and divides a binary64 or SDIDI operand as it is (<see cref="CarriedSubsidiaryQuotient"/>).
    /// A floating-point identifier-3 (a float item, a floating-point numeric-edited item) has no fixed
    /// scale for that kernel to truncate at, so in every mode it takes <see cref="CarriedSubsidiaryQuotient"/>.</para></summary>
    public ImmutableArray<EmitStmt> EmitDivideRemainder(BoundDivideRemainder d)
        => scope.EmitArith(d.SizeError, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            var shape = SubsidiaryShapeOf(d.Quotient.Place);
            // The senders render for the quotient receiver (its scale governs the intermediate, GR6c/GR7) - by the one
            // context rule, ArithmeticEmitter.RcvFor, so a floating-point numeric-edited identifier-3 is flagged as such and
            // a nested quotient in an operand is not cut at its mask's working-scale hint.
            var rcv = arith.RcvFor(d.Quotient, ise) with { Rounding = CobolRounding.Truncation, Rounded = false };
            Quotients quotients;
            if (num.StandardDecimal || shape.Form != SubsidiaryForm.FixedPoint)
            {
                run.AddRange(arith.OperandsInOrder(d.Dividend, d.Divisor, d.DivisorFirst, rcv, out var heldDividend, out var heldDivisor));
                run.Add(arith.Snapshot(heldDividend, out heldDividend));
                run.Add(arith.Snapshot(heldDivisor, out heldDivisor));
                run.AddRange(CarriedSubsidiaryQuotient(d, heldDividend, heldDivisor, ise, shape, out quotients));
            }
            else run.AddRange(NativeSubsidiaryQuotient(d, rcv, ise, shape, out quotients));
            var (dividend, divisor, subsidiary, quotientFor) = quotients;
            subsidiary = UnsignedSubsidiary(subsidiary, shape);
            // The back-multiply and the subtraction ride Combine: the native lane's digit-bound arms, the SDIDI's under a standard mode. Both keep every
            // digit (keepWide), and the remainder leaves the exact form once, as each resultant's value does: by the transfer into identifier-4.
            NumX remainder = num.Settle(num.Combine(dividend, "-", num.Combine(subsidiary, "*", divisor, rcv, keepWide: true), rcv, keepWide: true),
                arith.RcvFor(new Receiver(d.Remainder, CobolRounding.Truncation, Rounded: false), ise), outermost: true);   // GR7: dividend − subsidiaryQuotient × divisor
            // The quotient store sees the whole quotient, so an over-wide one meets its size error (§2023:14.7.5) and takes the
            // statement's disposition there.
            run.AddRange(scope.GuardedStore(ise, d.Quotient.Place, d.Quotient.Rounding, at => store.StoreNodes(at, quotientFor(d.Quotient.Rounding), d.Quotient.Rounding)));
            // GR6c stores identifier-4 only "if the size error condition is not raised" (SizeErrorScope.GatedStore). With checking NOT enabled and
            // no phrase, docs/conformance DOC-A.1-70 follows GnuCOBOL 3.2 (libcob cob_div_quotient / cob_div_remainder), which stores the remainder
            // whatever the quotient met, formed from the quotient truncated at identifier-3's scale with every integer digit (SubsidiaryShape). A zero
            // divisor raises before either store and leaves both. REMAINDER has no ROUNDED phrase.
            run.AddRange(scope.GatedStore(ise, d.Remainder, at => store.StoreNodes(at, remainder, CobolRounding.Truncation)));
            return run.ToImmutable();
        }, readsFlag: true);

    /// <summary>The operands of a DIVIDE REMAINDER as its remainder reads them, its subsidiary quotient (§2023:14.9.12.4 GR6c) and the quotient it stores at a
    /// rounding mode.</summary>
    private readonly record struct Quotients(NumX Dividend, NumX Divisor, NumX Subsidiary, Func<CobolRounding, NumX> QuotientFor);

    /// <summary>The forms identifier-3 of <c>DIVIDE ... REMAINDER</c> can take, as far as its subsidiary quotient is
    /// concerned (ISO §2023:14.9.12.4 GR6c).</summary>
    private enum SubsidiaryForm
    {
        /// <summary>A fixed-point numeric or numeric-edited item (or a PICTURE-less one): a decimal point location and a
        /// digit count.</summary>
        FixedPoint,
        /// <summary>A floating-point numeric-edited item: a significand of a fixed digit count at the quotient's own
        /// exponent (§2023:13.18.40.4 GR13b).</summary>
        FloatEdited,
        /// <summary>A binary floating-point usage (COMP-1/2, FLOAT-SHORT/-long/-extended, FLOAT-BINARY-32/-64; the wider
        /// FLOAT-BINARY-128 and FLOAT-DECIMAL-16/-34 are refused at the data description, COBOL1564): a format.</summary>
        BinaryFloat,
    }

    /// <summary>Identifier-3's shape under truncation, the one description of what "the same number of digits and the same
    /// decimal point location as the data item referenced by identifier-3" (ISO §2023:14.9.12.4 GR6c) means for each form of
    /// identifier-3. <see cref="SubsidiaryForm.FixedPoint"/> carries <see cref="Scale"/> (the receiver-scale rule,
    /// <see cref="NumericStoreEmitter.ScaleOf"/>): the quotient truncated at identifier-3's decimal point location. It carries no digit cap.
    /// GR6 c) applies only "If the size error condition is not raised", and then the quotient fits identifier-3, so its
    /// truncation (never further from zero than the stored quotient, whatever the ROUNDED mode) has identifier-3's digits
    /// already. When the quotient did meet a size error and the remainder is still stored (checking not enabled and no SIZE
    /// ERROR phrase: §2023:14.6.13.1.3 GR8, docs/conformance DOC-A.1-70), the subsidiary quotient keeps every integer digit, as
    /// GnuCOBOL 3.2's <c>cob_div_quotient</c> does: <c>DIVIDE 1003 BY 4 GIVING B REMAINDER R</c> with B <c>PIC 99</c> stores
    /// R = 3 (1003 - 250 x 4), whereas a digit cap would give 803.
    /// The two floating forms carry the item's <see cref="Pic"/> and nothing else: their shape is the item's own.</summary>
    private readonly record struct SubsidiaryShape(SubsidiaryForm Form, PicInfo? Pic, int Scale = 0);

    private static SubsidiaryShape SubsidiaryShapeOf(Place p) => p.Item.Pic switch
    {
        { IsFloatEdited: true } pic => new(SubsidiaryForm.FloatEdited, pic),
        { IsFloat: true } pic => new(SubsidiaryForm.BinaryFloat, pic),
        null => new(SubsidiaryForm.FixedPoint, null),
        { } pic => new(SubsidiaryForm.FixedPoint, pic, NumericStoreEmitter.ScaleOf(p)),
    };

    /// <summary>The 1985 subsidiary quotient has identifier-3's presence or absence of a sign. §1985:VI.6.11.4 GR6
    /// forms the remainder from "an intermediate field ... which contains the same number of digits, the same decimal point
    /// location, and the same presence or absence of a sign as the quotient (identifier-3)", so for an UNSIGNED identifier-3
    /// the quotient the remainder is formed from is the one that item holds: the absolute value
    /// (§1985:VI.6.19.4, an unsigned receiver takes the magnitude). <c>DIVIDE -11 BY 3 GIVING PIC 9 REMAINDER</c> gives
    /// -11 - 3 x 3 = -20. §2002:14.8.11.3 GR6c (and §2023:14.9.12.4 GR6c) make the subsidiary quotient always signed, "the same value
    /// for the remainder regardless of the presence or absence of a sign in the receiving operand" (§2002:F.1), so the
    /// subsidiary is left as formed from 2002 on and for a signed identifier-3 at 1985. The one edition test lives here, applied
    /// to the subsidiary of every lane (native, carried, fixed-point and exact), which is scaled Int128, SDIDI or exact.</summary>
    private NumX UnsignedSubsidiary(NumX subsidiary, SubsidiaryShape shape)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.DivideRemainderSignedSubsidiary, ctx.Data.DialectLevel) || shape.Form != SubsidiaryForm.FixedPoint || shape.Pic is not { HoldsSign: false })
            return subsidiary;
        if (subsidiary.Carrier is Binary64Carrier or WideCarrier)
            throw new InvalidOperationException("DIVIDE REMAINDER: a subsidiary quotient on a binary64 or wide carrier for a fixed-point identifier-3");
        var abs = subsidiary.Carrier is ExactCarrier ? B.Call(RuntimeRefs.NumericFunctions.AbsExact, null, subsidiary.Node)
            : subsidiary.Carrier is SdidiCarrier ? B.Call(RuntimeRefs.NumericFunctions.AbsDec, null, subsidiary.Node)
            : B.Call(RuntimeRefs.Int128.Abs, null, subsidiary.Node);
        return subsidiary with { Node = abs };
    }

    /// <summary>The native lane of <see cref="EmitDivideRemainder"/> for a fixed-point identifier-3: two scaled senders
    /// whose quotient the Int128 carrier holds divide in the exact Int128 kernel, and the subsidiary quotient is a
    /// direct kernel call at exactly the receiver scale, not the renderer's working-scale promotion, which yields the
    /// quotient at the dividend's higher scale and poisons the remainder multiply. Any other pair goes to <see cref="CarriedSubsidiaryQuotient"/> instead, which divides it as it is.
    /// Both senders are materialized (§2023:14.9.12.4 GR5, one item identification/evaluation): each appears in several
    /// emitted expressions (kernel call(s) + the remainder back-multiply), and the quotient stores BEFORE the
    /// remainder is formed, a quotient receiver aliasing a sender must not poison the remainder.</summary>
    private ImmutableArray<EmitStmt> NativeSubsidiaryQuotient(BoundDivideRemainder d, ReceiverContext rcv, bool ise, SubsidiaryShape shape, out Quotients quotients)
    {
        int qs = shape.Scale;
        // A sender that is an exact wide value (a FUNCTION whose value passed the Int128 carrier) or an unsigned 16-byte item keeps every
        // digit and goes to the carried arm with the SDIDI and binary64 senders, and so do two scaled senders whose quotient may
        // have more digits than the Int128 carrier: the quotient is the final transfer's, the
        // exact quotient (NumericRenderer.ExactFinalQuotient), and the remainder is formed from the exact back-multiply.
        var steps = arith.OperandsInOrder(d.Dividend, d.Divisor, d.DivisorFirst, rcv, out var dividendX, out var divisorX);
        if (dividendX.Carrier is not ScaledCarrier || divisorX.Carrier is not ScaledCarrier
            || NumericLanes.QuotientDigitBound(dividendX.Carrier.Facts, divisorX.Carrier.Facts, qs) > PicInfo.ScaledCarrierDigits)
        {
            var heldDividend = arith.Snapshot(dividendX, out var carriedDividend);
            var heldDivisor = arith.Snapshot(divisorX, out var carriedDivisor);
            return [.. steps, heldDividend, heldDivisor, .. CarriedSubsidiaryQuotient(d, carriedDividend, carriedDivisor, ise, shape, out quotients)];
        }
        var dividendHeld = arith.Snapshot(dividendX, out var dividend);
        var divisorHeld = arith.Snapshot(divisorX, out var divisor);
        // The subsidiary quotient is the quotient truncated at the GIVING receiver's scale (ISO §2023:14.9.12.4 GR6c);
        // (SubsidiaryShape says why it carries no digit cap). It is also the stored quotient under TRUNCATION.
        var qt = NewLocal(ctx.Names.Next(NameStems.Quotient), Wide);
        EmitExpr Quotient(CobolRounding mode) => K.Divide(dividend.Node, dividend.Scale, divisor.Node, divisor.Scale, qs, mode);
        var truncated = B.LocalDecl(qt, Quotient(CobolRounding.Truncation));
        // Its digit bound is the quotient's own, so the back-multiply is decided on it rather than on the carrier's 39.
        int qDigits = NumericLanes.QuotientDigitBound(dividend.Carrier.Facts, divisor.Carrier.Facts, qs);
        quotients = new Quotients(dividend, divisor, new NumX(Load(qt), new ScaledCarrier(qs, Digits: qDigits)), mode => mode == CobolRounding.Truncation
            ? new NumX(Load(qt), qs)
            : new NumX(Quotient(mode), qs));
        return [.. steps, dividendHeld, divisorHeld, truncated];
    }

    /// <summary>The quotient of <see cref="EmitDivideRemainder"/> for the standard-decimal lane, for a
    /// floating-point identifier-3 in every mode, and for a native-lane sender that is a binary64 (a
    /// FLOAT-LONG item, a float function's returned value), an SDIDI value (a NUMVAL value) or an exact value on the wide or
    /// run-time-scaled form: the
    /// quotient is the same division the statement without REMAINDER performs, <see cref="ArithmeticEmitter.FinalQuotient"/> as the final
    /// transfer into identifier-3 (§2023:14.9.12.4 GR1: under standard-decimal, "the result of the arithmetic expression
    /// (dividend / divisor)"), and the subsidiary quotient is that quotient truncated into identifier-3's shape, except that an exact wide sender beside a
    /// fixed-point identifier-3 forms it from the exact operands (<see cref="TakesExactSubsidiary"/>)
    /// (§2023:14.9.12.4 GR6c): "a subsidiary quotient is developed that is signed and derived from the quotient by
    /// truncation of digits at the least significant end and that has the same number of digits and the same decimal
    /// point location as the data item referenced by identifier-3" (<see cref="SubsidiaryShapeOf"/>). A quotient on the
    /// SDIDI or binary64 carrier is formed once and the store rounds it by the receiver's mode; one the division already
    /// landed at identifier-3's scale is formed again at the receiver's mode when that is not TRUNCATION.
    /// <para>The stored quotient is never derived from the subsidiary one (§2023:14.9.12.4 GR6b) forms and stores the quotient;
    /// 6) c) only feeds the remainder). A floating-point identifier-3 stores the quotient with all its digits and
    /// exponent, and its subsidiary quotient is the shape arm's (<see cref="FloatEditedSubsidiary"/>,
    /// <see cref="BinaryFloatSubsidiary"/>).</para>
    /// <para>No sender is quantized before the division. The native lane does not land such a sender
    /// truncated at the receiver's float working scale first, because the ROUNDED decision would then see a value already cut:
    /// <c>DIVIDE FL BY 1 GIVING Q ROUNDED MODE AWAY-FROM-ZERO REMAINDER R</c> with FL = 0.12340000000001 must store 0.1235,
    /// as the same statement without REMAINDER does (§2023:14.7.4.3 GR3), not 0.1234, and <c>DIVIDE 0.09 BY FB GIVING Q
    /// REMAINDER R</c> with FB = 0.30000000000001 must store 0.2999, where the quotient 0.2999999999999 truncates, not 0.3000.
    /// One quotient, one rounding, whichever format of DIVIDE asks for it.</para></summary>
    private ImmutableArray<EmitStmt> CarriedSubsidiaryQuotient(BoundDivideRemainder d, NumX dividend, NumX divisor, bool ise, SubsidiaryShape shape, out Quotients quotients)
    {
        var pic = d.Quotient.Place.Item.Pic;
        NumX QuotientAt(CobolRounding mode) => arith.FinalQuotient(dividend, divisor, arith.RcvFor(d.Quotient, ise) with { Rounding = mode });
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        // The subsidiary quotient is derived from GR1's quotient, not from the quotient as its store rounds it. Under ARITHMETIC IS
        // STANDARD the final transfer into identifier-3 without ROUNDED first rounds the 32-digit standard intermediate data item to 31
        // digits (§2002:8.8.1.3.1.3 situation 3, NumericRenderer.Settle); that rounding belongs to the move into identifier-3, and GR6 c)
        // truncates "the quotient" itself (§2002:14.8.11.3 GR6, GR7). `DIVIDE 3 INTO 2 GIVING Q REMAINDER R` with Q PIC V9(31) stores
        // Q = .666...67 and R = 2 - (.666...6 x 3) = +.0...02, where the rounded quotient would give -.0...01. So the quotient is
        // formed and held once, before the transfer, and the stored quotient is that one settled. A quotient the transfer leaves as it
        // is (every carrier but a standard intermediate data item) is held once and is both.
        var into = arith.RcvFor(d.Quotient, ise) with { Rounding = CobolRounding.Truncation };
        NumX formed = num.Combine(dividend, "/", divisor, into, outermost: true, keepWide: true);
        NumX settled = num.Settle(formed, into, outermost: true);
        NumX quotient, truncated;
        if (formed.Carrier is SdidiCarrier && !ReferenceEquals(settled.Node, formed.Node))
        {
            run.Add(arith.Snapshot(formed, out quotient));
            run.Add(arith.Snapshot(num.Settle(quotient, into, outermost: true), out truncated));
        }
        else
        {
            run.Add(arith.Snapshot(settled, out truncated));
            quotient = truncated;
        }
        // The subsidiary quotient of an exact wide sender is formed from the exact operands (GR6 c) and GR7). The final
        // transfer's quotient is held to the SDIDI's 34 digits, so truncating that at identifier-3's scale would keep 34 digits of a quotient
        // that has more: `DIVIDE FUNCTION ABS (A * A * A + 7) BY 1000 GIVING R REMAINDER R2` (a 42-digit quotient, a size error at R with
        // the remainder still stored, DOC-A.1-70) has the remainder 6, which a quotient cut to 34 digits would not give. The subsidiary quotient is the exact
        // quotient truncated at the scale (every integer digit), an exact value, so `subsidiary × divisor` (a 45-digit product of a
        // 15-digit quotient and a 30-digit divisor, or 42 digits and 1000) and the dividend's subtraction keep every digit, as GnuCOBOL's
        // cob_div_quotient / cob_div_remainder do (the implementor's latitude of §2023:8.8.1.3).
        NumX subsidiary;
        if (shape.Form == SubsidiaryForm.FixedPoint && TakesExactSubsidiary(dividend, divisor))
            run.Add(arith.Snapshot(num.ExactSubsidiaryQuotient(dividend, divisor, shape.Scale), out subsidiary));
        else
            run.AddRange(shape.Form switch
            {
                SubsidiaryForm.FloatEdited => FloatEditedSubsidiary(quotient, shape.Pic!, out subsidiary),
                SubsidiaryForm.BinaryFloat => BinaryFloatSubsidiary(quotient, shape.Pic!, out subsidiary),
                _ => FixedPointSubsidiary(quotient, ise, shape, out subsidiary),
            });
        // The back-multiply of an exact wide sender is exact too (GR7): a floating-point numeric-edited identifier-3's
        // subsidiary quotient (an SDIDI) beside a sender on the exact wide form joins it as an exact value, so `subsidiary × divisor`
        // and the dividend's subtraction keep every digit. Left an SDIDI, the product beside the scaled divisor would take the SDIDI lane's 34
        // digits (DOC-A.1-82).
        if (subsidiary.Carrier is SdidiCarrier && (dividend.Carrier is WideCarrier or ExactCarrier || divisor.Carrier is WideCarrier or ExactCarrier))
            subsidiary = new NumX(K.ExactFromDec(subsidiary.Node, null), new ExactCarrier());
        quotients = new Quotients(dividend, divisor, subsidiary,
            mode => mode == CobolRounding.Truncation || truncated.Carrier is SdidiCarrier or Binary64Carrier or ExactCarrier ? truncated : QuotientAt(mode));
        return run.ToImmutable();
    }

    /// <summary>Does a native sender pair take the exact subsidiary quotient (<see cref="NumericRenderer.ExactSubsidiaryQuotient"/>)?
    /// The pair whose final-transfer quotient is the exact quotient of exact values (<c>NumericRenderer.CombineCore</c>'s exact arm and
    /// <c>Divide</c>): two fixed-point items, or one sender on the wide or the run-time-scaled exact form, and neither a binary64, whose quotient is a
    /// binary64 (the float lane). Never under standard-decimal arithmetic, whose senders are SDIDI values and whose quotient is the
    /// 34-digit SDIDI the standard names (ISO §2023:14.9.12.4 GR1, §2023:8.8.1.5.2); an SDIDI-only native pair keeps the SDIDI lane's 34
    /// digits (DOC-A.1-82).</summary>
    private bool TakesExactSubsidiary(NumX dividend, NumX divisor) =>
        !num.StandardDecimal && dividend.Carrier is not Binary64Carrier && divisor.Carrier is not Binary64Carrier
        && (dividend.Carrier is WideCarrier or ExactCarrier || divisor.Carrier is WideCarrier or ExactCarrier || (dividend.Carrier is not SdidiCarrier && divisor.Carrier is not SdidiCarrier));

    /// <summary>The subsidiary quotient for a fixed-point identifier-3: the quotient truncated at its scale (no digit cap,
    /// <see cref="SubsidiaryShape"/>).</summary>
    private ImmutableArray<EmitStmt> FixedPointSubsidiary(NumX truncated, bool ise, SubsidiaryShape shape, out NumX subsidiary)
    {
        int qs = shape.Scale;
        if (truncated.Carrier is SdidiCarrier)
        {
            var sq = NewLocal(ctx.Names.Next(NameStems.RemainderQuotient), RuntimeRefs.Types.CobolDec);
            var declaration = B.LocalDecl(sq, K.DecSubsidiaryQuotient(truncated.Node, qs));
            subsidiary = new NumX(Load(sq), new SdidiCarrier());
            return [declaration];
        }
        // A binary64 quotient lands at identifier-3's scale by truncation; the checked landing (the one that raises
        // EC-SIZE-TRUNCATION) only where that name is taken - a SIZE ERROR phrase or EC-SIZE-TRUNCATION checking - and not on
        // the statement's mere having the two-phase shape, which EC-SIZE-OVERFLOW checking alone also gives it
        // (§2023:14.6.13.1.1 NOTE 3: the other name stores the low-order digits, DOC-A.1-70). A scaled quotient
        // is already there.
        if (truncated.Carrier is Binary64Carrier real)
            return [arith.Snapshot(new NumX(K.FloatToScaled(truncated.Node, real.Kind, qs, CobolRounding.Truncation,
                (scope.TakenBy(ise) & SizeChecks.Truncation) != 0), qs), out subsidiary)];
        subsidiary = truncated.Scale == qs ? truncated
            : throw new InvalidOperationException(
                $"DIVIDE REMAINDER: a final-transfer quotient at scale {truncated.Scale}, not identifier-3's {qs}");
        return [];
    }

    /// <summary>The subsidiary quotient for a floating-point numeric-edited identifier-3 (ISO §2023:14.9.12.4 GR6c): the quotient
    /// as the item holds it under truncation, <c>FloatEdit.TruncateToFloatShape</c> - its significand's digits at the
    /// quotient's own exponent (§2023:13.18.40.4 GR13b, §2023:14.6.8.4 GR1), the normalization its store performs. An SDIDI value
    /// (<c>CobolDec</c>, exact), whatever carrier the quotient arrived on, so the back-multiply keeps every digit.</summary>
    private ImmutableArray<EmitStmt> FloatEditedSubsidiary(NumX truncated, PicInfo pic, out NumX subsidiary)
    {
        var sq = NewLocal(ctx.Names.Next(NameStems.RemainderQuotient), RuntimeRefs.Types.CobolDec);
        var declaration = B.LocalDecl(sq, B.Call(RuntimeRefs.FloatEdit.TruncateToFloatShape, null, num.DecOperandNode(truncated), ctx.Masks.Of(B, pic, blankWhenZero: false)));
        subsidiary = new NumX(Load(sq), new SdidiCarrier());
        return [declaration];
    }

    /// <summary>The subsidiary quotient for a binary floating-point identifier-3 (ISO §2023:14.9.12.4 GR6c): the quotient as the
    /// item holds it under truncation, which is the one transfer of an arithmetic value into a floating-point resultant,
    /// <c>FloatResultant</c> under implied TRUNCATION (§2023:14.7.4.3 GR10): "rounded to the nearest value nearer to zero that can
    /// be represented in the resultant identifier") - the very landing the item's own store performs when the statement
    /// has no ROUNDED phrase, so the subsidiary quotient and the stored one cannot disagree. A
    /// native binary64 quotient stays binary64 and the remainder is formed in binary64 (DOC-A.1-123); an SDIDI quotient
    /// lands exactly and the format's value is lifted back into the SDIDI by the one float lift, so the remainder is the
    /// standard-decimal expression GR7 gives.</summary>
    private ImmutableArray<EmitStmt> BinaryFloatSubsidiary(NumX truncated, PicInfo pic, out NumX subsidiary)
    {
        var (entry, _, _, leading) = K.FloatResultantEntry(truncated);
        var held = B.Call(entry, null, [.. leading, Mode(CobolRounding.Truncation), Flag(pic.IsSingle)]);
        if (truncated.Carrier is Binary64Carrier or ExactCarrier)   // an exact quotient lands in the item once, as a binary64 one does
        {
            var real = NewLocal(ctx.Names.Next(NameStems.RemainderQuotient), new PrimitiveType(Primitive.Double));
            var held64 = B.LocalDecl(real, held);
            subsidiary = new NumX(Load(real), NumericRenderer.FloatItemCarrier(pic));
            return [held64];
        }
        var sq = NewLocal(ctx.Names.Next(NameStems.RemainderQuotient), RuntimeRefs.Types.CobolDec);
        var declaration = B.LocalDecl(sq, num.DecOperandNode(new NumX(held, NumericRenderer.FloatItemCarrier(pic))));
        subsidiary = new NumX(Load(sq), new SdidiCarrier());
        return [declaration];
    }
}
