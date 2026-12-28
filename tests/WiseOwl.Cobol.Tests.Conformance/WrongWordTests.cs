// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One wrong, missing or surplus word is one report, whatever it makes of the statements after it, and a second one has a report of its own. ISO §2023:14.5.3.2 GR1: a scope terminator
/// terminates "the most-recently preceding unterminated statement" of its kind, so a terminator that is right with the word put right is no fault. Each case gives the line and the code of every
/// error expected; a paragraph's statements begin at line 9.</summary>
public sealed class WrongWordTests
{
    private const string Head = "IDENTIFICATION DIVISION.\nPROGRAM-ID. WWP.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 A PIC 9(4) VALUE 1.\n01 B PIC 9(4) VALUE 1.\nPROCEDURE DIVISION.\nM.\n";

    private static string Program(string statements) => $"{Head}{statements}    .\n    STOP RUN.\n";

    public static TheoryData<string, string[]> OneWord => new()
    {
        // The verb of a statement with a terminator is missing: its phrases and its END-CALL are right.
        { "PERFORM 2 TIMES\n\"C1\" ON EXCEPTION\nDISPLAY A\nEND-CALL\nEND-PERFORM\n", ["10 COBOL5506"] },
        { "PERFORM 2 TIMES\nMOVE 1 TO A\n\"C1\" ON EXCEPTION\nDISPLAY A\nEND-CALL\nEND-PERFORM\n", ["11 COBOL2269"] },
        { "PERFORM 3 TIMES\nDISPLAY A\n2 TIMES\nADD 1 TO A\nEND-PERFORM\nADD 1 TO B\nEND-PERFORM\n", ["11 COBOL2269"] },
        { "VARYING A FROM 1 BY 1 UNTIL A > 4 ADD 2 TO B END-PERFORM\n", ["9 COBOL0001"] },
        // A word too many in the PERFORM of a WHEN phrase: the next WHEN is the EVALUATE statement's (§2023:14.5.3.3 GR4).
        { "EVALUATE A\nWHEN 1\nPERFORM 2 PROGRAM TIMES\nADD 1 TO B\nEND-PERFORM\nWHEN 2\nDISPLAY B\nEND-EVALUATE\n", ["11 COBOL2269"] },
        // A keyword inside a phrase: the ELSE after the statement is the IF statement's.
        { "IF A = 1\nCALL \"C1\" USING BY END-IF 2 BY REFERENCE B\nDISPLAY A\nELSE\nDISPLAY B\nEND-IF\n", ["10 COBOL0001"] },
        // A terminator too many inside a condition.
        { "PERFORM UNTIL A END-PERFORM > 4\nADD 1 TO A\nEND-PERFORM\n", ["9 COBOL2072"] },
        // An END-EVALUATE for the WHEN of the last phrase: the END-EVALUATE after it is right.
        { "EVALUATE A\nWHEN 1\nDISPLAY A\nEND-EVALUATE OTHER\nDISPLAY B\nEND-EVALUATE\n", ["12 COBOL2269"] },
        // A terminator too many inside a statement, whose one report no guess adds to.
        { "PERFORM 2 TIMES\nDISPLAY \"H\" END-PERFORM FUNCTION PI\nMOVE 1 TO B\nEND-PERFORM\n", ["10 COBOL2269"] },
        // A word stands where a terminator is due: the statement is not closed, and what stands there says why.
        { "PERFORM 3 TIMES\nDISPLAY A\n=\n", ["11 COBOL2269"] },
        { "PERFORM 3 TIMES\nADD 1 TO A\n=\nPERFORM 2 TIMES\nADD 1 TO B\nEND-PERFORM\n", ["11 COBOL2269"] },
        // ... or before it.
        { "EVALUATE A\nWHEN 1\nSTRING A DELIMITED BY SIZE INTO B\nRUN END-STRING\nEND-EVALUATE\n", ["12 COBOL2269"] },
        // The first word of EXIT PERFORM is another.
        { "PERFORM UNTIL A > 3\nADD 1 TO A\nAND PERFORM\nEND-PERFORM\n", ["11 COBOL2269"] },
        // An EXIT PERFORM after a terminator written wrong is the statement still.
        { "PERFORM UNTIL A > 3\nCALL \"C1\" ON EXCEPTION\nDISPLAY A\nUNTIL\nEXIT PERFORM\nEND-PERFORM\n", ["12 COBOL2269"] },
    };

