// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A REFUSAL AT <c>--std 85</c> SPEAKS 1985. Each program below is illegal at 85 and was already refused;
/// the refusal named 2023's rule, 2023's rule number or a construct 1985 lacks. The 2023 controls pin that the 2023 wording is
/// unchanged. Citations checked with <c>scripts/spec/cite.py --check</c>: §1985:VI.6.2.1 p2 ("Those identifiers and literals
/// appearing in an arithmetic expression must represent either numeric elementary items or numeric literals"),
/// §1985:VI.6.25.3 SR6 ("it must be described as an integer without the symbol 'P' in its PICTURE character-string"),
/// §1985:VI.6.18.4 GR6 ("each properly matched occurrence of literal-1 is tallied (format 1) or replaced by literal-3 (format 2)").
/// <para>The same refusals at <c>--std 2002</c> and <c>--std 2014</c> cite that edition's own rule, never the §2023 clause:
/// §2002:14.8.39.2 SR7 and §2014:14.9.39.2 SR8 ("it shall be described as an integer without the symbol 'P'
/// in its picture character-string"), §2002:14.8.21.3 GR19 and §2014:14.9.21.3 GR20 ("A format 4 INSPECT statement is
/// interpreted and executed as though a format 2"), §2002:14.8.21.3 GR6 and §2014:14.9.21.3 GR7, §2002:8.8.4.1.6 ("determines
/// whether or not the algebraic value of an arithmetic expression") and §2014:8.8.4.1.6.2 SR1 ("Arithmetic-expression-1 shall
/// be any single numeric data item").</para>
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

    /// <summary>A boolean item A (refused at 85 as boolean data, COBOL0900) beside a numeric N.</summary>
    private const string BoolWs = "       01 A PIC 1(4).\n       01 N PIC 9(4).";

    private static string Joined(string ws, string body, int edition) =>
        string.Join("\n", EditionHarness.GetDiagnostics(Program(ws, body), edition));

    [Theory]
    [InlineData("\"5\"")]
    [InlineData("SPACE")]
    [InlineData("ALL \"1\"")]
    [InlineData("(\"5\")")]
    [InlineData("((SPACE))")]
    public void ComputeOfASoleNonNumericLiteral_At85_IsANonNumericArithmeticOperand(string rhs)
    {
        string d = Joined("       01 A PIC S9(3).", $"           COMPUTE A = {rhs}.", 85);
        Assert.Contains("COBOL0844", d);
        Assert.Contains("§1985:VI.6.2.1", d);
        Assert.DoesNotContain("boolean", d);
        Assert.DoesNotContain("§2023", d);
    }

    /// <summary>An alphanumeric literal is an operand of neither expression a COMPUTE takes from COBOL-2002 on (§2023:8.8.1.1, §2023:8.8.2), and the
    /// receiver is numeric, so the statement is Format 1 and its operand is the fault.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.8.1")]
    [InlineData(2014, "ISO §2014:8.8.1")]
    [InlineData(2023, "ISO §2023:8.8.1.1")]
    public void ComputeOfASoleNonNumericLiteral_From2002_IsANonNumericArithmeticOperand(int edition, string citation)
    {
        foreach (string phrase in new[] { "", " ON SIZE ERROR DISPLAY \"SE\"", " NOT ON SIZE ERROR DISPLAY \"NSE\"" })
        {
            string d = Joined("       01 A PIC S9(3).", $"           COMPUTE A = \"5\"{phrase}.", edition);
            Assert.Contains("COBOL0844", d);
            Assert.Contains(citation, d);
            Assert.DoesNotContain("boolean", d);
        }
    }

    /// <summary>The SIZE ERROR phrases are legal brackets of a Format 1 COMPUTE, and below COBOL-2002 a sole
    /// nonnumeric literal is a Format 1 operand (no Format 2 exists, §2002:14.8.7.1), so the refusal is the operand's.</summary>
    [Theory]
    [InlineData("\"5\"", "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData("\"5\"", "NOT ON SIZE ERROR DISPLAY \"NSE\".")]
    [InlineData("SPACE", "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData("HIGH-VALUE", "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData("QUOTE", "NOT ON SIZE ERROR DISPLAY \"NSE\".")]
    [InlineData("ALL \"1\"", "ON SIZE ERROR DISPLAY \"SE\".")]
    public void ComputeOfASoleNonNumericLiteralWithASizeErrorPhrase_At85_IsANonNumericArithmeticOperand(string rhs, string phrase)
    {
        string d = Joined("       01 A PIC S9(3).", $"           COMPUTE A = {rhs} {phrase}", 85);
        Assert.Contains("COBOL0844", d);
        Assert.Contains("§1985:VI.6.2.1", d);
        Assert.DoesNotContain("COBOL2269", d);
        Assert.DoesNotContain("boolean", d);
        Assert.DoesNotContain("§2023", d);
    }

    /// <summary>COBOL-2002 introduced Format 2 (§2002:14.8.7 p1: "assigns to one or more data items the
    /// value of an arithmetic or boolean expression"), so from 2002 a sole boolean literal is a Format 2 right side that
    /// owns no SIZE ERROR phrase: the boundary of <c>ComputeFormats.PrintsBooleanFormat</c> is 2002, not 2014 or 2023.</summary>
    [Theory]
    [InlineData(2002, "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData(2014, "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData(2023, "ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData(2023, "NOT ON SIZE ERROR DISPLAY \"NSE\".")]
    public void ComputeOfASoleBooleanLiteralWithASizeErrorPhrase_From2002_IsRefusedForThePhrase(int edition, string phrase)
    {
        string d = Joined("       01 A PIC 1(4).", $"           COMPUTE A = B\"1010\" {phrase}", edition);
        Assert.Contains("COBOL2269", d);
        Assert.Contains("this COMPUTE statement specifies a boolean-expression", d);
        Assert.DoesNotContain("COBOL0844", d);
    }

    /// <summary>1985 has no boolean operator, so a size-error phrase beside one is refused as the
    /// operator 1985 lacks (COBOL0900, as the same COMPUTE without the phrase is), never as a boolean-expression COMPUTE
    /// that owns no phrase (§1985:IV.2.1: "Clauses must be written in the sequence given in the general formats").</summary>
    [Theory]
    [InlineData("ON SIZE ERROR DISPLAY \"SE\".")]
    [InlineData("NOT ON SIZE ERROR DISPLAY \"NSE\".")]
    [InlineData(".")]
    public void ComputeWithABooleanOperatorAndASizeErrorPhrase_At85_IsRefusedForTheOperator(string tail)
    {
        string d = Joined("       01 A PIC 9(4).\n       01 X PIC 9(4).", $"           COMPUTE A = X B-AND \"1\" {tail}", 85);
        Assert.Contains("COBOL0900", d);
        Assert.Contains("boolean operators", d);
        Assert.DoesNotContain("COBOL2269", d);
        Assert.DoesNotContain("COBOL1511", d);
    }

    /// <summary>Below COBOL-2002 a COMPUTE whose right side writes a boolean operator is no Format 2
    /// (§1985:VI.6.8.2 prints one format, "COMPUTE identifier-1 ROUNDED = arithmetic-expression-1"), so the operator's introduction refusal, COBOL0900
    /// once per operator construct, is the whole answer: none of §2023:14.9.8's Format 2 rules (a non-boolean operand, the
    /// size-error phrase, ROUNDED, the receiver; COBOL1511) is asked of a format 1985 does not print.</summary>
    [Theory]
    [InlineData("A = X B-AND \"1\"", "")]
    [InlineData("A = X B-OR X", "")]
    [InlineData("A = X B-XOR \"1\"", "")]
    [InlineData("A = B-NOT X", "")]
    [InlineData("A ROUNDED = X B-AND \"1\"", "")]
    [InlineData("A = X B-AND \"1\"", " ON SIZE ERROR DISPLAY \"SE\"")]
    [InlineData("A = X B-OR X", " NOT ON SIZE ERROR DISPLAY \"NSE\"")]
    [InlineData("A = X B-XOR \"1\"", " ON SIZE ERROR DISPLAY \"SE\" NOT ON SIZE ERROR DISPLAY \"NSE\" END-COMPUTE")]
    [InlineData("A = B-NOT X", " ON SIZE ERROR DISPLAY \"SE\"")]
    [InlineData("A ROUNDED = X B-AND \"1\"", " ON SIZE ERROR DISPLAY \"SE\"")]
    public void ComputeWithABooleanOperator_At85_IsRefusedOnlyForTheOperator(string compute, string phrases)
    {
        var d = EditionHarness.GetDiagnostics(
            Program("       01 A PIC 9(4).\n       01 X PIC 9(4).", $"           COMPUTE {compute}\n              {phrases}."), 85);
        Assert.Single(d, l => l.Code == "COBOL0900");
        Assert.Contains(d, l => l.Message.Contains("the boolean operators (B-AND/B-OR/B-XOR/B-NOT)"));
        Assert.DoesNotContain(d, l => l.Code == "COBOL1511" || l.Message.Contains("Format 2"));
    }

    /// <summary>A boolean literal operand beside a boolean operator at 85: COBOL0900 for the operator and for the literal
    /// ("Every literal belongs to one of two types: nonnumeric or numeric", §1985:IV.4.2.2.2), and no Format 2 rule.</summary>
    [Fact]
    public void ComputeWithABooleanOperatorAndABooleanLiteral_At85_IsRefusedForBothConstructsOnly()
    {
        string d = Joined("       01 A PIC 9(4).\n       01 X PIC 9(4).",
            "           COMPUTE A = X B-AND B\"1\" ON SIZE ERROR DISPLAY \"SE\".", 85);
        Assert.Contains("the boolean operators (B-AND/B-OR/B-XOR/B-NOT)", d);
        Assert.Contains("the boolean literal B\"1\"", d);
        Assert.DoesNotContain("COBOL1511", d);
    }

    /// <summary>Below COBOL-2002 a boolean receiver or a sole boolean operand is not re-routed to a Format 2
    /// the edition lacks, and the compiler does not crash (exit 70) on it. The boolean item is refused where it is declared,
    /// by its gate alone (COBOL0900, boolean data): COBOL-85 has no picture symbol 1 (§1985:VI.5.9.3 SR2), so the item is a
    /// refused description with no category, and §1985:VI.6.8.3 SR1 ("Identifier-1 must reference either an elementary
    /// numeric item or an elementary numeric edited item") has no subject to judge. A right side
    /// that 1985 refuses on its own (a nonnumeric literal or figurative in an arithmetic expression, §1985:VI.6.2.1 p2:
    /// "must represent either numeric elementary items or numeric literals") and a boolean function (the 2002 function it
    /// is) are still refused by 1985's own rule, which <paramref name="cite"/> names; an empty <paramref name="cite"/> is the
    /// gate alone.</summary>
    [Theory]
    [InlineData("       01 A PIC 1(4).\n       01 X PIC 1(4).", "A = X", "")]
    [InlineData("       01 A PIC 1(4).\n       01 X PIC 1(4).", "A = X ON SIZE ERROR DISPLAY \"SE\"", "")]
    [InlineData("       01 A PIC 1(4).\n       01 X PIC 1(4).", "A = 1 + 2 NOT ON SIZE ERROR DISPLAY \"N\"", "")]
    [InlineData("       01 A PIC 9(4).", "A = FUNCTION BOOLEAN-OF-INTEGER(5, 8)", "§1985:VI.6.2.1")]
    [InlineData("       01 A PIC 9(4).", "A = FUNCTION BOOLEAN-OF-INTEGER(5, 8) ON SIZE ERROR DISPLAY \"SE\"", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A = \"5\"", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A = ZERO", "")]
    [InlineData(BoolWs, "A = B\"1\"", "")]
    [InlineData(BoolWs, "A = SPACE ON SIZE ERROR DISPLAY \"SE\"", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A = ALL \"1\"", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A = 5", "")]
    [InlineData(BoolWs, "A = N", "")]
    [InlineData(BoolWs, "A = (\"5\")", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A = (ZERO)", "")]
    [InlineData(BoolWs, "A = (N)", "")]
    [InlineData(BoolWs, "A N = \"5\" ON SIZE ERROR DISPLAY \"SE\"", "§1985:VI.6.2.1")]
    [InlineData(BoolWs, "A N = ZERO", "")]
    [InlineData(BoolWs, "N A = B\"1\"", "")]
    public void ComputeWithABooleanReceiverOrOperand_At85_IsNotFormat2(string ws, string compute, string cite)
    {
        var diags = EditionHarness.GetDiagnostics(Program(ws, $"           COMPUTE {compute}."), 85);
        string d = string.Join("\n", diags);
        if (cite.Length == 0)
            Assert.All(diags, x => Assert.Equal("COBOL0900", x.Code));
        else
            Assert.Contains(cite, d);
        Assert.NotEmpty(diags);
        Assert.DoesNotContain("COBOL1511", d);
        Assert.DoesNotContain("Format 2", d);
    }

    /// <summary>The 2023 control of the theories above: the same programs ARE Format 2 there and keep its refusals.</summary>
    [Theory]
    [InlineData("       01 A PIC 9(4).\n       01 X PIC 9(4).", "A = B-NOT X", "is not a boolean data item")]
    [InlineData("       01 A PIC 1(4).\n       01 X PIC 1(4).", "A ROUNDED = X B-AND B\"1\"", "ROUNDED may not be specified on a boolean COMPUTE")]
    [InlineData("       01 A PIC 1(4).\n       01 X PIC 1(4).", "A = X ON SIZE ERROR DISPLAY \"SE\"", "ON SIZE ERROR may not be specified on a boolean COMPUTE")]
    public void ComputeWithABooleanOperatorOrReceiver_At2023_KeepsItsFormat2Refusals(string ws, string compute, string expected)
    {
        string d = Joined(ws, $"           COMPUTE {compute}.", 2023);
        Assert.Contains("COBOL1511", d);
        Assert.Contains(expected, d);
        Assert.DoesNotContain("COBOL0900", d);
    }

    [Fact]
    public void ComputeWithABooleanOperatorAndASizeErrorPhrase_At2002_KeepsItsPhraseRefusal()
    {
        string d = Joined("       01 A PIC 9(4).\n       01 X PIC 9(4).",
            "           COMPUTE A = X B-AND \"1\" ON SIZE ERROR DISPLAY \"SE\".", 2002);
        Assert.Contains("COBOL2269", d);
        Assert.Contains("this COMPUTE statement specifies a boolean-expression", d);
    }

    /// <summary>Every legal 1985 COMPUTE right side with its size-error phrases compiles without a diagnostic.</summary>
    [Theory]
    [InlineData("ZERO")]
    [InlineData("ALL ZERO")]
    [InlineData("7")]
    [InlineData("- B")]
    [InlineData("B + 1")]
    public void LegalComputeFormsWithSizeErrorPhrases_At85_Compile(string rhs)
    {
        string d = Joined("       01 A PIC S9(3).\n       01 B PIC S9(3).",
            $"           COMPUTE A ROUNDED = {rhs}\n               ON SIZE ERROR DISPLAY \"SE\"\n               NOT ON SIZE ERROR DISPLAY \"NSE\"\n           END-COMPUTE.", 85);
        Assert.DoesNotContain("error", d, StringComparison.OrdinalIgnoreCase);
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

    [Theory]
    [InlineData(2002, "SR7 requires an integer (ISO §2002:14.8.39.2 SR7)")]
    [InlineData(2014, "SR8 requires an integer (ISO §2014:14.9.39.2 SR8)")]
    public void StringDelimiterNotInteger_At2002And2014_NamesThatEditionsRule(int edition, string expected)
    {
        string d = Joined(StringWs, StringBody, edition);
        Assert.Contains("COBOL1651", d);
        Assert.Contains(expected, d);
        Assert.DoesNotContain("§2023", d);
    }

    [Theory]
    [InlineData(2002, "REPLACING ALL \"A\" BY \"B\"", "REPLACES characters in it (ISO §2002:14.8.21.1 Format 2/3, §2002:14.8.21.3 GR6)")]
    [InlineData(2002, "CONVERTING \"A\" TO \"B\"", "CONVERTS it (ISO §2002:14.8.21.1 Format 4, which §2002:14.8.21.3 GR19 executes as a Format 2")]
    [InlineData(2014, "REPLACING ALL \"A\" BY \"B\"", "REPLACES characters in it (ISO §2014:14.9.21.1 Format 2/3, §2014:14.9.21.3 GR7)")]
    [InlineData(2014, "CONVERTING \"A\" TO \"B\"", "CONVERTS it (ISO §2014:14.9.21.1 Format 4, which §2014:14.9.21.3 GR20 executes as a Format 2")]
    public void InspectOfAFunctionIdentifier_At2002And2014_CitesThatEditionsInspectRule(int edition, string phrase, string expected)
    {
        string d = Joined("       01 X PIC X(10).", $"           INSPECT FUNCTION WHEN-COMPILED {phrase}.", edition);
        Assert.Contains("COBOL1632", d);
        Assert.Contains(expected, d);
        Assert.DoesNotContain("§2023:14.9.22", d);
    }

    [Theory]
    [InlineData(2002, "ISO §2002:8.8.4.1.6 admits only an arithmetic expression as a sign-condition operand")]
    [InlineData(2014, "ISO §2014:8.8.4.1.6.2 SR1 admits only a single numeric data item")]
    [InlineData(2023, "ISO §2023:8.8.4.7.3 SR1 admits only a single numeric data item")]
    public void SignConditionOfANonNumericLiteral_CitesThatEditionsSignCondition(int edition, string expected)
    {
        string d = Joined("       01 A PIC S9(3).", "           IF \"AB\" IS POSITIVE DISPLAY \"X\" END-IF.", edition);
        Assert.Contains(expected, d);
    }
}
