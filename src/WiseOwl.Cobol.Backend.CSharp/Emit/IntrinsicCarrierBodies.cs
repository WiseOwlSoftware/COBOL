// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;

using WiseOwl.Cobol.Backend.CSharp.Roslyn;

namespace WiseOwl.Cobol.Backend.CSharp.Emit;

/// <summary>
/// ⛔ WHICH RUNTIME BODY SERVES A FUNCTION ON EACH EXACT CARRIER IS ONE TABLE: A ROW PER FUNCTION, A COLUMN PER CARRIER (kb/Work
/// PB6267). <see cref="IntrinsicRenderer"/> reads a function's row and builds only each body's argument list; it never spells a
/// function's body in a switch of its own. Keyed on the catalog function name (kb/Work PB4370), each body named through its
/// <c>nameof</c>-anchored <see cref="RuntimeApi.IntrinsicBody"/> constant (kb/Work PB2627), so a renamed or deleted body fails the
/// build and the reachability census sees each one a program can reach. The table lives in the backend, never in
/// <c>intrinsics.json</c>: the catalog row carries no runtime member name (DESIGN-architecture-review §8.3 (5)).
/// </summary>
/// <remarks>
/// <para>The columns are the carriers on which a function's value is formed from EXACT arguments: the SDIDI under native and under a
/// standard arithmetic mode (<see cref="Row.SdidiFor"/>, <c>IntrinsicRenderer.RenderDec</c>), the run-time-scaled exact value
/// (<see cref="Row.Exact"/>, <c>RenderExactUnary</c>), the exact wide intermediate (<see cref="Row.Wide"/>, <c>RenderWide</c>) and
/// the native cross-aligning list's whole value (<see cref="Row.WholeAligned"/>, <c>RenderWholeAligned</c>). Two columns are not
/// here, each for its own reason: the binary64 column is <see cref="IntrinsicRenderer.Binary64Bodies"/>, a function-keyed table
/// already, with the intake refinements <see cref="IntrinsicRenderer.WholeRangeBodies"/>, <see cref="IntrinsicRenderer.WideBodies"/>
/// and <see cref="IntrinsicRenderer.ExactListBodies"/>; and the scaled Int128 column is <c>RenderNum</c>'s explicit switch, because
/// each of its arms takes its arguments its own way (the unsigned-wide twins, the receiver-bound selection, the aligned pair, the
/// date intake).</para>
/// <para>Which column a call takes is not this table's question: the lane choice is <c>RenderNum</c>'s and
/// <c>IntrinsicCarrierRules</c>' (kb/Work PB6257). The bound layer's restatements of the SDIDI column
/// (<c>IntrinsicCarrierRules.NativeSdidiBodies</c> and its two result sets) are held to these rows by
/// <c>FunctionValueLaneDriftTests</c>, which reads the rows themselves.</para>
/// </remarks>
internal static class IntrinsicCarrierBodies
{
    /// <summary>A function's bodies, one per exact carrier; a null column is a carrier the function has no body on.</summary>
    internal sealed record Row
    {
        /// <summary>The SDIDI body under EVERY arithmetic mode, unless the mode's own column below replaces it.</summary>
        public SdidiBody? Sdidi { get; init; }

        /// <summary>The SDIDI body under NATIVE arithmetic where it differs from <see cref="Sdidi"/> (the exact-value bodies,
        /// kb/Work PB4111, PB4568).</summary>
        public SdidiBody? NativeSdidi { get; init; }

        /// <summary>The SDIDI body under a STANDARD arithmetic mode where it differs from <see cref="Sdidi"/>.</summary>
        public SdidiBody? StandardSdidi { get; init; }

        /// <summary>The body over a run-time-scaled exact argument (<c>NumX.Exact</c>, kb/Work PB4575 review R1-2).</summary>
        public ExactBody? Exact { get; init; }

        /// <summary>The body over the exact wide intermediate (<c>NumX.Wide</c>, kb/Work PB3953).</summary>
        public WideBody? Wide { get; init; }

        /// <summary>The body of a native cross-aligning list whose alignment may leave the Int128 carrier (kb/Work PB4792, PB4826):
        /// the exact arguments in, the whole value out.</summary>
        public string? WholeAligned { get; init; }

        /// <summary>The SDIDI body under the arithmetic mode in effect (<paramref name="standard"/>: a standard mode).</summary>
        public SdidiBody? SdidiFor(bool standard) => (standard ? StandardSdidi : NativeSdidi) ?? Sdidi;
    }

    /// <summary>One SDIDI-lane body: the runtime body, how its arguments enter it, and the carrier its value is returned on.
    /// <paramref name="LocaleBody"/> is NUMVAL-C's LOCALE form (§2023:15.68.2), the one row whose body depends on the call.</summary>
    internal sealed record SdidiBody(string Body, SdidiIntake Intake, SdidiResult Result, string? LocaleBody = null);

