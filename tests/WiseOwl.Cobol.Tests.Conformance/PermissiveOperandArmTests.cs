// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>What <c>--permissive</c> does with an operand a rule refuses: a warning of the same code and a program that runs with the
/// operand's value, or the same error.</summary>
public sealed class PermissiveOperandArmTests
{
    /// <summary>SET of an integer data item (§2023:14.9.39.3 SR4, "index-name-2 shall be specified") and of an index data item (SR3,
    /// "arithmetic-expression-1 shall not be specified") from a number: the item holds the number.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void SetFromANumber_IsRefused_AndStoredUnderPermissive(int edition) => AssertDowngraded(edition, "COBOL2326", 2, """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PERMSET.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 99 VALUE 1.
        01 I USAGE INDEX.
        01 J USAGE INDEX.
        01 T.
           02 E PIC X OCCURS 9 TIMES INDEXED BY K.
        PROCEDURE DIVISION.
        MAIN-P.
            SET N TO 5.
            SET I TO 3.
            SET K TO 3.
            SET J TO K.
            IF I = J DISPLAY N " SAME" ELSE DISPLAY N " OTHER".
            STOP RUN.
        """, "05 SAME");

    /// <summary>CALL … BY VALUE with an alphanumeric operand (§2023:14.9.4.3 SR22 admits class numeric, object or pointer) is an error in both
    /// modes, and the message offers no mode that accepts it: the formal parameter is of class numeric, and the operand does not conform to
    /// it either.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void CallByValueOfAnAlphanumericItem_IsRefusedInBothModes(int edition)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PERMVAL.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC X(4) VALUE "0042".
            PROCEDURE DIVISION.
            MAIN-P.
                CALL "PERMSUB" AS NESTED USING BY VALUE A.
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PERMSUB.
            DATA DIVISION.
            LINKAGE SECTION.
            01 P PIC 9(4).
            PROCEDURE DIVISION USING BY VALUE P.
            SUB-P.
                GOBACK.
            END PROGRAM PERMSUB.
            END PROGRAM PERMVAL.
            """;
        foreach (bool permissive in new[] { false, true })
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, edition, permissive);
            Assert.False(ok);
            Assert.Equal(["COBOL1628", "COBOL1688"], errors.Select(e => e.Code));
            Assert.DoesNotContain("--permissive", errors[0].ToString(), StringComparison.Ordinal);
        }
    }

    private static void AssertDowngraded(int edition, string code, int times, string source, string output)
    {
        var (strictOk, errors, _) = EditionHarness.CompileFull(source, edition, permissive: false);
        Assert.False(strictOk, $"accepted at {edition}");
        Assert.Equal(Enumerable.Repeat(code, times), errors.Select(e => e.Code));

        var (ok, permissiveErrors, warnings) = EditionHarness.CompileFull(source, edition, permissive: true);
        Assert.True(ok, string.Join("\n", permissiveErrors));
        Assert.Equal(times, warnings.Count(w => w.Code == code));

        var (ran, stdout, detail) = EditionHarness.CompileAndRun(source, edition, permissive: true);
        Assert.True(ran, detail);
        Assert.Equal(output, stdout.ReplaceLineEndings("\n").Trim());
    }
}
