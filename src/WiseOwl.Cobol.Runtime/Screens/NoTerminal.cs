// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>The terminal of a run unit that has none (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): no screen and no
/// keyboard. DISPLAY of a screen does everything but draw, and ACCEPT of a screen completes with CRT status 9001 (row I7). Its
/// size is 24 lines of 80 columns (row I12). Each run unit that was given no terminal has an object of its own, because the
/// screen belongs to the terminal object (section 4.2): two run units without a terminal share no screen, and a run unit that
/// another one starts inherits the object and the screen with it.</summary>
public sealed class NoTerminal : ITerminal
{
    /// <inheritdoc/>
    public TerminalSize Size => new(24, 80);

    /// <inheritdoc/>
    public bool HasKeyboard => false;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen)
    {
    }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen)
    {
    }

    /// <inheritdoc/>
    public TerminalKey? ReadKey() => null;

    /// <inheritdoc/>
    public void Bell()
    {
    }

    /// <inheritdoc/>
    public void LeaveScreenMode()
    {
    }
}
