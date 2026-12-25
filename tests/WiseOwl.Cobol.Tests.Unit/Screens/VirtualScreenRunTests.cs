// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// Where the runs of the virtual screen begin (docs/rearchitecture/DESIGN-screen-facility.md sections 4.1 and 5.6): what one
/// put or one clearing wrote is a run, which a device that shows a character in two cells or in none lays out in the cells of
/// its own columns (row I11 of the design's section 2.14).
/// </summary>
public sealed class VirtualScreenRunTests
{
    private static VirtualScreen Screen() => new(new TerminalSize(4, 10));

    private static string Runs(VirtualScreen screen, int line)
    {
        char[] marks = new char[screen.Size.Columns];
        for (int column = 1; column <= marks.Length; column++) marks[column - 1] = screen.BeginsRun(line, column) ? '^' : '.';
        return new string(marks);
    }

    [Fact]
    public void OnANewScreen_ALineIsOneRun()
    {
        VirtualScreen screen = Screen();
        Assert.Equal("^.........", Runs(screen, 1));
        Assert.Equal("^.........", Runs(screen, 4));
    }

    [Fact]
    public void APut_IsARun_AndWhatFollowsItIsAnother()
    {
        VirtualScreen screen = Screen();
        screen.Put(2, 4, "AB", ScreenAttributes.None, -1, -1);
        Assert.Equal("^..^.^....", Runs(screen, 2));
        Assert.Equal("^.........", Runs(screen, 1));
    }

    [Fact]
    public void APutOverPartOfARun_DividesIt()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 1, "ABCDEF", ScreenAttributes.None, -1, -1);
        Assert.Equal("^.....^...", Runs(screen, 1));
        screen.Put(1, 3, "xy", ScreenAttributes.None, -1, -1);
        Assert.Equal("^.^.^.^...", Runs(screen, 1));
    }

    [Fact]
    public void APutOverSeveralRuns_IsOneRun()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 2, "AB", ScreenAttributes.None, -1, -1);
        screen.Put(1, 5, "CD", ScreenAttributes.None, -1, -1);
        Assert.Equal("^^.^^.^...", Runs(screen, 1));
        screen.Put(1, 1, "12345678", ScreenAttributes.None, -1, -1);
        Assert.Equal("^.......^.", Runs(screen, 1));
    }

    [Fact]
    public void APutCutAtAnEdgeOfTheLine_IsTheRunOfWhatWasWritten()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 9, "ABCD", ScreenAttributes.None, -1, -1);
        Assert.Equal("^.......^.", Runs(screen, 1));
        screen.Put(2, -1, "ABCD", ScreenAttributes.None, -1, -1);   // C and D land in columns 1 and 2
        Assert.Equal("^.^.......", Runs(screen, 2));
        screen.Put(3, -5, "AB", ScreenAttributes.None, -1, -1);     // nothing lands on the line
        Assert.Equal("^.........", Runs(screen, 3));
        screen.Put(4, 4, "", ScreenAttributes.None, -1, -1);
        Assert.Equal("^.........", Runs(screen, 4));
    }

    [Fact]
    public void AClearing_IsOneRunToTheEndOfTheLine()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 2, "AB", ScreenAttributes.None, -1, -1);
        screen.Put(1, 6, "CD", ScreenAttributes.None, -1, -1);
        screen.Put(2, 3, "EF", ScreenAttributes.None, -1, -1);
        screen.ClearToEndOfScreen(1, 5);
        Assert.Equal("^^.^^.....", Runs(screen, 1));
        Assert.Equal("^.........", Runs(screen, 2));

        screen.Clear();
        Assert.Equal("^.........", Runs(screen, 1));
    }

    [Fact]
    public void AScroll_MovesTheRunsUpWithTheirCharacters()
    {
        VirtualScreen screen = Screen();
        screen.Put(2, 4, "AB", ScreenAttributes.None, -1, -1);
        screen.Put(4, 7, "Z", ScreenAttributes.None, -1, -1);
        screen.Scroll();
        Assert.Equal("^..^.^....", Runs(screen, 1));
        Assert.Equal("^.........", Runs(screen, 2));
        Assert.Equal("^.....^^..", Runs(screen, 3));
        Assert.Equal("^.........", Runs(screen, 4));
    }

    [Fact]
    public void AResize_KeepsTheRunsThatFit_AndTheNewColumnsAreARun()
    {
        VirtualScreen screen = Screen();
        screen.Put(2, 4, "AB", ScreenAttributes.None, -1, -1);
        screen.Put(3, 9, "YZ", ScreenAttributes.None, -1, -1);
        screen.Resize(new TerminalSize(5, 12));
        Assert.Equal("^..^.^....^.", Runs(screen, 2));
        Assert.Equal("^.......^.^.", Runs(screen, 3));
        Assert.Equal("^...........", Runs(screen, 5));

        screen.Resize(new TerminalSize(3, 5));
        Assert.Equal("^..^.", Runs(screen, 2));
        Assert.Equal("^....", Runs(screen, 3));
    }

    /// <summary>Where the runs begin is no part of the record of changes: a put of the characters a line already holds changes
    /// no cell, and still begins its run.</summary>
    [Fact]
    public void APutOfWhatTheLineHolds_ChangesNoCell_AndBeginsItsRun()
    {
        VirtualScreen screen = Screen();
        screen.Put(1, 1, "ABCDEF", ScreenAttributes.None, -1, -1);
        screen.MarkPresented();
        screen.Put(1, 3, "CD", ScreenAttributes.None, -1, -1);
        Assert.False(screen.HasChanges);
        Assert.Equal("^.^.^.^...", Runs(screen, 1));
    }

    [Theory]
    [InlineData(0, 1)]
    [InlineData(5, 1)]
    [InlineData(1, 0)]
    [InlineData(1, 11)]
    public void APositionOutsideTheScreen_IsRefused(int line, int column)
    {
        VirtualScreen screen = Screen();
        Assert.Throws<ArgumentOutOfRangeException>(() => screen.BeginsRun(line, column));
    }
}
