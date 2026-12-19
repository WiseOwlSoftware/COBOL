// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// One mistake draws one diagnostic, under the code of the rule it breaks (kb/Work PB7390 to PB7397, found writing the
/// diagnostics reference). Each program below breaks ONE rule once; the test asserts the exact set of error codes the
/// compile reports, so a second check reporting the same violation, a cascade at a later reference, a crash, or the
/// wrong rule's code each fails it. The expected code is the one whose rule the program breaks, cited at each test.
/// </summary>
public sealed partial class OneViolationOneDiagnosticTests
{
    [GeneratedRegex(@"\berror (COBOL\d{4})\b")]
    private static partial Regex ErrorCode();

    /// <summary>The error codes of compiling <paramref name="source"/> at <paramref name="edition"/>, in report order.</summary>
    private static string[] ErrorCodes(string source, int edition)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok, $"the program breaks a rule at --std {edition} and must be refused");
        return [.. errors.Select(e => ErrorCode().Match(e)).Where(m => m.Success).Select(m => m.Groups[1].Value)];
    }

    private static void AssertOnly(string source, int edition, string code) =>
        Assert.Equal([code], ErrorCodes(source, edition));

    /// <summary>§2023:12.3.7.2 brackets the ORDER TABLE clause with no ellipsis, so a second clause is written more than its
    /// format admits (§2023:5.2.6.2, §2023:5.2.7): COBOL2423, the repeated-element code, once.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ASecondOrderTableClause_IsTheRepeatedElementOnly(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ORDTWO.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            ORDER TABLE WORD-ORDER IS "ISO14651_2020_TABLE1"
            ORDER TABLE OLD-ORDER IS "ISO14651_2010_TABLE1".
        PROCEDURE DIVISION.
            DISPLAY "DONE"
            STOP RUN.
        """, edition, "COBOL2423");

    /// <summary>§2023:15.15.3 AR1: "Argument-1 shall be an integer." A national argument breaks it once: the intrinsic
    /// argument-class screen's COBOL1627, alone.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void FunctionCharOfANationalArgument_IsTheArgumentClassOnly(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CHARN.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  CODE-POINT      PIC N(3) VALUE N"066".
        PROCEDURE DIVISION.
            DISPLAY FUNCTION CHAR(CODE-POINT)
            STOP RUN.
        """, edition, "COBOL1627");

    /// <summary>§2023:13.18.57.3 SR4: "If type-name-1 is described with the STRONG phrase, the subject of the entry shall
    /// not be implicitly or explicitly redefined in whole or in part." The REDEFINES is reported once as COBOL5991 (not
    /// again under §2023:13.18.44.3 SR14 as COBOL1697), and the references to the two items that follow bind: no COBOL2364.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void AStrongItemRedefinedFromOutside_IsSr4Only(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. STRRED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  MONEY-T         TYPEDEF STRONG.
            05  DOLLARS     PIC 9(5).
            05  CENTS       PIC 99.
        01  PRICE           TYPE MONEY-T.
        01  PRICE-TEXT      REDEFINES PRICE PIC X(7).
        PROCEDURE DIVISION.
            MOVE 12 TO DOLLARS OF PRICE
            DISPLAY PRICE-TEXT
            STOP RUN.
        """, edition, "COBOL5991");

    private const string PropertyClient = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SHOWBAL.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS ACCOUNT
            PROPERTY BALANCE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  AN-ACCOUNT      USAGE OBJECT REFERENCE ACCOUNT.
        PROCEDURE DIVISION.
            INVOKE ACCOUNT "NEW" RETURNING AN-ACCOUNT
            MOVE 5 TO BALANCE OF AN-ACCOUNT
            DISPLAY BALANCE OF AN-ACCOUNT
            STOP RUN.
        END PROGRAM SHOWBAL.
        """;

    private static string AccountWith(string accessor, string header) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. ACCOUNT INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  BALANCE-VALUE   PIC 9(4) VALUE 250.
        PROCEDURE DIVISION.
        IDENTIFICATION DIVISION.
        METHOD-ID. {accessor} PROPERTY BALANCE.
        DATA DIVISION.
        LINKAGE SECTION.
        01  LS-BALANCE      PIC 9(4).
        01  LS-OTHER        PIC 9(4).
        PROCEDURE DIVISION {header}.
            GOBACK.
        END METHOD.
        END OBJECT.
        END CLASS ACCOUNT.

        """ + PropertyClient;

    /// <summary>§2023:11.7.3 SR6 (a get property method has no USING parameters and a single RETURNING phrase) and SR7 (a
    /// set property method has a single USING parameter and no RETURNING phrase). The header is reported once, as
    /// COBOL2790 at its METHOD-ID; the client's sending and receiving references to the property are its consequence, so
    /// the compile neither crashes (it read the missing RETURNING item, kb/Work PB7391) nor reports them again.</summary>
    [Theory]
    [InlineData("GET", "USING LS-BALANCE", 2002)]
    [InlineData("GET", "USING LS-BALANCE", 2023)]
    [InlineData("GET", "USING LS-OTHER RETURNING LS-BALANCE", 2023)]
    [InlineData("SET", "RETURNING LS-BALANCE", 2014)]
    [InlineData("SET", "RETURNING LS-BALANCE", 2023)]
    public void APropertyMethodWithTheWrongHeader_IsSr6OrSr7Only(string accessor, string header, int edition) =>
        AssertOnly(AccountWith(accessor, header), edition, "COBOL2790");

    /// <summary>§2023:12.3.7.3 SR11: "Literal-1, literal-2, literal-3, literal-4, literal-5, literal-6, and literal-9 shall
    /// specify neither a symbolic-character figurative constant nor a zero-length literal." A symbolic-character as
    /// literal-9 (ORDER TABLE) is COBOL5988, never "names no constant entry" (COBOL5987), whichever clause is written
    /// first (the paragraph's clauses are in any order from COBOL-2002).</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ASymbolicCharacterAsTheOrderingTableLiteral_IsSr11(bool orderTableFirst) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ORDSYM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            {(orderTableFirst ? "ORDER TABLE WORD-ORDER IS LETTER-A" : "SYMBOLIC CHARACTERS LETTER-A IS 66")}
            {(orderTableFirst ? "SYMBOLIC CHARACTERS LETTER-A IS 66" : "ORDER TABLE WORD-ORDER IS LETTER-A")}.
        PROCEDURE DIVISION.
            DISPLAY "DONE"
            STOP RUN.
        """, 2023, "COBOL5988");

    /// <summary>§2023:12.3.7.3 SR18: "Literal-7 shall be an alphanumeric or national literal that is not a figurative
    /// constant", and a symbolic-character is one (§2023:8.3.3.6.2 Format 7): the CURRENCY SIGN clause's COBOL0892 under
    /// that rule, not "names no constant entry".</summary>
    [Fact]
    public void ASymbolicCharacterAsTheCurrencyString_IsTheFigurativeRule()
    {
        var (ok, errors, _) = EditionHarness.CompileFull("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CURSYM.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                SYMBOLIC CHARACTERS LETTER-A IS 66
                CURRENCY SIGN IS LETTER-A.
            PROCEDURE DIVISION.
                DISPLAY "DONE"
                STOP RUN.
            """, 2023);
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Contains("COBOL0892", error, StringComparison.Ordinal);
        Assert.Contains("this is a figurative constant", error, StringComparison.Ordinal);
    }

    /// <summary>§1985:VII.2.11.2 prints `MULTIPLE FILE TAPE CONTAINS {file-name-1 [POSITION integer-1]} ...`: at least
    /// one file-name. With CONTAINS and no file the clause is COBOL5944, as with neither, never a parse error.</summary>
    [Theory]
    [InlineData("MULTIPLE FILE TAPE CONTAINS.")]
    [InlineData("MULTIPLE FILE CONTAINS.")]
    [InlineData("MULTIPLE FILE TAPE.")]
    public void AMultipleFileClauseWithNoFile_IsTheNoFileRule(string clause) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MFC.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT TAPE-FILE ASSIGN TO "T.DAT".
        I-O-CONTROL.
            {clause}
        DATA DIVISION.
        FILE SECTION.
        FD  TAPE-FILE.
        01  TAPE-REC        PIC X(10).
        PROCEDURE DIVISION.
        MAIN-PARAGRAPH.
            DISPLAY "DONE"
            STOP RUN.
        """, 85, "COBOL5944");

    /// <summary>The class condition's format (§1985:VI.6.3.1.2; §2023:8.8.4.4.2) writes identifier-1 alone as its subject,
    /// so a parenthesized subject is COBOL3318 — whatever the item's category, and never the arithmetic operand rule
    /// (COBOL0844) of an expression the class condition does not admit.</summary>
    [Theory]
    [InlineData(85, "AMOUNT-IN")]
    [InlineData(2023, "AMOUNT-IN")]
    [InlineData(2023, "AMOUNT")]
    [InlineData(2023, "AMOUNT-IN + 1")]
    public void AParenthesizedClassConditionSubject_IsNotIdentifier1(int edition, string subject) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PARNUM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  AMOUNT-IN       PIC X(4) VALUE "0125".
        01  AMOUNT          PIC 9(4) VALUE 125.
        PROCEDURE DIVISION.
        MAIN-PARAGRAPH.
            IF ({subject}) NUMERIC
                DISPLAY "X"
            END-IF
            STOP RUN.
        """, edition, "COBOL3318");

    /// <summary>§1985:XV.3.2.3 SR11: "References to the special register DEBUG-ITEM are restricted to references from
    /// within a debugging section." A reference elsewhere is COBOL6442 whether or not the program declares WITH DEBUGGING
    /// MODE or has a debugging section, never "not defined" (COBOL1639) or a reserved word misused (COBOL0901): the names
    /// are the register's (§1985:XV.1.3.2).</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ADebugItemReferenceOutsideADebuggingSection_IsSr11(bool debuggingMode) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DBGITM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SOURCE-COMPUTER. WISEOWL{(debuggingMode ? " WITH DEBUGGING MODE" : "")}.
        PROCEDURE DIVISION.
        MAIN-PARAGRAPH.
            DISPLAY "LAST NAME " DEBUG-NAME
            STOP RUN.
        """, 85, "COBOL6442");

    private static string RecordLessRead(string organization) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NOREC.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IN-FILE ASSIGN TO "IN.DAT"{organization}.
        DATA DIVISION.
        FILE SECTION.
        FD  IN-FILE RECORD CONTAINS 10 CHARACTERS.
        WORKING-STORAGE SECTION.
        01  K               PIC X(4).
        PROCEDURE DIVISION.
        MAIN-PARAGRAPH.
            OPEN INPUT IN-FILE
            READ IN-FILE AT END DISPLAY "END" END-READ
            CLOSE IN-FILE
            STOP RUN.
        """;

    /// <summary>A file description entry with no record description entry is refused where its edition requires one —
    /// every entry at COBOL-85 (§1985:VII.3.2.3 SR3, §1985:IX.3.2.3 SR3), an indexed one at 2023 (§2023:13.4.5.3 SR7) —
    /// as COBOL1837, and the READ of it is that error's consequence, not §2023:13.4.5.3 SR3c's COBOL3983.</summary>
    [Theory]
    [InlineData(85, "")]
    [InlineData(85, " ORGANIZATION INDEXED ACCESS SEQUENTIAL RECORD KEY IS K")]
    [InlineData(2023, " ORGANIZATION INDEXED ACCESS SEQUENTIAL RECORD KEY IS K")]
    public void AReadOfARefusedRecordLessEntry_IsTheEntryOnly(int edition, string organization) =>
        AssertOnly(RecordLessRead(organization), edition, "COBOL1837");

    /// <summary>Where §2023:13.4.5.3 SR3 permits the record-less entry (a sequential file, from COBOL-2002), its c): "an
    /// INTO phrase shall be specified on all READ statements associated with the file" — COBOL3983, alone.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void AReadWithoutIntoOfAPermittedRecordLessEntry_IsSr3c(int edition) =>
        AssertOnly(RecordLessRead(""), edition, "COBOL3983");
}
