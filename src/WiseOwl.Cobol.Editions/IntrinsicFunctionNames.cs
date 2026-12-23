// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Editions;

/// <summary>
/// ⛔ THE INTRINSIC FUNCTION NAMES OF EACH EDITION: "An intrinsic-function-name is a COBOL word that identifies a specific intrinsic
/// function. The list of intrinsic function names is given in 8.11" (§2002:8.3.1.1.5, §2014:8.3.1.1.5, §2023:8.3.2.6), each name
/// with the edition that introduced it. No edition has removed one, so an edition's list is every name introduced at it or before it;
/// <c>IntrinsicIntroductionDriftTests</c> holds the introductions to the editions' own new-function lists and each edition's whole
/// list to its §8.11. It is edition data with no binding knowledge, so it stands below the front end: the COPY REPLACING screen of
/// text-1 and text-2 asks it of a function-identifier the parser never sees, and the compiler's <c>IntrinsicCatalog</c>, which says how
/// each function binds, takes its window from here.
/// </summary>
public static class IntrinsicFunctionNames
{
    private static readonly FunctionTable<(string Name, EditionWindow Window)> Rows = new(function =>
    {
        var (name, introducedIn) = Row(function);
        return (name, new EditionWindow(introducedIn));
    });

    private static readonly FrozenDictionary<string, IntrinsicFunction> ByName = FunctionTable<string>.Functions
        .ToFrozenDictionary(NameOf, CobolKeywords.Comparer);

