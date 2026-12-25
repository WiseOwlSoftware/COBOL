// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The screen a run unit has (docs/rearchitecture/DESIGN-screen-facility.md section 4.1): the clearing rules of BLANK and ERASE
/// (ISO/IEC 1989:2023 §2023:13.18.7.3, §2023:13.18.21.4), the screen's default colors, and what a device needs to show it.
/// </summary>
public sealed class VirtualScreenTests
{
    private static VirtualScreen Screen(int lines = 4, int columns = 10) => new(new TerminalSize(lines, columns));

    private static void Fill(VirtualScreen screen, char character)
    {
        for (int line = 1; line <= screen.Size.Lines; line++)
            screen.Put(line, 1, new string(character, screen.Size.Columns), ScreenAttributes.None, -1, -1);
    }

    [Fact]
    public void Put_WritesOneCharacterForEachColumn_WithItsAttributesAndColors()
    {
        VirtualScreen screen = Screen();

        screen.Put(2, 3, "ABC", ScreenAttributes.Underline | ScreenAttributes.Highlight, 4, 1);

        Assert.Equal(new ScreenCell('A', ScreenAttributes.Underline | ScreenAttributes.Highlight, 4, 1), screen[2, 3]);
        Assert.Equal('C', screen[2, 5].Character);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), screen[2, 2]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), screen[2, 6]);
        Assert.Equal("\n  ABC", screen.ToText());
    }

    /// <summary>A run of characters is cut at the end of the line, and what lies outside the screen is left out: a placement
    /// stands when the terminal becomes smaller during its statement (row U10).</summary>
    [Fact]
    public void Put_KeepsToTheScreen()
    {
        VirtualScreen screen = Screen();

        screen.Put(1, 8, "ABCDEF", ScreenAttributes.None, -1, -1);
        screen.Put(2, -1, "ABCDEF", ScreenAttributes.None, -1, -1);
        screen.Put(0, 1, "X", ScreenAttributes.None, -1, -1);
        screen.Put(5, 1, "X", ScreenAttributes.None, -1, -1);
        screen.Put(3, 11, "X", ScreenAttributes.None, -1, -1);

        Assert.Equal("       ABC\nCDEF", screen.ToText());
    }

    /// <summary>§2023:13.18.7.3 GR3 and GR4: BLANK SCREEN with a color clause in the hierarchy "establishes the default
    /// background color to be used until the same combination is encountered specifying another"; GR2: "the screen is cleared and
    /// the cursor is placed at line 1, column 1" and "the background color for the entire screen is set to the value applicable at
    /// the time". An item that specifies no color is then shown in the default colors (row I5).</summary>
    [Fact]
    public void BlankScreen_WithColors_SetsTheDefaultColors_ClearsAndHomesTheCursor()
    {
        VirtualScreen screen = Screen();
        Fill(screen, 'X');
        screen.CursorLine = 3;
        screen.CursorColumn = 7;

        screen.BlankScreen(foreground: 7, background: 1);

        Assert.Equal((7, 1), (screen.DefaultForeground, screen.DefaultBackground));
        Assert.Equal((1, 1), (screen.CursorLine, screen.CursorColumn));
        Assert.Equal("", screen.ToText());
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 1), screen[1, 1]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 1), screen[4, 10]);

        screen.Put(2, 1, "A", ScreenAttributes.None, -1, -1);
        screen.Put(2, 2, "B", ScreenAttributes.None, 3, -1);

        Assert.Equal(new ScreenCell('A', ScreenAttributes.None, 7, 1), screen[2, 1]);
        Assert.Equal(new ScreenCell('B', ScreenAttributes.None, 3, 1), screen[2, 2]);
    }

    /// <summary>The default colors stay "until the same combination is encountered specifying another" (§2023:13.18.7.3 GR3): a
    /// BLANK SCREEN with no color clause, or with a value out of the range 0 to 7, clears in the colors established before, and
    /// one with another background changes the background alone.</summary>
    [Fact]
    public void BlankScreen_WithoutAColor_KeepsTheDefaultColors()
    {
        VirtualScreen screen = Screen();
        screen.BlankScreen(foreground: 7, background: 1);

        screen.BlankScreen(-1, -1);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 1), screen[3, 3]);

        screen.BlankScreen(9, 4);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 4), screen[3, 3]);
    }

    /// <summary>With no BLANK SCREEN color the default is the terminal's own (row I5): -1.</summary>
    [Fact]
    public void ANewScreen_IsSpacesInTheTerminalsOwnColors()
    {
        VirtualScreen screen = Screen();

        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), screen[1, 1]);
        Assert.Equal((1, 1, true), (screen.CursorLine, screen.CursorColumn, screen.CursorVisible));
        Assert.Equal("", screen.ToText());
    }

    /// <summary>§2023:13.18.7.3 GR1, BLANK LINE: "the entire line specified for the screen item that is the subject of the entry,
    /// columns 1 through the end of the line, is cleared"; §2023:13.18.21.4 GR1, ERASE: "The clearing begins at the line and
    /// column coordinates specified for the subject of the entry and continues" to the end of the line or of the screen.</summary>
    [Fact]
    public void Clearing_ALine_ToTheEndOfTheLine_ToTheEndOfTheScreen()
    {
        VirtualScreen screen = Screen();
        Fill(screen, 'X');

        screen.ClearToEndOfLine(1, 1);
        screen.ClearToEndOfLine(2, 4);
        Assert.Equal("\nXXX\nXXXXXXXXXX\nXXXXXXXXXX", screen.ToText());

        screen.ClearToEndOfScreen(3, 6);
        Assert.Equal("\nXXX\nXXXXX", screen.ToText());
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), screen[4, 1]);
    }

    /// <summary>A cleared position has no attribute and the screen's default colors.</summary>
    [Fact]
    public void Clearing_LeavesTheDefaultColorsAndNoAttribute()
    {
        VirtualScreen screen = Screen();
        screen.DefaultBackground = 2;
        screen.Put(1, 1, "ABCDE", ScreenAttributes.ReverseVideo, 6, 5);

        screen.ClearToEndOfLine(1, 3);

        Assert.Equal(new ScreenCell('B', ScreenAttributes.ReverseVideo, 6, 5), screen[1, 2]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, 2), screen[1, 3]);
    }

    [Fact]
    public void Scroll_MovesEveryLineUpAndClearsTheLast()
    {
        VirtualScreen screen = Screen(lines: 3);
        screen.Put(1, 1, "ONE", ScreenAttributes.None, -1, -1);
        screen.Put(2, 1, "TWO", ScreenAttributes.Blink, 2, -1);
        screen.Put(3, 1, "THREE", ScreenAttributes.None, -1, -1);
        screen.CursorLine = 3;
        screen.CursorColumn = 6;

        screen.Scroll();

        Assert.Equal("TWO\nTHREE", screen.ToText());
        Assert.Equal(new ScreenCell('T', ScreenAttributes.Blink, 2, -1), screen[1, 1]);
        Assert.Equal((3, 6), (screen.CursorLine, screen.CursorColumn));
    }

    /// <summary>The screen is redrawn clipped to the new size (row U10): what fits stays where it was, and the cursor moves
    /// into the screen.</summary>
    [Fact]
    public void Resize_KeepsWhatFits()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 1, "ABCDEFGHIJ", ScreenAttributes.None, -1, -1);
        screen.Put(4, 1, "LAST", ScreenAttributes.None, -1, -1);
        screen.CursorLine = 4;
        screen.CursorColumn = 9;

        screen.Resize(new TerminalSize(2, 6));

        Assert.Equal(new TerminalSize(2, 6), screen.Size);
        Assert.Equal("ABCDEF", screen.ToText());
        Assert.Equal((2, 6), (screen.CursorLine, screen.CursorColumn));

        screen.Resize(new TerminalSize(3, 8));

        Assert.Equal("ABCDEF", screen.ToText());
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, -1, -1), screen[3, 8]);
    }

    /// <summary>The device writes only what changed since it showed the screen: one column range for each line. A cell that is
    /// written with what it holds has not changed.</summary>
    [Fact]
    public void Changes_AreTheColumnsWrittenSinceTheScreenWasPresented()
    {
        VirtualScreen screen = Screen();

        // A new screen is all changed: no device shows it yet.
        Assert.True(screen.HasChanges);
        Assert.True(screen.TryGetChanged(4, out int first, out int last));
        Assert.Equal((1, 10), (first, last));

        screen.MarkPresented();
        Assert.False(screen.HasChanges);
        Assert.False(screen.TryGetChanged(1, out _, out _));

        screen.Put(2, 4, "AB", ScreenAttributes.None, -1, -1);
        screen.Put(2, 8, "C", ScreenAttributes.None, -1, -1);
        screen.Put(3, 1, "   ", ScreenAttributes.None, -1, -1);

        Assert.True(screen.HasChanges);
        Assert.False(screen.TryGetChanged(1, out _, out _));
        Assert.True(screen.TryGetChanged(2, out first, out last));
        Assert.Equal((4, 8), (first, last));
        Assert.False(screen.TryGetChanged(3, out _, out _));

        screen.MarkPresented();
        screen.Put(2, 4, "AB", ScreenAttributes.None, -1, -1);
        Assert.False(screen.HasChanges);

        screen.Put(2, 4, "AB", ScreenAttributes.Underline, -1, -1);
        Assert.True(screen.TryGetChanged(2, out first, out last));
        Assert.Equal((4, 5), (first, last));
    }

    /// <summary>A device DISPLAY at the last line scrolls the screen (design row I13). The screen records the scroll, so the
    /// device scrolls by a line feed and writes the new last line: a line that only moved up is not changed, a change made
    /// before the scroll moves up with its line, and the line that came in is changed in every column.</summary>
    [Fact]
    public void Scroll_IsRecorded_AndChangesOnlyTheLineThatCameIn()
    {
        VirtualScreen screen = Screen();
        screen.Put(2, 1, "KEPT", ScreenAttributes.None, -1, -1);
        screen.Put(3, 2, "ABC", ScreenAttributes.None, -1, -1);
        screen.MarkPresented();
        Assert.Equal(0, screen.ScrolledLines);

        screen.Put(3, 4, "X", ScreenAttributes.None, -1, -1);
        screen.Scroll();

        Assert.Equal("KEPT\n ABX", screen.ToText());
        Assert.Equal(1, screen.ScrolledLines);
        Assert.True(screen.HasChanges);
        Assert.False(screen.TryGetChanged(1, out _, out _));
        Assert.True(screen.TryGetChanged(2, out int first, out int last));
        Assert.Equal((4, 4), (first, last));
        Assert.False(screen.TryGetChanged(3, out _, out _));
        Assert.True(screen.TryGetChanged(4, out first, out last));
        Assert.Equal((1, 10), (first, last));

        screen.Scroll();

        Assert.Equal(2, screen.ScrolledLines);
        Assert.True(screen.TryGetChanged(1, out first, out last));
        Assert.Equal((4, 4), (first, last));
        Assert.False(screen.TryGetChanged(2, out _, out _));
        Assert.True(screen.TryGetChanged(3, out first, out last));
        Assert.Equal((1, 10), (first, last));

        screen.MarkPresented();

        Assert.Equal(0, screen.ScrolledLines);
        Assert.False(screen.HasChanges);
    }

    /// <summary>A scroll with no other change is a change the device has to show.</summary>
    [Fact]
    public void Scroll_OfAnEmptyScreen_IsAChange()
    {
        VirtualScreen screen = Screen();
        screen.MarkPresented();

        screen.Scroll();

        Assert.True(screen.HasChanges);
        Assert.Equal(1, screen.ScrolledLines);
    }

    /// <summary>After as many scrolls as the screen has lines nothing the device showed is left: the count stays at the number
    /// of lines and every cell is changed.</summary>
    [Fact]
    public void Scroll_ByMoreLinesThanTheScreenHas_ChangesEveryCell()
    {
        VirtualScreen screen = Screen(lines: 3);
        screen.MarkPresented();

        for (int i = 0; i < 5; i++) screen.Scroll();

        Assert.Equal(3, screen.ScrolledLines);
        for (int line = 1; line <= 3; line++)
        {
            Assert.True(screen.TryGetChanged(line, out int first, out int last));
            Assert.Equal((1, 10), (first, last));
        }
    }

    /// <summary>The line that comes in is in the screen's default colors (§2023:13.18.7.3 GR3), which the device has to
    /// write: a line feed gives it the terminal's own.</summary>
    [Fact]
    public void Scroll_ClearsTheLastLineInTheDefaultColors()
    {
        VirtualScreen screen = Screen(lines: 2);
        screen.BlankScreen(foreground: 7, background: 1);
        screen.Put(2, 1, "AB", ScreenAttributes.Underline, 2, 4);

        screen.Scroll();

        Assert.Equal(new ScreenCell('A', ScreenAttributes.Underline, 2, 4), screen[1, 1]);
        Assert.Equal(new ScreenCell(' ', ScreenAttributes.None, 7, 1), screen[2, 1]);
    }

    [Fact]
    public void Resize_AndInvalidate_ChangeEveryCell_AndLeaveNoScroll()
    {
        VirtualScreen screen = Screen();

        screen.MarkPresented();
        screen.Scroll();
        screen.Resize(new TerminalSize(6, 12));
        Assert.Equal(0, screen.ScrolledLines);
        Assert.True(screen.TryGetChanged(6, out int first, out int last));
        Assert.Equal((1, 12), (first, last));

        screen.MarkPresented();
        screen.Scroll();
        screen.Invalidate();
        Assert.Equal(0, screen.ScrolledLines);
        Assert.True(screen.TryGetChanged(3, out first, out last));
        Assert.Equal((1, 12), (first, last));
    }

    /// <summary>The text of the screen: its lines from line 1, without the trailing spaces of a line and without the empty
    /// lines after the last line that has a character.</summary>
    [Fact]
    public void ToText_LeavesOutTrailingSpacesAndTrailingEmptyLines()
    {
        VirtualScreen screen = Screen();
        screen.Put(2, 2, "A B ", ScreenAttributes.None, -1, -1);
        screen.Put(3, 10, "Z", ScreenAttributes.None, -1, -1);

        Assert.Equal("\n A B\n         Z", screen.ToText());
    }
}
