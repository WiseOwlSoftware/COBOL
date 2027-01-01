// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Two rules of the text manipulation stage that every edition with compiler directives prints the same (§2002:7.1;
/// §2014:7.2; §2023:7.2.1), each asked at all three:
/// <list type="bullet">
/// <item>step 2b, "substitution of compilation-variable values into constant entries", comes before step 3, "the replacing
/// actions of REPLACE statements", so a REPLACE operand never reaches the compilation-variable-name of a constant entry's FROM
/// phrase;</item>
/// <item>COPY statements, literals and constant entries specifying a FROM phrase "shall be syntactically correct in the initial
/// source text and library text", the false path of an IF or EVALUATE directive included.</item>
/// </list>
/// </summary>
public sealed class TextManipulationStageOrderTests : WiseOwlCobolTestBase
{
    public static readonly TheoryData<int> Editions = new() { 2002, 2014, 2023 };

    [Theory, MemberData(nameof(Editions))]
    public void Replace_DoesNotReachTheSubstitutedFromOperand(int edition)
    {
        // CV-NUM is 42 where both entries stand; REPLACE would make it CV-OTHER (7) and LEADING would make the second
        // XX-NUM, a name no DEFINE gave (§2023:13.10.3 SR8 would refuse it). The constant-name C-TWO is a word REPLACE does
        // reach, so the program writes C-NEW.
        var (ok, stdout, detail) = CompileAndRun("""
            >>DEFINE CV-NUM AS 42
            >>DEFINE CV-OTHER AS 7
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TMORD1.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            REPLACE ==CV-NUM== BY ==CV-OTHER== ==C-TWO== BY ==C-NEW==.
            01 C-NUM CONSTANT FROM CV-NUM.
            01 C-TWO CONSTANT IS GLOBAL FROM CV-NUM.
            REPLACE LEADING ==CV== BY ==XX==.
            01 C-THREE CONSTANT FROM CV-NUM.
            PROCEDURE DIVISION.
                DISPLAY C-NUM
                DISPLAY C-NEW
                DISPLAY C-THREE
                STOP RUN.
            """, edition);
        Assert.True(ok, detail);
        Assert.Equal("42\r\n42\r\n42", stdout);
    }

    [Theory, MemberData(nameof(Editions))]
    public void Replace_StillReachesTheSameWordOutsideAConstantEntry(int edition)
    {
        // The protection is the entry's operand alone: the same word elsewhere is a text-word REPLACE replaces.
        var (ok, stdout, detail) = CompileAndRun("""
            >>DEFINE CV-NUM AS 42
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TMORD2.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            REPLACE ==CV-NUM== BY ==W-ITEM==.
            01 C-NUM CONSTANT FROM CV-NUM.
            01 CV-NUM PIC X(3) VALUE "ABC".
            PROCEDURE DIVISION.
                DISPLAY C-NUM " " W-ITEM
                STOP RUN.
            """, edition);
        Assert.True(ok, detail);
        Assert.Equal("42 ABC", stdout);
    }

    private (string Text, DiagnosticBag Diagnostics) Manipulate(string text, int edition, Acceptance acceptance = Acceptance.Default)
    {
        var bag = new DiagnosticBag();
        var copy = new CopyProcessor([TempDir], bag, EditionInfo.Of(edition, acceptance));
        string result = ManipulatedText.Of(text, copy,
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, diagnostics: bag, sourcePath: "t.cob", dialectLevel: edition, acceptance: acceptance);
        return (result, bag);
    }

    private static string InFalsePath(string line) => $">>DEFINE X AS 1\n>>IF X = 2\n{line}\n>>END-IF\nKEPT\n";

