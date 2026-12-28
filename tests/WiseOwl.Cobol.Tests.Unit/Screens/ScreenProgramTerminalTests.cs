// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// Compiled programs with a SCREEN SECTION on a real terminal (docs/rearchitecture/DESIGN-screen-facility.md section 6.4, tests
/// 1, 2, 3, 7 and 8): each program is compiled once, runs as a process of its own in a pseudo-terminal, is typed into, and the
/// screen the terminal is asked to show, read by <see cref="Ecma48Screen"/>, is compared with the expected one. So the whole
/// path is under test: the compiler's lowering, the run unit's process entry, the screen engine, the console terminal and the
/// device. The last test runs a program on pipes, with no terminal at all.
/// </summary>
public sealed class ScreenProgramTerminalTests : IClassFixture<RunUnitProcessBoundaryTests.CompiledPrograms>
{
    private static readonly TerminalSize Size = new(24, 80);

    private readonly RunUnitProcessBoundaryTests.CompiledPrograms _programs;

    public ScreenProgramTerminalTests(RunUnitProcessBoundaryTests.CompiledPrograms programs)
    {
        _programs = programs;
    }

    /// <summary>One item of each attribute and one of two colors, a national item of two wide characters, and two device DISPLAY
    /// statements after the screen.</summary>
    private const string Draw = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRDRAW.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 KANJI PIC N(6) VALUE NX"4E2D6587".
        SCREEN SECTION.
        01 S1.
           05 LINE 1 COLUMN 1 VALUE "PLAIN".
           05 LINE 2 COLUMN 3 VALUE "BRIGHT" HIGHLIGHT.
           05 LINE 3 COLUMN 5 VALUE "DIM" LOWLIGHT.
           05 LINE 4 COLUMN 7 VALUE "LINED" UNDERLINE.
           05 LINE 5 COLUMN 9 VALUE "BLINKS" BLINK.
           05 LINE 6 COLUMN 11 VALUE "TURNED" REVERSE-VIDEO.
           05 LINE 7 COLUMN 13 VALUE "RED ON BLUE" FOREGROUND-COLOR 4 BACKGROUND-COLOR 1.
           05 LINE 8 COLUMN 1 PIC N(6) FROM KANJI.
           05 LINE 8 COLUMN 9 VALUE "NEXT".
        PROCEDURE DIVISION.
        P1.
            DISPLAY S1.
            DISPLAY " AT THE CURSOR".
            DISPLAY "ON THE NEXT LINE".
            GOBACK.

        """;

    /// <summary>Two input fields, displayed and then accepted; a second screen shows the data items, the CRT status and the
    /// cursor locator the ACCEPT left.</summary>
    private const string TwoFields = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRKEYS.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            CRT STATUS IS CRT-ST
            CURSOR IS CUR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 CUR PIC 9(6) VALUE 0.
        01 CRT-ST PIC X(4) VALUE "????".
        01 FIRST-NAME PIC X(8) VALUE SPACES.
        01 LAST-NAME PIC X(8) VALUE SPACES.
        SCREEN SECTION.
        01 S1.
           05 LINE 2 COLUMN 1 VALUE "FIRST:".
           05 LINE 2 COLUMN 8 PIC X(8) USING FIRST-NAME.
           05 LINE 3 COLUMN 1 VALUE "LAST:".
           05 LINE 3 COLUMN 8 PIC X(8) USING LAST-NAME.
        01 R1.
           05 LINE 10 COLUMN 1 PIC X(8) FROM FIRST-NAME.
           05 LINE 11 COLUMN 1 PIC X(8) FROM LAST-NAME.
           05 LINE 12 COLUMN 1 PIC X(4) FROM CRT-ST.
           05 LINE 13 COLUMN 1 PIC 9(6) FROM CUR.
        PROCEDURE DIVISION.
        P1.
            DISPLAY S1.
            ACCEPT S1.
            DISPLAY R1.
            GOBACK.

        """;

