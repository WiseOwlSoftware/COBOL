// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ <c>--permissive</c> ACCEPTS AN OPERAND ONLY WHERE THE PROGRAM CAN READ IT. The migration mode turns the refusal of an operand of the
/// wrong class into a warning and coerces it: digits at a numeric position, characters at a character position. A boolean operand holds
/// neither digits nor an order (ISO §2023:8.8.4.2.2 Format 2 compares it for equality alone, and §2023:15.59.3 AR1, §2023:15.63.3 AR1,
/// §2023:15.71.3 AR1 and §2023:15.72.3 AR1 exclude it), a figurative constant other than ZERO no number, an index-name no characters, and MAX
/// and MIN have no type for a number beside text (§2023:15.59.1). Each is an error in both modes, with no offer of the coercion.
/// </summary>
public sealed class UnreadableArgumentPermissiveTests
{
    private static string Program(string statement) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB6634U.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  BB PIC 1111 VALUE B"1010".
               01  BC PIC 1111 VALUE B"0110".
               01  BG GROUP-USAGE BIT.
                   05  BG1 PIC 1111 USAGE BIT VALUE B"1010".
               01  AA PIC XXX VALUE "123".
               01  N1 PIC 99 VALUE 12.
               01  R PIC 9999.
               01  TB.
                   05  TE PIC X OCCURS 3 INDEXED BY IX.
               PROCEDURE DIVISION.
               MAIN-P.
                   SET IX TO 1.
                   {statement}
                   STOP RUN.
        """;

    [Theory]
    [InlineData("COBOL1627", "MOVE FUNCTION ORD-MAX (BB B-AND BB, BC) TO R.")]
    [InlineData("COBOL1627", "MOVE FUNCTION ORD-MAX (BB, BC) TO R.")]
    [InlineData("COBOL1627", "MOVE FUNCTION ORD-MIN ((BB), BC) TO R.")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MAX (BB, BC).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MIN (B\"101\", BC).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MAX (BG).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION ABS (BB).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION SUM (N1, BB B-AND BC).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION SQRT (SPACE).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MOD (N1, ALL \"1\").")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MAX (AA, N1).")]
    [InlineData("COBOL1627", "DISPLAY FUNCTION MIN (N1, AA).")]
    [InlineData("COBOL1627", "MOVE FUNCTION ORD-MAX (N1, SPACE) TO R.")]
    [InlineData("COBOL0844", "COMPUTE R = BB + 1.")]
    public void AnOperandTheProgramCannotRead_IsRefusedInBothModes(string code, string statement)
    {
        foreach (int edition in (int[])[2002, 2014, 2023])
            foreach (bool permissive in (bool[])[false, true])
            {
                var (ok, errors, warnings) = EditionHarness.CompileFull(Program(statement), edition, permissive: permissive);
                Assert.False(ok, $"{statement} at {edition}, permissive {permissive}");
                EditionHarness.AssertHasDiagnostic(errors, code);
                Assert.DoesNotContain(errors.Concat(warnings), d => d.Code == code && d.Message.Contains("--permissive", StringComparison.Ordinal));
            }
    }

    /// <summary>An index-name is refused as an operand in strict mode (§2023:13.18.38.3 SR7), and as an argument without characters where the
    /// migration mode reads its occurrence number.</summary>
    [Theory]
    [InlineData(false, "COBOL1637")]
    [InlineData(true, "COBOL1627")]
    public void AnIndexNameAtACharacterPosition_IsRefusedInBothModes(bool permissive, string code)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(Program("DISPLAY FUNCTION REVERSE (IX)."), 2023, permissive: permissive);
        Assert.False(ok);
        EditionHarness.AssertHasDiagnostic(errors, code);
    }

    /// <summary>What the mode still accepts: characters read as digits, a number read as its text, a boolean item read as its characters.</summary>
    [Theory]
    [InlineData("DISPLAY FUNCTION ABS (AA).")]
    [InlineData("DISPLAY FUNCTION REVERSE (N1).")]
    [InlineData("DISPLAY FUNCTION REVERSE (BB).")]
    [InlineData("MOVE FUNCTION ORD-MAX (N1, AA) TO R.")]
    public void AnOperandTheProgramCanRead_IsCoercedUnderPermissive(string statement)
    {
        var (ok, _, warnings) = EditionHarness.CompileFull(Program(statement), 2023, permissive: true);
        Assert.True(ok, statement);
        Assert.Contains(warnings, w => w.Code == "COBOL1627" && w.Message.Contains("accepted under --permissive", StringComparison.Ordinal));
    }
}
