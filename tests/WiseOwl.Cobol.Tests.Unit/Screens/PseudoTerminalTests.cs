// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>A test that runs where the harness has a pseudo-terminal: on Windows and on Linux.</summary>
internal sealed class PseudoTerminalFactAttribute : FactAttribute
{
    public PseudoTerminalFactAttribute()
    {
        if (!PseudoTerminal.Exists) Skip = "the harness has a pseudo-terminal on Windows and on Linux";
    }
}

/// <summary>A test that runs in a Linux pty.</summary>
internal sealed class LinuxTerminalTheoryAttribute : TheoryAttribute
{
    public LinuxTerminalTheoryAttribute()
    {
        if (!OperatingSystem.IsLinux()) Skip = "a signal of a Unix host, and the line mode of a Unix terminal";
    }
}

/// <summary>
/// The real-terminal tests of the console terminal alone (docs/rearchitecture/DESIGN-screen-facility.md section 6.4): the driver
/// process (tests/WiseOwl.Cobol.Tests.TerminalDriver) runs the console terminal in a pseudo-terminal with no compiler between,
/// and the screen the terminal is asked to show, read by <see cref="Ecma48Screen"/>, is compared with the expected one. The
/// expected colors are the clause's numbers (§2023:9.2.7), the renditions those of the design's section 5.3, and the device
/// choices rows I11 and I13 of its section 2.14. <see cref="ScreenProgramTerminalTests"/> runs compiled programs the same way.
/// </summary>
public sealed class PseudoTerminalTests
{
    private static readonly TerminalSize Size = new(24, 80);

    /// <summary>The driver in a pseudo-terminal. <paramref name="standardInput"/> names a file the driver's standard input is
    /// redirected from.</summary>
    private static PseudoTerminal Start(string scenario, string? standardInput = null)
    {
        string driver = Path.Combine(AppContext.BaseDirectory, "WiseOwl.Cobol.Tests.TerminalDriver.dll");
        Assert.True(File.Exists(driver), driver);
        return PseudoTerminal.Start(driver, scenario, Size, standardInput);
    }

    internal static void AssertRun(Ecma48Screen screen, int line, int column, string text, ScreenAttributes attributes, int foreground = -1, int background = -1)
    {
        for (int i = 0; i < text.Length; i++)
        {
            var expected = new Ecma48Screen.Cell(text[i].ToString(), attributes, foreground, background);
            Assert.True(expected == screen[line, column + i], $"line {line}, column {column + i}: expected {expected}, the terminal shows {screen[line, column + i]}");
        }
    }

    /// <summary>Judge the interpreted screen; a failure says what the terminal shows and what it was sent.</summary>
    internal static void AssertShows(PseudoTerminal terminal, Action<Ecma48Screen> judge)
    {
        try
        {
            terminal.Look(s =>
            {
                judge(s);
                return 0;
            });
        }
        catch (Xunit.Sdk.XunitException e)
        {
            Assert.Fail(e.Message + "\n" + terminal.Shown());
        }
    }

