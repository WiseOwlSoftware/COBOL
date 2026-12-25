// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The writer of control sequences (docs/rearchitecture/DESIGN-screen-facility.md section 5.3): what it writes, read by an
/// interpreter of ECMA-48 (<see cref="Ecma48Screen"/>), is the virtual screen. The numbers of the control functions are
/// ECMA-48's (SGR 1 bold, 2 faint, 4 underlined, 5 blinking, 7 negative image, 30 to 37 and 40 to 47 the colors black, red,
/// green, yellow, blue, magenta, cyan, white); COBOL's color numbers are §2023:9.2.7's.
/// </summary>
public sealed class VtWriterTests
{
    private const string Esc = "\u001B";
    private static readonly TerminalSize Small = new(6, 20);

    private static int CellsOf(int codePoint) =>
        ScreenCellWidth.Of(codePoint);

    private sealed class Device
    {
        public readonly StringWriter Written = new();
        public readonly VtWriter Writer;
        public readonly Ecma48Screen Shows;

        public Device(TerminalSize size, bool color = true)
        {
            Writer = new VtWriter(Written, color);
            Shows = new Ecma48Screen(size, CellsOf);
        }

        /// <summary>Present the screen and let the device read what was written; answers what was written.</summary>
        public string Present(VirtualScreen screen)
        {
            Writer.Present(screen);
            return Read();
        }

        public string Read()
        {
            string written = Written.ToString();
            Written.GetStringBuilder().Clear();
            Shows.Write(written);
            return written;
        }
    }

    private static void AssertShows(VirtualScreen screen, Ecma48Screen device)
    {
        Assert.Equal(screen.Size, device.Size);
        for (int line = 1; line <= screen.Size.Lines; line++)
        {
            for (int column = 1; column <= screen.Size.Columns; column++)
            {
                ScreenCell cell = screen[line, column];
                var expected = new Ecma48Screen.Cell(cell.Character.ToString(), cell.Attributes & ~ScreenAttributes.Bell, cell.Foreground, cell.Background);
                Assert.True(expected == device[line, column], $"line {line}, column {column}: the screen has {expected}, the device shows {device[line, column]}");
            }
        }
        Assert.Equal((screen.CursorLine, screen.CursorColumn), (device.CursorLine, device.CursorColumn));
        Assert.Equal(screen.CursorVisible, device.CursorVisible);
        Assert.False(device.AskedCursorPosition);
        Assert.Empty(device.Unknown);
    }

    /// <summary>Random sequences of screens, with a fixed seed: after each one the device shows the virtual screen, cell for
    /// cell, with its cursor.</summary>
    [Theory]
    [InlineData(20261225)]
    [InlineData(1989)]
    [InlineData(2023)]
    public void AfterEveryPresent_TheDeviceShowsTheVirtualScreen(int seed)
    {
        var random = new Random(seed);
        var size = new TerminalSize(8, 30);
        var screen = new VirtualScreen(size);
        var device = new Device(size);
        device.Writer.Begin(size);
        for (int step = 0; step < 400; step++)
        {
            int changes = random.Next(1, 5);
            for (int n = 0; n < changes; n++) Change(screen, random);
            if (random.Next(40) == 0)
            {
                size = new TerminalSize(random.Next(2, 12), random.Next(5, 40));
                device.Shows.Resize(size);
                screen.Resize(size);
            }
            screen.CursorLine = random.Next(1, size.Lines + 1);
            screen.CursorColumn = random.Next(1, size.Columns + 1);
            if (random.Next(10) == 0) screen.CursorVisible = !screen.CursorVisible;
            device.Present(screen);
            AssertShows(screen, device.Shows);
        }
    }

    private static void Change(VirtualScreen screen, Random random)
    {
        int line = random.Next(1, screen.Size.Lines + 1), column = random.Next(1, screen.Size.Columns + 1);
        switch (random.Next(12))
        {
            case 0: screen.ClearToEndOfLine(line, column); break;
            case 1: screen.ClearToEndOfScreen(line, column); break;
            case 2: if (random.Next(4) == 0) screen.Clear(); break;
            case 3: screen.Scroll(); break;
            default:
                char[] text = new char[random.Next(1, 12)];
                for (int i = 0; i < text.Length; i++) text[i] = (char)random.Next(' ', '\u007F');
                screen.Put(line, column, text, (ScreenAttributes)random.Next(64), random.Next(-1, 8), random.Next(-1, 8));
                break;
        }
    }

