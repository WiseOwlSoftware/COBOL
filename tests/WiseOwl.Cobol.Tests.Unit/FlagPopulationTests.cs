// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The CONSTRUCT POPULATION of the migration-flagging detectors (ISO §2023:7.3.14.4 / §2023:7.3.15.4 GR4): which constructs each
/// FLAG-02 / FLAG-14 option flags is the rule's own population, not whatever a syntactic proxy happens to see.
/// One test per population edge, each paired with the neighbour it must NOT flag; every
/// expected warning is derived from the cited clause and asserted at its own source line, because a warning that names
/// no location, or collapses into an identical one, flags nothing a programmer can find.
/// <para>Programs are fixed-form with the code in area B. <see cref="FlagDirectiveTests.CompileWarnings"/> compiles
/// each at COBOL-2023 (the superset; both directives are processed there) and returns the warnings.</para>
/// </summary>
public sealed class FlagPopulationTests
{
    private static string Src(params string[] lines) => string.Concat(lines.Select(l => "       " + l + "\n"));

    /// <summary>The 1-based line of the first source line containing <paramref name="text"/>.</summary>
    private static int LineOf(string source, string text) =>
        Array.FindIndex(source.Split('\n'), l => l.Contains(text, StringComparison.Ordinal)) + 1;

    private static IReadOnlyList<Diagnostic> Warnings(string source, string code) =>
        [.. FlagDirectiveTests.CompileWarnings(source).Where(w => w.Code == code)];

    private static bool AtLine(string warning, int line) =>
        warning.Contains($"flag.cob({line},", StringComparison.Ordinal);

    /// <summary>The 1-based source line a warning is positioned at.</summary>
    private static int WarningLine(string warning) =>
        int.Parse(Regex.Match(warning, @"flag\.cob\((\d+),").Groups[1].Value);

    // ── FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b): "A TURN directive for EC-ALL, EC-PROGRAM,
    //    EC-PROGRAM-ARG-OMITTED, or EC-PROGRAM-NOT-FOUND shall be flagged if 1. the source element calls any
    //    function, or 2. the source element invokes any method." A source element is "source unit excluding any
    //    contained source units" (§2023:3.164). ──

    private const string FlagB = ">>FLAG-02 EC-PROGRAM-EXCEPTIONS ON";

