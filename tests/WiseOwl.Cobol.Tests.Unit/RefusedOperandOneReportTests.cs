// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A statement that references an item whose description breaks a rule adds no report of its own: the program has one mistake, and the
/// compiler neither calls the statement unbuilt (COBOL1756, COBOL0899) nor reports an error of its own (COBOL2362). Each program has the
/// mistakes its comment names, and the whole list of its diagnostics is pinned.</summary>
public sealed class RefusedOperandOneReportTests
{
    private const string CounterProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS BASE.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT XF ASSIGN TO "ONEREP.TXT".
        DATA DIVISION.
        FILE SECTION.
        FD XF LINAGE IS 5 LINES.
        01 XR PIC X(9).
        PROCEDURE DIVISION.
        MAIN-P.
            {0}
            STOP RUN.

        """;

    private const string SortProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT SF ASSIGN TO "ONEREP.SRT".
        DATA DIVISION.
        FILE SECTION.
        SD SF.
        01 S-R TYPE T-REC.
        {0}
        WORKING-STORAGE SECTION.
        01 T-REC IS TYPEDEF {1}.
           05 K PIC 9.
           05 P USAGE POINTER.
        01 E PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-S SECTION.
        MAIN-P.
            SORT SF ON ASCENDING KEY K OF S-R INPUT PROCEDURE IS IN-S OUTPUT PROCEDURE IS OUT-S
            STOP RUN.
        IN-S SECTION.
        IN-P.
            MOVE 1 TO K OF S-R
            SET P OF S-R TO NULL
            RELEASE S-R.
        OUT-S SECTION.
        OUT-P.
            RETURN SF AT END MOVE 1 TO E END-RETURN.

        """;

    /// <summary>FUNCTION LENGTH, INITIALIZE, MOVE and a comparison of a group over a table whose DEPENDING ON item is a table element, which
    /// COBOL-2014 and COBOL-2023 refuse where it is written (§2023:13.18.38.3 SR19).</summary>
    [Theory]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AGroupOverATableWithARefusedDependingItem(int year) => AssertReports(year, """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GN.
           05 N PIC 9 OCCURS 3 VALUE 2.
        01 G.
           05 U.
              10 T PIC X(3) OCCURS 1 TO 5 DEPENDING ON N(2).
        PROCEDURE DIVISION.
        MAIN-P.
            DISPLAY FUNCTION LENGTH(U) FUNCTION BYTE-LENGTH(U)
            INITIALIZE G
            MOVE G TO G
            IF G = G DISPLAY U END-IF
            STOP RUN.

        """, "COBOL2024");

    /// <summary>A REDEFINES clause in a strong type (§2023:13.18.44.3 SR14) is reported once for each item of the type; IF and EVALUATE on the
    /// two items add nothing.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AComparisonOfStrongGroupsThatHoldARefusedRedefinition(int year) => AssertReports(year, """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TT TYPEDEF STRONG.
           05 A PIC X(4).
           05 B REDEFINES A PIC 9(4).
        01 S1 TYPE TT.
        01 S2 TYPE TT.
        PROCEDURE DIVISION.
        MAIN-P.
            IF S1 = S2 DISPLAY "EQ" END-IF
            EVALUATE S1 WHEN S2 DISPLAY "EQ" END-EVALUATE
            STOP RUN.

        """, "COBOL1697", "COBOL1697");

    /// <summary>A second record description entry of the sort file shares the storage of a strongly-typed one (§2023:13.18.33.4 GR3).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASortOfARecordThatSharesItsAreaWithAStrongOne(int year) =>
        AssertReports(year, string.Format(SortProgram, "01 S-R2 PIC X(20).", "STRONG"), "COBOL5991");

    /// <summary>A data-pointer in a type that is not a strong one (§2023:13.18.60.3); the sort of a record of that type adds nothing.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASortOfARecordWithARefusedPointer(int year) =>
        AssertReports(year, string.Format(SortProgram, "", "GLOBAL"), "COBOL1724");

    /// <summary>The same pointer in a file's record that shares its area with a second record: the rule on the level of the pointer
    /// (§2023:13.18.60.3 SR14) is the one report, and the shared area (§2023:13.18.33.4 GR3) is not called a gap of the compiler.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASharedRecordAreaWithARefusedPointer(int year) => AssertReports(year, """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "ONEREP.DAT".
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 R1.
           05 A PIC X.
           05 P USAGE POINTER.
        01 R2 PIC X(20).
        PROCEDURE DIVISION.
        MAIN-P.
            MOVE "A" TO A
            MOVE "A" TO R2
            SET P TO NULL
            STOP RUN.

