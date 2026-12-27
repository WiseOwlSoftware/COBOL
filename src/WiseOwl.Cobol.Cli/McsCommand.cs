// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Globalization;
using WiseOwl.Cobol.Runtime.Communication;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// The operator's commands for the message control system of the communication facility, <c>cobol mcs status</c> and <c>cobol mcs reset</c>
/// (docs/rearchitecture/DESIGN-communication-facility.md section 6). <see cref="McsOperator"/> does the work; this class is their command tree, their text and their
/// exit statuses.
/// </summary>
internal static class McsCommand
{
    /// <summary>The verb, chosen by the first word (<see cref="Program.Parse"/>).</summary>
    internal const string Name = "mcs";

    /// <summary>The exit status when the MCS directory does not exist: POSIX sysexits EX_NOINPUT, as a source file that is not found.</summary>
    internal const int NoDirectoryExitCode = 66;

    /// <summary>The exit status when the host refuses the store's file or cannot lock it: POSIX sysexits EX_IOERR.</summary>
    internal const int StoreRefusedExitCode = 74;

    /// <summary>The exit status of a reset that changed nothing because a run unit has the MCS open: POSIX sysexits EX_TEMPFAIL, try again later.</summary>
    internal const int InUseExitCode = 75;

    private const string Description = "Show or empty the message control system that a COBOL-85 or COBOL-2002 program's communication statements use.";

    /// <summary>The verb's own command tree (see <see cref="Program.Parse"/>).</summary>
    internal static RootCommand BuildParser(TextWriter? output = null, TextWriter? error = null)
    {
        var mcs = new Command(Name, Description)
        {
            Verb("status", "Print what the message control system holds: its queues, sources, destinations and terminals, its devices, and the RECEIVE statements that wait.", Status),
            Verb("reset", "Empty the store, so that the next program starts from mcs.json again. Refused while a program has it open. The devices' .out files are kept.", Reset),
        };
        var root = new RootCommand(Description);
        root.Subcommands.Add(mcs);
        return root;

        Command Verb(string name, string description, Func<string?, TextWriter, TextWriter, int> action)
        {
            var directoryOption = new Option<string?>("--mcs")
            {
                Description = "The directory of mcs.json and mcs.store (default: the variable WISEOWL_COBOL_MCS, else the current directory).",
                HelpName = "DIR",
            };
            var verb = new Command(name, description) { directoryOption };
            verb.SetAction(parse => action(parse.GetValue(directoryOption), output ?? Console.Out, error ?? Console.Error));
            return verb;
        }
    }

    private static int Status(string? directory, TextWriter output, TextWriter error)
    {
        var status = McsOperator.Status(directory);
        if (NoDirectory(status.Directory, error) is { } missing) return missing;
        Print(status, output);
        return status.Store is McsStoreState.Refused or McsStoreState.LocksUnavailable ? StoreRefusedExitCode : 0;
    }

    private static int Reset(string? directory, TextWriter output, TextWriter error)
    {
        var result = McsOperator.Reset(directory);
        if (NoDirectory(result.Directory, error) is { } missing) return missing;
        switch (result.Outcome)
        {
            case McsResetOutcome.Reset:
                output.WriteLine($"The store of {result.Directory} is empty; the next program that uses it starts from mcs.json.");
                if (result.BellsRemoved > 0) output.WriteLine($"{Count(result.BellsRemoved, "leftover socket")} deleted.");
                return 0;
            case McsResetOutcome.NoStore:
                output.WriteLine($"{result.Directory} has no mcs.store, so there is nothing to reset.");
                return 0;
            case McsResetOutcome.InUse:
                error.WriteLine($"cobol: a program has the message control system of {result.Directory} open; nothing was changed. Reset it when no program uses it.");
                return InUseExitCode;
            case McsResetOutcome.LocksUnavailable:
                error.WriteLine($"cobol: this file system cannot lock {result.Directory}{Path.DirectorySeparatorChar}mcs.store, so whether a program has it open cannot be known; nothing was changed.");
                return StoreRefusedExitCode;
            default:
                error.WriteLine($"cobol: the store could not be reset: {result.Problem}");
                return StoreRefusedExitCode;
        }
    }

