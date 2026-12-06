// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>⛔ A RUN-TIME MESSAGE CITES THE RULE OF THE EDITION THE PROGRAM WAS COMPILED UNDER (kb/Work PB6712, PB6760, PB4950's decision).
/// The activation boundary has no edition of its own, so a CALL site that can fail hands it its citations (<c>notFoundRule</c>,
/// <c>resourcesRule</c>, <c>recursiveCallRule</c>; the runtime's <c>CallSiteRules</c>). For a program not found COBOL-85 cites
/// §1985:X.5.2.4 GR3, "the program specified by the CALL statement cannot be made available for execution at that time"; COBOL-2002
/// and COBOL-2014 cite the paragraph of their CALL GR3 that sets EC-PROGRAM-NOT-FOUND (§2002:14.8.4.3 GR3, §2014:14.9.4.3 GR3), and
/// COBOL-2023 §2023:14.9.4.4 GR3b, each with the exception name. The conformance suite's <c>EditionCitationNet</c> reads
/// compile-time diagnostics only; this is the net under these run-time messages, and
/// <c>RuntimeMessageEditionRatchetDriftTests</c> counts every other run-time message that still cites §2023 alone.</summary>
public sealed class RunTimeMessageEditionCitationTests
{
    private const string Source = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6712NF.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "PB6712NOSUCH".
            STOP RUN.
        """;

    [Fact]
    public void AProgramNotFound_At85_CitesTheCallStatementRuleOf1985()
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(85).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains("program not found in the run unit (§1985:X.5.2.4 GR3)", stderr, StringComparison.Ordinal);
        Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData(2002, "(ISO §2002:14.8.4.3 GR3 — EC-PROGRAM-NOT-FOUND)")]
    [InlineData(2014, "(ISO §2014:14.9.4.3 GR3 — EC-PROGRAM-NOT-FOUND)")]
    public void AProgramNotFound_At2002And2014_CitesTheirOwnCallRule(int edition, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    [Fact]
    public void AProgramNotFound_At2023_CitesTheEcRule()
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains("(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)", stderr, StringComparison.Ordinal);
    }

    /// <summary>A contained program that CALLs its active container, which has no RECURSIVE attribute (kb/Work PB6760).</summary>
    private const string RecursiveSource = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6760A.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "PB6760B".
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6760B.
        PROCEDURE DIVISION.
        B-PARA.
            CALL "PB6760A".
            EXIT PROGRAM.
        END PROGRAM PB6760B.
        END PROGRAM PB6760A.
        """;

