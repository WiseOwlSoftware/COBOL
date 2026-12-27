// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The §2023:15.3 type-6 intake: an operand at an integer position as its INTEGER, on the carrier that holds it.</summary>
internal static class FunctionIntegerIntake
{
    /// <summary>A value as a §2023:15.3 type-6 position takes it, its integer on its own carrier (<see cref="FunctionNumericArguments.RawWideArg"/>'s rule);
    /// <paramref name="site"/> adds the run-time integrality check where the value is undecided at compile time.</summary>
    /// <remarks>A binary64 is the integer its content is, every digit of it (<c>CobolExact.FromBinary64</c>), on the exact form: 1.0E+39 is an
    /// integer (§2023:15.64.3 AR1) past the Int128 carrier, and a function whose value depends on it (MOD, ANNUITY, RANDOM,
    /// BOOLEAN-OF-INTEGER) has a value for it. An arm that lands an integer of its own takes the operand itself (<see cref="FunctionNumericArguments.IntegerLanding"/>).</remarks>
    internal static NumX AtIntegerPosition(NumX x, (string Function, int Argument)? site)
    {
        if (!(x.Carrier is Binary64Carrier or SdidiCarrier or ExactCarrier || x.Scale != 0)) return x;
        if (x.Carrier is Binary64Carrier)
        {
            NumX tested = site is { } f ? x with { Node = Checked(IntrinsicBody.CheckedIntegerArgumentReal, x.Node, null, f) } : x;
            return new NumX(Plain(IntrinsicBody.IntegerArgExact, NumericRenderer.ExactOperandNode(tested with { Carrier = new Binary64Carrier() })), new ExactCarrier(0));
        }
        x = OnFormOfItsInteger(x);
        if (x.Carrier is WideCarrier)
        {
            EmitExpr wide = site is { } w ? Checked(IntrinsicBody.CheckedIntegerArgumentWide, x.Node, x.Scale, w) : x.Node;
            return new NumX(Plain(IntrinsicBody.IntegerArgWide, wide, Int(x.Scale)), new WideCarrier(0, Digits: x.Scale > 0 ? Math.Max(1, x.Digits - x.Scale) : x.Digits - x.Scale));
        }
        if (x.Carrier is ExactCarrier)
            return new NumX(Plain(IntrinsicBody.IntegerArgExact, site is { } e ? Checked(IntrinsicBody.CheckedIntegerArgumentExact, x.Node, null, e) : x.Node), new ExactCarrier(0));
        return x.Carrier is SdidiCarrier
            ? x with { Node = Plain(IntrinsicBody.IntegerArgUnboundedDec, site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, x.Node, null, d) : x.Node), WithPrecision = null }
            : new NumX(IntegerIntake(x, wide: true, site), 0);
    }

    /// <summary>A fixed-point value on the exact form that holds it written out as an integer. A value at a negative scale (the item's trailing P
    /// positions, or a product of such items) is an integer whose zeros its digit bound does not count, so the form that holds its unscaled digits
    /// may not hold the integer: <c>AP * AP * E</c> of two <c>PIC 9(28)PPP</c> items and a 17-digit one is 73 digits at scale -6 and an integer of 79.
    /// The value moves to the wide form past the <c>Int128</c> carrier's digits and to the run-time-scaled one, which writes no zero out, past the wide form's.</summary>
    internal static NumX OnFormOfItsInteger(NumX x)
    {
        if (x.Scale >= 0 || x.Carrier is not (ScaledCarrier or UnsignedWideCarrier or WideCarrier)) return x;
        int digits = NumericLanes.DigitBound(new ExactFacts(x.Carrier.Lane, x.Scale, x.Digits, null)) - x.Scale;
        return digits > CobolWide.MaxDigits ? new NumX(NumericRenderer.ExactOperandNode(x), new ExactCarrier(0))
            : digits > PicInfo.ScaledCarrierDigits && x.Carrier is not WideCarrier ? new NumX(NumericRenderer.WideOperand(x), new WideCarrier(x.Scale, Digits: digits + x.Scale))
            : x;
    }

    /// <summary>The intake of a total integer argument whose value the <c>Int128</c> carrier may not hold: <paramref name="x"/>, an integer
    /// already (<see cref="AtIntegerPosition"/>), as its exact value (<c>CobolExact</c>), or null when it is on the Int128 lane, which the
    /// function's ordinary body takes (<see cref="AsIntWide"/>).</summary>
    internal static EmitExpr? ExactInteger(NumX x) =>
        x.Carrier is WideCarrier or ExactCarrier or SdidiCarrier or UnsignedWideCarrier ? NumericRenderer.ExactOperandNode(x) : null;

    /// <summary>
    /// The one narrowing, and it raises rather than wraps. A bare
    /// <c>(long)(…)</c> over an <c>Int128</c>-typed expression would not do: <c>RoslynBackend</c> sets no
    /// <c>checkOverflow</c>, so that cast wraps modulo 2⁶⁴, silently, and before the function's own range
    /// guard can see the value. <c>FUNCTION INTEGER-OF-DAY(P * 100 + 62)</c> with
    /// <c>P PIC 9(18) VALUE 184467440737115466</c> is 2⁶⁴ + 1995046, so a wrapping cast would hand §2023:15.5.2's
    /// 1601..9999 / 1..366 check 1995046 and return a plausible 143951, from an argument nineteen orders of magnitude
    /// away, with no EC-ARGUMENT-FUNCTION even under enabled checking.
    /// <para>Both entries (<see cref="FunctionNumericArguments.IntArg"/> for the numeric channel, <see cref="FunctionNumericArguments.ArgInt"/> for the string one)
    /// funnel here: a value
    /// the receiving body cannot represent is an incorrect argument (§2023:15.3), and the place to say so is where
    /// the narrowing happens, not in each function downstream.</para>
    /// <para>It is the landing for a <b>partial</b> function and only for one. Routing
    /// every integer arm into it would include arms whose function is total (§2023:15.90/§2023:15.91's date validators and
    /// FIND-STRING's argument-3) and for those the raise would be manufactured: their argument rules constrain
    /// nothing but integer-ness, so §2023:15.3 has no "incorrect value … according to the rules specified in the
    /// function definition" to key on. A total argument takes <see cref="AsIntWide"/>, which states the rule.</para>
    /// <para>The <c>Real</c> arm takes the double-typed twin by name rather than by overload: an integer literal
    /// converts implicitly to both <c>Int128</c> and <c>double</c>, and an overload pair would turn
    /// <c>FUNCTION FACTORIAL(5)</c> into a CS0121 ambiguity.</para></summary>
    internal static EmitExpr AsInt(NumX a) => IntegerIntake(a, wide: false);

    /// <summary>
    /// The intake for a <b>total</b> §15 integer argument, no narrowing, therefore no raise point.
    /// </summary>
    /// <remarks>
    /// <para>The rule, and it is a property of the argument, never of the arm that happens to render it: a §15
    /// integer argument whose function definition places <b>no constraint on its VALUE</b> is total (the
    /// returned-value rule answers for every integer) so §2023:15.3's closing paragraph has nothing to fire on
    /// ("the evaluation of an argument results in an incorrect value for that argument or for the returned
    /// value <i>according to the rules specified in the function definition</i>"), and putting
    /// <see cref="AsInt"/>'s §2023:15.3 landing in front of it manufactures an exception condition the standard
    /// does not define. Members today:</para>
    /// <list type="bullet">
    /// <item>BOOLEAN-OF-INTEGER argument-1, §2023:15.13.3 AR1 constrains the SIGN only; §2023:15.13.4 RV1's bit
    /// configuration is mathematical, so 2⁶³ and up are legal.</item>
    /// <item>TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD argument-1, §2023:15.90.3 AR1 / §2023:15.91.3 AR1 say only "shall be
    /// an integer" and r1a is a catch-all.</item>
    /// <item>FIND-STRING argument-3, §2023:15.37.3 AR3 places no value constraint; §2023:15.37.4 RV2/r3 answer for every
    /// integer.</item>
    /// <item>RANDOM argument-1, §2023:15.75.3 AR2 constrains the SIGN only ("it shall be zero or a positive
    /// integer") and §2023:15.75.4 RV3 makes the distinct-sequence subset a floor ("shall include the values from 0
    /// through at least 32767"), not a domain, so a wider seed is legal and its sequence is defined
    /// (the narrow intake would abort the run unit on a 19-digit seed).</item>
    /// <item>ANNUITY argument-2, §2023:15.9.3 AR3 constrains the SIGN only ("a positive integer"). It is
    /// TOTAL too, but its value rides the SDIDI, whose integer reaches past <c>Int128</c>, so the SDIDI arm does not
    /// take this intake: it keeps the position's unbounded SDIDI integer (<see cref="FunctionNumericArguments.DecArg"/> over
    /// <see cref="FunctionNumericArguments.RawArg"/>), and the binary64 arm takes it as a binary64 (<see cref="FunctionNumericArguments.Dbl"/>).</item>
    /// </list>
    /// <para>The runtime body's declared parameter carrier is the totality claim, <c>Int128</c> for a total
    /// argument, <c>long</c> for one the argument rules bound, so an arm here and its body agree on it.</para>
    /// <para>Every legal fixed-point value rides Int128 exactly, so a scale-0 operand passes through raw; the
    /// carrier arms mirror <see cref="AsInt"/> exactly (the SDIDI before the scale test, an SDIDI value carries scale 0
    /// by convention; the unsigned-wide lane narrows through the
    /// <c>CobolNum.Widen</c> funnel, loud past the intermediate).</para>
    /// </remarks>
    internal static EmitExpr AsIntWide(NumX a) => IntegerIntake(a, wide: true);

    /// <summary>The site of the run-time INTEGER check, the function and the argument number the failure names: non-null exactly when
    /// the argument at the integer position <paramref name="i"/> is one the compile-time screen neither proved nor refuted
    /// (<see cref="TypeSixClassifier.NeedsRunTimeIntegerCheck"/>), so the value is tested where it is evaluated. The failure takes the one
    /// path of every broken argument rule: a COBOL-85 element terminates the run unit (the 1985 text has no
    /// exception conditions; §1993:p.B-46 lets the run terminate), a later one raises EC-ARGUMENT-FUNCTION (§2023:15.3 AR14).</summary>
    internal static (string Function, int Argument)? UndecidedIntegerSite(BoundIntrinsicCall ic, int i) =>
        TypeSixClassifier.NeedsRunTimeIntegerCheck(ic.Args[i], ic.Arithmetic) ? (ic.Sig.Name, i + 1) : null;

    /// <summary>The run-time integrality test of <paramref name="value"/> at <paramref name="site"/>, which returns the value it admits.</summary>
    internal static EmitExpr Checked(RuntimeBody body, EmitExpr value, int? scale, (string Function, int Argument) site) =>
        scale is { } s ? Plain(body, value, Int(s), Txt(site.Function), Int(site.Argument)) : Plain(body, value, Txt(site.Function), Int(site.Argument));

    /// <summary>A refused argument of a function whose own rule refuses a negative integer.</summary>
    internal const long RefusedBySign = -1;

    /// <summary>The one §2023:15.3 type-6 intake, total over every carrier A <see cref="NumX"/> can be, on the operand's own carrier: the binary64, the SDIDI or the
    /// scaled integer, narrowed to a <c>long</c> (<paramref name="wide"/> false, <c>IntegerArg</c>, <see cref="AsInt"/>) or kept on the <c>Int128</c> carrier
    /// (<paramref name="wide"/> true, <see cref="AsIntWide"/>). <paramref name="site"/> adds the run-time
    /// integrality check where the value is undecided at compile time. <paramref name="refused"/> is the integer an infinity or a NaN is handed on as with checking off
    /// (<c>NumericArguments.NoInteger</c>): one for which the function gives its documented result; the <c>long</c> landing hands on the extreme of the sign.</summary>
    /// <remarks>The unsigned-wide lane funnels through <see cref="NumericRenderer.DeU"/> first, loud past the Int128 intermediate, and then rides the ordinary scaled
    /// arm, scale included. The carrier is read before the scale: an SDIDI value carries scale 0 by convention, so a scale test would pass its expression through raw.
    /// <c>IntrinsicCarrierAgreementDriftTests.EveryIntegerIntake_IsTotalOverTheNumXCarriers</c> proves both widths accept every settled one.</remarks>
    internal static EmitExpr IntegerIntake(NumX a, bool wide, (string Function, int Argument)? site = null, long refused = RefusedBySign)
    {
        a = NumericRenderer.DeU(a);
        switch (a.Carrier)
        {
            case Binary64Carrier:
                EmitExpr real = site is { } r ? Checked(IntrinsicBody.CheckedIntegerArgumentReal, a.Node, null, r) : a.Node;
                return wide ? Plain(IntrinsicBody.IntegerArgWideReal, real, Lng(refused)) : Plain(IntrinsicBody.IntegerArgReal, real);
            case SdidiCarrier:
                EmitExpr dec = site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, a.Node, null, d) : a.Node;
                return wide ? Plain(IntrinsicBody.IntegerArgWideDec, dec, Lng(refused)) : Plain(IntrinsicBody.IntegerArgDec, dec);
            case ScaledCarrier:
                EmitExpr value = site is { } s && a.Scale != 0 ? Checked(IntrinsicBody.CheckedIntegerArgumentScaled, a.Node, a.Scale, s) : a.Node;
                if (a.Scale != 0) return Plain(wide ? IntrinsicBody.IntegerArgWideScaled : IntrinsicBody.IntegerArgScaled, value, Int(a.Scale));
                return wide ? value : Plain(IntrinsicBody.IntegerArg, value);
            default:
                throw new InvalidOperationException($"an integer position reads no value on {a.Carrier}: the Widen funnel and the renderer settle it");
        }
    }
}
