// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ THE DATE AND TIME FORMAT A FUNCTION TAKES AS ARGUMENT-1 (§2023:15.3 argument type 4): the kinds of format its argument rule 2
/// admits, that rule, and, for the two functions with an offset-from-UTC argument, the argument's zero-based position and the rule that
/// bars it beside a local time format. One row of facts for the binder's screens, so a function that takes a format states all of them.
/// <para>The kinds are a SET, because four of the seven rules name more than one: §2023:15.92.3 AR2 admits "either a date format, a time
/// format, or a combined date and time format".</para></summary>
/// <param name="Kinds">The kinds argument rule 2 admits.</param>
/// <param name="LiteralRule">Argument rule 1 of the function: "Argument-1 shall be a national or alphanumeric literal."</param>
/// <param name="KindRule">Argument rule 2 of the function.</param>
/// <param name="Offset">The offset argument and the rule that bars it: "shall not be specified if the time portion of the format in
/// argument-1 is neither a UTC format nor an offset format". Null for a function without one (§2023:15.38.2 gives FORMATTED-CURRENT-DATE one operand).</param>
internal sealed record DateTimeFormatArgument(IReadOnlyList<DateTimeFormatKind> Kinds, string LiteralRule, string KindRule, (int Position, string Rule)? Offset = null)
{
    private static readonly FunctionTable<DateTimeFormatArgument?> Rows = new(RowOf);

    /// <summary>The format argument of <paramref name="function"/>, or null for a function that takes none.</summary>
    public static DateTimeFormatArgument? Of(IntrinsicFunction function) => Rows[function];

#pragma warning disable CS8524 // a FunctionTable's row function: every member has an arm, and no other value reaches it
    private static DateTimeFormatArgument? RowOf(IntrinsicFunction function) => function switch
    {
        // "shall be a combined date and time format"
        IntrinsicFunction.FormattedCurrentDate => new([DateTimeFormatKind.Combined], "§2023:15.38.3 AR1", "§2023:15.38.3 AR2"),
        // "shall be a date format"
        IntrinsicFunction.FormattedDate => new([DateTimeFormatKind.Date], "§2023:15.39.3 AR1", "§2023:15.39.3 AR2"),
        // "shall be a combined date and time format"; the offset is argument-4
        IntrinsicFunction.FormattedDatetime => new([DateTimeFormatKind.Combined], "§2023:15.40.3 AR1", "§2023:15.40.3 AR2", (3, "§2023:15.40.3 AR6")),
        // "shall be a time format"; the offset is argument-3
        IntrinsicFunction.FormattedTime => new([DateTimeFormatKind.Time], "§2023:15.41.3 AR1", "§2023:15.41.3 AR2", (2, "§2023:15.41.3 AR5")),
        // "either a date format or a combined date and time format"
        IntrinsicFunction.IntegerOfFormattedDate => new([DateTimeFormatKind.Date, DateTimeFormatKind.Combined], "§2023:15.48.3 AR1", "§2023:15.48.3 AR2"),
        // "either a time format or a combined date and time format"
        IntrinsicFunction.SecondsFromFormattedTime => new([DateTimeFormatKind.Time, DateTimeFormatKind.Combined], "§2023:15.79.3 AR1", "§2023:15.79.3 AR2"),
        IntrinsicFunction.TestFormattedDatetime =>
            new([DateTimeFormatKind.Date, DateTimeFormatKind.Time, DateTimeFormatKind.Combined], "§2023:15.92.3 AR1", "§2023:15.92.3 AR2"),
        IntrinsicFunction.Abs or IntrinsicFunction.Acos or IntrinsicFunction.Annuity or IntrinsicFunction.Asin or IntrinsicFunction.Atan
            or IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.ByteLength or IntrinsicFunction.Char
            or IntrinsicFunction.CharNational or IntrinsicFunction.CombinedDatetime or IntrinsicFunction.Concat or IntrinsicFunction.Convert
            or IntrinsicFunction.Cos or IntrinsicFunction.CurrentDate or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DateToYyyymmdd
            or IntrinsicFunction.DayOfInteger or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.DisplayOf or IntrinsicFunction.E
            or IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Factorial or IntrinsicFunction.FindString
            or IntrinsicFunction.FractionPart or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.Integer
            or IntrinsicFunction.IntegerOfBoolean or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerPart or IntrinsicFunction.Length or IntrinsicFunction.LocaleCompare or IntrinsicFunction.LocaleDate
            or IntrinsicFunction.LocaleTime or IntrinsicFunction.LocaleTimeFromSeconds or IntrinsicFunction.Log or IntrinsicFunction.Log10
            or IntrinsicFunction.LowerCase or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Max or IntrinsicFunction.Mean
            or IntrinsicFunction.Median or IntrinsicFunction.Midrange or IntrinsicFunction.Min or IntrinsicFunction.Mod
            or IntrinsicFunction.ModuleName or IntrinsicFunction.NationalOf or IntrinsicFunction.Numval or IntrinsicFunction.NumvalC
            or IntrinsicFunction.NumvalF or IntrinsicFunction.Ord or IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin or IntrinsicFunction.Pi
            or IntrinsicFunction.PresentValue or IntrinsicFunction.Random or IntrinsicFunction.Range or IntrinsicFunction.Rem
            or IntrinsicFunction.Reverse or IntrinsicFunction.SecondsPastMidnight or IntrinsicFunction.Sign or IntrinsicFunction.Sin
            or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.Sqrt or IntrinsicFunction.StandardCompare
            or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Substitute or IntrinsicFunction.Sum or IntrinsicFunction.Tan
            or IntrinsicFunction.TestDateYyyymmdd or IntrinsicFunction.TestDayYyyyddd or IntrinsicFunction.TestNumval
            or IntrinsicFunction.TestNumvalC or IntrinsicFunction.TestNumvalF or IntrinsicFunction.Trim or IntrinsicFunction.UpperCase
            or IntrinsicFunction.Variance or IntrinsicFunction.WhenCompiled or IntrinsicFunction.YearToYyyy => null,
    };
#pragma warning restore CS8524
}
