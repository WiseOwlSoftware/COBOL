// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Tests.TerminalDriver;

/// <summary>
/// The program the real-terminal tests run in a pseudo-terminal (docs/rearchitecture/DESIGN-screen-facility.md section 6.4). It
/// does what a compiled program's process entry and screen statements do to the console terminal, with no compiler between: it
/// sets the standard streams as the entry does, puts the terminal in screen mode, and then by its argument draws a screen
/// (<c>draw</c>), reads a field's keys (<c>accept</c>, and <c>interrupt</c> with the cursor hidden), reads a line as a device
/// ACCEPT does while the terminal is in screen mode (<c>line</c>), writes more lines than the terminal has as a device
/// DISPLAY does (<c>log</c>), or reads a field's keys only after three of them have been typed, while its screen is shown
/// (<c>ahead</c>) or before the terminal is in screen mode (<c>early</c>, which says <c>WAITING FOR KEYS</c> first), each
/// with the milliseconds it waits for them at most.
/// </summary>
internal static class Program
{
    private static int Main(string[] args)
    {
        // A test host tells its process tree to ignore the keyboard's interrupt, and a child inherits that. The driver takes the
        // interrupt back, as a program started from a shell has it.
        if (OperatingSystem.IsWindows()) SetConsoleCtrlHandler(0, false);
        StandardStreams.EnsureUtf8();
        if (args[0] == "early")
        {
            Console.Out.WriteLine("WAITING FOR KEYS");
            if (!KeysArrive(3, int.Parse(args[1], CultureInfo.InvariantCulture))) return 65;
        }
        var terminal = new ConsoleTerminal();
        var screen = new VirtualScreen(terminal.Size);
        terminal.EnterScreenMode(screen);
        switch (args[0])
        {
            case "draw":
                Draw(terminal, screen);
                return 0;
            case "accept" or "interrupt" or "early":
                Accept(terminal, screen, cursorVisible: args[0] != "interrupt");
                return 0;
            case "line":
                screen.Put(1, 1, "TITLE", ScreenAttributes.ReverseVideo, -1, -1);
                screen.CursorLine = 3;
                screen.CursorColumn = 1;
                terminal.Present(screen);
                Console.Out.Write("NAME? ");
                string? line = Console.In.ReadLine();
                Console.Out.WriteLine("HELLO " + line);
                Console.Error.WriteLine("ON STANDARD ERROR");
                screen.Put(1, 7, "SHOWN AGAIN", ScreenAttributes.None, -1, -1);
                terminal.Present(screen);
                terminal.LeaveScreenMode();
                Console.Out.WriteLine("LINE " + (line ?? "(none)"));
                return 0;
            case "ahead":
                screen.Put(1, 1, "READY", ScreenAttributes.None, -1, -1);
                screen.CursorLine = 10;
                screen.CursorColumn = 1;
                terminal.Present(screen);
                if (!KeysArrive(3, int.Parse(args[1], CultureInfo.InvariantCulture))) return 65;
                Accept(terminal, screen, cursorVisible: true);
                return 0;
            case "log":
                screen.Put(1, 1, "TITLE", ScreenAttributes.ReverseVideo, -1, -1);
                screen.CursorLine = 2;
                screen.CursorColumn = 1;
                terminal.Present(screen);
                for (int n = 1; n <= 60; n++) Console.Out.WriteLine($"LOG LINE {n}");
                terminal.LeaveScreenMode();
                Console.Out.WriteLine("AFTER THE LOG");
                return 0;
            default:
                return 64;
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool SetConsoleCtrlHandler(nint handler, [MarshalAs(UnmanagedType.Bool)] bool add);

    private const int StandardInputHandle = -10;
    private const nuint BytesToRead = 0x541B;   // FIONREAD of Linux

    [DllImport("kernel32.dll")]
    private static extern nint GetStdHandle(int which);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNumberOfConsoleInputEvents(nint console, out uint events);

    [DllImport("libc", SetLastError = true)]
    private static extern int ioctl(int descriptor, nuint request, out int value);

    /// <summary>Wait, without reading a key, until the terminal holds <paramref name="count"/> typed keys for this process: as
    /// a program does that computes while its operator types. On Linux the bytes the terminal's line discipline holds for
    /// standard input, on Windows the events of the console's input buffer. False when <paramref name="milliseconds"/> pass
    /// first.</summary>
    private static bool KeysArrive(int count, int milliseconds)
    {
        var watch = Stopwatch.StartNew();
        while (true)
        {
            int typed;
            if (OperatingSystem.IsWindows())
            {
                if (!GetNumberOfConsoleInputEvents(GetStdHandle(StandardInputHandle), out uint events)) return false;
                typed = (int)events;
            }
            else if (ioctl(0, BytesToRead, out typed) != 0) return false;
            if (typed >= count) return true;
            if (watch.ElapsedMilliseconds > milliseconds) return false;
            Thread.Sleep(10);
        }
    }

    private static void Draw(ConsoleTerminal terminal, VirtualScreen screen)
    {
        screen.Put(1, 1, "PLAIN", ScreenAttributes.None, -1, -1);
        screen.Put(2, 3, "BRIGHT", ScreenAttributes.Highlight, -1, -1);
        screen.Put(3, 5, "DIM", ScreenAttributes.Lowlight, -1, -1);
        screen.Put(4, 7, "LINED", ScreenAttributes.Underline, -1, -1);
        screen.Put(5, 9, "BLINKS", ScreenAttributes.Blink, -1, -1);
        screen.Put(6, 11, "TURNED", ScreenAttributes.ReverseVideo, -1, -1);
        screen.Put(7, 13, "RED ON BLUE", ScreenAttributes.None, 4, 1);
        screen.Put(8, 1, "\u4E2D\u6587    ", ScreenAttributes.Underline, -1, -1);
        screen.Put(8, 9, "NEXT", ScreenAttributes.None, -1, -1);
        screen.Put(9, 1, "e\u0301ab ", ScreenAttributes.Underline, -1, -1);
        screen.Put(9, 6, "Z", ScreenAttributes.None, -1, -1);
        screen.CursorLine = 11;
        screen.CursorColumn = 1;
        terminal.Present(screen);
        Console.Out.WriteLine("IN SCREEN MODE");
        Console.Out.Write("\u65E5\u672C");   // a device DISPLAY of wide characters, in two writes
        Console.Out.WriteLine("\u8A9EX");
        terminal.LeaveScreenMode();
        Console.Out.WriteLine("AFTER THE SCREEN");
    }

    private static void Accept(ConsoleTerminal terminal, VirtualScreen screen, bool cursorVisible)
    {
        const int Width = 10;
        var text = new StringBuilder();
        screen.Put(2, 1, "NAME:", ScreenAttributes.Highlight, -1, -1);
        screen.CursorVisible = cursorVisible;
        while (true)
        {
            screen.Put(2, 7, text.ToString().PadRight(Width), ScreenAttributes.Underline, -1, -1);
            screen.CursorLine = 2;
            screen.CursorColumn = 7 + Math.Min(text.Length, Width - 1);
            terminal.Present(screen);
            if (terminal.ReadKey() is not { } key || key.Kind == TerminalKeyKind.Enter) break;
            if (key.Kind == TerminalKeyKind.Character && text.Length < Width) text.Append(key.Character);
        }
        TerminalSize size = terminal.Size;
        terminal.LeaveScreenMode();
        Console.Out.WriteLine($"GOT {text} IN {size.Lines}x{size.Columns}");
    }
}
