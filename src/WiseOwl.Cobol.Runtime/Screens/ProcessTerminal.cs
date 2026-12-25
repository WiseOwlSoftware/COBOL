// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The terminal of a run unit that is the process (docs/rearchitecture/DESIGN-screen-facility.md section 5.2). The process's
/// console belongs to the entry that is the process, by the rule <see cref="IO.StandardStreams"/> states for its encoding, so
/// only that entry installs this terminal (<see cref="Install"/>); a run unit a host embeds keeps the terminal the host gave it.
/// The device is chosen and constructed at the first call of a member, which is the run unit's first screen statement: a program
/// with no screen statement constructs no terminal and reads no setting.
/// </summary>
internal sealed class ProcessTerminal : ITerminal
{
    private ITerminal? _device;

    private ITerminal Device => _device ??= Choose();

    /// <summary>Whether a screen statement has asked for the device.</summary>
    internal bool HasDevice => _device is not null;

    /// <summary>Give <paramref name="runUnit"/> the process's terminal, unless a host or a test has assigned it one.</summary>
    internal static void Install(RunUnit runUnit)
    {
        if (runUnit.Terminal is NoTerminal) runUnit.Terminal = new ProcessTerminal();
    }

    /// <summary>The device of section 5.2's table for this process and its settings.</summary>
    private static ITerminal Choose()
    {
        TerminalSize size = TerminalSettings.Size();
        return TerminalSettings.Choice() switch
        {
            TerminalChoice.None => new StreamTerminal(null, null, size),
            TerminalChoice.Vt => new StreamTerminal(LineEndReader.OfStandardInput(), Console.Out, size, !TerminalSettings.Monochrome()),
            _ => Console.IsOutputRedirected ? new StreamTerminal(LineEndReader.OfStandardInput(), null, size) : new ConsoleTerminal(),
        };
    }

    /// <inheritdoc/>
    public TerminalSize Size => Device.Size;

    /// <inheritdoc/>
    public bool HasKeyboard => Device.HasKeyboard;

    /// <inheritdoc/>
    public void EnterScreenMode(VirtualScreen screen) => Device.EnterScreenMode(screen);

    /// <inheritdoc/>
    public void Present(VirtualScreen screen) => Device.Present(screen);

    /// <inheritdoc/>
    public TerminalKey? ReadKey() => Device.ReadKey();

    /// <summary>Sound the device's bell. The screen dump counts the audio tones the process's terminal was asked for.</summary>
    public void Bell()
    {
        ScreenDump.Bell();
        Device.Bell();
    }

    /// <summary>A program that never entered screen mode has no device to leave.</summary>
    public void LeaveScreenMode() => _device?.LeaveScreenMode();
}
