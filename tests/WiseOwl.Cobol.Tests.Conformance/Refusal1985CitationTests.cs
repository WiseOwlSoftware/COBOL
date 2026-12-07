// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A REFUSAL AT <c>--std 85</c> SPEAKS 1985 (kb/Work PB6851). Each program below is illegal at 85 and was already refused;
/// the refusal named 2023's rule, 2023's rule number or a construct 1985 lacks. The 2023 controls pin that the 2023 wording is
/// unchanged. Citations checked with <c>scripts/spec/cite.py --check</c>: §1985:VI.6.2.1 p2 ("Those identifiers and literals
/// appearing in an arithmetic expression must represent either numeric elementary items or numeric literals"),
/// §1985:VI.6.25.3 SR6 ("it must be described as an integer without the symbol 'P' in its PICTURE character-string"),
/// §1985:VI.6.18.4 GR6 ("each properly matched occurrence of literal-1 is tallied (format 1) or replaced by literal-3 (format 2)").
/// </summary>
public sealed class Refusal1985CitationTests
{
    private static string Program(string ws, string body) => $"""
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFUSAL1985.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
{ws}
       PROCEDURE DIVISION.
       MAIN.
{body}
           STOP RUN.
""";

    private static string Joined(string ws, string body, int edition) =>
        string.Join("\n", EditionHarness.GetDiagnostics(Program(ws, body), edition));

    [Theory]
    [InlineData("\"5\"")]
    [InlineData("SPACE")]
    [InlineData("ALL \"1\"")]
    public void ComputeOfASoleNonNumericLiteral_At85_IsANonNumericArithmeticOperand(string rhs)
    {
        string d = Joined("       01 A PIC S9(3).", $"           COMPUTE A = {rhs}.", 85);
        Assert.Contains("COBOL0844", d);
        Assert.Contains("§1985:VI.6.2.1", d);
        Assert.DoesNotContain("boolean", d);
        Assert.DoesNotContain("§2023", d);
    }

    [Fact]
    public void ComputeOfASoleNonNumericLiteral_At2023_KeepsItsBooleanWording()
    {
        string d = Joined("       01 A PIC S9(3).", "           COMPUTE A = \"5\".", 2023);
        Assert.Contains("COBOL1511", d);
        Assert.Contains("is not a valid boolean operand", d);
    }

    private const string StringWs = "       01 DV PIC 9V9.\n       01 X PIC X(5).\n       01 R PIC X(10).";
    private const string StringBody = "           STRING X DELIMITED BY DV INTO R.";

    [Fact]
    public void StringDelimiterNotInteger_At85_NamesSr6NotSr8()
    {
        string d = Joined(StringWs, StringBody, 85);
        Assert.Contains("COBOL1651", d);
        Assert.Contains("SR6 requires an integer (§1985:VI.6.25.3 SR6)", d);
        Assert.DoesNotContain("SR8", d);
    }

    [Fact]
    public void StringDelimiterNotInteger_At2023_StillNamesSr8()
    {
        string d = Joined(StringWs, StringBody, 2023);
        Assert.Contains("SR8 requires an integer (ISO §2023:14.9.43.3 SR8)", d);
    }

    [Theory]
    [InlineData("REPLACING ALL \"A\" BY \"B\"", "REPLACES characters in it (§1985:VI.6.18.4 GR6)")]
    [InlineData("CONVERTING \"A\" TO \"B\"", "CONVERTS it (§1985:VI.6.18.4 GR18)")]
    public void InspectOfAFunctionIdentifier_At85_CitesTheInspectRuleOf1985AndSpellsTheFunction(string phrase, string expected)
    {
        string d = Joined("       01 X PIC X(10).", $"           INSPECT FUNCTION WHEN-COMPILED {phrase}.", 85);
        Assert.Contains("COBOL1632", d);
        Assert.Contains("'FUNCTION WHEN-COMPILED'", d);
        Assert.Contains(expected, d);
        Assert.DoesNotContain("§2023", d);
    }

    [Fact]
    public void InspectOfAFunctionIdentifier_At2023_KeepsItsOwnWording()
    {
        string d = Joined("       01 X PIC X(10).", "           INSPECT FUNCTION WHEN-COMPILED REPLACING ALL \"A\" BY \"B\".", 2023);
        Assert.Contains("'FUNCTION WHEN-COMPILED'", d);
        Assert.Contains("(ISO §2023:14.9.22.2 Format 2/3, §2023:14.9.22.4 GR7)", d);
    }

    [Fact]
    public void StringOfANationalLiteral_At85_IsRefusedAsTheNationalLiteralNotAClassMix()
    {
        string d = Joined("       01 R PIC X(10).", "           STRING N\"AB\" DELIMITED BY SIZE INTO R.", 85);
        Assert.Contains("the national literal N\"...\" requires COBOL-2002", d);
        Assert.DoesNotContain("COBOL2306", d);
    }

    [Fact]
    public void StringOfANationalLiteral_At2023_KeepsTheClassMix()
    {
        string d = Joined("       01 R PIC X(10).", "           STRING N\"AB\" DELIMITED BY SIZE INTO R.", 2023);
        Assert.Contains("COBOL2306", d);
        Assert.Contains("§2023:14.9.43.3 SR1", d);
    }

    [Fact]
    public void SignConditionOfANonNumericLiteral_At85_CitesTheSignConditionOf1985()
    {
        string d = Joined("       01 A PIC S9(3).", "           IF \"AB\" IS POSITIVE DISPLAY \"X\" END-IF.", 85);
        Assert.Contains("§1985:VI.6.3.1.5", d);
        Assert.DoesNotContain("§2023", d);
    }
}
