// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a process whose standard output is a console (docs/rearchitecture/DESIGN-screen-facility.md sections 5.2 to
/// 5.5). It shows the screen, and the text of a device DISPLAY on it, through the console's writer (<see cref="ScreenDevice"/>),
/// reads its keys with <see cref="Console.ReadKey(bool)"/>, or from the key stream of standard input when that is redirected, and
/// takes its size from the console's window.
/// </summary>
/// <remarks>
/// <para><b>Device ACCEPT (section 5.4).</b> While the terminal is in screen mode and its keys are the keyboard's,
/// <see cref="Console.In"/> is a reader whose line is the field editor's over one alphanumeric field from the cursor to the end of
/// the line. A redirected standard input is left as it is: a device ACCEPT and a screen ACCEPT read it in order.</para>
/// <para><b>Leaving.</b> <see cref="LeaveScreenMode"/> gives the console back its writer and reader, resets the rendition, shows
/// the cursor below the screen and restores the console's output mode. The run unit's end calls it; so do the process's exit
/// and an interrupt from the keyboard, because a terminal left in another rendition or without a cursor outlives the process.</para>
/// <para><b>Size.</b> The window's size is read when asked and between the keys of an ACCEPT: when it changed, the virtual
/// screen takes the new size and is shown whole (section 5.5). No signal handler is installed, and the device is never asked
/// for its cursor position.</para>
/// </remarks>
internal sealed class ConsoleTerminal : ITerminal
{
    private const int StandardOutputHandle = -11;
    private const uint ProcessedOutput = 0x0001;
    private const uint VirtualTerminalProcessing = 0x0004;
    private static readonly TimeSpan KeyPoll = TimeSpan.FromMilliseconds(15);

    private readonly Lock _gate = new();
    private readonly KeyStreamDecoder? _keyStream = Console.IsInputRedirected ? new KeyStreamDecoder(Console.In) : null;
    private readonly ScreenDevice _device;

    private bool _entered;
    private TextReader? _consoleIn;
    private uint? _consoleMode;

    /// <summary>The terminal of the process's console.</summary>
    public ConsoleTerminal() => _device = new ScreenDevice(this, Console.Out, !TerminalSettings.Monochrome());

    /// <inheritdoc/>
    public TerminalSize Size
    {
        get
        {
            try
            {
                int lines = Console.WindowHeight, columns = Console.WindowWidth;
                if (lines >= 1 && columns >= 1) return new TerminalSize(lines, columns);
            }
            catch (IOException)
            {
                // The console reports no window (standard output stopped being one): the size of a run with no device.
            }
            return TerminalSettings.Size();
        }
    }

