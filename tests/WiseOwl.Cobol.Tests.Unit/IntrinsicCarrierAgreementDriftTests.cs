// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ TWO CARRIERS IMPLEMENT ONE RULE, SO THE RULE MUST BE ASSERTED ON BOTH.
/// </summary>
/// <remarks>
/// <para>
/// <c>IntrinsicRenderer.RenderNum</c> routes on <c>AnyRealArgument</c>, so every exact-family function with a §2023:15.3
/// type-10 (numeric) position has an exact <see cref="Int128"/> body AND a binary64 one (a type-6 position takes its
/// integer before the lane is chosen). Its sibling <c>FunctionCarrierLawTests</c> asserts the
/// second body EXISTS; nothing asserted that the two AGREE, and they did not. MOD's §2023:15.64.3 AR2 zero-divisor rule
/// was written into both bodies and then corrected in only one: <c>ModReal</c> read <c>b == 0 ? 0 : …</c>, a
/// second independent guard that returned the §2023:15.3 default without ever SETTING EC-ARGUMENT-FUNCTION. Under
/// <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c> the run unit sailed past a condition Table 13
/// (§2023:14.6.13.1.1) makes FATAL.
/// </para>
/// </remarks>
public sealed class IntrinsicCarrierAgreementDriftTests
{
    /// <summary>Run <paramref name="body"/> with EC-ARGUMENT-FUNCTION checking forced on, restoring it after —
    /// the flag is process-global ambient state, so a leak would silently arm every later test in the class.</summary>
    private static void UnderChecking(Action body)
    {
        bool saved = ExceptionState.IsChecked(CheckedCondition.ArgumentFunction);
        ExceptionState.SetChecking(CheckedCondition.ArgumentFunction, true);
        try { body(); }
        finally { ExceptionState.SetChecking(CheckedCondition.ArgumentFunction, saved); }
    }