    /// <summary>How a <see cref="SdidiBody"/>'s arguments enter it. <c>Mode</c> is the intermediate rounding mode (the exact-value
    /// bodies round once in it), <c>Arithmetic</c> the decimal engine's mode, <c>Dec</c> an SDIDI operand, <c>Exact</c> the argument's
    /// exact value (kb/Work PB4111, PB4568), <c>Int</c> the §2023:15.3 integer landing.</summary>
    internal enum SdidiIntake
    {
        /// <summary>NUMVAL's string, comma flag and digit cap.</summary>
        Numval,
        /// <summary>NUMVAL-C's string and currency (or LOCALE) operand and its flags.</summary>
        NumvalC,
        /// <summary>NUMVAL-F's mode, string, comma flag, digit cap and exponent width (kb/Work PB5719).</summary>
        NumvalF,
        /// <summary>COMBINED-DATETIME's mode, integer date, SDIDI seconds and LEAP-SECOND state (a date body).</summary>
        CombinedDatetime,
        /// <summary>One SDIDI operand.</summary>
        Dec,
        /// <summary>The arithmetic mode and one SDIDI operand.</summary>
        ArithmeticDec,
        /// <summary>The arithmetic mode and one integer operand.</summary>
        ArithmeticInt,
        /// <summary>The arithmetic mode and two SDIDI operands.</summary>
        ArithmeticDecPair,
        /// <summary>The SDIDI operand list.</summary>
        DecList,
        /// <summary>The arithmetic mode and the SDIDI operand list.</summary>
        ArithmeticDecList,
        /// <summary>The arithmetic mode, the leading SDIDI operand and the SDIDI tail (PRESENT-VALUE's rate, then the amounts).</summary>
        ArithmeticDecLeadTail,
        /// <summary>Two exact operands.</summary>
        ExactPair,
        /// <summary>The exact operand list.</summary>
        ExactList,
        /// <summary>The intermediate rounding mode and the exact operand list.</summary>
        ModeExactList,
        /// <summary>The intermediate rounding mode, the leading exact operand and the exact tail (PRESENT-VALUE).</summary>
        ModeExactLeadTail,
        /// <summary>The intermediate rounding mode, an exact operand and an SDIDI operand (ANNUITY's rate and period count).</summary>
        ModeExactThenDec,
    }

    /// <summary>The carrier a <see cref="SdidiBody"/>'s value is returned on.</summary>
    internal enum SdidiResult
    {
        /// <summary>The SDIDI itself (<c>NumX.Dec</c>).</summary>
        Sdidi,
        /// <summary>A run-time-scaled exact value (<c>NumX.Exact</c>) that its consumer settles or lowers to the SDIDI image.</summary>
        Whole,
        /// <summary>An exact scale-0 integer (SIGN's −1/0/+1, an ordinal).</summary>
        Scalar,
    }

    /// <summary>One body over a run-time-scaled exact argument, and the shape of its value.</summary>
    internal sealed record ExactBody(string Body, ExactShape Shape);

    /// <summary>The value an <see cref="ExactBody"/> returns.</summary>
    internal enum ExactShape
    {
        /// <summary>The argument's own digits (ABS): the value keeps the argument's precision.</summary>
        OwnPrecision,
        /// <summary>An exact scale-0 integer (SIGN's −1/0/+1).</summary>
        Scalar,
        /// <summary>An integer on the exact carrier (INTEGER, INTEGER-PART): precision 0.</summary>
        Integral,
        /// <summary>A fraction formed in the intermediate rounding mode (FRACTION-PART): precision unknown.</summary>
        ModeFraction,
    }

    /// <summary>One body over the exact wide intermediate, and how its arguments, its value's scale and its work bound are formed.</summary>
    internal sealed record WideBody(string Body, WideShape Shape);