    public static TheoryData<string, string[]> TwoWords => new()
    {
        // Two statements without their verbs, and one without its verb beside a terminator that ends none.
        { "PERFORM 2 TIMES\nMOVE 1 TO B\n\"C1\" ON EXCEPTION DISPLAY A END-CALL\nMOVE 1 TO B\n\"C2\" ON EXCEPTION DISPLAY A END-CALL\nEND-PERFORM\n", ["11 COBOL2269", "13 COBOL2269"] },
        { "PERFORM 2 TIMES\nMOVE 1 TO B\n\"C1\" ON EXCEPTION DISPLAY A END-CALL\nADD 1 TO A\nEND-IF\nEND-PERFORM\n", ["11 COBOL2269", "13 COBOL0306"] },
        // An IF without its statement ends at its END-IF, so the next one ends none.
        { "IF A = 1 END-IF\nDISPLAY A\nEND-IF\n", ["9 COBOL2072", "11 COBOL0306"] },
        // Two terminators written wrong, with sound statements between them.
        { "PERFORM 2 TIMES\nADD 1 TO A\n=\nPERFORM 2 TIMES\nADD 1 TO A\nEND-PERFORM\nPERFORM 2 TIMES\nADD 1 TO A\n=\n", ["11 COBOL2269", "17 COBOL2269"] },
        // A statement without its operand (§2023:5.2.1) after a verb that is missing.
        { "PERFORM 2 TIMES\nMOVE 1 TO B\n\"C1\" ON EXCEPTION DISPLAY A END-CALL\nMOVE TO B\nEND-PERFORM\n", ["11 COBOL2269", "12 COBOL5506"] },
        // A literal for a paragraph-name, and an operand missing in the paragraph after it.
        { "ADD 1 TO A.\n\"A\".\nDISPLAY A.\nM2.\nMOVE TO A\n", ["10 COBOL5506", "13 COBOL5506"] },
    };

    [Theory]
    [MemberData(nameof(OneWord))]
    public void TheWordIsTheOneReport(string statements, string[] expected) => Reports(Program(statements), expected);

    [Theory]
    [MemberData(nameof(TwoWords))]
    public void ASecondFaultHasItsOwnReport(string statements, string[] expected) => Reports(Program(statements), expected);

    /// <summary>A wrong word of a header or an end marker (§2023:10.7.2, §2023:14.3) has its effect past the period, and is still one report.</summary>
    [Theory]
    [InlineData("END IF MA.", "14 COBOL0901")]
    [InlineData("READ END METHOD MA.", "14 COBOL5506")]
    [InlineData("END METHOD OBJECT.", "14 COBOL0901")]
    [InlineData("END CLASS METHOD MA.", "14 COBOL5506")]
    [InlineData("END METHOD DECLARATIVES MA.", "14 COBOL5506")]
    [InlineData("END METHOD DECLARATIVES.", "14 COBOL5506")]
    public void AWrongWordOfAnEndMarkerIsOneReport(string marker, string expected) => Reports(
        "IDENTIFICATION DIVISION.\nCLASS-ID. WWC INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. CLASS BASE.\nOBJECT.\nPROCEDURE DIVISION.\nMETHOD-ID. MA.\n"
        + $"DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 A PIC 9.\nPROCEDURE DIVISION.\n    DISPLAY A.\n{marker}\nMETHOD-ID. MB.\nPROCEDURE DIVISION.\n    DISPLAY \"B\".\nEND METHOD MB.\nEND OBJECT.\nEND CLASS WWC.\n",
        [expected]);