    /// <summary>
    /// §2023:15.64.3 AR2 / §2023:15.77.3 AR2: a zero divisor sets EC-ARGUMENT-FUNCTION — from EVERY carrier the function has:
    /// the exact <see cref="Int128"/> lane, the SDIDI decimal carrier (an arithmetic-expression argument under
    /// ARITHMETIC IS STANDARD-DECIMAL) and, for REM, binary64. MOD has no binary64 carrier: both its positions are
    /// §2023:15.3 type 6, so the renderer takes their integers before any lane is chosen. The binary64 arm
    /// once returned 0.0 and raised nothing, and the test was named "BothCarriers" while three bodies existed, the
    /// third — <c>RemDec</c> — raising under MOD's name and MOD's clause.
    /// </summary>
    [Theory]
    [InlineData("MOD")]
    [InlineData("REM")]
    public void ZeroDivisor_RaisesFromEveryCarrier(string fn)
    {
        UnderChecking(() =>
        {
            // The EXACT (Int128) carrier — this arm was already correct.
            var exact = Assert.Throws<CobolFatalException>(() =>
                fn == "MOD" ? NumericFunctions.ModScaled(11, 0) : NumericFunctions.RemScaled(11, 0));

            // The SDIDI (CobolDec) carrier — this arm named the WRONG function's rule.
            var dec = Assert.Throws<CobolFatalException>(() => fn == "MOD"
                ? NumericFunctions.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0))
                : NumericFunctions.RemDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0)));

            // The native SDIDI lane's exact-argument body and the exact wide body.
            var exactValue = Assert.Throws<CobolFatalException>(() => fn == "MOD"
                ? NumericFunctions.ModWhole(CobolExact.From(11, 0), CobolExact.From(0, 0)).Image
                : NumericFunctions.RemWhole(CobolExact.From(11, 0), CobolExact.From(0, 0)).Image);
            var wide = Assert.Throws<CobolFatalException>(() =>
                fn == "MOD" ? NumericFunctions.ModWide(CobolWide.From(11), CobolWide.From(0)) : NumericFunctions.RemWide(CobolWide.From(11), CobolWide.From(0)));

            var carriers = new List<CobolFatalException> { exact, dec, exactValue, wide };
            // The BINARY64 carrier, reached whenever a type-10 argument renders as a double — this arm was silent.
            if (fn == "REM") carriers.Add(Assert.Throws<CobolFatalException>(() => NumericFunctions.RemReal(11d, 0d)));

            foreach (var e in carriers)
            {
                Assert.Equal("EC-ARGUMENT-FUNCTION", e.EcName);
                // One raise site per RULE means one message per rule: the citation cannot drift between carriers.
                Assert.Equal(exact.Message, e.Message);
                Assert.Contains(fn + " with a zero divisor", e.Message);   // the raise site names its OWN function
            }
            Assert.Contains(fn == "MOD" ? "15.64.3" : "15.77.3", exact.Message);
        });
    }

    /// <summary>With checking DISABLED, §2023:15.3's closing paragraph makes the returned value implementor-defined —
    /// but it must be the SAME implementor-defined value from both carriers, for the same reason §2023:15.4 forbids a
    /// result that depends on its receiver's shape.</summary>
    [Fact]
    public void ZeroDivisor_UncheckedDefault_AgreesAcrossCarriers()
    {
        bool saved = ExceptionState.IsChecked(CheckedCondition.ArgumentFunction);
        ExceptionState.SetChecking(CheckedCondition.ArgumentFunction, false);
        try
        {
            Assert.Equal(0, (double)NumericFunctions.ModScaled(11, 0));
            Assert.Equal(0, NumericFunctions.ModDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), CobolDec.From(11, 0), CobolDec.From(0, 0)).ToDouble());
            Assert.Equal(0, NumericFunctions.ModWhole(CobolExact.From(11, 0), CobolExact.From(0, 0)).Image.ToDouble());
            Assert.Equal(0, NumericFunctions.RemWhole(CobolExact.From(11, 0), CobolExact.From(0, 0)).Image.ToDouble());
            Assert.Equal(0, (double)NumericFunctions.RemScaled(11, 0));
            Assert.Equal(0, NumericFunctions.RemReal(11d, 0d));
        }
        finally { ExceptionState.SetChecking(CheckedCondition.ArgumentFunction, saved); }
    }

    /// <summary>
    /// §2023:15.17.3's two VALUE rules hold from ALL THREE carriers COMBINED-DATETIME has: the exact
    /// <see cref="Int128"/> lane, the SDIDI, and binary64. The third had NO argument rule at all — measured,
    /// <c>FUNCTION COMBINED-DATETIME(1, F)</c> with a COMP-2 F holding 86400 computed 1.8639999999999 and set no
    /// exception condition, while the identical value in a <c>PIC 9(5)V9(8)</c> item terminated the run unit in
    /// the same program. §2023:15.17.3 AR2 constrains the argument's VALUE ("in standard numeric time form", which
    /// §2023:15.5.5 defines by magnitude), so the USAGE of the item holding it cannot decide whether §2023:15.3's
    /// "incorrect value for that argument" applies. One rule ⇒ one raise site ⇒ one message, asserted.
    /// </summary>
    [Fact]
    public void CombinedDatetime_ScreensItsArguments_FromEveryCarrier()
    {
        UnderChecking(() =>
        {
            // §2023:15.17.3 AR2 — 86 400 seconds is outside standard numeric time form (§2023:7.3.17.4 GR5, the implied OFF).
            var exact = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetime(1, 86400, 0));
            var dec = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetimeDec(
                DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 1, CobolDec.From(86400, 0)));
            var real = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetimeReal(1, 86400));
            foreach (var e in new[] { exact, dec, real })
            {
                Assert.Equal("EC-ARGUMENT-FUNCTION", e.EcName);
                Assert.Equal(exact.Message, e.Message);
            }
            // §2023:15.17.3 AR1 — and the §2023:15.5.2 integer date form's ceiling, from each carrier, with its own message.
            var d1 = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetime(3067672, 0, 0));
            var d2 = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetimeDec(
                DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 3067672, CobolDec.From(0, 0)));
            var d3 = Assert.Throws<CobolFatalException>(() => DateTimeFunctions.CombinedDatetimeReal(3067672, 0));
            Assert.Equal(d1.Message, d2.Message);
            Assert.Equal(d1.Message, d3.Message);
            Assert.Contains("15.5.2", d1.Message);
        });
        // ⛔ AND THE FAILURE BRANCH MUST BE REACHABLE ONLY AT THE BOUND. One step inside it every carrier answers
        // §2023:15.17.4 RV1's expression — a guard that raised early would be as wrong as one that never raised.
        // Each expected value is §2023:15.17.4 RV1's expression evaluated by hand at the argument's OWN scale,
        // never a measurement: argument-1 + (argument-2 / 100000).
        //   exact   86 399.999 99       / 100000 = 0.863 999 999 9       + 1 = 1.863 999 999 9
        //                                             read at scale 5+5 = 10 -> the unscaled 18 639 999 999
        //   SDIDI   86 399.999 999 99   / 100000 = 0.863 999 999 999 9   + 1 = 1.863 999 999 999 9
        //   binary64 86 399.999 9       / 100000 = 0.863 999 999         + 1 = 1.863 999 999
        Assert.Equal((Int128)18639999999, DateTimeFunctions.CombinedDatetime(1, 8639999999, 5));
        // ↳ compared as a VALUE, not as a (Sig, Exp) pair: §2023:15.4.1 r1 says the returned value shall EQUAL the
        //   expression's, and a carrier is free to keep trailing zeros that record equality would reject.
        Assert.Equal(0, CobolDec.Compare(
            CobolDec.From(18639999999999, 13),
            DateTimeFunctions.CombinedDatetimeDec(DecArithmetic.Sdidi(CobolRounding.NearestAwayFromZero), 1, new CobolDec(8639999999999, -8))));
        Assert.Equal(1.863999999, DateTimeFunctions.CombinedDatetimeReal(1, 86399.9999), 9);
    }

    /// <summary>
    /// ⛔ THE INTEGER INTAKE IS TOTAL OVER EVERY CARRIER A NumX CAN BE. The bounded and the
    /// total landing are not two hand-copied dispatches: a narrow one without an unsigned-wide arm lets a COMP-5 item over
    /// a 19+-digit unsigned PICTURE at INTEGER-OF-DATE / CHAR / BASE-CONVERT reach Roslyn as a CS1503. The carrier
    /// list is NOT kept here: <see cref="WiseOwl.Cobol.Lowering.Emit.NumXCarrier"/> is the compiler's own enumeration, so a
    /// fifth carrier fails THIS test (the intake throws on a carrier it does not map) before it can reach a user.
    /// Every (carrier × width) pair must render a call onto the runtime's integrality-checked intake family.
    /// </summary>
    [Fact]
    public void EveryIntegerIntake_IsTotalOverTheNumXCarriers()
    {
        foreach (var carrier in Enum.GetValues<WiseOwl.Cobol.Lowering.Emit.NumXCarrier>())
        foreach (bool wide in new[] { false, true })
        {
            var x = Operand(carrier switch { WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Scaled => "e", WiseOwl.Cobol.Lowering.Emit.NumXCarrier.UnsignedWide => "u", WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Sdidi => "d", _ => "r" }, carrier is WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Scaled or WiseOwl.Cobol.Lowering.Emit.NumXCarrier.UnsignedWide ? 2 : 0, carrier);
            Assert.Equal(carrier, x.Carrier);
            using var family = WiseOwl.Cobol.Lowering.Emit.NumNodes.Shared.B.Family(WiseOwl.Cobol.Lowering.Tree.EmitFamily.IntrinsicFunctions);
            string call = WiseOwl.Cobol.Backend.CSharp.Printing.CSharpExprPrinter.OutsideAnyType.Print(WiseOwl.Cobol.Lowering.Emit.IntrinsicRenderer.IntegerIntake(x, wide));
            Assert.StartsWith("NumericArguments.IntegerArg", call);
            // A scaled operand (scale != 0) and every non-scaled carrier go through the integrality-checked family; a
            // scale-0 operand is integral by construction and is the only shape that is not routed through it.
            Assert.Contains(carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Scaled || carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.UnsignedWide
                ? "Scaled" : carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Sdidi ? "Dec" : "Real", call);
        }
    }

    /// <summary>⛔ THE §2023:15.3 TYPE-6 INTEGRALITY RULE, ASSERTED ON THE RUNTIME BODIES ON EVERY CARRIER:
    /// a value with a nonzero fraction is an incorrect argument — EC-ARGUMENT-FUNCTION is raised under enabled
    /// checking — while an integral value of the same carrier (a scale-1 <c>2.0</c>, a COMP-2 <c>3.0</c>, the SDIDI
    /// <c>10 × 10⁻¹</c>) is accepted and is the integer it names; with checking off the truncated integer continues.</summary>
    [Fact]
    public void TheIntegerIntake_RaisesOnAFractionOnEveryCarrier_AndAcceptsAnIntegralValue()
    {
        // Integral values are integers on every carrier, narrow and wide.
        Assert.Equal(2, NumericArguments.IntegerArgScaled(20, 1));
        Assert.Equal(3, NumericArguments.IntegerArgReal(3.0));
        Assert.Equal(1, NumericArguments.IntegerArgDec(new CobolDec(10, -1)));
        Assert.Equal((Int128)2, NumericArguments.IntegerArgWideScaled(20, 1));
        Assert.Equal((Int128)3, NumericArguments.IntegerArgWideReal(3.0, -1));
        Assert.Equal((Int128)1, NumericArguments.IntegerArgWideDec(new CobolDec(10, -1), -1));
        // A trailing-P item (negative scale) is the stored digits times 10^|scale|.
        Assert.Equal(200, NumericArguments.IntegerArgScaled(2, -2));

        // A fraction raises EC-ARGUMENT-FUNCTION when its checking is enabled (fatal, Table 13) ...
        UnderChecking(() =>
        {
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgScaled(35, 1));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgReal(2.5));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgDec(new CobolDec(35, -1)));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgWideScaled(35, 1));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgWideReal(2.5, -1));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgWideDec(new CobolDec(35, -1), -1));
            // ... a digit PAST the ninth fraction digit is still a fraction (the exact value, never a truncated copy).
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgScaled(Int128.Parse("20000000000000001"), 16));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgDec(new CobolDec(1, -50)));
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgUnboundedDec(new CobolDec(35, -1)));
            // The integer of a binary64 past Int128 is an integer: every digit of its exact expansion (MOD (1.0E+39, 7) is 5).
            Assert.Equal("999999999999999939709166371603178586112", NumericArguments.IntegerArgExact(CobolExact.FromBinary64(1.0E+39)).MagnitudeDigits());
            Assert.Throws<CobolFatalException>(() => NumericArguments.IntegerArgExact(CobolExact.FromBinary64(2.5)));
            // The SDIDI integer the position keeps ON the SDIDI (IntrinsicRenderer.RawArg) is past Int128 and raises
            // nothing even under checking: 10^40 is an integer (MOD(10 ** 40, 3)).
            Assert.Equal(new CobolDec(1, 40), NumericArguments.IntegerArgUnboundedDec(new CobolDec(1, 40)));
        });
        // ... and with checking off the truncated integer is the result the implementor defines.
        Assert.Equal(3, NumericArguments.IntegerArgScaled(35, 1));
        Assert.Equal(2, NumericArguments.IntegerArgReal(2.5));
        Assert.Equal(-3, NumericArguments.IntegerArgScaled(-35, 1));
        Assert.Equal(new CobolDec(-3, 0), NumericArguments.IntegerArgUnboundedDec(new CobolDec(-35, -1)));
    }

    /// <summary>An infinity and a NaN are no integers (§2023:15.3 AR6): every integer intake raises EC-ARGUMENT-FUNCTION for one, and
    /// unchecked hands on the integer its function refuses, for which the function gives the result of A.1 item 90.</summary>
    [Theory]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    [InlineData(double.NaN)]
    public void AValueThatIsNoInteger_IsRefusedByEveryIntake(double value)
    {
        CobolDec image = double.IsNaN(value) ? CobolDec.NaN : CobolDec.Infinite(value);
        Func<Int128>[] intakes =
        [
            () => NumericArguments.IntegerArgWideReal(value, -7), () => NumericArguments.IntegerArgWideDec(image, -7),
            () => NumericArguments.IntegerArgSaturatingReal(value, -7), () => NumericArguments.IntegerArgSaturatingDec(image, -7),
        ];
        Assert.All(intakes, intake => Assert.Equal(-7, intake()));
        UnderChecking(() => Assert.All(intakes, intake => Assert.Contains("EC-ARGUMENT-FUNCTION", Assert.Throws<CobolFatalException>(() => { intake(); }).Message)));
        // A refused date is out of range (1), never the valid one that 0 would say; a refused argument-3 of FIND-STRING leaves no match.
        Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(NumericArguments.IntegerArgSaturatingReal(value, -1)));
        Assert.Equal(1, DateTimeFunctions.TestDayYyyyddd(NumericArguments.IntegerArgSaturatingReal(value, -1)));
        Assert.Equal(0, TextFunctions.FindString("abcabc", "abc", false, NumericArguments.IntegerArgSaturatingReal(value, long.MaxValue), false));
    }

    /// <summary>The behaviour the carrier exists for, asserted end to end on the runtime bodies: the three total
    /// arguments answer their spec verdict past <c>long</c>, from BOTH carriers, and raise nothing even with
    /// EC-ARGUMENT-FUNCTION checking ENABLED — the leg that must not abort the run unit on conforming source.</summary>
    [Fact]
    public void TheTotalArguments_AnswerPastLong_AndRaiseNothingUnderChecking()
    {
        Int128 past = Int128.Parse("12345678901234567890");                 // 20 digits — beyond long.MaxValue
        UnderChecking(() =>
        {
            Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(past));               // §2023:15.90.4 RV1a — > 99 999 999
            Assert.Equal(1, DateTimeFunctions.TestDayYyyyddd(past));                 // §2023:15.91.4 RV1a — > 9 999 999
            Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(-past));              // r1a's LOWER half
            Assert.Equal(1, DateTimeFunctions.TestDayYyyyddd(-past));
            // A binary64 argument reaches the ONE body through the clamping intake (IntrinsicRenderer.IntArgWideSaturating),
            // which clamps past the carrier rather than raising (0 would be "valid" on its own binary64
            // body). These asserts are the witness that the clamp cannot change the answer for its members.
            Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(NumericArguments.IntegerArgSaturatingReal(1e19, -1)));
            Assert.Equal(1, DateTimeFunctions.TestDayYyyyddd(NumericArguments.IntegerArgSaturatingReal(1e19, -1)));
            Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(NumericArguments.IntegerArgSaturatingReal(1e40, -1)));
            // The SDIDI twin: 10^40 under STANDARD-DECIMAL was a fatal EC-SIZE-OVERFLOW through the wide landing.
            Assert.Equal(1, DateTimeFunctions.TestDateYyyymmdd(NumericArguments.IntegerArgSaturatingDec(new CobolDec(1, 40), -1)));
            Assert.Equal(1, DateTimeFunctions.TestDayYyyyddd(NumericArguments.IntegerArgSaturatingDec(new CobolDec(-1, 40), -1)));
            Assert.Equal(20240229, NumericArguments.IntegerArgSaturatingDec(new CobolDec(20240229, 0), -1));
            Assert.Equal(0, TextFunctions.FindString("abcabc", "abc", false, NumericArguments.IntegerArgSaturatingDec(new CobolDec(1, 40), -1), false));
            Assert.Equal(1, TextFunctions.FindString("abcabc", "abc", false, NumericArguments.IntegerArgSaturatingDec(new CobolDec(-1, 40), -1), false));
            // §2023:15.37.4 RV3 — argument-3 ignores every match, so none is left and the answer is 0, not a position.
            Assert.Equal(0, TextFunctions.FindString("abcabc", "abc", false, past, false));
            Assert.Equal(0, TextFunctions.FindString("abcabc", "abc", true, past, false));
            // ... and the clamped extremes answer as every count past the matches (0) and every negative count (the
            // first match) does.
            Assert.Equal(0, TextFunctions.FindString("abcabc", "abc", false, NumericArguments.IntegerArgSaturatingReal(1e39, -1), false));
            Assert.Equal(1, TextFunctions.FindString("abcabc", "abc", false, NumericArguments.IntegerArgSaturatingReal(-1e39, -1), false));
            Assert.Equal(1, TextFunctions.FindString("abcabc", "abc", false, -1, false));
        });
        // The in-window verdicts are unchanged by the widening (the r1a guard makes the int narrowing exact).
        Assert.Equal(0, DateTimeFunctions.TestDateYyyymmdd(20240229));
        Assert.Equal(3, DateTimeFunctions.TestDateYyyymmdd(20230229));
        Assert.Equal(0, DateTimeFunctions.TestDayYyyyddd(2024366));
        Assert.Equal(2, DateTimeFunctions.TestDayYyyyddd(2023366));
        Assert.Equal(4, TextFunctions.FindString("abcabc", "abc", false, 1, false));
    }

    /// <summary>An operand of <paramref name="carrier"/> as the typed local <paramref name="name"/>, the node a converted producer hands over for a value it holds.</summary>
    private static WiseOwl.Cobol.Lowering.Emit.NumX Operand(string name, int scale, WiseOwl.Cobol.Lowering.Emit.NumXCarrier carrier)
    {
        var b = new WiseOwl.Cobol.Lowering.Tree.EmitBuilder();
        using var family = b.Family(WiseOwl.Cobol.Lowering.Tree.EmitFamily.NumericExpressions);
        WiseOwl.Cobol.Lowering.Tree.EmitType type = carrier switch
        {
            WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Scaled => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Int64),
            WiseOwl.Cobol.Lowering.Emit.NumXCarrier.UnsignedWide => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.UInt128),
            WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Sdidi => WiseOwl.Cobol.Lowering.Tree.RuntimeRefs.Types.CobolDec,
            WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Binary64 => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Double),
            _ => throw new InvalidOperationException($"the test builds no operand for the new carrier {carrier}"),
        };
        return new WiseOwl.Cobol.Lowering.Emit.NumX(b.Load(b.LocalAt(b.NewLocal(name, type))), scale, Dec: carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Sdidi, Real: carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.Binary64, U: carrier == WiseOwl.Cobol.Lowering.Emit.NumXCarrier.UnsignedWide);
    }
}
