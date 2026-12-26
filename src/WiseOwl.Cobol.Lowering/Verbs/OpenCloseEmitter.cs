// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// Emits the OPEN (ISO §2023:14.9.27), CLOSE (§2023:14.9.6) and UNLOCK (§2023:14.9.47) statements, the implicit CLOSE of
/// a run unit's end, and the per-file statement scope a multi-file OPEN or CLOSE opens around each implicit statement.
/// One of the parts <see cref="SequentialIoEmitter"/> composes (DESIGN-architecture-review §8.3); the
/// post-status USE hook and the FILE STATUS store every verb shares stay there.
/// </summary>
internal sealed class OpenCloseEmitter(EmitContext ctx, EcState ecState, ConditionRaiseEmitter raises, SequentialIoEmitter io)
{

    public ImmutableArray<EmitStmt> EmitOpen(BoundOpen o)
    {
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        var (b, self) = Nodes();
        using var family = b.Family(EmitFamily.FileInputOutput);
        foreach (var (file, mode, sharing, retry, tape, unsupported) in o.Files)
        {
            if (unsupported is { } u) { statements.Add(LoudStmt(b, u)); continue; }
            // ⛔ PER FILE, NOT PER STATEMENT. §2023:14.9.27.4 GR20 makes a multi-group OPEN equal to one separate
            // OPEN statement per file-name, "each hav[ing] the same open mode specification, the
            // sharing-phrase, retry-phrase, and REWIND phrase as specified in the OPEN statement" — i.e. the
            // phrases of ITS OWN group (§2023:14.9.27.2 nests both inside the repeated group). A file whose group
            // carries neither phrase keeps the direct entry points, because the phrase-bearing facade REGISTERS
            // an unregistered connector's record-locking posture (§2023:9.1.15's undetermined implementor default)
            // for the rest of the run, and doing that for a phrase-less file would contradict GR23's "file
            // sharing is completely specified in the file control entry". Both arms are
            // arbitrated against §2023:14.9.27.4 Table 19 either way — that is not what distinguishes them.
            //
            // ⛔ THE FILE IS "IN THE PROCESS OF BEING OPENED" IN THE STATEMENT'S MODE FOR ITS WHOLE EXECUTION, its USE procedure
            // included, and not beyond it (§1985:VII.4.6.4 GR5 b)–e), §2023:14.9.49.4 GR6 b)–e)): see EmitOpenScope, which places
            // the statement's run below inside the scope.
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            bool shared = sharing is not null || retry is not null;
            var key = UseTierEmitter.FileKey(b, file, self);
            var (assign, dynamic) = io.Registration.ExecutingAssignment(b, file);
            if (shared)
            {
                var (retryKind, retryAmount) = io.Retry(b, retry);
                // ⛔ THE TAPE PHRASE TRAVELS ON BOTH ARMS. SHARING/RETRY and the per-file-name tape phrase are
                // independent phrases of one general format (§2023:14.9.27.2), so an OPEN may carry both; a phrase
                // honoured on only the plain arm would report '07' for `OPEN INPUT F WITH NO REWIND` and '00'
                // for the same statement once a SHARING phrase was added — the two-arm dispatch this whole
                // item is an instance of, and the same hole swallowed REVERSED.
                var open = RuntimeRefs.CobolFile.OpenShared;
                body.Add(b.Do(b.Call(open, null, key, FileOperands.EnumArg(b, open, 1, mode), b.Constant(Flag, sharing is not null),
                    FileOperands.EnumArg(b, open, 3, sharing ?? FileSharing.AllOther), FileOperands.EnumArg(b, open, 4, retryKind),
                    retryAmount, FileOperands.EnumArg(b, open, 6, tape), assign, b.Constant(Flag, dynamic),
                    io.Registration.LinageArg(b, file))));
            }
            else
            {
                var page = io.Registration.LinageArg(b, file);
                if (tape is not OpenTapePhrase.None)
                {
                    var open = RuntimeRefs.CobolFile.OpenTape;
                    body.Add(b.Do(b.Call(open, null, key, FileOperands.EnumArg(b, open, 1, mode), FileOperands.EnumArg(b, open, 2, tape),
                        assign, b.Constant(Flag, dynamic), page)));
                }
                else
                {
                    var open = mode switch
                    {
                        FileOpenMode.Output => RuntimeRefs.CobolFile.OpenOutput,
                        FileOpenMode.Extend => RuntimeRefs.CobolFile.OpenExtend,
                        FileOpenMode.IO => RuntimeRefs.CobolFile.OpenIO,
                        _ => RuntimeRefs.CobolFile.OpenInput,
                    };
                    body.Add(b.Do(b.Call(open, null, key, assign, b.Constant(Flag, dynamic), page)));
                }
            }
            if (io.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
            body.AddRange(io.EmitUseHook(file, "OPEN", out _));   // a failed OPEN reaches a mode-scoped USE via the being-opened mode (GR6b)
            statements.AddRange(EmitOpenScope(file, mode, b.Block(body.ToImmutable())));
        }
        return statements.ToImmutable();
    }

    /// <summary>⛔ THE ONE RENDERING OF AN OPEN STATEMENT'S BEING-OPENED SCOPE, shared by the explicit OPEN and the
    /// SORT/MERGE implicit opens (§2023:14.9.40.4 GR12a, GR15 a); §2023:14.9.24.4 GR7a, GR12 a)): <c>CobolFile.BeginOpen</c>, then
    /// a <c>try</c> holding <paramref name="body"/> (the open, its status store and its USE hook), then <c>CobolFile.EndModeScope</c> in the
    /// <c>finally</c>, so a procedure that transfers control away, or a fatal status that ends the run unit, leaves no mode behind. The caller places
    /// the statements returned.</summary>
    internal ImmutableArray<EmitStmt> EmitOpenScope(FileModel file, FileOpenMode mode, EmitStmt body)
    {
        var (b, self) = Nodes();
        using var family = b.Family(EmitFamily.FileInputOutput);
        var begin = b.Call(RuntimeRefs.CobolFile.BeginOpen, null, UseTierEmitter.FileKey(b, file, self),
            FileOperands.EnumArg(b, RuntimeRefs.CobolFile.BeginOpen, 1, mode));
        return ModeScope(b, self, file, begin, [body]);
    }

    /// <summary>⛔ THE ONE CLOSE: every CLOSE the program executes, written or implicit, is this
    /// sequence — the explicit CLOSE (<see cref="EmitClose"/>), the SORT/MERGE implicit closes (§2023:14.9.40.4 GR12c),
    /// GR15 c); §2023:14.9.24.4 GR7c, GR12 c)) and a program's own implicit CLOSE (<see cref="EmitImplicitClose"/>).
    /// <list type="number">
    /// <item>The CLOSE scope, the OPEN scope's twin: the file stays in the mode it was open in through the CLOSE's own USE
    /// procedure, then in none (§2023:14.9.49.4 GR6 b)–e)).</item>
    /// <item>The written form's runtime entry (Table 14, §2023:14.9.6.4 GR3).</item>
    /// <item>The I-O status store: "The execution of the CLOSE statement causes the value of the I-O status associated
    /// with file-name-1 to be updated" (§2023:14.9.6.4 GR4; §1985:VII.4.2.4 GR4), into the FILE STATUS item.</item>
    /// <item><paramref name="useProcedures"/>: the reach's own exception-procedure hook, whose statements stand inside the
    /// scope; or null where the rule that executes the CLOSE says that no USE procedure is executed (§2023:14.9.5.4 GR9; §1985:X.5.3.4 GR10).</item>
    /// </list>
    /// The sequence is emit-tree nodes the caller places. A step added to the CLOSE is added here, so no reach can drift from the others.</summary>
    internal ImmutableArray<EmitStmt> EmitCloseStatement(FileModel file, BoundCloseKind kind, Func<ImmutableArray<EmitStmt>>? useProcedures)
    {
        var (b, self) = Nodes();
        using var family = b.Family(EmitFamily.FileInputOutput);
        var begin = b.Call(RuntimeRefs.CobolFile.BeginClose, null, UseTierEmitter.FileKey(b, file, self));
        // the written form's entry, one per Table 14 row plus WITH LOCK; the runtime resolves the row against the file's category (§2023:14.9.6.4 GR2)
        var entry = kind switch
        {
            BoundCloseKind.WithLock => RuntimeRefs.CobolFile.CloseWithLock,
            BoundCloseKind.ReelUnit => RuntimeRefs.CobolFile.CloseReelUnit,
            BoundCloseKind.ReelUnitForRemoval => RuntimeRefs.CobolFile.CloseReelUnitForRemoval,
            BoundCloseKind.NoRewind => RuntimeRefs.CobolFile.CloseNoRewind,
            BoundCloseKind.Normal => RuntimeRefs.CobolFile.Close,
            // ⛔ NOT a silent fall-through to the plain CLOSE: a written form with no entry here would emit a Table 14 row the program did not
            // write. Only an out-of-range cast reaches this.
            _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "a CLOSE form with no runtime entry"),
        };
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Do(b.Call(entry, null, UseTierEmitter.FileKey(b, file, self))));
        if (io.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        if (useProcedures is not null)
        {
            body.AddRange(useProcedures());
        }
        return ModeScope(b, self, file, begin, body.ToImmutable());
    }

