// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>The terminal of a run unit a host embeds and gives none: no screen device and no keyboard
/// (docs/rearchitecture/DESIGN-screen-facility.md section 5.2).</summary>
public sealed class NoTerminal : ITerminal
{
    private NoTerminal() { }

    /// <summary>The one instance.</summary>
    public static NoTerminal Instance { get; } = new();

    /// <inheritdoc/>
    public TerminalSize Size => new(24, 80);

    /// <inheritdoc/>
    public bool HasKeyboard => false;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen) { }

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) { }

    /// <inheritdoc/>
    public TerminalKey? ReadKey() => null;

    /// <inheritdoc/>
    public void Bell() { }

    /// <inheritdoc/>
    public void LeaveScreenMode() { }
}