    private static int? NoDirectory(string directory, TextWriter error)
    {
        if (Directory.Exists(directory)) return null;
        error.WriteLine($"cobol: the MCS directory was not found: {directory}");
        return NoDirectoryExitCode;
    }

    private static void Print(McsStatus status, TextWriter output)
    {
        output.WriteLine($"MCS directory: {status.Directory}");
        output.WriteLine("Definitions:   " + status.Definitions switch
        {
            McsDefinitionsState.Absent => "no mcs.json, so every symbolic name is unknown (status 20 or 21)",
            McsDefinitionsState.Unusable => $"mcs.json cannot be used, so every statement answers status 91: {status.DefinitionsProblem}",
            _ when status.Store is not McsStoreState.Seeded => "mcs.json",
            _ when status.DefinitionsMatch => "mcs.json, as the store was seeded from it",
            _ => "mcs.json has changed since the store was seeded; the next program reads it in",
        });
        output.WriteLine("Store:         " + status.Store switch
        {
            McsStoreState.Absent => "no mcs.store; the first statement creates it",
            McsStoreState.Unseeded => "empty; the next statement fills it from mcs.json",
            McsStoreState.Seeded => $"identity {status.Identity}, seeded from the mcs.json with SHA-256 {status.DefinitionsHash}",
            McsStoreState.LocksUnavailable => "this file system cannot lock mcs.store, so every statement answers status 92",
            _ => $"mcs.store cannot be read, so every statement answers status 92: {status.StoreProblem}",
        });
        output.WriteLine($"Locks:         {status.LockHost}{(status.Store is McsStoreState.LocksUnavailable ? ", not available here" : "")}");
        if (status.Store is not McsStoreState.Seeded) return;

        Section("Queues", McsEndpointKind.Queue, m => ", " + Count(m, "message"));
        Section("Sources", McsEndpointKind.Source, _ => "");
        Section("Destinations", McsEndpointKind.Destination, m => m == 0 ? "" : $", {Count(m, "message")} held");
        Section("Terminals", McsEndpointKind.Terminal, _ => "");
        Rows("Devices", status.Devices.Select(d => (d.Name + ".out", $"{Count(d.CommittedLength, "byte")} committed, " + d.FileLength switch
        {
            null => "no file",
            { } length when length == d.CommittedLength => "the whole file",
            { } length => $"the file has {length.ToString(CultureInfo.InvariantCulture)}",
        })));
        Rows("Waiting RECEIVE statements", status.Waits.Select(w => ($"{(w.Kind is McsEndpointKind.Queue ? "queue" : "terminal")} {w.Name}",
            $"run unit {w.RunId}, stamp {w.Stamp.ToString(CultureInfo.InvariantCulture)}, bell {w.BellPath}{(w.BellExists ? "" : " (no such file)")}")));
        output.WriteLine();
        output.WriteLine($"Waits ended by the backstop interval: {status.BackstopFires}, of which {status.BackstopFinds} found a message whose ring was lost");
        output.WriteLine($"Run units that could make no bell: {status.BellUnavailable}");

        void Section(string title, McsEndpointKind kind, Func<ulong, string> messages) =>
            Rows(title, status.Endpoints.Where(e => e.Kind == kind).Select(e => (e.Name, (e.Enabled ? "enabled" : "disabled") + messages(e.Messages ?? 0))));

        void Rows(string title, IEnumerable<(string Name, string Text)> rows)
        {
            var all = rows.ToList();
            if (all.Count == 0) return;
            output.WriteLine();
            output.WriteLine(title);
            int width = all.Max(r => r.Name.Length);
            foreach (var (name, text) in all) output.WriteLine($"  {name.PadRight(width)}  {text}");
        }
    }

    private static string Count<T>(T count, string noun) where T : IFormattable =>
        count.ToString(null, CultureInfo.InvariantCulture) is var text && text == "1" ? $"1 {noun}" : $"{text} {noun}s";
}