    /// <summary>A program's IMPLICIT CLOSE of one of its internal files — the CANCEL's (§2023:14.9.5.4 GR9; §1985:X.5.3.4
    /// GR10), which an INITIAL program's return also executes (§2023:14.9.18.4 GR2; §1985:X.5.4.4 GR3): "an implicit CLOSE
    /// statement without any optional phrases", so the plain CLOSE of <see cref="EmitCloseStatement"/>, with the two
    /// differences the rule states and no others: it is executed only for a file "that is open" (a closed one is skipped,
    /// never given a '42' of its own), and "Any USE procedures associated with any of these files are not
    /// executed" (so no hook). The I-O status IS stored: the FILE STATUS item can outlive the program (a GLOBAL item of its
    /// container, an EXTERNAL item), and it takes the close's value rather than keeping the last statement's (10 where 00 is due).
    /// "Executed for all such files, even when an error occurs": a close failure is the '30' FileConnector.Close maps it
    /// to, so the caller's loop never stops. The statement is an emit-tree node the caller places.</summary>
    internal EmitStmt EmitImplicitClose(FileModel file)
    {
        var (b, self) = Nodes();
        using var family = b.Family(EmitFamily.FileInputOutput);
        var guarded = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.6.4 GR5 applies to the implicit CLOSE as to a written one: with an associated report ACTIVE the CLOSE is
        // completed and EC-REPORT-NOT-TERMINATED is set to exist. The active state is read before the close and the raise
        // waits for the CANCEL that executes it (ProgramTable.Cancel) — this compiled program has no statement
        // whose checking says whether the condition is checked.
        var active = ActiveReportOf(b, self, file);
        if (active is { } report) guarded.Add(report.Declaration);
        guarded.AddRange(EmitCloseStatement(file, BoundCloseKind.Normal, useProcedures: null));
        if (active is { } noted)
            guarded.Add(b.If(b.Load(b.LocalAt(noted.Active)), b.Block(b.Do(b.Call(RuntimeRefs.ProgramRegistry.NoteReportNotTerminated, null)))));
        return b.If(b.Call(RuntimeRefs.CobolFile.IsOpen, null, UseTierEmitter.FileKey(b, file, self)), b.Block(guarded.ToImmutable()));
    }