    /// <summary>Two ACCEPT statements of one field; a second screen shows the CRT status each left.</summary>
    private const string FunctionKeys = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRFKEY.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            CRT STATUS IS CRT-ST.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 CRT-ST PIC X(4) VALUE "????".
        01 ST1 PIC X(4) VALUE SPACES.
        01 ST2 PIC X(4) VALUE SPACES.
        01 NAME PIC X(5) VALUE SPACES.
        SCREEN SECTION.
        01 S1.
           05 LINE 2 COLUMN 1 VALUE "NAME:".
           05 LINE 2 COLUMN 7 PIC X(5) USING NAME.
        01 R1.
           05 LINE 10 COLUMN 1 VALUE "FIRST".
           05 LINE 10 COLUMN 8 PIC X(4) FROM ST1.
           05 LINE 11 COLUMN 1 VALUE "SECOND".
           05 LINE 11 COLUMN 8 PIC X(4) FROM ST2.
        PROCEDURE DIVISION.
        P1.
            DISPLAY S1.
            ACCEPT S1.
            MOVE CRT-ST TO ST1.
            DISPLAY R1.
            ACCEPT S1.
            MOVE CRT-ST TO ST2.
            DISPLAY R1.
            GOBACK.

        """;

    /// <summary>An ACCEPT of a screen and then an ACCEPT of a line from the device, each answered by a DISPLAY on the device.</summary>
    private const string ScreenThenLine = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRPIPE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            CRT STATUS IS CRT-ST.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 CRT-ST PIC X(4) VALUE "????".
        01 FIRST-NAME PIC X(8) VALUE SPACES.
        01 LAST-NAME PIC X(8) VALUE SPACES.
        01 REPLY PIC X(11) VALUE SPACES.
        SCREEN SECTION.
        01 S1.
           05 LINE 2 COLUMN 8 PIC X(8) USING FIRST-NAME.
           05 LINE 3 COLUMN 8 PIC X(8) USING LAST-NAME.
        PROCEDURE DIVISION.
        P1.
            ACCEPT S1.
            DISPLAY "FIRST=" FIRST-NAME " LAST=" LAST-NAME " STATUS=" CRT-ST.
            ACCEPT REPLY.
            DISPLAY "REPLY=" REPLY.
            GOBACK.

        """;

    private PseudoTerminal Start(string name, string source, string? standardInput = null) =>
        PseudoTerminal.Start(_programs.Build(name, source), "", Size, standardInput);

    /// <summary>Test 1. Each literal stands at its LINE and COLUMN in the rendition of its clauses; foreground color 4 is red
    /// and background color 1 is blue (§2023:9.2.7). The national item of six positions shows its two wide characters in four
    /// cells, and the item after it stands at its own column 9 (design section 5.6). After DISPLAY of the screen the cursor
    /// stands after the last character drawn (row U4), so the first device DISPLAY writes from line 8, column 13, and the second
    /// on line 9 (row I13). The run unit's end leaves screen mode with the cursor below the screen: the shell's line is
    /// line 10.</summary>
    [PseudoTerminalFact]
    public void ADisplayedScreen_ShowsItsAttributesAndColors_AndADeviceDisplayContinuesAtTheCursor()
    {
        using PseudoTerminal terminal = Start("SCRDRAW", Draw);
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        // A console host hides the cursor while it renders and shows it again after the last line.
        Assert.True(terminal.WaitFor(s => s.CursorVisible), terminal.Shown());
        PseudoTerminalTests.AssertShows(terminal, s =>
        {
            PseudoTerminalTests.AssertRun(s, 1, 1, "PLAIN", ScreenAttributes.None);
            PseudoTerminalTests.AssertRun(s, 2, 3, "BRIGHT", ScreenAttributes.Highlight);
            PseudoTerminalTests.AssertRun(s, 3, 5, "DIM", ScreenAttributes.Lowlight);
            PseudoTerminalTests.AssertRun(s, 4, 7, "LINED", ScreenAttributes.Underline);
            Assert.Equal("        BLINKS", s.Line(5));
            // The Windows console host does not say that a character blinks; a pty hands over what the terminal was sent.
            if (!OperatingSystem.IsWindows()) PseudoTerminalTests.AssertRun(s, 5, 9, "BLINKS", ScreenAttributes.Blink);
            PseudoTerminalTests.AssertRun(s, 6, 11, "TURNED", ScreenAttributes.ReverseVideo);
            PseudoTerminalTests.AssertRun(s, 7, 13, "RED ON BLUE", ScreenAttributes.None, foreground: 4, background: 1);
            Assert.Equal("\u4E2D", s[8, 1].Text);
            Assert.Equal("\u6587", s[8, 3].Text);
            PseudoTerminalTests.AssertRun(s, 8, 5, "    NEXT AT THE CURSOR", ScreenAttributes.None);
            Assert.Equal("ON THE NEXT LINE", s.Line(9));
            Assert.Equal("PROGRAM ENDED 0", s.Line(10));
            Assert.False(s.AskedCursorPosition);
        });
    }

