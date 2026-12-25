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
