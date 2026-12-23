// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The number of arguments each general format of COBOL-2014 clause 15 prints. §2014:15.3: "The definition of a function
/// specifies the number of arguments required, which may be zero, one, or more." A format is a bound in both directions: an
/// argument it prints outside brackets is required, and one beyond the last it prints has no place. Each row below is read
/// from the printed format of the clause it names, never from the compiler's catalog, so a wrong bound of one function fails
/// that function's row.
/// </summary>
public sealed class IntrinsicArgumentCount2014Tests
{
    /// <summary>Clause; function; one argument fewer than the format requires; the fewest arguments; the most arguments; one
    /// argument more than the format prints, or null where the format repeats its last argument, so that only its lower bound can
    /// be broken; the receiving item.</summary>
    [Theory]
    [InlineData("15.7.1", "ABS", "", "-1", "-1", "-1 2", "R")]
    [InlineData("15.8.1", "ACOS", "", "1", "1", "1 1", "R")]
    [InlineData("15.9.1", "ANNUITY", "0", "0 2", "0 2", "0 2 2", "R")]
    [InlineData("15.10.1", "ASIN", "", "1", "1", "1 1", "R")]
    [InlineData("15.11.1", "ATAN", "", "1", "1", "1 1", "R")]
    [InlineData("15.12.1", "BOOLEAN-OF-INTEGER", "5", "5 8", "5 8", "5 8 8", "B")]
    [InlineData("15.14.1", "CHAR", "", "66", "66", "66 67", "X")]
    [InlineData("15.15.1", "CHAR-NATIONAL", "", "66", "66", "66 67", "N")]
    [InlineData("15.17.1", "COS", "", "1", "1", "1 1", "R")]
    [InlineData("15.19.1", "DATE-OF-INTEGER", "", "1", "1", "1 2", "R")]
    [InlineData("15.20.1", "DATE-TO-YYYYMMDD", "", "850101", "850101 50 2000", "850101 50 2000 7", "R")]
    [InlineData("15.21.1", "DAY-OF-INTEGER", "", "1", "1", "1 2", "R")]
    [InlineData("15.22.1", "DAY-TO-YYYYDDD", "", "85001", "85001 50 2000", "85001 50 2000 7", "R")]
    [InlineData("15.23.1", "DISPLAY-OF", "", "N\"AB\"", "N\"AB\" \"?\"", "N\"AB\" \"?\" \"?\"", "X")]
    [InlineData("15.31.1", "EXP", "", "1", "1", "1 1", "R")]
    [InlineData("15.32.1", "EXP10", "", "1", "1", "1 1", "R")]
    [InlineData("15.33.1", "FACTORIAL", "", "3", "3", "3 3", "R")]
    [InlineData("15.38.1", "FRACTION-PART", "", "1.5", "1.5", "1.5 1.5", "R")]
    [InlineData("15.39.1", "HIGHEST-ALGEBRAIC", "", "W", "W", "W W", "R")]
    [InlineData("15.40.1", "INTEGER", "", "1.5", "1.5", "1.5 1.5", "R")]
    [InlineData("15.41.1", "INTEGER-OF-BOOLEAN", "", "B\"101\"", "B\"101\"", "B\"101\" B\"1\"", "R")]
    [InlineData("15.42.1", "INTEGER-OF-DATE", "", "20140101", "20140101", "20140101 1", "R")]
    [InlineData("15.43.1", "INTEGER-OF-DAY", "", "2014001", "2014001", "2014001 1", "R")]
    [InlineData("15.45.1", "INTEGER-PART", "", "1.5", "1.5", "1.5 1.5", "R")]
    [InlineData("15.47.1", "LOCALE-COMPARE", "\"A\"", "\"A\" \"B\"", "\"A\" \"B\" LA", "\"A\" \"B\" LA LA", "X")]
    [InlineData("15.48.1", "LOCALE-DATE", "", "\"20140101\"", "\"20140101\" LA", "\"20140101\" LA LA", "X")]
    [InlineData("15.49.1", "LOCALE-TIME", "", "\"120000\"", "\"120000\" LA", "\"120000\" LA LA", "X")]
    [InlineData("15.51.1", "LOG", "", "1", "1", "1 1", "R")]
    [InlineData("15.52.1", "LOG10", "", "100", "100", "100 10", "R")]
    [InlineData("15.54.1", "LOWEST-ALGEBRAIC", "", "W", "W", "W W", "R")]
    [InlineData("15.55.1", "MAX", "", "1", "1 2 3", null, "R")]
    [InlineData("15.56.1", "MEAN", "", "1", "1 2 3", null, "R")]
    [InlineData("15.57.1", "MEDIAN", "", "1", "1 2 3", null, "R")]
    [InlineData("15.58.1", "MIDRANGE", "", "1", "1 2 3", null, "R")]
    [InlineData("15.59.1", "MIN", "", "1", "1 2 3", null, "R")]
    [InlineData("15.60.1", "MOD", "11", "11 5", "11 5", "11 5 2", "R")]
    [InlineData("15.61.1", "NATIONAL-OF", "", "\"AB\"", "\"AB\" N\"?\"", "\"AB\" N\"?\" N\"?\"", "N")]
    [InlineData("15.62.1", "NUMVAL", "", "\"12\"", "\"12\"", "\"12\" \"3\"", "R")]
    [InlineData("15.63.1", "NUMVAL-C", "", "\"12\"", "\"12\" \"$\" ANYCASE", "\"12\" \"$\" \"$\"", "R")]
    [InlineData("15.65.1", "ORD", "", "\"A\"", "\"A\"", "\"A\" \"B\"", "R")]
    [InlineData("15.66.1", "ORD-MAX", "", "1", "1 2 3", null, "R")]
    [InlineData("15.67.1", "ORD-MIN", "", "1", "1 2 3", null, "R")]
    [InlineData("15.69.1", "PRESENT-VALUE", "1", "1 100", "1 100 100 100", null, "R")]
    [InlineData("15.71.1", "RANGE", "", "1", "1 2 3", null, "R")]
    [InlineData("15.72.1", "REM", "11", "11 5", "11 5", "11 5 2", "R")]
    [InlineData("15.73.1", "REVERSE", "", "\"AB\"", "\"AB\"", "\"AB\" \"C\"", "X")]
    [InlineData("15.76.1", "SIGN", "", "-1", "-1", "-1 2", "R")]
    [InlineData("15.77.1", "SIN", "", "1", "1", "1 1", "R")]
    [InlineData("15.78.1", "SQRT", "", "4", "4", "4 9", "R")]
    [InlineData("15.79.1", "STANDARD-COMPARE", "\"A\"", "\"A\" \"B\"", "\"A\" \"B\" OT 1", "\"A\" \"B\" OT 1 1", "X")]
    [InlineData("15.82.1", "TAN", "", "1", "1", "1 1", "R")]
    [InlineData("15.83.1", "TEST-DATE-YYYYMMDD", "", "20140101", "20140101", "20140101 1", "R")]
    [InlineData("15.84.1", "TEST-DAY-YYYYDDD", "", "2014001", "2014001", "2014001 1", "R")]
    [InlineData("15.86.1", "TEST-NUMVAL", "", "\"12\"", "\"12\"", "\"12\" \"3\"", "R")]
    [InlineData("15.87.1", "TEST-NUMVAL-C", "", "\"12\"", "\"12\" \"$\" ANYCASE", "\"12\" \"$\" \"$\"", "R")]
    [InlineData("15.88.1", "TEST-NUMVAL-F", "", "\"12\"", "\"12\"", "\"12\" \"3\"", "R")]
    [InlineData("15.93.1", "YEAR-TO-YYYY", "", "4", "4 50 2000", "4 50 2000 1", "R")]
    public void ArgumentCount_IsTheOneTheGeneralFormatPrints(
        string clause, string function, string tooFew, string fewest, string most, string? tooMany, string receiver)
    {
        // The printed forms compile, so neither refusal below is about anything but the count.
        var (ok, errors, _) = EditionHarness.CompileFull(
            Program(Move(function, $" ({fewest})", receiver), Move(function, $" ({most})", receiver)), 2014);
        Assert.True(ok, $"§2014:{clause}: {string.Join("\n", errors)}");

        // One argument too few: the shorter list and, where that list is empty, the name with no list at all.
        AssertRefused(clause, function, $" ({tooFew})", receiver);
        if (tooFew.Length == 0) AssertRefused(clause, function, "", receiver);
        if (tooMany is not null) AssertRefused(clause, function, $" ({tooMany})", receiver);
    }

