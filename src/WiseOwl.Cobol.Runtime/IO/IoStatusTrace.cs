// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The I-O status trace: an implementor facility that records, for a run unit, each I-O status a file
/// connector is told and what the run unit does next, so a reader can tell whether a program goes on past a critical status.
/// §1985:IX.1.3.4 (and §1985:VII.1.3.5, §1985:VIII.1.3.4): "If the value of the I-O status for an input-output operation
/// indicates such an error condition, the implementor determines what action is taken after the execution of any applicable USE
/// AFTER STANDARD EXCEPTION procedure" (Annex C item 43); the conformance suite uses the trace to keep every test that
/// depends on that determination out of the portable suites (<c>conformance-suite/harness/status_reads.py</c>).
/// <para>Off unless <see cref="Variable"/> names a file; then each event is one tab-separated line appended to it:
/// <c>status</c> (file, the status the program is told, 1 when what the run unit does
/// next is the implementor's, <see cref="LeavesTheNextActionToTheImplementor"/>, the USE-procedure depth), <c>enter</c> (a declarative begins: the depth it runs at, and the file whose I-O status
/// selected it, or <c>-</c>; <see cref="CobolFile.UseSelected"/>), <c>leave</c> (a USE procedure ended; the depth left), <c>resume</c>
/// (a RESUME statement executes; the depth), <c>display</c> (the run unit writes to its redirected standard output,
/// <see cref="Follow"/>), <c>stop</c> (STOP RUN, or a main program's GOBACK, begins; the depth it begins at) and
/// <c>end</c> (the run unit terminates; the depth). The file on <c>enter</c> is what ties a declarative to the status it applies to:
/// without it a later, unrelated
/// declarative (an EC-SIZE one, another file's, one entered after its own was declined) would read as the procedure the status
/// invoked. A
/// trace that cannot be opened or written stops the run (<see cref="Sink.Write"/>), or is reported when the run is ending already, never a silent gap.</para>
/// </summary>
internal static class IoStatusTrace
{
    /// <summary>The environment variable naming the trace file (registered in <see cref="RuntimeConfig"/>).</summary>
    internal const string Variable = "WISEOWL_COBOL_IO_TRACE";

    /// <summary>The trace of this process, or null when <see cref="Variable"/> is unset or empty: one sink, so every run unit
    /// and thread of the process appends through one <see cref="SharedAppendLog"/> and its one lock.</summary>
    private static readonly Sink? Trace = Environment.GetEnvironmentVariable(Variable) is { Length: > 0 } p ? new Sink(p) : null;

    /// <summary>Whether this process traces (a caller with work to do before an event asks first).</summary>
    internal static bool On => Trace is not null;

    /// <summary>A USE procedure was selected for <paramref name="connector"/>'s I-O status; the invocation that follows runs inside
    /// the returned scope. The selection is run-unit state (<see cref="DeclarativeActivations.SelectedBy"/>), set for the length of the
    /// invocation and taken by the declarative's own start (<see cref="DeclarativeActivations.EnterDeclarative"/>), so a procedure the
    /// invoker declines to run (§2023:14.9.49.4 GR2: it is already active) names nothing, and a later, unrelated declarative cannot be
    /// read as the one the status selected.</summary>
    internal static UseSelection Select(FileConnector connector)
    {
        RunUnit.Current.Exceptions.Declaratives.SelectedBy = connector.HostPath;
        return new UseSelection(true);
    }

    /// <summary>The invocation <see cref="Select"/> began has ended, whether the procedure ran or was declined.</summary>
    internal static void EndSelection() => RunUnit.Current.Exceptions.Declaratives.SelectedBy = null;

    /// <summary>A declarative began executing: <paramref name="depth"/> are now running, it among them; <paramref name="selectedBy"/>
    /// is the file whose I-O status selected it, or null when no I-O status did (an EC declarative raised by another statement).</summary>
    internal static void Enter(int depth, string? selectedBy)
    {
        if (Trace is null) return;
        Write($"enter\t{depth}\t{selectedBy ?? "-"}");
    }

    /// <summary>An I-O status was assigned to a connector (the <c>FileConnector.Status</c> setter, the one assignment path).</summary>
    internal static void Status(FileConnector connector)
    {
        if (Trace is null) return;
        string told = connector.ProgramStatus;
        Write($"status\t{connector.HostPath}\t{told}\t{(LeavesTheNextActionToTheImplementor(told) ? 1 : 0)}\t{Depth()}");
    }

    /// <summary>Whether <paramref name="told"/> is a critical status whose next action the implementor determines. Every critical
    /// status (<see cref="ExceptionCatalog.IsFatalIoStatus"/>) is one but '9B' (<see cref="FileStatusCode.OperandCondition"/>), which
    /// reports an exception condition that an operand of the statement set: the processing of that condition comes next, and the
    /// standard states it (§2023:14.6.13.1.3 GR5: "the execution of the run unit is terminated abnormally").</summary>
    internal static bool LeavesTheNextActionToTheImplementor(string told) =>
        told != FileStatusCode.OperandCondition && ExceptionCatalog.IsFatalIoStatus(told);

    /// <summary>A USE procedure ended (by falling off its end, EXIT PROGRAM, GOBACK or any unwinding): <paramref name="depthLeft"/> are still running.</summary>
    internal static void Leave(int depthLeft)
    {
        if (Trace is null) return;
        Write($"leave\t{depthLeft}");
    }