    /// <summary>Test 2. Text, Tab, text, Enter in two fields: each field's characters are in its data item, the CRT status is
    /// 0000 ("Termination was achieved by the operator pressing the enter key", §2023:9.2.3), and the cursor locator says where
    /// the visible cursor stood at the terminator key, line 3 and column 12 after KING from column 8: "The first three
    /// characters represent a three-digit number giving the line number" and the second three the column (§2023:9.2.5).</summary>
    [PseudoTerminalFact]
    public void TextTabTextEnter_FillsBothDataItems_WithCrtStatus0000_AndTheCursorLocator()
    {
        using PseudoTerminal terminal = Start("SCRKEYS", TwoFields);
        Assert.True(terminal.WaitFor(s => s.Line(3) == "LAST:"), terminal.Shown());
        terminal.Send("ADA\tKING");
        Assert.True(terminal.WaitFor(s => s.Line(2) == "FIRST: ADA" && s.Line(3) == "LAST:  KING" && (s.CursorLine, s.CursorColumn) == (3, 12)),
            terminal.Shown());
        terminal.Send("\r");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        AssertTwoFields(terminal);
    }

    private static void AssertTwoFields(PseudoTerminal terminal) =>
        PseudoTerminalTests.AssertShows(terminal, s =>
        {
            Assert.Equal("FIRST: ADA", s.Line(2));
            Assert.Equal("LAST:  KING", s.Line(3));
            Assert.Equal("ADA", s.Line(10));
            Assert.Equal("KING", s.Line(11));
            Assert.Equal("0000", s.Line(12));
            Assert.Equal("003012", s.Line(13));
            Assert.Equal("PROGRAM ENDED 0", s.Line(14));
        });

    /// <summary>Test 3. F3 ends the ACCEPT with CRT status 1003: "Termination was achieved by the operator pressing a function
    /// key. The number of the function key that was pressed is given by the numeric value of xxx" (§2023:9.2.3). Page Down is
    /// a context-dependent function key, 2xxx, and its number is the implementor's: 2002 (row I9).</summary>
    [PseudoTerminalFact]
    public void F3AndPageDown_EndTheAccept_WithCrtStatus1003And2002()
    {
        using PseudoTerminal terminal = Start("SCRFKEY", FunctionKeys);
        Assert.True(terminal.WaitFor(s => s.Line(2) == "NAME:" && (s.CursorLine, s.CursorColumn) == (2, 7)), terminal.Shown());
        terminal.Send("\u001BOR");   // F3, as a terminal in application mode and a console host send it
        Assert.True(terminal.WaitFor(s => s.Line(10) == "FIRST  1003"), terminal.Shown());
        terminal.Send("\u001B[6~");   // Page Down
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        PseudoTerminalTests.AssertShows(terminal, s =>
        {
            Assert.Equal("FIRST  1003", s.Line(10));
            Assert.Equal("SECOND 2002", s.Line(11));
        });
    }

    /// <summary>Test 7. Standard input redirected from a file with standard output a terminal: the screen is drawn on the
    /// terminal, and the keys of the ACCEPT are the stream's characters, a horizontal tabulation the Tab key and the line's end
    /// the Enter key (design section 5.4). The program does what it does with the same keys typed.</summary>
    [PseudoTerminalFact]
    public void WithStandardInputRedirected_TheProgramDrawsItsScreen_AndReadsItsKeysFromTheStream()
    {
        string directory = ScratchDirectory.Create("screen-keys-");
        try
        {
            string keys = Path.Combine(directory, "keys.txt");
            File.WriteAllText(keys, "ADA\tKING" + Environment.NewLine);
            using PseudoTerminal terminal = Start("SCRKEYS", TwoFields, keys);
            Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
            AssertTwoFields(terminal);
        }
        finally
        {
            ScratchDirectory.Remove(directory);
        }
    }

