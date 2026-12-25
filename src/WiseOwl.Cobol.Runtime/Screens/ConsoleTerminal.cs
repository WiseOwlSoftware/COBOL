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
/// editor's over one alphanumeric field from the cursor to the end of the line. What the writer draws on a line, for as long
/// as nothing else moves the cursor, is one run of the screen that takes as many positions as its characters take cells, so the
/// text of a device DISPLAY is shown whole whatever the width of its characters, and the cursor stands after it.
/// <see cref="Console.Error"/> is the same writer when standard error is the console too, so a DISPLAY UPON SYSERR and a
/// report of the runtime are drawn like any other text of the program. So a device DISPLAY of any module of the run unit
/// lands on the screen the device shows, and the virtual screen stays what the device shows. A redirected standard input is
/// left as it is: a device ACCEPT and a screen ACCEPT read it in order.</para>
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
    private TextWriter? _consoleError;
    private TextReader? _consoleIn;
    private uint? _consoleMode;
    private TerminalSize _shownSize;
    private bool _wrapPending;

    // The run a device DISPLAY is drawing: its characters, where it begins, and the positions it takes on the screen.
    private char[] _deviceRun = new char[128];
    private int _deviceLength;
    private int _deviceLine;
    private int _deviceColumn;
    private int _devicePositions;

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
            _deviceLength = 0;
            Console.SetOut(new ScreenWriter(this, consoleOut.Encoding));
            if (!Console.IsErrorRedirected)
            {
                _consoleError = Console.Error;
                Console.SetError(new ScreenWriter(this, _consoleError.Encoding));
            }
            if (_keyStream is null)
            {
                _consoleIn = Console.In;
                Console.SetIn(new ScreenReader(this));
                TakeKeysAsTyped();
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
        try
        {
            if (_keyStream is not null) return _keyStream.Read();
            while (!Console.KeyAvailable)
            {
                FollowResize();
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
            if (_consoleError is not null) Console.SetError(_consoleError);
            _consoleError = null;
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
                        _deviceLength = 0;
                        break;
                    case '\n':
                        NextLine(screen);
                        break;
                    default:
                        Type(screen, c);
                        break;
                }
            }
            _writer.Present(screen);
        }
    }

    /// <summary>One character of a device DISPLAY: it joins the run the cursor stands after, or begins one at the cursor; a
    /// character that does not fit on the line begins the next line.</summary>
    private void Type(VirtualScreen screen, char c)
    {
        if (!ContinuesDeviceRun(screen))
        {
            _wrapPending = false;
            _deviceLength = 0;
            _devicePositions = 0;
            _deviceLine = screen.CursorLine;
            _deviceColumn = screen.CursorColumn;
        }
        AppendToDeviceRun(c);
        int positions = DeviceRunPositions();
        if (_deviceColumn + positions - 1 > screen.Size.Columns && (_deviceLength > 1 || _deviceColumn > 1))
        {
            // The character goes to the next line, with the first half of its pair when it is the second half.
            char before = _deviceLength > 1 ? _deviceRun[_deviceLength - 2] : ' ';
            bool pair = char.IsLowSurrogate(c) && char.IsHighSurrogate(before);
            _deviceLength -= pair ? 2 : 1;
            if (pair) PutDeviceRun(screen, _devicePositions);   // the first half leaves the line it was put on
            NextLine(screen);
            _deviceLine = screen.CursorLine;
            _deviceColumn = 1;
            if (pair) AppendToDeviceRun(before);
            AppendToDeviceRun(c);
            positions = DeviceRunPositions();
        }
        PutDeviceRun(screen, positions);
    }

    private void AppendToDeviceRun(char c)
    {
        if (_deviceLength == _deviceRun.Length) Array.Resize(ref _deviceRun, _deviceRun.Length * 2);
        _deviceRun[_deviceLength++] = c;
    }

    /// <summary>The positions the device run takes: one for each of its characters, and one for each cell they take.</summary>
    private int DeviceRunPositions() => Math.Max(ScreenCellWidth.Of(_deviceRun.AsSpan(0, _deviceLength)), _deviceLength);

    /// <summary>Whether the cursor stands after the device run and the screen still holds it: no screen statement, no carriage
    /// return and no line end came between.</summary>
    private bool ContinuesDeviceRun(VirtualScreen screen)
    {
        if (_deviceLength == 0 || screen.CursorLine != _deviceLine || _deviceLine > screen.Size.Lines) return false;
        int columns = screen.Size.Columns;
        if (_deviceColumn > columns || screen.CursorColumn != Math.Min(_deviceColumn + _devicePositions, columns)) return false;
        for (int i = 0; i < _devicePositions && _deviceColumn + i <= columns; i++)
        {
            ScreenCell cell = screen[_deviceLine, _deviceColumn + i];
            if (cell.Character != (i < _deviceLength ? _deviceRun[i] : ' ') || cell.Attributes != ScreenAttributes.None) return false;
            if (screen.BeginsRun(_deviceLine, _deviceColumn + i) != (i == 0)) return false;
        }
        return true;
    }

    /// <summary>Put the device run in <paramref name="positions"/> positions, its characters and then spaces, and stand the
    /// cursor after it.</summary>
    private void PutDeviceRun(VirtualScreen screen, int positions)
    {
        _devicePositions = positions;
        Span<char> text = positions <= 256 ? stackalloc char[positions] : new char[positions];
        text.Fill(' ');
        _deviceRun.AsSpan(0, _deviceLength).CopyTo(text);
        screen.Put(_deviceLine, _deviceColumn, text, ScreenAttributes.None, -1, -1);
        int after = _deviceColumn + positions;
        _wrapPending = after > screen.Size.Columns;
        screen.CursorColumn = Math.Min(after, screen.Size.Columns);
    }

    private void NextLine(VirtualScreen screen)
    {
        _wrapPending = false;
        _deviceLength = 0;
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
