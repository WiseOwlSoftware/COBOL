// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a run whose screen is not a console (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a pipe, a
/// file, a service, or a host's own reader and writer. Its keys are the key stream of a reader (<see cref="KeyStreamDecoder"/>);
/// its size is the one it is given, because no device reports one (section 5.5). With no writer it draws nothing: the virtual
/// screen is the whole screen, and a device DISPLAY of the program keeps its own lines on standard output. With a writer it
/// writes the control sequences that show the screen (<see cref="VtWriter"/>) to it.
/// </summary>
/// <remarks>
/// <para>A carriage return of the reader is Enter when it arrives, and the line feed after it is dropped at the terminal's
/// next read of a key.</para>
/// <para>A writer that fails or is closed is a device that failed: showing throws <see cref="IOException"/>, which is the
/// statement's CRT status 9002 (row I7 of the design's section 2.14). A reader that fails or is closed is the end of the
/// input.</para>
/// </remarks>
public sealed class StreamTerminal : ITerminal
{
    private readonly KeyStreamDecoder? _keys;
    private readonly VtWriter? _writer;
    private bool _entered;

    /// <summary>A terminal over a reader and a writer. A null <paramref name="input"/> is no keyboard: ACCEPT of a screen completes
    /// with CRT status 9001. A null <paramref name="output"/> is no screen device: nothing is written.
    /// <paramref name="color"/> false leaves the colors out of what is written.</summary>
    public StreamTerminal(TextReader? input, TextWriter? output, TerminalSize size, bool color = true)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Lines, 1, nameof(size));
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Columns, 1, nameof(size));
        _keys = input is null ? null : new KeyStreamDecoder(input);
        _writer = output is null ? null : new VtWriter(output, color);
        Size = size;
    }

    /// <inheritdoc/>
    public TerminalSize Size { get; }

    /// <inheritdoc/>
    public bool HasKeyboard => _keys is not null;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen)
    {
        if (_entered) return;
        _entered = true;
        OnDevice(writer => writer.Begin(Size));
    }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) => OnDevice(writer => writer.Present(screen));

    /// <inheritdoc/>
    public TerminalKey? ReadKey()
    {
        try
        {
            return _keys?.Read();
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException)
        {
            return null;   // the reader failed or is closed: the input has ended
        }
    }

    /// <inheritdoc/>
    public void Bell() => OnDevice(static writer => writer.Bell());

    private void OnDevice(Action<VtWriter> show)
    {
        if (_writer is null) return;
        try
        {
            show(_writer);
        }
        catch (ObjectDisposedException e)
        {
            throw new IOException("the terminal's writer is closed", e);
        }
    }

    /// <inheritdoc/>
    public void LeaveScreenMode()
    {
        if (!_entered) return;
        _entered = false;
        try
        {
            _writer?.End();
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException)
        {
            // The writer's stream is closed (the reader of the pipe ended): there is no device to give back.
        }
    }
}
