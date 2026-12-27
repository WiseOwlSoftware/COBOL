// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a run whose screen is not a console: a pipe, a
/// file, a service, or a host's own reader and writer. Its keys are the key stream of a reader (<see cref="KeyStreamDecoder"/>);
/// its size is the one it is given, because no device reports one. With no writer it draws nothing: the virtual
/// screen is the whole screen, and a device DISPLAY of the program keeps its own lines on standard output. With a writer it
/// writes the control sequences that show the screen to it (<see cref="ScreenDevice"/>); when the writer is
/// <see cref="Console.Out"/>, a device DISPLAY is drawn on the screen.
/// </summary>
/// <remarks>
/// <para>A reader that is <see cref="Console.In"/> is read by the screen ACCEPT and the device ACCEPT statements of the program from
/// one position (<see cref="LineEndReader.Of"/>).</para>
/// <para>A writer that fails or is closed is a device that failed: showing throws <see cref="IOException"/>, after which an
/// ACCEPT of a screen completes with CRT status 9002. A reader that fails or is closed is the end of the input.</para>
/// </remarks>
public sealed class StreamTerminal : ITerminal
{
    private readonly KeyStreamDecoder? _keys;
    private readonly ScreenDevice? _device;

    /// <summary>A terminal over a reader and a writer. A null <paramref name="input"/> is no keyboard: ACCEPT of a screen completes
    /// with CRT status 9001. A null <paramref name="output"/> is no screen device: nothing is written.
    /// <paramref name="color"/> false leaves the colors out of what is written.</summary>
    /// <param name="input">The keys, or null for no keyboard. The caller keeps and closes it.</param>
    /// <param name="output">Receives the control sequences, or null for no device. The caller keeps and closes it.</param>
    /// <param name="size">The size of the terminal, at least one line and one column.</param>
    /// <param name="color">Whether colors are written.</param>
    public StreamTerminal(TextReader? input, TextWriter? output, TerminalSize size, bool color = true)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Lines, 1, nameof(size));
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Columns, 1, nameof(size));
        _keys = input is null ? null : new KeyStreamDecoder(input);
        _device = output is null ? null : new ScreenDevice(this, output, color);
        Size = size;
    }

    /// <inheritdoc/>
    public TerminalSize Size { get; }

    /// <inheritdoc/>
    public bool HasKeyboard => _keys is not null;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen) => _device?.Enter(screen, Size);

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) => _device?.Present(screen);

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
    public void Bell() => _device?.Bell();

    /// <inheritdoc/>
    public void LeaveScreenMode() => _device?.Leave();
}
