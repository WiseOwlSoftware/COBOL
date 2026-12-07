// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE I-O STATUS TRACE (kb/Work PB6883): an implementor facility that records, for a run unit, each I-O status a file
/// connector is told and what the run unit does next, so a reader can tell whether a program goes on past a critical status.
/// §1985:IX.1.3.4 (and §1985:VII.1.3.5, §1985:VIII.1.3.4): "If the value of the I-O status for an input-output operation
/// indicates such an error condition, the implementor determines what action is taken after the execution of any applicable USE
/// AFTER STANDARD EXCEPTION procedure" (Annex C item 43); the conformance suite uses the trace to keep every test that
/// depends on that determination out of the portable suites (<c>conformance-suite/harness/status_reads.py</c>).
/// <para>Off unless <see cref="Variable"/> names a file; then each event is one tab-separated line appended to it:
/// <c>status</c> (file, the status the PROGRAM is told, 1 when <see cref="ExceptionCatalog.IsFatalIoStatus"/> calls it
/// critical, the USE-procedure depth), <c>leave</c> (a USE procedure ended; the depth left), <c>resume</c> (a RESUME statement executes; the depth), <c>stop</c> (STOP RUN, or a main
/// program's GOBACK, begins; the depth it begins at) and <c>end</c> (the run unit terminates; the depth). A trace that cannot
/// be written stops the run (the IOException), never a silent gap.</para>
/// </summary>
internal static class IoStatusTrace
{
    /// <summary>The environment variable naming the trace file (registered in <see cref="RuntimeConfig"/>).</summary>
    internal const string Variable = "WISEOWL_COBOL_IO_TRACE";

    private static readonly string? Path = Environment.GetEnvironmentVariable(Variable) is { Length: > 0 } p ? p : null;

    /// <summary>An I-O status was assigned to a connector (the <c>FileConnector.Status</c> setter, the one assignment path).</summary>
    internal static void Status(FileConnector connector)
    {
        if (Path is null) return;
        string told = connector.ProgramStatus;
        Write($"status\t{connector.HostPath}\t{told}\t{(ExceptionCatalog.IsFatalIoStatus(told) ? 1 : 0)}\t{Depth()}");
    }

    /// <summary>A USE procedure ended (by falling off its end, EXIT PROGRAM, GOBACK or any unwinding): <paramref name="depthLeft"/> are still running.</summary>
    internal static void Leave(int depthLeft)
    {
        if (Path is null) return;
        Write($"leave\t{depthLeft}");
    }

    /// <summary>A RESUME statement is executed (§2023:14.9.33.4 GR2, GR3: the transfer of control it defines); returns <paramref name="targetPc"/> unchanged.</summary>
    internal static int Resume(int targetPc)
    {
        if (Path is not null) Write($"resume\t{Depth()}");
        return targetPc;
    }

    /// <summary>STOP RUN, or a main program's GOBACK, begins.</summary>
    internal static void Stop()
    {
        if (Path is null) return;
        Write($"stop\t{Depth()}");
    }

    /// <summary>The run unit terminates (normally or not).</summary>
    internal static void End(ExceptionEngine exceptions)
    {
        if (Path is null) return;
        Write($"end\t{exceptions.DeclarativeDepth}");
    }

    private static int Depth() => RunUnit.Current.Exceptions.DeclarativeDepth;

    private static void Write(string line) => File.AppendAllText(Path!, line + "\n");
}
