// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>A refusal of a function-identifier, an arithmetic or boolean expression or an address-identifier stands at the operand its rule is about,
/// not at the statement (kb/Work PB9225). Every statement here is written over lines so that the operand at fault begins one, and a place is
/// <c>code@line,column</c> within the statement.</summary>
public sealed class ExpressionOperandPositionTests
{
    /// <summary>A function to activate, which COBOL-85 has not.</summary>
    private const string Function =
        "IDENTIFICATION DIVISION.\nFUNCTION-ID. UF.\nDATA DIVISION.\nLINKAGE SECTION.\n01 F1 PIC 9(4).\n01 FR PIC 9(4).\n"
        + "PROCEDURE DIVISION USING F1 RETURNING FR.\nMOVE F1 TO FR.\nEND FUNCTION UF.\n";

    private const string Repository = "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\nFUNCTION UF.\n";

    private const string Items = "01 N PIC 9(4) VALUE 1.\n01 X PIC X(4) VALUE \"ABCD\".\n01 V PIC 9V9.\n01 TB.\n02 E PIC 9 OCCURS 5 INDEXED BY IX.\n";

    private const string Items2002 = "01 NA PIC N(4).\n01 B4 PIC 1(4).\n01 PP USAGE PROGRAM-POINTER.\n";

    private const string Items2014 = "01 FP USAGE FUNCTION-POINTER TO UF.\n";

    private static string Places(string statement, int edition)
    {
        string head = (edition >= 2002 ? Function : "") + "IDENTIFICATION DIVISION.\nPROGRAM-ID. T.\n" + (edition >= 2002 ? Repository : "")
            + "DATA DIVISION.\nWORKING-STORAGE SECTION.\n" + Items + (edition >= 2002 ? Items2002 : "") + (edition >= 2014 ? Items2014 : "")
            + "PROCEDURE DIVISION.\nP1.\n";
        int before = head.Count(c => c == '\n');
        var (_, errors, _) = EditionHarness.CompileFull(head + statement + ".\nSTOP RUN.\nP2.\nCONTINUE.\nEND PROGRAM T.\n", edition,
            format: InitialReferenceFormat.Free);
        return string.Join(" ", errors.Select(e => Regex.Match(e.ToString(), @"\((\d+),(\d+)\): \w+ (COBOL\d+): ") is { Success: true } m
            ? $"{m.Groups[3].Value}@{int.Parse(m.Groups[1].Value, CultureInfo.InvariantCulture) - before},{m.Groups[2].Value}" : e.ToString()));
    }

    /// <summary>A rule about an argument stands at the argument; one between two arguments at the one that breaks it; one of a phrase at the
    /// phrase or at the name it takes.</summary>
    [Theory]
    [InlineData("MOVE FUNCTION REVERSE(\nN) TO X", "COBOL1627@2,1")]                                      // the class of argument-1
    [InlineData("COMPUTE N = FUNCTION MOD(N\nX)", "COBOL1627@2,1")]                                       // the class of argument-2
    [InlineData("COMPUTE N = FUNCTION MAX(N\nX)", "COBOL1627@2,1")]                                       // one class for all of them
    [InlineData("MOVE FUNCTION CONCAT(\nX NA) TO X", "COBOL1627@2,1")]                                    // one usage for all of them
    [InlineData("MOVE FUNCTION CONCAT(X\nV) TO X", "COBOL1627@2,1")]
    [InlineData("COMPUTE N = FUNCTION LENGTH(\nN + 1)", "COBOL1627@2,1")]
    [InlineData("COMPUTE N = FUNCTION HIGHEST-ALGEBRAIC(\nX)", "COBOL1516@2,1")]
    [InlineData("COMPUTE N = FUNCTION INTEGER-OF-FORMATTED-DATE(\nX X)", "COBOL1517@2,1")]                // the format is a literal
    [InlineData("COMPUTE N = FUNCTION INTEGER-OF-FORMATTED-DATE(\n\"hh:mm:ss\" X)", "COBOL1631@2,1")]     // of a kind the function admits
    [InlineData("MOVE FUNCTION FORMATTED-TIME(\"hh:mm:ss\" N\n5) TO X", "COBOL1633@2,1")]                 // an offset beside a local time
    [InlineData("MOVE FUNCTION DISPLAY-OF(NA\nN\"A\") TO X", "COBOL1546@2,1")]
    [InlineData("MOVE FUNCTION BASECONVERT(\"1\"\n1 10) TO X", "COBOL1642@2,1")]
    [InlineData("COMPUTE N = FUNCTION NUMVAL-C(X\n\"1\")", "COBOL1627@2,1")]
    [InlineData("COMPUTE N = FUNCTION NUMVAL-C(X LOCALE\nNOPE)", "COBOL1664@2,1")]
    [InlineData("MOVE FUNCTION UPPER-CASE(X LOCALE\nNOPE) TO X", "COBOL1664@2,1")]
    [InlineData("MOVE FUNCTION LOCALE-DATE(X\nNOPE) TO X", "COBOL1664@2,1")]
    [InlineData("MOVE FUNCTION TRIM(X LEADING\nTRAILING) TO X", "COBOL1504@2,1")]
    [InlineData("MOVE FUNCTION SUBSTITUTE(\nFIRST X \"A\" \"B\") TO X", "COBOL1504@2,1")]
    [InlineData("MOVE FUNCTION CONVERT(X\nANUM BYTE) TO X", "COBOL1514@2,1")]
    [InlineData("MOVE FUNCTION MODULE-NAME(\nNESTED) TO X", "COBOL1515@2,1")]
    [InlineData("MOVE FUNCTION EXCEPTION-FILE(\nX) TO X", "COBOL1574@2,1")]
    [InlineData("MOVE FUNCTION UF(\nX) TO N", "COBOL2470@2,1")]                                           // a user-defined function's
    [InlineData("MOVE FUNCTION UF(\nOMITTED) TO N", "COBOL2238@2,1")]
    public void ARuleAboutAnArgument_StandsAtTheArgument(string statement, string expected) =>
        Assert.Equal(expected, Places(statement, 2023));

