// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The real-terminal tests of the screen facility on Windows (docs/rearchitecture/DESIGN-screen-facility.md section 6.4, tests 1
/// and 4 to 7): the driver process (tests/WiseOwl.Cobol.Tests.TerminalDriver) runs the console terminal in a pseudoconsole, and
/// the console host's own rendering of the console, read by <see cref="Ecma48Screen"/>, is the expected screen. The expected
/// attributes and colors are the clauses' (§2023:9.2.7 the color numbers; the renditions of the design's section 5.3); the
/// device choices are rows I11 and I13 of the design's section 2.14. They run where there is a pseudoconsole: Windows.
/// </summary>
public sealed class PseudoTerminalTests
{
    private static readonly TimeSpan Limit = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);
    private static readonly TerminalSize Size = new(24, 80);

    private sealed class WindowsFactAttribute : FactAttribute
    {
        public WindowsFactAttribute()
        {
            if (!OperatingSystem.IsWindows()) Skip = "a Windows pseudoconsole";
        }
    }

    private static int CellsOf(int codePoint) =>
        ScreenCellWidth.Of(codePoint);

    /// <summary>The driver in a pseudoconsole, with color: <c>NO_COLOR</c> and <c>TERM</c> of the test's own environment are
    /// taken away. <paramref name="standardInput"/> names a file the driver's standard input is redirected from.</summary>
    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private static PseudoConsole Start(string scenario, string? standardInput = null)
    {
        Assert.True(OperatingSystem.IsWindows());
        string here = AppContext.BaseDirectory;
        string driver = Path.Combine(here, "WiseOwl.Cobol.Tests.TerminalDriver.dll");
        Assert.True(File.Exists(driver), driver);
        string command = $"set NO_COLOR=&set TERM=&dotnet \"{driver}\" {scenario}";
        if (standardInput is not null) command += $" < \"{standardInput}\"";
        return new PseudoConsole($"cmd.exe /d /s /c \"{command}\"", Size, CellsOf);
    }

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private static string Shown(PseudoConsole console) =>
        "the console shows:\n" + console.Look(s => s.Text()) + "\nreceived:\n" + console.Received.Replace("\u001B", "<ESC>", StringComparison.Ordinal);

    private static void AssertRun(Ecma48Screen screen, int line, int column, string text, ScreenAttributes attributes, int foreground = -1, int background = -1)
    {
        for (int i = 0; i < text.Length; i++)
        {
            var expected = new Ecma48Screen.Cell(text[i].ToString(), attributes, foreground, background);
            Assert.True(expected == screen[line, column + i], $"line {line}, column {column + i}: expected {expected}, the console shows {screen[line, column + i]}");
        }
    }

    /// <summary>Test 1: a screen with every attribute and two colors is drawn where it should be, a device DISPLAY in screen
    /// mode lands at the screen's cursor, and what the program writes after the screen lands below it. Test 4: after a CJK
    /// character the following field starts at its own column.</summary>
    [WindowsFact]
    public void AScreenIsDrawnWhereItShouldBe_AndLaterOutputLandsBelowIt()
    {
        if (!OperatingSystem.IsWindows()) return;
        using PseudoConsole console = Start("draw");
        Assert.True(console.WaitFor(s => s.Text().Contains("AFTER THE SCREEN", StringComparison.Ordinal), Limit), Shown(console));
        Assert.Equal(0u, console.WaitForExit(Limit));
        try
        {
            console.Look(s =>
            {
                AssertRun(s, 1, 1, "PLAIN", ScreenAttributes.None);
                AssertRun(s, 2, 3, "BRIGHT", ScreenAttributes.Highlight);
                AssertRun(s, 3, 5, "DIM", ScreenAttributes.Lowlight);
                AssertRun(s, 4, 7, "LINED", ScreenAttributes.Underline);
                AssertRun(s, 6, 11, "TURNED", ScreenAttributes.ReverseVideo);
                AssertRun(s, 7, 13, "RED ON BLUE", ScreenAttributes.None, foreground: 4, background: 1);
                Assert.Equal("        BLINKS", s.Line(5));
                // Test 4: the two characters take columns 1 to 4, and NEXT stands at column 9.
                Assert.Equal("\u4E2D", s[8, 1].Text);
                Assert.Equal("\u6587", s[8, 3].Text);
                AssertRun(s, 8, 9, "NEXT", ScreenAttributes.None);
                // The combining character of line 9 is not judged here: the Windows console host keeps it in a cell of its own and
                // writes the line as text, so its rendering cannot show whether Z stands at column 6 (VtWriterTests shows the rule).
                // Row I13: a device DISPLAY in screen mode writes at the screen's cursor.
                Assert.Equal("IN SCREEN MODE", s.Line(11));
                // The text of a device DISPLAY is shown whole: each of its three wide characters has two cells, and X follows them.
                Assert.Equal("\u65E5", s[12, 1].Text);
                Assert.Equal("\u672C", s[12, 3].Text);
                Assert.Equal("\u8A9E", s[12, 5].Text);
                AssertRun(s, 12, 7, "X", ScreenAttributes.None);
                Assert.Equal("AFTER THE SCREEN", s.Line(13));
                Assert.True(s.CursorVisible);
                Assert.False(s.AskedCursorPosition);
                return 0;
            });
        }
        catch (Xunit.Sdk.XunitException e)
        {
            Assert.Fail(e.Message + "\n" + Shown(console));
        }
    }

    /// <summary>Test 7: standard input redirected with standard output a terminal: the screen is drawn and the keys come from
    /// the stream.</summary>
    [WindowsFact]
    public void WithStandardInputRedirected_TheScreenIsDrawn_AndTheKeysComeFromTheStream()
    {
        if (!OperatingSystem.IsWindows()) return;
        string keys = Path.Combine(Path.GetTempPath(), "wiseowl-screen-keys-" + Guid.NewGuid().ToString("N") + ".txt");
        File.WriteAllText(keys, "ADA\r\n");
        try
        {
            using PseudoConsole console = Start("accept", keys);
            Assert.True(console.WaitFor(s => s.Text().Contains("GOT ADA IN 24x80", StringComparison.Ordinal), Limit), Shown(console));
            Assert.Equal(0u, console.WaitForExit(Limit));
            Assert.True(console.Look(s => s.Line(2)) == "NAME: ADA", Shown(console));
            Assert.True(console.Look(s => s.Line(3)) == "GOT ADA IN 24x80", Shown(console));
        }
        finally
        {
            File.Delete(keys);
        }
    }

    /// <summary>Section 5.4 and row I13: while a screen is shown, a device DISPLAY writes at the screen's cursor and a device
    /// ACCEPT reads the line keyed there, with the editor's keys; the next DISPLAY starts on the line below.</summary>
    [WindowsFact]
    public void InScreenMode_ADeviceAcceptReadsItsLineOnTheScreen()
    {
        if (!OperatingSystem.IsWindows()) return;
        using PseudoConsole console = Start("line");
        Assert.True(console.WaitFor(s => s.Line(3) == "NAME?", Limit), Shown(console));
        console.Send("BOX\u007FB\r");   // B O X, Backspace, B, Enter
        Assert.True(console.WaitFor(s => s.Text().Contains("LINE BOB", StringComparison.Ordinal), Limit), Shown(console));
        Assert.Equal(0u, console.WaitForExit(Limit));
        // What the program writes to standard error is text of the screen as well: it stands on its own line and stays when
        // the screen is shown again.
        Assert.True(console.Look(s => s.Line(1) == "TITLE SHOWN AGAIN" && s.Line(3) == "NAME? BOB" && s.Line(4) == "HELLO BOB"
            && s.Line(5) == "ON STANDARD ERROR" && s.Line(6) == "LINE BOB"), Shown(console));
    }

    /// <summary>Test 5: the window is resized during an ACCEPT: the screen is drawn again and the ACCEPT completes.</summary>
    [WindowsFact]
    public void AResizeDuringAnAccept_DrawsTheScreenAgain_AndTheAcceptCompletes()
    {
        if (!OperatingSystem.IsWindows()) return;
        using PseudoConsole console = Start("accept");
        Assert.True(console.WaitFor(s => s.Line(2).StartsWith("NAME:", StringComparison.Ordinal), Limit), Shown(console));
        console.Send("AB");
        Assert.True(console.WaitFor(s => s.Line(2) == "NAME: AB", Limit), Shown(console));
        console.Resize(new TerminalSize(30, 100));
        console.Send("C");
        Assert.True(console.WaitFor(s => s.Line(2) == "NAME: ABC", Limit), Shown(console));
        Assert.True(console.Look(s => s[2, 1].Attributes == ScreenAttributes.Highlight && s[2, 7].Attributes == ScreenAttributes.Underline), Shown(console));
        console.Send("\r");
        Assert.True(console.WaitFor(s => s.Text().Contains("GOT ABC IN 30x100", StringComparison.Ordinal), Limit), Shown(console));
        Assert.Equal(0u, console.WaitForExit(Limit));
    }

    /// <summary>Test 6: the program is interrupted during an ACCEPT: the cursor is visible again and the program has ended.</summary>
    [WindowsFact]
    public void AnInterruptDuringAnAccept_GivesTheConsoleBack()
    {
        if (!OperatingSystem.IsWindows()) return;
        using PseudoConsole console = Start("interrupt");
        Assert.True(console.WaitFor(s => s.Line(2).StartsWith("NAME:", StringComparison.Ordinal) && !s.CursorVisible, Limit), Shown(console));
        // Control and C, as a console host that asked for the keys of the Windows console reads it (key down, then key up),
        // and as the character every other terminal sends.
        console.Send("\u001B[67;46;3;1;8;1_\u001B[67;46;3;0;8;1_");
        if (console.WaitForExit(TimeSpan.FromSeconds(5)) is null) console.Send("\u0003");
        Assert.True(console.WaitForExit(Limit) is not null, Shown(console));
        Assert.True(console.WaitFor(s => s.CursorVisible, Limit), Shown(console));
        Assert.DoesNotContain("GOT", console.Look(s => s.Text()), StringComparison.Ordinal);
    }

    /// <summary>The keys of a console (design section 4.4, rows I8 and I9).</summary>
    [Theory]
    [InlineData('\r', ConsoleKey.Enter, false, TerminalKeyKind.Enter, 0)]
    [InlineData('\t', ConsoleKey.Tab, false, TerminalKeyKind.Tab, 0)]
    [InlineData('\t', ConsoleKey.Tab, true, TerminalKeyKind.BackTab, 0)]
    [InlineData('\0', ConsoleKey.UpArrow, false, TerminalKeyKind.Up, 0)]
    [InlineData('\0', ConsoleKey.DownArrow, false, TerminalKeyKind.Down, 0)]
    [InlineData('\0', ConsoleKey.LeftArrow, false, TerminalKeyKind.Left, 0)]
    [InlineData('\0', ConsoleKey.RightArrow, false, TerminalKeyKind.Right, 0)]
    [InlineData('\0', ConsoleKey.Home, false, TerminalKeyKind.Home, 0)]
    [InlineData('\0', ConsoleKey.End, false, TerminalKeyKind.End, 0)]
    [InlineData('\b', ConsoleKey.Backspace, false, TerminalKeyKind.Backspace, 0)]
    [InlineData('\0', ConsoleKey.Delete, false, TerminalKeyKind.Delete, 0)]
    [InlineData('\0', ConsoleKey.Insert, false, TerminalKeyKind.Insert, 0)]
    [InlineData('\0', ConsoleKey.PageUp, false, TerminalKeyKind.PageUp, 0)]
    [InlineData('\0', ConsoleKey.PageDown, false, TerminalKeyKind.PageDown, 0)]
    [InlineData('\u001B', ConsoleKey.Escape, false, TerminalKeyKind.Escape, 0)]
    [InlineData('\0', ConsoleKey.F1, false, TerminalKeyKind.Function, 1)]
    [InlineData('\0', ConsoleKey.F12, false, TerminalKeyKind.Function, 12)]
    [InlineData('\0', ConsoleKey.F1, true, TerminalKeyKind.Function, 13)]
    [InlineData('\0', ConsoleKey.F12, true, TerminalKeyKind.Function, 24)]
    [InlineData('\0', ConsoleKey.F24, false, TerminalKeyKind.Function, 24)]
    [InlineData('\0', ConsoleKey.Clear, false, TerminalKeyKind.Other, 0)]
    public void AConsoleKey_IsItsTerminalKey(char character, ConsoleKey key, bool shift, TerminalKeyKind kind, int number)
    {
        Assert.Equal(new TerminalKey(kind, '\0', number), ConsoleTerminal.Translate(new ConsoleKeyInfo(character, key, shift, alt: false, control: false)));
    }

    [Fact]
    public void ACharacterKey_IsItsCharacter_AndAControlCharacterIsRefused()
    {
        Assert.Equal(TerminalKey.Of('a'), ConsoleTerminal.Translate(new ConsoleKeyInfo('a', ConsoleKey.A, false, false, false)));
        Assert.Equal(TerminalKey.Of('A'), ConsoleTerminal.Translate(new ConsoleKeyInfo('A', ConsoleKey.A, true, false, false)));
        Assert.Equal(TerminalKey.Of('\u4E2D'), ConsoleTerminal.Translate(new ConsoleKeyInfo('\u4E2D', ConsoleKey.None, false, false, false)));
        // AltGr is Control and Alt on a Windows keyboard: the character it types is a character.
        Assert.Equal(TerminalKey.Of('@'), ConsoleTerminal.Translate(new ConsoleKeyInfo('@', ConsoleKey.Q, false, alt: true, control: true)));
        Assert.Equal(new TerminalKey(TerminalKeyKind.Other), ConsoleTerminal.Translate(new ConsoleKeyInfo('\u0001', ConsoleKey.A, false, false, control: true)));
        Assert.Equal(new TerminalKey(TerminalKeyKind.Other), ConsoleTerminal.Translate(new ConsoleKeyInfo('\0', ConsoleKey.LeftArrow, false, false, control: true)));
    }
}
