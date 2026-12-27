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
        return [.. errors.Select(e => ErrorCode().Match(e.ToString())).Where(m => m.Success).Select(m => m.Groups[1].Value)];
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

    /// <summary>The same literal where a name is written: "literal-1 shall not be a zero-length literal" is no rule X"ABC" breaks, in the
    /// externalized name of a program (§2023:11.10.3 SR1), the file of an ASSIGN clause (§2023:12.4.5.2 SR4) and the method of an INVOKE
    /// statement (§2023:14.9.23.3 SR2) or an inline invocation (§2023:8.4.3.4.3 SR3). §2023:8.3.3.2.3 SR6 is the one rule broken.</summary>
    [Theory]
    [InlineData(" AS X\"ABC\"", "\"F.DAT\"", "\"NEW\"", "\"M\"")]
    [InlineData("", "X\"ABC\"", "\"NEW\"", "\"M\"")]
    [InlineData("", "\"F.DAT\"", "X\"ABC\"", "\"M\"")]
    [InlineData("", "\"F.DAT\"", "\"NEW\"", "X\"ABC\"")]
    [InlineData("", "\"F.DAT\"", "\"NEW\"", "BADNAME")]
    public void AMalformedLiteralWhereANameIsWritten_IsNoZeroLengthLiteral(string asPhrase, string file, string method, string inline)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            AssertOnly($"""
                IDENTIFICATION DIVISION.
                CLASS-ID. BADNAMEC INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                DATA DIVISION.
                LINKAGE SECTION.
                01  R PIC X.
                PROCEDURE DIVISION RETURNING R.
                    MOVE "A" TO R.
                END METHOD M.
                END OBJECT.
                END CLASS BADNAMEC.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. BADNAMEP{asPhrase}.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BADNAMEC.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT F ASSIGN TO {file}.
                DATA DIVISION.
                FILE SECTION.
                FD  F.
                01  F-REC PIC X.
                WORKING-STORAGE SECTION.
                01  O USAGE OBJECT REFERENCE BADNAMEC.
                {(inline == "BADNAME" ? "01  BADNAME CONSTANT AS X\"ABC\"." : "")}
                PROCEDURE DIVISION.
                    INVOKE BADNAMEC {method} RETURNING O
                    DISPLAY O :: {inline}
                    STOP RUN.
                """, edition, "COBOL1635");
    }

    /// <summary>A hexadecimal literal whose content is no hexadecimal digit, or no whole number of digit groups, denotes no value
    /// (§2023:8.3.3.2.3 SR5 and SR6, §2023:8.3.3.5.3 SR4), so no rule about the length of an argument or an operand is decided for it: X"GG" is
    /// no argument "of zero length" (§2023:15.70.3 AR1) and NX"00G1" is no zero-length literal (§2023:15.59.3 AR3).</summary>
    [Theory]
    [InlineData("DISPLAY FUNCTION ORD(X\"GG\")", "COBOL2630")]
    [InlineData("DISPLAY FUNCTION UPPER-CASE(X\"GG\")", "COBOL2630")]
    [InlineData("DISPLAY FUNCTION MAX(NX\"00G1\")", "COBOL2630")]
    [InlineData("DISPLAY FUNCTION MAX(X\"4\")", "COBOL1635")]
    [InlineData("DISPLAY FUNCTION ORD(X\"GG\" & X\"4142\")", "COBOL2630")]
    [InlineData("INSPECT W TALLYING N FOR ALL X\"GG\"", "COBOL2630")]
    [InlineData("STRING W DELIMITED BY X\"GG\" INTO W2", "COBOL2630")]
    [InlineData("CALL X\"GG\"", "COBOL2630")]
    [InlineData("CANCEL X\"4\"", "COBOL1635")]
    public void AMalformedLiteral_HasNoLengthToJudge(string statement, string code)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            AssertOnly($"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. BADLIT.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01  W PIC X(4) VALUE "AB".
                01  W2 PIC X(4).
                01  N PIC 9 VALUE 0.
                PROCEDURE DIVISION.
                    {statement}
                    STOP RUN.
                """, edition, code);
    }

    /// <summary>COBOL 2002 has the data-address-identifier (§2002:8.4.2.11) and the program-address-identifier (§2002:8.4.2.12), and no
    /// function-address-identifier, which §2014:8.4.2.12 adds: every place it is written in is refused at 2002 as a construct the edition
    /// lacks, COBOL0900 alone, and by no rule of the 2014 format.</summary>
    [Theory]
    [InlineData("INITIALIZE ADDRESS OF FUNCTION N")]
    [InlineData("SET PP TO ADDRESS OF FUNCTION N")]
    [InlineData("SET ADDRESS OF FUNCTION N TO PP")]
    [InlineData("IF PP = ADDRESS OF FUNCTION N DISPLAY \"X\" END-IF")]
    [InlineData("CALL \"XX\" USING BY CONTENT ADDRESS OF FUNCTION N")]
    public void AFunctionAddressBelow2014_IsTheEditionGateOnly(string statement) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. FNADRCV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  N PIC X(8) VALUE "FNADRF".
        01  PP USAGE PROGRAM-POINTER.
        PROCEDURE DIVISION.
            {statement}
            STOP RUN.
        """, 2002, "COBOL0900");

    /// <summary>§2023:8.3.3.3.3 SR2: the significand of a floating-point literal "may be signed and shall include a decimal point". The
    /// sign of the exponent is part of the character-string and no operator, so the missing point is reported alone; COBOL 85 has no
    /// floating-point literal, and there the sign is an operator without its spaces (§1985:VI.6.2.2).</summary>
    [Theory]
    [InlineData("+1E2", 2002, "COBOL1661")]
    [InlineData("3 * -1E-2", 2014, "COBOL1661")]
    [InlineData("-1E+2", 2023, "COBOL1661")]
    [InlineData("+1E2", 85, "COBOL2993")]
    public void ASignedFloatingLiteralWithoutAPoint_IsTheMissingPointOnly(string expression, int edition, string code) => AssertOnly($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. FLTNOPT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  X PIC 9(4).
        PROCEDURE DIVISION.
        P1.
            COMPUTE X = {expression}.
            STOP RUN.
        """, edition, code);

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
    /// again under §2023:13.18.44.3 SR14 as COBOL1697), and the references to the two items that follow bind: nothing more.</summary>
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
    /// first. §2023:12.3.7.2 prints the symbolic-characters-clause before ORDER TABLE and §2023:5.2.1 binds that sequence,
    /// so the reverse order draws COBOL2987 too, at the clause written late (kb/Work PB7482), and still COBOL5988.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ASymbolicCharacterAsTheOrderingTableLiteral_IsSr11(bool orderTableFirst) => Assert.Equal(
        orderTableFirst ? new[] { "COBOL2987", "COBOL5988" } : new[] { "COBOL5988" }, ErrorCodes($"""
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
        """, 2023).Order(StringComparer.Ordinal));

    /// <summary>§2023:12.3.7.3 SR18: "Literal-7 shall be an alphanumeric or national literal that is not a figurative
    /// constant", and a symbolic-character is one (§2023:8.3.3.6.2 Format 7): the CURRENCY SIGN clause's COBOL0892 under
    /// that rule, not "names no constant entry". The clauses are in §2023:12.3.7.2's sequence (CURRENCY SIGN before the
    /// symbolic-characters-clause, §2023:5.2.1), so the currency string names a symbolic-character declared after it.</summary>
    [Fact]
    public void ASymbolicCharacterAsTheCurrencyString_IsTheFigurativeRule()
    {
        var (ok, errors, _) = EditionHarness.CompileFull("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CURSYM.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                CURRENCY SIGN IS LETTER-A
                SYMBOLIC CHARACTERS LETTER-A IS 66.
            PROCEDURE DIVISION.
                DISPLAY "DONE"
                STOP RUN.
            """, 2023);
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Equal("COBOL0892", error.Code);
        Assert.Contains("this is a figurative constant", error.Message, StringComparison.Ordinal);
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

    // ── A REFERENCE TO A REFUSED DECLARATION (kb/Work PB7440) ─────────────────────────────────────────────────────────
    // The declaration breaks one rule and draws its error; each later reference to the name is that error's consequence
    // and reports nothing (no per-reference cascade, no COBOL2362 internal net). Every program references the refused
    // name more than once, in a sending and a receiving position, so a per-reference report cannot hide.

    /// <summary>§2023:13.18.44.3 SR14: "Data-name-2 shall not be of class object, message-tag, or pointer". Two REDEFINES
    /// entries of a pointer break it once each (COBOL1697 twice); the references to the views and to a view's subordinates
    /// add nothing.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ReferencesToAViewOfAPointer_AddNothing(int edition) =>
        Assert.Equal(["COBOL1697", "COBOL1697"], ErrorCodes("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PTRRED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  P               USAGE POINTER.
        01  PX              REDEFINES P.
            05  PX1         PIC X(4).
            05  PX2         PIC X(4).
        01  PY              REDEFINES P PIC X(8).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY PX
            DISPLAY PX1
            DISPLAY PY
            MOVE "A" TO PX2
            MOVE PY TO PX
            STOP RUN.
        """, edition));

    /// <summary>§2023:13.18.44.3 SR5: "The data description entry for data-name-2 shall not contain an OCCURS clause."
    /// COBOL1701 at the REDEFINES entry, alone, at every edition.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ReferencesToARedefinitionOfATable_AddNothing(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OCCRED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  G.
            05  T           PIC X(3) OCCURS 4.
            05  TR          REDEFINES T PIC X(12).
        01  W               PIC X(12).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY TR
            MOVE TR TO W
            MOVE W TO TR
            STOP RUN.
        """, edition, "COBOL1701");

    /// <summary>§2023:13.18.44.3 SR5: "Neither the original definition nor the redefinition shall include an
    /// occurs-depending table." COBOL0855 at the table, alone.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void ReferencesToARedefinitionOfAnOccursDependingTable_AddNothing(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ODORED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  N               PIC 9.
        01  G.
            05  T           PIC X OCCURS 1 TO 4 DEPENDING ON N.
            05  TR          REDEFINES T PIC X(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY TR
            MOVE "A" TO TR
            STOP RUN.
        """, edition, "COBOL0855");

    /// <summary>§2023:13.18.60.3 SR14: a USAGE POINTER clause "may be specified only for an elementary data item at level
    /// 1" or under a STRONG type declaration. COBOL1724 at the level-05 pointer, alone: the REDEFINES group holding it has
    /// no laid-out area, and the references to the group and to its other member are that one error's consequence.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ReferencesIntoARedefinitionHoldingANestedPointer_AddNothing(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NESTPTR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  A               PIC X(16).
        01  B               REDEFINES A.
            05  P           USAGE POINTER.
            05  Q           PIC X(8).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY B
            DISPLAY Q
            MOVE "A" TO Q
            STOP RUN.
        """, edition, "COBOL1724");

    /// <summary>§2023:13.18.45.3 SR4: "Data-name-2 and data-name-3 shall be names of elementary items or groups of
    /// elementary items in the same record". Each alias whose operand names nothing there is COBOL1655, once; the references
    /// to the aliases add nothing.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void ReferencesToAnUnresolvedRenames_AddNothing(int edition) =>
        Assert.Equal(["COBOL1655", "COBOL1655"], ErrorCodes("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RENBAD.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  G.
            05  A           PIC X(3).
            05  B           PIC X(3).
        66  RN              RENAMES A THRU NOPE.
        66  RM              RENAMES NADA.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY RN
            DISPLAY RM
            MOVE RM TO B
            MOVE B TO RM
            STOP RUN.
        """, edition));

    /// <summary>§2023:13.10.2: data-name-1 of a LENGTH OF operand names a data item. An undefined one refuses the constant
    /// entry (COBOL1547); the references to the constant-name add nothing.</summary>
    [Fact]
    public void ReferencesToAConstantWithNoValue_AddNothing() => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CONBAD.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  K               CONSTANT AS LENGTH OF NOPE.
        01  W               PIC 9(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY K
            MOVE K TO W
            STOP RUN.
        """, 2023, "COBOL1547");

    /// <summary>§2023:13.10.3 SR5: the value of literal-1 shall not be dependent, directly or indirectly, upon the value of
    /// constant-name-1. The cycle is reported once (COBOL1547), and the references to both names on it add nothing.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ReferencesToConstantsOnACycle_AddNothing(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CONCYC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  K1              CONSTANT AS K2.
        01  K2              CONSTANT AS K1.
        01  W               PIC X(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY K1
            MOVE K2 TO W
            STOP RUN.
        """, edition, "COBOL1547");

    /// <summary>A constant-name written as a receiving operand is a mistake of its own whether or not its entry yielded a
    /// value (§2023:13.10.4 GR1: the constant-name substitutes a literal): the refused entry's COBOL1547, then COBOL1548 at the
    /// receiver.</summary>
    [Theory]
    [InlineData("01  K               CONSTANT AS LENGTH OF NOPE.")]
    [InlineData("01  K               CONSTANT AS K2.\n        01  K2              CONSTANT AS K.")]
    public void AConstantWithNoValueAsAReceiver_IsItsOwnMistake(string entries) =>
        Assert.Equal(["COBOL1547", "COBOL1548"], ErrorCodes($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CONRCV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {entries}
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY K
            ADD 1 TO K
            STOP RUN.
        """, 2023));

    /// <summary>A screen-name is no data item: each reference to one where a statement needs a data item identifies no
    /// resource (§2023:8.4.2.1, COBOL1639), once per reference, and its statement adds nothing.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void AReferenceToAScreenNameOutsideAScreenStatement_IsOneDiagnostic(int edition) => Assert.Equal(["COBOL1639", "COBOL1639"], ErrorCodes("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRREF.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  W               PIC X(2).
        SCREEN SECTION.
        01  S1.
            05  LINE 1 COL 1 VALUE "HI".
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE S1 TO W
            MOVE W TO S1
            STOP RUN.
        """, edition));
}