    /// <summary>The CALL of an active program without the RECURSIVE attribute cites, at each edition, that edition's rule (kb/Work
    /// PB6760): §1985:X.5.2.4 GR15, "a called program must not execute a CALL statement that directly or indirectly calls the calling
    /// program"; §2002:14.8.4.3 GR3e and §2014:14.9.4.3 GR3e, "If the program being called is in the active state and that program
    /// does not have the recursive attribute, the EC-PROGRAM-RECURSIVE-CALL exception condition is set to exist"; §2023:14.9.4.4 GR3f,
    /// the same rule relettered.</summary>
    [Theory]
    [InlineData(85, "program is already active and has no RECURSIVE attribute (§1985:X.5.2.4 GR15)")]
    [InlineData(2002, "program is already active and has no RECURSIVE attribute (ISO §2002:14.8.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL)")]
    [InlineData(2014, "program is already active and has no RECURSIVE attribute (ISO §2014:14.9.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL)")]
    [InlineData(2023, "program is already active and has no RECURSIVE attribute (ISO §2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL)")]
    public void ARecursiveCall_CitesTheCallStatementRuleOfItsEdition(int edition, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(RecursiveSource);
        Assert.NotEqual(0, exit);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        if (edition != 2023) Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    /// <summary>A RECURSIVE program that CALLs itself with no end, past the stack an activation needs (kb/Work PB2659's resource).</summary>
    private const string ResourcesSource = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6760R RECURSIVE.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "PB6760R".
            GOBACK.
        """;

    /// <summary>The CALL whose activation the stack cannot hold cites, at each edition that has the RECURSIVE attribute, that edition's
    /// rule (kb/Work PB6760): §2002:14.8.4.3 GR3c and §2014:14.9.4.3 GR3c, "If the program is located but the resources necessary to
    /// execute the program are not available, the EC-PROGRAM-RESOURCES exception condition is set to exist"; §2023:14.9.4.4 GR3c, the
    /// same rule. COBOL-85 has no RECURSIVE attribute, so only a chain of distinct programs deeper than the stack could reach its arm,
    /// §1985:X.5.2.4 GR3, which the not-found arm above already cites.</summary>
    [Theory]
    [InlineData(2002, "(ISO §2002:14.8.4.3 GR3c — EC-PROGRAM-RESOURCES)")]
    [InlineData(2014, "(ISO §2014:14.9.4.3 GR3c — EC-PROGRAM-RESOURCES)")]
    [InlineData(2023, "(ISO §2023:14.9.4.4 GR3c — EC-PROGRAM-RESOURCES)")]
    public void ACallPastTheStack_CitesTheCallStatementRuleOfItsEdition(int edition, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(ResourcesSource);
        Assert.NotEqual(0, exit);
        Assert.Contains("CALL 'PB6760R': the stack the program needs", stderr, StringComparison.Ordinal);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        if (edition != 2023) Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    /// <summary>A CALL through a program-pointer that still holds the predefined address NULL (kb/Work PB6782).</summary>
    private const string PointerNullSource = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6782N.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  PTR USAGE PROGRAM-POINTER.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL PTR.
            STOP RUN.
        """;

    /// <summary>A program that CALLs itself through a program-pointer it set to its own entry, without the RECURSIVE attribute.</summary>
    private const string PointerRecursiveSource = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6782R.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  PTR USAGE PROGRAM-POINTER.
        PROCEDURE DIVISION.
        MAIN-PARA.
            SET PTR TO ENTRY "PB6782R".
            CALL PTR.
            STOP RUN.
        """;

    /// <summary>A CALL through a program-pointer cites, as a CALL by name does, the rule of its own edition (kb/Work PB6782):
    /// the NULL pointer is the first sentence of CALL GR3 b in §2002:14.8.4.3 and §2014:14.9.4.3 (EC-PROGRAM-PTR-NULL) and
    /// §2023:14.9.4.4 GR3b; the active program without the RECURSIVE attribute is §2002:14.8.4.3 GR3e, §2014:14.9.4.3 GR3e and
    /// §2023:14.9.4.4 GR3f. COBOL-85 has no program-pointer.</summary>
    [Theory]
    [InlineData(2002, PointerNullSource, "(ISO §2002:14.8.4.3 GR3 — EC-PROGRAM-PTR-NULL)")]
    [InlineData(2014, PointerNullSource, "(ISO §2014:14.9.4.3 GR3 — EC-PROGRAM-PTR-NULL)")]
    [InlineData(2023, PointerNullSource, "(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-PTR-NULL)")]
    [InlineData(2002, PointerRecursiveSource, "(ISO §2002:14.8.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL)")]
    [InlineData(2014, PointerRecursiveSource, "(ISO §2014:14.9.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL)")]
    [InlineData(2023, PointerRecursiveSource, "(ISO §2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL)")]
    public void ACallThroughAProgramPointer_CitesTheCallStatementRuleOfItsEdition(int edition, string source, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.NotEqual(0, exit);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        if (edition != 2023) Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    /// <summary>An OPEN INPUT of a file that is not there (I-O status 35) on a file with no FILE STATUS clause and no USE procedure.</summary>
    private static string UncoveredStatusSource(string organization) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6712IO.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IOF ASSIGN TO "PB6712-NO-SUCH-FILE.DAT"
                ORGANIZATION IS {organization}{(organization == "INDEXED" ? " RECORD KEY IS IO-KEY" : "")}.
        DATA DIVISION.
        FILE SECTION.
        FD  IOF.
        01  IO-REC.
            05 IO-KEY PIC X(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN INPUT IOF.
            STOP RUN.
        """;

    /// <summary>A critical I-O status that no FILE STATUS clause and no USE procedure covers ends the run unit, and the message cites,
    /// at COBOL-85, the I-O status paragraph of the file's own module: "If the value of the I-O status for an input-output operation
    /// indicates such an error condition, the implementor determines what action is taken" (§1985:VII.1.3.5 p3 sequential,
    /// §1985:VIII.1.3.4 p3 relative, §1985:IX.1.3.4 p3 indexed; kb/Work PB6712); from COBOL-2002 on, §2023:9.1.13.1.</summary>
    [Theory]
    [InlineData(85, "SEQUENTIAL", "applies (§1985:VII.1.3.5 p3)")]
    [InlineData(85, "RELATIVE", "applies (§1985:VIII.1.3.4 p3)")]
    [InlineData(85, "INDEXED", "applies (§1985:IX.1.3.4 p3)")]
    [InlineData(2023, "SEQUENTIAL", "applies (§2023:9.1.13.1)")]
    public void AnUncoveredFatalIoStatus_CitesTheIoStatusRuleOfItsEdition(int edition, string organization, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(UncoveredStatusSource(organization));
        Assert.NotEqual(0, exit);
        Assert.Contains("I-O status 35 on IOF (OPEN); the file has no FILE STATUS clause and no USE procedure", stderr, StringComparison.Ordinal);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        if (edition != 2023) Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
        // COBOL-85 has no exception conditions: the report names no EC- exception-name (kb/Work PB6783); 2023 names the status's condition.
        if (edition == 85) Assert.DoesNotContain("EC-", stderr, StringComparison.Ordinal);
        else Assert.Contains("EC-I-O-PERMANENT-ERROR (fatal)", stderr, StringComparison.Ordinal);
    }
}