    /// <inheritdoc/>
    public bool HasKeyboard => true;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen)
    {
        lock (_gate)
        {
            if (_entered) return;
            uint? mode = EnableControlSequences();
            try
            {
                _device.Enter(screen, Size);
            }
            catch (IOException)
            {
                RestoreConsoleMode(mode);
                throw;
            }
            _entered = true;
            _consoleMode = mode;
            if (_keyStream is not null) return;
            _consoleIn = Console.In;
            Console.SetIn(new ScreenReader(this));
            TakeKeysAsTyped();
        }
    }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) => _device.Present(screen);

    /// <inheritdoc/>
    public TerminalKey? ReadKey()
    {
        try
        {
            if (_keyStream is not null) return _keyStream.Read();
            while (!Console.KeyAvailable)
            {
                _device.Follow(Size);
                Thread.Sleep(KeyPoll);
            }
            return Translate(Console.ReadKey(intercept: true));
        }
        catch (Exception e) when (e is InvalidOperationException or IOException or ObjectDisposedException)
        {
            return null;   // the console has no keyboard to read, or the stream failed: the input has ended
        }
    }

    /// <inheritdoc/>
    public void Bell() => _device.Bell();

    /// <inheritdoc/>
    public void LeaveScreenMode()
    {
        lock (_gate)
        {
            if (!_entered) return;
            _entered = false;
            _device.Leave();
            if (_consoleIn is not null) Console.SetIn(_consoleIn);
            _consoleIn = null;
            RestoreConsoleMode(_consoleMode);
            _consoleMode = null;
        }
    }

    /// <summary>Have the terminal hand over each key as it is typed, from now on. A Unix terminal shows what is typed at its
    /// cursor and holds it until a line is complete, for as long as the process has not asked <see cref="Console"/> for a
    /// key; whether a key is available is that first question. So what the operator types while the program computes is not
    /// shown over the screen, and it is the keys of the next ACCEPT. A console that has no keyboard to ask says so when a key
    /// is read (<see cref="ReadKey"/>: the end of the input).</summary>
    private static void TakeKeysAsTyped()
    {
        try
        {
            _ = Console.KeyAvailable;
        }
        catch (Exception e) when (e is InvalidOperationException or IOException)
        {
        }
    }

    /// <summary>The key of the design's section 4.4 that a console key is. Shift with F1 to F12 is F13 to F24, as the key stream
    /// reads xterm's sequences; a cursor or function key with Control or Alt is no key of the editor. A line feed is Enter, as
    /// it is in the key stream: it is what a Unix terminal makes of an Enter typed before the program took the keys as typed
    /// (<see cref="TakeKeysAsTyped"/>), and what Control with J or with Enter sends.</summary>
    internal static TerminalKey Translate(ConsoleKeyInfo key)
    {
        if (key.KeyChar == '\n') return new TerminalKey(TerminalKeyKind.Enter);
        bool shift = (key.Modifiers & ConsoleModifiers.Shift) != 0;
        if ((key.Modifiers & (ConsoleModifiers.Control | ConsoleModifiers.Alt)) == 0)
        {
            switch (key.Key)
            {
                case ConsoleKey.Enter: return new TerminalKey(TerminalKeyKind.Enter);
                case ConsoleKey.Tab: return new TerminalKey(shift ? TerminalKeyKind.BackTab : TerminalKeyKind.Tab);
                case ConsoleKey.UpArrow: return new TerminalKey(TerminalKeyKind.Up);
                case ConsoleKey.DownArrow: return new TerminalKey(TerminalKeyKind.Down);
                case ConsoleKey.LeftArrow: return new TerminalKey(TerminalKeyKind.Left);
                case ConsoleKey.RightArrow: return new TerminalKey(TerminalKeyKind.Right);
                case ConsoleKey.Home: return new TerminalKey(TerminalKeyKind.Home);
                case ConsoleKey.End: return new TerminalKey(TerminalKeyKind.End);
                case ConsoleKey.Backspace: return new TerminalKey(TerminalKeyKind.Backspace);
                case ConsoleKey.Delete: return new TerminalKey(TerminalKeyKind.Delete);
                case ConsoleKey.Insert: return new TerminalKey(TerminalKeyKind.Insert);
                case ConsoleKey.PageUp: return new TerminalKey(TerminalKeyKind.PageUp);
                case ConsoleKey.PageDown: return new TerminalKey(TerminalKeyKind.PageDown);
                case ConsoleKey.Escape: return new TerminalKey(TerminalKeyKind.Escape);
                case >= ConsoleKey.F1 and <= ConsoleKey.F24:
                    int number = key.Key - ConsoleKey.F1 + 1;
                    return TerminalKey.Function(shift && number <= 12 ? number + 12 : number);
            }
        }
        return key.KeyChar != '\0' && !char.IsControl(key.KeyChar) ? TerminalKey.Of(key.KeyChar) : new TerminalKey(TerminalKeyKind.Other);
    }

    /// <summary>On Windows, make the console's output read control sequences; the mode it had, to give back, or null when
    /// nothing was changed. A console host that knows no such mode refuses the call: it cannot show a screen, and the
    /// <see cref="IOException"/> is the statement's CRT status 9002 (row I7 of the design's section 2.14).</summary>
    private static uint? EnableControlSequences()
    {
        if (!OperatingSystem.IsWindows()) return null;
        nint output = Kernel32.GetStdHandle(StandardOutputHandle);
        if (!Kernel32.GetConsoleMode(output, out uint mode)) return null;
        uint wanted = mode | ProcessedOutput | VirtualTerminalProcessing;
        if (wanted == mode) return null;
        if (!Kernel32.SetConsoleMode(output, wanted)) throw new IOException("the console host does not read control sequences");
        return mode;
    }

    private static void RestoreConsoleMode(uint? mode)
    {
        if (mode is { } was && OperatingSystem.IsWindows()) Kernel32.SetConsoleMode(Kernel32.GetStdHandle(StandardOutputHandle), was);
    }

    /// <summary>A device ACCEPT in screen mode: the field editor over one alphanumeric field from the cursor to the end of its
    /// line. Enter ends the line; any other key that would end an ACCEPT of a screen is refused. Null when the keys ended
    /// before any was read.</summary>
    private string? ReadLineOnScreen()
    {
        if (_device.Screen is not { } screen) return Console.In.ReadLine();   // the terminal left screen mode
        int line = screen.CursorLine, column = screen.CursorColumn;
        var field = new EditorField(line, column, ScreenFieldCategory.Alphanumeric, ScreenBehavior.Input,
            new string(' ', screen.Size.Columns - column + 1));
        var editor = new FieldEditor([field], static (_, _) => true, decimalPointIsComma: false, currencySigns: "");
        bool any = false;
        while (_device.Change(ShowField) && ReadKey() is { } key)
        {
            any = true;
            if (key.Kind == TerminalKeyKind.Enter) break;
            bool ends = key.Kind is TerminalKeyKind.Function or TerminalKeyKind.PageUp or TerminalKeyKind.PageDown or TerminalKeyKind.Escape;
            if (ends || editor.Apply(key) == EditorAnswer.Refused) Bell();
        }
        if (!any) return null;
        _device.NextLine();
        return new string(field.Content).TrimEnd(' ');

        void ShowField(VirtualScreen shown)
        {
            shown.Put(line, column, field.Content, ScreenAttributes.None, -1, -1);
            shown.CursorLine = editor.CursorLine;
            shown.CursorColumn = editor.CursorColumn;
            shown.CursorVisible = true;
        }
    }

    private sealed class ScreenReader(ConsoleTerminal terminal) : TextReader
    {
        private string _line = "";
        private int _at;

        public override string? ReadLine()
        {
            if (_at < _line.Length)
            {
                string rest = _line[_at..].TrimEnd('\n');
                _at = _line.Length;
                return rest;
            }
            return terminal.ReadLineOnScreen();
        }

        public override int Peek() => Fill() ? _line[_at] : -1;

        public override int Read() => Fill() ? _line[_at++] : -1;

        private bool Fill()
        {
            if (_at < _line.Length) return true;
            if (terminal.ReadLineOnScreen() is not { } line) return false;
            _line = line + "\n";
            _at = 0;
            return true;
        }
    }
}