    /// <summary>A RESUME statement is executed (§2023:14.9.33.4 GR2, GR3: the transfer of control it defines); returns <paramref name="targetPc"/> unchanged.</summary>
    internal static int Resume(int targetPc)
    {
        if (Trace is not null) Write($"resume\t{Depth()}");
        return targetPc;
    }

    /// <summary>The process's standard output <paramref name="output"/>, each write to it an event of the trace; the stream itself
    /// when nothing is traced. A reader of the trace so knows whether anything was shown between two other events.</summary>
    internal static Stream Follow(Stream output) => Trace is null ? output : new Followed(output, Trace);

    /// <summary>STOP RUN, or a main program's GOBACK, begins.</summary>
    internal static void Stop()
    {
        if (Trace is null) return;
        WriteOfTheEnd($"stop\t{Depth()}");
    }

    /// <summary>The run unit terminates (normally or not).</summary>
    internal static void End(ExceptionEngine exceptions)
    {
        if (Trace is null) return;
        WriteOfTheEnd($"end\t{exceptions.Declaratives.Depth}");
    }

    /// <summary>A standard output each write to which is a <c>display</c> event of <paramref name="trace"/>.</summary>
    internal sealed class Followed(Stream output, Sink trace) : Stream
    {
        public override bool CanRead => false;
        public override bool CanSeek => false;
        public override bool CanWrite => true;
        public override long Length => throw new NotSupportedException();
        public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }

        public override void Write(byte[] buffer, int offset, int count) => Write(buffer.AsSpan(offset, count));

        public override void Write(ReadOnlySpan<byte> buffer)
        {
            trace.Write("display");
            output.Write(buffer);
        }

        public override void Flush() => output.Flush();
        public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();

        protected override void Dispose(bool disposing)
        {
            if (disposing) output.Dispose();
            base.Dispose(disposing);
        }
    }

    private static int Depth() => RunUnit.Current.Exceptions.Declaratives.Depth;

    /// <summary>Writes one event of the run unit's end. The run unit is ending already, as its STOP RUN or its error says, and a failure to write the event changes no ending: it
    /// is reported, and the run unit terminates in error unless its terminating statement said how it ends.</summary>
    private static void WriteOfTheEnd(string line)
    {
        try { Write(line); }
        catch (CobolImplementorFatalException failure) { RunUnit.Current.ReportFailedEnd(failure); }
    }

    /// <summary>Writes one event. The first that cannot be written ends the run unit (<see cref="Sink"/>); the events of its end, an implicit CLOSE's status among them, are
    /// then not written, so that every file is closed and the one failure is reported.</summary>
    private static void Write(string line)
    {
        if (RunUnit.TryCurrent is { TraceLost: true }) return;
        try { Trace!.Write(line); }
        catch (CobolImplementorFatalException)
        {
            if (RunUnit.TryCurrent is { } run) run.TraceLost = true;
            throw;
        }
    }

    /// <summary>One trace file, and what its failure is. The trace is an implementor diagnostic, no COBOL file connector, so it
    /// is written through the runtime's multi-writer log (<see cref="SharedAppendLog"/>: opened once, at the first event, shared
    /// with every other reader and writer of the path, each line positioned at the end and written whole under one lock),
    /// never through <c>HostFile</c>, the opener of a connector's paths.
    /// <para>It must not change what the run does. Its events are written in the middle of I-O statements (the
    /// <c>FileConnector.Status</c> setter), where a connector reads an <see cref="IOException"/> as its own host's failure and
    /// turns it into an I-O status: a trace that let one escape would change the status the program is told. So a log that
    /// cannot be opened or written is a <see cref="CobolImplementorFatalException"/>, which raises no exception condition and
    /// which no connector catches: the run stops at its activation boundary, naming the variable and the path, and the reading
    /// of a trace that ends early is "the run never reached the run unit's end" (<c>critical_status.py</c>), never a verdict.
    /// A failure to open is kept and is every later event's failure too (<see cref="Lazy{T}"/> caches it).</para></summary>
    internal sealed class Sink(string path) : IDisposable
    {
        private readonly Lazy<SharedAppendLog> _log = new(() => SharedAppendLog.Open(path), LazyThreadSafetyMode.ExecutionAndPublication);

        /// <summary>Appends <paramref name="line"/> and its newline, whole.</summary>
        internal void Write(string line)
        {
            try { _log.Value.Write(Encoding.UTF8.GetBytes(line + "\n")); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                throw new CobolImplementorFatalException($"{Variable}='{path}': the I-O status trace cannot be written: {e.Message}");
            }
        }

        /// <summary>Closes the log, if it was opened. The process's own sink is never disposed (it lives as long as the
        /// process, and every line is flushed as it is written); a test's is.</summary>
        public void Dispose()
        {
            if (_log.IsValueCreated) _log.Value.Dispose();
        }
    }
}

/// <summary>The scope of one invocation of a USE procedure an I-O status selected (<see cref="CobolFile.UseSelected"/>; the I-O status
/// trace): on its end the selection is gone, whether the procedure ran or was declined. The default value (the trace is
/// off) does nothing.</summary>
[GeneratedCodeCallable]
public readonly struct UseSelection
{
    private readonly bool _active;

    internal UseSelection(bool active) => _active = active;

    /// <summary>Ends the invocation (the generated hook calls it in a <c>finally</c>: no interface dispatch, so the generated code
    /// references only catalogued runtime members).</summary>
    [GeneratedCodeCallable]
    public void End()
    {
        if (_active) IoStatusTrace.EndSelection();
    }
}
