// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The writer a terminal shows its screen on, for every terminal that writes control sequences
/// (docs/rearchitecture/DESIGN-screen-facility.md sections 5.3 and 5.4, row I13). Between <see cref="Enter"/> and
/// <see cref="Leave"/> the device shows the virtual screen and nothing else: when the writer is the process's standard output,
/// <see cref="Console.Out"/> is a writer that draws on the virtual screen (<see cref="DeviceText"/>), so a device DISPLAY of any
/// module of the run unit lands on the screen the device shows, and a later BLANK SCREEN or ERASE clears it (§2023:13.18.7.3 GR2,
/// §2023:13.18.21.4 GR1). <see cref="Console.Error"/> is such a writer too when it writes to the same device: it is the writer of
/// standard output, or both standard streams are the console. A writer that is not standard output is a device of its own: what the
/// program displays goes to standard output and never to that device.
/// </summary>
/// <remarks>
/// <para>A writer that fails or is closed is a device that failed: <see cref="Enter"/>, <see cref="Present"/> and
/// <see cref="Bell"/> throw <see cref="IOException"/>, which is the statement's CRT status 9002 (row I7 of the design's section
/// 2.14).</para>
/// <para>A device that is the process's standard output outlives the process, so it is given back at the process's exit
/// (<see cref="AppDomain.ProcessExit"/>) and where a signal or an exception ends the process with no exit of its own
/// (<see cref="UnwoundlessEnds"/>) too: <paramref name="terminal"/> leaves screen mode then.</para>
/// </remarks>
/// <param name="terminal">The terminal the device belongs to.</param>
/// <param name="output">The writer.</param>
/// <param name="color">False leaves the colors out (row I6).</param>
internal sealed class ScreenDevice(ITerminal terminal, TextWriter output, bool color)
{
    /// <summary>The devices of the process that are its standard output and show a screen.</summary>
    private static readonly HashSet<ScreenDevice> OnStandardOutput = [];

    /// <summary>How long a process that was told to end waits for a terminal to take the last control sequences.</summary>
    private static readonly TimeSpan LeaveLimit = TimeSpan.FromSeconds(2);

    private readonly Lock _gate = new();

    private VirtualScreen? _screen;
    private VtWriter? _writer;
    private DeviceText _text = new();
    private TerminalSize _shownSize;
    private bool _isStandardOutput;
    private TextWriter? _standardError;

    /// <summary>The screen the device shows; null when it shows none.</summary>
    public VirtualScreen? Screen
    {
        get
        {
            lock (_gate) return _screen;
        }
    }

    /// <summary>Begin showing <paramref name="screen"/> on a device of <paramref name="size"/>. Idempotent until
    /// <see cref="Leave"/>.</summary>
    public void Enter(VirtualScreen screen, TerminalSize size)
    {
        lock (_gate)
        {
            if (_writer is not null) return;
            var writer = new VtWriter(output, color);
            OnDevice(writer, writer => writer.Begin(size));
            _writer = writer;
            _screen = screen;
            _shownSize = size;
            _text = new DeviceText();
            TakeStandardStreams();
        }
    }

    /// <summary>Make the device show the screen.</summary>
    public void Present(VirtualScreen screen)
    {
        lock (_gate)
        {
            if (_writer is null) return;
            OnDevice(_writer, writer => writer.Present(screen));
            _shownSize = screen.Size;
        }
    }

    /// <summary>Sound the bell.</summary>
    public void Bell()
    {
        lock (_gate)
        {
            if (_writer is not null) OnDevice(_writer, static writer => writer.Bell());
        }
    }

    /// <summary>When the device has another size than the screen it shows, the screen takes the size and is shown whole.</summary>
    public void Follow(TerminalSize size)
    {
        lock (_gate)
        {
            if (_screen is null || size == _shownSize) return;
            _screen.Resize(size);
            Present(_screen);
        }
    }

    /// <summary>Change the screen and show it. False when the device shows none.</summary>
    public bool Change(Action<VirtualScreen> change)
    {
        lock (_gate)
        {
            if (_screen is null) return false;
            change(_screen);
            Present(_screen);
            return true;
        }
    }

