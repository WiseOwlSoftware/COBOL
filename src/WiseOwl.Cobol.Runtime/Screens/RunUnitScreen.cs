// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// A run unit's use of its terminal's screen (docs/rearchitecture/DESIGN-screen-facility.md section 4.2). The screen and the screen
/// mode belong to the terminal (<see cref="TerminalSession"/>); the run unit joins its terminal's session at its first screen
/// statement and leaves it when it ends. A program with no screen statement joins nothing and never asks its terminal for
/// anything.
/// </summary>
internal sealed class RunUnitScreen
{
    private readonly RunUnit _runUnit;
    private TerminalSession? _session;

    public RunUnitScreen(RunUnit runUnit) => _runUnit = runUnit;

    /// <summary>The run unit has joined its terminal's session, and owes the leaving.</summary>
    public bool UsesTerminal => _session is not null;

    /// <summary>The screen and the terminal at the start of a screen statement (<see cref="TerminalSession.Begin"/>). A run unit
    /// whose host gave it another terminal since its last statement leaves the session of the one and joins that of the other,
    /// whose screen it then draws on.</summary>
    public bool Begin(out VirtualScreen screen, out ITerminal terminal)
    {
        terminal = _runUnit.Terminal;
        if (!ReferenceEquals(_session?.Terminal, terminal))
        {
            Leave();
            _session = TerminalSession.Join(terminal);
            _runUnit.NoteTerminalUse();
        }
        return _session.Begin(out screen);
    }

    /// <summary>The device failed during a statement of this run unit (<see cref="TerminalSession.DeviceFailed"/>).</summary>
    public void DeviceFailed() => _session?.DeviceFailed();

    /// <summary>Leave the terminal's session. Idempotent.</summary>
    public void Leave()
    {
        TerminalSession? session = _session;
        _session = null;
        session?.Leave();
    }
}
