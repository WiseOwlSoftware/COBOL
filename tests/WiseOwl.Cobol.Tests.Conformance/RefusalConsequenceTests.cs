// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One mistake gives one message, and a second mistake beside it gives its own. Each program here states its
/// whole list of messages, as <c>code@line</c>, for the refusals whose consequences reach another entry, another statement or another source unit.
/// <see cref="RefusedOperandSweepTests"/> holds the statements that name a refused item.</summary>
public sealed class RefusalConsequenceTests
{
    private static void Reports(string expected, string source, params int[] editions)
    {
        foreach (int edition in editions)
        {
            var errors = EditionHarness.Compile(source, edition, format: InitialReferenceFormat.Free).Diagnostics
                .Select(message => Regex.Match(message.ToString(), @"\((\d+),\d+\): error (COBOL\d+)")).Where(m => m.Success)
                .Select(m => (Line: int.Parse(m.Groups[1].Value, System.Globalization.CultureInfo.InvariantCulture), Code: m.Groups[2].Value))
                .OrderBy(e => e.Line).ThenBy(e => e.Code, StringComparer.Ordinal).Select(e => $"{e.Code}@{e.Line}");
            Assert.Equal($"{edition}: {expected}", $"{edition}: {string.Join(" ", errors)}");
        }
    }

    private static string Program(string data, string statements) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P1.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {data}
        PROCEDURE DIVISION.
        M0.
        {statements}
            STOP RUN.
        """.ReplaceLineEndings("\n");

    // ── A sequence whose order is not known, and a word that names an item although it is reserved ──────────────────────────

    private static string Collated(string sequence, string alphabet) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P1.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS {sequence}.
        SPECIAL-NAMES.
            ALPHABET AB IS {alphabet}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 XX PIC XX.
           88 XX1 VALUES "z" THRU "a".
           88 XX2 VALUES "9" THRU "0".
        PROCEDURE DIVISION.
        M0.
            IF XX1 OR XX2 DISPLAY "A".
            STOP RUN.
        """.ReplaceLineEndings("\n");

    /// <summary>§2023:13.18.63.3 SR26 b) asks whether a range ascends "when ... the runtime collating sequence is known". The sequence of a clause or an alphabet that was
    /// refused, whole or in a part, is not known, so its refusal is the one message, and in a contained program too.</summary>
    [Theory]
    [InlineData("AB", "LATIN-9", "COBOL1907@7")]
    [InlineData("AB", "\"z\" THRU \"a\" ALSO \"A\" \"9\" THRU \"0\"", "COBOL2242@7")]
    [InlineData("AB", "\"z\" THRU \"a\" \"9\" THRU \"0\" \"9\"", "COBOL1906@7")]
    [InlineData("AX", "\"z\" THRU \"a\" \"9\" THRU \"0\"", "COBOL5989@5")]
    [InlineData("AB", "\"z\" THRU \"a\" \"9\" THRU \"0\"", "")]
    [InlineData("AB", "NATIVE", "COBOL2961@11 COBOL2961@12")]
    public void ARefusedCollatingSequence_IsTheOneMessage(string sequence, string alphabet, string expected) =>
        Reports(expected, Collated(sequence, alphabet), 85, 2002, 2014, 2023);

    /// <summary>The same for the alphabet a VALUE clause names itself (§2023:14.7.8 GR2).</summary>
    [Theory]
    [InlineData("LATIN-9", "COBOL1907@7")]
    [InlineData("\"z\" THRU \"a\" ALSO \"A\"", "COBOL2242@7")]
    [InlineData("\"z\" THRU \"a\"", "")]
    public void ARefusedAlphabetOfAValueClause_IsTheOneMessage(string alphabet, string expected) =>
        Reports(expected, Collated("AC", alphabet).Replace("SPECIAL-NAMES.", "SPECIAL-NAMES. ALPHABET AC IS NATIVE", StringComparison.Ordinal)
            .Replace("VALUES \"z\" THRU \"a\".", "VALUES \"z\" THRU \"a\" IN AB.", StringComparison.Ordinal).Replace("\"9\" THRU \"0\".", "\"0\" THRU \"9\".", StringComparison.Ordinal), 2002, 2014, 2023);

