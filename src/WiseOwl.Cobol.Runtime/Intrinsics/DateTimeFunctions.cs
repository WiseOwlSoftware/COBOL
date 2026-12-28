// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The date and time functions (ISO §2023:15): CURRENT-DATE, SECONDS-PAST-MIDNIGHT, the conversions of the integer date form, the windowing of a
/// two-digit year, the TEST- validators of a date, the formatted- family and COMBINED-DATETIME.
/// </summary>
/// <remarks>The integer date form (§2023:15.5.2) is <see cref="IntegerDateForm"/>'s and the standard numeric time form (§2023:15.5.5)
/// <see cref="NumericTimeForm"/>'s; a §2023:15.3 format is <see cref="DateTimeFormat"/>'s, written by <see cref="DateTimeFormatter"/> and read by
/// <see cref="DateTimeParser"/>. An argument that breaks a rule gives the EC-ARGUMENT-FUNCTION result 0, or the zero-length value (§2023:15.3).</remarks>
[GeneratedCodeCallable]
public static class DateTimeFunctions
{
    /// <summary>The §2023:15.21.3 / §2023:15.99.3 21-character timestamp layout: positions 1-16 <c>yyyyMMddHHmmss</c> +
    /// hundredths; 17 the offset sign ('+' when local time is at or ahead of UTC, '−' behind, '0' reserved for
    /// systems without an offset facility, which .NET always has); 18-19 offset hours; 20-21 offset minutes.
    /// The one formatter: CURRENT-DATE renders the runtime clock through it and the compiler bakes
    /// WHEN-COMPILED's compile-time constant through it (singular-pattern rule).</summary>
    /// <param name="t">The date and time, with its difference from UTC.</param>
    public static string Format21(DateTimeOffset t) =>
        t.ToString("yyyyMMddHHmmssff", CultureInfo.InvariantCulture)
        + (t.Offset >= TimeSpan.Zero ? "+" : "-")
        + Math.Abs(t.Offset.Hours).ToString("00", CultureInfo.InvariantCulture)
        + Math.Abs(t.Offset.Minutes).ToString("00", CultureInfo.InvariantCulture);

    /// <summary>CURRENT-DATE (§2023:15.21.3): the 21-character calendar date / time of day / local-offset value at the
    /// moment of evaluation, read through the run unit's injectable clock, the same seam every other
    /// now-function reads, so two now-functions in one run unit cannot disagree (§2023:15.21.1: the value is
    /// "provided by the system on which the function is evaluated", and the system clock is one).
    /// IF107A validates plausibility ranges and that successive references never decrease.</summary>
    [GeneratedCodeCallable]
    public static string CurrentDate() => Format21(RunUnit.Current.Clock.Now());

    // ── The four 1989 integer-date conversions (§2023:15.22 / §2023:15.24 / §2023:15.46 / §2023:15.47) ─────────────
    // one proleptic Gregorian day count, and the year's upper bound is the edition's. From 2002 the
    // integer date form ends at 9999-12-31 (§2023:15.5.2: a value "shall be less than or equal to the value of FUNCTION
    // INTEGER-OF-DATE (99991231), which is 3,067,671"; §2023:15.46.3 AR1a "greater than 1600 and less than 10000"; the
    // 2002 text words both the same). The 1989 intrinsic function module bounds the year below only: §1989:A.2.16.3 AR1
    // a. "It must be an integer greater than 1600", §1989:A.2.12.3 AR1 "a positive integer that represents a number of
    // days succeeding December 31, 1600", and the returned value is the number of days the date succeeds December 31,
    // 1600 (§1989:A.2.16.4) whatever the year. So at --std 85 (DialectBehavior.IntegerDateFormBounded inactive, read by
    // the binder into BoundIntrinsicCall.IntegerDateFormUnbounded and rendered as `unbounded: true`) 10000-01-01 is day
    // 3,067,672. System.DateTime ends at year 9999, so these four bodies are the calendar's own arithmetic: 400 Gregorian
    // years are 146,097 days, and 1601-01-01 starts such a cycle. The one remaining limit is the carrier's: a returned
    // value the 64-bit result cannot hold is an incorrect value (§2023:15.3), the default 0.

