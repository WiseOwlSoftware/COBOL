// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// Emits the OPEN (ISO §2023:14.9.27), CLOSE (§2023:14.9.6) and UNLOCK (§2023:14.9.47) statements, the implicit CLOSE of
/// a run unit's end, and the per-file statement scope a multi-file OPEN or CLOSE opens around each implicit statement.
/// One of the parts <see cref="SequentialIoEmitter"/> composes (DESIGN-architecture-review §8.3, kb/Work PB2326); the
/// post-status USE hook and the FILE STATUS store every verb shares stay there.
/// </summary>
internal sealed class OpenCloseEmitter(EmitContext ctx, EcEmitter ec, SequentialIoEmitter io)
{

    public void EmitOpen(BoundOpen o)
    {
        var w = ctx.Writer;
        foreach (var (file, mode, sharing, retry, tape, unsupported) in o.Files)
        {
            if (unsupported is { } u) { w.Line(LoudStmt(u)); continue; }
            // ⛔ PER FILE, NOT PER STATEMENT. §2023:14.9.27.4 GR20 makes a multi-group OPEN equal to one separate
            // OPEN statement per file-name, "each hav[ing] the same open mode specification, the
            // sharing-phrase, retry-phrase, and REWIND phrase as specified in the OPEN statement" — i.e. the
            // phrases of ITS OWN group (§2023:14.9.27.2 nests both inside the repeated group). A file whose group
            // carries neither phrase keeps the direct entry points, because the phrase-bearing facade REGISTERS
            // an unregistered connector's record-locking posture (§2023:9.1.15's undetermined implementor default)
            // for the rest of the run, and doing that for a phrase-less file would contradict GR23's "file
            // sharing is completely specified in the file control entry" (kb/Work PB316). Both arms are
            // arbitrated against §2023:14.9.27.4 Table 19 either way — that is not what distinguishes them
            // (kb/Work PB321).
            // ⛔ THE FILE IS "IN THE PROCESS OF BEING OPENED" IN THE STATEMENT'S MODE FOR ITS WHOLE EXECUTION, its USE procedure
            // included, and no longer (§1985:VII.4.6.4 GR5 b)–e), §2023:14.9.49.4 GR6 b)–e); kb/Work PB5200): see EmitOpenScope.
            using (EmitOpenScope(file, mode))
            {
                bool shared = sharing is not null || retry is not null;
                if (shared)
                {
                    string modeEnum = RuntimeApi.FileOpenModeExpr(mode);
                    var (retryKind, retryAmount) = io.RenderRetry(retry);
                    string shHas = sharing is not null ? "true" : "false";
                    string shVal = sharing is { } sm ? SequentialIoEmitter.RuntimeSharing(sm) : $"{RuntimeApi.Access.FileSharingAllOther}";
                    // ⛔ THE TAPE PHRASE TRAVELS ON BOTH ARMS. SHARING/RETRY and the per-file-name tape phrase are
                    // independent phrases of one general format (§2023:14.9.27.2), so an OPEN may carry both; a phrase
                    // honoured on only the plain arm would report '07' for `OPEN INPUT F WITH NO REWIND` and '00'
                    // for the same statement once a SHARING phrase was added — the two-arm dispatch this whole
                    // item is an instance of (kb/Work PB317), and the same hole swallowed REVERSED (kb/Work PB668).
                    w.Line($"{RuntimeApi.FileOpenShared(FileKeyExpr(file), $"{modeEnum}, {shHas}, {shVal}, {retryKind}, {retryAmount}, {RuntimeApi.OpenTapePhraseExpr(tape)}, {io.Registration.ExecutingElementArgs(file)}")};");
                }
                else
                {
                    w.Line($"{RuntimeApi.FileOpen(FileKeyExpr(file), mode, tape, io.Registration.ExecutingElementArgs(file))};");
                }
                io.EmitStoreFileStatus(file);
                io.EmitUseHook(file, "OPEN");   // a failed OPEN reaches a mode-scoped USE via the being-opened mode (GR6b)
            }
        }
    }

    /// <summary>⛔ THE ONE RENDERING OF AN OPEN STATEMENT'S BEING-OPENED SCOPE (kb/Work PB5200), shared by the explicit OPEN and the
    /// SORT/MERGE implicit opens (§2023:14.9.40.4 GR12a, GR15 a); §2023:14.9.24.4 GR7a, GR12 a)): <c>CobolFile.BeginOpen</c>, then
    /// a <c>try</c> holding the open, its status store and its USE hook, then <c>CobolFile.EndModeScope</c> in the <c>finally</c> — so a
    /// procedure that transfers control away, or a fatal status that ends the run unit, leaves no mode behind. Dispose it after the
    /// hook is emitted.</summary>
    internal IDisposable EmitOpenScope(FileModel file, BoundOpenMode mode) =>
        EmitStatementScope(file, RuntimeApi.FileBeginOpen(FileKeyExpr(file), mode));