    /// <summary>The shape of a <see cref="WideBody"/>: its argument list (each argument aligned to the common scale), its value's
    /// scale and the digits its work needs, which must fit the wide form's <c>CobolWide.MaxDigits</c> (kb/Work PB3953).</summary>
    internal enum WideShape
    {
        /// <summary>ABS: argument-1, at its own scale, the widest argument's digits.</summary>
        OwnScale,
        /// <summary>SIGN: argument-1, an exact scale-0 integer.</summary>
        Sign,
        /// <summary>INTEGER: argument-1 and its scale, scale 0, one digit more for the floor (a negative scale is an integer already,
        /// its zeros multiplied in).</summary>
        Floor,
        /// <summary>INTEGER-PART: argument-1 and its scale, scale 0.</summary>
        Truncate,
        /// <summary>FRACTION-PART: argument-1 and its scale, at its own scale.</summary>
        Fraction,
        /// <summary>MOD, REM: the two arguments, at the common scale.</summary>
        Pair,
        /// <summary>MAX, MIN: the list, at the common scale (the selected value whole).</summary>
        Selection,
        /// <summary>ORD-MAX, ORD-MIN: the list, an exact scale-0 ordinal.</summary>
        Ordinal,
        /// <summary>SUM: the list, at the common scale, a digit per tenfold argument count and nine more per table(ALL) argument.</summary>
        Sum,
        /// <summary>RANGE: the list, at the common scale, one digit more for the difference.</summary>
        Difference,
        /// <summary>MEAN (§2023:15.60.4 RV1): the one value that is not wide, the exact sum divided once on the SDIDI (kb/Work PB4075,
        /// PB3860), its work the sum's.</summary>
        Mean,
        /// <summary>MEDIAN, MIDRANGE: the list, one place further than the common scale, two digits more for the exact halving.</summary>
        Halved,
    }

    /// <summary>⛔ THE ROWS (kb/Work PB6267). The SDIDI column's reasons are stated on the bodies' renderer
    /// (<c>IntrinsicRenderer.RenderDec</c>) and on each runtime body; a row says only which body serves which carrier.</summary>
    /// <remarks>
    /// <para>SQRT and FACTORIAL have a STANDARD-mode SDIDI body only (§2023:15.84.4 RV2, kb/Work PB116; §2023:15.36.4 RV1c, kb/Work
    /// PB125): RenderDec is also consulted under native arithmetic when a float-typed argument is present, and a native body would
    /// flip native float SQRT onto the SDIDI lane, a behavior change §2023:15.4.1's approximation licence does not ask for.</para>
    /// <para>ANNUITY's argument-2 rides the SDIDI (<see cref="SdidiIntake.ArithmeticDecPair"/>, <see cref="SdidiIntake.ModeExactThenDec"/>;
    /// kb/Work PB637): §2023:15.9.3 AR3's "positive integer" is a sign rule, so the argument is total and never lands on a native integer
    /// carrier. <c>IntrinsicCarrierAgreementDriftTests.IntegerArgumentsThatRideTheSdidi_TakeNoNativeIntake</c> pins it.</para>
    /// </remarks>
    internal static readonly FrozenDictionary<string, Row> Rows = new Dictionary<string, Row>(StringComparer.Ordinal)
    {
        // The NUMVAL family and COMBINED-DATETIME: the SDIDI body in every mode, no other exact column.
        ["NUMVAL"] = new() { Sdidi = new(RuntimeApi.IntrinsicBody.NumvalDec, SdidiIntake.Numval, SdidiResult.Sdidi) },
        ["NUMVAL-C"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.NumvalCDec, SdidiIntake.NumvalC, SdidiResult.Sdidi, RuntimeApi.IntrinsicBody.NumvalCLocaleDec),
        },
        ["NUMVAL-F"] = new() { Sdidi = new(RuntimeApi.IntrinsicBody.NumvalFDec, SdidiIntake.NumvalF, SdidiResult.Sdidi) },
        ["COMBINED-DATETIME"] = new() { Sdidi = new(RuntimeApi.DateBody.CombinedDatetimeDec, SdidiIntake.CombinedDatetime, SdidiResult.Sdidi) },