    /// <summary>The declaration of a local that holds whether any report of <paramref name="file"/> is ACTIVE (INITIATEd, not TERMINATEd) before its
    /// CLOSE (§2023:14.9.6.4 GR5), and the local; null when the file has no report.</summary>
    private (EmitStmt Declaration, Local Active)? ActiveReportOf(EmitBuilder b, ModuleType? self, FileModel file)
    {
        if (ctx.Data.Reports.Visible.Where(r => ReferenceEquals(r.File, file)).ToList() is not { Count: > 0 } reports) return null;
        var local = b.NewLocal(ctx.Names.Next(NameStems.ReportActive), new PrimitiveType(Primitive.Boolean));
        var anyActive = b.Chain(LogicalOp.OrElse, [.. reports.Select(r => IsActive(b, self, r))]);
        return (b.LocalDecl(local, anyActive), local);
    }

    /// <summary>Whether <paramref name="report"/> is active. A report whose state is in the unit's own static storage (§2023:8.6.4) answers there: the implicit
    /// CLOSE of a CANCEL (§2023:14.9.5.4 GR9) runs in an instance that has had no activation, and such an instance has no engine.</summary>
    private EmitExpr IsActive(EmitBuilder b, ModuleType? self, ReportModel report) =>
        ctx.Data.UnitStaticWs && self is not null && ctx.Data.Reports.Depth(report) == 0
            ? b.Call(RuntimeRefs.ReportState.get_IsActive, b.Load(StaticStorage.Member(b, self, MemberNames.ReportStateField(report.CsIndex), RuntimeRefs.Types.ReportState)))
            : b.Call(RuntimeRefs.CobolReport.get_IsActive, ReportEngine(b, self, report));