    /// <summary>The bracketed stack and the last bracket of §2014:15.63.1 and §2014:15.87.1, <c>( argument-1 [ LOCALE [ locale-name-1 ] |
    /// argument-2 ] [ ANYCASE ] )</c>: one member of the stack at most is written, and ANYCASE is written once, last.</summary>
    [Theory]
    [InlineData("15.63.1", "NUMVAL-C")]
    [InlineData("15.87.1", "TEST-NUMVAL-C")]
    public void NumvalCPhrases_AreWrittenOnceAndInTheOrderTheFormatPrints(string clause, string function)
    {
        string[] printed = ["LOCALE", "LOCALE LA", "ANYCASE", "LOCALE ANYCASE", "LOCALE LA ANYCASE"];
        var (ok, errors, _) = EditionHarness.CompileFull(
            Program([.. printed.Select(phrases => Move(function, $" (\"12\" {phrases})", "R"))]), 2014);
        Assert.True(ok, $"§2014:{clause}: {string.Join("\n", errors)}");

        foreach (string misplaced in (string[])["\"$\" LOCALE LA", "LOCALE LA \"$\"", "ANYCASE \"$\"", "ANYCASE ANYCASE"])
            AssertRefused(clause, function, $" (\"12\" {misplaced})", "R");
    }

    private static void AssertRefused(string clause, string function, string list, string receiver)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program(Move(function, list, receiver)), 2014);
        Assert.False(ok, $"§2014:{clause} does not print FUNCTION {function}{list}");
        string only = Assert.Single(errors, e => !string.IsNullOrWhiteSpace(e));
        Assert.Contains("COBOL1504", only, StringComparison.Ordinal);
    }

    private static string Move(string function, string list, string receiver) =>
        $"MOVE FUNCTION {function}{list} TO {receiver}.";

    private static string Program(params string[] statements) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ARGC14.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            LOCALE LA IS "en-US"
            ORDER TABLE OT IS "ISO14651_2010_TABLE1".
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R PIC S9(9)V9(4).
        01 W PIC 99.
        01 X PIC X(40).
        01 N PIC N(40).
        01 B PIC 1(8) USAGE BIT.
        PROCEDURE DIVISION.
        MAIN-P.
            {string.Join("\n    ", statements)}
            STOP RUN.
        """;
}
