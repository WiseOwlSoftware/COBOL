// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>The sequential file-I/O emitter (P7 Step 9j — a real collaborator over the per-unit
/// <see cref="EmitContext"/>): registration (incl. LINAGE/SHARING), OPEN/CLOSE/UNLOCK/WRITE/READ/REWRITE, and
/// the file-I/O common services every I/O verb shares — the post-status USE-declarative hook, the FILE STATUS
/// store (§2023:12.4.5.8.4 GR1 NOTE 1: an inherited GLOBAL file stores into its owner's item, one of the file's clause operands), the
/// record-area image splice, and the RETRY/lock renders KeyedIo consumes.</summary>
internal sealed class SequentialIoEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places,
    DispatchState dispatch, EcState ecState,
    ArithmeticEmitter arith, EcEmitter ec, MoveEmitter move, IStatementSink statements, DebugTriggerEmitter debug, ConditionRenderer conditions)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private OpenCloseEmitter? _openClose;
    /// <summary>OPEN, CLOSE and UNLOCK (ISO §2023:14.9.27, §2023:14.9.6, §2023:14.9.47).</summary>
    internal OpenCloseEmitter OpenClose => _openClose ??= new OpenCloseEmitter(ctx, ec, this);

    private WriteEmitter? _write;
    /// <summary>The sequential WRITE and REWRITE (ISO §2023:14.9.51, §2023:14.9.35).</summary>
    internal WriteEmitter Write => _write ??= new WriteEmitter(ctx, num, move, statements, debug, this);

    private ReadEmitter? _read;
    /// <summary>The sequential READ and the landing of the record it reads (ISO §2023:14.9.30).</summary>
    internal ReadEmitter Read => _read ??= new ReadEmitter(ctx, places, arith, move, statements, debug, this);

    private ReleasedRecordEmitter? _released;
    /// <summary>The record a WRITE, REWRITE or RELEASE releases, and where it is also available (ISO §2023:14.9.51.4 GR4).</summary>
    internal ReleasedRecordEmitter Released => _released ??= new ReleasedRecordEmitter(ctx, places, this);

    private FileRegistrationEmitter? _registration;
    /// <summary>The registration of a file connector with the runtime: its organization, record areas, LINAGE, sharing and code set.</summary>
    internal FileRegistrationEmitter Registration => _registration ??= new FileRegistrationEmitter(ctx, places, conditions, this);

    /// <summary>The declarative hook after a verb's FILE STATUS store (GR6 — after the standard status routine,
    /// BEFORE the statement's phrase branches). A statement with ENABLED EC-I-O checking for this file (>>TURN,
    /// ISO §2023:7.3.25) calls the EC-aware <c>__IoCheckEc</c> variant instead — same F1 behavior plus the §2023:9.1.13.1
    /// status→EC raise, F3 selection and fatal default, returning a RESUME transfer pc when a declarative's
    /// RESUME redirected control (§2023:14.9.33). A no-op for a declarative-free, checking-off program.
    /// <para><paramref name="notNormalLabel"/> is the ENCLOSING STATEMENT'S end label, supplied only by the
    /// SORT/MERGE implicit transfers (§2023:14.9.40.4 GR12/GR15, §2023:14.9.24.4 GR7/GR12): there the I-O the declarative
    /// was invoked from is not a statement of the program at all, so §2023:14.9.33.4 GR2a 1's "the applicable
    /// statement is the one in which the exception condition was raised" is the SORT/MERGE itself, and a
    /// declarative that ends in RESUME AT NEXT STATEMENT has to leave the whole statement rather than fall into
    /// its next implicit transfer; MERGE's GR7/GR12 also key on a procedure that "completes normally", so a
    /// not-normal fall-off lands here too. For SORT §2023:14.9.40.4 GR17 says it outright for every USE procedure — "If a
    /// USE procedure invoked while a format 1 SORT statement is active does not complete normally, the SORT statement
    /// is terminated" — and that rule is answered before this arm is reached: the declarative's <c>__RunUse</c>
    /// throws the SORT's termination signal (<c>CobolSort.AfterUseProcedure</c>), so for a SORT this
    /// arm lands only an exception-checking PERFORM handler's RESUME, which is not a USE procedure. Returns whether
    /// that arm was emitted, so the caller emits the label only when something jumps to it.</para>
    /// <para>The hook does NOT tell the selector which verb raised: §2023:14.9.49.4 GR6's tiers are the same for
    /// every I-O statement and at every edition (the determination is on <see cref="UseTierEmitter"/>),
    /// and the only per-statement inputs are the phrases it wrote, which are the flags
    /// below.</para></summary>
    /// <para>⛔ THE RESULT CARRIES THE NOT-PHRASE GATE. A raised-and-handled nonfatal condition on a
    /// SUCCESSFUL statement (EC-I-O-WARNING on a '0x' status) runs the WHEN / USE and then "the imperative-statement in
    /// [the NOT] phrase is not executed" (§2023:14.6.13.1.4 2)/3); §2023:9.1.14 item 2 gives the NOT INVALID KEY phrase to a
    /// successful completion that nothing interrupted). <see cref="UseHookResult.NotPhraseGate"/> is the C#
    /// condition a statement's NOT phrase must also satisfy — null where no EC hook can interrupt it.
    /// <paramref name="successArm"/> is a call from a statement's SUCCESS branch (a sequential READ, whose failure
    /// branch owns the plain hook): only the EC bridge can raise there, so nothing is emitted without an EC-I-O
    /// mask.</para></summary>
    /// <para>⛔ §2023:14.6.13.1.3 ITEM 8's ROLLBACK is the one rule <see cref="Item8Applies"/>,
    /// <see cref="EmitItem8Question"/> and <see cref="EmitItem8Rollback"/> state: every
    /// arm below asks its question before the declarative dispatch and runs the ROLLBACK after it, before a RESUME
    /// transfers control or DOC-A.1-103 ends the run unit.</para>
    public UseHookResult EmitUseHook(FileModel file, string verb, bool atEndHandled = false, bool invalidKeyHandled = false,
        bool onExceptionHandled = false, string? notNormalLabel = null, bool sortMergeTransfer = false, bool verbDisposes = false,
        string? useCompletedVar = null, bool successArm = false)
    {
        var w = ctx.Writer;
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        var key = FileDoors.Key(ctx, b, file);
        return Hook();

        // Item 8's question where no EC-I-O name is enabled for the file at this statement (checking not enabled), or
        // null — nothing emitted — where item 8 cannot apply.
        Local? Item8Question() => Item8Applies(file, sortMergeTransfer, onExceptionHandled, successArm)
            ? EmitItem8Question(b, key, b.Constant(Flag, false))
            : null;

        // The hook proper: every arm ends in its UseHookResult (the parameters are the method's own).
        UseHookResult Hook()
        {
            if (successArm && ec.IoMaskFor(file) == 0) return default;
            // sortMergeTransfer / verbDisposes / useCompletedVar — the SORT/MERGE implicit transfers only. sortMergeTransfer
            // defers the uncovered-fatal termination to the verb's own disposition (the GIVING WRITE boundary) and turns item 8 off;
            // verbDisposes (2023 only, EcEmitter.SortMergeDisposesFatalConditions)
            // tells __IoCheckEc that the VERB's rules dispose of a fatal status (§2023:14.6.13.1.3 GR2 precedes 5)/7)), so
            // it must not end the run unit; useCompletedVar, where the verb's rule turns on it, declares a bool that is
            // true when an applicable procedure ran and completed normally (§2023:14.9.24.4 GR7a, GR12 a)/b)). A
            // not-normal completion never reaches the declaration: the notNormalLabel jump and the RESUME transfer
            // above it have already left.
            void Completed(EmitExpr value)
            {
                if (useCompletedVar is { } name)
                    w.Node(b.Commented(b.LocalDecl(b.NewLocal(name, Flag), value), "an applicable USE procedure ran and completed normally"));
            }
            // §2023:14.6.13.1.2 #1: a declarative that executes a RESUME does not complete normally. The ≥ 0 arm above
            // each of these already leaves the statement (a transfer of control), so the arm this adds is the
            // RESUME AT NEXT STATEMENT one, which otherwise falls through into the rest of the enclosing statement.
            void NotNormal(int id)
            {
                if (notNormalLabel is null) return;
                foreach (var statement in FileDoors.Statements(w, b, $"if ({RuntimeApi.Access.DispatchResultTerminatesSortMerge}(__ior{id})) goto {notNormalLabel};"
                    + "   // the procedure did not complete normally (§2023:14.6.13.1.2 #1) — the SORT/MERGE statement ends (§2023:14.9.33.4 GR2 a) 1.; §2023:14.9.24.4 GR7, GR12)"))
                    w.Node(statement);
            }
            if (ec.IoMaskFor(file) is not 0 and var mask)
            {
                var (id, result) = EmitIoCheckEc(b, key, file, mask, atEndHandled, invalidKeyHandled, onExceptionHandled,
                    sortMergeTransfer, verbDisposes, successArm);
                NotNormal(id);
                Completed(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(result)), b.Constant(Int, Runtime.Exceptions.DispatchResult.Normal)),
                    b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(result)), b.Constant(Int, Runtime.Exceptions.DispatchResult.HandledNonfatal))));
                // Checking enabled for THIS status's condition has already terminated (or dispatched) inside __IoCheckEc;
                // what reaches here with NoHandler is a status whose condition is not enabled. Under __verbRule an
                // ENABLED fatal condition with no procedure returns NoHandler too (the verb disposes of it, §2023:14.6.13.1.3
                // 2)), so a SORT/MERGE transfer adds the "not enabled" half an explicit statement gets from that throw.
                string noHandler = $"__ior{id} == {RuntimeApi.Access.DispatchResultNoHandler}";
                string notEnabled = $"!{CheckingEnabled(FileKeyExpr(file), mask)}";
                return new UseHookResult(notNormalLabel is not null, $"__ior{id} == {RuntimeApi.Access.DispatchResultNormal}",
                    Uncovered(verbDisposes ? $"{noHandler} && {notEnabled}" : noHandler));
            }
            if (!ctx.Element.UseDecls)
            {
                EmitItem8Rollback(b, Item8Question());   // no declarative: the question and the ROLLBACK are adjacent
                Completed(b.Constant(Flag, false));
                return new UseHookResult(false, null, Uncovered(null));
            }
            // An ON EXCEPTION phrase is the statement's own handler for EVERY unsuccessful family (§2023:14.9.10.4
            // GR20c) — no declarative runs, and the plain path has no EC to raise, so the hook is a no-op (item 1
            // processes the condition, so item 8 is never reached: Item8Applies).
            if (onExceptionHandled) { Completed(b.Constant(Flag, false)); return default; }
            // The plain format 1 hook: the question, the selection, item 8's ROLLBACK and the RESUME transfer, written once
            // (EmitPlainIoCheck) for this file and for another element's (EmitForeignFileIoCheck). The termination below
            // turns on whether a procedure ran, so the answer is captured when the file has no FILE STATUS clause.
            var plain = EmitPlainIoCheck(b, key, Item8Question(), atEndHandled, invalidKeyHandled, useCompletedVar,
                needRan: file.FileStatusOperand is null);
            if (plain.EcId is { } plainId)
            {
                NotNormal(plainId);
                Completed(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(plain.Result!)), b.Constant(Int, Runtime.Exceptions.DispatchResult.Normal)));
                return new UseHookResult(notNormalLabel is not null, null, Uncovered($"__ior{plainId} == {RuntimeApi.Access.DispatchResultNoHandler}"));
            }
            return new UseHookResult(false, null, Uncovered(plain.RanVar is null ? null : $"!{plain.RanVar}"));

            // ⛔ A FATAL I-O STATUS WITH NEITHER A FILE STATUS CLAUSE NOR AN APPLICABLE USE PROCEDURE TERMINATES THE RUN
            // UNIT (Annex A.1 item 103, docs/CONFORMANCE.md DOC-A.1-103). §2023:9.1.13.1 leaves the action
            // after a fatal exception condition to the implementor — "The implementor may either continue or terminate the
            // execution of the run unit" — and CLAUDE.md rule 1 takes GnuCOBOL's, whose default error handler ends the run
            // unit when the file has no FILE STATUS clause (cobc/codegen.c). A program that wrote a FILE STATUS clause sees
            // the status and carries on; so does one with an applicable USE procedure (`noProcedure` is the C# test that
            // none ran), and a statement's own ON EXCEPTION phrase covers every family (§2023:14.9.10.4 GR20c: the early
            // return above). The test is on the STATUS VALUE (§2023:9.1.13.1 fatal classes) and the CLAUSE, both fixed per
            // file at compile time, so a program whose files all carry FILE STATUS emits nothing new.
            // ⛔ A SORT/MERGE IMPLICIT TRANSFER (`sortMergeTransfer`) ASKS THE SAME QUESTION, AT EVERY EDITION. Each as-if
            // statement is performed "as if" that statement "had been executed" (§2023:14.9.40.4 GR12, GR15; §2023:14.9.24.4 GR7,
            // GR12), so §2023:9.1.13.1's action for its fatal status is the one the explicit statement gets; the verb's rules
            // say what becomes of the SORT/MERGE when the run unit continues. The verb's disposition
            // (SortEmitter.EmitDisposition) emits the termination AFTER its one rule that continues past a status nothing
            // covers (the GIVING WRITE's boundary), so for it this hook RETURNS the condition rather than emitting it.
            UncoveredFatal? Uncovered(string? noProcedure)
            {
                if (file.FileStatusOperand is not null || onExceptionHandled || successArm) return null;
                if (sortMergeTransfer) return new UncoveredFatal(noProcedure);
                EmitUncoveredFatalTermination(file, verb, noProcedure);
                return null;
            }
        }
    }

    /// <summary>⛔ THE PLAIN FORMAT 1 HOOK, WRITTEN ONCE: the selection of a statement's USE procedure by the
    /// file's I-O status where no EC-I-O name is enabled for it at the statement — the <c>__IoCheck</c> call (the file-name
    /// tier, the open-mode tier and the GR4 b) outward GLOBAL walk of §2023:14.9.49.4, whichever file it is asked about), item
    /// 8's ROLLBACK after it (<paramref name="item8"/>, <see cref="EmitItem8Question"/>'s bool or null: after the
    /// declarative, before the transfer) and the RESUME transfer. Used by <see cref="EmitUseHook"/> for the statement's own
    /// file and by <see cref="EmitForeignFileIoCheck"/> for another element's, so the two cannot drift.
    /// <para>The EC-model <c>__IoCheck</c> returns the declarative's RESUME action, consumed exactly like the
    /// <c>__IoCheckEc</c> arm's (a void call would discard it and swallow RESUME AT); the id of its
    /// <c>__ior</c> variable is the result's <see cref="PlainIoCheck.EcId"/>. The non-EC form cannot report a resume
    /// action and does not need to: RESUME is a §2023:14.9.33 statement of the EC model, so a group without it has no declarative
    /// that can end in one. It answers only whether a procedure ran (and, returning, completed normally): captured into
    /// <paramref name="ranVar"/> (else a generated <see cref="PlainIoCheck.RanVar"/> when <paramref name="needRan"/>), and
    /// discarded when neither is wanted.</para></summary>
    private PlainIoCheck EmitPlainIoCheck(EmitBuilder b, EmitExpr key, Local? item8, bool atEnd, bool invalidKey, string? ranVar, bool needRan)
    {
        var w = ctx.Writer;
        var call = IoCheckCall(b, key, atEnd, invalidKey);
        if (ecState.Active)
        {
            int id = ctx.Names.NextEc();
            var result = b.NewLocal($"__ior{id}", Int);
            w.Node(b.LocalDecl(result, call));
            EmitItem8Rollback(b, item8);
            foreach (var statement in FileDoors.Statements(w, b, dispatch.ResumeTransfer($"__ior{id}"))) w.Node(statement);
            return new PlainIoCheck(id, null, result);
        }
        if (ranVar is null && needRan) ranVar = $"__ran{ctx.Names.NextEc()}";
        if (ranVar is not null) w.Node(b.Commented(b.LocalDecl(b.NewLocal(ranVar, Flag), call), "an applicable USE procedure ran and completed normally"));
        else w.Node(b.Do(call));
        EmitItem8Rollback(b, item8);
        return new PlainIoCheck(null, ranVar);
    }

    /// <summary>The call of the generated <c>__IoCheck(file, atEnd, invalidKey)</c>: a member of the program class, or the local function of an object's method (one identity per
    /// method, <see cref="DispatchState.IoCheckFunction"/>).</summary>
    private EmitExpr IoCheckCall(EmitBuilder b, EmitExpr key, bool atEnd, bool invalidKey)
    {
        EmitType returns = ecState.Active ? Int : Flag;
        if (ctx.UseMachineryOwner is not { } self)
            return b.CallLocal(dispatch.IoCheckFunction(b, returns), key, b.Constant(Flag, atEnd), b.Constant(Flag, invalidKey));
        return b.Call(new MethodRef(self, "__IoCheck", [Str, Flag, Flag], returns, false, 0), b.Load(b.ThisAt(self)), key, b.Constant(Flag, atEnd), b.Constant(Flag, invalidKey));
    }

    /// <summary>What <see cref="EmitPlainIoCheck"/> left behind: the <c>__ior</c> id under the EC model, else the bool that
    /// a procedure ran (null when not wanted).</summary>
    private readonly record struct PlainIoCheck(int? EcId, string? RanVar, Local? Result = null);

    /// <summary>The EC-I-O raise of one statement on one file: the <c>__IoCheckEc</c> call under the statement's mask for
    /// the file and the transfer a declarative's RESUME asks for. Returns the call's id (<c>__ior</c>id). The literals
    /// travel whenever ANY pair for the file carries WITH LOCATION; <c>__locMask</c> decides PER RAISED NAME inside
    /// <c>__IoCheckEc</c> (§2023:15.32.3 RV1 per-condition — kb/Work R06). Item 8's question is asked before the call, under
    /// the statement's own checking for the raised name, and its ROLLBACK runs after it, before the transfer
    /// (<see cref="Item8Applies"/>; <paramref name="file"/> null is another element's file, whose commit control only
    /// the runtime knows).</summary>
    private (int Id, Local Result) EmitIoCheckEc(EmitBuilder b, EmitExpr key, FileModel? file, int mask, bool atEnd, bool invalidKey, bool onException,
        bool sortMergeTransfer, bool verbDisposes, bool successArm)
    {
        var w = ctx.Writer;
        Local? item8 = Item8Applies(file, sortMergeTransfer, onException, successArm)
            ? EmitItem8Question(b, key, CheckingEnabled(b, key, mask))
            : null;
        int id = ctx.Names.NextEc();
        int locMask = ec.IoLocMaskFor(file);
        var (stmt, loc) = locMask != 0
            ? (b.Constant(Str, ecState.Info!.StatementName), b.Constant(Str, ecState.Info!.Location))
            : (b.Constant(Str, null), b.Constant(Str, null));
        var result = b.NewLocal($"__ior{id}", Int);
        if (ctx.UseMachineryOwner is { } self)
            w.Node(b.LocalDecl(result, b.Call(new MethodRef(self, "__IoCheckEc", [Str, Flag, Flag, Flag, Int, Int, Str, Str, Flag], Int, false, 0), b.Load(b.ThisAt(self)),
                key, b.Constant(Flag, atEnd), b.Constant(Flag, invalidKey), b.Constant(Flag, onException), b.Constant(Int, mask), b.Constant(Int, locMask), stmt, loc,
                b.Constant(Flag, verbDisposes))));
        else
            // an object's method declares __IoCheckEc as text beside its other members (EcEmitter), so its call is the door's
            w.Node(b.LocalDecl(result, FileDoors.Expr(b, $"__IoCheckEc({EmitHole.Text(key)}, {(atEnd ? "true" : "false")}, "
                + $"{(invalidKey ? "true" : "false")}, {(onException ? "true" : "false")}, {mask}, {locMask}, {(locMask != 0 ? CsLiteral(ecState.Info!.StatementName) : "null")}, "
                + $"{(locMask != 0 ? CsLiteral(ecState.Info!.Location) : "null")}{(verbDisposes ? ", __verbRule: true" : "")})", Int)));
        EmitItem8Rollback(b, item8);
        foreach (var statement in FileDoors.Statements(w, b, dispatch.ResumeTransfer($"__ior{id}"))) w.Node(statement);
        return (id, result);
    }

    /// <summary>The C# test that checking for the EC-I-O condition the file's last operation raised is enabled at this
    /// statement: the raised name's bit in the statement's <paramref name="mask"/> for the file — the
    /// <c>__en</c> the generated <c>__IoCheckEc</c> computes for the same status.</summary>
    private static string CheckingEnabled(string fileKey, int mask) =>
        $"(({mask} & {RuntimeApi.Access.ExceptionCatalogIoBit}({RuntimeApi.FileIoConditionName(fileKey)} ?? \"\")) != 0)";

    /// <summary>⛔ §2023:14.6.13.1.3 ITEM 8's ROLLBACK — THE ONE RULE, written once.
    /// <i>"If checking for the exception condition is not enabled, the implementor defines whether or not execution will
    /// continue … However, if there is a fatal exception condition for a file subject to an active APPLY COMMIT clause,
    /// then a ROLLBACK statement is executed unconditionally."</i> Its three parts, each a place in the hook:
    /// <list type="bullet">
    /// <item><b>Where it can apply</b> (this method, compile-time facts): never on a SORT/MERGE implicit transfer
    /// (<paramref name="sortMergeTransfer"/>; item 2, <i>"If the executed statement is a MERGE or SORT statement, then the
    /// rules for those statements apply"</i>, so item 8 is never reached), never where the statement's ON EXCEPTION
    /// phrase processes the condition (item 1; §2023:14.9.10.4 GR20c), never on a success arm (no fatal status), and on an
    /// explicit statement only for a keyed file the element's clause names. <paramref name="file"/> null is another
    /// element's file (a refused COMMIT or ROLLBACK, <see cref="EmitForeignFileIoCheck"/>): the runtime decides.</item>
    /// <item><b>The question</b> (<see cref="EmitItem8Question"/>), asked at the RAISE, before any declarative runs:
    /// checking for the condition not enabled (an enabled one is items 4-7's: the run unit terminates, whose §2023:14.6.12
    /// rollback is the termination's, or a RESUME continues with no ROLLBACK, item 4 NOTE 1, item 5 NOTE 2), the status
    /// fatal, the file under commit control. Asked later, a declarative's own CLOSE of the file would have replaced the
    /// status the condition was raised for.</item>
    /// <item><b>The ROLLBACK</b> (<see cref="EmitItem8Rollback"/>), after the declarative (item 3 sends the fatal EC-I-O
    /// condition to §2023:9.1.13's rules first) and BEFORE a RESUME transfers control or DOC-A.1-103 ends the run unit, so
    /// no exit from the hook skips it.</item>
    /// </list></summary>
    private static bool Item8Applies(FileModel? file, bool sortMergeTransfer, bool onExceptionHandled, bool successArm) =>
        !sortMergeTransfer && !onExceptionHandled && !successArm && (file is null || file.SubjectToApplyCommit);

    /// <summary>Item 8's question (<see cref="Item8Applies"/>), asked at the raise: declares and returns the bool that the
    /// ROLLBACK is due. <paramref name="checkingEnabled"/> is the C# test that checking for the raised condition is
    /// enabled at the statement.</summary>
    private Local EmitItem8Question(EmitBuilder b, EmitExpr key, EmitExpr checkingEnabled)
    {
        var due = b.NewLocal($"__item8_{ctx.Names.NextEc()}", Flag);
        ctx.Writer.Node(b.Commented(b.LocalDecl(due, b.Call(RuntimeRefs.CobolFile.RollbackDueOnFatal, null, key, checkingEnabled)), "ISO §2023:14.6.13.1.3 item 8, asked at the raise"));
        return due;
    }

    /// <summary>The test that checking for the EC-I-O condition the file's last operation raised is enabled at the statement (<see cref="CheckingEnabled(string, int)"/>'s nodes).</summary>
    private static EmitExpr CheckingEnabled(EmitBuilder b, EmitExpr key, int mask) =>
        b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, b.Constant(Int, mask),
            b.Call(RuntimeRefs.ExceptionCatalog.IoBit, null, b.Coalesce(b.Call(RuntimeRefs.CobolFile.IoConditionName, null, key), b.Constant(Str, "")))), b.Constant(Int, 0));

    /// <summary>Item 8's ROLLBACK (<see cref="Item8Applies"/>): after the declarative, before any transfer; nothing when
    /// <paramref name="due"/> is null (item 8 cannot apply).</summary>
    private void EmitItem8Rollback(EmitBuilder b, Local? due)
    {
        if (due is not null) ctx.Writer.Node(b.Commented(b.If(b.Load(b.LocalAt(due)), b.Block(b.Do(b.Call(RuntimeRefs.CobolFile.RollbackOnFatal, null)))), "ISO §2023:14.6.13.1.3 item 8"));
    }

    /// <summary>⛔ A FATAL I-O STATUS ON A FILE THIS ELEMENT DOES NOT DESCRIBE:
    /// the file of another element's APPLY COMMIT clause whose COMMIT or ROLLBACK the medium refused, named at run
    /// time by <paramref name="key"/>. Its EC-I-O condition is raised through <c>__IoCheckEc</c> when checking for
    /// it is enabled at the statement for it: by a directive that names no file (<see cref="EcEmitter.IoMaskFor"/> of no
    /// file) or, when this element can name the file (<paramref name="named"/>, a container's GLOBAL file), by the
    /// directives that name it too (<see cref="EcEmitter.IoMaskFor"/> of the file; §2023:7.3.25.4 GR6/GR8: "if file-name-1 is
    /// specified, checking is enabled only for exception conditions associated with that file-name"). Item 8's ROLLBACK
    /// is emitted in both arms (<see cref="Item8Applies"/>).
    /// <para>⛔ THIS ELEMENT'S FORMAT 1 DECLARATIVES APPLY TO THE FOREIGN FILE WITH OR WITHOUT CHECKING.
    /// Format 1 USE selection follows the I-O status, never EC checking (§2023:14.6.13.1.1: "if checking for EC-I-O exception
    /// conditions is not enabled, there is no link between EC-I-O exception conditions and I-O status values"; its NOTE 1,
    /// "I-O status indicators are always enabled and cannot be turned off"), and the candidates are the declaratives of the
    /// source element that contains the statement and then its containers' GLOBAL ones (§2023:14.9.49.4 GR4 a), b)), among which
    /// GR6 a) runs a file-name USE when its condition occurs and GR6 b)-e) an open-mode USE for "any file open in the I-O
    /// mode" (and the other modes), a phrase that names no element. So with checking not enabled the plain format 1 hook
    /// (<see cref="EmitPlainIoCheck"/>, the one <see cref="EmitUseHook"/> writes for an own file) selects it, the
    /// file-name tier when this element names the file (a containing element's GLOBAL file) and the open-mode tier by the
    /// file's open mode; only a unit with no format 1 declarative has nothing to select.</para>
    /// Returns the C# test that no declarative qualified (the run unit then ends under DOC-A.1-103 unless an element gives
    /// the file a FILE STATUS item), or null when nothing could qualify.</summary>
    public string? EmitForeignFileIoCheck(EmitExpr key, FileModel? named = null)
    {
        var w = ctx.Writer;
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        if (ec.IoMaskFor(named) is not (not 0 and var mask))
        {
            var item8 = EmitItem8Question(b, key, b.Constant(Flag, false));
            if (!ctx.Element.UseDecls)
            {
                EmitItem8Rollback(b, item8);   // no declarative: question and ROLLBACK adjacent
                return null;
            }
            var plain = EmitPlainIoCheck(b, key, item8, atEnd: false, invalidKey: false, ranVar: null, needRan: true);
            return plain.EcId is { } plainId ? $"__ior{plainId} == {RuntimeApi.Access.DispatchResultNoHandler}" : $"!{plain.RanVar}";
        }
        var (id, _) = EmitIoCheckEc(b, key, named, mask, atEnd: false, invalidKey: false, onException: false,
            sortMergeTransfer: false, verbDisposes: false, successArm: false);
        return $"__ior{id} == {RuntimeApi.Access.DispatchResultNoHandler}";
    }

    /// <summary>Does a directive that NAMES <paramref name="file"/> (a container's GLOBAL file this element can name) make
    /// the checking of its refusal differ from the checking of an unnamed foreign file — a different EC-I-O mask or
    /// WITH LOCATION mask at the statement (§2023:7.3.25.4 GR6/GR8)? Only then does the refusal of that file need its own arm
    /// (<see cref="EmitForeignFileIoCheck"/> with <c>named</c>); otherwise the unnamed foreign arm is byte-identical.</summary>
    public bool ForeignFileCheckedApart(FileModel file) =>
        ec.IoMaskFor(file) != ec.IoMaskFor(null) || ec.IoLocMaskFor(file) != ec.IoLocMaskFor(null);

    /// <summary>⛔ THE ONE RENDERING OF DOC-A.1-103's ABNORMAL TERMINATION: a FATAL I-O status
    /// (§2023:9.1.13.1) on a file whose unsuccessful statement nothing covered ends the run unit through
    /// <c>CobolFile.TerminateOnUncoveredFatalStatus</c>. <paramref name="noProcedure"/> is the C# test that nothing
    /// covered it (null: nothing could). Called by every explicit statement's hook (<see cref="EmitUseHook"/>) and by the
    /// SORT/MERGE implicit transfers' disposition; <paramref name="verb"/> names the statement in the message.</summary>
    internal void EmitUncoveredFatalTermination(FileModel file, string verb, string? noProcedure)
    {
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        var key = FileDoors.Key(ctx, b, file);
        var fatal = IoStatusClass.Fatal(b, b.Call(RuntimeRefs.CobolFile.Status, null, key));
        var cond = noProcedure is null ? fatal : b.Logical(LogicalOp.AndAlso, fatal, FileDoors.Condition(b, noProcedure));
        ctx.Writer.Node(b.If(cond, b.Block(b.Do(b.Call(RuntimeRefs.CobolFile.TerminateOnUncoveredFatalStatus, null, key, b.Constant(Str, verb))))));
    }

    /// <summary>A NOT phrase's body (rendered by <see cref="ConditionalPhrase.EmitNot"/>), behind <see cref="UseHookResult.NotPhraseGate"/> when the statement's hook can
    /// interrupt a successful completion — else the bare list, so a build with no enabled EC-I-O
    /// name emits byte-identical text. It takes the whole <paramref name="hook"/>, never its gate string: a caller
    /// with no hook to pass cannot render a NOT phrase here, so the gate cannot be dropped on the way.</summary>
    internal void EmitNotPhrase(UseHookResult hook, IReadOnlyList<BoundStatement> body)
    {
        var w = ctx.Writer;
        var b = FileDoors.Builder(ctx);
        using var family = b.Family(EmitFamily.FileInputOutput);
        foreach (var statement in ConditionalPhrase.Not(w, b, statements, body, new NotPhraseNodes(null, ComplementsPhrase: false, FileDoors.Gate(b, hook)))) w.Node(statement);
    }



    /// <summary>What <see cref="EmitUseHook"/> tells its statement: whether the hook can leave the statement by a
    /// transfer the USE-procedure's completion rules turn on (<see cref="Terminable"/>, the SORT/MERGE
    /// implicit transfers), and the C# condition the statement's NOT phrase must also satisfy
    /// (<see cref="NotPhraseGate"/> — null when no EC-I-O hook can interrupt a success).
    /// <para><see cref="Uncovered"/> is set for the SORT/MERGE implicit transfers only: the question
    /// DOC-A.1-103 asks of a fatal status, which the verb's disposition renders; null when the file's FILE STATUS
    /// clause covers the status. An explicit statement's hook renders that termination itself.</para></summary>
    internal readonly record struct UseHookResult(bool Terminable, string? NotPhraseGate, UncoveredFatal? Uncovered = null);

    /// <summary>DOC-A.1-103's "nothing covers this status" for a file with no FILE STATUS clause:
    /// <see cref="NoProcedure"/> is the C# test that no USE procedure applied and no checking is enabled for the raised
    /// condition, or null when nothing could apply (the unit has no declaratives) — the argument
    /// <see cref="EmitUncoveredFatalTermination"/> takes.</summary>
    internal readonly record struct UncoveredFatal(string? NoProcedure);

    /// <summary>The C# <c>int</c> expression for one LINAGE clause operand (ISO §2023:13.18.34.4 GR6): the fixed literal
    /// (GR6 a), or the data item's current value (GR6 b — scale 0 by SR2's elementary-unsigned-integer rule, with
    /// a defensive rescale). A declared data-name that does not resolve to storage fails loud (§1.4).
    /// <para><paramref name="absent"/> is what an OMITTED phrase renders, and it is the caller's decision because
    /// the standard gives the two kinds of omission different meanings: §2023:13.18.34.4 GR1 says the
    /// TOP and BOTTOM values ARE zero when their phrases are absent, so <c>"0"</c> is their value; an absent
    /// FOOTING phrase has no value at all — GR1's <i>"If the FOOTING phrase is not specified, no end-of-page
    /// condition independent of the page overflow condition exists"</i> — so it renders <c>"null"</c> and GR6
    /// b) 2's value rule applies to every footing start that IS specified, zero included.</para></summary>
    internal string LinageOpExpr(LinageOperand? op, string absent)
    {
        if (op is null) return absent;
        if (op.Literal is { } lit) return lit.ToString();
        if (op.Item is { } item && places.OccurrenceOf(item, op.Subscripts) is { } p)
            // The integer landing (a P-scaled or unsigned-wide item by VALUE), then the ONE saturating narrowing
            // — a bare `(int)` wrapped a 10-digit LINAGE value back into a small page.
            return RuntimeApi.HostInt32(NumericRenderer.Align(num.FieldNum(p), 0));
        return LoudValue("int", $"LINAGE operand '{op.DataName}' is not resolvable to storage (ISO §2023:13.18.34.3 SR2)");
    }

    /// <summary>⛔ THE ONE rendering of a bound SHARING mode as the runtime <c>FileSharing</c> enum member
    /// (Phase 4d). <c>internal</c> rather than private because the SORT/MERGE implicit opens name a sharing mode
    /// too — §2023:14.9.40.4 GR12a/GR15 a) and §2023:14.9.24.4 GR7a/GR12 a) render "as if an OPEN statement with the
    /// … SHARING WITH READ ONLY / NO OTHER phrase" — and a second copy of this switch is a second place a new
    /// <see cref="SharingMode"/> member could be forgotten. The file-control registration
    /// (<see cref="EmitSharingRegistration"/>) calls it too, once it has rendered <see cref="SharingMode.None"/> itself
    /// as the undetermined implementor default. <see cref="SharingMode.None"/> names no mode to open a file in, so it
    /// reaches this switch only through a caller's bug, and that bug fails loudly here instead of opening the file
    /// ALL OTHER.</summary>
    internal static string RuntimeSharing(SharingMode m) => m switch
    {
        SharingMode.AllOther => $"{RuntimeApi.Access.FileSharingAllOther}",
        SharingMode.NoOther => $"{RuntimeApi.Access.FileSharingNoOther}",
        SharingMode.ReadOnly => $"{RuntimeApi.Access.FileSharingReadOnly}",
        _ => throw new InvalidOperationException($"SharingMode.{m} names no sharing mode to open a file in (kb/Work PB6343)"),
    };

    /// <summary>Render a bound RETRY phrase (ISO §2023:14.7.9) to the runtime <c>(FileRetryKind, int amount)</c> pair.
    /// FOREVER carries no expression. The two that do are governed by DIFFERENT rounding rules and must keep
    /// separate renderings — this is one clause with two arms, not one helper serving both:
    /// <list type="bullet">
    /// <item>TIMES — §2023:14.7.9.3 GR1: "if arithmetic-expression-1 does not evaluate to an integer, the value …
    /// is rounded up to the next whole number", so <c>RETRY 1.5 TIMES</c> is TWO re-attempts. That round-up is
    /// the shared rule <see cref="NumericRenderer.AlignRoundedUp"/> owns (ALLOCATE §2023:14.9.3.4 GR1 is its only
    /// sibling).</item>
    /// <item>SECONDS — §2023:14.7.9.3 GR2 instead stores the timeout period through an implicit COMPUTE WITHOUT the
    /// ROUNDED phrase into a 9(n)V9(m) temporary, i.e. TRUNCATION at the implementor's m. WiseOwl COBOL's
    /// determination is n = 1, m = 0 with a maximum meaningful value of 0 (A.1 item 166, docs/CONFORMANCE.md
    /// §7), so the amount is clamped to a zero-length period at the runtime and is inert — but it is still
    /// PASSED, because it is the GR4a screen input, and it is still rendered by the truncating
    /// <see cref="NumericRenderer.Align"/>, because merging the two arms would re-merge the two rules.</item>
    /// </list></summary>
    public (string Kind, string Amount) RenderRetry(RetrySpec? retry) => retry switch
    {
        null => ($"{RuntimeApi.Access.FileRetryKindNone}", "0"),
        { Kind: RetryKind.Forever } => ($"{RuntimeApi.Access.FileRetryKindForever}", "0"),
        { Kind: RetryKind.Seconds } => ($"{RuntimeApi.Access.FileRetryKindSeconds}", RetrySeconds(retry.Amount)),
        _ => ($"{RuntimeApi.Access.FileRetryKindTimes}", RetryTimes(retry.Amount)),
    };

    /// <summary>§2023:14.7.9.3 GR1 — the n-TIMES count, ROUNDED UP to the next whole number, as a <c>long</c> through the
    /// saturating <c>RuntimeApi.HostInt64</c> (an <c>(int)</c> cast would make 4294967297 ONE re-attempt, turn
    /// [2^31, 2^32) negative — which GR4 a) then screened as "negative" — and be CS0221 on a literal).</summary>
    private string RetryTimes(BoundExpr? amount) =>
        amount is null ? "0"
        : RuntimeApi.HostInt64(NumericRenderer.AlignRoundedUp(num.Render(amount, ReceiverContext.None)));

    /// <summary>§2023:14.7.9.3 GR2 — the timeout period, truncated to the implementor's m (= 0).</summary>
    private string RetrySeconds(BoundExpr? amount) =>
        amount is null ? "0"
        : RuntimeApi.HostInt64(NumericRenderer.Align(num.Render(amount, ReceiverContext.None), 0));

    /// <summary>Map a bound lock-RETENTION phrase (§2023:14.9.30.2 bracket 2) to the runtime <c>FileRecordLock</c>
    /// enum member (Phase 4d). IGNORING LOCK is NOT here — it is bracket 1 and travels as its own bool argument,
    /// because §2023:5.2.6.1 lets a READ select from both brackets at once.</summary>
    public static string RuntimeRecordLock(BoundRecordLock l) => l switch
    {
        BoundRecordLock.WithLock => $"{RuntimeApi.Access.FileRecordLockWithLock}",
        BoundRecordLock.WithNoLock => $"{RuntimeApi.Access.FileRecordLockWithNoLock}",
        _ => $"{RuntimeApi.Access.FileRecordLockNone}",
    };

    /// <summary><see cref="EmitInvalid"/> as nodes: the INVALID KEY / NOT INVALID KEY pair over the status local <paramref name="st"/> (§2023:9.1.14), through <see cref="ConditionalPhrase.Pair"/>.</summary>
    internal System.Collections.Immutable.ImmutableArray<EmitStmt> InvalidPhrase(EmitBuilder b, Local st, KeyedInvalidKey? ik, UseHookResult hook)
    {
        if (ik is null) return [];
        EmitExpr Status() => b.Load(b.LocalAt(st));
        return ConditionalPhrase.Pair(ctx.Writer, b, statements, IoStatusClass.InvalidKey(b, Status()), ik.Invalid, ik.NotInvalid,
            new NotPhraseNodes(IoStatusClass.Successful(b, Status()), ComplementsPhrase: false, FileDoors.Gate(b, hook)));
    }

    /// <summary>The resolved <c>RECORD VARYING … DEPENDING ON</c> item of <paramref name="file"/> (ISO §2023:13.18.43
    /// data-name-1), or null when the phrase is absent or the name did not resolve. ⛔ THE ONE resolution: GR13 a)
    /// (the length WRITTEN), GR15 (the length READ BACK) and GR16 a) (the INTO sending size) are three rules over
    /// the SAME data item, and they were re-spelling the same four-part pattern independently.</summary>
    public Place? VaryingDepending(FileModel file) =>
        file is { Varying: { DependingOperand: not null } varying, VaryingDependingItem: { } d }
            ? places.OccurrenceOf(d, varying.DependingSubscripts) : null;

    /// <summary>The record-length argument for a WRITE/REWRITE on a RECORD VARYING … DEPENDING file (ISO
    /// §2023:13.18.43.4 GR13a — the DEPENDING item's content names the record length), or null when the statement
    /// writes the record's own size (GR13b/c — on a varying file the runtime takes the image's length; on a
    /// fixed file it pads to the record width).</summary>
    public string? VaryingLengthArg(FileModel file) =>
        VaryingDepending(file) is { } dep ? RuntimeApi.HostInt32(PlaceRenderer.CountRead(dep)) : null;

    /// <summary>The record-length argument of a WRITE, REWRITE or RELEASE of <paramref name="record"/> whose file sends it no shorter than
    /// <see cref="FileModel.ReleaseFloor"/> (--std 85, a format 3 clause of an indexed or sort-merge file): the larger of the
    /// record's current size (its OCCURS DEPENDING ON occurrences, §1985:II.2.1.4.2) and the floor. The image sent with it is the record AREA's
    /// (<see cref="SentRecordImage"/>, <see cref="FileModel.TransfersPastRecord"/>), so the runtime's cut keeps the area's content past the record.
    /// Null when the floor does not apply.</summary>
    public static string? FloorLengthArg(TreeEmission? tree, FileModel file, Place record) =>
        file.ReleaseFloor(record.Item) is { } floor
            ? $"global::System.Math.Max(({RecordAreaImage.SendImage(tree, record)}).Length, {floor})"
            : null;

    /// <summary>⛔ THE ONE RECORD-AREA STORE of a READ / RETURN — "the record is made available in the record
    /// area" (ISO §2023:14.9.30.4 / §2023:14.9.34.4 GR3), and the area is EVERY record of the file (§2023:13.18.33.4 GR3) and of
    /// every file sharing it (§2023:12.4.6.4.4 GR2). Its two halves are determination D-FRA (docs/CONFORMANCE.md §3):
    /// the CHARACTER half — <paramref name="area"/>, the largest character-window record, whose
    /// view spans the shared backing — takes the area image <paramref name="areaImage"/>; each OUT-OF-LINE
    /// record (<see cref="FileModel.OutOfLineRecords"/>, or the area itself when every record is out of line)
    /// takes the CURRENT RECORD <paramref name="currentRecord"/> at its own length, with the extent table it was
    /// sent with (<paramref name="currentExtents"/> — D-FRA (v)), through
    /// <see cref="EmitOutOfLineInto"/>. Every READ organization and the sort RETURN route here, so no transfer
    /// can reach one half of the area and not the other.</summary>
    public void EmitRecordAreaStore(FileModel file, Place? area, string areaImage, string currentRecord,
        string currentExtents)
    {
        // D-FRA (vi): a file of FIXED-length records holds a variable-length record in its fixed form, so the record
        // this READ just retrieved is decomposed at the members' maximum widths and each drops its space padding.
        bool fixedForm = file.FixedFormRecords;
        if (area is not null)
        {
            if (RecordLayout.IsOutOfLineRecord(area.Item))
            {
                Read.EmitOutOfLineInto(area, currentRecord, currentExtents, fixedForm);
                // A file whose every record is out of line has no character window of its own, but a file of its
                // SAME RECORD AREA clause may: the shared character area holds the record too (§2023:12.4.6.4.4 GR2;
                // the READ twin of the released-record rule). It takes the CURRENT RECORD, not the
                // area image: an out-of-line file's area image is cut to its own character width, which is not the record.
                if (AreaCharacterViewFor(file, area.Item) is { } peerChars) ctx.Writer.Node(EmitImageInto(peerChars, currentRecord, storesIntoOwnItem: false));
            }
            else ctx.Writer.Node(EmitImageInto(area, areaImage, storesIntoOwnItem: file.AreaHasOneDescription));
        }
        foreach (var record in file.OutOfLineRecords)
            if (places.Of(record) is { } place)
                Read.EmitOutOfLineInto(place, currentRecord, currentExtents, fixedForm);
    }

    /// <summary>⛔ THE CHARACTER-WINDOW RECORD a released OUT-OF-LINE (or FILE-phrase) record must reach for the shared character area to
    /// hold it, or null when none is needed: the released record is itself a character-window record (it IS the
    /// shared backing — the other character-window records of the area see it for free), or no file of the area
    /// has a character-window record. Among the area files' views it is the WIDEST, so the store spans the whole
    /// shared backing (§2023:13.18.33.4 GR3: every record of the area redefines the same storage).</summary>
    internal Place? AreaCharacterViewFor(FileModel file, DataItem released)
    {
        // ⛔ A released record that is one of the area's own character-window records IS the shared backing. The FROM operand of a
        // WRITE / REWRITE with the FILE phrase is not one (it is the implicit record, §2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9),
        // so, like an out-of-line record, it has to be stored into the area for the files of a SAME RECORD AREA clause to see it.
        if (!RecordLayout.IsOutOfLineRecord(released) && file.AreaFiles.Any(f => f.HoldsRecord(released))) return null;
        Place? widest = null;
        int width = -1;
        foreach (var f in file.AreaFiles)
            if (places.RecordArea(f) is { } view && !RecordLayout.IsOutOfLineRecord(view.Item)
                && RecordLayout.PhysicalWidth(view.Item) > width)
                (widest, width) = (view, RecordLayout.PhysicalWidth(view.Item));
        return widest;
    }

    /// <summary>Store a read record image into the FD record area: a character-image group distributes via FromImage;
    /// an elementary record decodes the image into its own representation through
    /// <see cref="ReceivingStore.StorageArea"/>.
    /// <para>⛔ <paramref name="storesIntoOwnItem"/> is whether the image is a STORE of characters into the record's own
    /// item (D-B5 converts a boolean item's characters, <see cref="ReceivingStore.StorageArea"/>) or the BYTES of storage
    /// other descriptions share (<see cref="ReceivingStore.VerbatimStorageArea"/>): true only for a READ / RETURN into an
    /// area with one description (<see cref="FileModel.AreaHasOneDescription"/>). A shared area (a multi-record FD, a SAME
    /// RECORD AREA peer's view, the "also available" store of a released record) and an APPLY COMMIT restore (§2023:14.9.36.4
    /// GR3, back to the state at the last COMMIT) hold bytes another description reads, so converting them would rewrite
    /// that description's content.</para>
    /// <para>⛔ IT RETURNS THE STATEMENT, AND WRITES NOTHING (kb/Work PB6999): the caller places it (<c>CodeWriter.Node</c>, or a converted member's statement list). The
    /// store is <see cref="RecordAreaStore.TryImageInto"/>'s nodes wherever <see cref="PlaceTree"/> builds the record's place, with <paramref name="imageExpr"/> the
    /// node it stands for (a hole) or the hatch's expression door; for any other place the text below is recorded as one run and returned.</para></summary>
    public EmitStmt EmitImageInto(Place record, string imageExpr, bool storesIntoOwnItem)
    {
        if (ctx.Tree is { } tree)
            using (tree.Builder.Family(EmitFamily.FileInputOutput))
                if (RecordAreaStore.TryImageInto(tree, record, tree.Builder.Text(imageExpr, new PrimitiveType(Primitive.String)), storesIntoOwnItem, out var node))
                    return node;
        var w = ctx.Writer;
        var run = w.OpenStatements();
        // A character-image group record distributes the read image into its typed leaves via the generated FromImage.
        // A Tier-B view record (a multi-01 FD whose shared area is a synthesized REDEFINES) has no struct to call
        // FromImage on — its Read() is a string window — so splice the padded image into its backing via Write, as for
        // an elementary record. (Mirrors EmitGroupImage's RedefViewPlace handling.)
        if (record.Item.IsGroup)
        {
            // A STORAGE-boundary write: the WHOLE record image, whatever the record area's storage shape (a
            // record struct, a Tier-B view over a shared area, an occurs-depending record) — the
            // ONE full-image store. A mixed-usage record area distributes through the generated FromImage (its
            // BINARY/PACKED/COMP-5/float leaves decode their byte slices — DESIGN §14.4/§8.2); a
            // record that is variable-length or pointer/object-leafed is the loud Tier-C island inside the helper (§1.4).
            // ⛔ THE FIT WIDTH IS THE RECORD'S BYTE EXTENT — §2023:14.9.30.4 GR14/GR15 measure a
            // record in BYTES, and FromImage distributes a byte image. ByteWidth IS ImageWidth for every leaf
            // kind but NATIONAL, so this is byte-identical for national-free records.
            w.Line(PlaceRenderer.WriteRecordAreaImage(record, RuntimeApi.StrStore(imageExpr, $"{record.Item.ByteWidth}"),
                $"record area '{record.Item.CobolName}' read"));
            return run.Close();
        }
        // ⛔ AN ELEMENTARY RECORD AREA DECODES ITS STORAGE BYTES — the receiving inverse of
        // RecordAreaImage.Of, arm for arm, through THE ONE elementary storage-area store: a record
        // description entry may be a single elementary item of ANY usage, and §2023:14.9.30.4 GR13c / §2023:14.9.34.4
        // GR3 make the record "available in the record area" — its bytes, whatever the item's representation.
        // The area is fitted to the record's BYTE extent (§2023:14.9.30.4 GR14/GR15 measure a record in bytes).
        // ⛔ A NATIONAL record area is NOT fitted first: NatReadWindow fills a position the image
        // is too short to hold with the NATIONAL space, which is precisely §2023:14.9.30.4 GR15's "If the record-area
        // associated with file-name-1 is specified implicitly or explicitly as national, a trailing space is
        // defined to be the national space character" — a byte-level space pad would manufacture U+2020 instead.
        var item = record.Item;
        string area = item.Pic is { Usage: Usage.National } ? imageExpr : RuntimeApi.StrStore(imageExpr, $"{item.ByteWidth}");
        string positions = ReceivingStore.StoragePositions(record);
        w.Line(storesIntoOwnItem
            ? ReceivingStore.StorageArea(record, area, positions)
            : ReceivingStore.VerbatimStorageArea(record, area, positions));
        return run.Close();
    }

    /// <summary>After an I/O verb, the statement that stores the file's two-character I-O status into its FILE STATUS item (ISO §2023:9.1.13.1), or null when the
    /// SELECT declared none.
    /// <para>⛔ IT RETURNS THE STATEMENT, AND WRITES NOTHING (kb/Work PB6999): the caller places it (<c>CodeWriter.Node</c>, or a converted member's statement list). The
    /// store is <see cref="RecordAreaStore.TryFileStatus"/>'s nodes wherever <see cref="PlaceTree"/> builds the item's place; for any other place the text below is recorded as
    /// one run and returned.</para></summary>
    public EmitStmt? EmitStoreFileStatus(FileModel file)
    {
        // ISO §2023:12.4.5.8 / §2023:9.1.13.1 — the two-character status is stored into the FILE STATUS item as part of
        // the I/O statement's execution, BEFORE any exception processing.
        if (file.FileStatusOperand is null) return null;   // no FILE STATUS clause — nothing to store
        // An INHERITED GLOBAL file stores into the OWNER's status item (§2023:12.4.5.8.4 GR1 NOTE 1 - the item is updated by
        // contained-program references to the global file-name even though it is a LOCAL name of the owner): the item
        // is one of the file's clause operands, which the contained unit's table holds like every other.
        Place? place = places.FileStatusOf(file);
        if (ctx.Tree is { } tree && file.FileStatusItem is { } statusItem && place is not null
            && RecordAreaStore.TryFileStatus(tree, file, place, statusItem, out var node))
            return node;
        var w = ctx.Writer;
        var run = w.OpenStatements();
        if (file.FileStatusItem is not { } item || place is null)
        {
            // §1.4 loud-guard doctrine: a DECLARED FILE STATUS name that did not resolve is never silent.
            w.Line(LoudStmt($"FILE STATUS item '{file.FileStatusOperand?.Name}' is not resolvable to storage (ISO §2023:12.4.5.8)"));
            return run.Close();
        }
        string status = RuntimeApi.StrStore(RuntimeApi.FileStatus(FileKeyExpr(file)), $"{item.Pic?.Length ?? item.ImageWidth}");
        if (item.IsGroup && place is not RedefViewPlace)
        {
            // Same image-capability rule as every other group receiver (DESIGN §14.4): a mixed-usage status group distributes via FromImage; only a
            // VARIABLE-LENGTH group or a group with a pointer/object-class leaf stays loud (§1.4). A GROUP status item fills without conversion through the
            // image facility (§2023:14.9.25.4 GR4 — the CCVS shape `01 SQ-FS2-STATUS. 03 KEY-1 PIC X. 03 KEY-2 PIC X.`); a struct field cannot take the
            // raw string write.
            w.Line(item.IsImageCapable
                ? PlaceRenderer.WriteFullGroupImage(place, status, "FILE STATUS group")   // the ONE full-image store
                : LoudStmt(TierCIsland.Reason(item, "FILE STATUS into group")));
            return run.Close();
        }
        w.Line(PlaceRenderer.Write(place, status));
        return run.Close();
    }
}
