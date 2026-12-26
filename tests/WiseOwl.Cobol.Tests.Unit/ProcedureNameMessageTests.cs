// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A diagnostic that quotes a QUALIFIED procedure-name quotes it as written, <c>DP1 OF D1</c>, never the glued
/// <c>DP1OFD1</c> of <c>GetText()</c> (the reader is <c>ProcedureNameShape.AsWritten</c>).
/// The two declaratives-boundary rules are
/// ISO §2023:14.9.49.3 SR4 (an error) and SR3 (a warning), and RESUME AT's target rule is §2023:14.9.33.3 SR3; each message
/// names the target the program wrote.
/// </summary>
public sealed class ProcedureNameMessageTests
{
    private const string Sr4Error = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB4277A.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
        DP1.
            DISPLAY "X".
        END DECLARATIVES.
        S1 SECTION.
        MAIN-P.
            GO TO DP1 OF D1.
            STOP RUN.
        """;

    private const string Sr3Warning = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB4277B.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
        DP1.
            GO TO MAIN-P OF S1.
            DISPLAY "X".
        END DECLARATIVES.
        S1 SECTION.
        MAIN-P.
            STOP RUN.
        """;

    private const string ResumeIntoDeclarative = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB4277C.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER EXCEPTION CONDITION EC-ALL.
        DP1.
            RESUME AT DP2 OF D1.
        DP2.
            DISPLAY "X".
        END DECLARATIVES.
        S1 SECTION.
        MAIN-P.
            STOP RUN.
        """;

    // The PERFORM THRU declaratives-range message (ISO §2023:14.9.28.3 SR11) and the ALTER shape message quote the
    // same ProcedureNameShape.AsWritten form as the arms above.
    private const string PerformThruStraddle = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB4368A.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
        DP1.
            DISPLAY "X".
        END DECLARATIVES.
        S1 SECTION.
        P1.
            DISPLAY "A".
        P2.
            PERFORM P1 OF S1 THRU DP1 OF D1.
            STOP RUN.
        """;

    private const string AlterOfNonGoToParagraph = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB4368B.
        PROCEDURE DIVISION.
        S1 SECTION.
        P1.
            DISPLAY "A".
        P2.
            ALTER P1 OF S1 TO PROCEED TO P2.
            STOP RUN.
        """;

    [Theory]
    [InlineData(PerformThruStraddle, 2023, "COBOL2186", true, "PERFORM 'P1 OF S1' THRU 'DP1 OF D1': 'P1 OF S1' is in the nondeclarative portion")]
    [InlineData(AlterOfNonGoToParagraph, 85, "COBOL1757", true, "ALTER 'P1 OF S1' — the procedure to be altered")]
    [InlineData(Sr4Error, 2023, "COBOL2376", true, "GO TO 'DP1 OF D1': 'DP1 OF D1' is a procedure of declarative section 'D1'")]
    [InlineData(Sr3Warning, 2023, "COBOL2375", false, "GO TO 'MAIN-P OF S1': 'MAIN-P OF S1' is in the nondeclarative portion")]
    [InlineData(ResumeIntoDeclarative, 2023, "COBOL0714", true, "RESUME AT 'DP2 OF D1': the procedure shall be in the nondeclarative portion")]
    public void AQualifiedProcedureNameIsQuotedAsWritten(string source, int edition, string code, bool isError, string expectedText)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB4277_");
        try
        {
            string src = Path.Combine(dir, "pn.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            var line = (isError ? r.Diagnostics.Errors() : r.Diagnostics.Warnings()).Single(l => l.Code == code);
            Assert.Contains(expectedText, line.ToString(), StringComparison.Ordinal);
            Assert.DoesNotContain("OFD1", line.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("OFS1", line.Message, StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
