// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2, §2014:13.18.64.2 SR2): a VARYING clause's data-name-1 "shall not be defined elsewhere in
/// the source element", asked of every kind of definition in both legs of the clause, the report group description entry and the data
/// description entry VALIDATE processes. A word of another type of user-defined word is §2023:8.3.2.2's conflict (COBOL2692); one of the types that
/// exception 3 lets share a data-name's word is the clause's own rule (COBOL1559, COBOL9097).
/// </summary>
public sealed class VaryingNameDefinedElsewhereTests
{
    private static string Program(string reportCounter, string validateCounter) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PGMN.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   ALPHABET ALFA IS NATIVE
                   CLASS CLSN IS "A" THRU "C".
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT FILN ASSIGN TO "VNDE.TXT".
               DATA DIVISION.
               FILE SECTION.
               FD  FILN REPORT IS RPTN.
               WORKING-STORAGE SECTION.
               01  ITEMN PIC 9 VALUE 1.
                   88 CONDN VALUE 1.
               01  TB.
                   05 TE PIC X OCCURS 2 INDEXED BY INDXN.
               01  TYPN TYPEDEF PIC X.
               01  CONSN CONSTANT AS 5.
               01  REC.
                   05  RW OCCURS 2 VARYING {validateCounter}.
                       10  S PIC 9.
               REPORT SECTION.
               RD  RPTN PAGE LIMIT 20 LINES.
               01  GRPN TYPE DE.
                   02  LINE PLUS 1.
                       03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                           VARYING {reportCounter} SOURCE 1.
               PROCEDURE DIVISION.
               MAIN-P.
                   DISPLAY ITEMN.
                   STOP RUN.
               PARN.
                   CONTINUE.
        """ + "\n";

    /// <summary>Each word the program defines, with the code of the report leg and of the VALIDATE leg.</summary>
    public static TheoryData<string, string, string> Definitions => new()
    {
        { "PGMN", "COBOL2692", "COBOL2692" },
        { "ALFA", "COBOL2692", "COBOL2692" },
        { "CLSN", "COBOL2692", "COBOL2692" },
        { "FILN", "COBOL2692", "COBOL2692" },
        { "RPTN", "COBOL2692", "COBOL2692" },
        { "CONDN", "COBOL2692", "COBOL2692" },
        { "INDXN", "COBOL2692", "COBOL2692" },
        { "TYPN", "COBOL2692", "COBOL2692" },
        { "PARN", "COBOL2692", "COBOL2692" },
        { "ITEMN", "COBOL1559", "COBOL9097" },
        { "CONSN", "COBOL1559", "COBOL9097" },
        { "GRPN", "COBOL1559", "COBOL9097" },
    };

    [Theory]
    [MemberData(nameof(Definitions))]
    public void ACounterNamedLikeAnotherDefinition_IsRefused(string word, string reportCode, string validateCode)
    {
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            AssertRefused(Program(word, "CTR"), edition, reportCode, word);
            AssertRefused(Program("CTR", word), edition, validateCode, word);
        }
    }

    /// <summary>The control: one data-name as the counter of two entries, neither subordinate to the other, is legal (SR2's exception), and
    /// so is a counter defined nowhere else.</summary>
    [Fact]
    public void ACounterDefinedNowhereElse_IsAccepted()
    {
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            Assert.True(EditionHarness.Compile(Program("CTR", "CTR"), edition).Ok);
            Assert.True(EditionHarness.Compile(Program("CTR", "CTS"), edition).Ok);
        }
    }

    private static void AssertRefused(string source, int edition, string code, string word)
    {
        var (ok, errors) = EditionHarness.Compile(source, EditionHarness.Strict(edition));
        Assert.False(ok);
        EditionHarness.AssertHasDiagnostic(errors, code);
        EditionHarness.AssertHasDiagnostic(errors, $"'{word}'");
    }
}
