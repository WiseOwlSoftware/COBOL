// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// CONTINUE AFTER's runtime lanes (ISO §2023:14.9.9.4 GR1) — the legs no stdout golden can pin:
/// the NON-FINITE intervals (`(long)double.NaN` saturates to 0, so a NaN interval is read as zero seconds on
/// purpose, and pins that none of them is the fatal EC-DATA-NOT-FINITE), the raise REPORT the emitted §2023:14.6.13.1.4
/// dispatch consumes, the exact truncation to milliseconds (m = 3, DOC-A.1-39), and the saturation of a huge interval to the maximum
/// meaningful value on EVERY carrier the interval can evaluate on. A suspension is OBSERVED through
/// <see cref="CobolTiming.SuspensionObserver"/>, never timed (no test asserts a wall clock, and a
/// 86,400-second pause is the very thing under test).
/// </summary>
public sealed class CobolTimingTests
{
    private const int MaxMs = (int)(CobolTiming.MaxSeconds * 1000);

    [Fact]
    public void NaNInterval_CheckingOff_NoSuspension_NoReport()
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(double.NaN, checkLessThanZero: false)));
        Assert.Empty(suspensions);   // no suspension at all — observed, not timed
    }

    /// <summary>⛔ a NON-FINITE interval takes the rule of its kind, and never the fatal
    /// EC-DATA-NOT-FINITE: §2023:14.6.13.2 GR3 limits that condition to a sending operand described with a STANDARD
    /// floating-point usage and the emitter raises it where such an operand is READ (CobolFloat.Sending), so a
    /// non-finite double that reaches <see cref="CobolTiming.ContinueAfter(double, bool)"/> is a non-standard usage's
    /// content (or a standard one read with its checking off). The checking is ON here, which is what makes the
    /// absence of the raise a witness. −∞ is a value below zero (§2023:14.9.9.4 GR1 a-c: reported when checked, else a
    /// silent zero), +∞ is a number above the maximum meaningful value (the maximum, because
    /// an infinity is a number), and a NaN is no number: a zero interval, no suspension, no condition.</summary>
    [Fact]
    public void NonFiniteInterval_TakesTheRuleOfItsKind_NeverEcDataNotFinite()
    {
        var suspensions = Observe(() => RunUnit.Run(_ =>
        {
            ExceptionState.Clear();
            ExceptionState.SetChecking(CheckedCondition.DataNotFinite, true);
            Assert.True(CobolTiming.ContinueAfter(double.NegativeInfinity, checkLessThanZero: true));   // GR1b: reported
            Assert.Equal("EC-CONTINUE-LESS-THAN-ZERO", ExceptionState.LastName);
            Assert.False(RunUnit.Current.Exceptions.LastFatal);
            ExceptionState.Clear();
            ExceptionState.SetChecking(CheckedCondition.DataNotFinite, true);
            Assert.False(CobolTiming.ContinueAfter(double.NegativeInfinity, checkLessThanZero: false)); // GR1c: nothing
            Assert.False(CobolTiming.ContinueAfter(double.NaN, checkLessThanZero: true));                // zero interval
            Assert.False(CobolTiming.ContinueAfter(double.NaN, checkLessThanZero: false));
            Assert.Null(ExceptionState.LastName);   // none of the three set a condition
            Assert.False(CobolTiming.ContinueAfter(double.PositiveInfinity, checkLessThanZero: true));  // the maximum
        }));
        Assert.Equal([MaxMs], suspensions);   // only +Infinity suspended, and for exactly the maximum
    }

    [Fact]
    public void NegativeInterval_Checked_ReportsTheRaise_AndSetsTheStatus()
    {
        bool raised = CobolTiming.ContinueAfter(-0.5, checkLessThanZero: true);
        Assert.True(raised);   // the emitted site dispatches §2023:14.6.13.1.4 on this report
    }

    [Fact]
    public void ScaledLane_TruncatedZero_DoesNotSuspend_EvenWhenTheDoubleImageIsAMillisecond()
    {
        // 0.00099999999999999999999 converts to exactly 0.001 in binary64, while the exact truncation to three fraction digits, taken
        // from the unscaled value in its own domain, is 0 (GR1's implicit COMPUTE without ROUNDED). The suspension must
        // follow the EXACT value.
        Assert.Equal(0.001, 0.00099999999999999999999);
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter((Int128)99_999_999_999_999_999_999m, 23, checkLessThanZero: true)));
        Assert.Empty(suspensions);   // the EXACT truncation (0) decides — no suspension, observed not timed
    }

    [Fact]
    public void PositiveInterval_SuspendsForItsTruncatedMilliseconds()
    {
        // The observer's control arm: a real interval IS reported, so an empty list above means "did not suspend",
        // not "the seam is disconnected".
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(2.9375, checkLessThanZero: true)));
        Assert.Equal([2937], suspensions);   // GR1: truncated toward zero after m = 3 digits, no ROUNDED
    }

    /// <summary>GR1's implicit COMPUTE stores the interval, so a binary64 interval is cut after three digits where a COMPUTE of the same
    /// item cuts it: at its exact value. The binary64 nearest 2.9 is below 2.9 (2899 ms), the one nearest 0.001 above it (1 ms), and
    /// no value under a millisecond suspends.</summary>
    [Theory]
    [InlineData(2.9, 2899)]
    [InlineData(0.5, 500)]
    [InlineData(0.001, 1)]
    [InlineData(0.0009, 0)]
    [InlineData(double.Epsilon, 0)]
    [InlineData(86399.9999, 86_399_999)]
    public void Binary64Lane_IsCutAtItsExactValue(double seconds, int expectedMs)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(seconds, checkLessThanZero: false)));
        Assert.Equal(expectedMs == 0 ? [] : new List<int> { expectedMs }, suspensions);
    }

    /// <summary>§2023:14.9.9.4 GR1: an interval above the maximum meaningful value suspends for exactly
    /// the maximum, however large it is: the double is compared with the maximum BEFORE it is narrowed, so 1E30 (past
    /// the long range) and 9.3E18 (just past it) do not wrap to a negative count and suspend 0 s.</summary>
    [Theory]
    [InlineData(1e30)]
    [InlineData(9.3e18)]
    [InlineData(86400.5)]
    [InlineData(86400.0)]
    [InlineData(double.MaxValue)]
    public void HugeInterval_SuspendsForTheMaximumMeaningfulValue(double seconds)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(seconds, checkLessThanZero: false)));
        Assert.Equal([MaxMs], suspensions);
    }

    /// <summary>The SCALED lane: a value at or past 2^63 saturates instead of wrapping — 2^64 must not
    /// suspend 0 s and 2^64 + 3 suspend 3 s — at every scale, including the trailing-P negative scale (a stored
    /// 1 at scale -30 is 10^30).</summary>
    [Theory]
    [InlineData("18446744073709551616", 0)]        // 2^64
    [InlineData("18446744073709551619", 0)]        // 2^64 + 3
    [InlineData("9223372036854775808", 0)]         // 2^63, the first value an unchecked (long) cast turns negative
    [InlineData("99999999999999999999999999999999999999", 0)]   // 38 nines
    [InlineData("170141183460469231731687303715884105727", 0)] // Int128.MaxValue
    [InlineData("99999999999999999999999999999999999999", 20)]  // 10^18 seconds at scale 20
    [InlineData("1", -30)]                                       // trailing P: 10^30
    [InlineData("86401", 0)]
    public void ScaledLane_HugeInterval_SuspendsForTheMaximum(string unscaled, int scale)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(Int128.Parse(unscaled), scale, checkLessThanZero: false)));
        Assert.Equal([MaxMs], suspensions);
    }

    [Theory]
    [InlineData("2900", 3, 2900)]
    [InlineData("29009", 4, 2900)]           // 2.9009 truncates toward zero
    [InlineData("5", 1, 500)]
    [InlineData("1", 3, 1)]
    [InlineData("86399999", 3, 86_399_999)]  // the last interval below the maximum
    [InlineData("86400", 0, MaxMs)]          // exactly the maximum
    [InlineData("2", -3, 2_000_000)]         // trailing P: 2 x 10^3 = 2000 s, under the maximum
    public void ScaledLane_InRange_SuspendsForItsTruncatedMilliseconds(string unscaled, int scale, int expectedMs)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(Int128.Parse(unscaled), scale, checkLessThanZero: false)));
        Assert.Equal([expectedMs], suspensions);
    }

    /// <summary>GR1a/GR1b on the scaled lane: the sign is the unscaled value's, so -0.0005 (which truncates to 0) still
    /// raises the nonfatal condition when checked and does nothing when not.</summary>
    [Fact]
    public void ScaledLane_NegativeFraction_RaisesWhenChecked_AndNeverSuspends()
    {
        var suspensions = Observe(() =>
        {
            Assert.True(CobolTiming.ContinueAfter((Int128)(-5), 4, checkLessThanZero: true));
            Assert.False(CobolTiming.ContinueAfter((Int128)(-5), 4, checkLessThanZero: false));
            Assert.False(CobolTiming.ContinueAfter(Int128.MinValue, 0, checkLessThanZero: false));
        });
        Assert.Empty(suspensions);
    }

    /// <summary>The UNSIGNED-WIDE lane (R10): a 16-byte unsigned COMP-5 item at or above 2^127 does not
    /// reach the runtime through an <c>(Int128)</c> cast that is NEGATIVE there, which would suspend the largest possible
    /// interval for 0 s.</summary>
    [Theory]
    [InlineData("340282366920938463463374607431768211455", 0)]   // 2^128 - 1
    [InlineData("170141183460469231731687303715884105728", 0)]   // 2^127
    [InlineData("340282366920938463463374607431768211455", 5)]
    [InlineData("1", -30)]
    [InlineData("9223372036854775808", 0)]                       // 2^63
    public void UnsignedWideLane_HugeInterval_SuspendsForTheMaximum(string unscaled, int scale)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(UInt128.Parse(unscaled), scale, checkLessThanZero: true)));
        Assert.Equal([MaxMs], suspensions);
    }

    [Theory]
    [InlineData("2900", 3, 2900)]
    [InlineData("3", 0, 3000)]
    [InlineData("5", 4, 0)]                                      // 0.0005 truncates to 0: no suspension
    public void UnsignedWideLane_InRange_SuspendsForItsTruncatedMilliseconds(string unscaled, int scale, int expectedMs)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(UInt128.Parse(unscaled), scale, checkLessThanZero: false)));
        Assert.Equal(expectedMs == 0 ? [] : new List<int> { expectedMs }, suspensions);
    }

    /// <summary>The SDIDI lane: <c>CobolDec.ToUnscaled</c> keeps only the low-order digits a store
    /// could use, so 10^40 would land as 0 and the program suspend 0 s. The interval is read through the saturating
    /// <see cref="CobolNum.PositionOf(CobolDec)"/>: BIG * BIG (3.4 x 10^38), 10^40, 10^6000 and the largest 34-digit
    /// significand at the largest exponent are all above the maximum.</summary>
    [Theory]
    [InlineData("1", 40)]
    [InlineData("1", 6000)]
    [InlineData("34028236692093846346337460743176821145", 1)]    // 3.4 x 10^38, the order of BIG * BIG for BIG = 2^64
    [InlineData("9999999999999999999999999999999999", 6111)]
    [InlineData("864001", -1)]                                    // 86400.1
    public void SdidiLane_HugeInterval_SuspendsForTheMaximum(string sig, int exp)
    {
        var suspensions = Observe(() => Assert.False(CobolTiming.ContinueAfter(new CobolDec(Int128.Parse(sig), exp), checkLessThanZero: false)));
        Assert.Equal([MaxMs], suspensions);
    }

    [Fact]
    public void SdidiLane_InRange_TruncatesInItsOwnDomain_AndNegativesRaise()
    {
        var suspensions = Observe(() =>
        {
            Assert.False(CobolTiming.ContinueAfter(new CobolDec(29, -1), checkLessThanZero: true));              // 2.9 -> 2900 ms
            Assert.False(CobolTiming.ContinueAfter(new CobolDec(9999, -4), checkLessThanZero: true));            // 0.9999 -> 999 ms
            Assert.False(CobolTiming.ContinueAfter(new CobolDec(999, -6), checkLessThanZero: true));             // 0.000999 -> 0
            Assert.False(CobolTiming.ContinueAfter(new CobolDec(0, 0), checkLessThanZero: true));
            Assert.True(CobolTiming.ContinueAfter(new CobolDec(-5, -1), checkLessThanZero: true));               // -0.5: GR1b
            Assert.False(CobolTiming.ContinueAfter(new CobolDec(-1, 40), checkLessThanZero: false));             // -10^40: GR1a, no suspension
        });
        Assert.Equal([2900, 999], suspensions);
    }

    /// <summary>⛔ THE EMITTED CALL IS TOTAL OVER EVERY CARRIER A NumX CAN BE (the
    /// <c>IntegerIntake</c> sibling is <c>IntrinsicCarrierAgreementDriftTests</c>). The carrier list is NOT kept here:
    /// <see cref="NumXCarrier"/> is the compiler's own enumeration, so a fifth carrier fails THIS test (the emitter
    /// throws on a carrier it does not map) before a user meets it. Each carrier must reach the runtime overload of
    /// its own domain, and none may be narrowed by the emitter.</summary>
    [Fact]
    public void ContinueAfterCall_IsTotalOverTheNumXCarriers_AndNarrowsNothing()
    {
        foreach (var carrier in Enum.GetValues<NumXCarrier>())
        {
            var x = Operand(carrier switch { NumXCarrier.Scaled => "e", NumXCarrier.UnsignedWide => "u", NumXCarrier.Sdidi => "d", _ => "r" }, carrier is NumXCarrier.Scaled or NumXCarrier.UnsignedWide ? 2 : 0, carrier);
            Assert.Equal(carrier, x.Carrier);
            var call = Assert.IsType<WiseOwl.Cobol.Lowering.Tree.Call>(NumericRenderer.ContinueAfterNode(x, checkLessThanZero: false));
            var method = Assert.IsType<WiseOwl.Cobol.Lowering.Tree.MethodRef>(call.Target);
            Assert.Equal("ContinueAfter", method.Name);
            WiseOwl.Cobol.Lowering.Tree.EmitType domain = carrier switch
            {
                NumXCarrier.Scaled => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Int128),
                NumXCarrier.UnsignedWide => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.UInt128),
                NumXCarrier.Sdidi => WiseOwl.Cobol.Lowering.Tree.RuntimeRefs.Types.CobolDec,
                _ => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Double),
            };
            Assert.Equal(domain, method.ParameterTypes[0]);   // the overload of the value's own domain
            // the emitter narrows nothing: the value reaches the call widened (the scaled lane's long, through a primitive widening or Int128's implicit operator) or as it
            // is, never through a narrowing conversion (a checked or unchecked numeric narrowing, or a type's explicit operator)
            Assert.DoesNotContain(call.Args, argument => argument is WiseOwl.Cobol.Lowering.Tree.Conversion c
                && !(c.Kind == WiseOwl.Cobol.Lowering.Tree.ConversionKind.NumericWiden
                     || c is { Kind: WiseOwl.Cobol.Lowering.Tree.ConversionKind.UserDefined, UserMethod.Name: "op_Implicit" }));
        }
    }

    /// <summary>⛔ END TO END, NOT SLEEPING: a program whose intervals sit on every lane — a 2^64-second
    /// literal, a PIC 9(20) item, a PIC 9(31) item, a scaled item, a product the planner lifts to the SDIDI
    /// (BIG * BIG = 2^128), a 16-byte unsigned COMP-5 item set to 2^128 - 1 through its alphanumeric image — is compiled
    /// and ACTIVATED IN PROCESS with the suspension observer installed, so the test sees every pause the run unit
    /// would take. Each is above the maximum meaningful value (§2023:14.9.9.4 GR1), so each is exactly 86,400 s; the last four
    /// statements are in-range intervals (a scaled item, a literal finer than a millisecond, a COMP-2 item and a
    /// function's approximation), the control arm that says the observer was connected.</summary>
    [Fact]
    public void CompiledProgram_EveryLaneSuspendsForTheMaximum_NeverForTheWrappedValue()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB1529E2E.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BIG   PIC 9(20) VALUE 18446744073709551616.
            01 HUGE  PIC 9(31) VALUE 9999999999999999999999999999999.
            01 SCL   PIC 9(22)V9(8) VALUE 9999999999999999999999.5.
            01 SM    PIC 9(2) VALUE 2.
            01 U     PIC 9(31) COMP-5.
            01 UX    REDEFINES U PIC X(16).
            01 SMALL PIC 9V9 VALUE 3.9.
            01 REAL-S COMP-2 VALUE 0.25.
            PROCEDURE DIVISION.
                MOVE HIGH-VALUES TO UX.
                CONTINUE AFTER 18446744073709551616 SECONDS.
                CONTINUE AFTER BIG SECONDS.
                CONTINUE AFTER HUGE SECONDS.
                CONTINUE AFTER SCL SECONDS.
                CONTINUE AFTER BIG * BIG SECONDS.
                CONTINUE AFTER HUGE * HUGE SECONDS.
                CONTINUE AFTER SM ** 70 SECONDS.
                CONTINUE AFTER U SECONDS.
                CONTINUE AFTER SMALL SECONDS.
                CONTINUE AFTER 0.0129 SECONDS.
                CONTINUE AFTER REAL-S SECONDS.
                CONTINUE AFTER FUNCTION EXP10 (-2) SECONDS.
                STOP RUN.
            """;
        var suspensions = RunObserved(source, "pb1529_e2e");
        Assert.Equal([MaxMs, MaxMs, MaxMs, MaxMs, MaxMs, MaxMs, MaxMs, MaxMs, 3900, 12, 250, 10], suspensions);
    }

    /// <summary>The same program under STANDARD-DECIMAL arithmetic: every expression is lifted to the SDIDI, whose
    /// 10^40-class values do not land as zero.</summary>
    [Fact]
    public void CompiledProgram_StandardDecimal_EveryExpressionSuspendsForTheMaximum()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB1529SDI.
            OPTIONS.
                ARITHMETIC IS STANDARD-DECIMAL.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BIG   PIC 9(20) VALUE 18446744073709551616.
            01 HUGE  PIC 9(31) VALUE 9999999999999999999999999999999.
            01 SM    PIC 9(2) VALUE 2.
            PROCEDURE DIVISION.
                CONTINUE AFTER BIG * BIG SECONDS.
                CONTINUE AFTER HUGE * HUGE * HUGE SECONDS.
                CONTINUE AFTER SM ** 70 SECONDS.
                CONTINUE AFTER 1.5 SECONDS.
                STOP RUN.
            """;
        Assert.Equal([MaxMs, MaxMs, MaxMs, 1500], RunObserved(source, "pb1529_sdi"));
    }

    /// <summary>Compile <paramref name="source"/> (COBOL-2023) and activate its program in this process, returning
    /// every suspension the run unit requested, in milliseconds. <paramref name="assemblyName"/> is unique per test: .NET
    /// serves a stale assembly of the same name. The generated program references the SAME
    /// <c>WiseOwl.Cobol.Runtime</c> this test does, so the ambient observer sees its <c>CONTINUE AFTER</c> calls.</summary>
    private static List<int> RunObserved(string source, string assemblyName)
    {
        string dir = ScratchDirectory.Create("pb1529e2e");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, assemblyName + ".dll"), CheckOnly: false, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, "the program must compile: " + string.Join("; ", r.Diagnostics.Errors()));
            var assembly = ScratchDirectory.LoadAssembly(Path.Combine(dir, assemblyName + ".dll"));
            Type program = assembly.GetTypes().Single(t => typeof(ICobolProgram).IsAssignableFrom(t) && !t.IsAbstract);
            var instance = (ICobolProgram)Activator.CreateInstance(program, nonPublic: true)!;
            return Observe(() =>
            {
                try { instance.Activate(); }
                catch (StopRun) { }
            });
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Run <paramref name="act"/> with CONTINUE AFTER's suspension REPORTED instead of performed.</summary>
    private static List<int> Observe(Action act)
    {
        var seen = new List<int>();
        CobolTiming.SuspensionObserver.Value = seen.Add;
        try { act(); } finally { CobolTiming.SuspensionObserver.Value = null; }
        return seen;
    }

    /// <summary>An operand of <paramref name="carrier"/> as the typed local <paramref name="name"/>, the node a converted producer hands over for a value it holds.</summary>
    private static NumX Operand(string name, int scale, NumXCarrier carrier)
    {
        var b = new WiseOwl.Cobol.Lowering.Tree.EmitBuilder();
        using var family = b.Family(WiseOwl.Cobol.Lowering.Tree.EmitFamily.NumericExpressions);
        WiseOwl.Cobol.Lowering.Tree.EmitType type = carrier switch
        {
            NumXCarrier.Scaled => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Int64),
            NumXCarrier.UnsignedWide => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.UInt128),
            NumXCarrier.Sdidi => WiseOwl.Cobol.Lowering.Tree.RuntimeRefs.Types.CobolDec,
            NumXCarrier.Binary64 => new WiseOwl.Cobol.Lowering.Tree.PrimitiveType(WiseOwl.Cobol.Lowering.Tree.Primitive.Double),
            _ => throw new InvalidOperationException($"the test builds no operand for the new carrier {carrier}"),
        };
        return new NumX(b.Load(b.LocalAt(b.NewLocal(name, type))), scale, Dec: carrier == NumXCarrier.Sdidi, Real: carrier == NumXCarrier.Binary64, U: carrier == NumXCarrier.UnsignedWide);
    }
}