    /// <summary>Put the cursor at the start of the next line, as the end of a device DISPLAY does. False when the device shows no
    /// screen.</summary>
    public bool NextLine() => Change(_text.NextLine);

    /// <summary>Give the device back: the standard streams are the process's again, the rendition is the device's own, and the
    /// cursor shows below the screen. Idempotent; a device that is gone is no failure.</summary>
    public void Leave()
    {
        lock (_gate)
        {
            if (_writer is not { } writer) return;
            _writer = null;
            _screen = null;
            GiveStandardStreamsBack();
            try
            {
                writer.End();
            }
            catch (Exception e) when (e is IOException or ObjectDisposedException)
            {
                // The stream is closed (the reader of the pipe ended, the console's window closed): there is no device to give back.
            }
        }
    }

    private void TakeStandardStreams()
    {
        if (!ReferenceEquals(Console.Out, output)) return;
        _isStandardOutput = true;
        TextWriter error = Console.Error;
        if (ReferenceEquals(error, output) || (!Console.IsOutputRedirected && !Console.IsErrorRedirected))
        {
            _standardError = error;
            Console.SetError(new ScreenWriter(this, error.Encoding));
        }
        Console.SetOut(new ScreenWriter(this, output.Encoding));
        AppDomain.CurrentDomain.ProcessExit += OnProcessExit;
        lock (OnStandardOutput) OnStandardOutput.Add(this);
        UnwoundlessEnds.Watch();
    }

    private void GiveStandardStreamsBack()
    {
        if (!_isStandardOutput) return;
        _isStandardOutput = false;
        AppDomain.CurrentDomain.ProcessExit -= OnProcessExit;
        lock (OnStandardOutput) OnStandardOutput.Remove(this);
        Console.SetOut(output);
        if (_standardError is not null) Console.SetError(_standardError);
        _standardError = null;
    }

    private void OnProcessExit(object? sender, EventArgs e) => LeaveTerminal();

    /// <summary>Take the terminal of every device that is the process's standard output out of screen mode: the process was told to
    /// end, and no run unit will. A terminal that takes no output (its operator stopped it with Control and S, or selects
    /// text in a Windows console) may hold the statement that writes, and the device with it, for ever; the process ends after
    /// <see cref="LeaveLimit"/> all the same.</summary>
    internal static void LeaveAll()
    {
        ScreenDevice[] devices;
        lock (OnStandardOutput) devices = [.. OnStandardOutput];
        if (devices.Length == 0) return;
        var leaving = new Thread(() => { foreach (var device in devices) device.LeaveTerminal(); }) { IsBackground = true, Name = "leave screen mode" };
        leaving.Start();
        leaving.Join(LeaveLimit);
    }

    private void LeaveTerminal() => terminal.LeaveScreenMode();

    private static void OnDevice(VtWriter writer, Action<VtWriter> show)
    {
        try
        {
            show(writer);
        }
        catch (ObjectDisposedException e)
        {
            throw new IOException("the terminal's writer is closed", e);
        }
    }

    /// <summary>Text for a standard stream that is the device: it goes on the screen at its cursor, and the screen is shown.</summary>
    private void Write(ReadOnlySpan<char> text)
    {
        lock (_gate)
        {
            if (_screen is { } screen)
            {
                _text.Write(screen, text);
                Present(screen);
            }
            else output.Write(text);   // the terminal left screen mode, and the text was on its way
        }
    }

    private sealed class ScreenWriter(ScreenDevice device, Encoding encoding) : TextWriter
    {
        public override Encoding Encoding => encoding;

        public override void Write(char value) => device.Write(new ReadOnlySpan<char>(in value));

        public override void Write(char[] buffer, int index, int count) => device.Write(buffer.AsSpan(index, count));

        public override void Write(ReadOnlySpan<char> buffer) => device.Write(buffer);

        public override void Write(string? value) => device.Write(value);
    }
}
