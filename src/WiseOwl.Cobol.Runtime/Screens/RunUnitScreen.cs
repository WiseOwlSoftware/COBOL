// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The one screen of a run unit (docs/rearchitecture/DESIGN-screen-facility.md section 4.1): every screen record of the run unit
/// draws on it. It exists from the run unit's first screen statement, which also puts the run unit's terminal in screen mode, and
/// the run unit's end takes the terminal out of it. A program with no screen statement creates no screen and never asks its
/// terminal for anything.
/// </summary>
internal sealed class RunUnitScreen
{
    private readonly RunUnit _runUnit;
    private VirtualScreen? _screen;
    private ITerminal? _entered;

    public RunUnitScreen(RunUnit runUnit) => _runUnit = runUnit;

    /// <summary>A terminal of this run unit is in screen mode.</summary>
    public bool InScreenMode => _entered is not null;

    /// <summary>The screen at the start of a screen statement: created at the first one, of the terminal's size now, which fixes
    /// the statement's placement (rows I12 and U10), with the run unit's terminal in screen mode. False when the terminal could
    /// not be put in screen mode (row I7, CRT status 9002): the screen is then kept and not shown.</summary>
    public bool Begin(out VirtualScreen screen, out ITerminal terminal)
    {
        terminal = _runUnit.Terminal;
        TerminalSize size = terminal.Size;
        screen = _screen ??= new VirtualScreen(size);
        screen.Resize(size);
        if (ReferenceEquals(_entered, terminal)) return true;
        Leave();
        try
        {
            terminal.EnterScreenMode(screen);
        }
        catch (IOException)
        {
            return false;
        }
        _entered = terminal;
        _runUnit.NoteScreenMode();
        return true;
    }

    /// <summary>Take the terminal out of screen mode. Idempotent.</summary>
    public void Leave()
    {
        ITerminal? entered = _entered;
        _entered = null;
        entered?.LeaveScreenMode();
    }
}
