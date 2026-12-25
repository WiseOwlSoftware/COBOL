// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a process whose standard output is a console (docs/rearchitecture/DESIGN-screen-facility.md sections 5.2 to
/// 5.5). It shows the screen with control sequences through the console's writer (<see cref="VtWriter"/>), reads its keys with
/// <see cref="Console.ReadKey(bool)"/>, or from the key stream of standard input when that is redirected, and takes its size from
/// the console's window.
/// </summary>
/// <remarks>
/// <para><b>One device for the screens and for device ACCEPT and DISPLAY (section 5.4, row I13).</b> While the terminal is in
/// screen mode <see cref="Console.Out"/> is a writer that draws on the virtual screen at its cursor (a line feed goes to column 1
/// of the next line, and the screen scrolls at its last line) and <see cref="Console.In"/> is a reader whose line is the field
/// editor's over one alphanumeric field from the cursor to the end of the line. So a device DISPLAY of any module of the run
/// unit lands on the screen the device shows, and the virtual screen stays what the device shows. A redirected standard input
/// is left as it is: a device ACCEPT and a screen ACCEPT read it in order.</para>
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
    private readonly KeyStreamDecoder? _keyStream = Console.IsInputRedirected ? new KeyStreamDecoder(LineEndReader.OfStandardInput()) : null;

    private VirtualScreen? _screen;
    private VtWriter? _writer;
    private TextWriter? _consoleOut;
    private TextReader? _consoleIn;
    private uint? _consoleMode;
    private TerminalSize _shownSize;
    private bool _wrapPending;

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
            if (_writer is not null) return;
            TextWriter consoleOut = Console.Out;
            uint? mode = EnableControlSequences();
            var writer = new VtWriter(consoleOut, !TerminalSettings.Monochrome());
            TerminalSize size = Size;
            try
            {
                writer.Begin(size);
            }
            catch (IOException)
            {
                RestoreConsoleMode(mode);
                throw;
            }
            _screen = screen;
            _writer = writer;
            _consoleOut = consoleOut;
            _consoleMode = mode;
            _shownSize = size;
            _wrapPending = false;
            Console.SetOut(new ScreenWriter(this, consoleOut.Encoding));
            if (_keyStream is null)
            {
                _consoleIn = Console.In;
                Console.SetIn(new ScreenReader(this));
            }
            AppDomain.CurrentDomain.ProcessExit += OnProcessExit;
            Console.CancelKeyPress += OnCancelKeyPress;
        }
    }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen)
    {
        lock (_gate)
        {
            if (_writer is null) return;
            _writer.Present(screen);
            _shownSize = screen.Size;
        }
    }

    /// <inheritdoc/>
    public TerminalKey? ReadKey()
    {
        if (_keyStream is not null) return _keyStream.Read();
        try
        {
            while (!Console.KeyAvailable)
            {
                FollowResize();
                Thread.Sleep(KeyPoll);
            }
            return Translate(Console.ReadKey(intercept: true));
        }
        catch (InvalidOperationException)
        {
            return null;   // the console has no keyboard to read: the input has ended
        }
    }

    /// <inheritdoc/>
    public void Bell()
    {
        lock (_gate) _writer?.Bell();
    }

    /// <inheritdoc/>
    public void LeaveScreenMode()
    {
        lock (_gate)
        {
            if (_writer is not { } writer) return;
            _writer = null;
            _screen = null;
            AppDomain.CurrentDomain.ProcessExit -= OnProcessExit;
            Console.CancelKeyPress -= OnCancelKeyPress;
            Console.SetOut(_consoleOut!);
            if (_consoleIn is not null) Console.SetIn(_consoleIn);
            _consoleIn = null;
            try
            {
                writer.End();
            }
            catch (Exception e) when (e is IOException or ObjectDisposedException)
            {
                // The console is gone (its window closed while the process ends): there is no device to give back.
            }
            RestoreConsoleMode(_consoleMode);
            _consoleMode = null;
        }
    }

    private void OnProcessExit(object? sender, EventArgs e) => LeaveScreenMode();

    private void OnCancelKeyPress(object? sender, ConsoleCancelEventArgs e) => LeaveScreenMode();

    /// <summary>Between keys: when the window's size changed, the screen takes it and is shown whole.</summary>
    private void FollowResize()
    {
        TerminalSize now = Size;
        lock (_gate)
        {
            if (_writer is null || _screen is null || now == _shownSize) return;
            _screen.Resize(now);
            _writer.Present(_screen);
            _shownSize = now;
        }
    }

    /// <summary>The key of the design's section 4.4 that a console key is. Shift with F1 to F12 is F13 to F24, as the key stream
    /// reads xterm's sequences; a cursor or function key with Control or Alt is no key of the editor.</summary>
    internal static TerminalKey Translate(ConsoleKeyInfo key)
    {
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

    /// <summary>A device DISPLAY in screen mode: the characters go on the virtual screen at its cursor, and the screen is shown.</summary>
    private void Draw(ReadOnlySpan<char> text)
    {
        lock (_gate)
        {
            if (_writer is null || _screen is not { } screen)
            {
                Console.Out.Write(text);   // the terminal left screen mode: the console has its own writer again
                return;
            }
            foreach (char c in text)
            {
                switch (c)
                {
                    case '\r':
                        screen.CursorColumn = 1;
                        _wrapPending = false;
                        break;
                    case '\n':
                        NextLine(screen);
                        break;
                    default:
                        if (_wrapPending) NextLine(screen);
                        screen.Put(screen.CursorLine, screen.CursorColumn, new ReadOnlySpan<char>(in c), ScreenAttributes.None, -1, -1);
                        if (screen.CursorColumn < screen.Size.Columns) screen.CursorColumn++;
                        else _wrapPending = true;
                        break;
                }
            }
            _writer.Present(screen);
        }
    }

    private void NextLine(VirtualScreen screen)
    {
        _wrapPending = false;
        screen.CursorColumn = 1;
        if (screen.CursorLine < screen.Size.Lines) screen.CursorLine++;
        else screen.Scroll();
    }

    /// <summary>A device ACCEPT in screen mode: the field editor over one alphanumeric field from the cursor to the end of its
    /// line. Enter ends the line; any other key that would end an ACCEPT of a screen is refused. Null when the keys ended
    /// before any was read.</summary>
    private string? ReadLineOnScreen()
    {
        VirtualScreen? screen;
        lock (_gate) screen = _screen;
        if (screen is null) return Console.In.ReadLine();   // the terminal left screen mode
        int line = screen.CursorLine, column = screen.CursorColumn;
        var field = new EditorField(line, column, ScreenFieldCategory.Alphanumeric, ScreenBehavior.Input,
            new string(' ', screen.Size.Columns - column + 1));
        var editor = new FieldEditor([field], static (_, _) => true, decimalPointIsComma: false, currencySigns: "");
        bool any = false;
        while (true)
        {
            lock (_gate)
            {
                if (_writer is null) break;
                screen.Put(line, column, field.Content, ScreenAttributes.None, -1, -1);
                screen.CursorLine = editor.CursorLine;
                screen.CursorColumn = editor.CursorColumn;
                screen.CursorVisible = true;
                _writer.Present(screen);
            }
            if (ReadKey() is not { } key) break;
            any = true;
            if (key.Kind == TerminalKeyKind.Enter) break;
            bool ends = key.Kind is TerminalKeyKind.Function or TerminalKeyKind.PageUp or TerminalKeyKind.PageDown or TerminalKeyKind.Escape;
            if (ends || editor.Apply(key) == EditorAnswer.Refused) Bell();
        }
        if (!any) return null;
        lock (_gate)
        {
            if (_writer is not null)
            {
                NextLine(screen);
                _writer.Present(screen);
            }
        }
        return new string(field.Content).TrimEnd(' ');
    }

    private sealed class ScreenWriter(ConsoleTerminal terminal, Encoding encoding) : TextWriter
    {
        public override Encoding Encoding => encoding;

        public override void Write(char value) => terminal.Draw(new ReadOnlySpan<char>(in value));

        public override void Write(char[] buffer, int index, int count) => terminal.Draw(buffer.AsSpan(index, count));

        public override void Write(ReadOnlySpan<char> buffer) => terminal.Draw(buffer);

        public override void Write(string? value) => terminal.Draw(value);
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
