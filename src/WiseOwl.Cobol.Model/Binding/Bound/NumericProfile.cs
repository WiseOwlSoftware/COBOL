// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ WHAT A NUMERIC FUNCTION'S VALUE IS OF ITS ARGUMENTS. What its work adds to them, whether it aligns them to one scale, whether it
/// returns one of them and how a standard mode forms it are functions of the shape (<see cref="ValueShapes"/>), each a switch over every
/// member, so a shape added here fails the build where it has no arm.</summary>
internal enum ValueShape
{
    /// <summary>ABS: argument-1 without its sign, at its own scale.</summary>
    Magnitude,
    /// <summary>SIGN: +1, 0 or -1 (§2023:15.81.1).</summary>
    Sign,
    /// <summary>INTEGER: the greatest integer not above argument-1 (§2023:15.44.4 RV1).</summary>
    Floor,
    /// <summary>INTEGER-PART: the digits of argument-1 left of the point (§2023:15.49.4 RV1).</summary>
    Truncation,
    /// <summary>FRACTION-PART: the digits of argument-1 right of the point (§2023:15.42.4 RV1).</summary>
    Fraction,
    /// <summary>MOD: argument-1 less a multiple of argument-2 taken by FUNCTION INTEGER (§2023:15.64.4).</summary>
    Modulus,
    /// <summary>REM: argument-1 less a multiple of argument-2 taken by FUNCTION INTEGER-PART (§2023:15.77.4).</summary>
    Remainder,
    /// <summary>MAX, MIN: "the content of the argument-1" selected (§2023:15.59.4 RV1, §2023:15.63.4 RV1).</summary>
    Selection,
    /// <summary>ORD-MAX, ORD-MIN: the position of the argument selected (§2023:15.71.4 RV1, §2023:15.72.4 RV1).</summary>
    Ordinal,
    /// <summary>MEDIAN: the middle argument of an odd count (§2023:15.61.4 RV1), the mean of the two middle ones of an even count
    /// (§2023:15.61.4 RV2).</summary>
    Middle,
    /// <summary>MIDRANGE: the mean of the greatest and the least argument (§2023:15.62.4).</summary>
    Midrange,
    /// <summary>SUM: the arguments added (§2023:15.88.4).</summary>
    Sum,
    /// <summary>RANGE: the greatest argument less the least (§2023:15.76.4).</summary>
    Difference,
    /// <summary>MEAN: the arguments added and divided by their count, <c>((argument-11 + … + argument-1n) / n)</c> (§2023:15.60.4 RV1). Its value
    /// is the SDIDI quotient of that expression in every arithmetic mode and for every receiver.</summary>
    /// <remarks>A quotient is the one operation whose digits are not finite. Under a standard mode §2023:15.4.1 r1 makes the value the
    /// expression's SDIDI value; under native arithmetic §2023:15.4.1 makes it "an implementor-defined approximation of the value of that
    /// expression", and the implementor's approximation is that same value, so no receiver can change it: a quotient cut at a scale taken from
    /// the receiver is rounded a second time by the receiver's own ROUNDED phrase (<c>MEAN(1E-8 and nineteen zeros)</c> is 5E-10, and
    /// AWAY-FROM-ZERO into <c>PIC S9V99</c> owes 0.01). MEDIAN and MIDRANGE halve, which is exact one place further than the common scale, so
    /// they have no such digit. A binary64 argument keeps the binary64 body, whose one value is the double.</remarks>
    Mean,
    /// <summary>NUMVAL, NUMVAL-C, NUMVAL-F: the number argument-1's characters spell, exactly, in every arithmetic mode and channel, so no
    /// working scale and no receiver touches it.</summary>
    /// <remarks>NUMVAL §2023:15.67.4 RV1 and NUMVAL-C §2023:15.68.4 RV1 are specifications "otherwise" in §2023:15.4.1's closing conditional
    /// ("implementor-defined unless otherwise specified in the function definition"): "The returned value is the numeric value represented by
    /// argument-1", with no arithmetic-mode qualification, so the latitude is withdrawn. §2023:15.69.4 RV2 makes NUMVAL-F's native and
    /// standard-binary value "an approximation of the numeric value represented by argument-1" and r3 gives standard-decimal arithmetic the
    /// value itself; the implementor's approximation is that value. E (§2023:15.27.3), PI (§2023:15.73.3) and SQRT (§2023:15.84.4) approximate
    /// values with no finite decimal spelling, which is why they are of the binary64 family.</remarks>
    Parse,
    /// <summary>The value follows from no such relation: a constant, a transcendental, a date, a count, a statistic whose expression divides.
    /// Where the function has an SDIDI body under a standard mode, a rule of its own fixes the standard-mode value whatever carries the
    /// arguments.</summary>
    /// <remarks>
    /// <list type="bullet">
    ///   <item>SQRT — §2023:15.84.4 RV2 fixes the 34-digit correctly-rounded root.</item>
    ///   <item>FACTORIAL — §2023:15.36.4 RV1c on the SDIDI, each multiplication rounded as the mode rounds it, where a native call's value is
    ///         exact; INTEGER-OF-BOOLEAN the same.</item>
    ///   <item>ANNUITY, PRESENT-VALUE, VARIANCE, STANDARD-DEVIATION — their equivalent arithmetic expressions DIVIDE, so even an
    ///         all-fixed-point argument list must evaluate in SDIDI form.</item>
    ///   <item>COMBINED-DATETIME — §2023:15.17.4 RV1's <c>argument-1 + (argument-2 / 100000)</c> puts up to 36 fraction digits beside a 7-digit
    ///         date (argument-2 has no fraction-digit limit, §2023:15.5.5), more than the intermediate holds, so its addition rounds a
    ///         fixed-point argument too.</item>
    /// </list>
    /// </remarks>
    Other,
}

