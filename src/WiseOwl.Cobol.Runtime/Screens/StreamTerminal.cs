// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a run whose screen is not a console (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a pipe, a
/// file, a service, or a host's own reader and writer. Its keys are the key stream of a reader (<see cref="KeyStreamDecoder"/>);
/// its size is the one it is given, because no device reports one (section 5.5). With no writer it draws nothing: the virtual
/// screen is the whole screen, and a device DISPLAY of the program keeps its own lines on standard output.
/// </summary>
public sealed class StreamTerminal : ITerminal
{
    private readonly KeyStreamDecoder? _keys;

    /// <summary>A terminal over a reader and a writer. A null <paramref name="input"/> is no keyboard: ACCEPT of a screen completes
    /// with CRT status 9001. A null <paramref name="output"/> is no screen device: nothing is written.</summary>
    public StreamTerminal(TextReader? input, TextWriter? output, TerminalSize size)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Lines, 1, nameof(size));
        ArgumentOutOfRangeException.ThrowIfLessThan(size.Columns, 1, nameof(size));
        _keys = input is null ? null : new KeyStreamDecoder(input);
        _ = output;
        Size = size;
    }

    /// <inheritdoc/>
    public TerminalSize Size { get; }

    /// <inheritdoc/>
    public bool HasKeyboard => _keys is not null;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen) { }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) { }

    /// <inheritdoc/>
    public TerminalKey? ReadKey() => _keys?.Read();

    /// <inheritdoc/>
    public void Bell() { }

    /// <inheritdoc/>
    public void LeaveScreenMode() { }
}
