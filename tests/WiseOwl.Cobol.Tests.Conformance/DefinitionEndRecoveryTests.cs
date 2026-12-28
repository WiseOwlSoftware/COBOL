// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>ISO §2023:10.7.4 GR1: "An end marker indicates the end of the specified source unit." A fault inside a method, a contained program or a declarative portion is the one report of the
/// compilation: the end marker after it is correct, and so is each definition that follows. Each case gives the line and the code of every error expected.</summary>
public sealed class DefinitionEndRecoveryTests
{
    /// <summary>A class of two methods, the first with <paramref name="text"/> from its header (line 8) on.</summary>
    private static string Class(string text) => "IDENTIFICATION DIVISION.\nCLASS-ID. DERC INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. CLASS BASE.\nOBJECT.\n"
        + $"PROCEDURE DIVISION.\n{text}IDENTIFICATION DIVISION.\nMETHOD-ID. MB.\nPROCEDURE DIVISION.\nP1.\n    DISPLAY \"MB\".\nEND METHOD MB.\nEND OBJECT.\nEND CLASS DERC.\n";

    /// <summary>The method MA whose sentences are <paramref name="sentences"/>, from line 10 on.</summary>
    private static string Method(string sentences) => $"METHOD-ID. MA.\nPROCEDURE DIVISION.\n{sentences}END METHOD MA.\n";

    /// <summary>A program that contains DERI with <paramref name="body"/> after its procedure division header (line 7), and a third program after that.</summary>
    private static string Contained(string body) => "IDENTIFICATION DIVISION.\nPROGRAM-ID. DERO.\nPROCEDURE DIVISION.\nM. CALL \"DERI\". STOP RUN.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. DERI.\n"
        + $"PROCEDURE DIVISION.\n{body}END PROGRAM DERI.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. DERJ.\nPROCEDURE DIVISION.\nM. DISPLAY \"J\".\nEND PROGRAM DERJ.\nEND PROGRAM DERO.\n";

    /// <summary>A program whose declarative portion (line 4) ends with <paramref name="end"/>, and that contains a program with a whole one.</summary>
    private static string Containing(string end)
    {
        const string portion = "PROCEDURE DIVISION.\nDECLARATIVES.\nD1 SECTION.\n    USE AFTER ERROR PROCEDURE ON INPUT.\nP1. DISPLAY \"X\".\n";
        return $"IDENTIFICATION DIVISION.\nPROGRAM-ID. DERO.\n{portion}{end}M1 SECTION.\nM. CALL \"DERI\". STOP RUN.\n"
            + $"IDENTIFICATION DIVISION.\nPROGRAM-ID. DERI.\n{portion}END DECLARATIVES.\nM1 SECTION.\nM. DISPLAY \"Y\".\nEND PROGRAM DERI.\nEND PROGRAM DERO.\n";
    }

    /// <summary>One program whose paragraph M has <paramref name="statements"/>, from line 5 on.</summary>
    private static string Program(string statements) => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. DERP.\nPROCEDURE DIVISION.\nM.\n{statements}    STOP RUN.\n";

