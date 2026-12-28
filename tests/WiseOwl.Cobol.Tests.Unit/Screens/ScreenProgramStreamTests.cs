// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// Compiled programs with a SCREEN SECTION at each edition that has one, run as a process of their own that writes its control
/// sequences to a pipe (<c>WISEOWL_COBOL_TERMINAL=vt</c>, docs/rearchitecture/DESIGN-screen-facility.md section 5.2). The test
/// reads them with <see cref="Ecma48Screen"/>, so it judges what the terminal is told: the rules of the device, which the dump
/// of the virtual screen (section 6.2) does not hold.
/// </summary>
public sealed class ScreenProgramStreamTests : IClassFixture<RunUnitProcessBoundaryTests.CompiledPrograms>
{
    private static readonly TerminalSize Size = new(6, 30);

    private readonly RunUnitProcessBoundaryTests.CompiledPrograms _programs;

    public ScreenProgramStreamTests(RunUnitProcessBoundaryTests.CompiledPrograms programs)
    {
        _programs = programs;
    }

    /// <summary>Compile the program at <paramref name="edition"/>, run it, and answer what it wrote to its terminal.
    /// <paramref name="noColor"/> and <paramref name="term"/> are the variables that say a terminal is monochrome, absent when null.</summary>
    private string Run(string name, string source, int edition, string? noColor = null, string? term = null)
    {
        string id = name + edition;
        var start = new ProcessStartInfo("dotnet", $"\"{_programs.Build(id, source.Replace("PROGID", id, StringComparison.Ordinal), edition)}\"");
        start.Environment[TerminalSettings.TerminalVariable] = "vt";
        start.Environment[TerminalSettings.SizeVariable] = $"{Size.Lines}x{Size.Columns}";
        start.Environment.Remove(TerminalSettings.NoColorVariable);
        start.Environment.Remove(TerminalSettings.TermVariable);
        if (noColor is not null) start.Environment[TerminalSettings.NoColorVariable] = noColor;
        if (term is not null) start.Environment[TerminalSettings.TermVariable] = term;
        ProcessObservation run = ProcessObserver.ObserveOrThrow(start);
        Assert.True(run.ExitCode == 0, run.Stderr);
        return run.Stdout;
    }

    private static Ecma48Screen NewDevice() => new(Size, ScreenCellWidth.Of);

    /// <summary>"For a monochrome terminal, the color attributes are mapped onto other attributes by the implementor"
    /// (§2002:9.2.7), and the mapping is the implementor's to define and document (§2002:B.1 item 25, §2014:A.1 item 27,
    /// §2023:A.1 item 27). The documented one (docs/conformance, DOC-A.1-27): a terminal is monochrome when <c>NO_COLOR</c> is
    /// set or <c>TERM</c> is <c>dumb</c>, and then the colors are omitted, mapped onto no other attribute, and every other
    /// attribute shows as the program wrote it. So the item with colors alone shows with no attribute, and the item with
    /// colors and UNDERLINE with UNDERLINE alone. On a terminal that is not monochrome the same program shows its color numbers.
    /// A runtime that maps a color onto HIGHLIGHT or REVERSE-VIDEO, or that leaves out the attributes with the colors, shows
    /// other cells.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AMonochromeTerminal_ShowsNoColor_AndTheOtherAttributesAsWritten(int edition)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 FOREGROUND-COLOR 6 VALUE "ONE".
               05 LINE 2 COLUMN 1 FOREGROUND-COLOR 4 BACKGROUND-COLOR 1 VALUE "COLORS".
               05 LINE 3 COLUMN 1 UNDERLINE FOREGROUND-COLOR 2 BACKGROUND-COLOR 7 VALUE "LINED".
               05 LINE 4 COLUMN 1 REVERSE-VIDEO HIGHLIGHT BLINK BACKGROUND-COLOR 3 VALUE "MANY".
               05 LINE 5 COLUMN 1 LOWLIGHT FOREGROUND-COLOR 5 VALUE "DIM".
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1.
                GOBACK.