    /// <summary>An item whose name is a reserved word (§2023:8.3.2.1 SR1) is reported where it is declared. A reference to it is right, a subscripted one too, and the word is the
    /// keyword wherever its statement or its phrase stands.</summary>
    [Fact]
    public void AReservedWordThatNamesATable_IsReportedAtItsDeclaration()
    {
        Reports("COBOL0901@6", Program("01 T.\n   05 FLOAT-INFINITY PIC X OCCURS 3 VALUE \"b\".\n01 X PIC X.",
            "    MOVE FLOAT-INFINITY (1) TO X.\n    IF FLOAT-INFINITY (2) = \"b\" DISPLAY FLOAT-INFINITY (3)."), 2014, 2023);
        Reports("COBOL0901@5 COBOL0901@6", Program("01 GOBACK PIC X.\n01 NULL PIC X.\n01 X PIC X.\n01 P USAGE POINTER.",
            "    MOVE GOBACK TO X.\n    SET P TO NULL.\n    IF P = NULL GOBACK."), 2002, 2014, 2023);
        Reports("COBOL0901@5 COBOL0901@6 COBOL0901@7", Program("01 RAISE PIC 9 VALUE 1.\n01 RESUME PIC 9 VALUE 2.\n01 EC PIC 9 VALUE 3.",
            "    DISPLAY RAISE RESUME EC.\n    ADD RAISE TO EC RESUME."), 2002, 2014, 2023);
        Reports("COBOL0901@6", Program("01 T.\n   05 COMMIT PIC X OCCURS 3.\n01 X PIC 9 VALUE 1.",
            "    MOVE COMMIT (X + 1) TO X.\n    COMMIT.\n    DISPLAY \"A\" COMMIT (X)."), 2023);
    }

    // ── The level-number (§2023:13.18.33.3 SR5: the values are 1 through 49, 66, 77 and 88; §1985:VI.5.7.3 SR3) ──────────────

    /// <summary>An entry whose level-number is not one has no place in the hierarchy, so F1 has no subordinate entry and its PICTURE is right.</summary>
    [Theory]
    [InlineData("78 F2 VALUE 5.")]
    [InlineData("50 F2 PIC X(3).")]
    [InlineData("50 F2.")]
    public void AnInvalidLevelNumber_MakesNoGroupOfTheEntryBeforeIt(string entry) =>
        Reports("COBOL1746@7", Program($"01 REC1.\n   05 F1 PIC X(3).\n{entry}\n01 AN PIC X(5).", "    MOVE F1 TO AN.\n    MOVE F2 TO AN."), 85, 2002, 2014, 2023);

    [Fact]
    public void AnInvalidLevelNumber_MakesNoTableElementOfItsEntry() =>
        Reports("COBOL1746@7", Program("01 REC1.\n   05 F1 PIC X(3) OCCURS 5.\n   50 F2 PIC X(3).\n01 AN PIC X(5).", "    MOVE F2 TO AN."), 85, 2002, 2014, 2023);

    /// <summary>F2's PICTURE has a mistake of its own (§2023:13.18.40.3), and so has the statement (§2023:8.4.2.1).</summary>
    [Fact]
    public void AnInvalidLevelNumber_HidesNoOtherMistake() =>
        Reports("COBOL1746@7 COBOL1934@7 COBOL1639@11", Program("01 REC1.\n   05 F1 PIC X(3).\n50 F2 PIC 9V9V9.\n01 AN PIC X(5).", "    MOVE NOWHERE TO AN."), 85, 2002, 2014, 2023);