/// <summary>Which family a function's native value is of.</summary>
internal enum NativeFamily
{
    /// <summary>The value is exact for exact arguments, and a binary64 only over a binary64 argument.</summary>
    Exact,
    /// <summary>The floating-math family of §2023:15.4.1: the value is computed in binary64 whatever the arguments are.</summary>
    Binary64,
}

/// <summary>The carrier an SDIDI body returns its value on.</summary>
internal enum SdidiResult
{
    /// <summary>The SDIDI itself.</summary>
    Sdidi,
    /// <summary>A run-time-scaled exact value, which its consumer settles or lowers to its SDIDI image: the content a selection returns, whole
    /// (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1); a value that is a binary64's content when a nested selection handed one over (SUM,
    /// VARIANCE: <c>StatisticalFunctions.TryBinary64Args</c>); a remainder below the divisor's magnitude, which may pass 34 digits. A function
    /// above one receives it as the SDIDI: ANNUITY (MEDIAN (T (ALL)) 3) computes on the SDIDI for every receiver (§2023:15.4.1: "the returned
    /// value is the same for all instances of a given function").</summary>
    Whole,
    /// <summary>An exact scale-0 integer, which a function above it reads as an exact operand: SIGN's +1, 0 or -1 (§2023:15.81.1) and "the
    /// ordinal number that corresponds to the position of the argument-1" (§2023:15.71.4 RV1, §2023:15.72.4 RV1).</summary>
    Scalar,
}

/// <summary>What bounds a function's exact value.</summary>
internal enum ValueBound
{
    /// <summary>The values of its arguments, which the carrier law reads.</summary>
    ByArguments,
    /// <summary>FACTORIAL: n! outgrows every numeric item from 34 on (§2023:15.36.4 RV1), so argument-1's own value or digit count bounds it.</summary>
    ByFactorial,
    /// <summary>INTEGER-OF-BOOLEAN: as many bits as argument-1 has boolean positions (§2023:15.45.4 RV1).</summary>
    ByBooleanPositions,
}