    public static TheoryData<string, string[]> Cases => new()
    {
        // A word that begins no statement where a sentence begins (§2023:14.5.1).
        { Class(Method("P1.\n    DISPLAY \"A\".\n    WHEN 1 DISPLAY \"B\".\n    DISPLAY \"C\".\n")), ["12 COBOL9642"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n    ELSE DISPLAY \"B\".\n")), ["12 COBOL9642"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n    AT DISPLAY \"B\".\n")), ["12 COBOL0001"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n    PROGRAM X.\n    DISPLAY \"C\".\n")), ["12 COBOL0001"] },
        { Class(Method("    WHEN 1 DISPLAY \"B\".\n")), ["10 COBOL9642"] },
        // The text after the skipped sentence is read, and a second fault in it has its own report: MOVE is followed by an operand (§2023:5.2.1).
        { Class(Method("P1.\n    WHEN 1 DISPLAY \"B\".\n    MOVE TO X.\n    ELSE DISPLAY \"D\".\n")), ["11 COBOL9642", "12 COBOL5506", "13 COBOL9642"] },
        { Contained("P1.\n    WHEN 1 DISPLAY \"B\".\n"), ["9 COBOL9642"] },
        // The end of a declarative portion that nothing begins, and a portion that has no end (§2023:14.3).
        { Contained("D1 SECTION.\n    USE AFTER ERROR PROCEDURE ON INPUT.\nP1. DISPLAY \"X\".\nEND DECLARATIVES.\nM1 SECTION.\nM. DISPLAY \"Y\".\n"), ["11 COBOL9640"] },
        { Contained("DECLARATIVES.\nD1 SECTION.\n    USE AFTER ERROR PROCEDURE ON INPUT.\nP1. DISPLAY \"X\".\nM1 SECTION.\nM. DISPLAY \"Y\".\n"), ["8 COBOL9640"] },
        // ... in a program that contains another, which has declaratives of its own: the header of the contained program ends the portion.
        { Containing(""), ["4 COBOL9640"] },
        { Containing("END\n"), ["4 COBOL9640"] },
        { Containing("END DECLARATIVE.\n"), ["4 COBOL9640"] },
        { Containing("END PROGRAM\n"), ["4 COBOL9640"] },
        { Containing("END PROGRAM DECLARATIVES.\n"), ["4 COBOL9640"] },
        // A statement without its operand before the end marker does not take the marker's word for it.
        { Class(Method("P1.\n    DISPLAY \"A\"\n    RESUME\n")), ["13 COBOL5506"] },
        // The header paragraph or the end marker of a method without its period (§2023:11.7.2, §2023:10.7.2).
        { Class("METHOD-ID. MA\nPROCEDURE DIVISION.\n    DISPLAY \"A\".\nEND METHOD MA.\n"), ["9 COBOL0307"] },
        { Class("METHOD-ID. MA.\nPROCEDURE DIVISION.\n    DISPLAY \"A\".\nEND METHOD MA\n"), ["12 COBOL0307"] },
        // ... before the end marker of the definition around it.
        { "IDENTIFICATION DIVISION.\nCLASS-ID. DERM INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. CLASS BASE.\nOBJECT.\nPROCEDURE DIVISION.\nMETHOD-ID. MA.\nPROCEDURE DIVISION.\n"
            + "    DISPLAY \"A\".\nEND METHOD MA\nEND OBJECT.\nEND CLASS DERM.\n", ["12 COBOL0307"] },
        // An end marker, or the end of a declarative portion, with a wrong word in it is not a missing one (§2023:10.7.2, §2023:14.3).
        { Contained("M. DISPLAY \"X\".\n").Replace("END PROGRAM DERI", "END CALL DERI"), ["9 COBOL5506"] },
        { Contained("M. DISPLAY \"X\".\n").Replace("END PROGRAM DERI", "END PROGRM DERI"), ["9 COBOL5506"] },
        { Contained("M. DISPLAY \"X\".\n").Replace("END PROGRAM DERI", "( END PROGRAM DERI"), ["9 COBOL0001"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n")).Replace("END METHOD MA", "END METHD MA"), ["12 COBOL5506"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n")).Replace("END METHOD MA", "END DIVISION METHOD MA"), ["12 COBOL5506"] },
        { Class(Method("P1.\n    DISPLAY \"A\".\n").Replace("PROCEDURE DIVISION", "END DIVISION")), ["9 COBOL5506"] },
        { Contained("M. DISPLAY \"X\".\n").Replace("END PROGRAM DERI", "END DECLARATIVES PROGRAM DERI"), ["9 COBOL9640"] },
        { Contained("DECLARATIVES.\nD1 SECTION.\n    USE AFTER ERROR PROCEDURE ON INPUT.\nP1. DISPLAY \"X\".\nEND-PERFORM DECLARATIVES.\nM1 SECTION.\nM. DISPLAY \"Y\".\n"), ["12 COBOL0306"] },
        // The one fault of an inline PERFORM closed by a period is the period: its exception phrases and its END-PERFORM follow it (§2023:14.9.28.2 Format 3).
        { Program("    PERFORM\n      DISPLAY \"A\" .\n      DISPLAY \"B\"\n    WHEN EC-SIZE DISPLAY \"C\"\n    WHEN OTHER DISPLAY \"D\"\n    WHEN COMMON DISPLAY \"E\"\n    FINALLY DISPLAY \"F\"\n    END-PERFORM\n"), ["5 COBOL2996"] },
        { Program("    PERFORM\n    PERFORM 2 TIMES\n      DISPLAY \"A\".\n    END-PERFORM\n    WHEN EC-SIZE DISPLAY \"D\"\n    END-PERFORM\n"), ["6 COBOL2996"] },
        { Program("    PERFORM\n    PERFORM\n      DISPLAY \"A\" .\n      DISPLAY \"B\"\n    WHEN EC-SIZE DISPLAY \"C\"\n    END-PERFORM\n    WHEN EC-BOUND DISPLAY \"D\"\n    WHEN OTHER DISPLAY \"E\"\n    END-PERFORM\n"), ["6 COBOL2996"] },
        // The END-PERFORM of a PERFORM with a wrong word before it is its own (§2023:14.5.3.2 GR1), and the WHEN after it is that of the PERFORM around it.
        { Program("    PERFORM\n      DISPLAY \"A\"\n    WHEN EC-USER-C\n      PERFORM 2 LOCAL-STORAGE TIMES\n        DISPLAY \"B\"\n      END-PERFORM\n    WHEN EC-SIZE DISPLAY \"C\"\n    END-PERFORM\n"), ["8 COBOL0901"] },
    };

    [Theory]
    [MemberData(nameof(Cases))]
    public void TheFaultIsReportedAndNoEndMarkerIs(string source, string[] expected) => Reports(source, 2023, expected);

    /// <summary>A program that contains others and is ended, with no marker of theirs: each lacks its marker (§2023:10.7.3 SR1), and has the place in the nest that the text gives it. DERB can
    /// be COMMON, and DERC can refer to its global name.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AContainedProgramWithoutItsMarkerIsContained(int edition) => Reports("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DERA.
        PROCEDURE DIVISION.
        M. CALL "DERB". STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DERB IS COMMON PROGRAM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G PIC 9 GLOBAL VALUE 1.
        PROCEDURE DIVISION.
        M. CALL "DERC".
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DERC.
        PROCEDURE DIVISION.
        M. IF G = 1 DISPLAY "C".
        END PROGRAM DERA.
        """, edition, ["6 COBOL2793", "13 COBOL2793"]);

    /// <summary>§2023:11.7.4 GR5: "The declaration in the containing object definition is inaccessible to this method." The refusal of a reference to one says so, for a data-name and a
    /// condition-name, in the object definition and in the factory definition.</summary>
    [Theory]
    [InlineData("OBJECT", "MOVE 2 TO HA OF HG", "'HA OF HG' does not identify a data item")]
    [InlineData("FACTORY", "MOVE 2 TO HA OF HG", "'HA OF HG' does not identify a data item")]
    [InlineData("OBJECT", "IF HC OF HG DISPLAY \"Y\" END-IF", "'HC OF HG' does not identify a condition-name")]
    [InlineData("OBJECT", "SET HC OF HG TO TRUE", "'HC OF HG' does not identify a condition-name")]
    public void AWordTheMethodDeclaresIsRefusedForThat(string definition, string statement, string message)
    {
        const string entries = "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 HG.\n   02 HA PIC 9 VALUE 1.\n   88 HC VALUE 1.\n";
        string source = $"IDENTIFICATION DIVISION.\nCLASS-ID. DERH INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. CLASS BASE.\n{definition}.\n{entries}"
            + $"PROCEDURE DIVISION.\nMETHOD-ID. MA.\n{entries.Replace("WORKING-STORAGE", "LOCAL-STORAGE").Replace("HG", "HM")}PROCEDURE DIVISION.\n    {statement}\n    GOBACK.\nEND METHOD MA.\n"
            + $"END {definition}.\nEND CLASS DERH.\n";
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var error = Assert.Single(EditionHarness.CompileFull(source, edition).Errors);
            Assert.Equal("COBOL1639", error.Code);
            Assert.Contains(message, error.Message);
            Assert.Contains("this method declares 'H", error.Message);
            Assert.Contains(edition switch { 2002 => "§2002:11.6.3 GR5", 2014 => "§2014:11.7.3 GR5", _ => "§2023:11.7.4 GR5" }, error.Message);
        }
    }

    private static void Reports(string source, int edition, string[] expected)
    {
        var errors = EditionHarness.CompileFull(source, edition).Errors;
        Assert.Equal(expected, errors.OrderBy(static e => e.Location!.Value.Line).Select(static e => $"{e.Location!.Value.Line + 1} {e.Code}"));
    }
}