    /// <summary>⛔ THE ONE CLOSE (kb/Work PB5261, PB5847): every CLOSE the program executes, written or implicit, is this
    /// sequence — the explicit CLOSE (<see cref="EmitClose"/>), the SORT/MERGE implicit closes (§2023:14.9.40.4 GR12c),
    /// GR15 c); §2023:14.9.24.4 GR7c, GR12 c)) and a program's own implicit CLOSE (<see cref="EmitImplicitClose"/>).
    /// <list type="number">
    /// <item>The CLOSE scope, the OPEN scope's twin: the file stays in the mode it was open in through the CLOSE's own USE
    /// procedure, then in none (§2023:14.9.49.4 GR6 b)–e)).</item>
    /// <item>The written form's runtime entry (Table 14, §2023:14.9.6.4 GR3).</item>
    /// <item>The I-O status store: "The execution of the CLOSE statement causes the value of the I-O status associated
    /// with file-name-1 to be updated" (§2023:14.9.6.4 GR4; §1985:VII.4.2.4 GR4), into the FILE STATUS item.</item>
    /// <item><paramref name="useProcedures"/>: the reach's own exception-procedure hook, or null where the rule that
    /// executes the CLOSE says that no USE procedure is executed (§2023:14.9.5.4 GR9; §1985:X.5.3.4 GR10).</item>
    /// </list>
    /// A step added to the CLOSE is added here, so no reach can drift from the others (CloseSequenceDriftTests).</summary>
    internal void EmitCloseStatement(FileModel file, BoundCloseKind kind, Action? useProcedures)
    {
        using (EmitStatementScope(file, RuntimeApi.FileBeginClose(FileKeyExpr(file))))
        {
            ctx.Writer.Line($"{RuntimeApi.FileClose(FileKeyExpr(file), kind)};");
            io.EmitStoreFileStatus(file);
            useProcedures?.Invoke();
        }
    }

    /// <summary>A program's IMPLICIT CLOSE of one of its internal files — the CANCEL's (§2023:14.9.5.4 GR9; §1985:X.5.3.4
    /// GR10), which an INITIAL program's return also executes (§2023:14.9.18.4 GR2; §1985:X.5.4.4 GR3): "an implicit CLOSE
    /// statement without any optional phrases", so the plain CLOSE of <see cref="EmitCloseStatement"/>, with the two
    /// differences the rule states and no others: it is executed only for a file "that is open" (a closed one is skipped,
    /// never given a '42' of its own; kb/Work PB154), and "Any USE procedures associated with any of these files are not
    /// executed" (so no hook). The I-O status IS stored: the FILE STATUS item can outlive the program (a GLOBAL item of its
    /// container, an EXTERNAL item), and before kb/Work PB5847 it kept the last statement's value (10 where 00 is due).
    /// "Executed for all such files, even when an error occurs": a close failure is the '30' FileConnector.Close maps it
    /// to (kb/Work PB140), so the caller's loop never stops.</summary>
    internal void EmitImplicitClose(FileModel file)
    {
        var w = ctx.Writer;
        using (w.Block($"if ({RuntimeApi.FileIsOpen(FileKeyExpr(file))})"))
        {
            // §2023:14.9.6.4 GR5 applies to the implicit CLOSE as to a written one: with an associated report ACTIVE the CLOSE is
            // completed and EC-REPORT-NOT-TERMINATED is set to exist. The active state is read before the close and the raise
            // waits for the CANCEL that executes it (ProgramTable.Cancel; kb/Work PB5685) — this compiled program has no statement
            // whose checking says whether the condition is checked.
            string? active = ActiveReportOf(file, $"__rptAct{ctx.Names.NextEc()}");
            EmitCloseStatement(file, BoundCloseKind.Normal, useProcedures: null);
            if (active is not null)
                w.Line($"if ({active}) {nameof(ProgramRegistry)}.{nameof(ProgramRegistry.NoteReportNotTerminated)}();   // §2023:14.9.6.4 GR5");
        }
    }

    /// <summary>The C# local, declared here, that holds whether any report of <paramref name="file"/> is ACTIVE (INITIATEd, not
    /// TERMINATEd) before its CLOSE (§2023:14.9.6.4 GR5); null when the file has no report.</summary>
    private string? ActiveReportOf(FileModel file, string local)
    {
        if (ctx.Data.Reports.Visible.Where(r => ReferenceEquals(r.File, file)).ToList() is not { Count: > 0 } reports) return null;
        ctx.Writer.Line($"bool {local} = {string.Join(" || ", reports.Select(r => $"{RuntimeApi.ReportEngine(r.CsIndex, ctx.Data.Reports.Depth(r))}.IsActive"))};   // read BEFORE the close (§2023:14.9.6.4 GR5)");
        return local;
    }