    public static readonly TheoryData<int, string, string> IncorrectElements = Cross(
        ("    DISPLAY \"OPEN.", "COBOL5563"),             // an alphanumeric literal its line ends inside
        ("    DISPLAY X\"ABC\".", "COBOL1635"),           // three hexadecimal digits
        ("    DISPLAY B\"102\".", "COBOL2630"),           // a boolean literal holding '2'
        ("    DISPLAY N\"OPEN.", "COBOL5563"),            // a national literal its line ends inside
        ("    DISPLAY\"AB\".", "COBOL2633"),              // an opening delimiter against the word before it
        ("    DISPLAY \"AB\"ZZ1.", "COBOL2633"),          // a closing delimiter against the word after it
        ("    DISPLAY \"AB\"(1:1).", "COBOL2633"),        // a left parenthesis is no separator after a literal
        ("    DISPLAY \"AB\".DISPLAY A.", "COBOL2632"),   // the period after a literal without its space
        ("COPY\"NOSUCH\".", "COBOL2633"),                // the library-text literal against COPY
        ("COPY NOSUCH REPLACING ==\"A\"C== BY ==B==.", "COBOL2633"), // a literal of pseudo-text
        (">>IF 1 = 1\n    DISPLAY\"AB\".\n>>END-IF", "COBOL2633"),  // a nested false path
        (">>IF \"A\"= \"A\"\n>>END-IF", "COBOL2633"),    // a compiler directive's operand
        (">>DEFINE 1-2 AS 1", "COBOL2651"),              // a compilation-variable-name with no letter
        (">>IF 1-2 IS DEFINED\n>>END-IF", "COBOL2693"),
        ("01 C CONSTANT FROM 1-2.", "COBOL0001"),
        ("COPY .", "COBOL2449"),                          // a COPY statement naming no library text
        ("COPY NOSUCH REPLACING ==A== BY.", "COBOL2449"), // a REPLACING operand with no replacement
        ("01 C CONSTANT FROM.", "COBOL0001"),             // FROM naming no compilation-variable-name-1
        ("01 C CONSTANT FROM \"V\".", "COBOL0001"),       // a literal where the name is written
        ("01 C CONSTANT GLOBAL FROM V", "COBOL0001"));    // no separator period ends the entry

    [Theory, MemberData(nameof(IncorrectElements))]
    public void AnIncorrectElementInTheFalsePath_IsRefused(int edition, string line, string code)
    {
        var (text, diagnostics) = Manipulate(InFalsePath(line), edition, Acceptance.Strict);
        Assert.Contains(diagnostics.Diagnostics, d => d.IsError && d.Code == code);
        Assert.Equal(1, diagnostics.Diagnostics.Count(d => d.IsError));
        Assert.Contains("KEPT", text);
        Assert.DoesNotContain(line.Trim(), text);   // the false path is still omitted from the expanded group
    }

    [Theory, MemberData(nameof(Editions))]
    public void CorrectElementsInTheFalsePath_AreAccepted_AndItsLibraryTextIsNeverLookedUp(int edition)
    {
        // NOSUCH exists in no library: step 1 lets the false path's lines be omitted from the expanded group, so the COPY
        // statement is judged for its syntax and its library text is not incorporated (COBOL3620 would say it is missing).
        var (text, diagnostics) = Manipulate(InFalsePath(
            "COPY NOSUCH REPLACING ==A== BY ==B==.\n01 C CONSTANT IS GLOBAL FROM V.\n    DISPLAY \"CLOSED\" X\"AB\" B\"10\" N\"N\"."
            + "\n    DISPLAY (\"A\"), \"B\"; \"C\".\nEXEC SQL SELECT A||\"B\"||C END-EXEC.\n>>PAGE\"X\"\n>>IF (\"A\" = \"A\")\n>>END-IF"), edition);
        Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
        Assert.Contains("KEPT", text);
    }

    private static TheoryData<int, string, string> Cross(params (string Line, string Code)[] cases)
    {
        var data = new TheoryData<int, string, string>();
        foreach (int edition in new[] { 2002, 2014, 2023 })
            foreach (var (line, code) in cases) data.Add(edition, line, code);
        return data;
    }
}