    /// <summary>Test 8 with compiled programs: one that waits in an ACCEPT of a screen in two colors, and one with no screen that waits
    /// in a device ACCEPT, for whose line .NET takes the terminal's echo and line editing. SIGTERM (<c>kill</c>) and SIGHUP (the
    /// session went away) end them, and the terminal is as it was.</summary>
    [LinuxTerminalTheory]
    [InlineData("SCRWAIT", WaitingInAScreen, "TERM", 143)]
    [InlineData("SCRWAIT", WaitingInAScreen, "HUP", 129)]
    [InlineData("DEVWAIT", WaitingInADeviceAccept, "TERM", 143)]
    [InlineData("DEVWAIT", WaitingInADeviceAccept, "HUP", 129)]
    public void ASignalDuringAnAcceptOfAProgram_GivesTheTerminalBack(string id, string source, string signal, int exitCode)
    {
        using PseudoTerminal terminal = Start(id, source);
        Assert.True(terminal.WaitFor(s => s.Text().Contains("NAME:", StringComparison.Ordinal)), terminal.Shown());
        // The program shows the key it has read, so it is its ACCEPT that the signal ends.
        terminal.Send("K");
        Assert.True(terminal.WaitFor(s => s.Text().Contains("NAME: K", StringComparison.Ordinal)), terminal.Shown());
        PseudoTerminalTests.AssertGivenBackAtSignal(terminal, signal, exitCode);
        Assert.DoesNotContain("ACCEPTED", terminal.Received, StringComparison.Ordinal);
    }

    private const string WaitingInAScreen = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SCRWAIT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 ANSWER PIC X(8) VALUE SPACES.
        SCREEN SECTION.
        01 S1 FOREGROUND-COLOR 7 BACKGROUND-COLOR 1.
           05 LINE 2 COLUMN 1 VALUE "NAME:".
           05 LINE 2 COLUMN 7 PIC X(8) USING ANSWER.
        PROCEDURE DIVISION.
        P1.
            DISPLAY S1.
            ACCEPT S1.
            DISPLAY "ACCEPTED".
            GOBACK.

        """;

    private const string WaitingInADeviceAccept = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DEVWAIT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 ANSWER PIC X(8) VALUE SPACES.
        PROCEDURE DIVISION.
        P1.
            DISPLAY "NAME: " WITH NO ADVANCING.
            ACCEPT ANSWER.
            DISPLAY "ACCEPTED".
            GOBACK.

        """;

    /// <summary>A program on pipes, with no terminal: the keys of its screen ACCEPT are the characters of standard input, and a
    /// carriage return is the Enter key the moment it arrives, although the pipe stays open and nothing follows it. The line
    /// feed that comes later belongs to that Enter, so the device ACCEPT after it reads the line that follows, whole. A device
    /// DISPLAY goes to standard output, which is no terminal here.</summary>
    [Fact]
    public void OnPipes_ACarriageReturnEndsTheScreenAccept_AndTheNextLineIsTheDeviceAccepts()
    {
        using LiveProcess program = LiveProcess.Start(new ProcessStartInfo("dotnet", $"\"{_programs.Build("SCRPIPE", ScreenThenLine)}\""));
        program.SendText("ADA\tKING\r");
        Assert.Equal("FIRST=ADA      LAST=KING     STATUS=0000", program.ExpectLine());
        program.SendText("\nSECOND LINE\r\n");
        Assert.Equal("REPLY=SECOND LINE", program.ExpectLine());
        program.ExpectExit();
    }

    /// <summary>"If positioning is not applicable on the hardware device, the operating system will ignore the positioning specified or
    /// implied by the DISPLAY statement" (§2023:A.3 GR24, §2014:A.3 GR18, §2002:B.3 GR7). A pipe has no positions: the
    /// DISPLAY of a screen record at line 5, column 10 is successful, and the lines of the device DISPLAY statements beside it are the
    /// whole of standard output, with no blank line, space or control sequence for the position.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void OnAPipe_ThePositionsOfAScreenDisplayAreIgnored(int edition)
    {
        string id = "SCRNOPOS" + edition;
        string dll = _programs.Build(id, $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 LINE 2 COLUMN 8 VALUE "TEXT".
            PROCEDURE DIVISION.
            P1.
                DISPLAY "BEFORE".
                DISPLAY S1 AT LINE 5 COLUMN 10
                    ON EXCEPTION DISPLAY "EXCEPTION"
                    NOT ON EXCEPTION DISPLAY "SHOWN"
                END-DISPLAY.
                DISPLAY "AFTER".
                GOBACK.

            """, edition);
        using LiveProcess program = LiveProcess.Start(new ProcessStartInfo("dotnet", $"\"{dll}\""));
        Assert.Equal("BEFORE", program.ExpectLine());
        Assert.Equal("SHOWN", program.ExpectLine());
        Assert.Equal("AFTER", program.ExpectLine());
        Assert.Null(program.ReadLine());
        program.ExpectExit();
    }
}