            """;
        const ScreenAttributes many = ScreenAttributes.ReverseVideo | ScreenAttributes.Highlight | ScreenAttributes.Blink;

        Ecma48Screen color = NewDevice();
        color.Write(Run("SCRMONO", source, edition, term: "xterm-256color"));
        PseudoTerminalTests.AssertRun(color, 1, 1, "ONE", ScreenAttributes.None, foreground: 6);
        PseudoTerminalTests.AssertRun(color, 2, 1, "COLORS", ScreenAttributes.None, foreground: 4, background: 1);
        PseudoTerminalTests.AssertRun(color, 3, 1, "LINED", ScreenAttributes.Underline, foreground: 2, background: 7);
        PseudoTerminalTests.AssertRun(color, 4, 1, "MANY", many, background: 3);
        PseudoTerminalTests.AssertRun(color, 5, 1, "DIM", ScreenAttributes.Lowlight, foreground: 5);

        foreach (string written in new[] { Run("SCRMONO", source, edition, noColor: "1"), Run("SCRMONO", source, edition, term: "dumb") })
        {
            Ecma48Screen monochrome = NewDevice();
            monochrome.Write(written);
            PseudoTerminalTests.AssertRun(monochrome, 1, 1, "ONE", ScreenAttributes.None);
            PseudoTerminalTests.AssertRun(monochrome, 2, 1, "COLORS", ScreenAttributes.None);
            PseudoTerminalTests.AssertRun(monochrome, 3, 1, "LINED", ScreenAttributes.Underline);
            PseudoTerminalTests.AssertRun(monochrome, 4, 1, "MANY", many);
            PseudoTerminalTests.AssertRun(monochrome, 5, 1, "DIM", ScreenAttributes.Lowlight);
        }
    }

    /// <summary>"During execution of a DISPLAY screen statement, the position and visibility of the cursor is undefined"
    /// (§2002:9.2.4, §2014:9.2.4, §2023:9.2.4). What Wise Owl COBOL documents that it does (docs/conformance,
    /// D-SCREEN-DISPLAY-CURSOR): the cursor is hidden while the statement draws and is left after the last character drawn. The
    /// first record declares its lower item first, so the last character drawn is Y in line 2 and not the last one of the screen.
    /// The second DISPLAY draws over a screen whose cursor shows, so the cursor is hidden again for it.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ADisplay_DrawsWithTheCursorHidden_AndLeavesItAfterTheLastCharacterDrawn(int edition)
    {
        string written = Run("SCRCURS", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 LINE 4 COLUMN 6 VALUE "LOW".
               05 LINE 2 COLUMN 3 VALUE "XY".
            01 S2.
               05 LINE 3 COLUMN 10 VALUE "NEXT".
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1.
                DISPLAY S2.
                GOBACK.

            """, edition);

        // The device reads one character at a time: each one that changes what it shows comes with the cursor hidden, and each
        // time the cursor shows again is the end of a DISPLAY.
        Ecma48Screen device = NewDevice();
        string shown = "";
        var places = new List<(string Shown, int Line, int Column)>();
        foreach (char c in written)
        {
            bool wasVisible = device.CursorVisible;
            device.Write([c]);
            string now = device.Text();
            if (now != shown) Assert.False(device.CursorVisible, $"the cursor shows while the screen becomes{Environment.NewLine}{now}");
            shown = now;
            if (!wasVisible && device.CursorVisible) places.Add((shown, device.CursorLine, device.CursorColumn));
        }

        const string first = "\n  XY\n\n     LOW", second = "\n  XY\n         NEXT\n     LOW";
        Assert.Equal([(first, 2, 5), (second, 3, 14)], places);
    }

    /// <summary>A device DISPLAY in screen mode writes at the terminal's cursor (docs/conformance, DOC-A.1-59), on the screen that the
    /// screen statements draw on. So BLANK SCREEN clears its text: "the screen is cleared and the cursor is placed at line 1, column
    /// 1" (§2002:13.16.7.2 GR2, §2014:13.18.7.2 GR2, §2023:13.18.7.3 GR2). The terminal shows each state the program makes: the two
    /// texts after their fields, then Z alone, then the text after Z.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void WhatADeviceDisplayWrites_IsPartOfTheScreen_AndBlankScreenClearsIt(int edition)
    {
        string written = Run("SCRMIX", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 LINE 2 COLUMN 5 VALUE "ONE".
            01 S2.
               05 LINE 3 COLUMN 5 VALUE "TWO".
            01 S3.
               05 BLANK SCREEN.
               05 LINE 4 COLUMN 1 VALUE "Z".
            PROCEDURE DIVISION.
            P1.
                DISPLAY "BEFORE".
                DISPLAY S1.
                DISPLAY "PLAIN".
                DISPLAY S2.
                DISPLAY "TAIL".
                DISPLAY S3.
                DISPLAY "AFTER".
                GOBACK.

            """, edition);
        Ecma48Screen device = NewDevice();
        var states = new List<string>();
        foreach (char c in written)
        {
            bool wasVisible = device.CursorVisible;
            device.Write([c]);
            if (!wasVisible && device.CursorVisible && (states.Count == 0 || states[^1] != device.Text())) states.Add(device.Text());
        }
        Assert.Equal(
            ["\n    ONE", "\n    ONEPLAIN", "\n    ONEPLAIN\n    TWO", "\n    ONEPLAIN\n    TWOTAIL", "\n\n\nZ", "\n\n\nZAFTER"], states);
    }

    /// <summary>The screen scrolls at its last line, and a clause of a screen item then acts on the lines as they stand: eight lines
    /// from line 1 of 6 leave the last five and an empty one. BLANK LINE clears "the entire line" of its item (§2023:13.18.7.3 GR1;
    /// §2002:13.16.7.2, §2014:13.18.7.2 GR1), and ERASE EOL from its column "to the end of the line" (§2023:13.18.21.4 GR1;
    /// §2002:13.16.19.3, §2014:13.18.21.3 GR1).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AfterDeviceDisplaysScrolledTheScreen_BlankLineAndEraseActOnTheLinesTheTerminalShows(int edition)
    {
        Ecma48Screen device = NewDevice();
        device.Write(Run("SCRROLL", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 N PIC 9.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 VALUE "TITLE".
            01 S2.
               05 LINE 2 COLUMN 1 BLANK LINE VALUE "NEW".
               05 LINE 3 COLUMN 5 ERASE EOL.
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1.
                PERFORM VARYING N FROM 1 BY 1 UNTIL N > 8
                    DISPLAY "LINE " N
                END-PERFORM.
                DISPLAY S2.
                GOBACK.

            """, edition));
        Assert.Equal("LINE 4\nNEW\nLINE\nLINE 7\nLINE 8", device.Text());
    }
}
