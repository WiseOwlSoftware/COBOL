// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions.Intrinsics;

/// <summary>
/// ⛔ THE IDENTITY OF AN INTRINSIC FUNCTION: one member for each function of any edition (§1989:A.2.4, §2002:8.11, §2014:8.11,
/// §2023:8.11), in the order the standard prints them. A function is known by this member in every layer; its name is text, which
/// <see cref="IntrinsicFunctionNames"/> gives, and which a program's word becomes a member through once, where it is resolved.
/// What the compiler states of every function is a <see cref="FunctionTable{T}"/> or a switch expression with an arm for every
/// member, so a member added here fails the build in each place until that place has said what it does with it.
/// </summary>
public enum IntrinsicFunction
{
    Abs, Acos, Annuity, Asin, Atan, Baseconvert, BooleanOfInteger, ByteLength, Char, CharNational, CombinedDatetime,
    Concat, Convert, Cos, CurrentDate, DateOfInteger, DateToYyyymmdd, DayOfInteger, DayToYyyyddd, DisplayOf, E,
    ExceptionFile, ExceptionFileN, ExceptionLocation, ExceptionLocationN, ExceptionStatement, ExceptionStatus, Exp,
    Exp10, Factorial, FindString, FormattedCurrentDate, FormattedDate, FormattedDatetime, FormattedTime,
    FractionPart, HighestAlgebraic, Integer, IntegerOfBoolean, IntegerOfDate, IntegerOfDay, IntegerOfFormattedDate,
    IntegerPart, Length, LocaleCompare, LocaleDate, LocaleTime, LocaleTimeFromSeconds, Log, Log10, LowerCase,
    LowestAlgebraic, Max, Mean, Median, Midrange, Min, Mod, ModuleName, NationalOf, Numval, NumvalC, NumvalF, Ord,
    OrdMax, OrdMin, Pi, PresentValue, Random, Range, Rem, Reverse, SecondsFromFormattedTime, SecondsPastMidnight,
    Sign, Sin, SmallestAlgebraic, Sqrt, StandardCompare, StandardDeviation, Substitute, Sum, Tan, TestDateYyyymmdd,
    TestDayYyyyddd, TestFormattedDatetime, TestNumval, TestNumvalC, TestNumvalF, Trim, UpperCase, Variance,
    WhenCompiled, YearToYyyy,
}