    [Fact]
    public void AScreenThatDidNotChange_WritesOnlyTheCursorPosition()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(2, 3, "TOTAL", ScreenAttributes.Highlight, 4, -1);
        screen.CursorLine = 2;
        screen.CursorColumn = 9;
        var device = new Device(Small);
        device.Present(screen);
        Assert.Equal(Esc + "[2;9H", device.Present(screen));
    }

    [Fact]
    public void OneChangedPosition_IsPositionedAndDrawn_AndNothingElse()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(2, 3, "TOTAL", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);
        screen.Put(2, 5, "X", ScreenAttributes.None, -1, -1);
        Assert.Equal(Esc + "[2;5HX" + Esc + "[1;1H", device.Present(screen));
        Assert.Equal("  TOXAL", device.Shows.Line(2));
    }

    /// <summary>§2023:9.2.7 numbers the colors black 0, blue 1, green 2, cyan 3, red 4, magenta 5, brown or yellow 6, white 7;
    /// ECMA-48 numbers them black, red, green, yellow, blue, magenta, cyan, white from 30 (foreground) and from 40 (background).</summary>
    [Theory]
    [InlineData(0, 30)]
    [InlineData(1, 34)]
    [InlineData(2, 32)]
    [InlineData(3, 36)]
    [InlineData(4, 31)]
    [InlineData(5, 35)]
    [InlineData(6, 33)]
    [InlineData(7, 37)]
    public void ACobolColor_IsWrittenAsItsEcma48Number(int cobol, int ecma48)
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "F", ScreenAttributes.None, cobol, -1);
        screen.Put(1, 2, "B", ScreenAttributes.None, -1, cobol);
        var device = new Device(Small);
        string written = device.Present(screen);
        Assert.Contains($"{Esc}[0;{ecma48}mF{Esc}[0;{ecma48 + 10}mB", written, StringComparison.Ordinal);
        Assert.Equal(cobol, device.Shows[1, 1].Foreground);
        Assert.Equal(cobol, device.Shows[1, 2].Background);
    }

    [Theory]
    [InlineData(ScreenAttributes.Highlight, "1")]
    [InlineData(ScreenAttributes.Lowlight, "2")]
    [InlineData(ScreenAttributes.Underline, "4")]
    [InlineData(ScreenAttributes.Blink, "5")]
    [InlineData(ScreenAttributes.ReverseVideo, "7")]
    [InlineData(ScreenAttributes.Highlight | ScreenAttributes.Underline | ScreenAttributes.ReverseVideo, "1;4;7")]
    public void AnAttribute_IsWrittenAsItsGraphicRendition(ScreenAttributes attributes, string rendition)
    {
        var screen = new VirtualScreen(Small);
        screen.Put(3, 4, "A", attributes, -1, -1);
        var device = new Device(Small);
        string written = device.Present(screen);
        Assert.Contains($"{Esc}[3;4H{Esc}[0;{rendition}mA", written, StringComparison.Ordinal);
        Assert.Equal(attributes, device.Shows[3, 4].Attributes);
    }

    /// <summary>BELL is a sound of the statement, not a rendition of a cell: the writer draws the cell without it, and the bell
    /// itself is the BEL character.</summary>
    [Fact]
    public void TheBell_IsTheBelCharacter_AndNoRendition()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "A", ScreenAttributes.Bell, -1, -1);
        var device = new Device(Small);
        string written = device.Present(screen);
        Assert.DoesNotContain("\u0007", written, StringComparison.Ordinal);
        device.Writer.Bell();
        device.Read();
        Assert.Equal(1, device.Shows.Bells);
    }

    /// <summary>Row I6 of the design's section 2.14: on a monochrome terminal the colors are left out and the other attributes
    /// stay.</summary>
    [Fact]
    public void WithoutColor_TheColorsAreLeftOut_AndTheOtherAttributesStay()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "A", ScreenAttributes.Underline, 4, 1);
        var device = new Device(Small, color: false);
        string written = device.Present(screen);
        Assert.Contains($"{Esc}[0;4mA", written, StringComparison.Ordinal);
        Assert.Equal(new Ecma48Screen.Cell("A", ScreenAttributes.Underline, -1, -1), device.Shows[1, 1]);
    }

    /// <summary>Row I5: a color outside 0 to 7 is the terminal's default.</summary>
    [Fact]
    public void AColorOutsideTheEight_IsTheDefault()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "A", ScreenAttributes.None, 8, 99);
        var device = new Device(Small);
        device.Present(screen);
        Assert.Equal(new Ecma48Screen.Cell("A", ScreenAttributes.None, -1, -1), device.Shows[1, 1]);
    }

    [Fact]
    public void AControlCharacterOfTheData_IsDrawnAsASpace()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(2, 1, "KEEP", ScreenAttributes.None, -1, -1);
        screen.Put(1, 1, "A" + Esc + "[2JB\u0007\u009B", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);
        Assert.Equal("A [2JB", device.Shows.Line(1));
        Assert.Equal("KEEP", device.Shows.Line(2));
        Assert.Equal(0, device.Shows.Bells);
    }

    /// <summary>Row I11 and section 5.6: a character of East Asian width W takes two cells, the spaces of its field take up the
    /// difference, and the field after it starts at its own column.</summary>
    [Fact]
    public void AWideCharacter_TakesTwoCells_AndTheNextFieldStartsAtItsOwnColumn()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 3, "\u4E2D\u6587    ", ScreenAttributes.Underline, -1, -1);   // a field of six positions at column 3
        screen.Put(1, 10, "AGE", ScreenAttributes.None, -1, -1);
        screen.CursorLine = 1;
        screen.CursorColumn = 5;   // the position after the two characters
        var device = new Device(Small);
        device.Present(screen);

        Assert.Equal("\u4E2D", device.Shows[1, 3].Text);
        Assert.Equal("", device.Shows[1, 4].Text);
        Assert.Equal("\u6587", device.Shows[1, 5].Text);
        Assert.Equal("", device.Shows[1, 6].Text);
        for (int column = 3; column <= 8; column++) Assert.Equal(ScreenAttributes.Underline, device.Shows[1, column].Attributes);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.Underline, -1, -1), device.Shows[1, 8]);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.None, -1, -1), device.Shows[1, 9]);
        Assert.Equal("A", device.Shows[1, 10].Text);
        Assert.Equal("G", device.Shows[1, 11].Text);
        Assert.Equal((1, 7), (device.Shows.CursorLine, device.Shows.CursorColumn));   // after the two characters, on the device
    }

    [Fact]
    public void AFieldFullOfWideCharacters_IsCutAtItsColumnCount()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(2, 1, "\u4E2D\u6587\u5B57\u7B26\u4E32", ScreenAttributes.ReverseVideo, -1, -1);   // five positions
        screen.Put(2, 6, "X", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);

        Assert.Equal("\u4E2D", device.Shows[2, 1].Text);
        Assert.Equal("\u6587", device.Shows[2, 3].Text);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.ReverseVideo, -1, -1), device.Shows[2, 5]);   // half a character does not fit
        Assert.Equal(new Ecma48Screen.Cell("X", ScreenAttributes.None, -1, -1), device.Shows[2, 6]);
    }

    [Fact]
    public void ACombiningCharacter_TakesNoCell_AndTheFieldKeepsItsColumnCount()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "e\u0301ab ", ScreenAttributes.Underline, -1, -1);   // five positions
        screen.Put(1, 6, "Z", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);

        Assert.Equal("e\u0301", device.Shows[1, 1].Text);
        Assert.Equal("a", device.Shows[1, 2].Text);
        Assert.Equal("b", device.Shows[1, 3].Text);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.Underline, -1, -1), device.Shows[1, 4]);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.Underline, -1, -1), device.Shows[1, 5]);
        Assert.Equal(new Ecma48Screen.Cell("Z", ScreenAttributes.None, -1, -1), device.Shows[1, 6]);
    }

    /// <summary>A line that held a wide character is drawn whole when it changes, so no half of the character stays.</summary>
    [Fact]
    public void ReplacingAWideCharacter_LeavesNothingOfIt()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "\u4E2D\u6587  AB", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);
        screen.Put(1, 1, "xy", ScreenAttributes.None, -1, -1);
        device.Present(screen);
        Assert.Equal("xy  AB", device.Shows.Line(1));
        AssertShows(screen, device.Shows);
    }

    /// <summary>A character outside the Basic Multilingual Plane is two positions of the screen and one character of the device.</summary>
    [Fact]
    public void ASurrogatePair_IsWrittenWhole()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "\uD840\uDC00A", ScreenAttributes.None, -1, -1);   // U+20000, two cells wide
        var device = new Device(Small);
        device.Present(screen);
        Assert.Equal("\uD840\uDC00", device.Shows[1, 1].Text);
        Assert.Equal("", device.Shows[1, 2].Text);
        Assert.Equal("A", device.Shows[1, 3].Text);
    }

    /// <summary>Section 5.3: the main screen buffer is used, so what the device showed before the first screen moves up into the
    /// scrollback and the display is erased.</summary>
    [Fact]
    public void Beginning_ErasesWhatTheDeviceShowed()
    {
        var device = new Device(Small);
        device.Shows.Write("earlier output\r\nmore\r\n");
        device.Writer.Begin(Small);
        device.Read();
        Assert.Equal("", device.Shows.Text());
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "SCREEN", ScreenAttributes.None, -1, -1);
        device.Present(screen);
        AssertShows(screen, device.Shows);
    }

    /// <summary>Section 5.3: leaving resets the rendition, shows the cursor and puts it below the lowest line drawn, so what the
    /// process writes next does not cover the screen.</summary>
    [Fact]
    public void Ending_ResetsTheRendition_ShowsTheCursor_AndStandsBelowTheScreen()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "TITLE", ScreenAttributes.ReverseVideo, 7, 1);
        screen.Put(3, 2, "LAST", ScreenAttributes.Underline, -1, -1);
        screen.CursorVisible = false;
        var device = new Device(Small);
        device.Present(screen);
        Assert.False(device.Shows.CursorVisible);

        device.Writer.End();
        device.Read();
        Assert.True(device.Shows.CursorVisible);
        Assert.True(device.Shows.RenditionIsDefault);
        Assert.Equal((4, 1), (device.Shows.CursorLine, device.Shows.CursorColumn));
        device.Shows.Write("after\r\n");
        Assert.Equal("TITLE\n\n LAST\nafter", device.Shows.Text());
    }

    [Fact]
    public void Ending_WhenTheLastLineIsDrawn_ScrollsOneLine()
    {
        var screen = new VirtualScreen(new TerminalSize(3, 10));
        screen.Put(1, 1, "ONE", ScreenAttributes.None, -1, -1);
        screen.Put(3, 1, "THREE", ScreenAttributes.None, -1, -1);
        var device = new Device(screen.Size);
        device.Present(screen);
        device.Writer.End();
        device.Read();
        device.Shows.Write("after");
        Assert.Equal("\nTHREE\nafter", device.Shows.Text());
    }

    /// <summary>The stream terminal with a writer (WISEOWL_COBOL_TERMINAL=vt) shows the screen through the same writer.</summary>
    [Fact]
    public void AStreamTerminalWithAWriter_ShowsTheScreen()
    {
        var written = new StringWriter();
        var terminal = new StreamTerminal(null, written, Small);
        var shows = new Ecma48Screen(Small, CellsOf);
        var screen = new VirtualScreen(Small);
        terminal.EnterScreenMode(screen);
        screen.Put(2, 2, "NAME", ScreenAttributes.Highlight, 3, -1);
        terminal.Present(screen);
        terminal.Bell();
        shows.Write(written.ToString());
        AssertShows(screen, shows);
        Assert.Equal(1, shows.Bells);

        written.GetStringBuilder().Clear();
        terminal.LeaveScreenMode();
        terminal.LeaveScreenMode();
        shows.Write(written.ToString());
        Assert.True(shows.RenditionIsDefault);
        Assert.Equal((3, 1), (shows.CursorLine, shows.CursorColumn));
    }

    /// <summary>The reader of the pipe a stream terminal writes to has gone when the run unit ends: leaving screen mode has no
    /// device to give back, and the run unit ends as it would have.</summary>
    [Fact]
    public void LeavingScreenMode_WhenTheWriterIsClosed_IsNoFailureOfTheRunUnit()
    {
        var written = new ClosingWriter();
        var terminal = new StreamTerminal(null, written, Small);
        var screen = new VirtualScreen(Small);
        terminal.EnterScreenMode(screen);
        terminal.Present(screen);
        written.Closed = true;

        terminal.LeaveScreenMode();

        Assert.Throws<IOException>(() => terminal.Present(screen));   // a statement that draws still meets the failure
    }

    private sealed class ClosingWriter : StringWriter
    {
        public bool Closed { get; set; }

        public override void Write(char value)
        {
            if (Closed) throw new IOException("the pipe is being closed");
            base.Write(value);
        }

        public override void Write(StringBuilder? value)
        {
            if (Closed) throw new IOException("the pipe is being closed");
            base.Write(value);
        }

        public override void Flush()
        {
            if (Closed) throw new IOException("the pipe is being closed");
        }
    }
}