    [Fact]
    public void EcProgram_EachQualifyingTurnIsFlaggedAtItsOwnLine()
    {
        // The warning carries a location: two identical unlocated warnings would collapse into ONE.
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. TWOTURN.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 X PIC X(3) VALUE \"abc\".", "01 Y PIC X(3).", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM CHECKING ON",
            "    MOVE FUNCTION UPPER-CASE(X) TO Y.",
            ">>TURN EC-PROGRAM-NOT-FOUND CHECKING ON",
            "    DISPLAY Y.", "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Equal(2, warnings.Count);
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "EC-PROGRAM CHECKING")));
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "EC-PROGRAM-NOT-FOUND CHECKING")));
    }

    [Fact]
    public void EcProgram_ATurnBeforeTheIdentificationDivision_BelongsToTheUnitThatFollowsIt()
    {
        // A TURN before IDENTIFICATION DIVISION is in no unit's span, so it would never be flagged. §2023:7.3.25.4 GR6:
        // a TURN applies to the text that follows it — the element it governs is the one it is flagged for.
        string body = "IDENTIFICATION DIVISION.|PROGRAM-ID. TURNFIRST.|DATA DIVISION.|WORKING-STORAGE SECTION.|"
            + "01 X PIC X(3) VALUE \"abc\".|01 Y PIC X(3).|PROCEDURE DIVISION.|{STMT}|    DISPLAY Y.|    STOP RUN.";
        string Program(string stmt) => Src([FlagB, ">>TURN EC-PROGRAM CHECKING ON", ..body.Replace("{STMT}", stmt).Split('|')]);

        string withCall = Program("    MOVE FUNCTION UPPER-CASE(X) TO Y.");
        var flagged = Warnings(withCall, "COBOL1620");
        Assert.Single(flagged);
        Assert.True(AtLine(flagged[0].ToString(), 2), flagged[0].ToString());

        Assert.Empty(Warnings(Program("    MOVE X TO Y."), "COBOL1620"));
    }

    [Fact]
    public void EcProgram_ContainedProgramIsItsOwnSourceElement()
    {
        // §2023:3.164: the contained program is a source element of its own, so the container's TURN is not flagged for a
        // call that only the containee makes — and the containee's TURN is. It would also crash (the pass
        // reading the Start token of the synthetic context a contained program is bound over).
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. OUTERP.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 X PIC X(3) VALUE \"abc\".", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM CHECKING ON",
            "    CALL \"INNERP\".", "    STOP RUN.",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. INNERP.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 Y PIC X(3).", "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON",
            "    MOVE FUNCTION UPPER-CASE(\"a\") TO Y.", "    EXIT PROGRAM.",
            "END PROGRAM INNERP.", "END PROGRAM OUTERP.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-PROGRAM-ARG-OMITTED CHECKING")), warnings[0].ToString());
    }

    [Fact]
    public void EcProgram_AFunctionWrittenWithoutTheKeyword_IsStillACall()
    {
        // §2023:12.3.8.4 GR13 / §2023:8.4.3.2.3 SR2: "intrinsic-function-name-1 may be specified as a function-identifier without
        // being preceded by the keyword FUNCTION" — a function reference all the same. Only the binder can tell it
        // from a subscripted data item.
        string Program(string stmt) => Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. NOKEYWD.", "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.",
            "REPOSITORY.", "    FUNCTION ALL INTRINSIC.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 X PIC X(3) VALUE \"abc\".", "01 Y PIC X(3).", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM CHECKING ON", stmt, "    DISPLAY Y.", "    STOP RUN.");

        string source = Program("    MOVE UPPER-CASE(X) TO Y.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-PROGRAM CHECKING")), warnings[0].ToString());

        // The REPOSITORY paragraph alone is no call.
        Assert.Empty(Warnings(Program("    MOVE X TO Y."), "COBOL1620"));
    }

    [Theory]
    [InlineData("    MOVE TB(FUNCTION LENGTH(X)) TO Y.", "")]
    [InlineData("    MOVE TB(LENGTH(X)) TO Y.", "REPOSITORY.|    FUNCTION ALL INTRINSIC.")]
    public void EcProgram_AFunctionInsideASubscript_IsACall(string stmt, string repository)
    {
        // The subscript is a captured token group with no FunctionCall node of its own; the renderer that recognizes the
        // function records its head token.
        string source = Src([
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. INSUBS.",
            .. (repository.Length == 0 ? [] : new[] { "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION." }.Concat(repository.Split('|'))),
            "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 X PIC X(3) VALUE \"abc\".", "01 T.",
            "   05 TB OCCURS 5 PIC X.", "01 Y PIC X.", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM CHECKING ON", stmt, "    DISPLAY Y.", "    STOP RUN."]);
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-PROGRAM CHECKING")), warnings[0].ToString());
    }

    [Fact]
    public void EcProgram_EachMethodIsItsOwnSourceElement()
    {
        // §2023:3.164 + §2023:7.3.14.4 GR4 b 2: GO1 invokes a method, GO2 invokes nothing. The old walk recorded calls only inside
        // a programUnit, so a method's call and invoke were invisible and neither TURN was flagged.
        string source = Src(
            "IDENTIFICATION DIVISION.", "CLASS-ID. FLGMETH.", "FACTORY.", "PROCEDURE DIVISION.",
            "IDENTIFICATION DIVISION.", "METHOD-ID. GO1.", "DATA DIVISION.", "LOCAL-STORAGE SECTION.",
            "01 X PIC X(3) VALUE \"abc\".", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM CHECKING ON",
            "    INVOKE SELF \"GO2\".",
            "END METHOD GO1.",
            "IDENTIFICATION DIVISION.", "METHOD-ID. GO2.", "DATA DIVISION.", "LOCAL-STORAGE SECTION.",
            "01 Y PIC X(3) VALUE \"abc\".", "PROCEDURE DIVISION.",
            ">>TURN EC-PROGRAM-NOT-FOUND CHECKING ON",
            "    DISPLAY Y.",
            "END METHOD GO2.", "END FACTORY.", "END CLASS FLGMETH.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-PROGRAM CHECKING")), warnings[0].ToString());
    }

    [Fact]
    public void EcProgram_AFunctionCalledInAMethod_FlagsThatMethodsTurn()
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "CLASS-ID. FLGMETF.", "FACTORY.", "PROCEDURE DIVISION.",
            "IDENTIFICATION DIVISION.", "METHOD-ID. GO1.", "DATA DIVISION.", "LOCAL-STORAGE SECTION.",
            "01 X PIC X(3) VALUE \"abc\".", "01 Y PIC X(3).", FlagB, "PROCEDURE DIVISION.",
            ">>TURN EC-ALL CHECKING ON",
            "    MOVE FUNCTION UPPER-CASE(X) TO Y.", "    DISPLAY Y.",
            "END METHOD GO1.", "END FACTORY.", "END CLASS FLGMETF.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-ALL CHECKING")), warnings[0].ToString());
    }

    [Fact]
    public void EcProgram_AnObjectPropertyReference_InvokesTheAccessorMethod()
    {
        // §2023:8.4.3.9.4 GR1: a property reference occurrence IS an invocation of the get (or set) property method, though the
        // text `BAL OF A` is a qualified data reference. The program invokes nothing else (the object arrives as a
        // parameter), so the property reference alone makes its TURN qualify.
        string Program(string stmt) => Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. PROPCALL.", "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.",
            "REPOSITORY.", "    CLASS CFLGPROP", "    PROPERTY BAL.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 N PIC 9(5).", "LINKAGE SECTION.", "01 A USAGE OBJECT REFERENCE CFLGPROP.", FlagB,
            "PROCEDURE DIVISION USING A.", ">>TURN EC-PROGRAM CHECKING ON", stmt, "    GOBACK.",
            "END PROGRAM PROPCALL.", "",
            "IDENTIFICATION DIVISION.", "CLASS-ID. CFLGPROP INHERITS FROM BASE.", "ENVIRONMENT DIVISION.",
            "CONFIGURATION SECTION.", "REPOSITORY.", "    CLASS BASE.", "IDENTIFICATION DIVISION.", "OBJECT.",
            "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 BAL PIC 9(5) VALUE 100 PROPERTY.",
            "PROCEDURE DIVISION.", "END OBJECT.", "END CLASS CFLGPROP.");

        string source = Program("    MOVE BAL OF A TO N.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "EC-PROGRAM CHECKING")), warnings[0].ToString());

        Assert.Empty(Warnings(Program("    MOVE 1 TO N."), "COBOL1620"));
    }

    // ── FLAG-02 d MOVE-TO-SAME-NAME (§2023:7.3.14.4 GR4d): flagged when the operands are described by the same DDE and
    //    1. "the operands are of category alphanumeric-edited" — a reference-modified operand is category alphanumeric
    //    (§2023:8.4.3.3.4 GR6 a), or 2. the DDE has a subordinate OCCURS … DEPENDING whose object is subordinate to it. ──

    private static string MoveProgram(string entries, string stmt) => Src([
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGMVR.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
        .. entries.Split('|'), "PROCEDURE DIVISION.", ">>FLAG-02 MOVE-TO-SAME-NAME ON", stmt, "    STOP RUN."]);

    [Fact]
    public void MoveToSameName_ReferenceModifiedAlphanumericEditedOperands_AreCategoryAlphanumeric()
    {
        const string entry = "01 AE PIC X(3)BX(3) VALUE \"ABC DEF\".";
        Assert.Empty(Warnings(MoveProgram(entry, "    MOVE AE(1:3) TO AE(5:3)."), "COBOL1620"));
        Assert.Empty(Warnings(MoveProgram(entry, "    MOVE AE TO AE(5:3)."), "COBOL1620"));
        Assert.Single(Warnings(MoveProgram(entry, "    MOVE AE TO AE."), "COBOL1620"));
    }

    [Fact]
    public void MoveToSameName_SubordinateOdo_IsFlagged_AndNotForAReferenceModifiedOperand()
    {
        // §2023:14.6.10: "the unique data item produced by reference modification is not considered to be the same data
        // description entry as any other data description entry", so the first condition of the flag does not hold.
        const string entries = "01 G.|   05 CNT PIC 9 VALUE 3.|   05 T OCCURS 1 TO 5 DEPENDING ON CNT PIC X.";
        Assert.Single(Warnings(MoveProgram(entries, "    MOVE G TO G."), "COBOL1620"));
        Assert.Empty(Warnings(MoveProgram(entries, "    MOVE G(1:2) TO G(3:2)."), "COBOL1620"));
        Assert.Empty(Warnings(MoveProgram(entries, "    MOVE G TO G(3:2)."), "COBOL1620"));
    }

    [Fact]
    public void MoveToSameName_InAContainedProgram_ResolvesInThatProgramsScope()
    {
        // The pass selected a unit's name scope through the outermost program's context only, so a contained program's
        // operands were resolved (to nothing) in its container's scope and its MOVE was never flagged.
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. OUTER1.", "PROCEDURE DIVISION.",
            "    CALL \"INNER1\".", "    STOP RUN.",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. INNER1.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 AE PIC X(3)BX(3) VALUE \"ABC DEF\".", "PROCEDURE DIVISION.",
            ">>FLAG-02 MOVE-TO-SAME-NAME ON", "    MOVE AE TO AE.", "    EXIT PROGRAM.",
            "END PROGRAM INNER1.", "END PROGRAM OUTER1.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "MOVE AE TO AE")), warnings[0].ToString());
    }

    // ── FLAG-14 b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b): a compile-time arithmetic expression "may be
    //    specified in the DEFINE and EVALUATE directives, in a constant conditional expression, and in a constant
    //    entry" (§2023:7.3.6.1). ──

    [Fact]
    public void CompileTimeArithmetic_ConstantEntryExpression_IsFlagged_ALiteralIsNot()
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGCONST.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            ">>FLAG-14 COMPILE-TIME-ARITHMETIC-EXPRESSIONS ON",
            "01 K1 CONSTANT AS 5 * 2.", "01 K2 CONSTANT AS 7.",
            "PROCEDURE DIVISION.", "    DISPLAY K1 K2.", "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "K1 CONSTANT")), warnings[0].ToString());
    }

    [Fact]
    public void CompileTimeArithmetic_ConstantEntryExpression_IsNotFlagged_WhenTheOptionIsOff()
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGCOFF.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            ">>FLAG-14 COMPILE-TIME-ARITHMETIC-EXPRESSIONS OFF",
            "01 K1 CONSTANT AS 5 * 2.",
            "PROCEDURE DIVISION.", "    DISPLAY K1.", "    STOP RUN.");
        Assert.Empty(Warnings(source, "COBOL1621"));
    }

    // ── FLAG-14 i REF-MOD-ZERO-LENGTH (§2023:7.3.15.4 GR4i): "A reference modification of a data-item shall be flagged" — the
    //    reference modification of a function's RESULT is not a data item's. ──

    [Theory]
    [InlineData("    MOVE W(2:2) TO R.", true)]
    [InlineData("    MOVE FUNCTION UPPER-CASE(W)(2:2) TO R.", false)]
    [InlineData("    MOVE FUNCTION UPPER-CASE(W(1:2)) TO R.", true)]   // the argument W(1:2) is a data item's
    public void RefModZeroLength_FlagsAReferenceModificationOfADataItem_NotOfAFunctionResult(string stmt, bool flagged)
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGREFM.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            "01 W PIC X(5) VALUE \"HELLO\".", "01 R PIC X(3).", "PROCEDURE DIVISION.",
            ">>TURN EC-BOUND-REF-MOD CHECKING ON", ">>FLAG-14 REF-MOD-ZERO-LENGTH ON", stmt, "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1621");
        if (!flagged) { Assert.Empty(warnings); return; }
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "MOVE ")), warnings[0].ToString());
    }

    // ── FLAG-14 d I-O-DECLARATIVE (§2023:7.3.15.4 GR4d): "An input-output statement that can be specified with an INVALID
    //    KEY phrase" — REWRITE shall not specify it for a relative file in sequential access mode (§2023:14.9.35.3 SR2) and
    //    DELETE RECORD shall not for a file in sequential access mode (§2023:14.9.10.3 SR2). ──

    private static string InvalidKeyProgram(string selectTail, string stmt) => Src([
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGINV.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.", "    SELECT F ASSIGN TO \"f.dat\"", .. selectTail.Split('|'),
        "DATA DIVISION.", "FILE SECTION.", "FD F.", "01 F-REC.", "   05 F-KEY PIC X(4).",
        "WORKING-STORAGE SECTION.", "01 RK PIC 9(4).", "PROCEDURE DIVISION.",
        "DECLARATIVES.", "D-SEC SECTION.", "    USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.",
        "D-PARA.", "    DISPLAY \"E\".", "END DECLARATIVES.", "MAIN SECTION.", "M.",
        ">>FLAG-14 I-O-DECLARATIVE ON", "    OPEN I-O F.", stmt, "    CLOSE F.", "    STOP RUN."]);

    private const string RelativeSequential =
        "    ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL|    RELATIVE KEY IS RK.";
    private const string RelativeDynamic =
        "    ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC|    RELATIVE KEY IS RK.";
    private const string IndexedSequential =
        "    ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL|    RECORD KEY IS F-KEY.";
    private const string IndexedDynamic =
        "    ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC|    RECORD KEY IS F-KEY.";

    [Theory]
    [InlineData(RelativeSequential, "    REWRITE F-REC.", false)]   // §2023:14.9.35.3 SR2: no INVALID KEY on this file
    [InlineData(RelativeSequential, "    DELETE F.", false)]        // §2023:14.9.10.3 SR2: sequential access mode
    [InlineData(IndexedSequential, "    DELETE F.", false)]        // §2023:14.9.10.3 SR2: sequential access mode
    [InlineData(IndexedSequential, "    REWRITE F-REC.", true)]    // an indexed file may take the phrase in any access mode
    [InlineData(RelativeDynamic, "    REWRITE F-REC.", true)]
    [InlineData(RelativeDynamic, "    DELETE F.", true)]
    [InlineData(IndexedDynamic, "    DELETE F.", true)]
    [InlineData(IndexedSequential, "    WRITE F-REC.", true)]      // §2023:14.9.51.3 SR3: format 2 for every keyed file
    // The INVALID KEY phrase is one phrase and its NOT twin another: a statement with only the NOT phrase is without it.
    [InlineData(IndexedDynamic, "    WRITE F-REC NOT INVALID KEY CONTINUE.", true)]
    [InlineData(IndexedDynamic, "    REWRITE F-REC NOT INVALID KEY CONTINUE.", true)]
    [InlineData(IndexedDynamic, "    DELETE F NOT INVALID KEY CONTINUE.", true)]
    [InlineData(IndexedDynamic, "    START F NOT INVALID KEY CONTINUE.", true)]
    [InlineData(IndexedDynamic, "    READ F NOT INVALID KEY CONTINUE.", true)]
    [InlineData(IndexedDynamic, "    READ F INVALID KEY CONTINUE NOT INVALID KEY CONTINUE.", false)]
    [InlineData(IndexedDynamic, "    READ F NEXT NOT AT END CONTINUE.", false)]   // the AT END rule asks for INPUT or I-O; this one is OUTPUT
    public void IoDeclarative_FlagsOnlyTheStatementsThatCanTakeAnInvalidKeyPhrase(string selectTail, string stmt, bool flagged)
    {
        string source = InvalidKeyProgram(selectTail, stmt);
        var warnings = Warnings(source, "COBOL1621");
        if (!flagged) { Assert.Empty(warnings); return; }
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, stmt.Trim())), warnings[0].ToString());
    }

    // A declarative "is specified" for a contained program's statement when the statement can select it: its own, or one its
    // container writes with the GLOBAL phrase (§2023:14.9.49.4 GR4), never another.
    [Theory]
    [InlineData("GLOBAL ", "    READ Q.", true)]
    [InlineData("GLOBAL ", "    READ Q NOT AT END CONTINUE.", true)]
    [InlineData("GLOBAL ", "    READ Q AT END CONTINUE.", false)]
    [InlineData("", "    READ Q.", false)]
    public void IoDeclarative_AContainedPrograms_IsItsOwnOrAContainersGlobalOne(string global, string stmt, bool flagged)
    {
        string source = Src([
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGDCL.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT Q ASSIGN TO \"q.dat\".", "DATA DIVISION.", "FILE SECTION.", "FD Q GLOBAL.", "01 Q-REC PIC X.",
            "PROCEDURE DIVISION.", "DECLARATIVES.", "D-SEC SECTION.", $"    USE {global}AFTER ERROR PROCEDURE ON INPUT.",
            "D-PARA.", "    DISPLAY \"E\".", "END DECLARATIVES.", "MAIN SECTION.", "M.", "    CALL \"FLGDCI\".", "    STOP RUN.",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGDCI.", "PROCEDURE DIVISION.", "M.", ">>FLAG-14 I-O-DECLARATIVE ON",
            stmt, "    GOBACK.", "END PROGRAM FLGDCI.", "END PROGRAM FLGDCL."]);
        var warnings = Warnings(source, "COBOL1621");
        if (!flagged) { Assert.Empty(warnings); return; }
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, stmt.Trim())), warnings[0].ToString());
    }

    // ── FLAG-14 e I-O-STATUS-04 / f I-O-STATUS-07 (§2023:7.3.15.4 GR4 e/f): "A reference to a data item specified in a FILE
    //    STATUS clause that tests for '04'" / "that specifies '07'" — every place a condition can test it: the relation,
    //    the abbreviated combined relation (§2023:8.8.4.12.4 GR1: the last preceding stated subject is inserted), a level-88
    //    condition-name, and an EVALUATE selection subject/object pair (§2023:14.9.13.3 SR8). ──

    private static string StatusProgram(params string[] statements) => Src([
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGSTAT.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.", "    SELECT F ASSIGN TO \"f.dat\" ORGANIZATION IS INDEXED",
        "        ACCESS MODE IS DYNAMIC RECORD KEY IS F-KEY",
        "        FILE STATUS IS FS.",
        "DATA DIVISION.", "FILE SECTION.", "FD F.", "01 F-REC.", "   05 F-KEY PIC X(4).",
        "WORKING-STORAGE SECTION.", "01 FS PIC XX.", "   88 FS-DUP VALUE \"07\".", "   88 FS-EOF VALUE \"10\".",
        "   88 FS-HEX04 VALUE X\"3034\".", "   88 FS-QUOTE04 VALUE \"0'4\".", "   88 FS-HEX07 VALUE X\"3037\".",
        "   88 FS-ALL04 VALUE ALL \"04\".",
        "01 WS PIC XX.", "01 C04 CONSTANT AS \"04\".", "01 C07 CONSTANT AS \"07\".", "PROCEDURE DIVISION.", "MAIN.",
        ">>FLAG-14 I-O-STATUS-04 ON", ">>FLAG-14 I-O-STATUS-07 ON",
        .. statements, "    STOP RUN."]);

    [Theory]
    [InlineData("    IF FS = \"00\" OR \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS = \"00\" OR = \"07\"|        CONTINUE|    END-IF.", "I-O-STATUS-07", 1)]
    [InlineData("    IF FS = \"05\" AND NOT = \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS NOT = \"07\" AND FS NOT = \"10\"|        CONTINUE|    END-IF.", "I-O-STATUS-07", 1)]
    [InlineData("    EVALUATE FS|        WHEN \"07\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-07", 1)]
    [InlineData("    EVALUATE FS|        WHEN \"00\" CONTINUE|        WHEN \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    [InlineData("    EVALUATE FS|        WHEN = \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    [InlineData("    EVALUATE TRUE|        WHEN FS-DUP CONTINUE|    END-EVALUATE.", "I-O-STATUS-07", 1)]
    [InlineData("    EVALUATE TRUE ALSO TRUE|        WHEN WS = \"00\" ALSO FS = \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    // An omitted subject is the one the condition binder inserted (§2023:8.8.4.12.4 GR1, the LAST stated subject;
    // §2023:14.9.13.3 SR8, the selection subject), carried on past the partial-expression and not across a parenthesis.
    [InlineData("    EVALUATE FS|        WHEN = \"00\" OR \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    [InlineData("    IF WS = \"00\" OR FS = \"01\" OR \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS = \"00\" OR WS = \"01\" OR \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]
    [InlineData("    IF FS = \"00\" OR (WS = \"01\" OR \"04\")|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]
    [InlineData("    IF WS = \"00\" OR \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]    // not a FILE STATUS item
    [InlineData("    EVALUATE WS|        WHEN \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 0)]
    [InlineData("    EVALUATE FS|        WHEN \"05\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 0)]  // another status
    [InlineData("    EVALUATE FS|        WHEN \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-07", 0)]  // per-option gating
    [InlineData("    IF FS-EOF|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]                       // an 88 for '10'
    // The literal's VALUE is decoded once (CobolLiteral.Decode), not its text with every quote deleted.
    [InlineData("    IF FS = X\"3034\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]       // §2023:8.3.3.2.4 GR4: X"3034" is '04'
    [InlineData("    IF FS = X\"3034\"|        CONTINUE|    END-IF.", "I-O-STATUS-07", 0)]
    [InlineData("    IF FS = N\"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]         // a national '04'
    [InlineData("    IF FS = \"0'4\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]         // §2023:8.3.3.2.4 GR1: three characters 0'4
    [InlineData("    IF FS = '0''4'|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]           // §2023:8.3.3.2.3 SR3: a doubled delimiter is ONE character
    [InlineData("    IF FS-HEX04|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]              // an 88 VALUE X"3034"
    [InlineData("    IF FS-HEX07|        CONTINUE|    END-IF.", "I-O-STATUS-07", 1)]
    [InlineData("    IF FS-HEX07|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]
    [InlineData("    IF FS-QUOTE04|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]             // an 88 VALUE "0'4"
    // What the operand stands for, whatever spells it: a constant-name is its literal (§2023:13.10.4 GR1), a concatenation expression
    // the literal it is equivalent to (§2023:8.8.3.3 GR3), an integer literal its digits (§2023:8.8.4.2.5), and an ALL literal fills
    // the item's two positions (§2023:8.3.3.6.4 GR2).
    [InlineData("    IF FS = C04|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF C07 = FS|        CONTINUE|    END-IF.", "I-O-STATUS-07", 1)]
    [InlineData("    IF FS = 04|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS = 4|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]   // one digit, compared as '4 '
    [InlineData("    IF FS = \"0\" & \"4\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS = ALL \"04\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    IF FS = ALL \"4\"|        CONTINUE|    END-IF.", "I-O-STATUS-04", 0)]   // '44'
    [InlineData("    IF FS-ALL04|        CONTINUE|    END-IF.", "I-O-STATUS-04", 1)]
    [InlineData("    EVALUATE FS|        WHEN C04 CONTINUE|        WHEN 07 CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    [InlineData("    EVALUATE FS|        WHEN C04 CONTINUE|        WHEN 07 CONTINUE|    END-EVALUATE.", "I-O-STATUS-07", 1)]
    // An EVALUATE pair is one relation whichever side the item is (§2023:14.9.13.4 GR4), and a condition-name may be its subject.
    [InlineData("    EVALUATE \"04\"|        WHEN FS CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]
    [InlineData("    EVALUATE FS-DUP|        WHEN TRUE CONTINUE|    END-EVALUATE.", "I-O-STATUS-07", 1)]
    [InlineData("    EVALUATE FS|        WHEN \"00\" THRU \"04\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 1)]   // a range tests for each of its bounds
    [InlineData("    EVALUATE FS|        WHEN \"00\" THRU \"09\" CONTINUE|    END-EVALUATE.", "I-O-STATUS-04", 0)]   // and not for a status between them
    public void IoStatus_FlagsEveryConditionThatTestsTheFileStatusItem(string statements, string option, int expected)
    {
        var warnings = Warnings(StatusProgram(statements.Split('|')), "COBOL1621")
            .Where(w => w.ToString().Contains(option, StringComparison.Ordinal)).ToList();
        Assert.Equal(expected, warnings.Count);
    }

    [Fact]
    public void IoStatus_AbbreviatedObjectOnALaterLine_IsFlaggedAtItsOwnLine()
    {
        string source = StatusProgram(
            "    IF FS = \"00\"", "        OR \"04\"", "        CONTINUE", "    END-IF.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "OR \"04\"")), warnings[0].ToString());
    }

    // ── FLAG-14 g NUM-ED-ZERO-FIGCONST / j VALUE-EDITING / l VALUE-ZERO (§2023:7.3.15.4 GR4 g/j/l) concern a "numeric-edited
    //    data item". "If the subject of the entry is described by its picture character-string as category numeric,
    //    the BLANK WHEN ZERO clause defines the item as numeric-edited" (§2023:13.18.8.4 GR2). ──

    private static string ValueProgram(string specialNames, params string[] entries) => Src([
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGNED.",
        .. (specialNames.Length == 0 ? [] : new[] { "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES.", specialNames }),
        "DATA DIVISION.", "WORKING-STORAGE SECTION.",
        ">>FLAG-14 NUM-ED-ZERO-FIGCONST ON", ">>FLAG-14 VALUE-ZERO ON", ">>FLAG-14 VALUE-EDITING ON",
        .. entries, "PROCEDURE DIVISION.", "    STOP RUN."]);

    [Fact]
    public void NumericEdited_ANumericPictureWithBlankWhenZero_IsNumericEdited()
    {
        string source = ValueProgram("",
            "01 X PIC 999 BLANK WHEN ZERO VALUE ZERO.",
            "01 Y PIC 999 BLANK WHEN ZERO VALUE 12.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Equal(3, warnings.Count);
        Assert.Equal(2, warnings.Count(w => AtLine(w.ToString(), LineOf(source, "01 X PIC"))));   // g and l: the figurative ZERO
        Assert.Single(warnings, w => AtLine(w.ToString(), LineOf(source, "01 Y PIC")));            // j: a literal with no editing symbol
    }

    [Fact]
    public void NumericEdited_ANumericPictureWithoutBlankWhenZero_IsNotNumericEdited()
    {
        string source = ValueProgram("",
            "01 X PIC 999 VALUE ZERO.",
            "01 Y PIC 999 VALUE 12.",
            "01 Z PIC 999 BLANK WHEN ZERO.");
        Assert.Empty(Warnings(source, "COBOL1621"));
    }

    // ── FLAG-14 k VALUE-FIG-CON-LENGTH (§2023:7.3.15.4 GR4k): "A figurative constant specified in the VALUE clause of a data
    //    item with no specified length shall be flagged." The length is the bound description's: a USAGE that fixes one
    //    (§2023:13.16.3 SR8) specifies it, as a PICTURE does; USAGE DISPLAY or NATIONAL alone does not, nor does the PICTURE
    //    the VALUE clause implies (§2023:13.16.3 SR9); a group has its subordinates' length. ──

    [Theory]
    [InlineData("01 D VALUE SPACE.", true)]
    [InlineData("01 D USAGE DISPLAY VALUE SPACE.", true)]
    [InlineData("01 D USAGE NATIONAL VALUE SPACE.", true)]
    [InlineData("01 D PIC X(3) VALUE SPACE.", false)]
    [InlineData("01 D USAGE BINARY-LONG VALUE ZERO.", false)]
    [InlineData("01 D USAGE COMP-1 VALUE ZERO.", false)]
    [InlineData("01 D VALUE SPACE.|   05 E PIC X(3).", false)]
    [InlineData("01 D PIC X DYNAMIC LENGTH VALUE SPACE.", true)]            // §2023:13.18.19.4 GR1: its length "can vary"
    [InlineData("01 D PIC X DYNAMIC LENGTH LIMIT 5 VALUE ALL \"AB\".", true)]   // LIMIT is a maximum, no length
    [InlineData("01 D PIC X DYNAMIC LENGTH VALUE \"AB\".", false)]            // no figurative constant
    public void ValueFigConLength_ReadsTheBoundDescriptionsLength(string entries, bool flagged)
    {
        string source = Src([
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGLEN.", "DATA DIVISION.", "WORKING-STORAGE SECTION.",
            ">>FLAG-14 VALUE-FIG-CON-LENGTH ON", .. entries.Split('|'), "PROCEDURE DIVISION.", "    STOP RUN."]);
        var warnings = Warnings(source, "COBOL1621");
        if (!flagged) { Assert.Empty(warnings); return; }
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "01 D")), warnings[0].ToString());
    }

    [Fact]
    public void NumericEdited_AnEditingSymbolThatIsTheUnitsCurrencySign_IsNumericEdited()
    {
        string source = ValueProgram("    CURRENCY SIGN IS \"#\".",
            "01 C PIC #ZZ9.99 VALUE ZERO.");
        Assert.Equal(2, Warnings(source, "COBOL1621").Count);   // g and l
    }

    // ── FLAG-14 m WRITE-END-OF-PAGE (§2023:7.3.15.4 GR4m): "A WRITE statement that allows an END-OF-PAGE phrase when the
    //    END-OF-PAGE phrase is not specified shall be flagged." §2023:14.9.51.3 SR19 names the END-OF-PAGE phrase and the NOT
    //    END-OF-PAGE phrase separately, so a WRITE with only the NOT phrase does not specify the END-OF-PAGE phrase. ──

    private static string WriteProgram(string stmt) => Src(
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGEOP.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.", "    SELECT OUTF ASSIGN \"of.txt\".", "DATA DIVISION.", "FILE SECTION.",
        "FD OUTF LINAGE IS 60 LINES.", "01 OUT-REC PIC X(80).", "PROCEDURE DIVISION.", "MAIN.",
        "    OPEN OUTPUT OUTF.", ">>FLAG-14 WRITE-END-OF-PAGE ON", stmt, "    CLOSE OUTF.", "    STOP RUN.");

    [Theory]
    [InlineData("    WRITE OUT-REC NOT AT END-OF-PAGE CONTINUE END-WRITE.", true)]
    [InlineData("    WRITE OUT-REC.", true)]
    [InlineData("    WRITE OUT-REC AT END-OF-PAGE CONTINUE END-WRITE.", false)]
    [InlineData("    WRITE OUT-REC AT END-OF-PAGE CONTINUE NOT AT END-OF-PAGE CONTINUE END-WRITE.", false)]
    [InlineData("    WRITE OUT-REC NOT AT END-OF-PAGE CONTINUE AT END-OF-PAGE CONTINUE END-WRITE.", false)]
    public void WriteEndOfPage_IsFlaggedUnlessThePositivePhraseIsSpecified(string stmt, bool flagged)
    {
        string source = WriteProgram(stmt);
        var warnings = Warnings(source, "COBOL1621");
        if (!flagged) { Assert.Empty(warnings); return; }
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "WRITE OUT-REC")), warnings[0].ToString());
    }

    // ── FLAG-02 f TERMINATE-WITH-VARYING (§2023:7.3.14.4 GR4f): "if the report being terminated contains a VARYING clause" —
    //    any VARYING clause of the report description, on a group entry included (§2023:13.18.64.3 SR1). ──

    [Fact]
    public void TerminateWithVarying_AVaryingClauseOnAGroupEntry_FlagsTheTerminate()
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGVARY.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT RPT ASSIGN \"r.rpt\".", "DATA DIVISION.", "FILE SECTION.",
            "FD RPT REPORT IS R.", "REPORT SECTION.", "RD R.",
            "01 DL TYPE DETAIL LINE PLUS 1.",
            "   05 G1 OCCURS 3 VARYING K FROM 1 BY 1.",
            "      10 COLUMN + 2 PIC X(3) VALUE \"AB\".",
            "PROCEDURE DIVISION.", "    OPEN OUTPUT RPT.", "    INITIATE R.", "    GENERATE DL.",
            ">>FLAG-02 TERMINATE-WITH-VARYING ON", "    TERMINATE R.", "    CLOSE RPT.", "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "TERMINATE R")), warnings[0].ToString());
    }

    // ── A name is RESOLVED in the current unit's scope; the role (FILE STATUS item, LINAGE file, VARYING
    //    report) is read off the resolved object. A same-named item of another program or another group is not it. ──

    private static string[] StatusUnit(string id, bool withFileStatus, bool directive) => [
        "IDENTIFICATION DIVISION.", $"PROGRAM-ID. {id}.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.",
        withFileStatus ? "    SELECT F ASSIGN TO \"f.dat\" FILE STATUS IS WS-STAT." : "    SELECT F ASSIGN TO \"f.dat\".",
        "DATA DIVISION.", "FILE SECTION.", "FD F.", "01 F-REC PIC X(4).",
        "WORKING-STORAGE SECTION.", "01 WS-STAT PIC XX.", "   88 STAT-04 VALUE \"04\".",
        "PROCEDURE DIVISION.", "MAIN.",
        .. (directive ? (string[])[">>FLAG-14 I-O-STATUS-04 ON"] : []),
        "    IF WS-STAT = \"04\"", "        CONTINUE", "    END-IF.",
        "    IF STAT-04", "        CONTINUE", "    END-IF.",
        "    STOP RUN.", $"END PROGRAM {id}."];

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void IoStatus_ANameSharedWithAnotherProgramsFileStatusItem_IsNotAReference(bool statusProgramFirst)
    {
        // Program PS names WS-STAT in a FILE STATUS clause; program PN declares its own WS-STAT and STAT-04 and no
        // FILE STATUS clause. The FLAG-14 e directive (in the first program) stays on for the text that follows it,
        // across the group, so only the program whose WS-STAT IS the FILE STATUS item draws its two warnings.
        string[] first = StatusUnit(statusProgramFirst ? "PS" : "PN", withFileStatus: statusProgramFirst, directive: true);
        string[] second = StatusUnit(statusProgramFirst ? "PN" : "PS", withFileStatus: !statusProgramFirst, directive: false);
        string source = Src(first.Concat(second).ToArray());
        var warnings = Warnings(source, "COBOL1621");
        int boundary = LineOf(source, statusProgramFirst ? "PROGRAM-ID. PN." : "PROGRAM-ID. PS.");
        Assert.Equal(2, warnings.Count);
        Assert.All(warnings, w => Assert.True(statusProgramFirst ? WarningLine(w.ToString()) < boundary : WarningLine(w.ToString()) > boundary, w.ToString()));
    }

    [Fact]
    public void IoStatus_ANameSharedByAnotherGroupOfTheSameProgram_IsNotAReference()
    {
        // FS OF G1 is the FILE STATUS item; FS OF G2 and the level-88 IS-04 OF FS OF G2 are other items that merely
        // share the spelling (§2023:8.4.2.2: qualification selects the item), so only G1's two references are flagged.
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGGRP.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT F ASSIGN TO \"f.dat\" FILE STATUS IS FS OF G1.",
            "DATA DIVISION.", "FILE SECTION.", "FD F.", "01 F-REC PIC X(4).",
            "WORKING-STORAGE SECTION.",
            "01 G1.", "   05 FS PIC XX.", "      88 IS-04 VALUE \"04\".",
            "01 G2.", "   05 FS PIC XX.", "      88 IS-04 VALUE \"04\".",
            "PROCEDURE DIVISION.", "MAIN.", ">>FLAG-14 I-O-STATUS-04 ON",
            "    IF FS OF G1 = \"04\"", "        CONTINUE", "    END-IF.",
            "    IF FS OF G2 = \"04\"", "        CONTINUE", "    END-IF.",
            "    IF IS-04 OF FS OF G1", "        CONTINUE", "    END-IF.",
            "    IF IS-04 OF FS OF G2", "        CONTINUE", "    END-IF.",
            "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Equal(2, warnings.Count);
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "IF FS OF G1")));
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "IF IS-04 OF FS OF G1")));
    }

    [Fact]
    public void IoStatus_AContainedProgramReferencingAContainersGlobalFileStatusItem_IsFlagged()
    {
        // The FILE STATUS item and the LINAGE file are the container's, GLOBAL (§2023:13.18.27.4 GR1), and the contained
        // program's references to them resolve there: both the data item and its level-88, and both WRITE spellings.
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGOUT.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT LF ASSIGN TO \"lf.txt\" FILE STATUS IS WS-STAT.",
            "DATA DIVISION.", "FILE SECTION.", "FD LF GLOBAL LINAGE IS 10 LINES.", "01 LREC PIC X(4).",
            "WORKING-STORAGE SECTION.", "01 WS-STAT PIC XX GLOBAL.", "   88 STAT-04 VALUE \"04\".",
            "PROCEDURE DIVISION.", "MAIN.", ">>FLAG-14 I-O-STATUS-04 ON", ">>FLAG-14 WRITE-END-OF-PAGE ON",
            "    CALL \"FLGINN\".", "    STOP RUN.",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGINN.", "DATA DIVISION.", "PROCEDURE DIVISION.", "MAIN.",
            "    IF WS-STAT = \"04\"", "        CONTINUE", "    END-IF.",
            "    IF STAT-04", "        CONTINUE", "    END-IF.",
            "    WRITE LREC.", "    WRITE LREC IN LF.", "    GOBACK.",
            "END PROGRAM FLGINN.", "END PROGRAM FLGOUT.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Equal(4, warnings.Count);
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "IF WS-STAT")));
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "IF STAT-04")));
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "WRITE LREC.")));
        Assert.Contains(warnings, w => AtLine(w.ToString(), LineOf(source, "WRITE LREC IN LF.")));
    }

    private static string[] LinageUnit(string id, string fdClause) => [
        "IDENTIFICATION DIVISION.", $"PROGRAM-ID. {id}.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.", "    SELECT OUTF ASSIGN \"of.txt\".", "DATA DIVISION.", "FILE SECTION.",
        $"FD OUTF{fdClause}.", "01 OUT-REC PIC X(80).", "PROCEDURE DIVISION.", "MAIN.",
        "    OPEN OUTPUT OUTF.", "    WRITE OUT-REC.", "    CLOSE OUTF.", "    STOP RUN.", $"END PROGRAM {id}."];

    [Fact]
    public void WriteEndOfPage_ARecordNameSharedWithAnotherProgramsLinageFile_IsNotFlagged()
    {
        // OUT-REC belongs to a LINAGE file in PL and to a file with no LINAGE in PN: only PL's WRITE allows END-OF-PAGE.
        string source = "       >>FLAG-14 WRITE-END-OF-PAGE ON\n"
            + Src(LinageUnit("PL", " LINAGE IS 60 LINES").Concat(LinageUnit("PN", "")).ToArray());
        var warnings = Warnings(source, "COBOL1621");
        Assert.Single(warnings);
        Assert.True(WarningLine(warnings[0].ToString()) < LineOf(source, "PROGRAM-ID. PN."), warnings[0].ToString());
    }

    [Fact]
    public void WriteEndOfPage_AQualifiedRecordNameResolvesToItsOwnFile()
    {
        // Two files, one record spelling: `WRITE REC IN LF` writes the LINAGE file's record (flagged), `WRITE REC IN PLAINF`
        // the other's (§2023:8.4.2.2.2 Format 1: the FD is the outermost qualifier). Matching the written text `RECINLF`
        // never found either.
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGQREC.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT LF ASSIGN \"lf.txt\".", "    SELECT PLAINF ASSIGN \"pf.txt\".",
            "DATA DIVISION.", "FILE SECTION.", "FD LF LINAGE IS 60 LINES.", "01 REC PIC X(80).",
            "FD PLAINF.", "01 REC PIC X(80).", "PROCEDURE DIVISION.", "MAIN.", ">>FLAG-14 WRITE-END-OF-PAGE ON",
            "    WRITE REC IN LF.", "    WRITE REC IN PLAINF.", "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "WRITE REC IN LF")), warnings[0].ToString());
    }

    private static string[] ReportUnit(string id, bool varying) => [
        "IDENTIFICATION DIVISION.", $"PROGRAM-ID. {id}.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
        "FILE-CONTROL.", "    SELECT RPT ASSIGN \"r.rpt\".", "DATA DIVISION.", "FILE SECTION.",
        "FD RPT REPORT IS R.", "REPORT SECTION.", "RD R.", "01 DL TYPE DETAIL LINE PLUS 1.",
        .. (varying
            ? (string[])["   05 G1 OCCURS 3 VARYING K FROM 1 BY 1.", "      10 COLUMN + 2 PIC X(3) VALUE \"AB\"."]
            : ["   05 COLUMN + 2 PIC X(3) VALUE \"AB\"."]),
        "PROCEDURE DIVISION.", "MAIN.", "    OPEN OUTPUT RPT.", "    INITIATE R.", "    GENERATE DL.",
        "    TERMINATE R.", "    CLOSE RPT.", "    STOP RUN.", $"END PROGRAM {id}."];

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void TerminateWithVarying_AReportNameSharedWithAnotherProgramsVaryingReport_IsNotFlagged(bool varyingFirst)
    {
        // Report R has a VARYING clause in PV and none in PN: only the TERMINATE of PV's R is flagged, whichever
        // program comes first (§2023:7.3.14.4 GR4 f: "the report being terminated contains a VARYING clause").
        string[] first = ReportUnit(varyingFirst ? "PV" : "PN", varying: varyingFirst);
        string[] second = ReportUnit(varyingFirst ? "PN" : "PV", varying: !varyingFirst);
        string source = "       >>FLAG-02 TERMINATE-WITH-VARYING ON\n" + Src(first.Concat(second).ToArray());
        var warnings = Warnings(source, "COBOL1620");
        Assert.Single(warnings);
        int boundary = LineOf(source, varyingFirst ? "PROGRAM-ID. PN." : "PROGRAM-ID. PV.");
        Assert.True(varyingFirst ? WarningLine(warnings[0].ToString()) < boundary : WarningLine(warnings[0].ToString()) > boundary, warnings[0].ToString());
    }

    // §2023:13.18.63.3 SR6 gives the report section's VALUE clause (format 4) the numeric-edited rules of formats 1 and 2, and a
    // constant-name is its literal (§2023:13.10.4 GR1).
    [Fact]
    public void NumericEdited_AReportItemAndAConstantName_AreFlaggedAsTheirLiteralIs()
    {
        string source = Src(
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. FLGRPT.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.",
            "FILE-CONTROL.", "    SELECT RPF ASSIGN TO \"r.txt\".", "DATA DIVISION.", "FILE SECTION.", "FD RPF REPORT IS RP.",
            "WORKING-STORAGE SECTION.", "01 FIVE CONSTANT AS 5.", "01 EDITED CONSTANT AS \" 5.0\".",
            ">>FLAG-14 NUM-ED-ZERO-FIGCONST ON", ">>FLAG-14 VALUE-ZERO ON", ">>FLAG-14 VALUE-EDITING ON",
            "01 W1 PIC ZZ9 VALUE FIVE.", "01 W2 PIC Z9.9 VALUE EDITED.",
            "REPORT SECTION.", "RD RP PAGE LIMIT 20 LINES.", "01 D1 TYPE DETAIL LINE PLUS 1.",
            "   02 COLUMN 1 PIC ZZ9 VALUE ZERO.", "   02 COLUMN 5 PIC ZZ9 VALUE 7.", "   02 COLUMN 9 PIC Z9.9 VALUE \" 7.0\".",
            "   02 COLUMN 14 PIC 9 VALUE ZERO.", "PROCEDURE DIVISION.", "    STOP RUN.");
        var warnings = Warnings(source, "COBOL1621");
        Assert.Equal(4, warnings.Count);
        Assert.Single(warnings, w => AtLine(w.ToString(), LineOf(source, "01 W1")));
        Assert.Equal(2, warnings.Count(w => AtLine(w.ToString(), LineOf(source, "COLUMN 1 PIC"))));   // g and l
        Assert.Single(warnings, w => AtLine(w.ToString(), LineOf(source, "COLUMN 5")));
    }

    [Fact]
    public void ValueEditing_AHexadecimalLiteralIsScannedByItsValue()
    {
        // §2023:7.3.15.4 GR4 j: a VALUE literal "that does not contain any editing symbols" is flagged. X"3132" is the
        // value "12" (flagged); X"312E" is "1." and carries an editing symbol (a hexadecimal literal
        // is scanned as its value, never as the text X312E).
        string source = ValueProgram("",
            "01 A PIC 99 BLANK WHEN ZERO VALUE X\"3132\".",
            "01 B PIC 99 BLANK WHEN ZERO VALUE X\"312E\".");
        var warnings = Warnings(source, "COBOL1621").Where(w => w.Message.Contains("VALUE-EDITING", StringComparison.Ordinal)).ToList();
        Assert.Single(warnings);
        Assert.True(AtLine(warnings[0].ToString(), LineOf(source, "01 A PIC")), warnings[0].ToString());
    }
}
