// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.Versioning;
using System.Text;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// A program in a Windows pseudoconsole (<see cref="PseudoConsoleChild"/>). The console host writes its own rendering of the
/// console's screen and not the bytes the program wrote, so the interpreted screen is what a window of that console shows.
/// <c>cmd.exe</c> runs the program, without the <c>NO_COLOR</c> and <c>TERM</c> of the test's environment, and says its exit
/// code after it.
/// </summary>
[SupportedOSPlatform("windows")]
internal sealed class PseudoConsole : PseudoTerminal
{
    /// <summary>The request of a console host for the keys of the Windows console (win32-input-mode): once it has made it, a key
    /// is sent as its record, and Control and C is no character.</summary>
    private const string AsksForKeyRecords = "\u001B[?9001h";

    private readonly PseudoConsoleChild _child;

    public PseudoConsole(string assembly, string arguments, TerminalSize size, string? standardInput) : base(size)
    {
        string program = $"dotnet \"{assembly}\" {arguments}";
        if (standardInput is not null) program += $" < \"{standardInput}\"";
        string commandLine = $"cmd.exe /d /v:on /s /c \"set NO_COLOR=&set TERM=&{program}&echo PROGRAM ENDED !errorlevel!\"";
        _child = new PseudoConsoleChild(commandLine, null, size.Columns, size.Lines, Receive);
    }

    /// <inheritdoc/>
    public override void Send(string keys) => _child.Send(Encoding.UTF8.GetBytes(keys));

    /// <summary>Control and C: its key record, key down and then key up, for a host that asked for records, and the character
    /// every other terminal sends for one that did not.</summary>
    public override void Interrupt() =>
        Send(Received.Contains(AsksForKeyRecords, StringComparison.Ordinal) ? "\u001B[67;46;3;1;8;1_\u001B[67;46;3;0;8;1_" : "\u0003");

    /// <inheritdoc/>
    public override bool HasExited => _child.Tree.Root.HasExited;

    /// <inheritdoc/>
    public override bool WaitForExit() => _child.Tree.Root.WaitForExit(ObservationBudget.UnitMs);

    /// <inheritdoc/>
    protected override void ResizeDevice(TerminalSize size) => _child.Resize(size.Columns, size.Lines);

    /// <inheritdoc/>
    public override void Dispose() => _child.Dispose();
}
