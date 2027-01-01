// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// SORT format 1 and MERGE (ISO §2023:14.9.40, §2023:14.9.24), as emit-tree nodes: the release, sequence and return phases (SORT GR9) over the in-memory image store of the sort-merge
/// file (<c>WiseOwl.Cobol.Runtime.IO.CobolSort</c>), with the frame both statements stand in: the file's association, the EC-SORT-MERGE-FILE-OPEN tests, the statement's activation of
/// the store and the landing of its termination. An INPUT or OUTPUT PROCEDURE runs as a bounded dispatcher range (<c>__Dispatch(start, end)</c>): the dispatcher's bounded return is the
/// GR11/GR14 compiler-inserted return mechanism. A USING or GIVING phrase is <see cref="SortTransferEmitter"/>'s, a key <see cref="SortKeyEmitter"/>'s, the format 2 table sort
/// <see cref="TableSortEmitter"/>'s, and RELEASE and RETURN are <see cref="ReleaseReturnEmitter"/>'s.
/// </summary>
internal sealed class SortEmitter(EmitContext ctx, DispatchState dispatch, SequentialIoEmitter seqIo, SortKeyEmitter sortKeys, SortTransferEmitter transfers, EcState ecState, IStatementSink statements)
{
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Obj = new(Primitive.Object);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a SORT or MERGE statement is emitted where no unit tree is open");

    /// <summary>The connector key of <paramref name="file"/>, the store's name for a sort-merge file.</summary>
    private EmitExpr Key(FileModel file) => FileOperands.Key(ctx, B, file);

    /// <summary>SORT Format 1 (ISO §2023:14.9.40.4 GR9, the three phases): (a) release, the USING files' records via
    /// implicit OPEN INPUT / READ / RELEASE / CLOSE (GR12), or the INPUT PROCEDURE as a bounded dispatch (GR11);
    /// (b) sequence, one stable key sort (GR8; stability = the GR3 DUPLICATES IN ORDER order, safe without the
    /// phrase per GR4); (c) return, the GIVING files via implicit OPEN OUTPUT / RETURN / WRITE / CLOSE, each file
    /// receiving the full sorted result (GR15), or the OUTPUT PROCEDURE whose RETURN statements pull records (GR14).</summary>
    public ImmutableArray<EmitStmt> EmitSort(BoundSort so)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tx = new SortTransferEmitter.Transfer(TerminationLabel(), merge: false);
        // §2023:14.9.40.4 GR17: "If a USE procedure invoked while a format 1 SORT statement is active does
        // not complete normally, the SORT statement is terminated." The body registers, first, the statement as the
        // run unit's active format 1 SORT, with this scope's declaratives (null when it has no EC-model one,
        // HasEcModelDeclaratives); every declarative's __RunUse asks the question once it has finished
        // (CobolSort.AfterUseProcedure) and this statement's catch lands the termination, whatever invoked the
        // procedure: an implicit transfer, a statement of the INPUT or OUTPUT PROCEDURE (which runs in a nested dispatch
        // no raise site can jump out of), a program CALLed or a method INVOKEd from the range, whose declarative, or a
        // containing program's GLOBAL one, may be the one that does not complete normally whatever this scope declares,
        // or another USE procedure running within any of them. So every format 1 SORT registers and lands.
        bool ownDeclaratives = HasEcModelDeclaratives;
        var init = b.Commented(Init(so.File, so.Keys, so.Collating),
            $"SORT {so.File.DisplayName} (ISO §2023:14.9.40.4; the keys, and BOTH GR5 sequences snapshotted — §2023:14.6.6 GR5)");
        var body = b.Block(Phases());
        return [init, StatementBody(so.File, body, TerminationLanding(so.File, ownDeclaratives))];