    /// <summary>DATE-OF-INTEGER (§2023:15.22.4; §1989:A.2.12): integer date form → standard date form YYYYMMDD. An argument
    /// outside the edition's integer date form, or a date whose YYYYMMDD the result cannot hold → 0 (EC default,
    /// §2023:15.3). <paramref name="unbounded"/> is the 1989 module's form (see the family comment above).</summary>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="unbounded">Whether the COBOL-85 form applies, which has no last year; from COBOL-2002 the last year is
    /// 9999.</param>
    [GeneratedCodeCallable]
    public static long DateOfInteger(long integerDate, bool unbounded = false)
    {
        if (!IntegerDateForm.InIntegerDateForm(integerDate, unbounded))           // EC-ARGUMENT-FUNCTION raise point / §2023:15.3 default 0
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(unbounded
                ? $"DATE-OF-INTEGER argument {integerDate} is not a positive integer (§1989:A.2.12.3 AR1)"
                : $"DATE-OF-INTEGER argument {integerDate} outside 1..3,067,671 (§2023:15.5.2)");
        var (year, dayOfYear) = IntegerDateForm.YearAndDayOf(integerDate);
        if (year > (long.MaxValue - 1231) / 10000)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"DATE-OF-INTEGER argument {integerDate} is in year {year}, whose YYYYMMDD the returned value cannot hold ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p3", "§2023:15.3")})");
        int month = 1;
        while (month < 12 && dayOfYear > IntegerDateForm.DaysBefore(year, month + 1)) month++;   // the last month whose start is not past the day
        return year * 10000 + month * 100L + (dayOfYear - IntegerDateForm.DaysBefore(year, month));
    }

    /// <summary>DAY-OF-INTEGER (§2023:15.24.4; §1989:A.2.13): integer date form → Julian date form YYYYDDD (§2023:15.5.4).</summary>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="unbounded">Whether the COBOL-85 form applies, which has no last year; from COBOL-2002 the last year is
    /// 9999.</param>
    [GeneratedCodeCallable]
    public static long DayOfInteger(long integerDate, bool unbounded = false)
    {
        if (!IntegerDateForm.InIntegerDateForm(integerDate, unbounded))           // EC-ARGUMENT-FUNCTION raise point / §2023:15.3 default 0
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(unbounded
                ? $"DAY-OF-INTEGER argument {integerDate} is not a positive integer (§1989:A.2.13.3 AR1)"
                : $"DAY-OF-INTEGER argument {integerDate} outside 1..3,067,671 (§2023:15.5.2)");
        var (year, dayOfYear) = IntegerDateForm.YearAndDayOf(integerDate);
        if (year > (long.MaxValue - 366) / 1000)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"DAY-OF-INTEGER argument {integerDate} is in year {year}, whose YYYYDDD the returned value cannot hold ({RunUnit.Current.Exceptions.EditionRule("§1989:A.2.2 p3", "§2023:15.3")})");
        return year * 1000 + dayOfYear;
    }

    /// <summary>INTEGER-OF-DATE (§2023:15.46.4; §1989:A.2.16): standard date form YYYYMMDD → integer date form. An invalid
    /// calendar date, a year before 1601, or (from 2002) a year after 9999 → 0 (EC default, §2023:15.3).</summary>
    /// <param name="yyyymmdd">Argument-1: the date as the number YYYYMMDD.</param>
    /// <param name="unbounded">Whether the COBOL-85 form applies, which has no last year; from COBOL-2002 the last year is
    /// 9999.</param>
    [GeneratedCodeCallable]
    public static long IntegerOfDate(long yyyymmdd, bool unbounded = false)
    {
        long year = yyyymmdd / 10000;
        int month = (int)(yyyymmdd / 100 % 100), day = (int)(yyyymmdd % 100);
        if (!IntegerDateForm.InYearRange(year, unbounded) || month is < 1 or > 12 || day < 1 || day > IntegerDateForm.DaysInMonth(year, month))
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(unbounded
                ? $"INTEGER-OF-DATE argument {yyyymmdd} is not a valid standard date (§1989:A.2.16.3 AR1)"
                : $"INTEGER-OF-DATE argument {yyyymmdd} is not a valid standard date (§2023:15.46.3)");
        return IntegerDateForm.DaysBeforeYear(year) + IntegerDateForm.DaysBefore(year, month) + day;
    }

    /// <summary>INTEGER-OF-DAY (§2023:15.47.4; §1989:A.2.17): Julian date form YYYYDDD → integer date form. An invalid ordinal
    /// day (0, or past the year's length), a year before 1601, or (from 2002) a year after 9999 → 0 (EC default, §2023:15.3).</summary>
    /// <param name="yyyyddd">Argument-1: the date as the number YYYYDDD.</param>
    /// <param name="unbounded">Whether the COBOL-85 form applies, which has no last year; from COBOL-2002 the last year is
    /// 9999.</param>
    [GeneratedCodeCallable]
    public static long IntegerOfDay(long yyyyddd, bool unbounded = false)
    {
        long year = yyyyddd / 1000, day = yyyyddd % 1000;
        if (!IntegerDateForm.InYearRange(year, unbounded) || day < 1 || day > (IntegerDateForm.DaysInYear(year)))
            return RunUnit.Current.Exceptions.Arguments.ArgumentError(unbounded
                ? $"INTEGER-OF-DAY argument {yyyyddd} is not a valid Julian date (§1989:A.2.17.3 AR1)"
                : $"INTEGER-OF-DAY argument {yyyyddd} is not a valid Julian date (§2023:15.47.3)");
        return IntegerDateForm.DaysBeforeYear(year) + day;
    }

    // ── The §2023:15.100/§2023:15.23/§2023:15.25 Y2K windowing trio + §2023:15.80 SECONDS-PAST-MIDNIGHT (COBOL-2002) ──────────────

    /// <summary>YEAR-TO-YYYY (ISO §2023:15.100.4): the one windowing core the composite pair delegates to
    /// (§2023:15.23.4 RV1 / §2023:15.25.4 RV1 are defined BY REFERENCE to this function; singular-pattern rule).
    /// <c>maximum-year = argument-2 + argument-3</c> (r1) is the ending year of the ALWAYS-100-year window:
    /// argument-2 is a SIGNED offset from argument-3, not a window size (the §2023:15.100.4 NOTE-2 fixed-window
    /// guidance). The result is the unique year in <c>[maximum-year−99, maximum-year]</c> whose low-order two
    /// digits equal argument-1: r2a when <c>MOD(maximum-year,100) ≥ argument-1</c>, else r2b. Defaults:
    /// argument-2 omitted = 50 (r3 of §2023:15.100.3); argument-3 omitted = the year at execution time
    /// (§2023:15.100.3 AR5, <c>FUNCTION NUMVAL(FUNCTION CURRENT-DATE(1:4))</c>), read from the injectable
    /// <see cref="RunUnit.Clock"/> by the overloads that take no argument-3. Argument rules (§2023:15.100.3): argument-1 nonnegative &lt; 100 (r1, 0 is
    /// legal); argument-3 in 1601..9999 (r4); argument-2+argument-3 in 1700..9999 (r6). Violations →
    /// EC-ARGUMENT-FUNCTION (§2023:15.3, default 0). maximum-year ≥ 1700, so truncating division ≡ the rule's
    /// FUNCTION INTEGER (floor).</summary>
    /// <param name="yy">Argument-1: the last two digits of the year.</param>
    // Whether an argument is omitted is told by the arity, never by a value. A single signature carrying a
    // `baseYear == 0` sentinel would resolve it to the clock year before the r4 range test, so a program that
    // wrote 0 (an r4 violation that must set EC-ARGUMENT-FUNCTION) would be silently windowed against the
    // execution year instead. The renderer emits exactly the arguments present, so the arity is a compile-time
    // fact: the one-argument overload omits argument-2 and argument-3, and the two-argument overload argument-3 (argument-3 defaults per §2023:15.100.3 AR5 to the year of
    // FUNCTION CURRENT-DATE, read from the one injectable clock), and the three-argument overload validates
    // argument-3 exactly as written.
    [GeneratedCodeCallable]
    public static long YearToYyyy(long yy) => YearToYyyy(yy, DefaultWindowOffset);

    /// <summary>YEAR-TO-YYYY with argument-2 written: the window is counted from the current year.</summary>
    /// <param name="yy">Argument-1: the last two digits of the year.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    [GeneratedCodeCallable]
    public static long YearToYyyy(long yy, long off) =>
        YearToYyyyAt(yy, off, RunUnit.Current.Clock.Now().Year);

    /// <summary>YEAR-TO-YYYY with all three arguments written.</summary>
    /// <param name="yy">Argument-1: the last two digits of the year.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    /// <param name="baseYear">Argument-3: the year the window is counted from.</param>
    [GeneratedCodeCallable]
    public static long YearToYyyy(long yy, long off, long baseYear) => YearToYyyyAt(yy, off, baseYear);

    /// <summary>Argument-2 of the three windowing functions when it is omitted: 50 years (§2023:15.100.3 AR3, §2023:15.23.3 AR3, §2023:15.25.3 AR3).</summary>
    private const long DefaultWindowOffset = 50;

    /// <summary>The one windowing core (§2023:15.100.4 RV2). Argument rules (§2023:15.100.3): argument-1 nonnegative
    /// &lt; 100 (r1, 0 is legal); argument-3 in 1601..9999 (r4), validated as given, the omitted default is
    /// supplied by the caller's arity, never inferred from a value; argument-2+argument-3 in 1700..9999 (r6).
    /// Violations → EC-ARGUMENT-FUNCTION (§2023:15.3, documented default 0, never a legal returned value, since
    /// every legal window puts the result above 1600, which is what lets the delegating wrappers detect the
    /// error path). maximum-year ≥ 1700, so truncating division ≡ the rule's FUNCTION INTEGER (floor).</summary>
    private static long YearToYyyyAt(long yy, long off, long b)
    {
        if (yy is < 0 or > 99)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"YEAR-TO-YYYY argument-1 {yy} is not a nonnegative integer less than 100 (§2023:15.100.3 AR1)");
        if (b is <= 1600 or >= 10000)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"YEAR-TO-YYYY argument-3 {b} is not greater than 1600 and less than 10000 (§2023:15.100.3 AR4)");
        long max = off + b;                                   // r1: maximum-year
        if (max is <= 1699 or >= 10000)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"YEAR-TO-YYYY argument-2 + argument-3 = {max} is not greater than 1699 and less than 10000 (§2023:15.100.3 AR6)");
        return max % 100 >= yy
            ? yy + 100 * (max / 100)                          // r2a
            : yy + 100 * (max / 100 - 1);                     // r2b
    }

    /// <summary>DATE-TO-YYYYMMDD (ISO §2023:15.23.4 RV1): <c>YEAR-TO-YYYY(YY, argument-2, argument-3) × 10000 +
    /// mmdd</c> where <c>YY = argument-1 / 10000</c> and <c>mmdd = MOD(argument-1, 10000)</c>, pure delegation
    /// to the one windowing core. §2023:15.23.3 AR1: argument-1 a POSITIVE integer &lt; 1,000,000 (0 illegal here,
    /// unlike YEAR-TO-YYYY's r1); the function does not validate the calendar date (the §2023:15.23.3 NOTE points at
    /// TEST-DATE-YYYYMMDD). The r6 sum window is argument-2+argument-3: §2023:15.23.3 AR6 words it
    /// on "the year at the time of execution", but §2023:15.23.1 defines that year as argument-3 ("Argument-3
    /// specifies the year at the time of execution"; an omitted argument-3 is the real execution year by r5),
    /// so it is §2023:15.25.3 AR6's / §2023:15.100.3 AR6's sum, and the delegated core is the one place it is checked. The
    /// machine clock is not consulted for r6 when argument-3 is written: a written argument-3 far from the
    /// clock year (8299, 1700) is legal and (7000, 3000) is not; pb311_date_day_windowing_r6_bounds pins both
    /// bounds end to end and CobolDateWindowingTests pins them under a fixed clock.</summary>
    /// <param name="date">Argument-1: the date as the number YYMMDD.</param>
    [GeneratedCodeCallable]
    public static long DateToYyyymmdd(long date) => DateToYyyymmdd(date, DefaultWindowOffset);

    /// <summary>DATE-TO-YYYYMMDD with argument-2 written: the window is counted from the current year.</summary>
    /// <param name="date">Argument-1: the date as the number YYMMDD.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    [GeneratedCodeCallable]
    public static long DateToYyyymmdd(long date, long off) =>
        DateToYyyymmddAt(date, off, RunUnit.Current.Clock.Now().Year);

    /// <summary>DATE-TO-YYYYMMDD with all three arguments written.</summary>
    /// <param name="date">Argument-1: the date as the number YYMMDD.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    /// <param name="baseYear">Argument-3: the year the window is counted from.</param>
    [GeneratedCodeCallable]
    public static long DateToYyyymmdd(long date, long off, long baseYear) => DateToYyyymmddAt(date, off, baseYear);

    private static long DateToYyyymmddAt(long date, long off, long baseYear)
    {
        if (date is < 1 or > 999999)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"DATE-TO-YYYYMMDD argument-1 {date} is not a positive integer less than 1000000 (§2023:15.23.3 AR1)");
        long y = YearToYyyyAt(date / 10000, off, baseYear);   // §2023:15.23.4 RV1 delegation
        // an errored delegation returns the documented default whole: the core's 0 is
        // never a legal windowed year, and composing mmdd onto it would manufacture a value out of an evaluation
        // that raised EC-ARGUMENT-FUNCTION.
        return y == 0 ? 0 : y * 10000 + date % 10000;
    }

    /// <summary>DAY-TO-YYYYDDD (ISO §2023:15.25.4 RV1): <c>YEAR-TO-YYYY(YY, argument-2, argument-3) × 1000 + nnn</c>
    /// where <c>YY = argument-1 / 1000</c> and <c>nnn = MOD(argument-1, 1000)</c>. §2023:15.25.3 AR1: argument-1 a
    /// POSITIVE integer &lt; 100,000; ordinal-day validity is not checked (the NOTE points at
    /// TEST-DAY-YYYYDDD).</summary>
    /// <param name="day">Argument-1: the date as the number YYDDD.</param>
    [GeneratedCodeCallable]
    public static long DayToYyyyddd(long day) => DayToYyyyddd(day, DefaultWindowOffset);

    /// <summary>DAY-TO-YYYYDDD with argument-2 written: the window is counted from the current year.</summary>
    /// <param name="day">Argument-1: the date as the number YYDDD.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    [GeneratedCodeCallable]
    public static long DayToYyyyddd(long day, long off) =>
        DayToYyyydddAt(day, off, RunUnit.Current.Clock.Now().Year);

    /// <summary>DAY-TO-YYYYDDD with all three arguments written.</summary>
    /// <param name="day">Argument-1: the date as the number YYDDD.</param>
    /// <param name="off">Argument-2: the years the last year of the window lies after the base year; may be
    /// negative.</param>
    /// <param name="baseYear">Argument-3: the year the window is counted from.</param>
    [GeneratedCodeCallable]
    public static long DayToYyyyddd(long day, long off, long baseYear) => DayToYyyydddAt(day, off, baseYear);

    private static long DayToYyyydddAt(long day, long off, long baseYear)
    {
        if (day is < 1 or > 99999)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"DAY-TO-YYYYDDD argument-1 {day} is not a positive integer less than 100000 (§2023:15.25.3 AR1)");
        long y = YearToYyyyAt(day / 1000, off, baseYear);     // §2023:15.25.4 RV1 delegation
        // The errored delegation returns the documented default whole (see DateToYyyymmddAt: adding nnn to the core's 0
        // would manufacture a value where the documented default is 0).
        return y == 0 ? 0 : y * 1000 + day % 1000;
    }

    /// <summary>TEST-DATE-YYYYMMDD (ISO §2023:15.90.4 RV1), the if/else-if chain, year before month before day
    /// (16000230 is 1, not 2): (1) argument-1 outside 16 010 000..99 999 999, the year subfield is not
    /// 1601..9999 (r1a); (2) else MOD(argument-1, 10000) outside 100..1299, the month is not 1..12 (r1b);
    /// (3) else the day subfield is not valid for the month of the year, Gregorian leap rules (r1c);
    /// (0) else valid (r1d). Codes confirmed by the informative D.31.3.8.</summary>
    /// <param name="date">Argument-1: the number to test as YYYYMMDD.</param>
    /// <remarks>
    /// <b>The parameter is <c>Int128</c> because this function is total over the integers.</b>
    /// §2023:15.90.3 AR1 is the whole argument rule, "Argument-1 shall be an integer", and it places no
    /// constraint on the VALUE; r1a is a catch-all ("less than 16 010 000 or greater than 99 999 999"), so
    /// every integer, however large, has a defined verdict. §2023:15.3's closing paragraph sets
    /// EC-ARGUMENT-FUNCTION only when "the evaluation of an argument results in an incorrect value for that
    /// argument or for the returned value according to the rules specified in the function definition", and
    /// no integer is an incorrect value here, classifying an out-of-window one is the function's entire
    /// purpose.
    /// <para>So this body must never sit behind <c>NumericArguments.IntegerArg</c>, the §2023:15.3 landing for the
    /// partial integer functions (§2023:15.5.2's date forms, FACTORIAL's unrepresentable results): the landing
    /// answers an out-of-<c>long</c> argument with the checking-off default 0 (which falls in
    /// r1a's lower half and so gives the right code 1 only by coincidence) and under
    /// <c>&gt;&gt;TURN EC-ARGUMENT-FUNCTION CHECKING ON</c> terminates the run unit on conforming source.
    /// The declared carrier is the totality claim; <c>IntrinsicCarrierAgreementDriftTests</c> holds the
    /// renderer's intake to it.</para>
    /// <para>Past the r1a guard the value is eight digits, so the <c>int</c> narrowing below is exact.</para>
    /// </remarks>
    [GeneratedCodeCallable]
    public static long TestDateYyyymmdd(Int128 date)
    {
        if (date < IntegerDateForm.FirstYear * 10000L || date > 99999999) return 1;   // r1a: year (the catch-all arm)
        int d = (int)date;                                                    // exact: r1a bounds d to 16010000..99999999
        int mmdd = d % 10000;
        if (mmdd is < 100 or > 1299) return 2;                                // r1b: month
        int day = d % 100;
        if (day < 1 || day > IntegerDateForm.DaysInMonth(d / 10000, mmdd / 100))
            return 3;                                                         // r1c: day
        return 0;                                                             // r1d
    }

    /// <summary>TEST-DAY-YYYYDDD (ISO §2023:15.91.4 RV1), year before day; there is no code 3 for this function:
    /// (1) argument-1 outside 1 601 000..9 999 999, the year is not 1601..9999 (r1a); (2) else the ordinal
    /// day is not 1..365/366 for the year, Gregorian leap rules (r1b); (0) else valid (r1c). Codes confirmed
    /// by the informative D.31.3.9.</summary>
    /// <param name="day">Argument-1: the number to test as YYYYDDD.</param>
    /// <remarks><c>Int128</c> for the same reason as <see cref="TestDateYyyymmdd"/>: §2023:15.91.3 AR1 constrains
    /// nothing but integer-ness and §2023:15.91.4 RV1a is the catch-all, so the function is total and a narrowing
    /// intake in front of it is a defect. Past r1a the value is seven digits.</remarks>
    [GeneratedCodeCallable]
    public static long TestDayYyyyddd(Int128 day)
    {
        if (day < IntegerDateForm.FirstYear * 1000L || day > 9999999) return 1;      // r1a: year (the catch-all arm)
        int v = (int)day;                                                     // exact: r1a bounds v to 1601000..9999999
        int ddd = v % 1000;
        if (ddd < 1 || ddd > IntegerDateForm.DaysInYear(v / 1000))
            return 2;                                                         // r1b: day-of-year
        return 0;                                                             // r1c
    }

    /// <summary>SECONDS-PAST-MIDNIGHT (ISO §2023:15.80.3): the current local time of day in seconds past midnight,
    /// in standard numeric time form, type NUMERIC, fractional seconds intended (r1/r2; the Annex D.31.5.4
    /// example carries 12 fraction digits). Returns the day's tick count = the unscaled value at scale 7 (the
    /// renderer's documented contract): the Wise Owl COBOL documented precision (§2023:15.80.3 RV3, implementor item 171)
    /// is 100 ns, 7 fraction digits, the .NET <see cref="DateTime"/> resolution. Range [0, 86 400),
    /// The reported side of §2023:7.3.17 is the implementor's and answered "never" (A.1 item 112, the .NET clock has no
    /// leap seconds), so a returned value ≥ 86 400 is unreachable under ON and OFF alike (§2023:15.80.3 RV4 answered
    /// "no"); the argument side of the directive (a 60 in a seconds subfield, a time form up to 86,400.99) is
    /// honoured by the format engine below. Reads the injectable <see cref="RunUnit.Clock"/>
    /// (WISEOWL_COBOL_CLOCK-deterministic, the one seam every now-function shares).</summary>
    [GeneratedCodeCallable]
    public static long SecondsPastMidnight() => RunUnit.Current.Clock.Now().TimeOfDay.Ticks;

    /// <summary>The fractional-second digit count of a format (0 if none): the SECONDS-FROM-FORMATTED-TIME /
    /// FORMATTED-TIME result scale.</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    public static int FormatFractionDigits(string format) => DateTimeFormat.Of(format)?.FractionDigits ?? 0;

    /// <summary>FORMATTED-DATE (§2023:15.39): the integer date a2 rendered per the date format a1. An integer date
    /// outside 1..3,067,671 → the §2023:15.3 default ("").</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    [GeneratedCodeCallable]
    public static string FormattedDate(string format, long integerDate)
    {
        if (!IntegerDateForm.Contains(integerDate))
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"FORMATTED-DATE argument {integerDate} outside 1..3,067,671 (§2023:15.5.2; Wise Owl COBOL's conformance statement, DOC-A.1-90)");
        return DateTimeFormatter.EmitFormatted(format, integerDate, 0, 0, 0);
    }

    /// <summary>FORMATTED-TIME (§2023:15.41): seconds past midnight (a2, unscaled/scale) per the time format a1; a UTC
    /// format displays a2 adjusted by the offset a3 (r2), an offset format shows a2 direct + a3 in the offset field
    /// (r3). a3 omitted with a UTC/offset format arrives as 0 (r6).</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="secUnscaled">The seconds past midnight, unscaled: the digits without the decimal point.</param>
    /// <param name="secScale">The number of fraction digits of <paramref name="secUnscaled"/>.</param>
    /// <param name="offsetMinutes">The difference of local time from UTC in minutes; 0 when the argument is not
    /// written.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static string FormattedTime(string format, Int128 secUnscaled, int secScale, long offsetMinutes,
                                       bool leapSecond = false)
        => NumericTimeForm.SecondsOutOfStandardForm("FORMATTED-TIME", "argument-2", secUnscaled, secScale, leapSecond)
           || OffsetOutOfRange("FORMATTED-TIME", "argument-3", offsetMinutes, "§2023:15.41.3 AR4")
            // The predicate raised; this arm owes only the substituted result, and it reads the class rather
            // than spelling a literal (docs/conformance row DOC-A.1-90's zero-length class, the row names
            // FORMATTED-TIME in it).
            ? Exceptions.ArgumentSubstitute.ZeroLength
            : DateTimeFormatter.EmitFormatted(format, 1, secUnscaled, secScale, offsetMinutes, leapSecond);

    /// <summary>The membership-preserving landing of a binary64 seconds argument, scale 9, the
    /// FORMATTED-CURRENT-DATE nanosecond convention. §2023:7.3.17.4 GR4/GR5 make a standard numeric time form "greater
    /// than or equal to zero and less than 86,401 / 86,400", so the screen's verdict is a fact about the exact
    /// value, and a landing that rounds toward zero would change it: a COMP-2 −1.0E−10 truncated to 0 before the screen
    /// saw it would be formatted as midnight, while the same value in a fixed-point item (and in COMBINED-DATETIME's
    /// own binary64 body) is refused. This landing rounds toward negative infinity, so a
    /// negative value lands negative and every bound the screen compares against (0, 86 400, 86 401, all
    /// representable at scale 9) is crossed by the landed value exactly when it is crossed by the exact one;
    /// for a value in the form it is the truncation it always was. NaN is in no time form (neither comparison
    /// holds) and lands out of it; ±∞ and every magnitude of 10^19 or more saturate by sign out of it, exactly
    /// as <see cref="SecondsOfDec"/> does: the same bound, so the two carriers cannot answer differently.
    /// The saturation is this function's own screen, not the landing's: the value is "out of the
    /// time form" and the caller asks for that membership answer (the function's argument error, §2023:15.3), so a
    /// sentinel is the right result here; <see cref="CobolFloat.ToScaledIntermediate"/>, the landing every other
    /// intermediate consumer takes, raises past the carrier because it has no such question to answer.</summary>
    /// <param name="seconds">The seconds past midnight.</param>
    /// <param name="kind">The floating-point format the value comes from, which decides the decimal it stands for.</param>
    [GeneratedCodeCallable]
    public static Int128 SecondsOfReal(double seconds, FloatKind kind) =>
        double.IsNaN(seconds) ? Int128.MinValue
        : Math.Abs(seconds) >= 1.0E19 ? (seconds > 0 ? Int128.MaxValue : Int128.MinValue)
        : CobolFloat.ToScaledIntermediate(seconds, kind, 9, CobolRounding.TowardLesser);

    /// <summary>The SDIDI sibling of <see cref="SecondsOfReal"/>, scale 18: the documented §2023:15.3.3.2 maximum
    /// fraction width (docs/conformance item 202). A magnitude the Int128 carrier cannot hold at scale 18 is past both
    /// bounds and saturates by sign (an intermediate landing would raise EC-SIZE-OVERFLOW, a size error
    /// where §2023:15.3 names EC-ARGUMENT-FUNCTION); below it, rounding toward negative infinity keeps the sign.</summary>
    /// <param name="seconds">The seconds past midnight.</param>
    [GeneratedCodeCallable]
    public static Int128 SecondsOfDec(CobolDec seconds) =>
        CobolDec.Compare(seconds, SaturatingSeconds) >= 0 ? Int128.MaxValue
        : CobolDec.Compare(seconds, NegativeSaturatingSeconds) <= 0 ? Int128.MinValue
        : seconds.ToUnscaled(18, CobolRounding.TowardLesser);

    /// <summary>10^19 seconds: far beyond every bound, and small enough that ×10^18 still fits <see cref="Int128"/>.</summary>
    private static readonly CobolDec SaturatingSeconds = new(1, 19);
    private static readonly CobolDec NegativeSaturatingSeconds = new(-1, 19);

    /// <summary>§2023:15.40.3 AR5 / §2023:15.41.3 AR4: "If argument-4 [argument-3] is specified, the magnitude of the value
    /// shall be less than or equal to 1439." The NOTE explains the bound, 1439 minutes is 23 hours 59 minutes,
    /// one minute short of a day.
    /// <para>A run-time check, unlike its §2023:15.40.3 AR6 / §2023:15.41.3 AR5 sibling (COBOL1633, bind time): the
    /// offset is an ordinary numeric argument, so its value is generally not known until execution. Without the check
    /// an offset of 5000 minutes would format a nonsense zone with no exception condition.</para></summary>
    private static bool OffsetOutOfRange(string fn, string argName, long offsetMinutes, string cite)
    {
        if (offsetMinutes is >= -1439 and <= 1439) return false;    // an omitted offset arrives as 0 (never Math.Abs: long.MinValue)
        RunUnit.Current.Exceptions.Arguments.ArgumentError(
            $"{fn} {argName} is {offsetMinutes} minutes; the magnitude shall be <= 1439, one minute less than a "
            + $"day (ISO {cite})");
        return true;
    }

    /// <summary>FORMATTED-DATETIME (§2023:15.40): integer date a2 + seconds a3 per the combined format a1; UTC ⇒ adjust
    /// by a4; offset ⇒ a3 direct in time and a4 direct in the offset field.</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="secUnscaled">The seconds past midnight, unscaled: the digits without the decimal point.</param>
    /// <param name="secScale">The number of fraction digits of <paramref name="secUnscaled"/>.</param>
    /// <param name="offsetMinutes">The difference of local time from UTC in minutes; 0 when the argument is not
    /// written.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static string FormattedDatetime(string format, long integerDate, Int128 secUnscaled, int secScale,
                                           long offsetMinutes, bool leapSecond = false)
    {
        if (!IntegerDateForm.Contains(integerDate))
            return RunUnit.Current.Exceptions.Arguments.ArgumentErrorZeroLength(
                $"FORMATTED-DATETIME argument {integerDate} outside 1..3,067,671 (§2023:15.5.2; Wise Owl COBOL's conformance statement, DOC-A.1-90)");
        // Both predicates have already raised; these arms owe only the substituted result, and they read row
        // DOC-A.1-90's zero-length class rather than spelling a literal.
        if (NumericTimeForm.SecondsOutOfStandardForm("FORMATTED-DATETIME", "argument-3", secUnscaled, secScale, leapSecond)) return Exceptions.ArgumentSubstitute.ZeroLength;
        if (OffsetOutOfRange("FORMATTED-DATETIME", "argument-4", offsetMinutes, "§2023:15.40.3 AR5")) return Exceptions.ArgumentSubstitute.ZeroLength;
        return DateTimeFormatter.EmitFormatted(format, integerDate, secUnscaled, secScale, offsetMinutes, leapSecond);
    }

    /// <summary>FORMATTED-CURRENT-DATE (§2023:15.38): the current system date/time formatted per the combined format a1
    /// (§2023:15.38.4 RV1, "the current date and time provided by the system on which the function is evaluated"),
    /// read through the run unit's injectable clock, the same seam CURRENT-DATE and SECONDS-PAST-MIDNIGHT read.
    /// Time accuracy (§2023:15.38.4 RV2, implementor-defined, A.1 item 87, docs/conformance/7): the clock's TICK,
    /// 100 ns = 7 fraction digits, exactly SECONDS-PAST-MIDNIGHT's precision (item 171); the value is carried at 9
    /// fraction digits (ticks × 100, integer arithmetic, no binary64 on the way), so a format's
    /// fraction field beyond the 7th digit renders zeros (§2023:15.3.3.2 admits up to 18).</summary>
    /// <param name="format">Argument-1: the combined date and time format.</param>
    [GeneratedCodeCallable]
    public static string FormattedCurrentDate(string format)
    {
        DateTimeOffset now = RunUnit.Current.Clock.Now();
        long id = IntegerDateForm.Of(now.Date);
        long unscaled = now.TimeOfDay.Ticks * 100;                    // seconds past local midnight at 9 fraction digits (tick = 100 ns)
        long offMin = (long)now.Offset.TotalMinutes;
        return DateTimeFormatter.EmitFormatted(format, id, unscaled, 9, offMin);
    }

    /// <summary>INTEGER-OF-FORMATTED-DATE (§2023:15.48): a2 analyzed per a1 → integer date form (a combined format's
    /// time is validated but does not affect the result, r1 NOTE). Invalid content → the §2023:15.3 default 0.</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="data">Argument-2: the formatted date or time to read.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static long IntegerOfFormattedDate(string format, string data, bool leapSecond = false)
    {
        int e = DateTimeParser.Analyze(format, data, out long id, out _, out _, out bool representable, leapSecond);
        if (e != 0)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"INTEGER-OF-FORMATTED-DATE: '{data}' is not valid per '{format}' (§2023:15.48.3)");
        // §2023:15.48.4 RV1 makes the returned value "the integer date form equivalent", and past §2023:15.5.2's 3,067,671
        // ceiling there is none, so §2023:15.3 AR14's "incorrect value … for the returned value" arm applies. The
        // data itself is VALID (§2023:15.3.1.7), which is why this is a returned-value error and not an argument one.
        return representable
            ? id
            : RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"INTEGER-OF-FORMATTED-DATE: '{data}' per '{format}' denotes a date after 9999-12-31, which has no "
                + "integer date form (§2023:15.5.2 caps it at 3,067,671) (§2023:15.48.4)");
    }

    /// <summary>SECONDS-FROM-FORMATTED-TIME (§2023:15.79): the hh/mm/ss subfields of a2 as (H*3600+M*60+S), scaled to
    /// the format's fractional-second count (the renderer supplies the matching result scale). Invalid → default 0.
    /// Int128, not long: a format may carry up to 18 fraction digits (docs/conformance item 202), and
    /// 86 400 seconds scaled by 10^18 is 8.6E+22, past the 9.2E+18 a long holds - the product would wrap silently.</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="data">Argument-2: the formatted date or time to read.</param>
    /// <param name="scale">The number of fraction digits the result is stated with.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static Int128 SecondsFromFormattedTime(string format, string data, int scale, bool leapSecond = false)
    {
        // `dateRepresentable` is deliberately ignored: the seconds come from the TIME subfields, which §2023:15.79.4
        // computes without reference to the date, so a combined format whose DATE lands past 9999-12-31 still has
        // a well-defined result here.
        int e = DateTimeParser.Analyze(format, data, out _, out Int128 secs, out int f, out _, leapSecond);
        if (e != 0)
            return RunUnit.Current.Exceptions.Arguments.ArgumentError($"SECONDS-FROM-FORMATTED-TIME: '{data}' invalid per '{format}' (§2023:15.79.3)");
        return scale == f ? secs : scale > f ? secs * Pow10.AsWide(scale - f) : secs / Pow10.AsWide(f - scale);
    }

    /// <summary>TEST-FORMATTED-DATETIME (§2023:15.92): 0 when a2 is valid per a1, else the 1-based position of the first
    /// character at which an error can be determined.</summary>
    /// <param name="format">Argument-1: the date or time format.</param>
    /// <param name="data">Argument-2: the formatted date or time to read.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    /// <para>`dateRepresentable` is deliberately ignored. §2023:15.92.1 tests validity "according to the specified
    /// format", §2023:15.3.1.7's subfield rules are all satisfied by e.g. "9999W526", and §2023:15.92.4 requires any non-zero
    /// answer to be "the ordinal character position at which the first error … was detected", no character of that
    /// value is in error, so there is no position to report and the answer is 0.</para>
    [GeneratedCodeCallable]
    public static long TestFormattedDatetime(string format, string data, bool leapSecond = false)
        => DateTimeParser.Analyze(format, data, out _, out _, out _, out _, leapSecond);

    /// <summary>COMBINED-DATETIME (§2023:15.17.4 RV1) on the exact carrier: <c>a1 + a2/100000</c> as an exact scaled
    /// value at scale (a2.scale + 5), the arm an all-fixed-point argument list takes, where the EAE's division
    /// by 10⁵ IS the scale shift and nothing is rounded, under native arithmetic. A Dec-carried argument-2 and a standard arithmetic mode take
    /// <see cref="CombinedDatetimeDec"/> instead, and an argument-2 whose fraction digits leave no room for the date in the carrier
    /// <see cref="CombinedDatetimeWhole"/>. The §2023:15.17.3 argument screen is shared by every
    /// carrier, see <see cref="CombinedDatetimeOutOfRange"/>.</summary>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="secUnscaled">The seconds past midnight, unscaled: the digits without the decimal point.</param>
    /// <param name="secScale">The number of fraction digits of <paramref name="secUnscaled"/>.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static Int128 CombinedDatetime(long integerDate, Int128 secUnscaled, int secScale, bool leapSecond = false)
    {
        if (CombinedDatetimeOutOfRange(integerDate, CobolDec.From(secUnscaled, secScale), leapSecond)) return 0;
        // The result is read at scale max(secScale, 0) + 5: a trailing-P argument (negative scale) is whole seconds first.
        NumericTimeForm.WholeSecondsAtScale(ref secUnscaled, ref secScale);
        // The integer date is at least 1 here (the screen above), so a scale past Pow10's 10^38 table already puts the product beyond the
        // carrier; the product and sum go through the file-level checked primitives so a step past Int128 is the
        // §2023:14.7.5 size error (EC-SIZE-OVERFLOW) and never a modular wrap.
        if (secScale + 5 > 38) return NumericResults.SizeEscape("COMBINED-DATETIME");
        return NumericResults.ExactAdd(NumericResults.ExactMul(integerDate, Pow10.AsWide(secScale + 5), "COMBINED-DATETIME"), secUnscaled, "COMBINED-DATETIME");
    }

    /// <summary>COMBINED-DATETIME (§2023:15.17.4 RV1) under native arithmetic at a run-time scale: the exact <c>a1 + a2/100000</c> of
    /// seconds whose fraction digits, five more, stand past the Int128 carrier beside the date (<see cref="CombinedDatetime"/>), for the
    /// receiver to round once.</summary>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="secUnscaled">The seconds past midnight, unscaled: the digits without the decimal point.</param>
    /// <param name="secScale">The number of fraction digits of <paramref name="secUnscaled"/>.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    [GeneratedCodeCallable]
    public static CobolExact CombinedDatetimeWhole(long integerDate, Int128 secUnscaled, int secScale, bool leapSecond = false)
        => CombinedDatetimeOutOfRange(integerDate, CobolDec.From(secUnscaled, secScale), leapSecond)
            ? CobolExact.From(0, 0)
            : CobolExact.Add(CobolExact.From(integerDate, 0), CobolExact.From(secUnscaled, secScale + 5));

    /// <summary>
    /// COMBINED-DATETIME on the SDIDI carrier, §2023:15.17.4 RV1's equivalent arithmetic expression written out,
    /// <c>argument-1 + (argument-2 / 100000)</c>, in the arithmetic in effect (<see cref="DecArithmetic"/>: 34 digits, or the 32 of
    /// ARITHMETIC IS STANDARD at 2014), where §2023:15.4.1 r1 requires the returned value to EQUAL it.
    /// </summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="integerDate">The date in integer date form: 1 is 1 January 1601.</param>
    /// <param name="seconds">Argument-2: the seconds past midnight.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    /// <remarks>
    /// <para>The argument is not bounded in its fraction digits, so no compile-time working scale may stand in
    /// front of it. §2023:15.17.3 AR2 requires only that argument-2 "shall be in standard numeric time
    /// form", and §2023:15.5.5 defines that form by magnitude alone: "a numeric value representing seconds past
    /// midnight", greater than or equal to zero and less than 86,400 (86,401 under &gt;&gt;LEAP-SECOND ON). Without
    /// a Dec body the function would take the exact Int128 arm, whose landed intake truncates an SDIDI
    /// argument at max(receiver scale, 6): under <c>ARITHMETIC IS STANDARD-DECIMAL</c>,
    /// <c>COMBINED-DATETIME(1, WS-S)</c> and <c>COMBINED-DATETIME(1, WS-S + 0)</c> (the same value through a
    /// §2023:15.3 type-10 arithmetic expression) could then differ, and §2023:15.4.1 RV1's relation condition (its
    /// NOTE 2) <c>function-identifier = equivalent-arithmetic-expression</c>, which "will evaluate to true", would not.</para>
    /// <para>The division is by a power of ten, so it is exact on a decimal carrier at every argument scale, and the addition rounds: the date
    /// 150000 beside 86399.99999999999999999999999999 seconds needs 37 digits, so the value is 150000.864. It
    /// is written as the EAE's own <c>/ 100000</c> rather than as an exponent shift so the body reads as the rule
    /// it implements. Both carriers share one argument screen, so the §2023:15.17.3 guards cannot drift apart.</para>
    /// </remarks>
    [GeneratedCodeCallable]
    public static CobolDec CombinedDatetimeDec(DecArithmetic ar, long integerDate, CobolDec seconds, bool leapSecond = false)
        => CombinedDatetimeOutOfRange(integerDate, seconds, leapSecond)
            ? CobolDec.From(0, 0)
            : ar.Add(CobolDec.From(integerDate, 0), ar.Div(seconds, CobolDec.From(100000, 0)));

    /// <summary>
    /// §2023:15.17 COMBINED-DATETIME: <c>argument-1 + (argument-2 / 100000)</c> exactly as §2023:15.17.4 RV1 writes it.
    /// </summary>
    /// <param name="integerDate">Argument-1: the date in integer date form.</param>
    /// <param name="seconds">Argument-2: the seconds past midnight.</param>
    /// <param name="leapSecond">Whether the LEAP-SECOND directive is on, which admits a time in second 86,400.</param>
    /// <remarks>
    /// Argument-2 is "in standard numeric time form" (§2023:15.17.3 AR2) and §2023:15.6 types it <c>Num2</c>, so it may
    /// legitimately be a floating-point item, which is why this body is needed even though argument-1 is an
    /// integer date. The exact twin, <see cref="CombinedDatetime"/>, expresses the same expression as a scale shift
    /// (<c>date × 10^(scale+5) + secUnscaled</c> read at scale+5), and the two agree by construction.
    /// <para>It asks the one §2023:15.17.3 screen, like its two exact-carrier twins. Without an argument rule
    /// in this body, a COMP-2 argument-2 of 86400 would compute a fabricated 1.8639999999999 in
    /// silence where the identical value in a fixed-point item terminates the run unit with
    /// EC-ARGUMENT-FUNCTION: a rule about a value must not answer differently for each carrier.
    /// The substituted result is §2023:15.3's documented default 0, the one both other carriers return, and
    /// the LEAP-SECOND state reaches here for the same reason it reaches them: §2023:7.3.17.4 GR4/GR5 is what sets
    /// the bound.</para>
    /// </remarks>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double CombinedDatetimeReal(double integerDate, double seconds, bool leapSecond = false) =>
        CombinedDatetimeOutOfRangeReal(integerDate, seconds, leapSecond)
            ? 0
            : integerDate + (seconds / 100000.0);

    /// <summary>
    /// The same §2023:15.17.3 screen on the binary64 carrier.
    /// </summary>
    /// <remarks>
    /// <para>§2023:15.17.3 AR2 is a rule about the argument's value ("in
    /// standard numeric time form", which §2023:15.5.5 defines by magnitude) so the USAGE of the item holding it
    /// cannot decide whether §2023:15.3's "incorrect value for that argument" applies: a COMP-2 item holding 86400 is
    /// refused like the same value in a fixed-point item. A float argument is legal
    /// (§2023:15.17.3 AR2 constrains the value, not the class, and a COMP-2 item is class numeric).</para>
    /// <para>A non-finite operand is screened here rather than passed on: neither §2023:15.5.2's integer date form
    /// nor §2023:15.5.5's standard numeric time form is a range that contains an infinity or a NaN, and screening
    /// first also keeps the two conversions below total.</para>
    /// </remarks>
    internal static bool CombinedDatetimeOutOfRangeReal(double integerDate, double seconds, bool leapSecond = false)
    {
        if (!double.IsFinite(integerDate) || !double.IsFinite(seconds))
        {
            RunUnit.Current.Exceptions.Arguments.ArgumentError(
                "COMBINED-DATETIME has a non-finite argument, which is in neither integer date form "
                + "(§2023:15.17.3 AR1 / §2023:15.5.2) nor standard numeric time form (§2023:15.17.3 AR2 / §2023:15.5.5)");
            return true;
        }
        long date = integerDate <= long.MinValue ? long.MinValue
                  : integerDate >= long.MaxValue ? long.MaxValue
                  : (long)integerDate;
        return CombinedDatetimeOutOfRange(date, CobolDec.FromBinary64(seconds, CobolRounding.NearestAwayFromZero), leapSecond);
    }

    /// <summary>The §2023:15.17.3 argument screen, asked once for all three carriers (the exact Int128 lane, the SDIDI,
    /// and binary64 via CombinedDatetimeOutOfRangeReal): r1 bounds argument-1 to the §2023:15.5.2 integer date
    /// form and r2 requires argument-2 in standard numeric time form. Both are value rules, so a
    /// violation is EC-ARGUMENT-FUNCTION with the §2023:15.3 documented default 0, and the guard prologue mirrors
    /// FormattedDatetime's.</summary>
    private static bool CombinedDatetimeOutOfRange(long integerDate, CobolDec seconds, bool leapSecond)
    {
        if (!IntegerDateForm.Contains(integerDate))
        {
            RunUnit.Current.Exceptions.Arguments.ArgumentError(
                $"COMBINED-DATETIME argument-1 {integerDate} outside 1..3,067,671 (§2023:15.17.3 AR1 / §2023:15.5.2)");
            return true;
        }
        return NumericTimeForm.SecondsOutOfStandardForm("COMBINED-DATETIME", "argument-2", seconds, leapSecond);
    }
}
