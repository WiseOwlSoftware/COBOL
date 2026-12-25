// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>The text of a screen dump (docs/rearchitecture/DESIGN-screen-facility.md sections 5.2 and 6.2): the format
/// <see cref="ScreenDump"/> documents, which a test of what a screen statement draws reads.</summary>
public sealed class ScreenDumpTests
{
    [Fact]
    public void ADump_IsAHeading_TheLines_AndTheRunsOfAttributesAndColors()
    {
        var screen = new VirtualScreen(new TerminalSize(4, 12));
        screen.Put(1, 1, "NAME:", ScreenAttributes.None, -1, -1);
        screen.Put(1, 7, "ADA", ScreenAttributes.Highlight | ScreenAttributes.Underline, -1, -1);
        screen.Put(3, 2, "RED", ScreenAttributes.None, 4, -1);
        screen.Put(3, 5, "ON", ScreenAttributes.ReverseVideo | ScreenAttributes.Blink | ScreenAttributes.Lowlight, 7, 1);
        screen.CursorLine = 1;
        screen.CursorColumn = 10;

        Assert.Equal(
            "=== screen 7: 4 lines, 12 columns, cursor 1,10 shown ===\n"
            + "NAME: ADA\n"
            + "\n"
            + " REDON\n"
            + "\n"
            + "1,7-9: HIGHLIGHT UNDERLINE\n"
            + "3,2-4: foreground 4\n"
            + "3,5-6: BLINK LOWLIGHT REVERSE-VIDEO foreground 7 background 1\n",
            ScreenDump.Render(screen, 7));
    }

    /// <summary>The heading says the audio tones since the dump before (the BELL clause "sounds once" however many entries
    /// write it, §2023:13.18.6.3 GR1, and each key the editor refuses sounds one) and the default colors BLANK SCREEN gave the
    /// screen (§2023:13.18.7.3 GR3 and GR4), each only when set.</summary>
    [Fact]
    public void TheHeading_SaysTheBellsAndTheDefaultColors_WhenThereAreAny()
    {
        var screen = new VirtualScreen(new TerminalSize(1, 3));
        Assert.Equal("=== screen 2: 1 lines, 3 columns, cursor 1,1 shown, bell 3 ===\n\n", ScreenDump.Render(screen, 2, bells: 3));

        screen.BlankScreen(foreground: 6, background: -1);
        Assert.Equal(
            "=== screen 3: 1 lines, 3 columns, cursor 1,1 shown, default foreground 6 ===\n\n1,1-3: foreground 6\n",
            ScreenDump.Render(screen, 3));

        screen.BlankScreen(foreground: -1, background: 1);
        Assert.Equal(
            "=== screen 4: 1 lines, 3 columns, cursor 1,1 shown, bell 1, default foreground 6 background 1 ===\n\n"
            + "1,1-3: foreground 6 background 1\n",
            ScreenDump.Render(screen, 4, bells: 1));

        var background = new VirtualScreen(new TerminalSize(1, 3));
        background.BlankScreen(foreground: -1, background: 0);
        Assert.Equal(
            "=== screen 1: 1 lines, 3 columns, cursor 1,1 shown, default background 0 ===\n\n1,1-3: background 0\n",
            ScreenDump.Render(background, 1));
    }

    [Fact]
    public void ARunEndsAtTheEndOfItsLine_AndAHiddenCursorIsSaid()
    {
        var screen = new VirtualScreen(new TerminalSize(2, 4));
        screen.Put(1, 3, "AB", ScreenAttributes.Underline, -1, -1);
        screen.Put(2, 1, "CD", ScreenAttributes.Underline, -1, -1);
        screen.CursorVisible = false;

        Assert.Equal(
            "=== screen 1: 2 lines, 4 columns, cursor 1,1 hidden ===\n"
            + "  AB\n"
            + "CD\n"
            + "1,3-4: UNDERLINE\n"
            + "2,1-2: UNDERLINE\n",
            ScreenDump.Render(screen, 1));
    }
}