        // The unary exact family: one SDIDI body in every mode, a body over the run-time-scaled exact value, a wide body.
        ["ABS"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.AbsDec, SdidiIntake.Dec, SdidiResult.Sdidi),
            Exact = new(RuntimeApi.IntrinsicBody.AbsExact, ExactShape.OwnPrecision),
            Wide = new(RuntimeApi.IntrinsicBody.AbsWide, WideShape.OwnScale),
        },
        ["SIGN"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.SignDec, SdidiIntake.Dec, SdidiResult.Scalar),
            Exact = new(RuntimeApi.IntrinsicBody.SignExact, ExactShape.Scalar),
            Wide = new(RuntimeApi.IntrinsicBody.SignWide, WideShape.Sign),
        },
        ["INTEGER"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.FloorDec, SdidiIntake.Dec, SdidiResult.Sdidi),
            Exact = new(RuntimeApi.IntrinsicBody.FloorExact, ExactShape.Integral),
            Wide = new(RuntimeApi.IntrinsicBody.FloorWide, WideShape.Floor),
        },
        ["INTEGER-PART"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.TruncDec, SdidiIntake.ArithmeticDec, SdidiResult.Sdidi),   // the arithmetic: INTEGER-PART's equivalent expression under ARITHMETIC IS STANDARD (kb/Work PB6069)
            Exact = new(RuntimeApi.IntrinsicBody.TruncateExact, ExactShape.Integral),
            Wide = new(RuntimeApi.IntrinsicBody.TruncateWide, WideShape.Truncate),
        },
        ["FRACTION-PART"] = new()
        {
            Sdidi = new(RuntimeApi.IntrinsicBody.FractionPartDec, SdidiIntake.ArithmeticDec, SdidiResult.Sdidi),
            Exact = new(RuntimeApi.IntrinsicBody.FractionPartExact, ExactShape.ModeFraction),
            Wide = new(RuntimeApi.IntrinsicBody.FractionPartWide, WideShape.Fraction),
        },

        // The standard-mode-only SDIDI bodies.
        ["SQRT"] = new() { StandardSdidi = new(RuntimeApi.IntrinsicBody.SqrtDec, SdidiIntake.ArithmeticDec, SdidiResult.Sdidi) },
        ["FACTORIAL"] = new() { StandardSdidi = new(RuntimeApi.IntrinsicBody.FactorialDec, SdidiIntake.ArithmeticInt, SdidiResult.Sdidi) },

        // MOD and REM: the exact values under native arithmetic, the SDIDI operands under a standard mode.
        ["MOD"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.ModWhole, SdidiIntake.ExactPair, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.ModDec, SdidiIntake.ArithmeticDecPair, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.ModWide, WideShape.Pair),
        },
        ["REM"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.RemWhole, SdidiIntake.ExactPair, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.RemDec, SdidiIntake.ArithmeticDecPair, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.RemWide, WideShape.Pair),
        },

        // The selections: the content of an argument (§2023:15.59.4 RV1, §2023:15.63.4 RV1) or its ordinal (§2023:15.71.4 RV1,
        // §2023:15.72.4 RV1).
        ["MAX"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.MaxExact, SdidiIntake.ExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.MaxDec, SdidiIntake.DecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.MaxWide, WideShape.Selection),
        },
        ["MIN"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.MinExact, SdidiIntake.ExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.MinDec, SdidiIntake.DecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.MinWide, WideShape.Selection),
        },
        ["ORD-MAX"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.OrdMaxExact, SdidiIntake.ExactList, SdidiResult.Scalar),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.OrdMaxDec, SdidiIntake.DecList, SdidiResult.Scalar),
            Wide = new(RuntimeApi.IntrinsicBody.OrdMaxWide, WideShape.Ordinal),
        },
        ["ORD-MIN"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.OrdMinExact, SdidiIntake.ExactList, SdidiResult.Scalar),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.OrdMinDec, SdidiIntake.DecList, SdidiResult.Scalar),
            Wide = new(RuntimeApi.IntrinsicBody.OrdMinWide, WideShape.Ordinal),
        },

        // The statistics with an equivalent arithmetic expression over the list.
        ["SUM"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.SumExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.SumDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.SumWide, WideShape.Sum),
            WholeAligned = RuntimeApi.IntrinsicBody.SumWhole,
        },
        ["RANGE"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.RangeExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.RangeDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.RangeWide, WideShape.Difference),
            WholeAligned = RuntimeApi.IntrinsicBody.RangeWhole,
        },
        ["MEAN"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.MeanExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.MeanDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.MeanWide, WideShape.Mean),
        },
        ["MEDIAN"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.MedianExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.MedianDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.MedianWide, WideShape.Halved),
            WholeAligned = RuntimeApi.IntrinsicBody.MedianWhole,
        },
        ["MIDRANGE"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.MidrangeExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.MidrangeDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
            Wide = new(RuntimeApi.IntrinsicBody.MidrangeWide, WideShape.Halved),
            WholeAligned = RuntimeApi.IntrinsicBody.MidrangeWhole,
        },
        ["VARIANCE"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.VarianceExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.VarianceDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
        },
        ["STANDARD-DEVIATION"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.StdDevExact, SdidiIntake.ModeExactList, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.StdDevDec, SdidiIntake.ArithmeticDecList, SdidiResult.Sdidi),
        },
        ["PRESENT-VALUE"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.PresentValueExact, SdidiIntake.ModeExactLeadTail, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.PresentValueDec, SdidiIntake.ArithmeticDecLeadTail, SdidiResult.Sdidi),
        },
        ["ANNUITY"] = new()
        {
            NativeSdidi = new(RuntimeApi.IntrinsicBody.AnnuityExact, SdidiIntake.ModeExactThenDec, SdidiResult.Whole),
            StandardSdidi = new(RuntimeApi.IntrinsicBody.AnnuityDec, SdidiIntake.ArithmeticDecPair, SdidiResult.Sdidi),
        },
    }.ToFrozenDictionary(StringComparer.Ordinal);

    /// <summary>The row of <paramref name="function"/> (its catalog name), or null for a function with no exact-carrier body.</summary>
    internal static Row? Of(string function) => Rows.GetValueOrDefault(function);
}
