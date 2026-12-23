// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;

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
    /// <summary>The 1989 Intrinsic Function Module, an amendment of COBOL-85 (<c>§1989:A.2</c>), 42 functions.</summary>
    private static readonly string[] In1989 =
    [
        "ACOS", "ANNUITY", "ASIN", "ATAN", "CHAR", "COS", "CURRENT-DATE", "DATE-OF-INTEGER", "DAY-OF-INTEGER", "FACTORIAL",
        "INTEGER", "INTEGER-OF-DATE", "INTEGER-OF-DAY", "INTEGER-PART", "LENGTH", "LOG", "LOG10", "LOWER-CASE", "MAX", "MEAN",
        "MEDIAN", "MIDRANGE", "MIN", "MOD", "NUMVAL", "NUMVAL-C", "ORD", "ORD-MAX", "ORD-MIN", "PRESENT-VALUE", "RANDOM", "RANGE",
        "REM", "REVERSE", "SIN", "SQRT", "STANDARD-DEVIATION", "SUM", "TAN", "UPPER-CASE", "VARIANCE", "WHEN-COMPILED",
    ];

    /// <summary>New in COBOL-2002 (§2002:F.2 item 78).</summary>
    private static readonly string[] In2002 =
    [
        "ABS", "BOOLEAN-OF-INTEGER", "BYTE-LENGTH", "CHAR-NATIONAL", "DATE-TO-YYYYMMDD", "DAY-TO-YYYYDDD", "DISPLAY-OF", "E",
        "EXCEPTION-FILE", "EXCEPTION-FILE-N", "EXCEPTION-LOCATION", "EXCEPTION-LOCATION-N", "EXCEPTION-STATEMENT",
        "EXCEPTION-STATUS", "EXP", "EXP10", "FRACTION-PART", "HIGHEST-ALGEBRAIC", "INTEGER-OF-BOOLEAN", "LOCALE-COMPARE",
        "LOCALE-DATE", "LOCALE-TIME", "LOWEST-ALGEBRAIC", "NATIONAL-OF", "NUMVAL-F", "PI", "SIGN", "STANDARD-COMPARE",
        "TEST-DATE-YYYYMMDD", "TEST-DAY-YYYYDDD", "TEST-NUMVAL", "TEST-NUMVAL-C", "TEST-NUMVAL-F", "YEAR-TO-YYYY",
    ];

    /// <summary>New in COBOL-2014: the names §2014:8.11 lists and §2002:8.11 does not.</summary>
    private static readonly string[] In2014 =
    [
        "COMBINED-DATETIME", "FORMATTED-CURRENT-DATE", "FORMATTED-DATE", "FORMATTED-DATETIME", "FORMATTED-TIME",
        "INTEGER-OF-FORMATTED-DATE", "LOCALE-TIME-FROM-SECONDS", "SECONDS-FROM-FORMATTED-TIME", "SECONDS-PAST-MIDNIGHT",
        "TEST-FORMATTED-DATETIME", "TRIM",
    ];

    /// <summary>New in COBOL-2023 (§2023:E.2 item 13).</summary>
    private static readonly string[] In2023 =
    [
        "BASECONVERT", "CONCAT", "CONVERT", "FIND-STRING", "MODULE-NAME", "SMALLEST-ALGEBRAIC", "SUBSTITUTE",
    ];

    private static readonly FrozenDictionary<string, EditionWindow> Windows =
        IntroducedBy(85, In1989).Concat(IntroducedBy(2002, In2002)).Concat(IntroducedBy(2014, In2014)).Concat(IntroducedBy(2023, In2023))
            .ToFrozenDictionary(CobolKeywords.Comparer);

    private static IEnumerable<KeyValuePair<string, EditionWindow>> IntroducedBy(int year, string[] names) =>
        names.Select(name => KeyValuePair.Create(name, new EditionWindow(year)));

    /// <summary>Every intrinsic function name of any edition.</summary>
    public static IEnumerable<string> All => Windows.Keys;

    /// <summary>The editions that have the function <paramref name="name"/>, or null when no edition's list holds the word. The word is one
    /// the standard defines, so it is matched on the basic letters alone (<see cref="CobolKeywords"/>).</summary>
    public static EditionWindow? WindowOf(string name) => Windows.TryGetValue(name, out var window) ? window : null;

    /// <summary>Whether <paramref name="word"/> is an intrinsic function name of <paramref name="edition"/>.</summary>
    public static bool IsNameAt(string word, EditionInfo edition) => WindowOf(word) is { } window && window.IsInForceAt(edition.Year);
}