/// <summary>⛔ WHAT BECOMES OF A STANDARD INTERMEDIATE DATA ITEM THAT IS AN ARGUMENT UNDER ARITHMETIC IS STANDARD. It is "rounded to 31 digits" when
/// it "is the argument of a function and there is no equivalent arithmetic expression defined for the rules of the function, unless otherwise
/// specified in the rules for a function or unless situation 1, above, applies" (§2002:8.8.1.3.1.3 situation 2; §2014:8.8.1.3.1.3.1 the
/// same). <c>StandardArgumentRoundingDriftTests</c> derives the functions with an equivalent expression from both editions' text.</summary>
internal enum StandardArgument
{
    /// <summary>Rounded to 31 digits.</summary>
    Rounded,
    /// <summary>Kept at 32 digits. The function's 2002 or 2014 returned-value rules give an equivalent arithmetic expression, whose operand the
    /// argument is; or its rules say "When standard arithmetic is specified, argument-1 is not rounded" (SQRT, §2002:15.68.3 RV1, 2014 the
    /// same); or it COMPARES its arguments, situation 1's exception: "except when the comparison is among the arguments of an intrinsic
    /// function, in which case it shall not be rounded and all 32 digits shall be used" (MAX, MIN, ORD-MAX, ORD-MIN).</summary>
    KeepsAllDigits,
    /// <summary>INTEGER, the one edition edge: 2002 says its argument "is not rounded" (§2002:15.34.3 RV1) and 2014 does not
    /// (<c>DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic</c>).</summary>
    ByEdition,
}

/// <summary>⛔ WHAT THE IMPLEMENTOR DETERMINES FOR A NUMERIC FUNCTION, one row per function: the shape of its value and the carriers it has a body
/// on. <see cref="FunctionCarrierLaw"/> decides from the row which of the columns a call takes, and the lowering has a body for each of them (the
/// recipe table of <c>IntrinsicRenderer</c>, which is refused when its bodies are not the declared columns).</summary>
/// <param name="Shape">What the value is of the arguments.</param>
/// <param name="Columns">The carriers the function has a body on.</param>
/// <param name="Family">The family of the native value.</param>
/// <param name="NativeSdidiResult">The carrier the native SDIDI body returns its value on (<see cref="SdidiResultFor"/>).</param>
/// <param name="Bound">What bounds the exact value.</param>
/// <param name="StandardArgument">What becomes of a standard intermediate argument under ARITHMETIC IS STANDARD.</param>
internal sealed record NumericProfile(ValueShape Shape, CarrierColumns Columns, NativeFamily Family = NativeFamily.Exact,
    SdidiResult NativeSdidiResult = SdidiResult.Sdidi, ValueBound Bound = ValueBound.ByArguments,
    StandardArgument StandardArgument = StandardArgument.Rounded)
{
    /// <summary>The value is a scale-0 integer whatever carrier the arguments came on (SIGN's sign, an ordinal).</summary>
    public bool ReturnsScalar => NativeSdidiResult == SdidiResult.Scalar;

    /// <summary>The carrier the SDIDI body returns its value on under a standard mode, where the value is the SDIDI evaluation's, or under
    /// native arithmetic.</summary>
    public SdidiResult SdidiResultFor(bool standard) => standard && !ReturnsScalar ? SdidiResult.Sdidi : NativeSdidiResult;
}

/// <summary>The profile of every function (<see cref="Of"/>).</summary>
internal static class NumericProfiles
{
    private const CarrierColumns Scaled = CarrierColumns.Scaled, Wide = CarrierColumns.Wide, WholeAligned = CarrierColumns.WholeAligned,
        ExactUnary = CarrierColumns.ExactUnary, StandardSdidi = CarrierColumns.StandardSdidi,
        StandardExpression = CarrierColumns.StandardExpression, Binary64 = CarrierColumns.Binary64;

