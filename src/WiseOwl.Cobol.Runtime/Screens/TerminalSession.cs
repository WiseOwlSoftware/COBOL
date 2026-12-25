// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The screen of one terminal and its screen mode (docs/rearchitecture/DESIGN-screen-facility.md section 4.2). The screen belongs
/// to the terminal, not to a run unit: every run unit that has the same <see cref="ITerminal"/> object draws on the one
/// <see cref="VirtualScreen"/>, which is what the operator sees. A run unit joins at its first screen statement and leaves when it
/// ends. The first to join begins with a new screen, and the terminal is taken out of screen mode when the last one leaves, so the
/// end of a nested run unit takes nothing from the run unit that started it.
/// </summary>
/// <remarks>
/// A terminal therefore sees one <see cref="ITerminal.EnterScreenMode"/> and one <see cref="ITerminal.LeaveScreenMode"/> for a
/// session, and the same screen in every call between them. Run units that share a terminal take turns at it (a nested run unit
/// runs while the outer one waits): the count is guarded, the screen is not.
/// </remarks>
internal sealed class TerminalSession
{
    // By the terminal object's identity, for as long as the terminal lives.
    private static readonly ConditionalWeakTable<ITerminal, TerminalSession> Sessions = new();

    private readonly Lock _gate = new();
    private VirtualScreen? _screen;
    private int _runUnits;
    private bool _entered;

    private TerminalSession(ITerminal terminal) => Terminal = terminal;

    /// <summary>The terminal.</summary>
    public ITerminal Terminal { get; }

    /// <summary>The session of <paramref name="terminal"/>, with one more run unit using it.</summary>
    public static TerminalSession Join(ITerminal terminal)
    {
        TerminalSession session = Sessions.GetValue(terminal, static terminal => new TerminalSession(terminal));
        lock (session._gate) session._runUnits++;
        return session;
    }

    /// <summary>The screen at the start of a screen statement of a run unit that joined: of the terminal's size now, which fixes
    /// the statement's placement (rows I12 and U10), with the terminal in screen mode. False when the terminal could not be put in
    /// screen mode (row I7): the statement then draws on the screen and nothing is shown, and the next statement asks the
    /// terminal again. A terminal that enters screen mode shows nothing of the screen yet, so every cell of the screen is
    /// changed then: after a device failure the session enters again with the screen it has, and the whole of it is shown.</summary>
    public bool Begin(out VirtualScreen screen)
    {
        lock (_gate)
        {
            TerminalSize size = Terminal.Size;
            screen = _screen ??= new VirtualScreen(size);
            screen.Resize(size);
            if (_entered) return true;
            screen.Invalidate();
            try
            {
                Terminal.EnterScreenMode(screen);
            }
            catch (IOException)
            {
                return false;
            }
            _entered = true;
            return true;
        }
    }

    /// <summary>The device failed while a statement used it (row I7). The terminal is taken out of screen mode, which gives a
    /// console its modes and its streams back, and the next screen statement asks it to enter again. A device that failed may
    /// fail at leaving as well: the statement has reported the failure already.</summary>
    public void DeviceFailed()
    {
        lock (_gate)
        {
            if (!_entered) return;
            _entered = false;
            try
            {
                Terminal.LeaveScreenMode();
            }
            catch (IOException)
            {
            }
        }
    }

    /// <summary>A run unit that joined has ended. The last one takes the terminal out of screen mode, and the screen ends with it:
    /// the next run unit to join begins with a new one.</summary>
    public void Leave()
    {
        lock (_gate)
        {
            if (--_runUnits > 0) return;
            _screen = null;
            if (!_entered) return;
            _entered = false;
            Terminal.LeaveScreenMode();
        }
    }
}
