// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ONE MISTAKE, ONE DIAGNOSTIC — THE ONE ITS RULE NAMES. Each program below breaks exactly one rule, and the compile reports exactly
/// one error, under the code of that rule, saying what the program wrote. The programs are the repros of the diagnostics-reference
/// notes kb/Work PB7361-PB7369 and PB7460-PB7464; the expected code and rule are read from the clause each test cites.
/// </summary>
public sealed class OneMistakeOneDiagnosticTests
{
    /// <summary>The single error of <paramref name="source"/> at <paramref name="edition"/>: it carries <paramref name="code"/>.</summary>
    private static Diagnostic SingleError(string source, int edition, string code)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok);
        var error = Assert.Single(errors);
        Assert.Equal(code, error.Code);
        return error;
    }

    // ── kb/Work PB9765: a PICTURE whose repetition is refused states no size ──────────────────────────────────

    /// <summary>The repetition of a PICTURE names no usable constant (§2023:13.18.40.3 SR6; §2023:13.10.3 SR2), so the item has no size
    /// that §2023:13.18.63.3 SR4 could hold its VALUE literal against, and an item or a constant that takes its length from it has none
    /// either: the one report is the repetition's, or the refused constant's own entry.</summary>
    [Theory]
    [InlineData("01 A PIC X(NOPE) VALUE \"abc\".")]
    [InlineData("01 A PIC 9(NOPE) VALUE 123.")]
    [InlineData("01 KT CONSTANT AS \"t\".\n01 A PIC X(KT) VALUE \"abc\".")]
    [InlineData("01 KU CONSTANT AS NOPE.\n01 A PIC X(KU) VALUE \"abc\".")]
    [InlineData("01 A PIC X(NOPE).\n01 KL CONSTANT AS LENGTH OF A.\n01 B PIC X(KL) VALUE \"abc\".")]
    [InlineData("01 A.\n   02 A1 PIC X.\n   02 A2 PIC X(NOPE).\n01 KL CONSTANT AS LENGTH OF A.\n01 B PIC X(KL) VALUE \"abc\".")]
    [InlineData("SCREEN SECTION.\n01 S1.\n   02 LINE 1 COLUMN 1 PIC X(NOPE) VALUE \"abc\".")]
    public void ARefusedPictureRepetition_IsReportedOnce(string entries)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            SingleError($"       >>SOURCE FORMAT FREE\nIDENTIFICATION DIVISION.\nPROGRAM-ID. PB9765.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
                + $"01 K CONSTANT AS 2.\n{entries}\nPROCEDURE DIVISION.\n    STOP RUN.\n", edition, "COBOL1547");
    }

    /// <summary>A constant that is the length of an item whose description another rule refuses has no value (§2023:13.10.4 GR6), so a statement
    /// that names the constant reports nothing more: the one report is the description's.</summary>
    [Theory]
    [InlineData("01 A PIC X(NOPE).\n01 KL CONSTANT AS LENGTH OF A.", "COBOL1547")]
    [InlineData("01 REC.\n   02 A PIC X(2).\n   02 Z PIC X(KL).\n   66 R RENAMES A THRU NOPE.\n01 KL CONSTANT AS LENGTH OF R.", "COBOL1655")]
    [InlineData("01 REC.\n   02 A PIC X(2).\n   02 B PIC X(NOPE).\n   02 Z PIC X(KL).\n   66 R RENAMES A THRU B.\n01 KL CONSTANT AS LENGTH OF R.", "COBOL1547")]
    public void AConstantOfTheLengthOfARefusedItem_IsReportedAtTheItem(string entries, string code)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            SingleError($"       >>SOURCE FORMAT FREE\nIDENTIFICATION DIVISION.\nPROGRAM-ID. PB9766.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
                + $"{entries}\nPROCEDURE DIVISION.\n    DISPLAY KL.\n    STOP RUN.\n", edition, code);
    }

    /// <summary>The same rule for the printable item of a report group (§2023:13.15.4 GR2 takes over the PICTURE and VALUE clauses).</summary>
    [Fact]
    public void ARefusedPictureRepetitionOfAReportItem_IsReportedOnce() => SingleError("       >>SOURCE FORMAT FREE\n" + """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB9765R.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "PB9765R.TXT".
        DATA DIVISION.
        FILE SECTION.
        FD F REPORT IS R.
        WORKING-STORAGE SECTION.
        01 K CONSTANT AS 2.
        REPORT SECTION.
        RD R.
        01 D TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC X(NOPE) VALUE "abc".
        PROCEDURE DIVISION.
            STOP RUN.
        """, 2023, "COBOL1547");

    // ── kb/Work PB7362: a refused declaration draws no second error at each later use ──────────────────────────

    /// <summary>§2023:12.3.8.3 SR10 refuses a REPOSITORY function-prototype entry that names no function the compilation group or
    /// the external repository defines (COBOL5962); the invocation of that function is its cascade, not a second mistake.</summary>
    [Fact]
    public void UndefinedRepositoryFunction_IsReportedOnce()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINPROG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       FUNCTION DOUBLE-IT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  AMOUNT          PIC 9(3) VALUE 21.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       DISPLAY FUNCTION DOUBLE-IT(AMOUNT)
                       STOP RUN.
                   END PROGRAM MAINPROG.
            """;
        SingleError(source, 2023, "COBOL5962");
    }

    /// <summary>A class whose REPOSITORY interface entry is refused (§2023:12.3.8.3 SR9) reports it once; its IMPLEMENTS clause
    /// naming that interface is the cascade.</summary>
    [Fact]
    public void RefusedRepositoryInterface_IsNotReportedAgainAtImplements()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   INTERFACE-ID. SHAPE.
                   PROCEDURE DIVISION.
                   END INTERFACE SHAPE.
                   IDENTIFICATION DIVISION.
                   CLASS-ID. SQUARE INHERITS FROM BASE.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS BASE.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                       IMPLEMENTS SHAPE.
                   PROCEDURE DIVISION.
                   END OBJECT.
                   END CLASS SQUARE.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        Assert.Single(errors);
        Assert.DoesNotContain(errors, e => e.Code == "COBOL0826");
    }

    /// <summary>USE AFTER EXCEPTION OBJECT naming a class the REPOSITORY refused (§2023:12.3.8.3 SR6) draws the refusal alone.</summary>
    [Fact]
    public void RefusedRepositoryClass_IsNotReportedAgainAtUseExceptionObject()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINPROG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS ORDER-ERROR.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   ERR-SECTION SECTION.
                       USE AFTER EXCEPTION OBJECT ORDER-ERROR.
                   ERR-PARAGRAPH.
                       DISPLAY "ERROR".
                   END DECLARATIVES.
                   MAIN-SECTION SECTION.
                   MAIN-PARAGRAPH.
                       STOP RUN.
                   END PROGRAM MAINPROG.
            """;
        SingleError(source, 2023, "COBOL5962");
    }

    /// <summary>The cascade belongs to the refused DECLARATION, not to its spelling: a second program of the group that names the same
    /// word with no REPOSITORY entry of its own resolves it in its own scope (§2023:8.4.6.4), where nothing declares it, so its
    /// reference is a mistake of its own and is reported — one diagnostic for each of the two mistakes.</summary>
    [Fact]
    public void RefusedRepositoryClass_DoesNotSilenceTheSameWordInAnotherProgram()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. FIRSTPROG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS ORDER-ERROR.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       STOP RUN.
                   END PROGRAM FIRSTPROG.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SECONDPROG.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   ERR-SECTION SECTION.
                       USE AFTER EXCEPTION OBJECT ORDER-ERROR.
                   ERR-PARAGRAPH.
                       DISPLAY "ERROR".
                   END DECLARATIVES.
                   MAIN-SECTION SECTION.
                   MAIN-PARAGRAPH.
                       STOP RUN.
                   END PROGRAM SECONDPROG.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(ok);
        Assert.Equal(2, errors.Count);
        Assert.Single(errors, e => e.Code == "COBOL5962");
        Assert.Single(errors, e => e.Message.Contains("ORDER-ERROR", StringComparison.Ordinal) && e.Code != "COBOL5962");
        Assert.DoesNotContain(errors, e => e.Code == "COBOL2362");
    }

    /// <summary>§2023:13.10.3 SR3 refuses a figurative constant other than ZERO as literal-1 of a constant entry (COBOL1547); the
    /// VALUE clause naming the constant is its cascade.</summary>
    [Fact]
    public void RefusedConstantEntry_IsNotReportedAgainAtItsReference()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. CONSTX.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  FILL-CHAR CONSTANT AS SPACE.
                   01  TITLE-LINE PIC X(5) VALUE FILL-CHAR.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       DISPLAY TITLE-LINE
                       STOP RUN.
            """;
        SingleError(source, 2023, "COBOL1547");
    }

    /// <summary>§2023:13.18.49.3 SR7 refuses a SAME AS naming a subordinate group (COBOL1556); the subject then declares none of
    /// the subordinates the clause would have copied, so `CITY OF SHIP-ADDRESS` is the cascade, not an undefined reference.</summary>
    [Fact]
    public void RefusedSameAs_IsNotReportedAgainAtAQualifiedReference()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SAMEX.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  BILL-ADDRESS.
                       05  CITY-BLOCK.
                           10  CITY PIC X(10).
                   01  SHIP-ADDRESS SAME AS CITY-BLOCK OF BILL-ADDRESS.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       MOVE "X" TO CITY OF SHIP-ADDRESS
                       STOP RUN.
            """;
        SingleError(source, 2023, "COBOL1556");
    }

    /// <summary>kb/Work PB7617: a SAME AS operand refused at its capture draws that refusal alone. §2014:13.18.49.2 SR1 ("Data-name-1
    /// shall not be subscripted") and §2023:13.18.49.3 SR1 ("Data-name-1 shall not be subject to any OCCURS clauses") refuse the
    /// subscripted operand, and the NOTE of §2023:8.4.3.3.3 the reference-modified one (COBOL2024); the subject copies no description,
    /// and the PICTURE-required rule (§2023:13.16.3 SR8, COBOL0881) is not that program's mistake.</summary>
    [Theory]
    [InlineData(2014, "TA (2)")]
    [InlineData(2023, "TA (2)")]
    [InlineData(2014, "TA (1:2)")]
    [InlineData(2023, "TA (1:2)")]
    public void RefusedSameAsOperand_DrawsNoPictureRequiredCascade(int edition, string operand)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SAMEY.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  TT.
                       05  TE OCCURS 2.
                           10  TA PIC X(3).
                   01  C1 SAME AS {operand}.
                   PROCEDURE DIVISION.
                       DISPLAY C1
                       STOP RUN.
            """;
        SingleError(source, edition, "COBOL2024");
    }

    /// <summary>kb/Work PB8598: a fault in a description is the fault of the entry that writes it. "The effect of the SAME AS clause is as
    /// though the data description identified by data-name-1 had been coded in place of the SAME AS clause" (§2002:13.16.47.3 GR1,
    /// §2014:13.18.49.3 GR1, §2023:13.18.49.4 GR1), and its subject writes none of the clauses: the one report names S, wherever the entry
    /// that copies S stands and through however many SAME AS clauses.</summary>
    [Theory]
    [InlineData(2023, "COBOL1566", "01  S PIC S9(4) USAGE PACKED-DECIMAL WITH NO SIGN.")]
    [InlineData(2002, "COBOL0881", "01  S.")]
    [InlineData(2014, "COBOL0881", "01  S.")]
    [InlineData(2023, "COBOL0881", "01  S.")]
    [InlineData(2002, "COBOL2405", "01  S PIC X(3) BLANK WHEN ZERO.")]
    [InlineData(2023, "COBOL2405", "01  S PIC X(3) BLANK WHEN ZERO.")]
    [InlineData(2002, "COBOL2405", "01  S PIC 9(3) JUSTIFIED.")]
    [InlineData(2023, "COBOL2405", "01  S PIC 9(3) JUSTIFIED.")]
    [InlineData(2002, "COBOL1942", "01  S PIC X(3) ALIGNED.")]
    [InlineData(2023, "COBOL1942", "01  S PIC X(3) ALIGNED.")]
    [InlineData(2002, "COBOL2403", "01  S JUSTIFIED. 05  M PIC X(3).")]
    [InlineData(2023, "COBOL2403", "01  S JUSTIFIED. 05  M PIC X(3).")]
    [InlineData(2002, "COBOL0881", "01  S. 05  M USAGE NATIONAL PIC X(3).")]
    [InlineData(2002, "COBOL1724", "01  S USAGE POINTER. 05  M.")]
    [InlineData(2014, "COBOL1724", "01  S USAGE POINTER. 05  M.")]
    [InlineData(2023, "COBOL1724", "01  S USAGE POINTER. 05  M.")]
    [InlineData(2002, "COBOL0900", "01  S USAGE FLOAT-BINARY-32.")]
    [InlineData(2014, "COBOL0900", "01  S SYNCHRONIZED. 05  M PIC 9(3).")]
    public void AFaultOfTheEntrySameAsNames_IsReportedAtThatEntryAlone(int edition, string code, string entries)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SAMEZ.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   {entries.Replace(". 05", ".\n           05", StringComparison.Ordinal)}
                   01  Z SAME AS S.
                   01  G.
                       03  Y SAME AS S.
                       03  X SAME AS Y.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """;
        if (entries.Contains(" 05 ", StringComparison.Ordinal))   // SR7: data-name-1 is an elementary item or a level 1 group
            source = source.Replace("03  X SAME AS Y", "03  X SAME AS Z", StringComparison.Ordinal);
        var error = SingleError(source, edition, code);
        Assert.Matches("'[SM]'", error.ToString());
    }

    /// <summary>A fault of PLACEMENT is the copying entry's own. S is an elementary pointer at level 1, which the USAGE clause permits; Y takes
    /// its description at level 3 of an ordinary group, where §2002:13.16.58.2 SR13, §2014:13.18.60.2 SR14 and §2023:13.18.60.3 SR14 do
    /// not, so Y alone is reported.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void APlacementFaultOfASameAsSubject_IsReportedAtTheSubject(int edition)
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SAMEP.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  S USAGE POINTER.
                   01  Z SAME AS S.
                   01  G.
                       03  Y SAME AS S.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """;
        Assert.Contains("'Y'", SingleError(source, edition, "COBOL1724").Message, StringComparison.Ordinal);
    }

    // ── kb/Work PB9143: a refused declaration has a description of recovery, and its later uses are bound against it ──

    /// <summary>A property method whose header names no usable parameter is refused at that header (COBOL0888, §2023:14.2.2 SR1 for the USING
    /// phrase: "Data-name-1 shall be defined as a level 01 entry or a level 77 entry in the linkage section"). The references to the property
    /// report nothing more, and the compiler goes on.</summary>
    [Theory]
    [InlineData("GET PROPERTY VAL", "RETURNING R", "DISPLAY VAL OF O")]
    [InlineData("GET PROPERTY VAL", "RETURNING R", "MOVE VAL OF O TO W")]
    [InlineData("SET PROPERTY VAL", "USING R", "MOVE 5 TO VAL OF O")]
    [InlineData("SET PROPERTY VAL", "USING R", "MOVE W TO VAL OF O")]
    public void APropertyMethodWithARefusedParameter_IsReportedAtItsHeader(string method, string phrase, string statement)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   CLASS-ID. K INHERITS FROM BASE.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS BASE.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                   PROCEDURE DIVISION.
                   METHOD-ID. {method}.
                   PROCEDURE DIVISION {phrase}.
                       GOBACK.
                   END METHOD.
                   END OBJECT.
                   END CLASS K.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINP.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS K
                       PROPERTY VAL.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  O USAGE OBJECT REFERENCE K.
                   01  W PIC 9(3) VALUE 0.
                   PROCEDURE DIVISION.
                       INVOKE K "NEW" RETURNING O
                       {statement}
                       STOP RUN.
                   END PROGRAM MAINP.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Contains("'R'", SingleError(source, edition, "COBOL0888").Message, StringComparison.Ordinal);
    }

    /// <summary>A header item refused at its own entry leaves no signature: an overriding method and the method it overrides are not also said to
    /// differ in it (COBOL0829, COBOL0838).</summary>
    [Theory]
    [InlineData("GET PROPERTY VAL", "RETURNING R", true)]
    [InlineData("GET PROPERTY VAL", "RETURNING R", false)]
    [InlineData("SPEAK", "RETURNING R", true)]
    [InlineData("SPEAK", "RETURNING R", false)]
    [InlineData("SPEAK", "USING R", true)]
    [InlineData("SPEAK", "USING R", false)]
    public void AMethodWithARefusedHeaderItem_IsNotComparedWithTheOneItOverrides(string method, string phrase, bool overriddenIsRefused)
    {
        string Class(string name, string super, string attribute, bool refused) => $"""
                   IDENTIFICATION DIVISION.
                   CLASS-ID. {name} INHERITS FROM {super}.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS {super}.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                   PROCEDURE DIVISION.
                   METHOD-ID. {method}{attribute}.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01  R {(refused ? "TYPEDEF " : "")}PIC X(6).
                   PROCEDURE DIVISION {phrase}.
                       GOBACK.
                   END METHOD{(method == "SPEAK" ? " SPEAK" : "")}.
                   END OBJECT.
                   END CLASS {name}.

            """;
        string source = Class("K", "BASE", "", overriddenIsRefused) + Class("L", "K", " OVERRIDE", !overriddenIsRefused);
        foreach (int edition in new[] { 2002, 2014, 2023 })
            SingleError(source, edition, "COBOL0888");
    }

    /// <summary>A refused statement stores nothing: the property that a data-pointer SET may not name as its receiver (COBOL0869) is not also
    /// said to be read, which its NO GET phrase would forbid (COBOL0843).</summary>
    [Fact]
    public void ARefusedStatement_SaysNothingOfTheUseOfAProperty()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   CLASS-ID. K INHERITS FROM BASE.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS BASE.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  W PIC 9(3) VALUE 0 PROPERTY WITH NO GET.
                   END OBJECT.
                   END CLASS K.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINP.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS K
                       PROPERTY W.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  O USAGE OBJECT REFERENCE K.
                   01  P USAGE POINTER.
                   PROCEDURE DIVISION.
                       SET W OF O TO P
                       STOP RUN.
                   END PROGRAM MAINP.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
            SingleError(source, edition, "COBOL0869");
    }

    /// <summary>A receiving operand refused for its category is bound out of its statement, which goes on without it: the property it names is not then said to be a sending
    /// operand with no get property method (COBOL0843; §2023:8.4.3.9.3 SR3), which it never was. One statement per place that screens a receiver
    /// and keeps the rest: each arithmetic statement's resultants, DIVIDE's remainder, INSPECT's counter and the varied identifier of PERFORM.</summary>
    [Theory]
    [InlineData("COMPUTE NM OF O = 1 + 1", "COBOL1675")]
    [InlineData("COMPUTE N NM OF O = 1 + 1", "COBOL1675")]
    [InlineData("ADD 1 TO NM OF O", "COBOL1675")]
    [InlineData("ADD 1 2 GIVING NM OF O", "COBOL1675")]
    [InlineData("SUBTRACT 1 FROM NM OF O", "COBOL1675")]
    [InlineData("MULTIPLY 2 BY NM OF O", "COBOL1675")]
    [InlineData("DIVIDE 2 INTO NM OF O", "COBOL1675")]
    [InlineData("DIVIDE 2 INTO 9 GIVING N REMAINDER NM OF O", "COBOL1675")]
    [InlineData("INSPECT X TALLYING NM OF O FOR ALL \"A\"", "COBOL0847")]
    [InlineData("PERFORM VARYING NM OF O FROM 1 BY 1 UNTIL N > 1\n                           CONTINUE\n                       END-PERFORM", "COBOL2120")]
    public void ARefusedReceiver_IsNotSaidToBeASendingProperty(string statement, string code)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   CLASS-ID. K INHERITS FROM BASE.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS BASE.
                   IDENTIFICATION DIVISION.
                   OBJECT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  NM PIC X(3) VALUE "ABC" PROPERTY WITH NO GET.
                   END OBJECT.
                   END CLASS K.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINP.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS K
                       PROPERTY NM.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  O USAGE OBJECT REFERENCE K.
                   01  N PIC 9(3) VALUE 7.
                   01  X PIC X(3) VALUE "ABC".
                   PROCEDURE DIVISION.
                       {statement}
                       STOP RUN.
                   END PROGRAM MAINP.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
            SingleError(source, edition, code);
    }

    /// <summary>§2002:8.4.1.2.2 SR2 refuses the subscript of an item that is no table element. COBOL-2002 admits a subscripted RELATIVE KEY operand,
    /// so the operand is read with the procedure division, and a READ that stores the key is bound after its refusal.</summary>
    [Fact]
    public void ARefusedSubscriptOfTheRelativeKey_IsReportedOnce()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINP.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F ASSIGN TO "pb9143-relative-key.dat"
                           ORGANIZATION RELATIVE
                           ACCESS SEQUENTIAL
                           RELATIVE KEY K (FUNCTION MOD (I, 10)).
                   DATA DIVISION.
                   FILE SECTION.
                   FD  F.
                   01  FR PIC X(4).
                   WORKING-STORAGE SECTION.
                   01  K PIC 9(3).
                   01  I PIC 9(2) VALUE 1.
                   PROCEDURE DIVISION.
                       OPEN INPUT F
                       PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                           READ F
                       END-PERFORM
                       CLOSE F
                       STOP RUN.
            """;
        SingleError(source, 2002, "COBOL2096");
    }

    // ── kb/Work PB7363: the exception-name window is asked only where the EC model exists ───────────────────────

    /// <summary>COBOL-85 has no exception condition model: USE AFTER EXCEPTION CONDITION is the construct the edition lacks
    /// (COBOL0877 through its row), and its exception-name is not also "introduced in a later edition" (COBOL0878).</summary>
    [Fact]
    public void UseAfterExceptionCondition_At85_IsTheConstructGateAlone()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. USECOND.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  QUANTITY        PIC 9 VALUE 9.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   SIZE-HANDLER SECTION.
                       USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
                   SIZE-PARAGRAPH.
                       DISPLAY "SIZE ERROR HANDLED".
                   END DECLARATIVES.
                   MAIN-SECTION SECTION.
                   MAIN-PARAGRAPH.
                       ADD 1 TO QUANTITY
                       STOP RUN.
            """;
        var (ok, errors, _) = EditionHarness.CompileFull(source, 85);
        Assert.False(ok);
        Assert.DoesNotContain(errors, e => e.Code == "COBOL0878");
    }

    // ── kb/Work PB7364: a function definition with no RETURNING ────────────────────────────────────────────────

    /// <summary>§2023:14.2.2 SR3: "The RETURNING phrase shall be specified for a function definition." Reported once, at the
    /// FUNCTION-ID (COBOL1507); the invocation of the function is not also the internal-error net COBOL2362.</summary>
    [Fact]
    public void FunctionWithoutReturning_IsReportedOnceAtItsDefinition()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   FUNCTION-ID. SHOW-IT.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01  N-IN            PIC 9(3).
                   PROCEDURE DIVISION USING N-IN.
                   MAIN-PARAGRAPH.
                       DISPLAY N-IN
                       GOBACK.
                   END FUNCTION SHOW-IT.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINPROG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       FUNCTION SHOW-IT.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  AMOUNT          PIC 9(3) VALUE 21.
                   01  RESULT          PIC 9(3).
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       MOVE FUNCTION SHOW-IT(AMOUNT) TO RESULT
                       STOP RUN.
                   END PROGRAM MAINPROG.
            """;
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Contains(edition == 2002 ? "§2002:14.1.2 SR3" : edition == 2014 ? "§2014:14.2.2 SR3" : "§2023:14.2.2 SR3",
                SingleError(source, edition, "COBOL1507").ToString(), StringComparison.Ordinal);
    }

    // ── kb/Work PB7361: the parser's own hint codes ────────────────────────────────────────────────────────────

    /// <summary>Every OCCURS format that has both prints the KEY phrases before INDEXED BY (§1985:VI.5.8.2, §2023:13.18.38.2):
    /// a KEY phrase after INDEXED BY is reported as that, under COBOL0100, at every edition.</summary>
    [Theory]
    [InlineData(85, "§1985:VI.5.8.2")]
    [InlineData(2002, "§2002:13.16.36.1")]
    [InlineData(2014, "§2014:13.18.38.1")]
    [InlineData(2023, "§2023:13.18.38.2")]
    public void OccursKeyAfterIndexedBy_IsCobol0100(int edition, string rule)
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. KEYPOS.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  PRICE-TABLE.
                       05  PRICE-ENTRY OCCURS 3 TIMES
                               INDEXED BY PX
                               ASCENDING KEY IS PRICE-CODE.
                           10  PRICE-CODE  PIC 9(3).
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       STOP RUN.
            """;
        var error = SingleError(source, edition, "COBOL0100");
        Assert.Contains("ASCENDING KEY is out of place", error.Message, StringComparison.Ordinal);
        Assert.Contains(rule, error.ToString(), StringComparison.Ordinal);
        Assert.DoesNotContain("is not a clause of the data description entry", error.Message, StringComparison.Ordinal);
    }

    /// <summary>BY is an optional word of `[ INDEXED BY { index-name-1 } … ]` (§1985:VI.5.8.2, §2023:13.18.38.2): `INDEXED PX` is
    /// legal, and what `INDEXED.` and `INDEXED BY.` lack is index-name-1.</summary>
    [Theory]
    [InlineData("INDEXED.")]
    [InlineData("INDEXED BY.")]
    public void IndexedWithNoIndexName_NamesTheIndexName(string phrase)
    {
        string source = $$"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. NOINDEX.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  T.
                       05  E PIC X OCCURS 3 {{phrase}}
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       STOP RUN.
            """;
        var error = SingleError(source, 85, "COBOL0310");
        Assert.Contains("at least one index-name", error.Message, StringComparison.Ordinal);
        Assert.DoesNotContain("Missing BY", error.Message, StringComparison.Ordinal);
    }

    /// <summary>The spelling `INDEXED PX` (BY omitted) is the phrase itself, so the program compiles.</summary>
    [Fact]
    public void IndexedWithoutBy_IsAccepted()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. NOBY.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  T.
                       05  E PIC X OCCURS 3 INDEXED PX.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       SET PX TO 1
                       STOP RUN.
            """;
        Assert.True(EditionHarness.Compile(source, 85).Ok);
    }

    /// <summary>A missing TO in MOVE is named by what the parse admits there: "expected TO" (COBOL5506), never a bare COBOL0001.</summary>
    [Fact]
    public void MoveWithoutTo_NamesTo()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. NOTO.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  GREETING PIC X(5).
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       MOVE "HELLO" GREETING
                       STOP RUN.
            """;
        Assert.Contains("expected TO", SingleError(source, 85, "COBOL5506").Message, StringComparison.Ordinal);
    }

    // ── kb/Work PB7366: a broken CALL or report-writer rule is no "not implemented" ─────────────────────────────

    /// <summary>§2023:14.9.4.2: a literal BY CONTENT argument is a program-prototype-format operand (Format 2; Format 3 of
    /// §2002:14.8.4.1), and a CALL selects that format by NESTED or a program-prototype-name — never the AS phrase alone.</summary>
    [Theory]
    [InlineData(2002, "§2002:14.8.4.1 Format 3")]
    [InlineData(2014, "§2014:14.9.4.1 Format 3")]
    [InlineData(2023, "§2023:14.9.4.2 Format 2")]
    public void CallByContentLiteral_WithNoPrototype_IsItsOwnRule(int edition, string rule)
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MAINPROG.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       CALL "SHOWNUM" USING BY CONTENT 5
                       STOP RUN.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. SHOWNUM.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01  NUM-IN          PIC 9.
                   PROCEDURE DIVISION USING NUM-IN.
                   SHOW-PARAGRAPH.
                       DISPLAY NUM-IN
                       GOBACK.
                   END PROGRAM SHOWNUM.
                   END PROGRAM MAINPROG.
            """;
        var error = SingleError(source, edition, "COBOL9500");
        Assert.Contains(rule, error.ToString(), StringComparison.Ordinal);
        Assert.Contains("NESTED or a program-prototype-name", error.Message, StringComparison.Ordinal);
        Assert.NotEqual("COBOL0899", error.Code);
    }

    /// <summary>§1985:XIII.4.3.3 SR1 (§2023:14.9.16.3 SR1): GENERATE data-name-1 names a DETAIL report group. A REPORT HEADING
    /// group there is that rule's violation, COBOL9507.</summary>
    [Theory]
    [InlineData(85, "§1985:XIII.4.3.3 SR1")]
    [InlineData(2023, "§2023:14.9.16.3 SR1")]
    public void GenerateOfAHeadingGroup_IsItsOwnRule(int edition, string rule)
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. RW.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT PRINT-FILE ASSIGN TO "RW.TXT".
                   DATA DIVISION.
                   FILE SECTION.
                   FD  PRINT-FILE REPORT IS SALES-REPORT.
                   REPORT SECTION.
                   RD  SALES-REPORT.
                   01  REPORT-TITLE TYPE IS REPORT HEADING.
                       05  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "TITLE".
                   01  DETAIL-LINE TYPE IS DETAIL.
                       05  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "LINE ".
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       OPEN OUTPUT PRINT-FILE
                       INITIATE SALES-REPORT
                       GENERATE REPORT-TITLE
                       TERMINATE SALES-REPORT
                       CLOSE PRINT-FILE
                       STOP RUN.
            """;
        Assert.Contains(rule, SingleError(source, edition, "COBOL9507").ToString(), StringComparison.Ordinal);
    }

    // ── kb/Work PB7367: USE FOR DEBUGGING ON the DEBUG-ITEM register ───────────────────────────────────────────

    /// <summary>DEBUG-ITEM is identifier-1 of §1985:XV.3.2.2 (§1985:XV.3.2.4 GR10 describes it), so the operand is legal; it is
    /// never a trigger (§1985:XV.3.2.3 SR11 confines its references to a debugging section, and GR1 says no statement in a debugging
    /// section causes one). The program compiles and runs without entering the debugging section.</summary>
    [Theory]
    [InlineData("DEBUG-ITEM")]
    [InlineData("DEBUG-NAME")]
    public void UseForDebuggingOnTheDebugRegister_IsLegalAndNeverATrigger(string register)
    {
        string source = $$"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DBGREG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SOURCE-COMPUTER. X WITH DEBUGGING MODE.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   DEBUG-SECTION SECTION.
                       USE FOR DEBUGGING ON {{register}}.
                   DEBUG-PARAGRAPH.
                       DISPLAY DEBUG-NAME.
                   END DECLARATIVES.
                   MAIN-SECTION SECTION.
                   MAIN-PARAGRAPH.
                       DISPLAY "X"
                       STOP RUN.
            """;
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(source, 85);
        Assert.True(ok, detail);
        Assert.Equal("X", stdout.Trim());
    }

    // ── kb/Work PB7368: a numeric literal as a concatenation operand ───────────────────────────────────────────

    /// <summary>§2023:8.8.3.2 SR1: "Both operands shall be of the same class, either alphanumeric, boolean, or national". A numeric
    /// literal operand is that rule's violation (COBOL1540), not a stray token.</summary>
    [Fact]
    public void NumericConcatenationOperand_IsConcatClassMismatch()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. CATNUM.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  LABEL-TEXT      PIC X(8) VALUE "ITEM " & 12.
                   PROCEDURE DIVISION.
                   MAIN-PARAGRAPH.
                       DISPLAY LABEL-TEXT
                       STOP RUN.
            """;
        var error = SingleError(source, 2023, "COBOL1540");
        Assert.Contains("numeric literal 12", error.Message, StringComparison.Ordinal);
        Assert.Contains("§2023:8.8.3.2 SR1", error.Message, StringComparison.Ordinal);
    }

    // ── kb/Work PB7369: GLOBAL in the exception-name and exception-object formats of USE ───────────────────────

    /// <summary>§2023:14.9.49.2 prints [GLOBAL] in Format 1 (file-exception) and Format 2 (reporting) only. GLOBAL before the
    /// exception-name format is the fault, and the error stands at GLOBAL, not at CONDITION.</summary>
    [Fact]
    public void UseGlobalAfterExceptionCondition_RefusesGlobal()
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. USEGLB.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  QUANTITY        PIC 9 VALUE 9.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   SIZE-HANDLER SECTION.
                       USE GLOBAL AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
                   SIZE-PARAGRAPH.
                       DISPLAY "SIZE ERROR HANDLED".
                   END DECLARATIVES.
                   MAIN-SECTION SECTION.
                   MAIN-PARAGRAPH.
                       ADD 1 TO QUANTITY
                       STOP RUN.
            """;
        var error = SingleError(source, 2023, "COBOL2269");
        Assert.Contains("(9,16)", error.ToString(), StringComparison.Ordinal);
        Assert.Contains("GLOBAL phrase", error.Message, StringComparison.Ordinal);
    }

    // ── kb/Work PB7460, PB7421: the message names the usage the program declared ────────────────────────────────

    /// <summary>§2023:13.18.60.3 SR3: BINARY, COMPUTATIONAL and PACKED-DECIMAL take a numeric PICTURE only. The message names the
    /// usage the entry declares: COMPUTATIONAL for COMPUTATIONAL and for its abbreviation COMP (SR6), never its BINARY
    /// representation.</summary>
    [Theory]
    [InlineData("COMPUTATIONAL", "COMPUTATIONAL")]
    [InlineData("COMP", "COMPUTATIONAL")]
    [InlineData("BINARY", "BINARY")]
    public void UsageNumericOnAlphanumericPicture_NamesTheDeclaredUsage(string usage, string named)
    {
        string source = $$"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. U1.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01  A PIC XX {{usage}}.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """;
        Assert.Contains($"USAGE {named} requires a PICTURE", SingleError(source, 2023, "COBOL0881").Message, StringComparison.Ordinal);
    }

    // ── kb/Work PB7464: an edition-gate message cites the rule, not the register's notes ───────────────────────────

    /// <summary>USE FOR DEBUGGING is an obsolete element of COBOL-85 (the Debug module, §1985:p.XVII-86 obsolete list item 18), so it
    /// draws the obsolete-element warning COBOL0903 (§1985:I.1.5.2.3); WITH DEBUGGING MODE, the Nucleus module's switch for
    /// debugging lines at 85 (§1985:VI.7.1 p1), is not obsolete until COBOL-2002 (§2002:G.2 item 2), where it draws COBOL0903 in
    /// turn. Each warning's text cites the rule; the register's notes on the construct — its version-change-reference row, how
    /// WiseOwl models it, the rows it accompanies — are not in it.</summary>
    [Fact]
    public void ObsoleteElementWarning_CitesTheRuleWithoutRegisterNotes()
    {
        const string source85 = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DBG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SOURCE-COMPUTER. X WITH DEBUGGING MODE.
                   PROCEDURE DIVISION.
                   DECLARATIVES.
                   D SECTION.
                       USE FOR DEBUGGING ON ALL PROCEDURES.
                   END DECLARATIVES.
                   M SECTION.
                   P.
                       STOP RUN.
            """;
        const string source2002 = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DBG.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SOURCE-COMPUTER. X WITH DEBUGGING MODE.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """;
        var at85 = Assert.Single(ObsoleteWarnings(source85, 85));
        Assert.Contains("§1985:XV.2.1.2", at85.Message, StringComparison.Ordinal);
        var at2002 = Assert.Single(ObsoleteWarnings(source2002, 2002));
        Assert.Contains("§2002:G.2 item 2", at2002.Message, StringComparison.Ordinal);
        foreach (string tag in new[] { "VCR", "modeled at", "companion of", "REMOVED", "row 7." })
            Assert.DoesNotContain(tag, at85.Message + at2002.Message, StringComparison.Ordinal);

        static List<Diagnostic> ObsoleteWarnings(string source, int edition) =>
            [.. EditionHarness.CompileFull(source, edition).Warnings.Where(w => w.Code == "COBOL0903")];
    }
}
