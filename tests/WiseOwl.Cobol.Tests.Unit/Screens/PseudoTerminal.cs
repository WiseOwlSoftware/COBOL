// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// A program in a pseudo-terminal: the harness of the real-terminal tests (docs/rearchitecture/DESIGN-screen-facility.md
/// section 6.4). The program has a terminal of the size given; what the test sends is its keyboard; what the terminal is asked
/// to show is read by an <see cref="Ecma48Screen"/>, and a test compares that interpreted screen. On Windows the terminal is a
/// pseudoconsole (<see cref="PseudoConsole"/>), on Linux a pty (<see cref="PseudoTty"/>). Every wait has a limit, the harness
/// unit (<see cref="ObservationBudget.UnitMs"/>), and disposing ends the program.
/// </summary>
/// <remarks>
/// The program is <c>dotnet</c> with an assembly. It runs with color whatever the test's own environment says
/// (<c>NO_COLOR</c> is taken away), and the shell that starts it writes <c>PROGRAM ENDED</c> and the program's exit code when it
/// has ended, at the terminal's cursor: that line shows where a terminal that left screen mode stands.
/// </remarks>
internal abstract partial class PseudoTerminal : IDisposable
{
    private readonly Lock _gate = new();
    private readonly Ecma48Screen _screen;
    private readonly StringBuilder _received = new();
    private readonly Decoder _decoder = Encoding.UTF8.GetDecoder();

    protected PseudoTerminal(TerminalSize size)
    {
        _screen = new Ecma48Screen(size, ScreenCellWidth.Of);
    }

    /// <summary>Whether this platform has a pseudo-terminal the harness can make.</summary>
    public static bool Exists => OperatingSystem.IsWindows() || OperatingSystem.IsLinux();

    /// <summary>Start <c>dotnet</c> with <paramref name="assembly"/> and <paramref name="arguments"/> in a pseudo-terminal of
    /// <paramref name="size"/>. <paramref name="standardInput"/> names a file the program's standard input is redirected
    /// from; without it the program's keyboard is the terminal.</summary>
    public static PseudoTerminal Start(string assembly, string arguments, TerminalSize size, string? standardInput = null)
    {
        if (OperatingSystem.IsWindows()) return new PseudoConsole(assembly, arguments, size, standardInput);
        if (OperatingSystem.IsLinux()) return new PseudoTty(assembly, arguments, size, standardInput);
        throw new PlatformNotSupportedException("the harness has a pseudo-terminal on Windows and on Linux");
    }

    /// <summary>Everything the terminal was sent.</summary>
    public string Received
    {
        get { lock (_gate) return _received.ToString(); }
    }

    /// <summary>Look at the interpreted screen.</summary>
    public T Look<T>(Func<Ecma48Screen, T> read)
    {
        lock (_gate) return read(_screen);
    }

    /// <summary>The interpreted screen and what the terminal was sent, for a failure's message.</summary>
    public string Shown() =>
        "the terminal shows:\n" + Look(s => s.Text()) + "\nit was sent:\n" + Received.Replace("\u001B", "<ESC>", StringComparison.Ordinal);

    /// <summary>Type on the terminal's keyboard: text, and the control sequences of keys.</summary>
    public abstract void Send(string keys);

    /// <summary>Press the key that interrupts the program in the terminal's foreground: Control and C.</summary>
    public abstract void Interrupt();

    /// <summary>Resize the terminal's window.</summary>
    public void Resize(TerminalSize size)
    {
        lock (_gate) _screen.Resize(size);
        ResizeDevice(size);
    }

    /// <summary>Wait until the interpreted screen satisfies <paramref name="condition"/>; false when the harness unit passes
    /// first.</summary>
    public bool WaitFor(Func<Ecma48Screen, bool> condition) => WaitUntil(() => Look(condition));

    /// <summary>Wait until <paramref name="condition"/> holds; false when the harness unit passes first.</summary>
    protected static bool WaitUntil(Func<bool> condition)
    {
        var watch = Stopwatch.StartNew();
        while (true)
        {
            if (condition()) return true;
            if (watch.ElapsedMilliseconds > ObservationBudget.UnitMs) return false;
            Thread.Sleep(20);
        }
    }

    /// <summary>Wait for the program's end: the exit code its shell wrote on the terminal after it, which is the last thing the
    /// terminal is sent, so the screen is complete when it shows. A console host renders after the shell has ended, so the end
    /// of the shell's process is no sign of it. Null when the harness unit passes first: a shell that was interrupted with its
    /// program writes no such line, and a test of that waits for the shell's end (<see cref="WaitForExit"/>).</summary>
    public int? WaitForProgramEnd()
    {
        int? code = null;
        WaitUntil(() => (code = ExitCodeShown()) is not null);
        return code;
    }

    // The line is complete when the cursor stands at the start of the line below it: the shell ends its line with a line
    // break, which scrolls a full screen once more, and that can reach the terminal after the text of the line.
    private int? ExitCodeShown() =>
        ProgramEnded().Match(Look(s => s is { CursorColumn: 1, CursorLine: > 1 } ? s.Line(s.CursorLine - 1) : "")) is { Success: true } match
            ? int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture)
            : null;

    [GeneratedRegex(@"PROGRAM ENDED (-?\d+)")]
    private static partial Regex ProgramEnded();

    /// <summary>Wait for the shell that ran the program to end; false when the harness unit passes first.</summary>
    public abstract bool WaitForExit();

    /// <inheritdoc/>
    public abstract void Dispose();

    /// <summary>Give the device another window size.</summary>
    protected abstract void ResizeDevice(TerminalSize size);

    /// <summary>Take what the terminal is sent: UTF-8, in the blocks it comes in.</summary>
    protected void Receive(ReadOnlySpan<byte> bytes)
    {
        lock (_gate)
        {
            char[] chars = new char[_decoder.GetCharCount(bytes, flush: false)];
            int count = _decoder.GetChars(bytes, chars, flush: false);
            _received.Append(chars, 0, count);
            _screen.Write(chars.AsSpan(0, count));
        }
    }
}