        ImmutableArray<EmitStmt> Phases()
        {
            var phases = ImmutableArray.CreateBuilder<EmitStmt>();
            phases.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.RegisterFormat1Sort, null, Key(so.File), UseScope(b))),
                "§2023:14.9.40.4 GR17 — the active format 1 SORT, terminated when a USE procedure invoked while it is active does not complete normally"));
            phases.AddRange(EmitAssociation(so.File, tx));   // §2023:12.4.5.3 GR3 (at the time of execution, before any phase
            // Phase a) release (GR9a). A USING file must not be open when the phase commences (GR9,
            // EC-SORT-MERGE-FILE-OPEN, tested by the runtime before any implicit OPEN).
            phases.AddRange(EmitFilesNotOpen(so.File, so.Using));
            if (so.Using.Count > 0)
                foreach (var input in so.Using)
                {
                    phases.AddRange(transfers.EmitInputFile(input, so.File, so.Varying, tx));
                    phases.AddRange(transfers.EmitInputClose(input, tx));   // GR12c: the release phase ends with each file's as-if CLOSE
                }
            else if (so.InputProcedure is { IsEmpty: false } ip)   // an empty procedure releases nothing
            {
                phases.Add(b.Commented(EnterProcedure(so.File, output: false), "§2023:14.9.32.4 GR1 — RELEASE is legal from here to the sequence phase"));
                phases.AddRange(DebugCause("SortInput", so.SourceLine, ip));   // X3.23-1985 USE FOR DEBUGGING GR19 c 1
                phases.AddRange(statements.EmitProcedureRange(ip, "   // INPUT PROCEDURE (GR11 — the bounded return IS the inserted return mechanism)"));
            }

            // Phase b: sequence (GR9b).
            phases.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Sort, null, Key(so.File), b.Constant(Flag, so.DuplicatesInOrder))),
                "the keys and the GR5 sequences are Init's (§2023:14.6.6 GR5)"));

            // Phase c: return (GR9c). A GIVING file must not be open when this phase commences: the input
            // procedure may have opened it, so the test is here and not at statement start (GR9).
            phases.AddRange(EmitFilesNotOpen(so.File, so.Giving));
            if (so.Giving.Count > 0)
                foreach (var output in so.Giving)
                    phases.AddRange(transfers.EmitGivingFile(output, so.File, tx));
            else if (so.OutputProcedure is { IsEmpty: false } op)
            {
                phases.Add(b.Commented(EnterProcedure(so.File, output: true), "§2023:14.9.34.4 GR1 — RETURN is legal until the statement ends"));
                phases.AddRange(DebugCause("SortOutput", so.SourceLine, op));   // X3.23-1985 USE FOR DEBUGGING GR19 c 2
                phases.AddRange(statements.EmitProcedureRange(op, "   // OUTPUT PROCEDURE (GR14— RETURNs request the next sorted record)"));
            }

            // The statement's end: "the SORT statement is terminated" skips the remaining implicit transfers and the
            // phases after them, terminating the statement is not abandoning the run unit. Every fatal
            // implicit-transfer status lands here (RuleFor, §2023:9.1.13.1's "control is transferred to the end of the
            // statement"), and so does an exception-checking PERFORM handler's RESUME AT NEXT STATEMENT
            // (§2023:14.9.33.4 GR2a.1); a USE procedure that does not complete normally (§2023:14.9.40.4 GR17) is landed by
            // TerminationLanding's catch, after the same finally. One with only procedures emits no label. The store's
            // release is StatementBody's finally.
            if (tx.Terminable) phases.Add(b.Label(tx.EndLabel));
            return phases.ToImmutable();
        }
    }

    /// <summary><c>CobolSort.Init(sd, keys, collation, national)</c>: the statement's keys and both GR5 sequences, snapshotted (§2023:14.6.6 GR5).</summary>
    private EmitStmt Init(FileModel sd, IReadOnlyList<BoundSortMergeKey> keys, SortCollation collating)
    {
        var b = B;
        var init = RuntimeRefs.CobolSort.Init;
        var types = init.Definition.ParameterTypes;
        return b.Do(b.Call(init, null, Key(sd), sortKeys.Keys(keys), sortKeys.Weights(collating.Alphanumeric, national: false) ?? b.Constant(types[2], null),
            sortKeys.Weights(collating.National, national: true) ?? b.Constant(types[3], null)));
    }

    private EmitStmt EnterProcedure(FileModel sd, bool output) => B.Do(B.Call(RuntimeRefs.CobolSort.EnterProcedure, null, Key(sd), B.Constant(Flag, output)));

    /// <summary>X3.23-1985 USE FOR DEBUGGING GR19 c: the transfer to a SORT or MERGE procedure records its cause for the next debug trigger (none when the facility is not active).</summary>
    private ImmutableArray<EmitStmt> DebugCause(string cause, int line, PcRange performed) =>
        dispatch.DebugCauseNodes(ctx.Element, B, ctx.Tree?.Self, cause, line, performed);

    /// <summary>Does this scope register its own declaratives with a format 1 SORT for §2023:14.9.40.4 GR17: exactly when its <c>__RunUse</c> asks <c>CobolSort.AfterUseProcedure</c>, the
    /// EC-model form over at least one declarative id (<c>DeclarativeDispatchEmitter.EmitUseMachinery</c>). Without an EC-model declarative no USE procedure of this scope can return having
    /// completed not normally (RESUME and the fatal-in-scope mark are EC-model facts, and EXIT PROGRAM, GOBACK and STOP unwind through the SORT statement's <c>finally</c>, which ends it), so the
    /// SORT has no own action to land, but it still registers, because another element's USE procedure can terminate it.</summary>
    private bool HasEcModelDeclaratives => ecState.Active && ctx.Element.DeclCount > 0;

    /// <summary>The declaratives a format 1 SORT registers for §2023:14.9.40.4 GR17 (<see cref="HasEcModelDeclaratives"/>): the unit's USE re-entrancy guards
    /// (<see cref="DispatchState.UseGuards"/>), or null when the scope has no EC-model declarative.</summary>
    private EmitExpr UseScope(EmitBuilder b)
    {
        if (!HasEcModelDeclaratives) return b.Constant(Obj, null);
        return b.Convert(dispatch.UseGuards(b, Tree.Self), Obj, ConversionKind.Reference);
    }

    /// <summary>The SORT/MERGE statement's body: everything after <c>Init</c>, with the store's release in a
    /// <c>finally</c>. Every way out of an executing SORT/MERGE must end it: the phases'
    /// normal end, the GR17 termination label, a RESUME AT procedure-name that leaves through <c>__pc</c>,
    /// and a fatal EC-SORT-MERGE-* condition the runtime raises mid-statement, which the statement guard disposes
    /// of AFTER the stack has unwound past this point (§2023:14.6.13.1.3 GR2). A store left behind would still hold its
    /// procedure phase, and the next SORT/MERGE would read it as "a procedure of an executing statement is
    /// running": an EC-SORT-MERGE-ACTIVE raised against a program that did nothing wrong. <c>Init</c> stays
    /// outside the <c>try</c>: its -active raise happens before this statement owns a store, and releasing one
    /// then would discard an enclosing statement's store on the same file.</summary>
    private EmitStmt StatementBody(FileModel sd, Block body, CatchClause landing)
    {
        var b = B;
        var close = b.Block(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Close, null, Key(sd))), "the statement ends — whichever way it ends"));
        return b.Try(body, [landing], close);
    }

    /// <summary>§2023:14.9.40.4 GR17's landing: "If a USE procedure invoked while a format 1 SORT
    /// statement is active does not complete normally, the SORT statement is terminated." The USE procedure may have
    /// been invoked by an implicit USING/GIVING transfer, or by a statement of the INPUT or OUTPUT PROCEDURE, it is
    /// then in the procedure's range (GR10, GR13: "all statements in declarative procedures that are executed as a
    /// result of the execution of statements in the range"), and terminating the SORT ends that range with it, so
    /// control does not come back to the procedure:
    /// <list type="bullet">
    /// <item>RESUME AT NEXT STATEMENT, and a fall-off §2023:14.6.13.1.2 GR1 marks not normal, end at the end of the SORT
    /// statement, the catch falls through past the <c>finally</c>. §2023:14.9.33.4 GR2a puts the implicit CONTINUE after
    /// the raising statement "unless general rules associated with the applicable statement specify otherwise", and
    /// a statement inside a terminated SORT's procedure has no "next statement" left to run: GR17 is the SORT rule
    /// that says otherwise.</item>
    /// <item>RESUME AT procedure-name transfers as a GO TO (§2023:14.9.33.4 GR3), from this statement's dispatcher, after
    /// the <c>finally</c> has ended the SORT, rather than from the procedure's nested dispatch, where the SORT would
    /// stay active under the program's remaining statements.</item>
    /// </list>
    /// EXIT PROGRAM, GOBACK and STOP leave through their own signals and the same <c>finally</c>. The filter names
    /// this statement's sort file: <c>CobolSort.AfterUseProcedure</c> throws for the run unit's innermost
    /// active format 1 SORT. A USE procedure of another element (a CALLed program's, an INVOKEd method's, a containing
    /// program's GLOBAL one) ends the range it ran in with the statement: its activations unwind, and it lands as a
    /// not-normal completion at the statement's end, since its RESUME AT procedure-name names a procedure of an activation
    /// that has ended (the runtime maps it, <c>CobolSort.AfterUseProcedure</c>). A scope with no EC-model declaratives
    /// (<paramref name="ownDeclaratives"/> false) has no own action to take, so its landing is the bare end of the
    /// statement.</summary>
    private CatchClause TerminationLanding(FileModel sd, bool ownDeclaratives)
    {
        var b = B;
        var signal = b.NewLocal("__srtSig", RuntimeRefs.Types.SortTerminationSignal);
        var file = b.Call(RuntimeRefs.SortTerminationSignal.get_File, b.Load(b.LocalAt(signal)));
        // RESUME AT procedure-name (§2023:14.9.33.4 GR3) from this statement's dispatch frame
        ImmutableArray<EmitStmt> landing = !ownDeclaratives ? []
            : [dispatch.ResumeLandingNode(b, b.Call(RuntimeRefs.SortTerminationSignal.get_Action, b.Load(b.LocalAt(signal))))];
        return b.Catch(RuntimeRefs.Types.SortTerminationSignal, signal, b.Call(RuntimeRefs.String.op_Equality, null, file, Key(sd)),
            b.Block([.. landing.Select((s, i) => i == 0 ? b.Commented(s, "§2023:14.9.40.4 GR17 — a USE procedure invoked while the SORT was active did not complete normally: the SORT is terminated") : s)]));
    }

    /// <summary>The statement's own association, made first (§2023:12.4.5.3 GR3): <i>"The association
    /// occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced file-name-1"</i>, so the
    /// sort-merge file's <c>ASSIGN USING</c> content is checked at the start of the statement (by the very rule
    /// every OPEN applies) and <i>"the OPEN, SORT, or MERGE statement is unsuccessful"</i> when the association
    /// cannot be made (DOC-A.1-73). An unsuccessful statement is one that does "not result in the execution of all
    /// the operations specified by that statement" (§2023:3.176), so it leaves for the statement's end label before any
    /// phase runs: nothing is released, sequenced or returned and no USING or GIVING file is touched. A
    /// <c>TO</c>-only entry names a file by a source constant (GR3 a) and cannot fail, so it emits nothing.</summary>
    private ImmutableArray<EmitStmt> EmitAssociation(FileModel sd, SortTransferEmitter.Transfer tx)
    {
        var b = B;
        var (assign, dynamic) = seqIo.Registration.ExecutingAssignment(b, sd);
        if (!dynamic) return [];
        var association = b.Commented(b.If(b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolSort.AssociationMade, null, assign)), b.Block(b.Goto(tx.EndLabel))),
            "§2023:12.4.5.3 GR3b — the association cannot be made: the statement is unsuccessful (DOC-A.1-73)");
        tx.Terminable = true;
        return [association];
    }

    /// <summary>The EC-SORT-MERGE-FILE-OPEN tests for <paramref name="files"/> (§2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7 /
    /// GR12), emitted only where the condition is enabled at this statement (§2023:14.6.13.1.1: with
    /// checking off nothing is raised, so the checking-off output carries no test at all).</summary>
    private ImmutableArray<EmitStmt> EmitFilesNotOpen(FileModel sd, IReadOnlyList<FileModel> files)
    {
        if (!ecState.Checks("EC-SORT-MERGE-FILE-OPEN")) return [];
        var tests = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var file in files)
            tests.Add(B.Commented(B.Do(B.Call(RuntimeRefs.CobolSort.FileNotOpen, null, Key(sd), Key(file))),
                "§2023:14.9.40.4 GR9 / §2023:14.9.24.4 GR7, GR12 — EC-SORT-MERGE-FILE-OPEN"));
        return tests.ToImmutable();
    }

    /// <summary>The end-of-statement label a USE procedure that did not complete normally jumps to: SORT's
    /// §2023:14.9.40.4 GR17 termination, and the §2023:14.9.33.4 GR2a.1 landing of a RESUME AT NEXT STATEMENT whose
    /// "applicable statement" is the SORT/MERGE rather than an I-O statement the program wrote. The `__`
    /// prefix keeps it out of the COBOL name space exactly as the dispatcher internals do.</summary>
    private LabelRef TerminationLabel() => B.NewLabel(ctx.Names.Next(NameStems.SortTermination));

    /// <summary>MERGE (ISO §2023:14.9.24): obtain every USING file's records via the implicit OPEN INPUT / READ / CLOSE
    /// (GR7), k-way-merge the pre-sorted streams, equal keys keep USING-file order, all of one file before the
    /// next (GR4), then write the full merged result to every GIVING file (GR12) or run the OUTPUT PROCEDURE
    /// (GR8/GR9). Unordered input is GR6's EC-SORT-MERGE-SEQUENCE, raised by the runtime's <c>Merge</c> when
    /// checking is enabled.</summary>
    public ImmutableArray<EmitStmt> EmitMerge(BoundMerge mg)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tx = new SortTransferEmitter.Transfer(TerminationLabel(), merge: true);
        var init = b.Commented(Init(mg.File, mg.Keys, mg.Collating),
            $"MERGE {mg.File.DisplayName} (ISO §2023:14.9.24.4; the keys, and BOTH GR5 sequences snapshotted — §2023:14.6.6 GR5)");
        var body = b.Block(Phases());
        // SORT-RETURN given the value that ends the statement (docs/conformance §3.2) terminates a MERGE at the next RETURN of its output procedure.
        return [init, StatementBody(mg.File, body, TerminationLanding(mg.File, ownDeclaratives: false))];

        ImmutableArray<EmitStmt> Phases()
        {
            var phases = ImmutableArray.CreateBuilder<EmitStmt>();
            phases.AddRange(EmitAssociation(mg.File, tx));   // §2023:12.4.5.3 GR3 (at the time of execution, before any phase
            // GR7 / GR12: "At the start of execution of the MERGE statement" no USING or GIVING file may be open)
            // one test point for both, unlike SORT's per-phase GR9.
            phases.AddRange(EmitFilesNotOpen(mg.File, [.. mg.Using, .. mg.Giving]));
            // §2023:14.9.24.4 GR7c: the USING file's as-if CLOSE, "If an output procedure is specified,
            // this termination is not performed until after control passes the last statement in the output
            // procedure." So with an OUTPUT PROCEDURE each file's FILE STATUS still holds the as-if READ's at end
            // '10' inside the procedure, and a CLOSE USE procedure runs after it; with GIVING (or no procedure) the
            // close follows the file's own release loop, as SORT's does.
            bool closeAfterOutputProcedure = mg.OutputProcedure is not null;
            foreach (var input in mg.Using)
            {
                phases.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.NextInput, null, Key(mg.File))), "a new pre-sorted USING stream (GR4 — file order breaks ties)"));
                phases.AddRange(transfers.EmitInputFile(input, mg.File, mg.Varying, tx));
                if (!closeAfterOutputProcedure) phases.AddRange(transfers.EmitInputClose(input, tx));
            }
            // §2023:14.9.24.4 GR6: EC-SORT-MERGE-SEQUENCE sets the condition "to exist, all files associated with the MERGE
            // statement are closed". With an OUTPUT PROCEDURE each USING file's as-if CLOSE is GR7c's, after the procedure, which
            // the terminated statement never reaches - so the files the raise leaves open are closed here, as a program's
            // implicit CLOSE closes an open file: no USE procedure, the I-O status stored. Without an output
            // procedure every USING file is closed already and no GIVING file is open yet. A key whose content is not valid ends the
            // merge at the same point (§2023:14.6.13.2 GR2, GR3) and leaves the same files open, so they are closed the same way.
            var merge = b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Merge, null, Key(mg.File))), "the keys and the GR5 sequences are Init's; GR6's sequence test");
            if (closeAfterOutputProcedure && mg.Using.Count > 0 && MergeConditions.Any(name => ecState.Checks(name)))
            {
                var closeAll = b.Block([.. mg.Using.Select(seqIo.OpenClose.EmitImplicitClose), b.Rethrow()]);
                phases.Add(b.Commented(b.Try(b.Block(merge), [b.Catch(RuntimeRefs.Types.CobolFatalException, null, null, closeAll)]),
                    "GR6 - all files associated with the MERGE statement are closed", CommentPlacement.OwnLine));
            }
            else phases.Add(merge);
            if (mg.Giving.Count > 0)
                foreach (var output in mg.Giving)
                    phases.AddRange(transfers.EmitGivingFile(output, mg.File, tx));   // GR12: each file-name-4 receives the whole merged result
            else if (mg.OutputProcedure is { IsEmpty: false } op)
            {
                phases.Add(b.Commented(EnterProcedure(mg.File, output: true), "§2023:14.9.34.4 GR1 — RETURN is legal until the statement ends"));
                phases.AddRange(DebugCause("MergeOutput", mg.SourceLine, op));   // X3.23-1985 USE FOR DEBUGGING GR19 c 3
                phases.AddRange(statements.EmitProcedureRange(op, "   // OUTPUT PROCEDURE (GR9)"));
            }
            if (closeAfterOutputProcedure)
                foreach (var input in mg.Using)
                    phases.AddRange(transfers.EmitInputClose(input, tx));   // GR7 c), after control passes the output procedure's last statement
            // MERGE has no GR17 of its own, only SORT's rule names the statement's termination, but the landing
            // rule is the same one: §2023:14.9.33.4 GR2a.1 makes the applicable statement of a condition raised
            // inside an implicit transfer the MERGE itself, so a RESUME AT NEXT STATEMENT leaves the whole
            // statement here rather than falling into the next USING stream.
            if (tx.Terminable) phases.Add(b.Label(tx.EndLabel));
            return phases.ToImmutable();
        }
    }

    /// <summary>The conditions the merge operation itself sets to exist (<c>CobolSort.Merge</c>): the order of the USING files (§2023:14.9.24.4 GR6) and the content
    /// of a key it compares (§2023:14.6.13.2 GR2, GR3).</summary>
    private static readonly ImmutableArray<string> MergeConditions = ["EC-SORT-MERGE-SEQUENCE", "EC-DATA-INCOMPATIBLE", "EC-DATA-NOT-FINITE"];
}