    /// <summary>Test 1: a screen with every attribute and two colors is drawn where it should be, a device DISPLAY in screen
    /// mode lands at the screen's cursor (row I13), and what is written after the terminal left screen mode lands below the
    /// screen. Test 4: after a CJK character and after a combining character the following field starts at its own
    /// column.</summary>
    [PseudoTerminalFact]
    public void AScreenIsDrawnWhereItShouldBe_AndLaterOutputLandsBelowIt()
    {
        using PseudoTerminal terminal = Start("draw");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        // A console host hides the cursor while it renders and shows it again after the last line.
        Assert.True(terminal.WaitFor(s => s.CursorVisible), terminal.Shown());
        AssertShows(terminal, s =>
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
            if (!OperatingSystem.IsWindows())
            {
                // The Windows console host does not say that a character blinks, and it keeps a combining character in a cell
                // of its own and writes the line as text, so its rendering cannot show where Z stands (VtWriterTests shows both
                // rules on every platform). A pty hands over what the terminal was sent.
                AssertRun(s, 5, 9, "BLINKS", ScreenAttributes.Blink);
                Assert.Equal(new Ecma48Screen.Cell("e\u0301", ScreenAttributes.Underline, -1, -1), s[9, 1]);
                AssertRun(s, 9, 2, "ab  ", ScreenAttributes.Underline);
                AssertRun(s, 9, 6, "Z", ScreenAttributes.None);
            }
            // Row I13: a device DISPLAY in screen mode writes at the screen's cursor.
            Assert.Equal("IN SCREEN MODE", s.Line(11));
            // The text of a device DISPLAY is shown whole: each of its three wide characters has two cells, and X follows them.
            Assert.Equal("\u65E5", s[12, 1].Text);
            Assert.Equal("\u672C", s[12, 3].Text);
            Assert.Equal("\u8A9E", s[12, 5].Text);
            AssertRun(s, 12, 7, "X", ScreenAttributes.None);
            Assert.Equal("AFTER THE SCREEN", s.Line(13));
            Assert.Equal("PROGRAM ENDED 0", s.Line(14));
            Assert.False(s.AskedCursorPosition);
        });
    }

    /// <summary>Test 7: standard input redirected with standard output a terminal: the screen is drawn and the keys come from
    /// the stream.</summary>
    [PseudoTerminalFact]
    public void WithStandardInputRedirected_TheScreenIsDrawn_AndTheKeysComeFromTheStream()
    {
        string directory = ScratchDirectory.Create("screen-keys-");
        try
        {
            string keys = Path.Combine(directory, "keys.txt");
            File.WriteAllText(keys, "ADA\r\n");
            using PseudoTerminal terminal = Start("accept", keys);
            Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
            AssertShows(terminal, s =>
            {
                AssertRun(s, 2, 1, "NAME:", ScreenAttributes.Highlight);
                AssertRun(s, 2, 7, "ADA", ScreenAttributes.Underline);
                Assert.Equal("NAME: ADA", s.Line(2));
                Assert.Equal("GOT ADA IN 24x80", s.Line(3));
                Assert.Equal("PROGRAM ENDED 0", s.Line(4));
            });
        }
        finally
        {
            ScratchDirectory.Remove(directory);
        }
    }

    /// <summary>Section 5.4 and row I13: while a screen is shown, a device DISPLAY writes at the screen's cursor and a device
    /// ACCEPT reads the line keyed there, with the editor's keys; the next DISPLAY starts on the line below. What the program
    /// writes to standard error is text of the screen as well: it stands on its own line and stays when the screen is shown
    /// again.</summary>
    [PseudoTerminalFact]
    public void InScreenMode_ADeviceAcceptReadsItsLineOnTheScreen()
    {
        using PseudoTerminal terminal = Start("line");
        Assert.True(terminal.WaitFor(s => s.Line(3) == "NAME?"), terminal.Shown());
        terminal.Send("BOX\u007FB\r");   // B O X, Backspace, B, Enter
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        AssertShows(terminal, s =>
        {
            Assert.Equal("TITLE SHOWN AGAIN", s.Line(1));
            Assert.Equal("NAME? BOB", s.Line(3));
            Assert.Equal("HELLO BOB", s.Line(4));
            Assert.Equal("ON STANDARD ERROR", s.Line(5));
            Assert.Equal("LINE BOB", s.Line(6));
            Assert.Equal("PROGRAM ENDED 0", s.Line(7));
        });
    }

    /// <summary>Row I13, the last line: a device DISPLAY there scrolls the screen, and the terminal is scrolled with it. Sixty
    /// lines are written from line 2 of 24, then one line after the terminal left screen mode, and the shell's line: the
    /// terminal shows the last 21 of the 60 and those two, in order, as a terminal that was written the same text line by line
    /// does. A pty also shows that no line cost an erase of the display.</summary>
    [PseudoTerminalFact]
    public void MoreDeviceDisplayLinesThanTheTerminalHas_ScrollTheScreen()
    {
        using PseudoTerminal terminal = Start("log");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        AssertShows(terminal, s =>
        {
            for (int line = 1; line <= 21; line++) Assert.Equal(string.Create(CultureInfo.InvariantCulture, $"LOG LINE {line + 39}"), s.Line(line));
            Assert.Equal("AFTER THE LOG", s.Line(22));
            Assert.Equal("PROGRAM ENDED 0", s.Line(23));
            Assert.Equal("", s.Line(24));
        });
        if (!OperatingSystem.IsWindows())
        {
            string sent = terminal.Received;
            Assert.True(sent.LastIndexOf("\u001B[2J", StringComparison.Ordinal) < sent.IndexOf("LOG LINE 1", StringComparison.Ordinal), terminal.Shown());
        }
    }

    /// <summary>Keys typed while the program computes, before it reads a key: they are the keys of its next ACCEPT, and the
    /// terminal does not show them where its cursor happens to stand (a terminal that echoes shows them on line 10 here). The
    /// driver waits until the three keys have reached its terminal and only then reads.</summary>
    [PseudoTerminalFact]
    public void KeysTypedBeforeTheProgramReads_AreNotShownByTheTerminal_AndAreTheKeysOfTheAccept()
    {
        using PseudoTerminal terminal = Start(string.Create(CultureInfo.InvariantCulture, $"ahead {ObservationBudget.UnitMs}"));
        Assert.True(terminal.WaitFor(s => s.Line(1) == "READY"), terminal.Shown());
        terminal.Send("AB\r");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        Assert.True(terminal.Look(s => s.Text()) == "READY\nNAME: AB\nGOT AB IN 24x80\nPROGRAM ENDED 0", terminal.Shown());
    }

    /// <summary>Keys typed before the program showed its first screen, Enter among them: they are the keys of its first ACCEPT.
    /// A Unix terminal holds them as a line until then and makes a line feed of the Enter; what it showed of them, and what the
    /// program wrote before, is above the screen, which begins on an empty display.</summary>
    [PseudoTerminalFact]
    public void KeysTypedBeforeTheFirstScreen_AreTheKeysOfTheAccept()
    {
        using PseudoTerminal terminal = Start(string.Create(CultureInfo.InvariantCulture, $"early {ObservationBudget.UnitMs}"));
        Assert.True(terminal.WaitFor(s => s.Text().Contains("WAITING FOR KEYS", StringComparison.Ordinal)), terminal.Shown());
        terminal.Send("AB\r");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        Assert.True(terminal.Look(s => s.Text()) == "\nNAME: AB\nGOT AB IN 24x80\nPROGRAM ENDED 0", terminal.Shown());
    }

    /// <summary>Test 5: the window is resized during an ACCEPT: the screen is drawn again and the ACCEPT completes.</summary>
    [PseudoTerminalFact]
    public void AResizeDuringAnAccept_DrawsTheScreenAgain_AndTheAcceptCompletes()
    {
        using PseudoTerminal terminal = Start("accept");
        Assert.True(terminal.WaitFor(s => s.Line(2).StartsWith("NAME:", StringComparison.Ordinal)), terminal.Shown());
        terminal.Send("AB");
        Assert.True(terminal.WaitFor(s => s.Line(2) == "NAME: AB"), terminal.Shown());
        terminal.Resize(new TerminalSize(30, 100));
        terminal.Send("C");
        Assert.True(terminal.WaitFor(s => s.Line(2) == "NAME: ABC"), terminal.Shown());
        terminal.Send("\r");
        Assert.True(terminal.WaitForProgramEnd() == 0, terminal.Shown());
        // The program saw the new size, and the screen it drew again on it is the screen with its renditions.
        AssertShows(terminal, s =>
        {
            AssertRun(s, 2, 1, "NAME:", ScreenAttributes.Highlight);
            AssertRun(s, 2, 7, "ABC", ScreenAttributes.Underline);
            Assert.Equal("NAME: ABC", s.Line(2));
            Assert.Equal("GOT ABC IN 30x100", s.Line(3));
            Assert.Equal("PROGRAM ENDED 0", s.Line(4));
        });
    }

    /// <summary>Test 6: the program is interrupted during an ACCEPT, with the cursor hidden: the cursor is visible again, the
    /// rendition is the default one, and the program has ended without completing the ACCEPT.</summary>
    [PseudoTerminalFact]
    public void AnInterruptDuringAnAccept_GivesTheTerminalBack()
    {
        using PseudoTerminal terminal = Start("interrupt");
        Assert.True(terminal.WaitFor(s => s.Line(2).StartsWith("NAME:", StringComparison.Ordinal) && !s.CursorVisible), terminal.Shown());
        terminal.Interrupt();
        Assert.True(terminal.WaitForExit(), terminal.Shown());
        Assert.True(terminal.WaitFor(s => s.CursorVisible && s.RenditionIsDefault), terminal.Shown());
        Assert.DoesNotContain("GOT", terminal.Look(s => s.Text()), StringComparison.Ordinal);
    }

    /// <summary>Test 8: a signal from outside ends the program during an ACCEPT, with the cursor hidden. The terminal is given back as
    /// at an interrupt from the keyboard, with its echo and line editing, and the shell sees the end by the signal: 128 and the
    /// signal's number.</summary>
    [LinuxTerminalTheory]
    [InlineData("TERM", 143)]
    [InlineData("HUP", 129)]
    [InlineData("QUIT", 131)]
    [InlineData("INT", 130)]
    public void ASignalDuringAnAccept_GivesTheTerminalBack_AndEndsTheProgram(string signal, int exitCode)
    {
        using PseudoTerminal terminal = Start("interrupt");
        Assert.True(terminal.WaitFor(s => s.Line(2).StartsWith("NAME:", StringComparison.Ordinal) && !s.CursorVisible), terminal.Shown());
        AssertGivenBackAtSignal(terminal, signal, exitCode);
        Assert.StartsWith("NAME:", terminal.Look(s => s.Line(2)), StringComparison.Ordinal);
        Assert.DoesNotContain("GOT", terminal.Look(s => s.Text()), StringComparison.Ordinal);
    }

    /// <summary>Send the program <paramref name="signal"/>: it ends with <paramref name="exitCode"/>, and the pty has its rendition, its
    /// cursor, its echo and its line editing.</summary>
    internal static void AssertGivenBackAtSignal(PseudoTerminal terminal, string signal, int exitCode)
    {
        if (!OperatingSystem.IsLinux()) throw new PlatformNotSupportedException();
        ((PseudoTty)terminal).Signal(signal);
        Assert.True(terminal.WaitForProgramEnd() == exitCode, terminal.Shown());
        Assert.True(terminal.Look(s => s.CursorVisible && s.RenditionIsDefault), terminal.Shown());
        Assert.False(terminal.Received.Contains(PseudoTty.LeftWithoutLineMode, StringComparison.Ordinal), terminal.Shown());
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
        // A line feed is Enter, whatever key the console says it came from: the key stream reads it so (design section 5.4).
        Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), ConsoleTerminal.Translate(new ConsoleKeyInfo('\n', ConsoleKey.J, false, false, control: true)));
        Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), ConsoleTerminal.Translate(new ConsoleKeyInfo('\n', ConsoleKey.Enter, false, false, control: true)));
        Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), ConsoleTerminal.Translate(new ConsoleKeyInfo('\n', ConsoleKey.None, false, false, false)));
        Assert.Equal(new TerminalKey(TerminalKeyKind.Other), ConsoleTerminal.Translate(new ConsoleKeyInfo('\0', ConsoleKey.LeftArrow, false, false, control: true)));
    }
}