    /// <summary>A body on the SDIDI in every arithmetic mode.</summary>
    private const CarrierColumns Sdidi = CarrierColumns.NativeSdidi | CarrierColumns.StandardSdidi;

    private static readonly FunctionTable<NumericProfile?> Table = new(Row);

    /// <summary>The profile of <paramref name="function"/>, or null for one that returns characters or bits. MAX and MIN have one, for a
    /// call of numbers.</summary>
    internal static NumericProfile? Of(IntrinsicFunction function) => Table[function];

    /// <summary>The profile of a function that is evaluated as a number.</summary>
    internal static NumericProfile Required(IntrinsicFunction function) => Of(function)
        ?? throw new UnreachableException($"FUNCTION {IntrinsicFunctionNames.NameOf(function)} returns no number and has no numeric profile");

#pragma warning disable CS8524 // every member is named, and the table calls the row function for the members alone
    private static NumericProfile? Row(IntrinsicFunction function) => function switch
    {
        // One argument, and one value of it.
        IntrinsicFunction.Abs => new(ValueShape.Magnitude, Scaled | Wide | ExactUnary | Sdidi | Binary64, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Sign => new(ValueShape.Sign, Scaled | Wide | ExactUnary | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Scalar, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Integer => new(ValueShape.Floor, Scaled | Wide | ExactUnary | Sdidi | Binary64, StandardArgument: StandardArgument.ByEdition),
        IntrinsicFunction.IntegerPart => new(ValueShape.Truncation, Scaled | Wide | ExactUnary | Sdidi | Binary64, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.FractionPart => new(ValueShape.Fraction, Scaled | Wide | ExactUnary | Sdidi | Binary64, StandardArgument: StandardArgument.KeepsAllDigits),

        // Two arguments. MOD's stand at integer positions, so no binary64 reaches a body of it.
        IntrinsicFunction.Mod => new(ValueShape.Modulus, Scaled | Wide | WholeAligned | Sdidi,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Rem => new(ValueShape.Remainder, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),

        // A list. MEAN has no Int128 body: its value is the SDIDI quotient.
        IntrinsicFunction.Max or IntrinsicFunction.Min => new(ValueShape.Selection, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin => new(ValueShape.Ordinal, Scaled | Wide | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Scalar, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Median => new(ValueShape.Middle, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Midrange => new(ValueShape.Midrange, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Sum => new(ValueShape.Sum, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Range => new(ValueShape.Difference, Scaled | Wide | WholeAligned | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Mean => new(ValueShape.Mean, Wide | Sdidi | Binary64,
            NativeSdidiResult: SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),

        IntrinsicFunction.Numval or IntrinsicFunction.NumvalC or IntrinsicFunction.NumvalF => new(ValueShape.Parse, Sdidi),

        IntrinsicFunction.CombinedDatetime => new(ValueShape.Other, Scaled | Sdidi | Binary64, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Factorial => new(ValueShape.Other, Scaled | Sdidi, NativeSdidiResult: SdidiResult.Whole,
            Bound: ValueBound.ByFactorial, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.IntegerOfBoolean => new(ValueShape.Other, Scaled | Sdidi, NativeSdidiResult: SdidiResult.Whole,
            Bound: ValueBound.ByBooleanPositions),

        // The floating-math family of §2023:15.4.1. SQRT has an SDIDI body under a standard mode alone (§2023:15.84.4 RV2): its native value is
        // binary64's approximation. E (§2023:15.27.3 RV3), PI (§2023:15.73.3 RV3), EXP (§2023:15.34.4 RV1) and EXP10 (§2023:15.35.4 RV1) are a
        // constant or a power under a standard mode.
        IntrinsicFunction.Annuity or IntrinsicFunction.PresentValue or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Variance =>
            new(ValueShape.Other, Sdidi | Binary64, NativeFamily.Binary64, SdidiResult.Whole, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Sqrt => new(ValueShape.Other, StandardSdidi | Binary64, NativeFamily.Binary64, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.E or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Pi =>
            new(ValueShape.Other, StandardExpression | Binary64, NativeFamily.Binary64, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.Acos or IntrinsicFunction.Asin or IntrinsicFunction.Atan or IntrinsicFunction.Cos or IntrinsicFunction.Log
            or IntrinsicFunction.Log10 or IntrinsicFunction.Random or IntrinsicFunction.Sin or IntrinsicFunction.Tan =>
            new(ValueShape.Other, Binary64, NativeFamily.Binary64),

        // A value the Int128 carrier holds whatever the arguments are.
        IntrinsicFunction.DateToYyyymmdd or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.SecondsFromFormattedTime
            or IntrinsicFunction.YearToYyyy => new(ValueShape.Other, Scaled, StandardArgument: StandardArgument.KeepsAllDigits),
        IntrinsicFunction.ByteLength or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DayOfInteger or IntrinsicFunction.FindString
            or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerOfFormattedDate or IntrinsicFunction.Length or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Ord
            or IntrinsicFunction.SecondsPastMidnight or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.TestDateYyyymmdd
            or IntrinsicFunction.TestDayYyyyddd or IntrinsicFunction.TestFormattedDatetime or IntrinsicFunction.TestNumval
            or IntrinsicFunction.TestNumvalC or IntrinsicFunction.TestNumvalF => new(ValueShape.Other, Scaled),

        IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.Char or IntrinsicFunction.CharNational
            or IntrinsicFunction.Concat or IntrinsicFunction.Convert or IntrinsicFunction.CurrentDate or IntrinsicFunction.DisplayOf
            or IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.FormattedCurrentDate or IntrinsicFunction.FormattedDate or IntrinsicFunction.FormattedDatetime
            or IntrinsicFunction.FormattedTime or IntrinsicFunction.LocaleCompare or IntrinsicFunction.LocaleDate or IntrinsicFunction.LocaleTime
            or IntrinsicFunction.LocaleTimeFromSeconds or IntrinsicFunction.LowerCase or IntrinsicFunction.ModuleName or IntrinsicFunction.NationalOf
            or IntrinsicFunction.Reverse or IntrinsicFunction.StandardCompare or IntrinsicFunction.Substitute or IntrinsicFunction.Trim
            or IntrinsicFunction.UpperCase or IntrinsicFunction.WhenCompiled => null,
    };
#pragma warning restore CS8524
}

/// <summary>⛔ THE FACTS THAT FOLLOW FROM A FUNCTION'S SHAPE, each a switch over every <see cref="ValueShape"/>.</summary>
internal static class ValueShapes
{
#pragma warning disable CS8524 // every member is named
    /// <summary>Is the function a pure selection? MAX and MIN return "the content of the argument-1 having the greatest [least] value"
    /// (§2023:15.59.4 RV1 / §2023:15.63.4 RV1), ORD-MAX and ORD-MIN its ordinal number (§2023:15.71.4 RV1 / §2023:15.72.4 RV1), and MEDIAN over an
    /// odd count the middle argument (§2023:15.61.1 "returns the content of the argument whose value is the middle value"; the mean an even count
    /// gives is no selection, <see cref="IntrinsicCarrierRules.ReturnsMeanOfMiddlePair"/>). Every comparison is made "according to the rules for
    /// simple conditions" (§2023:15.59.4 RV1 / §2023:15.63.4 RV1 / §2023:15.71.4 RV2 / §2023:15.72.4 RV2 / §2023:15.61.4 RV3). A MIXED list is taken
    /// to the exact values under native arithmetic, so the compared and the selected argument keep their own carriers.</summary>
    internal static bool Selects(this ValueShape shape) => shape switch
    {
        ValueShape.Selection or ValueShape.Ordinal or ValueShape.Middle => true,
        ValueShape.Magnitude or ValueShape.Sign or ValueShape.Floor or ValueShape.Truncation or ValueShape.Fraction or ValueShape.Modulus
            or ValueShape.Remainder or ValueShape.Midrange or ValueShape.Sum or ValueShape.Difference or ValueShape.Mean or ValueShape.Parse
            or ValueShape.Other => false,
    };

    /// <summary>Is the value the SDIDI body's under STANDARD-DECIMAL whatever carries the arguments? It is where the function cross-aligns its
    /// arguments, divides them (MEAN) or parses characters, and where a rule of its own fixes the value (<see cref="ValueShape.Other"/>). A
    /// unary function's or a selection's Int128 body is digit-identical to the SDIDI evaluation while every argument enters the SDIDI
    /// exactly.</summary>
    /// <remarks>
    /// <para>Under a standard mode §2023:15.4.1 r1 makes a function that cross-aligns equal its equivalent arithmetic expression (§2023:15.61.4
    /// MEDIAN, §2023:15.62.4 MIDRANGE, §2023:15.64.4 MOD, §2023:15.76.4 RANGE, §2023:15.77.4 REM, §2023:15.88.4 SUM), and each argument converts to
    /// the SDIDI INDIVIDUALLY (§2023:8.8.1.5.2 GR1), so no common scale is ever formed. The native Int128 body aligns first, and alignment
    /// MULTIPLIES: a 31-digit integer beside a scale-18 item needs 49 digits, where the SDIDI holds the answer exactly.</para>
    /// <para>MAX, MIN, ORD-MAX and ORD-MIN do not: they compare each argument at its own scale, because §2023:15.59.4, §2023:15.63.4,
    /// §2023:15.71.4 and §2023:15.72.4 return the CONTENT or the ORDINAL of an argument.</para>
    /// </remarks>
    internal static bool StandardValueIsTheSdidiBodys(this ValueShape shape) => shape switch
    {
        ValueShape.Modulus or ValueShape.Remainder or ValueShape.Sum or ValueShape.Difference or ValueShape.Middle or ValueShape.Midrange
            or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => true,
        ValueShape.Magnitude or ValueShape.Sign or ValueShape.Floor or ValueShape.Truncation or ValueShape.Fraction or ValueShape.Selection
            or ValueShape.Ordinal => false,
    };

    /// <summary>Under a standard mode, is the argument converted into the SDIDI, and so rounded where it is not exact there (§2023:8.8.1.5.2 GR1:
    /// "if the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules in 11.9.11")?</summary>
    /// <remarks>
    /// <para>ABS (§2023:15.7.4 RV1), SIGN (§2023:15.81.4 RV1), INTEGER-PART (§2023:15.49.4 RV1) and FRACTION-PART (§2023:15.42.4 RV1) have an
    /// EQUIVALENT ARITHMETIC EXPRESSION over the argument, whose operand it is (§2023:15.4.1 RV1); a selection's argument is converted because
    /// its comparisons are (§2023:8.8.4.2.4). A 16-byte binary container holds 39 digits, and <c>FUNCTION ABS(S)</c> of S = -2^127 is the
    /// rounded 170141183460469231731687303715884100000, a value its receiver holds.</para>
    /// <para>INTEGER is not one: §2023:15.44.4 RV1 gives it no equivalent arithmetic expression, "the greatest integer less than or equal to the
    /// value of argument-1", so the value of a data item argument is the item's own and only the integer it returns is held in the intermediate
    /// (§2023:15.4.1). The functions whose standard value is always the SDIDI body's are not asked.</para>
    /// </remarks>
    internal static bool ConvertsTheArgument(this ValueShape shape) => shape switch
    {
        ValueShape.Magnitude or ValueShape.Sign or ValueShape.Truncation or ValueShape.Fraction or ValueShape.Selection or ValueShape.Ordinal
            or ValueShape.Middle => true,
        ValueShape.Floor or ValueShape.Modulus or ValueShape.Remainder or ValueShape.Midrange or ValueShape.Sum or ValueShape.Difference
            or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => false,
    };
#pragma warning restore CS8524
}