        """, "COBOL1724");

    /// <summary>A RENAMES clause that names a table element (§2023:13.18.45.3 SR3) or a range that data-name-3 does not end (SR11): the clause is
    /// refused where it is written, and a statement on the alias adds nothing.</summary>
    [Theory]
    [InlineData(85, "B")]
    [InlineData(2002, "B")]
    [InlineData(2014, "B")]
    [InlineData(2023, "B")]
    [InlineData(85, "C THRU A")]
    [InlineData(2023, "C THRU A")]
    public void AStatementOnARefusedRenamesAlias(int year, string range) => AssertReports(year, $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ONEREP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 REC.
           05 A PIC X(2) VALUE "AB".
           05 B PIC X(2) OCCURS 2 TIMES.
           05 C PIC X(2) VALUE "CD".
        66 R RENAMES {range}.
        PROCEDURE DIVISION.
        MAIN-P.
            DISPLAY R
            MOVE "Z" TO R
            IF R = "Z" DISPLAY "Z".
            STOP RUN.

        """, "COBOL2740");

    /// <summary>A constant entry and the ADDRESS OF PROGRAM identifier are COBOL-2002's. At COBOL-85 each is refused as a later construct, and a
    /// reference to the constant, or the statement that holds the identifier, has no second report.</summary>
    [Theory]
    [InlineData("01 K CONSTANT AS 2 ** 3.", "MOVE K TO W")]
    [InlineData("01 PP USAGE PROGRAM-POINTER.", "SET PP TO ADDRESS OF PROGRAM N\"SUB\"")]
    public void AConstructOfALaterEditionInItsStatement(string entry, string statement)
    {
        var codes = Codes(85, $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ONEREP.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 W PIC 9(4).
            {entry}
            PROCEDURE DIVISION.
            MAIN-P.
                {statement}.
                STOP RUN.

            """, out string text);
        Assert.NotEmpty(codes);
        Assert.True(codes.TrueForAll(static c => c == "COBOL0900"), text);
    }

    /// <summary>A table with the DEPENDING phrase inside another table is refused where it is written (§2023:13.18.38.3 SR1b), and the group that
    /// holds it has no length to ask for: FUNCTION LENGTH and BYTE-LENGTH of the group add no report.</summary>
    [Theory]
    [InlineData("OCCURS 3")]
    [InlineData("OCCURS DYNAMIC FROM 1 TO 5")]
    [InlineData("OCCURS 1 TO 3 DEPENDING ON N")]
    public void TheLengthOfAGroupWithARefusedTable(string table)
    {
        var codes = Codes(2023, $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ONEREP.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 N PIC 9 VALUE 2.
            01 M PIC 9(5).
            01 G.
               05 T {table}.
                  10 D PIC X DYNAMIC LENGTH LIMIT 9.
                  10 E OCCURS 1 TO 4 DEPENDING ON N PIC X.
            PROCEDURE DIVISION.
            MAIN-P.
                COMPUTE M = FUNCTION LENGTH(G)
                COMPUTE M = FUNCTION BYTE-LENGTH(G)
                STOP RUN.

            """, out string text);
        Assert.True(codes is ["COBOL0854"], text);
    }

    /// <summary>LINAGE-COUNTER is an integer data item (§2023:8.4.3.14.4 GR1), so it is no object reference: the rule on identifier-1 is reported, and
    /// not a gap of the compiler.</summary>
    [Theory]
    [InlineData("RAISE LINAGE-COUNTER.")]
    [InlineData("GOBACK RAISING LINAGE-COUNTER.")]
    [InlineData("DISPLAY LINAGE-COUNTER AS BASE.")]
    public void ACounterWrittenWhereAnObjectReferenceIsRequired(string statement)
    {
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            var codes = Codes(year, string.Format(CounterProgram, statement), out string text);
            Assert.NotEmpty(codes);
            Assert.True(!codes.Contains("COBOL0899") && !codes.Contains("COBOL1756") && !codes.Contains("COBOL2362"), text);
            Assert.Contains("identifier-1", text, StringComparison.Ordinal);
        }
    }

    /// <summary>The message for an argument group whose description matches no formal parameter names what the group holds.</summary>
    [Fact]
    public void AnArgumentGroupWithAPointer_IsRefusedByWhatItHolds()
    {
        const string Source = """
            IDENTIFICATION DIVISION.
            FUNCTION-ID. ONEREPF.
            DATA DIVISION.
            LINKAGE SECTION.
            01 F PIC X(12).
            01 R PIC 9.
            PROCEDURE DIVISION USING F RETURNING R.
            F-P.
                MOVE 1 TO R
                GOBACK.
            END FUNCTION ONEREPF.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ONEREP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY. FUNCTION ONEREPF.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TT TYPEDEF STRONG.
               05 A PIC X(4).
               05 P USAGE POINTER.
            01 T TYPE TT.
            PROCEDURE DIVISION.
            MAIN-P.
                DISPLAY ONEREPF(T)
                STOP RUN.
            END PROGRAM ONEREP.

            """;
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            Assert.Equal(["COBOL2470"], Codes(year, Source, out string text));
            Assert.DoesNotContain("deferred", text, StringComparison.OrdinalIgnoreCase);
            Assert.DoesNotContain("Tier", text, StringComparison.Ordinal);
        }
    }

    private static void AssertReports(int year, string source, params string[] codes)
    {
        var reported = Codes(year, source, out string text);
        Assert.True(codes.SequenceEqual(reported), $"at {year}:\n{text}");
    }

    /// <summary>The codes of every error and warning of <paramref name="source"/>, in the order reported.</summary>
    private static List<string> Codes(int year, string source, out string text)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_OneReport_");
        try
        {
            string path = Path.Combine(dir, "onerep.cob");
            File.WriteAllText(path, source.ReplaceLineEndings("\n"));
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(year), Path.Combine(dir, "onerep.dll"),
                CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            var all = result.Diagnostics.Errors().Concat(result.Diagnostics.Warnings()).ToList();
            text = string.Join("\n", all);
            return [.. all.Select(d => d.Code)];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
