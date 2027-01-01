// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ISO §2023:8.7.1 — the arithmetic operators "shall be preceded by a space and followed by a space except that no space is
/// required between a left parenthesis and a unary operator or between a unary operator and a left parenthesis".
/// The corpus entries <c>conformance:cases/_unassigned/pb2017-*</c> pin the refusals by code; these facts pin what a
/// <c>.err</c> substring cannot — HOW MANY diagnostics, WHICH ones are absent, and the directive lane.
/// </summary>
public sealed class OperatorSpacingDiagnosticTests
{
    private static string Program(string statement, bool decimalComma = false) =>
        "       IDENTIFICATION DIVISION.\n"
        + "       PROGRAM-ID. PB2017F.\n"
        + (decimalComma
            ? "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n           DECIMAL-POINT IS COMMA.\n"
            : "")
        + "       DATA DIVISION.\n"
        + "       WORKING-STORAGE SECTION.\n"
        + "       01 R PIC S9(4)V99.\n"
        + "       01 A PIC S9(4) VALUE -1.\n"
        + "       01 X PIC X(10) VALUE \"ABCDEFGHIJ\".\n"
        + "       01 Y PIC X(10).\n"
        + "       PROCEDURE DIVISION.\n"
        + "       MAIN.\n"
        + $"           {statement}\n"
        + "           STOP RUN.\n";

    [Theory] // every edition, each citing its own clause: §2002:8.7.1, §2014:8.7.1, §2023:8.7.1, and at COBOL-85 §1985:VI.6.2.2
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void UnspacedBinaryOperator_IsOneDiagnostic_AtEveryEdition(int edition)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program("COMPUTE R = 2*3."), EditionHarness.Strict(edition));
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Equal("COBOL2993", error.Code);
        Assert.Contains(edition == 85 ? "§1985:VI.6.2.2" : $"§{edition}:8.7.1", error.ToString());
        Assert.Contains("(11,", error.ToString());  // sited at the operator's own line
    }

    [Fact] // the misleading advice: under DECIMAL-POINT IS COMMA the comma of *,1 is the literal's decimal
           // point — the rule broken is the * 's, and "write a space after the comma" would compute 1 times 1, not 0,1
    public void CommaDecimalPointAfterAnOperator_IsTheOperatorsViolation_NotAMissingSeparator()
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program("COMPUTE R = 1 *,1.", decimalComma: true), EditionHarness.Strict(2023));
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Equal("COBOL2993", error.Code);
        Assert.NotEqual("COBOL2631", error.Code);
        Assert.Contains("write a space after it", error.Message);
    }

    [Theory] // a reference modifier's unary operator: its colon is a separator (§2023:8.3.5 SR7) but not the
             // space §2023:8.7.1 requires, and its left parenthesis exempts only the side of the operator it touches
    [InlineData("MOVE X(1:-(A)) TO Y.", "preceded", "write a space before it")]
    [InlineData("MOVE X(-A:1) TO Y.", "followed", "write a space after it")]
    [InlineData("MOVE X(1:-A) TO Y.", "preceded or followed", "write a space on both sides of it")]
    public void UnaryOperatorInAReferenceModifier_IsOneDiagnostic(string statement, string side, string fix)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program(statement), EditionHarness.Strict(2023));
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Equal("COBOL2993", error.Code);
        Assert.Contains($"unary arithmetic operator '-' is not immediately {side} by", error.Message);
        Assert.Contains(fix, error.ToString());
    }

    [Theory] // the conforming spellings of the same reference modifiers
    [InlineData("MOVE X(1: -(A)) TO Y.")]
    [InlineData("MOVE X(- A:1) TO Y.")]
    [InlineData("MOVE X(-(A):1) TO Y.")]
    [InlineData("MOVE X(1: - A) TO Y.")]
    public void ConformingReferenceModifierUnarySpellings_Compile(string statement)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program(statement), 2023);
        Assert.True(ok, string.Join("; ", errors));
    }

    [Theory] // the conforming spellings the diagnostic's advice leads to
    [InlineData("COMPUTE R = 1 * ,1.")]       // the comma begins the literal ,1 = 0,1
    [InlineData("COMPUTE R = 1 *, 1.")]       // a comma followed by a space is a separator usable where the space is (§2023:8.3.5 SR2)
    [InlineData("COMPUTE R = 1,5 * 2.")]
    [InlineData("COMPUTE R = (1 + ,5) * 2.")]
    public void ConformingCommaSpellings_Compile(string statement)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program(statement, decimalComma: true), 2023);
        Assert.True(ok, string.Join("; ", errors));
    }

    [Fact] // a compiler-directive operand is lexed apart from the unit: its arithmetic is held to §2023:8.7.1 too
    public void DirectiveOperand_IsHeldToTheSameRule()
    {
        const string unit = "       IDENTIFICATION DIVISION.\n"
            + "       PROGRAM-ID. PB2017D.\n"
            + "       PROCEDURE DIVISION.\n"
            + "       MAIN.\n"
            + "           STOP RUN.\n";
        var (okBad, errorsBad, _) = EditionHarness.CompileFull("       >>DEFINE X AS 2*3\n" + unit, 2023);
        Assert.False(okBad);
        Assert.Single(errorsBad, e => e.Code == "COBOL2993" && e.Message.Contains("§2023:8.7.1"));
        var (okGood, errorsGood, _) = EditionHarness.CompileFull("       >>DEFINE X AS 2 * 3\n" + unit, 2023);
        Assert.True(okGood, string.Join("; ", errorsGood));
    }

    /// <summary>A token error recovery consumed is not a condition operator (kb/Work PB5453 lead). In <c>A = 1 AND NOT NOT 2</c>
    /// the abbreviated relation has no relational operator, refused COBOL5506 at the 2, and the recovery took the END-IF of a
    /// later line into the comparison-operator rule; COBOL7672 (§1985:VI.6.3.1.1) then judged END-IF as a relational operator
    /// with no space after it. The refusal is the parse's diagnostic alone.</summary>
    [Fact]
    public void ErrorRecoveredToken_IsNotJudgedAsAConditionOperator_At85()
    {
        const string src = "       IDENTIFICATION DIVISION.\n"
            + "       PROGRAM-ID. PB5453N.\n"
            + "       DATA DIVISION.\n"
            + "       WORKING-STORAGE SECTION.\n"
            + "       01 A PIC 9 VALUE 1.\n"
            + "       PROCEDURE DIVISION.\n"
            + "       P0.\n"
            + "           IF A = 1 AND NOT NOT 2\n"
            + "               DISPLAY \"T\"\n"
            + "           END-IF.\n"
            + "           STOP RUN.\n";
        var (ok, errors, _) = EditionHarness.CompileFull(src, 85);
        Assert.False(ok);
        Assert.Contains(errors, e => e.Code == "COBOL5506");
        Assert.DoesNotContain(errors, e => e.Code == "COBOL7672");
    }
}