    /// <summary>§2023:10.6.1 gives a class definition one factory and one instance definition, so an OBJECT after END OBJECT is the word written twice and no header whose period is missing before it.</summary>
    [Theory]
    [InlineData("OBJECT")]
    [InlineData("FACTORY")]
    public void AWordWrittenTwiceInAnEndMarkerIsOneReport(string definition) => Reports(
        $"IDENTIFICATION DIVISION.\nCLASS-ID. WWD INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. CLASS BASE.\n{definition}.\nEND {definition} {definition}.\nEND CLASS WWD.\n",
        ["7 COBOL0001"]);

    /// <summary>The end marker of a contained program with a word of another definition is that program's: the marker of the program around it is right.</summary>
    [Theory]
    [InlineData("END METHOD WWB.", "9 COBOL5506")]
    [InlineData("END CLASS WWB.", "9 COBOL5506")]
    public void AnEndMarkerOfAnotherDefinitionIsOneReport(string marker, string expected) => Reports(
        $"IDENTIFICATION DIVISION.\nPROGRAM-ID. WWA.\nPROCEDURE DIVISION.\nM. STOP RUN.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. WWB.\nPROCEDURE DIVISION.\nM. DISPLAY \"B\".\n{marker}\nEND PROGRAM WWA.\n",
        [expected]);

    /// <summary>A program's end marker without its name ends the innermost program (§2023:10.7.2), and the markers of the programs around it are theirs.</summary>
    [Fact]
    public void AnEndMarkerWithoutItsNameIsOneReport() => Reports(
        "IDENTIFICATION DIVISION.\nPROGRAM-ID. WWA.\nPROCEDURE DIVISION.\nM. STOP RUN.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. WWB.\nPROCEDURE DIVISION.\nM. DISPLAY \"B\".\nEND PROGRAM .\nEND PROGRAM WWA.\n",
        ["9 COBOL0001"]);

    /// <summary>The end of the declaratives (§2023:14.3) with one of its words missing or wrong: the portion ends there, and what is after it is the procedure division's.</summary>
    [Theory]
    [InlineData("X DECLARATIVES.")]
    [InlineData("END SECTION.")]
    [InlineData("SECTION DECLARATIVES.")]
    public void AWrongWordOfTheDeclarativesEndIsOneReport(string end)
    {
        var error = Assert.Single(EditionHarness.CompileFull(
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. WWF.\nPROCEDURE DIVISION.\nDECLARATIVES.\nD1 SECTION.\nUSE AFTER EXCEPTION CONDITION EC-SIZE.\nD2.\n    DISPLAY \"D\".\n"
            + $"{end}\nM1 SECTION.\nM2.\n    STOP RUN.\n", 2023).Errors);
        Assert.Equal(9, error.Location!.Value.Line + 1);
    }

    /// <summary>A division header that names another division than the one whose text follows it (§2023:12.3.1: the configuration section is the environment division's).</summary>
    [Fact]
    public void AHeaderOfAnotherDivisionIsOneReport()
    {
        var error = Assert.Single(EditionHarness.CompileFull(
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. WWE.\nPROCEDURE DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES. DECIMAL-POINT IS COMMA.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 A PIC 9.\n"
            + "PROCEDURE DIVISION.\nM. STOP RUN.\n", 2023).Errors);
        Assert.Equal((3, "COBOL5506"), (error.Location!.Value.Line + 1, error.Code));
        Assert.Contains("What follows this header stands in the ENVIRONMENT DIVISION", error.Message);
    }

    private static void Reports(string source, string[] expected)
    {
        var errors = EditionHarness.CompileFull(source, 2023).Errors;
        Assert.Equal(expected, errors.OrderBy(static e => e.Location!.Value.Line).Select(static e => $"{e.Location!.Value.Line + 1} {e.Code}"));
    }
}
