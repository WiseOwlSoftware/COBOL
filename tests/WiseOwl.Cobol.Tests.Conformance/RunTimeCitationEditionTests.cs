// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A MESSAGE THE RUN TIME PRINTS CITES THE EDITION THE PROGRAM WAS COMPILED FOR (docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a; kb/Work
/// PB7733). Each program ends with an exception whose rule every edition from COBOL-2002 states; the expected citation is that rule's
/// number in the edition's own text, read from its transcription (<c>python scripts/spec/cite.py --check</c>).
/// </summary>
public sealed class RunTimeCitationEditionTests
{
    private static string Ended(int edition, string source)
    {
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.Equal(1, exit);
        Assert.DoesNotContain("NOT-REACHED", stdout);
        Assert.Contains("abnormal run-unit termination", stderr);
        foreach (int other in (int[])[1985, 1989, 2002, 2014, 2023])
            if (other != edition) Assert.DoesNotContain($"§{other}:", stderr);
        return stderr;
    }

    /// <summary>An INVOKE of an object the class of which has no method of the name: the method resolution's last rule, and the INVOKE
    /// statement's rule for a name in a data item. COBOL-2002 binds by the method name alone (§2002:9.3.5), the later editions by the
    /// signature too, so their clauses number the search differently.</summary>
    [Theory]
    [InlineData(2002, "§2002:9.3.5 GRL2.2; §2002:14.8.22.3 GR7b")]
    [InlineData(2014, "§2014:9.3.6 GRL2.6; §2014:14.9.22.3 GR7b")]
    [InlineData(2023, "§2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b")]
    public void AMethodNotFound_CitesTheEditionsInvokeRules(int edition, string cited) =>
        Assert.Contains(cited, Ended(edition, """
            IDENTIFICATION DIVISION.
            CLASS-ID. RTCC.
            IDENTIFICATION DIVISION.
            FACTORY.
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. MAKE.
            PROCEDURE DIVISION.
                DISPLAY "MADE".
            END METHOD MAKE.
            END FACTORY.
            END CLASS RTCC.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. RTCM.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS RTCC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE.
            01 M PIC X(8) VALUE "NOSUCH".
            PROCEDURE DIVISION.
            P1.
                SET O TO RTCC.
                INVOKE O M.
                DISPLAY "NOT-REACHED".
                STOP RUN.
            END PROGRAM RTCM.
            """));

    /// <summary>A rule every edition prints in the same words (the derived map).</summary>
    [Theory]
    [InlineData(2002, "EC-ARGUMENT-FUNCTION (fatal): FACTORIAL argument -4 violates §2002:15.31.2 AR1")]
    [InlineData(2014, "EC-ARGUMENT-FUNCTION (fatal): FACTORIAL argument -4 violates §2014:15.33.2 AR1")]
    [InlineData(2023, "EC-ARGUMENT-FUNCTION (fatal): FACTORIAL argument -4 violates §2023:15.36.3 AR1")]
    public void AnArgumentBreach_CitesTheEditionsArgumentRule(int edition, string cited) =>
        Assert.Contains(cited, Ended(edition, Checked("RTCF", "EC-ARGUMENT-FUNCTION", "COMPUTE R = FUNCTION FACTORIAL(N).")));

    /// <summary>A rule 2023 reworded (an arm of <c>run-time-citation-arms.json</c>).</summary>
    [Theory]
    [InlineData(2002, "(ISO §2002:8.4.2.3.3 GR5)")]
    [InlineData(2014, "(ISO §2014:8.4.2.3.3 GR5)")]
    [InlineData(2023, "(ISO §2023:8.4.3.3.4 GR5)")]
    public void AReferenceModificationOutOfRange_CitesTheEditionsRule(int edition, string cited) =>
        Assert.Contains(cited, Ended(edition, Checked("RTCR", "EC-BOUND-REF-MOD", "DISPLAY S(R + 9:2).")));

    /// <summary>A text the lowering hands the run time: a size error with no phrase to take it.</summary>
    [Theory]
    [InlineData(2002, "(ISO §2002:14.6.4; §2002:14.5.12.1.2 GR2/GR4)")]
    [InlineData(2014, "(ISO §2014:14.7.4; §2014:14.6.12.1.2 GR2/GR4)")]
    [InlineData(2023, "(ISO §2023:14.7.5; §2023:14.6.13.1.3 GR5/GR7)")]
    public void ASizeErrorNotResumed_CitesTheEditionsRules(int edition, string cited) =>
        Assert.Contains(cited, Ended(edition, Checked("RTCS", "EC-SIZE-ZERO-DIVIDE", "DIVIDE R INTO N.")));

    private static string Checked(string id, string condition, string statement) => $"""
        >>TURN {condition} CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC S9(4) VALUE -4.
        01 R PIC S9(8) VALUE 0.
        01 S PIC X(4) VALUE "ABCD".
        PROCEDURE DIVISION.
        P1.
            {statement}
            DISPLAY "NOT-REACHED".
            STOP RUN.
        """;
}
