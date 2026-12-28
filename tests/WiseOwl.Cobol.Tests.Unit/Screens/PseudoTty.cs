// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Runtime.Versioning;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// A program in a Linux pty, which the <c>script</c> command of util-linux makes: the test writes the keys to
/// <c>script</c>'s standard input and reads from its standard output the bytes the program wrote to the terminal. The pty
/// starts with no size, so the shell inside it gives it one (<c>stty rows cols</c>), says the pty's name (<c>tty</c>), by
/// which <see cref="ResizeDevice"/> resizes it from outside, and then runs the program with <c>TERM=xterm-256color</c> and
/// without the <c>NO_COLOR</c> of the test's environment. When the program ends and leaves the pty without its echo or its line
/// editing, the shell writes a line about it (<see cref="LeftWithoutLineMode"/>) before its last one.
/// </summary>
[SupportedOSPlatform("linux")]
internal sealed partial class PseudoTty : PseudoTerminal
{
    private readonly ChildTree _tree;
    private readonly Task _reader;

    public PseudoTty(string assembly, string arguments, TerminalSize size, string? standardInput) : base(size)
    {
        string program = $"env -u NO_COLOR TERM=xterm-256color dotnet {Quoted(assembly)} {arguments}";
        if (standardInput is not null) program += " < " + Quoted(standardInput);
        string shell = string.Create(CultureInfo.InvariantCulture,
            $"stty rows {size.Lines} cols {size.Columns}; echo \"PTY $(tty).\"; {program}; ended=$?; ") +
            // What a program must have given back when it ends: a pty without echo or line editing has a line that says so.
            $"left=$(stty -a | grep -ow -e -echo -e -icanon); [ -z \"$left\" ] || echo \"{LeftWithoutLineMode}\" $left; echo \"PROGRAM ENDED $ended\"";
        var start = new ProcessStartInfo("script")
        {
            RedirectStandardInput = true,
            RedirectStandardOutput = true,
            UseShellExecute = false,
        };
        start.ArgumentList.Add("-qfec");
        start.ArgumentList.Add(shell);
        start.ArgumentList.Add("/dev/null");
        _tree = ChildTree.Start(start);
        _reader = StreamPump.Run(Read, "pty output");
    }

    private static string Quoted(string path) => "'" + path.Replace("'", "'\\''", StringComparison.Ordinal) + "'";

    private void Read()
    {
        byte[] block = new byte[4096];
        try
        {
            Stream output = _tree.Root.StandardOutput.BaseStream;
            int read;
            while ((read = output.Read(block, 0, block.Length)) > 0) Receive(block.AsSpan(0, read));
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException)
        {
            // The pty closed, or the terminal was disposed under the read: there is no more output.
        }
    }

    /// <inheritdoc/>
    public override void Send(string keys)
    {
        Stream keyboard = _tree.Root.StandardInput.BaseStream;
        keyboard.Write(Encoding.UTF8.GetBytes(keys));
        keyboard.Flush();
    }

    /// <summary>Control and C: the character the terminal's line discipline makes the interrupt signal of the foreground.</summary>
    public override void Interrupt() => Send("\u0003");

    /// <inheritdoc/>
    public override bool WaitForExit() => _tree.Root.WaitForExit(ObservationBudget.UnitMs);

    /// <summary>The start of the line the shell writes when the program left the pty without echo or line editing.</summary>
    public const string LeftWithoutLineMode = "TERMINAL LEFT WITH";

    /// <summary>Send the program a signal from outside, as <c>kill</c> does: the process in this pty that is <c>dotnet</c>.</summary>
    public void Signal(string signal) => RunOutside("pkill", "-" + signal, "-t", NameOfDevice()["/dev/".Length..], "-x", "dotnet");

    /// <summary>Give the pty another size from outside, as a terminal window that is resized does: the foreground of the pty
    /// gets the signal of a changed window.</summary>
    protected override void ResizeDevice(TerminalSize size) => RunOutside("stty", "-F", NameOfDevice(),
        "rows", size.Lines.ToString(CultureInfo.InvariantCulture), "cols", size.Columns.ToString(CultureInfo.InvariantCulture));

    private string NameOfDevice()
    {
        string? name = null;
        if (!WaitUntil(() => (name = NameOfPty().Match(Received) is { Success: true } match ? match.Groups[1].Value : null) is not null))
            throw new InvalidOperationException("the shell in the pty did not say the pty's name:\n" + Shown());
        return name!;
    }

    private static void RunOutside(string command, params string[] arguments)
    {
        ProcessObservation observed = ProcessObserver.ObserveOrThrow(new ProcessStartInfo(command, arguments) { UseShellExecute = false });
        if (observed.ExitCode != 0) throw new InvalidOperationException($"{command} {string.Join(' ', arguments)} ended with {observed.ExitCode}: {observed.Stderr}");
    }

    [GeneratedRegex(@"PTY (/dev/[a-z0-9/]+)\.")]
    private static partial Regex NameOfPty();

    /// <inheritdoc/>
    public override void Dispose()
    {
        using (SurvivingTree survivors = _tree.Kill(ProcessObserver.KillWaitMs))
        {
            if (!survivors.IsEmpty) HarnessLog.Record($"PTY  its tree was killed and {survivors} still ran {ProcessObserver.KillWaitMs} ms later");
        }
        _reader.Wait(ProcessObserver.KillWaitMs);
        _tree.Dispose();
    }
}
