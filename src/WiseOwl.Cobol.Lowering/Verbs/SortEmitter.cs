// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// SORT / MERGE / RELEASE / RETURN emission (ISO/IEC 1989:2023 §2023:14.9.40 / §2023:14.9.24 / §2023:14.9.32 / §2023:14.9.34), as emit-tree nodes: the release / sequence /
/// return phases (SORT GR9) over the in-memory per-SD image store (<c>WiseOwl.Cobol.Runtime.IO.CobolSort</c>). USING/GIVING route through the SAME runtime file verbs as explicit
/// OPEN/READ/WRITE/CLOSE — the GR12/GR15 "as if" semantics, so FILE STATUS and the USE declaratives apply to the implicit I/O as to the explicit. INPUT/OUTPUT PROCEDURE run
/// as bounded dispatcher ranges (<c>__Dispatch(start, end)</c>) — the dispatcher's bounded return IS the GR11/GR14 compiler-inserted return mechanism. Format 2 sorts the
/// table's current occurrences in place with a typed comparer (<c>SortEmitter.Table.cs</c>, DESIGN §8.2).
/// </summary>
internal sealed partial class SortEmitter(EmitContext ctx, PlaceTable places, DispatchState dispatch,
    SequentialIoEmitter seqIo, MoveEmitter move, NumericStoreEmitter numericStore, EcState ecState, IStatementSink statements, DebugTriggerEmitter debug)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Obj = new(Primitive.Object);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a SORT, MERGE, RELEASE or RETURN statement is emitted where no unit tree is open");

    /// <summary>The connector key of <paramref name="file"/>, the store's name for a sort-merge file.</summary>
    private EmitExpr Key(FileModel file) => FileOperands.Key(ctx, B, file);

    private EmitExpr Status(FileModel file) => B.Call(RuntimeRefs.CobolFile.Status, null, Key(file));

    /// <summary>SORT Format 1 (ISO §2023:14.9.40.4 GR9 — the three phases): (a) release — the USING files' records via
    /// implicit OPEN INPUT / READ / RELEASE / CLOSE (GR12), or the INPUT PROCEDURE as a bounded dispatch (GR11);
    /// (b) sequence — one stable key sort (GR8; stability = the GR3 DUPLICATES IN ORDER order, safe without the
    /// phrase per GR4); (c) return — the GIVING files via implicit OPEN OUTPUT / RETURN / WRITE / CLOSE, each file
    /// receiving the FULL sorted result (GR15), or the OUTPUT PROCEDURE whose RETURN statements pull records (GR14).</summary>
    public ImmutableArray<EmitStmt> EmitSort(BoundSort so)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tx = new Transfer(TerminationLabel(), merge: false);
        // §2023:14.9.40.4 GR17: "If a USE procedure invoked while a format 1 SORT statement is active does
        // not complete normally, the SORT statement is terminated." The body registers, first, the statement as the
        // run unit's active format 1 SORT, with this scope's declaratives (null when it has no EC-model one —
        // HasEcModelDeclaratives); every declarative's __RunUse asks the question once it has finished
        // (CobolSort.AfterUseProcedure) and this statement's catch lands the termination — whatever invoked the
        // procedure: an implicit transfer, a statement of the INPUT or OUTPUT PROCEDURE (which runs in a nested dispatch
        // no raise site can jump out of), a program CALLed or a method INVOKEd from the range — whose declarative, or a
        // containing program's GLOBAL one, may be the one that does not complete normally whatever this scope declares —
        // or another USE procedure running within any of them. So EVERY format 1 SORT registers and lands.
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
            phases.AddRange(EmitAssociation(so.File, tx));   // §2023:12.4.5.3 GR3 — at the time of execution, before any phase
            // Phase a — release (GR9a). A USING file must not be open when the phase commences (GR9 —
            // EC-SORT-MERGE-FILE-OPEN, tested by the runtime before any implicit OPEN).
            phases.AddRange(EmitFilesNotOpen(so.File, so.Using));
            if (so.Using.Count > 0)
                foreach (var input in so.Using)
                {
                    phases.AddRange(EmitInputFile(input, so.File, so.Varying, tx));
                    phases.AddRange(EmitInputClose(input, tx));   // GR12c — the release phase ends with each file's as-if CLOSE
                }
            else if (so.InputProcedure is { IsEmpty: false } ip)   // an EMPTY procedure releases nothing
            {
                phases.Add(b.Commented(EnterProcedure(so.File, output: false), "§2023:14.9.32.4 GR1 — RELEASE is legal from here to the sequence phase"));
                phases.AddRange(DebugCause("SortInput", so.SourceLine, ip));   // X3.23-1985 USE FOR DEBUGGING GR19 c 1
                phases.AddRange(statements.EmitProcedureRange(ip, "   // INPUT PROCEDURE (GR11 — the bounded return IS the inserted return mechanism)"));
            }

            // Phase b — sequence (GR9b).
            phases.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Sort, null, Key(so.File), b.Constant(Flag, so.DuplicatesInOrder))),
                "the keys and the GR5 sequences are Init's (§2023:14.6.6 GR5)"));

            // Phase c — return (GR9c). A GIVING file must not be open when THIS phase commences — the input
            // procedure may have opened it, so the test is here and not at statement start (GR9).
            phases.AddRange(EmitFilesNotOpen(so.File, so.Giving));
            if (so.Giving.Count > 0)
                foreach (var output in so.Giving)
                    phases.AddRange(EmitGivingFile(output, so.File, tx));
            else if (so.OutputProcedure is { IsEmpty: false } op)
            {
                phases.Add(b.Commented(EnterProcedure(so.File, output: true), "§2023:14.9.34.4 GR1 — RETURN is legal until the statement ends"));
                phases.AddRange(DebugCause("SortOutput", so.SourceLine, op));   // X3.23-1985 USE FOR DEBUGGING GR19 c 2
                phases.AddRange(statements.EmitProcedureRange(op, "   // OUTPUT PROCEDURE (GR14— RETURNs request the next sorted record)"));
            }

            // The statement's end: "the SORT statement is terminated" skips the REMAINING implicit transfers and the
            // phases after them — terminating the statement is not abandoning the run unit. Every FATAL
            // implicit-transfer status lands here (RuleFor — §2023:9.1.13.1's "control is transferred to the end of the
            // statement"), and so does an exception-checking PERFORM handler's RESUME AT NEXT STATEMENT
            // (§2023:14.9.33.4 GR2a.1); a USE procedure that does not complete normally (§2023:14.9.40.4 GR17) is landed by
            // TerminationLanding's catch, after the same finally. One with only procedures emits no label. The store's
            // release is StatementBody's finally.
            if (tx.Terminable) phases.Add(b.Label(tx.EndLabel));
            return phases.ToImmutable();
        }
    }

    /// <summary><c>CobolSort.Init(sd, keys, collation, national)</c>: the statement's keys and BOTH GR5 sequences, snapshotted (§2023:14.6.6 GR5).</summary>
    private EmitStmt Init(FileModel sd, IReadOnlyList<BoundSortMergeKey> keys, SortCollation collating)
    {
        var b = B;
        var init = RuntimeRefs.CobolSort.Init;
        var types = init.Definition.ParameterTypes;
        return b.Do(b.Call(init, null, Key(sd), Keys(keys), Weights(collating.Alphanumeric, national: false) ?? b.Constant(types[2], null),
            Weights(collating.National, national: true) ?? b.Constant(types[3], null)));
    }

    private EmitStmt EnterProcedure(FileModel sd, bool output) => B.Do(B.Call(RuntimeRefs.CobolSort.EnterProcedure, null, Key(sd), B.Constant(Flag, output)));

    /// <summary>X3.23-1985 USE FOR DEBUGGING GR19 c: the transfer to a SORT or MERGE procedure records its cause for the next debug trigger (none when the facility is not active).</summary>
    private ImmutableArray<EmitStmt> DebugCause(string cause, int line, PcRange performed) =>
        dispatch.DebugCauseNodes(ctx.Element, B, ctx.Tree?.Self, cause, line, performed);

    /// <summary>Does this scope register its own declaratives with a format 1 SORT for §2023:14.9.40.4 GR17: exactly when its <c>__RunUse</c> asks <c>CobolSort.AfterUseProcedure</c> — the
    /// EC-model form over at least one DECLARATIVE id (<c>DeclarativeDispatchEmitter.EmitUseMachinery</c>). Without an EC-model declarative no USE procedure of THIS scope can return having
    /// completed not normally (RESUME and the fatal-in-scope mark are EC-model facts, and EXIT PROGRAM, GOBACK and STOP unwind through the SORT statement's <c>finally</c>, which ends it), so the
    /// SORT has no own action to land — but it still registers, because another element's USE procedure can terminate it.</summary>
    private bool HasEcModelDeclaratives => ecState.Active && ctx.Element.DeclCount > 0;

    /// <summary>The declaratives a format 1 SORT registers for §2023:14.9.40.4 GR17 (<see cref="HasEcModelDeclaratives"/>): the unit's USE re-entrancy guards
    /// (<see cref="DispatchState.UseGuards"/>), or null when the scope has no EC-model declarative.</summary>
    private EmitExpr UseScope(EmitBuilder b)
    {
        if (!HasEcModelDeclaratives) return b.Constant(Obj, null);
        return b.Convert(dispatch.UseGuards(b, Tree.Self), Obj, ConversionKind.Reference);
    }

    /// <summary>⛔ THE SORT/MERGE STATEMENT'S BODY: everything after <c>Init</c>, with the store's release in a
    /// <c>finally</c>. Every way out of an executing SORT/MERGE must end it — the phases'
    /// normal end, the GR17 termination label, a RESUME AT procedure-name that leaves through <c>__pc</c>,
    /// and a fatal EC-SORT-MERGE-* condition the runtime raises mid-statement, which the statement guard disposes
    /// of AFTER the stack has unwound past this point (§2023:14.6.13.1.3 GR2). A store left behind would still hold its
    /// procedure phase, and the next SORT/MERGE would read it as "a procedure of an executing statement is
    /// running" — an EC-SORT-MERGE-ACTIVE raised against a program that did nothing wrong. <c>Init</c> stays
    /// OUTSIDE the <c>try</c>: its -ACTIVE raise happens before this statement owns a store, and releasing one
    /// then would discard an enclosing statement's store on the same file.</summary>
    private EmitStmt StatementBody(FileModel sd, Block body, CatchClause? landing = null)
    {
        var b = B;
        var close = b.Block(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Close, null, Key(sd))), "the statement ends — whichever way it ends"));
        return b.Try(body, landing is null ? [] : [landing], close);
    }

    /// <summary>⛔ §2023:14.9.40.4 GR17's LANDING: "If a USE procedure invoked while a format 1 SORT
    /// statement is active does not complete normally, the SORT statement is terminated." The USE procedure may have
    /// been invoked by an implicit USING/GIVING transfer, or by a statement of the INPUT or OUTPUT PROCEDURE — it is
    /// then in the procedure's range (GR10, GR13: "all statements in declarative procedures that are executed as a
    /// result of the execution of statements in the range"), and terminating the SORT ends that range with it, so
    /// control does not come back to the procedure:
    /// <list type="bullet">
    /// <item>RESUME AT NEXT STATEMENT, and a fall-off §2023:14.6.13.1.2 GR1 marks not normal, end at the end of the SORT
    /// statement — the catch falls through past the <c>finally</c>. §2023:14.9.33.4 GR2a puts the implicit CONTINUE after
    /// the raising statement "unless general rules associated with the applicable statement specify otherwise", and
    /// a statement inside a terminated SORT's procedure has no "next statement" left to run: GR17 is the SORT rule
    /// that says otherwise.</item>
    /// <item>RESUME AT procedure-name transfers as a GO TO (§2023:14.9.33.4 GR3) — from this statement's dispatcher, after
    /// the <c>finally</c> has ended the SORT, rather than from the procedure's nested dispatch, where the SORT would
    /// stay active under the program's remaining statements.</item>
    /// </list>
    /// EXIT PROGRAM, GOBACK and STOP leave through their own signals and the same <c>finally</c>. The filter names
    /// this statement's sort file: <c>CobolSort.AfterUseProcedure</c> throws for the run unit's innermost
    /// active format 1 SORT. A USE procedure of ANOTHER element — a CALLed program's, an INVOKEd method's, a containing
    /// program's GLOBAL one — ends the range it ran in with the statement: its activations unwind, and it lands as a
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

    /// <summary>⛔ THE STATEMENT'S OWN ASSOCIATION, made first (§2023:12.4.5.3 GR3): <i>"The association
    /// occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced file-name-1"</i>, so the
    /// sort-merge file's <c>ASSIGN USING</c> content is checked at the start of the statement — by the very rule
    /// every OPEN applies — and <i>"the OPEN, SORT, or MERGE statement is unsuccessful"</i> when the association
    /// cannot be made (DOC-A.1-73). An unsuccessful statement is one that does "not result in the execution of all
    /// the operations specified by that statement" (§2023:3.176), so it leaves for the statement's end label before any
    /// phase runs: nothing is released, sequenced or returned and no USING or GIVING file is touched. A
    /// <c>TO</c>-only entry names a file by a source constant (GR3 a) and cannot fail, so it emits nothing.</summary>
    private ImmutableArray<EmitStmt> EmitAssociation(FileModel sd, Transfer tx)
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
    /// GR12) — emitted only where the condition is enabled at this statement (§2023:14.6.13.1.1: with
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

    /// <summary>The end-of-statement label a USE procedure that did not complete normally jumps to — SORT's
    /// §2023:14.9.40.4 GR17 termination, and the §2023:14.9.33.4 GR2a.1 landing of a RESUME AT NEXT STATEMENT whose
    /// "applicable statement" is the SORT/MERGE rather than an I-O statement the program wrote. The `__`
    /// prefix keeps it out of the COBOL name space exactly as the dispatcher internals do.</summary>
    private LabelRef TerminationLabel() => B.NewLabel(ctx.Names.Next(NameStems.SortTermination));

    /// <summary>MERGE (ISO §2023:14.9.24): obtain every USING file's records via the implicit OPEN INPUT / READ / CLOSE
    /// (GR7), k-way-merge the pre-sorted streams — equal keys keep USING-file order, all of one file before the
    /// next (GR4) — then write the FULL merged result to every GIVING file (GR12) or run the OUTPUT PROCEDURE
    /// (GR8/GR9). Unordered input is GR6's EC-SORT-MERGE-SEQUENCE, raised by the runtime's <c>Merge</c> when
    /// checking is enabled.</summary>
    public ImmutableArray<EmitStmt> EmitMerge(BoundMerge mg)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tx = new Transfer(TerminationLabel(), merge: true);
        var init = b.Commented(Init(mg.File, mg.Keys, mg.Collating),
            $"MERGE {mg.File.DisplayName} (ISO §2023:14.9.24.4; the keys, and BOTH GR5 sequences snapshotted — §2023:14.6.6 GR5)");
        var body = b.Block(Phases());
        return [init, StatementBody(mg.File, body)];

        ImmutableArray<EmitStmt> Phases()
        {
            var phases = ImmutableArray.CreateBuilder<EmitStmt>();
            phases.AddRange(EmitAssociation(mg.File, tx));   // §2023:12.4.5.3 GR3 — at the time of execution, before any phase
            // GR7 / GR12: "At the start of execution of the MERGE statement" no USING or GIVING file may be open —
            // one test point for both, unlike SORT's per-phase GR9.
            phases.AddRange(EmitFilesNotOpen(mg.File, [.. mg.Using, .. mg.Giving]));
            // §2023:14.9.24.4 GR7c: the USING file's as-if CLOSE — "If an output procedure is specified,
            // this termination is not performed until after control passes the last statement in the output
            // procedure." So with an OUTPUT PROCEDURE each file's FILE STATUS still holds the as-if READ's at end
            // '10' inside the procedure, and a CLOSE USE procedure runs after it; with GIVING (or no procedure) the
            // close follows the file's own release loop, as SORT's does.
            bool closeAfterOutputProcedure = mg.OutputProcedure is not null;
            foreach (var input in mg.Using)
            {
                phases.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.NextInput, null, Key(mg.File))), "a new pre-sorted USING stream (GR4 — file order breaks ties)"));
                phases.AddRange(EmitInputFile(input, mg.File, mg.Varying, tx));
                if (!closeAfterOutputProcedure) phases.AddRange(EmitInputClose(input, tx));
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
                    phases.AddRange(EmitGivingFile(output, mg.File, tx));   // GR12 — each file-name-4 receives the WHOLE merged result
            else if (mg.OutputProcedure is { IsEmpty: false } op)
            {
                phases.Add(b.Commented(EnterProcedure(mg.File, output: true), "§2023:14.9.34.4 GR1 — RETURN is legal until the statement ends"));
                phases.AddRange(DebugCause("MergeOutput", mg.SourceLine, op));   // X3.23-1985 USE FOR DEBUGGING GR19 c 3
                phases.AddRange(statements.EmitProcedureRange(op, "   // OUTPUT PROCEDURE (GR9)"));
            }
            if (closeAfterOutputProcedure)
                foreach (var input in mg.Using)
                    phases.AddRange(EmitInputClose(input, tx));   // GR7 c) — after control passes the output procedure's last statement
            // MERGE has no GR17 of its own — only SORT's rule names the statement's termination — but the LANDING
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

    /// <summary>The implicit USING transfer for one input file (SORT GR12 / MERGE GR7): OPEN INPUT, READ-loop
    /// releasing each record — through the ordinary runtime file verbs so status and declaratives
    /// behave exactly as for explicit I/O; the closing CLOSE is <see cref="EmitInputClose"/>. The loop ends on AT END or ANY unsuccessful read (a missing
    /// file's failed OPEN makes the first READ unsuccessful — never a spin). Each of the three as-if statements
    /// stores its own status and offers it to its own USE hook; the file's FILE STATUS item then
    /// holds the final (CLOSE) status, the only value visible after the statement.</summary>
    private ImmutableArray<EmitStmt> EmitInputFile(FileModel input, FileModel sdFile, SortVaryingInfo? varying, Transfer tx)
    {
        var b = B;
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        int sdWidth = sdFile.RecordWidth;
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), Str);
        var loopEnd = b.NewLabel(ctx.Names.Next(NameStems.SortInputEnd));
        bool leftEarly = false;
        // ISO §2023:14.9.40.4 GR12a / §2023:14.9.24.4 GR7a — the SHARING phrase of the as-if OPEN is CONDITIONAL on the
        // file control entry: "If the file-control entry for the file has a SHARING clause with the ALL phrase,
        // the initiation is performed as if an OPEN statement with the INPUT phrase and the SHARING WITH READ
        // ONLY phrase had been executed; otherwise, the initiation is performed as if an OPEN statement with the
        // INPUT phrase and WITHOUT a SHARING phrase is executed." The condition is a compile-time fact, so it is
        // decided HERE and never re-derived in the runtime.
        transfer.AddRange(EmitImplicitOpen(sdFile, input, BoundOpenMode.Input,
            input.Sharing == SharingMode.AllOther ? SharingMode.ReadOnly : null,
            "implicit OPEN INPUT (ISO §2023:14.9.40.4 GR12a / §2023:14.9.24.4 GR7a)", TransferIo.UsingOpen, tx));
        // §2023:14.9.40.4 GR12b / §2023:14.9.24.4 GR7b: "Each record is obtained as if a READ statement with the NEXT
        // phrase, the IGNORING LOCK phrase, and the AT END phrase had been executed." An IGNORING LOCK read is a
        // GOVERNED read (§2023:14.9.30.4 GR12 is what suppresses the GR9 conflict), so it renders the ONE governed
        // Format-1 entry with `ignoringLock: true` — never an ungoverned one, which would answer '51' against
        // another connector's lock and truncate the transfer, and which could not see the sharing mode the
        // implicit OPEN established anyway (§2023:9.1.15). §2023:14.9.30.4 GR11c still sets the AUTOMATIC lock
        // through it. The "false" is §2023:14.9.30.4 GR19's NEXT: this retrieval is the forward walk of §2023:14.9.43.4
        // ("the records … are transferred … in the order in which they are made available"), never a
        // statement-written direction — this loop renders no READ statement of the program's.
        var read = RuntimeRefs.CobolFile.ReadShared;
        var types = read.Definition.ParameterTypes;
        var retrieved = IoStatusClass.Successful(b, b.Call(read, null, Key(input), b.Constant(types[1], false), FileOperands.EnumArg(b, read, 2, FileRecordLock.None),
            b.Constant(types[3], false), b.Constant(types[4], true), FileOperands.EnumArg(b, read, 5, FileRetryKind.None), b.Constant(types[6], 0L),
            b.OutDeclaration(tmp)));
        var each = b.Block(Each());
        ImmutableArray<EmitStmt> Each()
        {
            var record = ImmutableArray.CreateBuilder<EmitStmt>();
            // §2023:9.1.13.6 item 4 b) applies to the as-if READ exactly as to a READ statement: a file
            // whose record is variable in length by OCCURS DEPENDING ON lands the record in its record area — which an
            // implicit READ is free to do (GR12's closing paragraph only forbids a USE procedure from touching it) —
            // so the DEPENDING ON item has a value to judge, and a count that makes the record too long ends the
            // retrieval with '34'. The loop's exit then reads that status as the as-if READ's, and §2023:9.1.13.1's fatal
            // default (the one table, RuleFor) terminates the statement. A file with no such record pays nothing.
            record.AddRange(seqIo.Read.EmitRecordLanding(input, b.Load(b.LocalAt(tmp)), new ReadEmitter.ReadVerdict.EndTransfer(loopEnd), out leftEarly, onlyWhenJudged: true));
            // §2023:14.9.30.4 GR25 — a sequential READ of a RELATIVE file MOVEs the relative record number of the record made
            // available into the RELATIVE KEY data item, and the as-if READ NEXT does the same (after the
            // statement the item is undefined, §2023:14.9.40.4 GR12c, so the per-record store is within the rule).
            record.AddRange(seqIo.Read.EmitRelativeKeyStore(input));
            // ⛔ A SUCCESSFUL as-if READ IS A READ TOO. §2023:9.1.13.1 sets the I-O status "during the
            // execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement", §2023:12.4.5.8.4 GR1
            // carries it into the FILE STATUS item, and "Any I-O status associated with an unsuccessful completion or
            // a nonzero successful completion is associated with an exception condition" — so a '04' / '06' retrieval
            // is EC-I-O-WARNING, which the explicit READ offers to its hook on its success arm.
            record.AddRange(EmitSuccessfulTransfer(input, () => Status(input), TransferIo.UsingRead, tx));
            // GR12 b) / MERGE GR7 b): a record READ larger than the SD's largest record — or, for a
            // variable-length SD, smaller than its smallest — is EC-SORT-MERGE-RELEASE, tested by the runtime
            // against the number of bytes in the record that is read (CobolFile.RecordReadLength), which the READ's own
            // truncation to the USING file's maximum (§2023:14.9.30.4 GR14) does not lower: SR5 / MERGE SR3 keep that maximum
            // within the SD's, so the truncated size could never fail the test (D-SMA). A fixed SD passes min 0. Fixed SD: the
            // short record (the CURRENT RECORD, not the image of the record area, which the READ has already filled by the area's own category,
            // §2023:14.9.30.4 GR15) space-fills right to the fixed length "beginning with the first character position after the last character in the
            // record" — with the national space when the USING file's
            // own record description says so (§2023:14.9.40.4 GR7a / §2023:14.9.24.4 GR2a), else the alphanumeric one
            // (GR7 c) / GR2 c)); FileModel.ShortRecordFillNational is the one test; varying SD:
            // each record releases at the size it was READ (GR12b; Read pads the area). The varying arm releases
            // the CURRENT RECORD itself (RecordArea.CurrentRecord — the record as the as-if READ obtained it, truncated to
            // the USING file's maximum, and whole when a variable-length record reaches past
            // the character area, determination D-FRA), WITH the extent table it was read with
            // (D-FRA (v)), so a variable-length record crosses the sort exactly as it crossed the file.
            var (min, max) = RecordRange(varying, sdWidth);
            var release = RuntimeRefs.CobolSort.Release;
            EmitExpr Filled() => FillTo(b.Call(RuntimeRefs.CobolFile.CurrentRecord, null, Key(input)), sdWidth, ShortRecordFillNational(input, b.Load(b.LocalAt(tmp))), null);
            // ⛔ A SD RECORD THAT HOLDS POINTER OR MESSAGE-TAG LEAVES: the file record carried each leaf as its
            // 8-position token, so the transfer decodes the record into the SD record area (undefined during a USING transfer,
            // the SD record being the sort's own) and releases the managed slots beside the image, as RELEASE does.
            // A fixed record only: SortMergePhraseBinder.SortRecordCarriesSlots refuses a variable-length SD.
            EmitExpr slots = b.Omitted(release, 6);
            if (places.RecordArea(sdFile) is { } sdArea && HoldsSlots(sdArea.Item))
            {
                record.Add(b.Commented(Tree.Places.WriteRecordAreaImage(sdArea, Filled()), $"USING record of '{input.DisplayName}' into SD record"));
                slots = Tree.Places.GroupLeaves(sdArea);
            }
            var readSize = b.Call(RuntimeRefs.CobolFile.RecordReadLength, null, Key(input));
            record.Add(varying is not null
                ? b.Do(b.Call(release, null, Key(sdFile), b.Call(RuntimeRefs.CobolFile.CurrentRecord, null, Key(input)), readSize, b.Constant(Int, min), b.Constant(Int, max),
                    b.Call(RuntimeRefs.CobolFile.CurrentRecordExtents, null, Key(input)), slots))
                : b.Do(b.Call(release, null, Key(sdFile), Filled(), readSize, b.Constant(Int, min), b.Constant(Int, max), b.Omitted(release, 5), slots)));
            return record.ToImmutable();
        }
        // The record the loop retrieves is the loop's own: the out variable its condition declares.
        transfer.Add(b.While(retrieved, each));
        if (leftEarly) transfer.Add(b.Label(loopEnd));
        // ⛔ TWO as-if statements, TWO statuses, TWO hooks. The loop above exits ONLY on an
        // unsuccessful retrieval, so the connector's status here IS that retrieval's — the as-if READ of
        // §2023:14.9.40.4 GR12b / §2023:14.9.24.4 GR7b — and it is offered to the USE procedure BEFORE GR12 c) / GR7 c)'s
        // CLOSE overwrites it: "These implicit functions are performed such that any applicable USE procedures are
        // executed" (GR12's closing paragraph), and §2023:14.9.49.4 GR6 runs the procedures "upon the unsuccessful
        // execution of an input-output operation unless an AT END or INVALID KEY phrase takes precedence". The
        // as-if READ carries the AT END phrase, so the at end condition ('10') is the one status its hook passes
        // over (atEndHandled) — a '30', or the '47' GR2 of §2023:14.9.30.4 gives a READ on a connector whose implicit
        // OPEN failed, reaches the declarative exactly as it would from an explicit READ. The one hook that used
        // to sit after the CLOSE read the CLOSE's status for both, so a failed retrieval followed by a successful
        // CLOSE ('00') ran no declarative at all.
        if (seqIo.EmitStoreFileStatus(input) is { } statusStore) transfer.Add(statusStore);
        transfer.AddRange(EmitTransferHook(input, Status(input), TransferIo.UsingRead, tx, atEndHandled: true));
        return transfer.ToImmutable();
    }

    /// <summary>The short-record right-fill of a SORT/MERGE transfer (§2023:14.9.40.4 GR7 / GR16, §2023:14.9.24.4 GR2 / GR13) — <c>CobolSort.FillTo</c>: <paramref name="national"/>
    /// is the fill's national-space question for the file the record moves to (<see cref="ShortRecordFillNational"/>); <paramref name="extents"/> the returned record's extent
    /// table on the GIVING side (null on the USING side, whose record has none).</summary>
    private EmitExpr FillTo(EmitExpr image, int width, EmitExpr national, EmitExpr? extents)
    {
        var b = B;
        var fill = RuntimeRefs.CobolSort.FillTo;
        return b.Call(fill, null, image, b.Constant(Int, width), national, extents ?? b.Omitted(fill, 3));
    }

    /// <summary>Whether the short-record fill of a SORT/MERGE transfer INTO <paramref name="file"/> is national (§2023:14.9.40.4 GR7, GR16; §2023:14.9.24.4 GR2, GR13): a constant
    /// where the file's one record description decides it (arm a; <c>FileModel.ShortRecordFillNational</c>), and the run-time answer where its several entries (arm b) carry
    /// SELECT WHEN clauses and "the rules of the SELECT WHEN clause are applied to the record to select its description" (<c>CobolFile.SelectedRecordIsNational</c>).</summary>
    private EmitExpr ShortRecordFillNational(FileModel file, EmitExpr image) =>
        file.SelectsRecordEntry && file.WrittenRecords.Count() > 1
            ? B.Call(RuntimeRefs.CobolFile.SelectedRecordIsNational, null, Key(file), image)
            : B.Constant(Flag, file.ShortRecordFillNational);

    /// <summary>The as-if CLOSE that ends one USING file's processing (SORT GR12 c) / MERGE GR7 c)) — its own step so
    /// MERGE can place it after the output procedure, and offered to its own USE hook.</summary>
    private ImmutableArray<EmitStmt> EmitInputClose(FileModel input, Transfer tx) =>
        // The as-if CLOSE is THE ONE CLOSE an explicit CLOSE is (OpenCloseEmitter.EmitCloseStatement), offered to the
        // transfer's own hook: no AT END phrase exists on a CLOSE, so nothing takes precedence over its declarative.
        seqIo.OpenClose.EmitCloseStatement(input, BoundCloseKind.Normal,
            useProcedures: () => EmitTransferHook(input, Status(input), TransferIo.UsingClose, tx));

    /// <summary>The implicit GIVING transfer for one output file (SORT GR15 / MERGE GR12): REWIND the return
    /// cursor (EACH file receives the full result), OPEN OUTPUT, RETURN→WRITE loop, CLOSE. A fixed-length GIVING
    /// file space-fills a shorter returned record to its record width (§2023:14.9.40.4 GR16 / §2023:14.9.24.4 GR13 — national
    /// or alphanumeric space by <see cref="FileModel.ShortRecordFillNational"/>); a relative GIVING
    /// file's records are relative records 1..n (GR15 b) and an indexed one takes the same governed WRITE in the
    /// sort's order (SR9 makes that the prime-key order) — every organization goes through the one runtime file
    /// facade.</summary>
    private ImmutableArray<EmitStmt> EmitGivingFile(FileModel output, FileModel sdFile, Transfer tx)
    {
        var b = B;
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), Str);
        transfer.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.Rewind, null, Key(sdFile))), "each GIVING file receives the FULL result (GR15 / MERGE GR12)"));
        // ISO §2023:14.9.40.4 GR15a / §2023:14.9.24.4 GR12a — UNCONDITIONAL, unlike the USING arm: "The initiation is
        // performed as if an OPEN statement with the OUTPUT and SHARING WITH NO OTHER phrases had been executed."
        // §2023:9.1.15 GR1 is what that buys: "The sharing with no other mode specifies exclusive access to a physical
        // file".
        // MERGE GR12 a)'s "processing for the file connector that caused the exception condition is bypassed"
        // skips THIS file's WRITE loop and CLOSE and goes on to the next file-name-4.
        tx.BypassLabel = b.NewLabel(ctx.Names.Next(NameStems.SortBypass));
        tx.Bypassed = false;
        transfer.AddRange(EmitImplicitOpen(sdFile, output, BoundOpenMode.Output, SharingMode.NoOther,
            "implicit OPEN OUTPUT (ISO §2023:14.9.40.4 GR15a / §2023:14.9.24.4 GR12a)", TransferIo.GivingOpen, tx));
        // ⛔ A RELATIVE GIVING FILE'S KEY SEQUENCE IS 1..n (§2023:14.9.40.4 GR15b / §2023:14.9.24.4 GR12b): "the relative key data
        // item for the first record returned has the value 1; for the second record returned, the value 2; etc." Under
        // sequential access the connector numbers the records itself (§2023:14.9.51.4 GR29a); under DYNAMIC access the
        // as-if WRITE names its slot through the RELATIVE KEY item (GR29 b)), so the running count is stored there and
        // handed to the connector. RANDOM is barred (§2023:12.4.5.5.2 SR1).
        Local? rn = output.Organization == FileOrganization.Relative && output.AccessMode != FileAccessMode.Sequential
            ? b.NewLocal(ctx.Names.Next(NameStems.SortRecordNumber), Long) : null;
        if (rn is not null) transfer.Add(b.LocalDecl(rn, b.Constant(Long, 0L)));
        var loopEnd = b.NewLabel(ctx.Names.Next(NameStems.SortOutputEnd));
        var returned = b.Call(RuntimeRefs.CobolSort.Return, null, Key(sdFile), b.OutDeclaration(tmp));
        var each = b.Block(Each());
        ImmutableArray<EmitStmt> Each()
        {
            var record = ImmutableArray.CreateBuilder<EmitStmt>();
            if (rn is not null)
            {
                record.Add(b.Commented(b.Do(b.PostIncrement(rn)), "GR15 b) — the n-th record returned is relative record n"));
                if (places.RelativeKeyOf(output) is { } rknPlace)
                    record.AddRange(numericStore.StoreArith(rknPlace, new NumX(b.Load(b.LocalAt(rn)), 0), CobolRounding.Truncation));
                record.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, Key(output), b.Load(b.LocalAt(rn)))));
            }
            // "Each record is written as if a WRITE statement without any optional phrases had been executed"
            // (GR15 b) / MERGE GR12 b) — through the ONE governed WRITE entry, like every other emitted WRITE.
            // GR15 a) opens the file SHARING WITH NO OTHER, under which §2023:9.1.15 GR1 ignores
            // record locks, so the governed body's release/acquire discipline is vacuous here — but the routing
            // decision is not the emitter's to make, and the runtime is where the open mode is known.
            var ws = b.NewLocal(ctx.Names.Next(NameStems.SortWorkRecord), Str);
            EmitExpr Extents() => b.Call(RuntimeRefs.CobolSort.LastReturnedExtents, null, Key(sdFile));
            // §2023:14.9.40.4 GR16 / §2023:14.9.24.4 GR13: "If the file referenced by file-name-3 [file-name-4]
            // contains only fixed-length records, any record in the file referenced by file-name-1 containing fewer
            // character positions than that fixed-length is space filled on the right to that fixed length … when that
            // record is returned to the file" — with the national space when the GIVING file's own record description
            // says so (a)) and the alphanumeric one otherwise (c)), decided by FileModel.ShortRecordFillNational and
            // NOT by the connector's per-record-area national flag, which is the READ's GR15 test. A variable-length
            // file has no fixed length to fill to; a LINE SEQUENTIAL file's records are written without trailing
            // spaces (§2023:14.9.51.4 GR21), so the connector's own fit-and-trim owns its shape.
            if (!output.RecordSizeVaries && output.Organization != FileOrganization.LineSequential)
                record.Add(b.Commented(b.Do(b.Store(b.LocalAt(tmp), FillTo(b.Load(b.LocalAt(tmp)), output.RecordWidth, ShortRecordFillNational(output, b.Load(b.LocalAt(tmp))), Extents()))),
                    "GR16 / MERGE GR13 — the short-record fill"));
            // The returned record is written with the extent table it was released with (D-FRA (v)).
            var write = RuntimeRefs.CobolFile.WriteShared;
            var types = write.Definition.ParameterTypes;
            record.Add(b.Commented(b.LocalDecl(ws, b.Call(write, null, Key(output), b.Load(b.LocalAt(tmp)), b.Constant(types[2], -1),
                    FileOperands.EnumArg(b, write, 3, FileRecordLock.None), FileOperands.EnumArg(b, write, 4, FileRetryKind.None), b.Constant(types[5], 0L),
                    seqIo.Registration.LinageArg(b, output), b.Omitted(write, 7), Extents(),
                    output.RecordAreaIsNational ? b.Constant(types[9], true) : b.Omitted(write, 9),
                    seqIo.Registration.TransferRecordEntry(output) is { } entry ? b.Constant(types[10], entry) : b.Omitted(write, 10), b.Omitted(write, 11))),
                "implicit WRITE without optional phrases (GR15b); no record-name-1 exists, so the GIVING area's own category (§2023:14.9.30.4 GR15; kb/Work PB1191)"));
            // ⛔ EACH as-if WRITE owes its OWN status store and its OWN hook (the GIVING twin of the
            // USING retrieval): GR15's closing paragraph performs the implicit functions "such that any
            // associated USE AFTER EXCEPTION/ERROR procedures are executed", and the write has no phrase that could
            // take precedence (§2023:14.9.49.4 GR6). §2023:9.1.13.1 sets the I-O status during the WRITE and §2023:12.4.5.8.4 GR1
            // carries it into the FILE STATUS item whether or not the write succeeded, as the explicit WRITE's store
            // does (a file with no FILE STATUS clause emits nothing). A single hook after the CLOSE read the CLOSE's
            // status for every failed write; a successful write with a status that is not '00' is EC-I-O-WARNING.
            if (seqIo.EmitStoreFileStatus(output) is { } statusStore) record.Add(statusStore);
            EmitExpr Written() => b.Load(b.LocalAt(ws));
            // GR15 b): "After execution of the SORT statement, the content of the relative key data item indicates the last
            // record returned to the file" — so the record number the connector assigned (or accepted) lands in the item
            // after every successful write (§2023:14.9.51.4 GR29a).
            if (output.Organization == FileOrganization.Relative)
                record.Add(b.If(IoStatusClass.Successful(b, Written()), b.Block(seqIo.Read.EmitRelativeKeyStore(output))));
            var failed = b.Block(Failed());
            ImmutableArray<EmitStmt> Failed()
            {
                var arm = ImmutableArray.CreateBuilder<EmitStmt>();
                arm.AddRange(EmitTransferUse(output, TransferIo.GivingWrite, tx, out var hook));
                // "On the first attempt to write outside the externally defined boundaries of the file, any USE
                // AFTER EXCEPTION procedure … is executed; if that USE procedure completes normally or if no such
                // USE procedure is specified, the processing of the file is terminated as in General rule 15c"
                // (MERGE GR12's paragraph: "as in General rule 12c") — the CLOSE below. The boundary is the one
                // write failure whose rule is specific, so it is tested BEFORE the general disposition (a '34' is
                // fatal by §2023:9.1.13.1's class, and would otherwise terminate the whole statement — or, with nothing
                // covering it, the run unit: this is the one rule that continues past a status nothing covers).
                arm.Add(b.Commented(b.If(IoStatusClass.WriteBoundary(b, Written), b.Block(b.Goto(loopEnd))), "GR15 / MERGE GR12 — terminated as in GR15c"));
                arm.AddRange(EmitDisposition(output, Written(), hook, TransferIo.GivingWrite, tx));
                return arm.ToImmutable();
            }
            record.Add(b.If(IoStatusClass.Unsuccessful(b, Written()), failed, SuccessfulTransferHook(output, Written, TransferIo.GivingWrite, tx)));
            return record.ToImmutable();
        }
        // The record the loop returns is the loop's own: the out variable its condition declares.
        transfer.Add(b.While(returned, each));
        transfer.Add(b.Label(loopEnd));
        // The as-if CLOSE (GR15 c) / MERGE GR12 c)): THE ONE CLOSE (OpenCloseEmitter.EmitCloseStatement), with the transfer's hook.
        transfer.AddRange(seqIo.OpenClose.EmitCloseStatement(output, BoundCloseKind.Normal,
            useProcedures: () => EmitTransferHook(output, Status(output), TransferIo.GivingClose, tx)));
        if (tx.Bypassed) transfer.Add(b.Commented(b.Label(tx.BypassLabel), "MERGE GR12 a) — the bypassed file's processing ends here"));
        tx.BypassLabel = null;
        return transfer.ToImmutable();
    }

    /// <summary>⛔ THE ONE IMPLICIT OPEN OF SORT AND MERGE — every <i>"as if an OPEN statement …"</i> initiation
    /// the standard writes, rendered WITH the SHARING phrase that rule names.
    /// <para>There are exactly FOUR such rules and all four reach this method: §2023:14.9.40.4 GR12a and
    /// §2023:14.9.24.4 GR7a for the USING transfer, §2023:14.9.40.4 GR15a and §2023:14.9.24.4 GR12a for the GIVING
    /// transfer. (SORT and MERGE share <see cref="EmitInputFile"/> / <see cref="EmitGivingFile"/>, so the verb
    /// axis needs no arm of its own; a search of the standard for <c>"as if an OPEN statement"</c> returns those
    /// four occurrences and nothing else, so a fifth one would have exactly one place to land.)</para>
    /// <para><paramref name="sharing"/> <c>null</c> is the USING rule's <i>"without a SHARING phrase"</i> arm and
    /// is NOT the same as handing the phrase-bearing entry an override it would ignore. GR12 a) spells the
    /// difference out — <i>"The absence of the SHARING phrase means that the sharing mode is completely determined
    /// by the SHARING clause, if any, in the file control entry"</i> — and the phrase-bearing runtime entry also
    /// REGISTERS an otherwise-unregistered connector's record-locking posture, which for a phrase-less open would
    /// contradict §2023:14.9.27.4 GR23. So the null arm renders the plain mode-specific entry, exactly
    /// as an unphrased explicit OPEN does, and the non-null arm renders the same shared entry the explicit
    /// <c>OPEN … SHARING</c> renders.</para>
    /// <para>The FILE STATUS store belongs to the as-if OPEN as much as the sharing phrase does: §2023:9.1.13.1 sets
    /// the I-O status <i>"during the execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE
    /// statement and prior to the execution of … any applicable exception processing statements"</i> and
    /// §2023:12.4.5.8.4 GR1 updates the FILE STATUS item whenever the connector's I-O status is, so the USE procedure
    /// GR12 a) / GR15 a) invoke on the next line observes the status THIS open produced — a '61' among them. The
    /// value visible after the whole statement is still the implicit CLOSE's, which overwrites it.</para>
    /// <para>No RETRY and no NO REWIND: none of the four rules names either phrase, and §2023:14.7.9.3 GR4a makes
    /// the absent RETRY phrase "no further attempt".</para></summary>
    private ImmutableArray<EmitStmt> EmitImplicitOpen(FileModel sdFile, FileModel file, BoundOpenMode mode, SharingMode? sharing, string ruleComment, TransferIo io, Transfer tx)
    {
        var b = B;
        // §2023:12.4.5.3 GR3 names SORT and MERGE beside OPEN, so the implicit open associates with the file the
        // ELEMENT EXECUTING THE SORT/MERGE names — its own ASSIGN specification and LINAGE operands.
        var (assign, dynamic) = seqIo.Registration.ExecutingAssignment(b, file);
        // "In the process of being opened" for the whole as-if OPEN, its USE procedure included: the run below stands inside EmitOpenScope's scope.
        var run = b.Block(Run());
        return seqIo.OpenClose.EmitOpenScope(file, mode, run);

        ImmutableArray<EmitStmt> Run()
        {
            var opened = ImmutableArray.CreateBuilder<EmitStmt>();
            if (sharing is { } sm)
            {
                var open = RuntimeRefs.CobolFile.OpenShared;
                opened.Add(b.Commented(b.Do(b.Call(open, null, Key(file), FileOperands.EnumArg(b, open, 1, FileOperands.OpenMode(mode)), b.Constant(Flag, true),
                    FileOperands.EnumArg(b, open, 3, FileOperands.Sharing(sm)), FileOperands.EnumArg(b, open, 4, FileRetryKind.None), b.Constant(open.Definition.ParameterTypes[5], 0L),
                    FileOperands.EnumArg(b, open, 6, OpenTapePhrase.None), assign, b.Constant(Flag, dynamic), seqIo.Registration.LinageArg(b, file))), ruleComment));
            }
            else
            {
                var open = mode == BoundOpenMode.Output ? RuntimeRefs.CobolFile.OpenOutput : RuntimeRefs.CobolFile.OpenInput;
                opened.Add(b.Commented(b.Do(b.Call(open, null, Key(file), assign, b.Constant(Flag, dynamic), seqIo.Registration.LinageArg(b, file))), ruleComment));
            }
            if (seqIo.EmitStoreFileStatus(file) is { } statusStore) opened.Add(statusStore);   // §2023:9.1.13.1 / §2023:12.4.5.8.4 GR1 — before the declarative, not after it
            // §2023:14.9.40.4 GR9 a), c): a USING or GIVING file "is not in an open mode" when its phase terminates, so the SORT ends by closing one a
            // terminated transfer left open (CobolSort.Close). The MERGE rules have no such sentence (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (d)).
            if (!tx.Merge) opened.Add(b.Do(b.Call(RuntimeRefs.CobolSort.TransferOpened, null, Key(sdFile), Key(file))));
            // A failed implicit OPEN reaches a USE declarative (GR12a / GR15a); one that does not complete normally
            // terminates the SORT/MERGE (§2023:14.9.40.4 GR17). A FATAL status nothing covers then ends the run unit exactly
            // as the explicit OPEN's does (DOC-A.1-103 — a missing non-OPTIONAL USING file), and
            // otherwise the verb's own rule disposes of the status — GR15's "If a fatal exception condition exists for
            // file-name-3 as a result of the implicit OPEN during file initiation, the SORT is terminated" among them.
            opened.AddRange(EmitTransferHook(file, Status(file), io, tx));
            return opened.ToImmutable();
        }
    }

    /// <summary>One SORT/MERGE statement's implicit-transfer emission state: the statement's end label (the
    /// landing of "the SORT/MERGE statement is terminated"), the verb, whether anything jumped to the label, and
    /// the current GIVING file's bypass label (MERGE GR12 a)).</summary>
    private sealed class Transfer(LabelRef endLabel, bool merge)
    {
        /// <summary>The end label: the label the input-output hook's RESUME arm jumps to (<see cref="SequentialIoEmitter.EmitUseHook"/>), placed at the statement's end.</summary>
        public LabelRef EndLabel { get; } = endLabel;
        public bool Merge { get; } = merge;
        public bool Terminable { get; set; }
        public LabelRef? BypassLabel { get; set; }
        public bool Bypassed { get; set; }
    }

    /// <summary>The as-if input-output statements of the implicit transfers — every statement GR12/GR15 (SORT) and
    /// GR7/GR12 (MERGE) perform "such that any applicable USE procedures are executed".</summary>
    internal enum TransferIo { UsingOpen, UsingRead, UsingClose, GivingOpen, GivingWrite, GivingClose }

    /// <summary>What an as-if statement's unsuccessful I-O status does to the statement, after its USE procedure.</summary>
    internal enum Disposition { Continue, Terminate, Bypass }

    /// <summary>A transfer rule: the disposition of a FATAL and of a NONFATAL unsuccessful status, each split on
    /// whether an applicable USE procedure ran and completed normally. <paramref name="NotOpenStatus"/> is the one fatal status
    /// that continues whatever the cell says: the status the as-if statement has because the implicit OPEN left the
    /// connector unopened and the verb's rules went on "as if the exception did not exist".</summary>
    internal readonly record struct TransferRule(Disposition FatalCompleted, Disposition FatalOtherwise,
        Disposition NonfatalCompleted, Disposition NonfatalOtherwise, string? NotOpenStatus = null)
    {
        public bool NeedsCompletion => FatalCompleted != FatalOtherwise || NonfatalCompleted != NonfatalOtherwise;
    }

    /// <summary>⛔ THE ONE TABLE OF THE SORT/MERGE IMPLICIT-TRANSFER TERMINATION RULES. Every as-if
    /// statement of every transfer reads its disposition HERE, so the verb axis (SORT/MERGE) and the statement
    /// axis (OPEN/READ/WRITE/CLOSE × USING/GIVING) are one lookup, never an arm per call site
    /// (<c>SortTransferRuleDriftTests</c> pins that every cell is answered).
    /// <para><b>The default is §2023:9.1.13.1's.</b> A fatal status (3x/4x/7x, and 9x, which this implementation
    /// defines as fatal) is disposed of "after the execution of any applicable exception processing statement, or
    /// if none applies, after completion of the normal input-output control system error processing", and this
    /// implementation CONTINUES the run unit whenever the program can see the failure (DOC-A.1-103: a FILE STATUS
    /// clause, an applicable USE procedure, or checking enabled for the condition — the uncovered case ends the run unit
    /// before this table is read, <see cref="EmitDisposition"/>): "control is transferred to the end
    /// of the statement that produced the fatal exception condition unless the rules for that statement define other
    /// behavior". This table is that continuation's statement half. The statement that
    /// produced it is the SORT/MERGE — the as-if statement is not a statement of the program (§2023:14.9.33.4 GR2a.1)
    /// — so the default fatal disposition is TERMINATE. §2023:14.6.13.1.3 GR2) ("If the executed statement is a MERGE or
    /// SORT statement, then the rules for those statements apply") puts these rules ahead of the run-unit
    /// termination §2023:14.6.13.1.3 GR5/7) would impose under checking, so the hook passes <c>__verbRule</c>. A
    /// nonfatal status continues (§2023:14.6.13.1.4: "execution continues as if the exception did not occur unless there
    /// are one or more specific rules").</para>
    /// <para><b>The specific rules</b>, each overriding the default for its own cell:</para>
    /// <list type="bullet">
    /// <item>SORT GIVING OPEN — §2023:14.9.40.4 GR15: "If a fatal exception condition exists for file-name-3 as a result
    ///   of the implicit OPEN during file initiation, the SORT is terminated" (the default, stated); the nonfatal
    ///   half continues with or without a USE procedure.</item>
    /// <item>SORT USING OPEN — §2023:14.9.40.4 GR12a: a nonfatal status continues "if there is an applicable USE
    ///   procedure that completes normally or if there is no applicable USE procedure"; GR12 b)'s "If a fatal
    ///   exception condition exists for file-name-1, the SORT is terminated" is the fatal half (⚠ DETERMINATION:
    ///   file-name-1 is the sort file, which has no I-O status, so the sentence can only mean the USING file whose
    ///   processing the rule describes — GR12 b)'s own "at end condition exists for file-name-1" has the same slip;
    ///   the reading agrees with the default either way).</item>
    /// <item>MERGE USING OPEN — §2023:14.9.24.4 GR7a: "If a nonfatal exception condition exists as a result of the
    ///   execution of the implicit OPEN statement, the MERGE statement is terminated unless there is an applicable
    ///   USE procedure that completes normally".</item>
    /// <item>MERGE USING CLOSE — GR7's closing paragraph: a nonfatal CLOSE continues with a USE that completes
    ///   normally and with none.</item>
    /// <item>MERGE GIVING OPEN — §2023:14.9.24.4 GR12a: "If a fatal exception condition exists as a result of this
    ///   implicit OPEN statement and there is an applicable USE procedure that completes normally, processing for the
    ///   file connector that caused the exception condition is bypassed"; without one, the default.</item>
    /// <item>MERGE GIVING WRITE — §2023:14.9.24.4 GR12b: "If an exception condition exists as a result of this implicit
    ///   WRITE statement and there is an applicable USE procedure that completes normally, the MERGE continues
    ///   execution, otherwise the MERGE statement is terminated" — fatal and nonfatal alike.</item>
    /// <item>GIVING CLOSE of both verbs, SORT GIVING WRITE — the status of a connector that is not open ('42', '48') continues.
    ///   Only an implicit OPEN whose exception the rules set aside leaves the loop with an unopened connector: §2023:14.9.24.4 GR12a
    ///   has it "processed as if the exception did not exist", and §2023:14.9.40.4 GR15 has "the SORT statement continues". Ending the
    ///   statement on the '42' or '48' that same exception causes would give it the effect the rule denies it, and the
    ///   other GIVING files would lose the records GR12 / GR15 write "on each file". (MERGE GIVING WRITE needs no such
    ///   cell: GR12b names every exception of the WRITE.) Any other fatal status keeps the default. The USING half
    ///   has none: with a file unread there is no complete result to go on to (§2023:14.9.40.4 GR12b ends the SORT in those words).</item>
    /// <item>The WRITE boundary ('24'/'34') — both verbs close the file (GR15 / MERGE GR12 closing paragraphs); it
    ///   is tested at the WRITE site before this table, because it is specific to one status value.</item>
    /// </list>
    /// <para>⚠ DETERMINATION — "an exception condition exists" means an UNSUCCESSFUL status (first character not
    /// '0'). A successful '0x' (an OPTIONAL file's '05', say) runs no USE procedure (§2023:14.9.49.4 GR6: "upon the
    /// unsuccessful execution") and leaves the connector usable, so it never terminates a transfer.</para>
    /// <para><b>COBOL-85</b> (<paramref name="editionYear"/> 85) has neither MERGE sentence that terminates on a nonfatal
    /// status (<see cref="DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer"/>): §1985:XI.4.1.4 GR11
    /// performs the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR procedures are executed" and
    /// nothing more, and an invalid key leaves the as-if WRITE "unsuccessful and the file is not affected" (§1985:IX.1.3.5),
    /// so those two cells continue and GR11c's as-if CLOSE is performed. A critical status (§1985:IX.1.3.4: 3x, 4x, and the
    /// implementor's critical 9x) is the implementor's ("the implementor determines what action is taken"), and keeps the
    /// later editions' cells (D-SORT-IMPLICIT-TRANSFERS (e)).</para></summary>
    internal static TransferRule RuleFor(bool merge, TransferIo io, int editionYear)
    {
        // §2002:14.8.23.3 GR7a / GR12b: "otherwise the MERGE statement is terminated" — no 1985 counterpart.
        var unhandledNonfatal = DialectBehaviors.IsActive(DialectBehavior.MergeTerminatesOnUnhandledNonfatalTransfer, editionYear)
            ? Disposition.Terminate : Disposition.Continue;
        return (merge, io) switch
        {
            (true, TransferIo.UsingOpen) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, unhandledNonfatal),
            (true, TransferIo.GivingOpen) => new(Disposition.Bypass, Disposition.Terminate, Disposition.Continue, Disposition.Continue),
            (true, TransferIo.GivingWrite) => new(Disposition.Continue, Disposition.Terminate, Disposition.Continue, unhandledNonfatal),
            (false, TransferIo.GivingWrite) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue, NotOpenStatus: "48"),
            (_, TransferIo.GivingClose) => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue, NotOpenStatus: "42"),
            _ => new(Disposition.Terminate, Disposition.Terminate, Disposition.Continue, Disposition.Continue),
        };
    }

    /// <summary>The as-if statement's USE hook and its disposition, in that order (the USE procedure runs first —
    /// every rule above is stated "after" it). <paramref name="status"/> is the status the as-if statement produced.</summary>
    private ImmutableArray<EmitStmt> EmitTransferHook(FileModel file, EmitExpr status, TransferIo io, Transfer tx, bool atEndHandled = false)
    {
        var use = EmitTransferUse(file, io, tx, out var hook, atEndHandled);
        return [.. use, .. EmitDisposition(file, status, hook, io, tx)];
    }

    /// <summary>What an as-if statement's USE hook hands its disposition: <see cref="Used"/>, the "an applicable USE
    /// procedure completed normally" local (declared only where <see cref="RuleFor"/>'s cell turns on it), and
    /// <see cref="Uncovered"/>, DOC-A.1-103's "nothing covers this status" question (null when the file's FILE STATUS
    /// clause covers it) — <see cref="SequentialIoEmitter.UseHookResult.Uncovered"/>.</summary>
    private readonly record struct TransferHook(Local? Used, SequentialIoEmitter.UncoveredFatal? Uncovered);

    /// <summary>The as-if statement as the abnormal-termination message names it (after the verb).</summary>
    private static string AsIfStatement(TransferIo io) => io switch
    {
        TransferIo.UsingOpen => "USING implicit OPEN",
        TransferIo.UsingRead => "USING implicit READ",
        TransferIo.UsingClose => "USING implicit CLOSE",
        TransferIo.GivingOpen => "GIVING implicit OPEN",
        TransferIo.GivingWrite => "GIVING implicit WRITE",
        TransferIo.GivingClose => "GIVING implicit CLOSE",
        _ => throw new ArgumentOutOfRangeException(nameof(io), io, null),
    };

    /// <summary>The as-if statement's USE hook: jumps to the end label when the procedure does not complete
    /// normally (§2023:14.9.40.4 GR17; §2023:14.9.33.4 GR2a.1), and, only where the rule turns on it, declares the
    /// "an applicable USE procedure completed normally" local. Returns the hook's statements; <paramref name="transferHook"/> is what its disposition reads.</summary>
    private ImmutableArray<EmitStmt> EmitTransferUse(FileModel file, TransferIo io, Transfer tx, out TransferHook transferHook, bool atEndHandled = false, bool successArm = false)
    {
        // A successful statement's hook has no disposition to turn on its completion: nothing is disposed of.
        Local? used = !successArm && RuleFor(tx.Merge, io, ctx.Data.DialectLevel).NeedsCompletion
            ? B.NewLocal(ctx.Names.Next(NameStems.SortUsed), Flag) : null;
        var use = seqIo.EmitUseHook(file, "SORT/MERGE", out var hook, atEndHandled: atEndHandled, notNormalLabel: tx.EndLabel,
            sortMergeTransfer: true, verbDisposes: EcCheckingEmitter.SortMergeDisposesFatalConditions(ctx.Data.DialectLevel), useCompleted: used, successArm: successArm);
        tx.Terminable |= hook.Terminable;
        transferHook = new TransferHook(used, hook.Uncovered);
        return use;
    }

    /// <summary>⛔ A SUCCESSFUL as-if READ / WRITE'S FILE STATUS STORE AND EC HOOK: the status the
    /// retrieval produced reaches the FILE STATUS item (§2023:9.1.13.1: "The value of the I-O status is set during the
    /// execution of a CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or WRITE statement"; §2023:12.4.5.8.4 GR1), and a
    /// status that is not '00' is EC-I-O-WARNING (§2023:9.1.13.1: "Any I-O status associated with an unsuccessful completion
    /// or a nonzero successful completion is associated with an exception condition"), offered to the hook the explicit
    /// verb offers on its success arm (<c>ReadEmitter.EmitRead</c>). The store is per record
    /// and only for a file with a FILE STATUS clause; the hook is emitted only where an EC-I-O name is enabled
    /// (<c>EmitUseHook</c>'s own <c>successArm</c> predicate, which this method asks first so the guard and the hook
    /// cannot disagree), behind one status test, so a clean transfer of a file with neither pays nothing.</summary>
    private ImmutableArray<EmitStmt> EmitSuccessfulTransfer(FileModel file, Func<EmitExpr> status, TransferIo io, Transfer tx)
    {
        var transfer = ImmutableArray.CreateBuilder<EmitStmt>();
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) transfer.Add(statusStore);
        if (SuccessfulTransferHook(file, status, io, tx) is { } hook) transfer.AddRange(hook.Statements);
        return transfer.ToImmutable();
    }

    /// <summary>The EC-I-O-WARNING hook of <see cref="EmitSuccessfulTransfer"/>: <c>if (warning) { hook }</c>, or null where no EC-I-O name is enabled for the file; the GIVING
    /// WRITE chains it as the <c>else</c> arm of its unsuccessful-status test.</summary>
    private Block? SuccessfulTransferHook(FileModel file, Func<EmitExpr> status, TransferIo io, Transfer tx)
    {
        if (!ecState.IoChecksFor(file).Any) return null;
        var b = B;
        return b.Block(b.If(IoStatusClass.Warning(b, status), b.Block(EmitTransferUse(file, io, tx, out _, successArm: true))));
    }

    /// <summary>⛔ THE ONE DISPOSITION OF AN AS-IF STATEMENT'S UNSUCCESSFUL STATUS, after its USE procedure. First the
    /// question every explicit I-O statement asks (DOC-A.1-103): a FATAL status that nothing covered —
    /// no FILE STATUS clause, no USE procedure applied, no checking enabled for its condition — ends the run unit, because
    /// §2023:9.1.13.1 leaves the run unit's fate to the implementor ("The implementor may either continue or terminate the
    /// execution of the run unit") and the as-if statement is performed "as if" that statement "had been executed".
    /// Then <see cref="RuleFor"/>'s cell, which is what the CONTINUED run unit does with the SORT/MERGE: a fatal
    /// status, then any other unsuccessful one. A Continue cell emits nothing.</summary>
    private ImmutableArray<EmitStmt> EmitDisposition(FileModel file, EmitExpr status, TransferHook hook, TransferIo io, Transfer tx)
    {
        var b = B;
        var disposition = ImmutableArray.CreateBuilder<EmitStmt>();
        if (hook.Uncovered is { } uncovered)
            disposition.AddRange(seqIo.EmitUncoveredFatalTermination(file, $"{(tx.Merge ? "MERGE" : "SORT")} {AsIfStatement(io)}", uncovered.NoProcedure));
        var rule = RuleFor(tx.Merge, io, ctx.Data.DialectLevel);
        var fatal = Render(rule.FatalCompleted, rule.FatalOtherwise, hook.Used, tx);
        var nonfatal = Render(rule.NonfatalCompleted, rule.NonfatalOtherwise, hook.Used, tx);
        string tag = $"{(tx.Merge ? "MERGE" : "SORT")} {io} — the implicit-transfer rule (kb/Work PB993)";
        var otherwise = nonfatal is { } n ? b.Block(b.If(IoStatusClass.Unsuccessful(b, status), b.Block(n))) : null;
        if (fatal is { } f)
        {
            var ends = IoStatusClass.Fatal(b, status);
            if (rule.NotOpenStatus is { } notOpen)
                ends = b.Logical(LogicalOp.AndAlso, ends, b.Call(RuntimeRefs.String.op_Inequality, null, status, b.Constant(Str, notOpen)));
            disposition.Add(b.Commented(b.If(ends, b.Block(f), otherwise), tag));
        }
        else if (otherwise is not null) disposition.Add(b.Commented(otherwise.Statements[0], tag));
        return disposition.ToImmutable();
    }

    /// <summary>The disposition of one status class: the jump each cell names (<see cref="Disposition.Continue"/> none), split on <paramref name="used"/> where the two
    /// cells differ; null when nothing is done.</summary>
    private EmitStmt? Render(Disposition completed, Disposition otherwise, Local? used, Transfer tx)
    {
        var b = B;
        EmitStmt? Jump(Disposition d)
        {
            switch (d)
            {
                case Disposition.Terminate: tx.Terminable = true; return b.Goto(tx.EndLabel);
                case Disposition.Bypass: tx.Bypassed = true; return b.Goto(tx.BypassLabel ?? throw new InvalidOperationException("bypass outside a GIVING file"));
                default: return null;
            }
        }
        if (completed == otherwise) return Jump(completed);
        var (whenUsed, whenNot) = (Jump(completed), Jump(otherwise));
        EmitExpr Used() => b.Load(b.LocalAt(used ?? throw new InvalidOperationException("a transfer rule that turns on the USE procedure's completion has no completion local")));
        if (whenUsed is null) return b.If(b.Unary(UnaryOp.Not, Used()), b.Block(whenNot!));
        if (whenNot is null) return b.If(Used(), b.Block(whenUsed));
        return b.If(Used(), b.Block(whenUsed), b.Block(whenNot));
    }

    /// <summary>RELEASE (ISO §2023:14.9.32): FROM first MOVEs into the record (GR4 — identical to the explicit MOVE),
    /// then the record's character image goes to the sort store (GR2). A varying SD releases the leading
    /// DEPENDING-ON characters (§2023:13.18.43.4 GR13 — the current value of the data item names the released length);
    /// a fixed SD releases its ONE record size — the largest record description's (the implied Format 1,
    /// §2023:13.18.43.4 GR5a) — so a shorter record description sends the record AREA's image
    /// (<see cref="ReleasedRecordEmitter.SentRecordImage"/>, D-WRT1): §2023:14.9.32.4 GR6 leaves the bytes past the end of
    /// record-name-1 undefined (Annex A.2 item 45), and the area's content is the determination.</summary>
    public ImmutableArray<EmitStmt> EmitRelease(BoundRelease rl)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (rl.FromMove is { } fromMove) body.AddRange(move.Emit(fromMove));   // GR4 a) — the BOUND implicit MOVE
        // ⛔ A RECORD HOLDING MANAGED SLOTS (a message tag, object reference or pointer) has no character
        // image that reads back, so it is sent as its one-way TRANSFER image (the positions the keys are windows over, the
        // slots' reserved placeholders in their places) BESIDE its leaf vector, which carries the slots themselves.
        bool carriesSlots = HoldsSlots(rl.Record.Item);
        var image = carriesSlots
            ? Tree.Places.StorageImage(rl.Record, transfer: true)
            : seqIo.Released.SentRecordImage(rl.File, rl.Record);   // THE ONE record-area channel (D-WRT1)
        var statement = RuntimeRefs.CobolSort.ReleaseStatement;
        var types = statement.Definition.ParameterTypes;
        var slots = carriesSlots ? Tree.Places.GroupLeaves(rl.Record) : b.Omitted(statement, 6);
        // §2023:13.18.43.4 GR14b / GR19 b): a size outside the record range is EC-SORT-MERGE-RELEASE and the RELEASE
        // is unsuccessful — the runtime's test, before the release; at COBOL-85 it is unsuccessful with
        // no checking to raise anything (§1985:VII.3.8.4 GR10, BoundRelease.RangeFailsStatement).
        var (min, max) = RecordRange(rl.Varying, rl.RecordWidth);
        // §2023:14.9.32.4 GR3 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record.
        body.AddRange(seqIo.Released.BeginReleasedRecord(rl.File, rl.Record, ref image, out var released));
        Func<EmitExpr> length;
        EmitExpr size, extents;
        if (rl.Varying is { Depending: { } dep })
        {
            // §2023:13.18.43.4 GR13a: the released record's length = the RECORD VARYING DEPENDING ON item's current value.
            // The runtime slices the area to it AFTER the range test — an emitted reference modification would
            // raise EC-BOUND-REF-MOD for a value past the area, a condition no RELEASE rule names.
            length = () => b.Convert(Tree.Places.LongOf(Tree.Places.CountRead(dep)), Int, ConversionKind.NumericNarrowUnchecked);
            size = b.New(RuntimeRefs.Nullable_1.New.On(Int), length());
            extents = b.Omitted(statement, 5);
        }
        else if (!carriesSlots && SequentialIoEmitter.FloorLength(Tree, rl.File, rl.Record) is not null)
        {
            // At --std 85 a format 3 SD's record is released no shorter than x of §1985:XI.4.4.3 SR4f (FileModel.ReleaseFloor),
            // so every sort key the rule admitted is inside it; the image is the record area's, cut to that length like the DEPENDING arm's,
            // and carries no extent table (the table describes record-name-1's own image, not the area cut to another length).
            length = () => SequentialIoEmitter.FloorLength(Tree, rl.File, rl.Record)!;
            size = b.New(RuntimeRefs.Nullable_1.New.On(Int), length());
            extents = b.Omitted(statement, 5);
        }
        else
        {
            // GR13b/c (no DEPENDING — incl. a varying m-TO-n SD): the named record's own size; the image renders at
            // exactly that width, so the release carries it — with the record's extent table when it is a
            // variable-length group (D-FRA (v); the DEPENDING arm above sends a record cut to another
            // length, which no table describes). The STATEMENT entry: §2023:14.9.32.4 GR1's phase test.
            length = () => b.Constant(Int, -1);
            size = b.Omitted(statement, 4);
            extents = seqIo.Released.SentExtents(rl.Record) ?? b.Omitted(statement, 5);
        }
        var call = b.Call(statement, null, Key(rl.File), image, b.Constant(Int, min), b.Constant(Int, max), size, extents, slots,
            rl.RangeFailsStatement ? b.Constant(types[7], true) : b.Omitted(statement, 7));
        if (released is null) { body.Add(b.Do(call)); return body.ToImmutable(); }
        // The statement's own success (it returns whether the record reached the sort file) gates the store.
        body.Add(b.If(call, b.Block(
            seqIo.Released.EmitReleasedRecordAlsoAvailable(rl.File, rl.Record, ReleasedRecordEmitter.ReleasedRecord(b, released, length()), seqIo.Released.SentExtents(rl.Record)))));
        return body.ToImmutable();
    }

    /// <summary>Does this SD record GROUP hold a managed-slot leaf (<see cref="SlotWindow.MembersOf"/>) — the question that
    /// sends a record through the store as its transfer image beside its leaf vector? Asked of the slot
    /// leaves and never of <see cref="ImageCapability.extension(DataItem).IsImageCapable"/>, so a group whose image later reads back (the message-tag
    /// image of DESIGN-message-control §4.4) still carries its slots rather than lose them through a FromImage that skips
    /// their positions. An ELEMENTARY pointer-class record is out of line and has no image at all (D-FRA), so it is no case.</summary>
    private static bool HoldsSlots(DataItem record) => record.IsGroup && SlotWindow.MembersOf(record).Any();

    /// <summary>The record range the EC-SORT-MERGE-RELEASE tests use: a variable-length
    /// sort-merge file's smallest and largest record (§2023:13.18.43.4 GR14 / GR19 — integer-2..integer-3 or
    /// integer-4..integer-5, defaulted per GR9/GR10 by <c>FileModel.VaryMin</c>/<c>VaryMax</c>), else 0 and the
    /// fixed record width — §2023:14.9.40.4 GR12b's smaller-than-smallest test applies only "If file-name-1 is
    /// specified with variable-length records".</summary>
    private static (int Min, int Max) RecordRange(SortVaryingInfo? varying, int recordWidth) =>
        varying is { } v ? (v.Min, v.Max) : (0, recordWidth);

    /// <summary>RETURN (ISO §2023:14.9.34): pull the next record in key order into the SD record area (GR3); a varying
    /// SD restores the returned record's length into the DEPENDING item (§2023:13.18.43.4 GR15); INTO then MOVEs the
    /// record area to the receiver (GR5 — skipped when at end); control goes to NOT AT END / AT END (GR3/GR4).
    /// At end the record area is undefined and a further RETURN in the same output procedure is
    /// EC-SORT-MERGE-RETURN (GR3); with that checking off the store deterministically reports at-end again.</summary>
    public ImmutableArray<EmitStmt> EmitReturn(BoundReturn rt)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        var tmp = b.NewLocal(ctx.Names.Next(NameStems.SortRecord), Str);
        var declaration = b.LocalDecl(tmp);
        // The STATEMENT entry — §2023:14.9.34.4 GR1's phase test and GR3's after-at-end test precede the retrieval;
        // the implicit GIVING loop renders the unchecked Return.
        var returned = b.Call(RuntimeRefs.CobolSort.ReturnStatement, null, Key(rt.File), b.AddressOf(b.LocalAt(tmp), EmitRefKind.Out));
        var record = b.Block(Record());
        ImmutableArray<EmitStmt> Record()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            // GR3 — made available in the record area: the returned record IS the current record, at its own length.
            // A record holding managed slots has no character image to distribute: the leaf vector it was released with
            // (RELEASE above) is the record — the tmp image is its one-way placeholder and is not read.
            if (rt.RecordArea is { } area && HoldsSlots(area.Item))
                arm.Add(Tree.Places.WriteGroupLeaves(area, b.Call(RuntimeRefs.CobolSort.LastReturnedSlots, null, Key(rt.File))));
            else arm.AddRange(seqIo.EmitRecordAreaStore(rt.File, rt.RecordArea, b.Load(b.LocalAt(tmp)), b.Load(b.LocalAt(tmp)), b.Call(RuntimeRefs.CobolSort.LastReturnedExtents, null, Key(rt.File))));
            if (rt.Varying is { Depending: { } dep })   // §2023:13.18.43.4 GR15 — the length restored into DEPENDING
                arm.AddRange(numericStore.StoreArith(dep, new NumX(b.Call(RuntimeRefs.CobolSort.LastReturnedLength, null, Key(rt.File)), 0), CobolRounding.Truncation));
            // GR5 b) — RETURN then MOVE THE CURRENT RECORD → identifier-1, the move BOUND by
            // MoveBinder.BindIntoPhrase: its sender is the record area sliced to the
            // §2023:13.18.43.4 GR16 byte count through THE SAME builder both READ arms use, and the
            // MOVE statement's own syntax rules have already been applied to it.
            // X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c: the INTO phrase ran, so its receiver's section runs (D20).
            if (rt.IntoMove is { } intoMove) arm.AddRange(move.Emit(intoMove));
            using (debug.OweAfterAction())
                if (rt.NotAtEnd is { } not)   // reached only on a record returned: the success arm itself
                    arm.AddRange(ConditionalPhrase.Not(b, statements, not, new NotPhraseNodes(null, ComplementsPhrase: false, Gate: null)));
            if (rt.IntoMove is not null) arm.AddRange(debug.LandAfterAction());   // §1985:XV.3.2.4 GR5 d: "immediately after execution of that statement" — NOT AT END is inside it
            return arm.ToImmutable();
        }
        // §2023:14.9.34.4 GR3 — the at end condition: control transfers to imperative-statement-1, and on return from
        // it to the end of the statement. ⚠ The null guard is DEFENSIVE ONLY, and must not become an empty
        // else that reads as licensed: §2023:14.9.34.2 prints the AT END line unbracketed, so the phrase is required
        // and COBOL1850 (SortBinder.BindReturn → StatementPhraseRules.ScreenOmittedRequiredPhrase) rejects the
        // program before codegen. An empty arm here is exactly the wrong answer: control
        // falling through onto a record area the same rule leaves undefined.
        var atEnd = b.Block(rt.AtEnd is { } at ? statements.EmitStatementList(at).Statements : []);
        return [declaration, b.If(returned, record, atEnd)];
    }

    /// <summary>The runtime key-descriptor array for a statement's compile-time key descriptors (offset/length BYTE windows into the SD record image, the class that selects the
    /// comparator and the numeric profile that decodes a numeric window, ISO §2023:14.9.40.3 SR6e / GR5 / GR8), each with its record type's layout when a variable-length
    /// member precedes it (<see cref="KeyedIoEmitter.ContiguousLayout"/>, the one layout that decomposes the record).</summary>
    private EmitExpr Keys(IReadOnlyList<BoundSortMergeKey> keys)
    {
        var b = B;
        var ctor = RuntimeRefs.CobolSort_Key.New;
        var types = ctor.ParameterTypes;
        return b.ArrayInit(RuntimeRefs.Types.CobolSort_Key, [.. keys.Select(k => WithUnit(k, b.New(ctor, b.Constant(Int, k.Offset), b.Constant(Int, k.Length), b.Constant(Flag, k.Descending),
            b.Constant(types[3], (int)KeyClassOf(k.Class)), k.Item is { } item ? Tree.Places.ProfileValue(item) : b.Default(types[4]),
            k.LayoutRecord is { } record ? KeyedIoEmitter.ContiguousLayout(b, Tree.Places, record) : b.Omitted(ctor, 5),
            k.Item?.Pic is { } pic && SendingRef.Normal.FloatChecked(pic) ? b.Constant(Flag, true) : b.Omitted(ctor, 6))))]);

        // The bytes of one character position, stated only where they are not the one byte of every usage but national.
        EmitExpr WithUnit(BoundSortMergeKey k, New key) =>
            k.Unit == 1 ? key : b.ObjectInit(key, b.PropertyInit(RuntimeRefs.CobolSort_Key.Unit, b.Constant(Int, k.Unit)));
    }

    /// <summary>⛔ THE ONE MAPPING between the binder's <see cref="CollatingClass"/> and the runtime's <c>CobolSort.KeyClass</c> — the two enumerations state the SAME ISO rule
    /// (§2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5 select a key's comparator by the key's class), and this exhaustive switch makes a member added to one and not the other a
    /// refusal here rather than a silently mis-emitted comparator.</summary>
    private static CobolSort.KeyClass KeyClassOf(CollatingClass cls) => cls switch
    {
        CollatingClass.Alphanumeric => CobolSort.KeyClass.Alphanumeric,
        CollatingClass.National => CobolSort.KeyClass.National,
        CollatingClass.Boolean => CobolSort.KeyClass.Boolean,
        CollatingClass.Numeric => CobolSort.KeyClass.Numeric,
        _ => throw new ArgumentOutOfRangeException(nameof(cls), cls, "unmapped collating class"),
    };

    /// <summary>A collation argument for a statement's GR5-resolved sequence <paramref name="def"/> (<see cref="ObjectComputerEmit.CollationOf"/>).</summary>
    private EmitExpr? Weights(AlphabetDef? def, bool national) => ObjectComputerEmit.CollationOf(B, ctx.RequiredTree("a statement's collating sequence"), ctx.Data.Configuration, def, national);
}