    /// <summary>A rule about the list of arguments stands at the function-identifier, and one about the name at the name.</summary>
    [Theory]
    [InlineData("MOVE\nFUNCTION REVERSE(X X) TO X", "COBOL1504@2,1")]
    [InlineData("MOVE\nFUNCTION UF TO N", "COBOL1506@2,1")]
    [InlineData("MOVE FUNCTION\nNOSUCH TO X", "COBOL1501@2,1")]
    [InlineData("MOVE FUNCTION\nX (1) TO N", "COBOL9510@2,1")]
    [InlineData("MOVE FUNCTION\nFP TO N", "COBOL2234@2,1")]
    public void ARuleAboutTheFunction_StandsAtTheFunction(string statement, string expected) =>
        Assert.Equal(expected, Places(statement, 2023));

    /// <summary>A rule about an operand of an expression, or about what an address-identifier names, stands at that operand.</summary>
    [Theory]
    [InlineData("COMPUTE N = 1 + (2 *\nX)", "COBOL0844@2,1")]
    [InlineData("COMPUTE N = 1 +\nIX", "COBOL1637@2,1")]
    [InlineData("COMPUTE B4 = B4 B-OR (\nALL B\"1\" B-SHIFT-L 1)", "COBOL1511@2,1")]                      // the first operand of a shift
    [InlineData("COMPUTE B4 = B4 B-SHIFT-L\nV", "COBOL2513@2,1")]                                         // its second
    [InlineData("COMPUTE B4 = ALL B\"1\" B-OR\nALL B\"0\"", "COBOL1511@2,1")]                             // the second ALL literal is one too many
    [InlineData("IF N = 1 AND\nB4 CONTINUE END-IF", "COBOL1511@2,1")]
    [InlineData("SET PP TO ADDRESS OF PROGRAM\nN", "COBOL2157@2,1")]
    [InlineData("SET PP TO ADDRESS OF PROGRAM\nB\"1\"", "COBOL2157@2,1")]
    [InlineData("SET FP TO ADDRESS OF FUNCTION\nN", "COBOL1960@2,1")]
    [InlineData("GO TO P1 P2 DEPENDING ON\nX", "COBOL2324@2,1")]
    public void ARuleAboutAnOperand_StandsAtTheOperand(string statement, string expected) =>
        Assert.Equal(expected, Places(statement, 2023));

    /// <summary>The place is the source's, whatever the edition.</summary>
    [Theory]
    [InlineData("MOVE FUNCTION REVERSE(\nN) TO X", "COBOL1627@2,1")]
    [InlineData("COMPUTE N = 1 + (2 *\nX)", "COBOL0844@2,1")]
    [InlineData("COMPUTE N = 1 +\nIX", "COBOL1637@2,1")]
    [InlineData("GO TO P1 P2 DEPENDING ON\nX", "COBOL2324@2,1")]
    [InlineData("MOVE FUNCTION\nNOSUCH TO X", "COBOL1501@2,1")]
    public void ThePlaceIsTheSameInEveryEdition(string statement, string expected)
    {
        foreach (int edition in EditionHarness.Editions) Assert.Equal($"{edition} {expected}", $"{edition} {Places(statement, edition)}");
    }

    /// <summary>Two operands that break one rule are two mistakes, and each has its message; one operand has one, however often it is read.</summary>
    [Theory]
    [InlineData("COMPUTE N = FUNCTION ABS(\nX) + FUNCTION ABS(\nX)", "COBOL1627@2,1 COBOL1627@3,1")]
    [InlineData("COMPUTE N = 1 +\nX +\nX", "COBOL0844@2,1 COBOL0844@3,1")]
    [InlineData("COMPUTE N V = FUNCTION ABS(\nX)", "COBOL1627@2,1")]
    [InlineData("IF FUNCTION ABS(\nX) = 1 OR 2 OR 3 CONTINUE END-IF", "COBOL1627@2,1")]
    public void EachFaultHasOneMessage(string statement, string expected) => Assert.Equal(expected, Places(statement, 2023));
}
