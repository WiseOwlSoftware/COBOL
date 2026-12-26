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
    // DECTCEM: the cursor is hidden while the writer draws (design row U4).
    private const string Hide = Esc + "[?25l", Show = Esc + "[?25h";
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

    /// <summary>A screen that scrolled (a device DISPLAY in the last line, design row I13) is scrolled on the device: one line
    /// feed with the cursor in the last line, then the line that came in, and the cursor. Nothing is erased and no other line
    /// is drawn, however many lines scroll. The first scroll also selects the plain rendition, so the line that comes in is
    /// empty in the device's own colors.</summary>
    [Fact]
    public void AScreenThatScrolled_IsScrolledOnTheDevice_AndOnlyTheLineThatCameInIsDrawn()
    {
        var size = new TerminalSize(24, 80);
        var screen = new VirtualScreen(size);
        var device = new Device(size);
        device.Writer.Begin(size);
        device.Read();
        for (int line = 1; line <= size.Lines; line++)
            screen.Put(line, 1, $"SCREEN LINE {line} ".PadRight(size.Columns, '*'), ScreenAttributes.Highlight, 4, 1);
        screen.CursorLine = size.Lines;
        screen.CursorColumn = 1;
        device.Present(screen);
        AssertShows(screen, device.Shows);
        for (int n = 1; n <= 2000; n++)
        {
            screen.Scroll();
            screen.Put(size.Lines, 1, $"line {n}", ScreenAttributes.None, -1, -1);
            string written = device.Present(screen);
            string plain = n == 1 ? Esc + "[0m" : "";
            Assert.Equal($"{Hide}{plain}{Esc}[24;1H\n{Esc}[24;1Hline {n}{Esc}[24;1H{Show}", written);
            if (n <= size.Lines + 1 || n % 97 == 0) AssertShows(screen, device.Shows);
        }
        AssertShows(screen, device.Shows);
    }

    /// <summary>A screen with default colors of its own (BLANK SCREEN with a color clause) that scrolled: the line that came in
    /// is empty in the device's colors after the line feed, so the writer draws it in the screen's.</summary>
    [Fact]
    public void ALineThatCameIn_IsDrawnInTheDefaultColorsOfTheScreen()
    {
        var screen = new VirtualScreen(Small);
        screen.BlankScreen(7, 1);
        var device = new Device(Small);
        device.Writer.Begin(Small);
        screen.Put(Small.Lines, 1, "LAST", ScreenAttributes.None, -1, -1);
        device.Present(screen);
        screen.Scroll();
        screen.Put(Small.Lines, 3, "NEW", ScreenAttributes.Underline, -1, -1);
        string written = device.Present(screen);
        Assert.DoesNotContain(Esc + "[2J", written, StringComparison.Ordinal);
        AssertShows(screen, device.Shows);
        Assert.Equal(new Ecma48Screen.Cell(" ", ScreenAttributes.None, 7, 1), device.Shows[Small.Lines, Small.Columns]);
        Assert.Equal("LAST", device.Shows.Line(Small.Lines - 1));
    }

    /// <summary>Several scrolls between two presentations, with lines changed before, between and after them: the device shows
    /// the screen, and the display is not erased while a line the device shows is still on the screen.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(3)]
    [InlineData(5)]
    [InlineData(6)]
    [InlineData(9)]
    public void SeveralScrollsBetweenTwoPresentations_AreOneScrollOfTheDevice(int scrolls)
    {
        var screen = new VirtualScreen(Small);
        var device = new Device(Small);
        device.Writer.Begin(Small);
        for (int line = 1; line <= Small.Lines; line++) screen.Put(line, line, $"L{line}", ScreenAttributes.None, -1, -1);
        device.Present(screen);
        screen.Put(Small.Lines, 10, "BEFORE", ScreenAttributes.ReverseVideo, -1, -1);
        for (int n = 1; n <= scrolls; n++)
        {
            screen.Scroll();
            screen.Put(Small.Lines, 1, $"IN{n}", ScreenAttributes.None, -1, -1);
        }
        screen.Put(1, 15, "AFTER", ScreenAttributes.None, -1, -1);
        string written = device.Present(screen);
        AssertShows(screen, device.Shows);
        // Six lines: after six scrolls nothing the device showed is left, and the display is drawn whole.
        Assert.Equal(scrolls >= Small.Lines, written.Contains(Esc + "[2J", StringComparison.Ordinal));
        if (scrolls < Small.Lines) Assert.Equal(scrolls, written.Count(c => c == '\n'));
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
        Assert.Equal($"{Hide}{Esc}[2;5HX{Esc}[1;1H{Show}", device.Present(screen));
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

    /// <summary>Section 5.6: a field is laid out in the cells of its own columns, so the field after one whose wide characters
    /// do not fit starts at its column although both fields have one rendition; and the cursor of that field is at its column.</summary>
    [Fact]
    public void AFieldAfterWideCharacters_StartsAtItsOwnColumn_AlthoughBothFieldsHaveOneRendition()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "\u4E2D\u6587\u5B57", ScreenAttributes.None, -1, -1);   // three positions; the characters want six cells
        screen.Put(1, 4, "NEXT", ScreenAttributes.None, -1, -1);
        screen.CursorLine = 1;
        screen.CursorColumn = 4;
        var device = new Device(Small);
        device.Present(screen);

        Assert.Equal("\u4E2D", device.Shows[1, 1].Text);
        Assert.Equal(" ", device.Shows[1, 3].Text);   // half of the second character does not fit in the field
        Assert.Equal("N", device.Shows[1, 4].Text);
        Assert.Equal("E", device.Shows[1, 5].Text);
        Assert.Equal("X", device.Shows[1, 6].Text);
        Assert.Equal("T", device.Shows[1, 7].Text);
        Assert.Equal((1, 4), (device.Shows.CursorLine, device.Shows.CursorColumn));
    }

    /// <summary>A put of the characters a line already holds changes no cell of the screen and still divides the run it lands
    /// in: the second character of the first field no longer has the cells of the spaces after it.</summary>
    [Fact]
    public void ARunThatIsDivided_IsLaidOutAgain_AlthoughNoCellChanged()
    {
        var screen = new VirtualScreen(Small);
        screen.Put(1, 1, "\u4E2D\u6587  ", ScreenAttributes.None, -1, -1);
        var device = new Device(Small);
        device.Present(screen);
        Assert.Equal("\u6587", device.Shows[1, 3].Text);

        screen.Put(1, 3, "  ", ScreenAttributes.None, -1, -1);
        Assert.False(screen.HasChanges);
        device.Present(screen);
        Assert.Equal("\u4E2D", device.Shows[1, 1].Text);
        Assert.Equal(" ", device.Shows[1, 3].Text);
        Assert.Equal(" ", device.Shows[1, 4].Text);

        Assert.Equal("", device.Present(screen).Replace(Esc + "[1;1H", "", StringComparison.Ordinal));   // nothing more to draw
    }

    /// <summary>Random screens of runs that hold wide and combining characters, with a fixed seed. After each one, every run
    /// of the screen stands in the cells of its own columns: a run of one-cell characters is shown cell for cell whatever its
    /// neighbors hold, and the cells of any other run show characters of that run only, in their order, in its rendition.</summary>
    [Theory]
    [InlineData(4711)]
    [InlineData(2014)]
    public void EveryRun_IsShownInTheCellsOfItsOwnColumns(int seed)
    {
        var random = new Random(seed);
        var size = new TerminalSize(6, 24);
        var screen = new VirtualScreen(size);
        var device = new Device(size);
        device.Writer.Begin(size);
        const string Characters = "AB c\u4E2D\u6587\u0301\uFF21 ";
        for (int step = 0; step < 300; step++)
        {
            for (int n = random.Next(1, 4); n > 0; n--)
            {
                int line = random.Next(1, size.Lines + 1), column = random.Next(1, size.Columns + 1);
                if (random.Next(10) == 0) { screen.ClearToEndOfLine(line, column); continue; }
                if (random.Next(12) == 0) { screen.Scroll(); continue; }   // the runs and their layout move up with their lines
                char[] text = new char[random.Next(1, 9)];
                for (int i = 0; i < text.Length; i++) text[i] = Characters[random.Next(Characters.Length)];
                screen.Put(line, column, text, random.Next(3) == 0 ? ScreenAttributes.Underline : ScreenAttributes.None, -1, -1);
            }
            device.Present(screen);
            AssertRunsShown(screen, device.Shows, step);
        }
    }

    private static void AssertRunsShown(VirtualScreen screen, Ecma48Screen device, int step)
    {
        for (int line = 1; line <= screen.Size.Lines; line++)
        {
            int first = 1;
            while (first <= screen.Size.Columns)
            {
                ScreenCell head = screen[line, first];
                int end = first + 1;
                while (end <= screen.Size.Columns && !screen.BeginsRun(line, end) && screen[line, end].Attributes == head.Attributes) end++;
                string run = "", shown = "";
                bool even = true;
                for (int column = first; column < end; column++)
                {
                    char c = screen[line, column].Character;
                    even &= CellsOf(c) == 1;
                    run += c;
                    Ecma48Screen.Cell cell = device[line, column];
                    Assert.True(cell.Attributes == head.Attributes, $"step {step}, line {line}, column {column}: the run from {first} is {head.Attributes}, the device shows {cell}");
                    shown += cell.Text;
                }
                string where = $"step {step}, line {line}, columns {first} to {end - 1}: the run is '{run}', the device shows '{shown}'";
                if (even) Assert.True(run == shown, where);
                else Assert.True(Visible(run.TrimStart('\u0301')).StartsWith(Visible(shown), StringComparison.Ordinal), where);
                first = end;
            }
        }
    }

    /// <summary>The characters of a text without the spaces a layout may leave out or add. The device shows a run's characters
    /// from its first, in order: a combining character at the start of a run is not drawn, and what does not fit is cut.</summary>
    private static string Visible(string text) => text.Replace(" ", "", StringComparison.Ordinal);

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

    /// <summary>A terminal that left screen mode and enters it again shows the screen it is given then: the screens of two run
    /// units that used one terminal one after the other.</summary>
    [Fact]
    public void AStreamTerminalThatEntersScreenModeAgain_ShowsTheNewScreen()
    {
        var written = new StringWriter();
        var terminal = new StreamTerminal(null, written, Small);
        var shows = new Ecma48Screen(Small, CellsOf);
        var first = new VirtualScreen(Small);
        terminal.EnterScreenMode(first);
        first.Put(1, 1, "FIRST RUN UNIT", ScreenAttributes.ReverseVideo, -1, -1);
        first.Put(4, 3, "ITS LAST LINE", ScreenAttributes.None, -1, -1);
        terminal.Present(first);
        terminal.LeaveScreenMode();

        var second = new VirtualScreen(Small);
        terminal.EnterScreenMode(second);
        second.Put(2, 2, "SECOND", ScreenAttributes.None, -1, -1);
        second.MarkPresented();   // the second screen's record of changes says nothing of what this device shows
        terminal.Present(second);
        shows.Write(written.ToString());
        AssertShows(second, shows);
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

        Assert.Throws<IOException>(() => terminal.EnterScreenMode(screen));   // the next screen statement still meets the failure
    }

    /// <summary>Row I7: a device that fails is an <see cref="IOException"/> to the statement that shows on it (CRT status 9002),
    /// also when the failure is a writer its owner closed; and a reader its owner closed is the end of the input.</summary>
    [Fact]
    public void AClosedWriter_IsADeviceThatFailed_AndAClosedReader_IsTheEndOfTheInput()
    {
        var written = new StreamWriter(new MemoryStream());
        var keys = new StreamReader(new MemoryStream("AB"u8.ToArray()));
        var terminal = new StreamTerminal(keys, written, Small);
        var screen = new VirtualScreen(Small);
        terminal.EnterScreenMode(screen);
        Assert.Equal(TerminalKey.Of('A'), terminal.ReadKey());
        written.Dispose();
        keys.Dispose();

        screen.Put(1, 1, "X", ScreenAttributes.None, -1, -1);
        Assert.Throws<IOException>(() => terminal.Present(screen));
        Assert.Throws<IOException>(() => terminal.Bell());
        Assert.Null(terminal.ReadKey());
        terminal.LeaveScreenMode();

        var closed = new StreamTerminal(null, written, Small);
        Assert.Throws<IOException>(() => closed.EnterScreenMode(screen));
    }

    /// <summary>Row I13: the text of a device DISPLAY reaches the screen by the terminal's writer being standard output, whatever the
    /// terminal. A terminal over another writer is a device of its own, and standard output is left as it is. Leaving gives standard
    /// output back.</summary>
    [Fact]
    public void WhatAProgramDisplays_IsDrawnOnTheScreen_WhenTheTerminalsWriterIsStandardOutput()
    {
        TextWriter was = Console.Out;
        try
        {
            var written = new StringWriter();
            Console.SetOut(written);
            TextWriter standardOutput = Console.Out;
            var screen = new VirtualScreen(Small);
            var terminal = new StreamTerminal(null, standardOutput, Small);
            terminal.EnterScreenMode(screen);
            screen.CursorLine = 2;
            screen.CursorColumn = 3;
            Console.Out.Write("TEXT");
            Assert.Equal("\n  TEXT", screen.ToText());
            var shows = new Ecma48Screen(Small, CellsOf);
            shows.Write(written.ToString());
            AssertShows(screen, shows);
            terminal.LeaveScreenMode();
            Assert.Same(standardOutput, Console.Out);

            var otherScreen = new VirtualScreen(Small);
            var other = new StreamTerminal(null, new StringWriter(), Small);
            other.EnterScreenMode(otherScreen);
            Assert.Same(standardOutput, Console.Out);
            Console.Out.Write("LINE");
            Assert.EndsWith("LINE", written.ToString(), StringComparison.Ordinal);
            Assert.Equal("", otherScreen.ToText());
            other.LeaveScreenMode();
        }
        finally
        {
            Console.SetOut(was);
        }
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
