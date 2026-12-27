// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The settings of the terminal layer, the stream terminal and the terminal a process entry installs
/// (docs/rearchitecture/DESIGN-screen-facility.md sections 5.2 and 5.5; row I12 of section 2.14: the number of lines and columns
/// of the terminal is 24 by 80, or the setting's, when there is no screen device).
/// </summary>
[Collection("process-globals")]   // one test replaces the process's Console.In, and restores it
public sealed class TerminalSettingsTests
{
    [Theory]
    [InlineData("", TerminalChoice.Auto)]
    [InlineData("auto", TerminalChoice.Auto)]
    [InlineData("AUTO", TerminalChoice.Auto)]
    [InlineData("vt", TerminalChoice.Vt)]
    [InlineData("Vt", TerminalChoice.Vt)]
    [InlineData("none", TerminalChoice.None)]
    internal void TheTerminalAValueNames(string value, TerminalChoice choice)
    {
        Assert.Equal(choice, TerminalSettings.ParseChoice(value));
    }

    [Fact]
    public void AnUnknownTerminal_StopsTheRun_NamingTheVariable()
    {
        var e = Assert.Throws<CobolImplementorFatalException>(() => TerminalSettings.ParseChoice("curses"));
        Assert.Contains("WISEOWL_COBOL_TERMINAL='curses'", e.Message, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData("", 24, 80)]
    [InlineData("24x80", 24, 80)]
    [InlineData("50x132", 50, 132)]
    [InlineData("1X1", 1, 1)]
    [InlineData("999x999", 999, 999)]
    public void TheSizeAValueGives(string value, int lines, int columns)
    {
        Assert.Equal(new TerminalSize(lines, columns), TerminalSettings.ParseSize(value));
    }

    [Theory]
    [InlineData("80")]
    [InlineData("x80")]
    [InlineData("24x")]
    [InlineData("0x80")]
    [InlineData("24x0")]
    [InlineData("1000x80")]
    [InlineData("24x80x2")]
    [InlineData("24 x 80")]
    [InlineData("-4x80")]
    [InlineData("24,80")]
    public void ASizeTheRuntimeCannotRead_StopsTheRun_NamingTheVariable(string value)
    {
        var e = Assert.Throws<CobolImplementorFatalException>(() => TerminalSettings.ParseSize(value));
        Assert.Contains("WISEOWL_COBOL_TERMINAL_SIZE='" + value + "'", e.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void AStreamTerminal_HasTheSizeItIsGiven_AndTheKeysOfItsReader()
    {
        var terminal = new StreamTerminal(new StringReader("AB\n"), null, new TerminalSize(30, 100));
        Assert.Equal(new TerminalSize(30, 100), terminal.Size);
        Assert.True(terminal.HasKeyboard);
        Assert.Equal(TerminalKey.Of('A'), terminal.ReadKey());
        Assert.Equal(TerminalKey.Of('B'), terminal.ReadKey());
        Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), terminal.ReadKey());
        Assert.Null(terminal.ReadKey());
    }

    [Fact]
    public void AStreamTerminalWithoutAReader_HasNoKeyboard()
    {
        var terminal = new StreamTerminal(null, null, new TerminalSize(24, 80));
        Assert.False(terminal.HasKeyboard);
        Assert.Null(terminal.ReadKey());
    }

    [Fact]
    public void AStreamTerminalWithoutAWriter_WritesNothing_ForAnyMember()
    {
        var screen = new VirtualScreen(new TerminalSize(24, 80));
        screen.Put(3, 5, "TEXT", ScreenAttributes.Highlight, 4, 1);
        var terminal = new StreamTerminal(null, null, screen.Size);
        terminal.EnterScreenMode(screen);
        terminal.Present(screen);
        terminal.Bell();
        terminal.LeaveScreenMode();
        terminal.LeaveScreenMode();   // idempotent
        Assert.Equal('T', screen[3, 5].Character);   // presenting leaves the screen as it is
    }

    [Theory]
    [InlineData(0, 80)]
    [InlineData(24, 0)]
    public void AStreamTerminal_RefusesASizeWithoutALineOrAColumn(int lines, int columns)
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new StreamTerminal(null, null, new TerminalSize(lines, columns)));
    }

    /// <summary>A process entry gives its run unit the process's terminal, and the terminal reads the process's standard input when
    /// a screen statement first asks: the test's reader stands for a redirected standard input.</summary>
    [Fact]
    public void TheTerminalAProcessEntryInstalls_ReadsItsKeysFromStandardInput()
    {
        TextReader was = Console.In;
        try
        {
            var runUnit = new RunUnit();
            Assert.IsType<NoTerminal>(runUnit.Terminal);
            ProcessTerminal.Install(runUnit);
            Assert.IsType<ProcessTerminal>(runUnit.Terminal);
            Console.SetIn(new StringReader("Q\nline for a device ACCEPT\n"));
            Assert.Equal(TerminalKey.Of('Q'), runUnit.Terminal.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), runUnit.Terminal.ReadKey());
            Assert.Equal("line for a device ACCEPT", Console.In.ReadLine());
        }
        finally { Console.SetIn(was); }
    }

    /// <summary>A standard input with the line ends of a Windows text file: the Enter of the screen ACCEPT is its carriage
    /// return, and the device ACCEPT that reads the process's standard input next gets the next line, not the empty rest of the
    /// first one.</summary>
    [Fact]
    public void AfterTheKeysOfAScreenAccept_ADeviceAcceptReadsTheNextLineOfStandardInput()
    {
        TextReader was = Console.In;
        try
        {
            Console.SetIn(new StringReader("Q\r\nline for a device ACCEPT\r\nQ2\r\n"));
            ITerminal terminal = new ProcessTerminal();
            Assert.Equal(TerminalKey.Of('Q'), terminal.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), terminal.ReadKey());
            Assert.Equal("line for a device ACCEPT", Console.In.ReadLine());
            Assert.Equal(TerminalKey.Of('Q'), terminal.ReadKey());
            Assert.Equal(TerminalKey.Of('2'), terminal.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), terminal.ReadKey());
            Assert.Null(terminal.ReadKey());
            Assert.Null(Console.In.ReadLine());
        }
        finally { Console.SetIn(was); }
    }

    /// <summary>The process's standard input has one position, whoever reads it: the terminals of two run units that take turns, a
    /// terminal a host gives <see cref="Console.In"/>, and a device ACCEPT. A character one terminal read past the Escape key and the
    /// line feed of a carriage return it gave as Enter are the next reader's.</summary>
    [Fact]
    public void EveryReaderOfStandardInput_ContinuesWhereTheOneBeforeStopped()
    {
        TextReader was = Console.In;
        try
        {
            Console.SetIn(new StringReader("A\u001Bfirst line\r\nB\rsecond line\nC\u001BD\r\nthird line\r\n"));
            ITerminal one = new ProcessTerminal();
            Assert.Equal(TerminalKey.Of('A'), one.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Escape), one.ReadKey());
            Assert.Equal("first line", Console.In.ReadLine());
            one.LeaveScreenMode();

            ITerminal two = new ProcessTerminal();
            Assert.Equal(TerminalKey.Of('B'), two.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), two.ReadKey());
            Assert.Equal("second line", Console.In.ReadLine());
            Assert.Equal(TerminalKey.Of('C'), one.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Escape), one.ReadKey());

            ITerminal host = new StreamTerminal(Console.In, null, new TerminalSize(4, 20));
            Assert.Equal(TerminalKey.Of('D'), host.ReadKey());
            Assert.Equal(new TerminalKey(TerminalKeyKind.Enter), two.ReadKey());
            Assert.Equal("third line", Console.In.ReadLine());
            Assert.Null(host.ReadKey());
            Assert.Null(Console.In.ReadLine());
        }
        finally { Console.SetIn(was); }
    }

    [Fact]
    public void AProcessEntry_KeepsTheTerminalAHostAssigned()
    {
        var host = new StreamTerminal(null, null, new TerminalSize(10, 40));
        var runUnit = new RunUnit { Terminal = host };
        ProcessTerminal.Install(runUnit);
        Assert.Same(host, runUnit.Terminal);
    }

    [Fact]
    public void LeavingScreenMode_BeforeAnyScreenStatement_ConstructsNoDevice()
    {
        var terminal = new ProcessTerminal();
        terminal.LeaveScreenMode();
        Assert.False(terminal.HasDevice);
    }
}