    /// <summary>Each function's name and the edition that introduced it.</summary>
#pragma warning disable CS8524 // a FunctionTable's row function: every member has an arm, and no other value reaches it
    private static (string Name, int IntroducedIn) Row(IntrinsicFunction function) => function switch
    {
        // The 1989 Intrinsic Function Module, an amendment of COBOL-85 (§1989:A.2), 42 functions.
        IntrinsicFunction.Acos => ("ACOS", 85),
        IntrinsicFunction.Annuity => ("ANNUITY", 85),
        IntrinsicFunction.Asin => ("ASIN", 85),
        IntrinsicFunction.Atan => ("ATAN", 85),
        IntrinsicFunction.Char => ("CHAR", 85),
        IntrinsicFunction.Cos => ("COS", 85),
        IntrinsicFunction.CurrentDate => ("CURRENT-DATE", 85),
        IntrinsicFunction.DateOfInteger => ("DATE-OF-INTEGER", 85),
        IntrinsicFunction.DayOfInteger => ("DAY-OF-INTEGER", 85),
        IntrinsicFunction.Factorial => ("FACTORIAL", 85),
        IntrinsicFunction.Integer => ("INTEGER", 85),
        IntrinsicFunction.IntegerOfDate => ("INTEGER-OF-DATE", 85),
        IntrinsicFunction.IntegerOfDay => ("INTEGER-OF-DAY", 85),
        IntrinsicFunction.IntegerPart => ("INTEGER-PART", 85),
        IntrinsicFunction.Length => ("LENGTH", 85),
        IntrinsicFunction.Log => ("LOG", 85),
        IntrinsicFunction.Log10 => ("LOG10", 85),
        IntrinsicFunction.LowerCase => ("LOWER-CASE", 85),
        IntrinsicFunction.Max => ("MAX", 85),
        IntrinsicFunction.Mean => ("MEAN", 85),
        IntrinsicFunction.Median => ("MEDIAN", 85),
        IntrinsicFunction.Midrange => ("MIDRANGE", 85),
        IntrinsicFunction.Min => ("MIN", 85),
        IntrinsicFunction.Mod => ("MOD", 85),
        IntrinsicFunction.Numval => ("NUMVAL", 85),
        IntrinsicFunction.NumvalC => ("NUMVAL-C", 85),
        IntrinsicFunction.Ord => ("ORD", 85),
        IntrinsicFunction.OrdMax => ("ORD-MAX", 85),
        IntrinsicFunction.OrdMin => ("ORD-MIN", 85),
        IntrinsicFunction.PresentValue => ("PRESENT-VALUE", 85),
        IntrinsicFunction.Random => ("RANDOM", 85),
        IntrinsicFunction.Range => ("RANGE", 85),
        IntrinsicFunction.Rem => ("REM", 85),
        IntrinsicFunction.Reverse => ("REVERSE", 85),
        IntrinsicFunction.Sin => ("SIN", 85),
        IntrinsicFunction.Sqrt => ("SQRT", 85),
        IntrinsicFunction.StandardDeviation => ("STANDARD-DEVIATION", 85),
        IntrinsicFunction.Sum => ("SUM", 85),
        IntrinsicFunction.Tan => ("TAN", 85),
        IntrinsicFunction.UpperCase => ("UPPER-CASE", 85),
        IntrinsicFunction.Variance => ("VARIANCE", 85),
        IntrinsicFunction.WhenCompiled => ("WHEN-COMPILED", 85),

        // New in COBOL-2002 (§2002:F.2 item 78).
        IntrinsicFunction.Abs => ("ABS", 2002),
        IntrinsicFunction.BooleanOfInteger => ("BOOLEAN-OF-INTEGER", 2002),
        IntrinsicFunction.ByteLength => ("BYTE-LENGTH", 2002),
        IntrinsicFunction.CharNational => ("CHAR-NATIONAL", 2002),
        IntrinsicFunction.DateToYyyymmdd => ("DATE-TO-YYYYMMDD", 2002),
        IntrinsicFunction.DayToYyyyddd => ("DAY-TO-YYYYDDD", 2002),
        IntrinsicFunction.DisplayOf => ("DISPLAY-OF", 2002),
        IntrinsicFunction.E => ("E", 2002),
        IntrinsicFunction.ExceptionFile => ("EXCEPTION-FILE", 2002),
        IntrinsicFunction.ExceptionFileN => ("EXCEPTION-FILE-N", 2002),
        IntrinsicFunction.ExceptionLocation => ("EXCEPTION-LOCATION", 2002),
        IntrinsicFunction.ExceptionLocationN => ("EXCEPTION-LOCATION-N", 2002),
        IntrinsicFunction.ExceptionStatement => ("EXCEPTION-STATEMENT", 2002),
        IntrinsicFunction.ExceptionStatus => ("EXCEPTION-STATUS", 2002),
        IntrinsicFunction.Exp => ("EXP", 2002),
        IntrinsicFunction.Exp10 => ("EXP10", 2002),
        IntrinsicFunction.FractionPart => ("FRACTION-PART", 2002),
        IntrinsicFunction.HighestAlgebraic => ("HIGHEST-ALGEBRAIC", 2002),
        IntrinsicFunction.IntegerOfBoolean => ("INTEGER-OF-BOOLEAN", 2002),
        IntrinsicFunction.LocaleCompare => ("LOCALE-COMPARE", 2002),
        IntrinsicFunction.LocaleDate => ("LOCALE-DATE", 2002),
        IntrinsicFunction.LocaleTime => ("LOCALE-TIME", 2002),
        IntrinsicFunction.LowestAlgebraic => ("LOWEST-ALGEBRAIC", 2002),
        IntrinsicFunction.NationalOf => ("NATIONAL-OF", 2002),
        IntrinsicFunction.NumvalF => ("NUMVAL-F", 2002),
        IntrinsicFunction.Pi => ("PI", 2002),
        IntrinsicFunction.Sign => ("SIGN", 2002),
        IntrinsicFunction.StandardCompare => ("STANDARD-COMPARE", 2002),
        IntrinsicFunction.TestDateYyyymmdd => ("TEST-DATE-YYYYMMDD", 2002),
        IntrinsicFunction.TestDayYyyyddd => ("TEST-DAY-YYYYDDD", 2002),
        IntrinsicFunction.TestNumval => ("TEST-NUMVAL", 2002),
        IntrinsicFunction.TestNumvalC => ("TEST-NUMVAL-C", 2002),
        IntrinsicFunction.TestNumvalF => ("TEST-NUMVAL-F", 2002),
        IntrinsicFunction.YearToYyyy => ("YEAR-TO-YYYY", 2002),

        // New in COBOL-2014: the names §2014:8.11 lists and §2002:8.11 does not.
        IntrinsicFunction.CombinedDatetime => ("COMBINED-DATETIME", 2014),
        IntrinsicFunction.FormattedCurrentDate => ("FORMATTED-CURRENT-DATE", 2014),
        IntrinsicFunction.FormattedDate => ("FORMATTED-DATE", 2014),
        IntrinsicFunction.FormattedDatetime => ("FORMATTED-DATETIME", 2014),
        IntrinsicFunction.FormattedTime => ("FORMATTED-TIME", 2014),
        IntrinsicFunction.IntegerOfFormattedDate => ("INTEGER-OF-FORMATTED-DATE", 2014),
        IntrinsicFunction.LocaleTimeFromSeconds => ("LOCALE-TIME-FROM-SECONDS", 2014),
        IntrinsicFunction.SecondsFromFormattedTime => ("SECONDS-FROM-FORMATTED-TIME", 2014),
        IntrinsicFunction.SecondsPastMidnight => ("SECONDS-PAST-MIDNIGHT", 2014),
        IntrinsicFunction.TestFormattedDatetime => ("TEST-FORMATTED-DATETIME", 2014),
        IntrinsicFunction.Trim => ("TRIM", 2014),

        // New in COBOL-2023 (§2023:E.2 item 13).
        IntrinsicFunction.Baseconvert => ("BASECONVERT", 2023),
        IntrinsicFunction.Concat => ("CONCAT", 2023),
        IntrinsicFunction.Convert => ("CONVERT", 2023),
        IntrinsicFunction.FindString => ("FIND-STRING", 2023),
        IntrinsicFunction.ModuleName => ("MODULE-NAME", 2023),
        IntrinsicFunction.SmallestAlgebraic => ("SMALLEST-ALGEBRAIC", 2023),
        IntrinsicFunction.Substitute => ("SUBSTITUTE", 2023),
    };
#pragma warning restore CS8524

    /// <summary>The intrinsic-function-name of <paramref name="function"/>.</summary>
    public static string NameOf(IntrinsicFunction function) => Rows[function].Name;

    /// <summary>The editions that have <paramref name="function"/>.</summary>
    public static EditionWindow WindowOf(IntrinsicFunction function) => Rows[function].Window;

    /// <summary>The function <paramref name="word"/> names, or null when no edition's list holds the word. The word is one the standard
    /// defines, so it is matched on the basic letters alone (<see cref="CobolKeywords"/>).</summary>
    public static IntrinsicFunction? Named(string word) => ByName.TryGetValue(word, out var function) ? function : null;

    /// <summary>Whether <paramref name="word"/> is an intrinsic function name of <paramref name="edition"/>.</summary>
    public static bool IsNameAt(string word, EditionInfo edition) => Named(word) is { } function && WindowOf(function).IsInForceAt(edition.Year);
}