    /// <summary>The engine of <paramref name="report"/>: <see cref="PlaceTree.ReportEngine"/> in a unit with a tree; in a unit with no program class, the field
    /// of the unit's own type, which declares every report such a unit reads (it has no containing program).</summary>
    private EmitExpr ReportEngine(EmitBuilder b, ModuleType? self, ReportModel report)
    {
        int depth = ctx.Data.Reports.Depth(report);
        if (ctx.Tree is { } tree) return tree.Places.ReportEngine(report.CsIndex, depth);
        if (depth != 0 || self is null)
            throw new InvalidOperationException($"the engine of report {report.CsIndex} is read {depth} programs out of a unit with no program class");
        return b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, MemberNames.ReportEngineField(report.CsIndex), RuntimeRefs.Types.CobolReport, false)));
    }

    /// <summary>An OPEN's or a CLOSE's mode scope (§2023:14.9.49.4 GR6, its items b) to e)): <paramref name="begin"/>, then a <c>try</c> holding <paramref name="body"/>, then
    /// <c>CobolFile.EndModeScope</c> in its <c>finally</c>.</summary>
    private static ImmutableArray<EmitStmt> ModeScope(EmitBuilder b, ModuleType? self, FileModel file, EmitExpr begin, ImmutableArray<EmitStmt> body) =>
        [b.Do(begin), b.Try(b.Block(body), [], b.Block(b.Do(b.Call(RuntimeRefs.CobolFile.EndModeScope, null, UseTierEmitter.FileKey(b, file, self)))))];

    /// <summary>The builder and the program type the OPEN and CLOSE nodes are built with: the unit's tree's, or, in a unit that stands in no program class (an OO
    /// class half, <see cref="EmitContext.Tree"/> null, whose statements are text that places these nodes), a builder of this unit's own and the unit's type.</summary>
    private (EmitBuilder B, ModuleType? Self) Nodes() =>
        ctx.Tree is { } tree ? (tree.Builder, tree.Self) : (_unitBuilder ??= new EmitBuilder(), ctx.UnitType is { } type ? new ModuleType(type) : null);

    private EmitBuilder? _unitBuilder;

    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    // ⛔ THERE IS NO COMPILE-TIME LOCK-GOVERNANCE PREDICATE, AND THERE MUST NEVER BE ONE AGAIN.
    // Whether a connector is open FOR FILE SHARING is a RUN-TIME fact: ISO §2023:9.1.15 — "The SHARING phrase on an
    // OPEN statement overrides the SHARING clause in the file control entry for establishing the sharing mode"
    // — so `OPEN INPUT SHARING WITH READ ONLY F` makes F a sharing participant whatever its SELECT says, and no
    // property of the file control entry or of the READ/WRITE/REWRITE/DELETE statement can see it. The emitter
    // does not guess it from (SHARING clause | LOCK MODE clause | the statement's own lock/RETRY/IGNORING
    // phrases): routing an unphrased verb on such a connector to an UNGOVERNED entry would read a record
    // another connector has locked with '00' where §2023:14.9.30.4 GR9/GR10 b) require the record operation conflict
    // status '51', and writing `RETRY 0 TIMES`, a behavioural no-op by §2023:14.7.9.3 GR4a, would flip the answer.
    // Every record verb renders its GOVERNED runtime entry unconditionally; FileRegistry's
    // `_connectorShares` probe is the ONE place governance is decided, one layer below, where the OPEN's own
    // phrase has already been recorded. There are no ungoverned entries.

    public ImmutableArray<EmitStmt> EmitClose(BoundClose c)
    {
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.6.4 GR10: a multi-file CLOSE is a series of IMPLICIT CLOSE statements, one per file-name-1, and a
        // RESUME NEXT STATEMENT out of one "resumes at the next implicit CLOSE statement, if any" — so each
        // iteration below is one whole statement, and anything it raises is raised at its END.
        foreach (var (file, kind) in c.Files)
        {
            // §2023:14.9.6.4 GR5: closing a report file while any associated report is ACTIVE (INITIATEd, not
            // TERMINATEd): "the CLOSE statement for that file is completed and the EC-REPORT-NOT-TERMINATED
            // exception condition is set to exist" (nonfatal). COMPLETED FIRST: the active state
            // is read before the close, the close and its GR4 status update run, and only then is the condition
            // raised — so a RESUME AT procedure-name (§2023:14.9.33.4 GR3) leaves the file closed, a declarative sees
            // the updated status, and a RESUME NEXT STATEMENT falls straight to the next implicit CLOSE. Raising
            // it before the close would let a RESUME AT transfer out with the file still open.
            // The checking state is the statement's enabled set (StatementRaiseDeclarations.NodeKindRaises declares the name on BoundClose).
            Local? active = null;
            if (ecState.Checks("EC-REPORT-NOT-TERMINATED"))
            {
                var (b, self) = Nodes();
                using var family = b.Family(EmitFamily.FileInputOutput);
                if (ActiveReportOf(b, self, file) is { } report)
                {
                    statements.Add(report.Declaration);
                    active = report.Active;
                }
            }
            statements.AddRange(EmitCloseStatement(file, kind, useProcedures: () => io.EmitUseHook(file, "CLOSE", out _)));
            if (active is not null)
            {
                var (b, _) = Nodes();
                using var family = b.Family(EmitFamily.FileInputOutput);
                // Nonfatal (Table 13) — -1/-2/-3 continue to the next implicit CLOSE (GR10).
                statements.Add(b.If(b.Load(b.LocalAt(active)), b.Block(
                    raises.RaiseCondition("EC-REPORT-NOT-TERMINATED", "§2023:14.9.6.4 GR5 — after the CLOSE completed"))));
            }
        }
        return statements.ToImmutable();
    }

    /// <summary>UNLOCK file [RECORD[S]] (ISO §2023:14.9.47, COBOL-2002): release the connector's record locks and set
    /// the I-O status (00, or 42 if not open). The two hooks let a USE declarative see the status like any I-O.</summary>
    public ImmutableArray<EmitStmt> EmitUnlock(BoundUnlock ul)
    {
        var (b, self) = Nodes();
        using var family = b.Family(EmitFamily.FileInputOutput);
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        statements.Add(b.Do(b.Call(RuntimeRefs.CobolFile.Unlock, null, UseTierEmitter.FileKey(b, ul.File, self), b.Constant(Flag, ul.Records))));
        if (io.EmitStoreFileStatus(ul.File) is { } statusStore) statements.Add(statusStore);
        statements.AddRange(io.EmitUseHook(ul.File, "UNLOCK", out _));
        return statements.ToImmutable();
    }
}