    [Theory]
    [InlineData("50 COLUMN 10 PIC X(5) SOURCE AN.")]
    [InlineData("88 COLUMN 10 PIC X(5) SOURCE AN.")]
    public void AnInvalidLevelNumberInAReportGroup_MakesNoGroupOfTheEntryBeforeIt(string entry) =>
        Reports("COBOL1746@17", $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P1.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT PFL ASSIGN "pf".
            DATA DIVISION.
            FILE SECTION.
            FD PFL REPORT IS R1.
            WORKING-STORAGE SECTION.
            01 AN PIC X(5).
            REPORT SECTION.
            RD R1 PAGE LIMIT 60 LINES.
            01 D1 TYPE DETAIL.
               05 LINE PLUS 1.
                  10 COLUMN 1 PIC X(5) SOURCE AN.
                  {entry}
            PROCEDURE DIVISION.
            M0. STOP RUN.
            """, 85, 2002, 2023);

    // ── Parameter conformance (§2023:14.8.2.3.2, §2023:14.8.3.3) ─────────────────────────────────────────────────────────────

    private static string Function(string a, string b) => $"""
        IDENTIFICATION DIVISION. FUNCTION-ID. FU.
        DATA DIVISION. LINKAGE SECTION.
        01 A {a}.
        01 B {b}.
        01 R PIC 9(3).
        PROCEDURE DIVISION USING A B RETURNING R.
        F0. GOBACK.
        END FUNCTION FU.
        IDENTIFICATION DIVISION. PROGRAM-ID. PM.
        ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION FU.
        DATA DIVISION. WORKING-STORAGE SECTION.
        01 X PIC X(5). 01 N PIC 9(3).
        PROCEDURE DIVISION.
        M0.
            MOVE FU(X X) TO N.
            MOVE FU(X X) TO N.
        END PROGRAM PM.
        """;

    /// <summary>What a refused formal parameter requires of its argument is not known; a formal parameter beside it is compared as ever.</summary>
    [Fact]
    public void ARefusedFormalParameter_IsComparedWithNoArgument()
    {
        Reports("COBOL0808@3", Function("PIC Q", "PIC X(5)"), 2002, 2014, 2023);
        Reports("COBOL0808@3 COBOL2470@15 COBOL2470@16", Function("PIC Q", "PIC 9(3)"), 2002, 2014, 2023);
    }

    [Fact]
    public void ARefusedFormalParameterOfAMethod_IsComparedWithNoArgument() =>
        Reports("COBOL5999@4", """
            IDENTIFICATION DIVISION. CLASS-ID. C1.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M. DATA DIVISION. LINKAGE SECTION.
            01 A TYPE NOTY.
            01 R PIC 9(3).
            PROCEDURE DIVISION USING A RETURNING R.
            END METHOD M.
            END OBJECT. END CLASS C1.
            IDENTIFICATION DIVISION. PROGRAM-ID. PM.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS C1.
            DATA DIVISION. WORKING-STORAGE SECTION. 01 O USAGE OBJECT REFERENCE C1.
            01 X PIC X(5). 01 N PIC 9(3).
            PROCEDURE DIVISION.
            M0.
            INVOKE O "M" USING X RETURNING N.
            END PROGRAM PM.
            """, 2002, 2014, 2023);

    [Theory]
    [InlineData("PIC Q", "PIC 9(3)", "COBOL0808@3")]
    [InlineData("PIC X(5)", "PIC Q", "COBOL0808@4")]
    public void ARefusedItemOfAProgramPrototype_IsComparedWithNoOperand(string a, string r, string expected) =>
        Reports(expected, $"""
            IDENTIFICATION DIVISION. PROGRAM-ID. PR IS PROTOTYPE.
            DATA DIVISION. LINKAGE SECTION.
            01 A {a}.
            01 R {r}.
            PROCEDURE DIVISION USING A RETURNING R.
            END PROGRAM PR.
            IDENTIFICATION DIVISION. PROGRAM-ID. PM.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. PROGRAM PR.
            DATA DIVISION. WORKING-STORAGE SECTION.
            01 X PIC X(5). 01 N PIC 9(3).
            PROCEDURE DIVISION.
            M0.
            CALL PR USING X RETURNING N.
            END PROGRAM PM.
            """, 2002, 2014, 2023);

    [Fact]
    public void ARefusedFormalParameterOfAnOverriddenMethod_IsComparedWithNone() =>
        Reports("COBOL0808@4", """
            IDENTIFICATION DIVISION. CLASS-ID. C0.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M. DATA DIVISION. LINKAGE SECTION.
            01 A PIC Q.
            01 R PIC 9(3).
            PROCEDURE DIVISION USING A RETURNING R.
            END METHOD M.
            END OBJECT. END CLASS C0.
            IDENTIFICATION DIVISION. CLASS-ID. C1 INHERITS FROM C0.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS C0.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE. DATA DIVISION. LINKAGE SECTION. 01 A PIC X(5). 01 R PIC 9(3).
            PROCEDURE DIVISION USING A RETURNING R.
            END METHOD M.
            END OBJECT. END CLASS C1.
            """, 2002, 2014, 2023);

    // ── The items a file description names (§2023:12.4.5.13.3 SR2, §2023:13.18.43.3 SR6) ─────────────────────────────────────

    [Theory]
    [InlineData("PIC Q(3)", "PIC Q(3)", "COBOL0808@6 COBOL0808@7")]
    [InlineData("PIC Q(3)", "PIC X(3)", "COBOL2922@5 COBOL0808@6")]
    [InlineData("PIC X(3)", "PIC Q(3)", "COBOL0863@3 COBOL0808@7")]
    public void ARefusedItemThatAFileNames_IsNotJudgedAsOne(string key, string size, string expected) =>
        Reports(expected, $"""
            IDENTIFICATION DIVISION. PROGRAM-ID. P1.
            ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL.
            SELECT FB ASSIGN "B" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY RK.
            DATA DIVISION. FILE SECTION.
            FD FB RECORD VARYING FROM 5 TO 10 DEPENDING ON RV. 01 RB PIC X(10).
            WORKING-STORAGE SECTION. 01 RK {key}.
            01 RV {size}.
            PROCEDURE DIVISION.
            M0. STOP RUN.
            """, 85, 2002, 2014, 2023);

    // ── INHERITS (§2023:11.3, §2023:11.6) ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>What a class inherits from an undefined class is not known, so no method is missing from it. A name that identifies nothing
    /// is a mistake all the same.</summary>
    [Theory]
    [InlineData("INVOKE SELF \"Q\".", "COBOL0821@1")]
    [InlineData("INVOKE NOWHERE \"Q\".", "COBOL0821@1 COBOL0823@5")]
    public void AnUndefinedSuperclass_LeavesTheMethodsUndecided(string statement, string expected) =>
        Reports(expected, $"""
            IDENTIFICATION DIVISION. CLASS-ID. C1 INHERITS FROM NOBASE.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE. PROCEDURE DIVISION.
            INVOKE SUPER "M".
            {statement}
            END METHOD M.
            END OBJECT. END CLASS C1.
            """, 2002, 2014, 2023);

    [Fact]
    public void AClientOfAClassWithAnUndefinedSuperclass_IsToldNothing() =>
        Reports("COBOL0821@1", """
            IDENTIFICATION DIVISION. CLASS-ID. C1 INHERITS FROM NOBASE.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M. PROCEDURE DIVISION. CONTINUE. END METHOD M.
            END OBJECT. END CLASS C1.
            IDENTIFICATION DIVISION. PROGRAM-ID. PM.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS C1.
            DATA DIVISION. WORKING-STORAGE SECTION. 01 O USAGE OBJECT REFERENCE C1.
            PROCEDURE DIVISION. M0.
            INVOKE C1 "NEW" RETURNING O.
            INVOKE O "INHERITED".
            STOP RUN.
            END PROGRAM PM.
            """, 2002, 2014, 2023);

    [Fact]
    public void AnUndefinedInheritedInterface_LeavesTheMethodsUndecided() =>
        Reports("COBOL0840@1", """
            IDENTIFICATION DIVISION. INTERFACE-ID. I1 INHERITS FROM NOIF.
            PROCEDURE DIVISION.
            METHOD-ID. A. PROCEDURE DIVISION. END METHOD A.
            END INTERFACE I1.
            IDENTIFICATION DIVISION. PROGRAM-ID. PM.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. INTERFACE I1.
            DATA DIVISION. WORKING-STORAGE SECTION. 01 OI USAGE OBJECT REFERENCE I1.
            PROCEDURE DIVISION. M0.
            INVOKE OI "Z".
            STOP RUN.
            END PROGRAM PM.
            """, 2002, 2014, 2023);

    /// <summary>Each class of the circle inherits from itself (§2023:11.3.3 SR4), and its INHERITS clause says so once.</summary>
    [Fact]
    public void ACircleOfSuperclasses_IsReportedAtItsClausesAlone() =>
        Reports("COBOL2791@1 COBOL2791@6", """
            IDENTIFICATION DIVISION. CLASS-ID. C1 INHERITS FROM C2.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS C2.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE. PROCEDURE DIVISION. INVOKE SUPER "M". END METHOD M.
            END OBJECT. END CLASS C1.
            IDENTIFICATION DIVISION. CLASS-ID. C2 INHERITS FROM C1.
            ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS C1.
            OBJECT. PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE. PROCEDURE DIVISION. INVOKE SUPER "M". END METHOD M.
            END OBJECT. END CLASS C2.
            """, 2002, 2014, 2023);

    // ── MOVE (§2023:14.9.25.3 SR1 and Table 16) ─────────────────────────────────────────────────────────────────────────────

    /// <summary>An index data item is no operand of MOVE, and Table 16 has no row or column for it. SPACE is no sender for a numeric receiver
    /// (Table 16), which is a mistake of its own.</summary>
    [Theory]
    [InlineData("MOVE IDX TO AL.", "COBOL0809@10")]
    [InlineData("MOVE SPACE TO IDX.", "COBOL0809@10")]
    [InlineData("MOVE SPACE TO IDX NU.", "COBOL0809@10 COBOL0819@10")]
    public void AnIndexDataItemInAMove_DrawsOneMessage(string statement, string expected) =>
        Reports(expected, Program("01 IDX USAGE INDEX.\n01 AL PIC A(5).\n01 NU PIC 9(5).", statement), 85, 2002, 2014, 2023);

    // ── The type of a function (§2023:15.59.3 AR1 and AR2) ──────────────────────────────────────────────────────────────────

    /// <summary>MAX has the type of its arguments, so arguments that are refused give it none.</summary>
    [Fact]
    public void AFunctionWithRefusedArguments_HasNoTypeToMove()
    {
        const string data = "01 BO PIC 1(5).\n01 NU PIC 9(5).\n01 AN PIC X(5).";
        Reports("COBOL1627@10", Program(data, "    MOVE FUNCTION MAX(BO \"1\") TO AN."), 2002, 2014, 2023);
        Reports("COBOL1627@10 COBOL1639@10", Program(data, "    MOVE FUNCTION MAX(BO \"1\") TO AN NOWHERE."), 2002, 2014, 2023);
        // No row of the table in §2023:15.59.1 is of class object or pointer either; each argument is a mistake of its own.
        Reports("COBOL1627@9 COBOL1627@9", Program("01 OB USAGE OBJECT REFERENCE.\n01 PT USAGE POINTER.\n01 AN PIC X(5).", "").Replace("M0.\n", "M0. MOVE FUNCTION MAX(OB OB) TO AN.\n", StringComparison.Ordinal), 2002, 2014, 2023);
        Reports("COBOL1627@9 COBOL1627@9", Program("01 OB USAGE OBJECT REFERENCE.\n01 PT USAGE POINTER.\n01 AN PIC X(5).", "").Replace("M0.\n", "M0. MOVE FUNCTION MIN(PT PT) TO AN.\n", StringComparison.Ordinal), 2002, 2014, 2023);
        // No argument here is of an excluded class, so the disagreement (AR2) is the mistake.
        Reports("COBOL1627@8", Program("01 NU PIC 9(5).\n01 AN PIC X(5).", "").Replace("M0.\n", "M0. MOVE FUNCTION MAX(NU \"1\") TO AN.\n", StringComparison.Ordinal), 85, 2002, 2014, 2023);
    }

    // ── SEARCH ALL (§2023:14.9.37.3 SR8) ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The table's KEY phrase names nothing, so which items it names is not known.</summary>
    [Theory]
    [InlineData("SEARCH ALL F WHEN F1(UI) = \"A\" CONTINUE.", "COBOL2353@5")]
    [InlineData("SEARCH ALL F WHEN F1(UI) = NOWHERE CONTINUE.", "COBOL2353@5 COBOL1639@8")]
    public void ARefusedKeyPhrase_IsNotAskedForItsKeys(string statement, string expected) =>
        Reports(expected, Program("01 U. 05 F OCCURS 3 ASCENDING KEY NOK INDEXED BY UI. 10 F1 PIC X.", statement), 85, 2002, 2014, 2023);

    // ── A USING or RETURNING operand refused at the header (§2023:14.2.2 SR1 and SR5, §2002:14.2, §2014:14.2) ─────────────

    private const string Linkage = "DATA DIVISION.\nLINKAGE SECTION.\n01 A PIC X.\n01 B PIC X.\n01 R PIC X.";

    private static string Unit(string kind, string name, string header, string body = "G1. GOBACK.") => $"""
        IDENTIFICATION DIVISION.
        {kind}-ID. {name}.
        {Linkage}
        PROCEDURE DIVISION {header}.
        {body}
        END {kind} {name}.

        """.ReplaceLineEndings("\n");

    private static string PrototypeOf(string kind, string name, string header) =>
        Unit(kind, name, header, "").Replace($"{kind}-ID. {name}.", $"{kind}-ID. {name} IS PROTOTYPE.", StringComparison.Ordinal);

    private static string Caller(string repository, string statement, string data = "") => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. {repository}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 X PIC X. 01 Y PIC X. 01 Z PIC X. {data}
        PROCEDURE DIVISION.
        G0. {statement} STOP RUN.
        END PROGRAM M.

        """.ReplaceLineEndings("\n");

    /// <summary>The header of a definition or a prototype names an operand that no linkage entry declares, or one item twice. Its count of formal
    /// parameters, their descriptions and the returning item are then not known, so §2023:10.6.2 SR2 and SR3 (the signatures of a prototype and its
    /// definition), §2023:14.2.2 SR3 (a function has a RETURNING phrase) and §2023:14.8.2 and §2023:14.8.3 (what an activation passes and receives) find nothing
    /// wrong: the report at the header is the one message. Line 8 is the header of the first unit.</summary>
    [Theory]
    [InlineData("USING A BX RETURNING R", "COBOL0888@8")]
    [InlineData("USING A B RETURNING RX", "COBOL0888@8")]
    [InlineData("USING AX BX RETURNING RX", "COBOL0888@8 COBOL0888@8 COBOL0888@8")]
    [InlineData("USING A A RETURNING R", "COBOL2648@8")]
    [InlineData("USING A B RETURNING B", "COBOL2648@8")]
    public void ARefusedHeaderOperand_IsTheOneMessage(string header, string expected)
    {
        const string good = "USING A B RETURNING R";
        foreach (string source in (string[])
        [
            Unit("PROGRAM", "P1", header) + Caller("PROGRAM P1", "CALL P1 USING X Y RETURNING Z."),
            Unit("PROGRAM", "P1", header) + Caller("PROGRAM P1", "CALL P1 USING X BY CONTENT \"Q\" RETURNING Z. CALL P1 USING X \"Q\" RETURNING Z."),
            Unit("FUNCTION", "F1", header) + Caller("FUNCTION F1", "MOVE FUNCTION F1(X, Y) TO Z. DISPLAY F1(X, \"Q\")."),
            Unit("FUNCTION", "F1", header, "G1. MOVE FUNCTION F1(A, B) TO R. GOBACK."),
            PrototypeOf("PROGRAM", "P1", header) + Unit("PROGRAM", "P1", good),
            PrototypeOf("FUNCTION", "F1", header) + Unit("FUNCTION", "F1", good),
            Unit("PROGRAM", "P1", header) + Unit("PROGRAM", "P2", good) + Caller("PROGRAM P1 PROGRAM P2", "SET PP TO ADDRESS OF PROGRAM P1.",
                "01 PT TYPEDEF USAGE PROGRAM-POINTER TO P2. 01 PP TYPE PT."),
        ])
            Reports(expected, source, 2002, 2014, 2023);
        // The definition is the unit in error, and the prototype before it is right: 10 lines come before the definition.
        foreach (string kind in (string[])["PROGRAM", "FUNCTION"])
            Reports(Regex.Replace(expected, "@8", "@18"), PrototypeOf(kind, "U1", good) + Unit(kind, "U1", header), 2002, 2014, 2023);
    }

    /// <summary>The half of the header that has no refused operand is still compared, a function whose header has no RETURNING phrase still lacks one, and an
    /// undefined name among the arguments is a mistake of its own.</summary>
    [Fact]
    public void ARefusedHeaderOperand_HidesNoOtherMistake()
    {
        string caller(string statement) => Caller("PROGRAM P1", statement);
        Reports("COBOL0888@8 COBOL1736@20", Unit("PROGRAM", "P1", "USING A BX RETURNING R") + caller("CALL P1 USING X Y."), 2002, 2014, 2023);
        Reports("COBOL0888@8 COBOL1684@20", Unit("PROGRAM", "P1", "USING A B RETURNING RX") + caller("CALL P1 USING X RETURNING Z."), 2002, 2014, 2023);
        Reports("COBOL0888@8 COBOL1639@20", Unit("PROGRAM", "P1", "USING A BX RETURNING R") + caller("CALL P1 USING NOWHERE Y RETURNING Z."), 2002, 2014, 2023);
        Reports("COBOL0888@8 COBOL1639@20", Unit("FUNCTION", "F1", "USING A BX RETURNING R") + Caller("FUNCTION F1", "MOVE FUNCTION F1(NOWHERE, Y) TO Z."),
            2002, 2014, 2023);
        Reports("COBOL1507@2 COBOL0888@8", Unit("FUNCTION", "F1", "USING A BX"), 2002, 2014, 2023);
        Reports("COBOL1513@2 COBOL0888@18", PrototypeOf("PROGRAM", "P1", "USING A RETURNING R") + Unit("PROGRAM", "P1", "USING A B RETURNING RX"), 2002, 2014, 2023);
        Reports("COBOL1513@2 COBOL0888@18", PrototypeOf("PROGRAM", "P1", "USING A B") + Unit("PROGRAM", "P1", "USING A BX RETURNING R"), 2002, 2014, 2023);
    }

    /// <summary>A method: an invocation in each form, and a contained program called AS NESTED.</summary>
    [Theory]
    [InlineData("USING A BX RETURNING R", "COBOL0888")]
    [InlineData("USING A B RETURNING RX", "COBOL0888")]
    [InlineData("USING A A RETURNING R", "COBOL2648")]
    [InlineData("USING A B RETURNING B", "COBOL2648")]
    public void ARefusedHeaderOperandOfAMethodOrAContainedProgram_IsTheOneMessage(string header, string code)
    {
        string method = $"""
            IDENTIFICATION DIVISION.
            CLASS-ID. KC INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY. CLASS BASE.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. MM.
            {Linkage}
            PROCEDURE DIVISION {header}.
            G1. GOBACK.
            END METHOD MM.
            END OBJECT.
            END CLASS KC.

            """.ReplaceLineEndings("\n");
        Reports($"{code}@16", method + Caller("CLASS KC", "INVOKE O \"MM\" USING X Y RETURNING Z. MOVE O :: \"MM\" (X, Y) TO Z.", "01 O OBJECT REFERENCE KC."), 2002, 2014, 2023);
        Reports($"{code}@16 COBOL1639@30", method + Caller("CLASS KC", "INVOKE O \"MM\" USING NOWHERE Y RETURNING Z.", "01 O OBJECT REFERENCE KC."), 2002, 2014, 2023);
        string nested = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. M.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X PIC X. 01 Y PIC X. 01 Z PIC X.
            PROCEDURE DIVISION.
            G0. CALL "N" AS NESTED USING X Y RETURNING Z. STOP RUN.

            """.ReplaceLineEndings("\n") + Unit("PROGRAM", "N", header) + "END PROGRAM M.\n";
        Reports($"{code}@15", nested, 2002, 2014, 2023);
    }

    // ── A fault in a declarative section (§2023:14.3, §1985:IV 6.4.1.1) ─────────────────────────────────────────

    private static string WithDeclaratives(string declarative) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MAINP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 S PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
        DP.
        {declarative}
            MOVE 1 TO S.
        D2 SECTION.
            USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
        DQ.
            MOVE NOWHERE TO S.
        END DECLARATIVES.
        MAIN SECTION.
        P1.
            CALL "SUB1".
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SUB1.
        PROCEDURE DIVISION.
        P1.
            DISPLAY "SUB1".
        END PROGRAM SUB1.
        END PROGRAM MAINP.
        """.ReplaceLineEndings("\n");

    /// <summary>The key word DECLARATIVES begins the procedure division, whatever stands wrong in one of its sections: the fault is its own message, END
    /// DECLARATIVES still ends the declaratives and END PROGRAM the program, and a syntax fault in a later section is reported too.</summary>
    [Theory]
    [InlineData("    AT DISPLAY \"I-O\".", "COBOL5506@11")]
    [InlineData("    DISPLAY \"A\". TO S.", "COBOL5506@11")]
    [InlineData("    1 TO S.", "COBOL5506@11")]
    [InlineData("    WORD TO S.", "COBOL5506@11")]
    [InlineData("LENGTH TO S.", "COBOL0901@11")]
    [InlineData("LENGTH DISPLAY \"A\".", "COBOL0901@11")]
    [InlineData("    ELSE MOVE 1 TO S.", "COBOL9642@11")]
    [InlineData("    END-IF.", "COBOL0306@11")]
    [InlineData("    \"A\".", "COBOL5506@11")]
    public void AFaultInADeclarativeSection_IsTheOneMessage(string sentence, string expected)
    {
        string source = WithDeclaratives(sentence);
        Reports(expected, source.Replace("NOWHERE", "2", StringComparison.Ordinal), 85, 2002, 2014, 2023);
        Reports($"{expected} COBOL5506@16", source.Replace("MOVE NOWHERE TO S", "MOVE TO S", StringComparison.Ordinal), 85, 2002, 2014, 2023);
    }

    /// <summary>A fault in the header of a declarative section, or in its USE statement, leaves the sections after it declarative.</summary>
    [Theory]
    [InlineData("D1 SECTION.", "D1 SECTIO.")]
    [InlineData("D1 SECTION.", "AT SECTION.")]
    [InlineData("USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.", "USE AFTER STANDARD EXCEPTION PROCEDURE ON NUMERIC.")]
    public void AFaultInADeclarativeSectionHeader_LeavesTheDeclarativesOpen(string right, string wrong)
    {
        string source = WithDeclaratives("    CONTINUE.").Replace("NOWHERE", "2", StringComparison.Ordinal);
        int at = source.IndexOf(right, StringComparison.Ordinal);
        foreach (int edition in (int[])[85, 2002, 2014, 2023])
        {
            var errors = EditionHarness.Compile(source.Remove(at, right.Length).Insert(at, wrong), edition, format: InitialReferenceFormat.Free).Diagnostics
                .Select(message => message.ToString()).Where(message => message.Contains(": error COBOL", StringComparison.Ordinal)).ToList();
            Assert.True(errors.Count == 1 && Regex.IsMatch(errors[0], @"\((8|9),"), $"{edition}: {string.Join("\n", errors)}");
        }
    }
}