    private IDisposable EmitStatementScope(FileModel file, string begin)
    {
        var w = ctx.Writer;
        w.Line($"{begin};");
        var tryBlock = w.Block("try");
        return new OpenScope(tryBlock, w, RuntimeApi.FileEndModeScope(FileKeyExpr(file)));
    }

    private sealed class OpenScope(IDisposable tryBlock, CodeWriter w, string end) : IDisposable
    {
        public void Dispose()
        {
            tryBlock.Dispose();
            using (w.Block("finally")) w.Line($"{end};");
        }
    }

    // ⛔ THERE IS NO COMPILE-TIME LOCK-GOVERNANCE PREDICATE, AND THERE MUST NEVER BE ONE AGAIN (kb/Work PB683).
    // Whether a connector is open FOR FILE SHARING is a RUN-TIME fact: ISO §2023:9.1.15 — "The SHARING phrase on an
    // OPEN statement overrides the SHARING clause in the file control entry for establishing the sharing mode"
    // — so `OPEN INPUT SHARING WITH READ ONLY F` makes F a sharing participant whatever its SELECT says, and no
    // property of the file control entry or of the READ/WRITE/REWRITE/DELETE statement can see it. The emitter
    // used to guess it from (SHARING clause | LOCK MODE clause | the statement's own lock/RETRY/IGNORING
    // phrases) and routed every unphrased verb on such a connector to the UNGOVERNED entry, which reads a record
    // another connector has locked with '00' where §2023:14.9.30.4 GR9/GR10 b) require the record operation conflict
    // status '51' — and writing `RETRY 0 TIMES`, a behavioural no-op by §2023:14.7.9.3 GR4a, flipped the answer.
    // Every record verb now renders its GOVERNED runtime entry unconditionally; FileRegistry's
    // `_connectorShares` probe is the ONE place governance is decided, one layer below, where the OPEN's own
    // phrase has already been recorded. The ungoverned entries no longer exist to route to.

    public void EmitClose(BoundClose c)
    {
        var w = ctx.Writer;
        // §2023:14.9.6.4 GR10: a multi-file CLOSE is a series of IMPLICIT CLOSE statements, one per file-name-1, and a
        // RESUME NEXT STATEMENT out of one "resumes at the next implicit CLOSE statement, if any" — so each
        // iteration below is one whole statement, and anything it raises is raised at its END (kb/Work PB893).
        foreach (var (file, kind) in c.Files)
        {
            // §2023:14.9.6.4 GR5: closing a report file while any associated report is ACTIVE (INITIATEd, not
            // TERMINATEd): "the CLOSE statement for that file is completed and the EC-REPORT-NOT-TERMINATED
            // exception condition is set to exist" (nonfatal; kb/Work PB141). COMPLETED FIRST: the active state
            // is read before the close, the close and its GR4 status update run, and only then is the condition
            // raised — so a RESUME AT procedure-name (§2023:14.9.33.4 GR3) leaves the file closed, a declarative sees
            // the updated status, and a RESUME NEXT STATEMENT falls straight to the next implicit CLOSE. Raising
            // it before the close (the pre-PB893 shape) let a RESUME AT transfer out with the file still open.
            // The checking state is the statement's enabled set (StatementRaiseDeclarations.NodeKindRaises declares the name on BoundClose).
            string? active = ec.Enabled("EC-REPORT-NOT-TERMINATED") ? ActiveReportOf(file, $"__rptAct{ctx.Names.NextEc()}") : null;
            EmitCloseStatement(file, kind, useProcedures: () => io.EmitUseHook(file, "CLOSE"));
            if (active is not null)
                using (w.Block($"if ({active})"))
                {
                    // Nonfatal (Table 13) — -1/-2/-3 continue to the next implicit CLOSE (GR10).
                    ec.EmitConditionRaise("EC-REPORT-NOT-TERMINATED", "§2023:14.9.6.4 GR5 — after the CLOSE completed");
                }
        }
    }

    /// <summary>UNLOCK file [RECORD[S]] (ISO §2023:14.9.47, COBOL-2002): release the connector's record locks and set
    /// the I-O status (00, or 42 if not open). The two hooks let a USE declarative see the status like any I-O.</summary>
    public void EmitUnlock(BoundUnlock ul)
    {
        var w = ctx.Writer;
        w.Line($"{RuntimeApi.FileUnlock(FileKeyExpr(ul.File), ul.Records ? "true" : "false")};");
        io.EmitStoreFileStatus(ul.File);
        io.EmitUseHook(ul.File, "UNLOCK");
    }
}
