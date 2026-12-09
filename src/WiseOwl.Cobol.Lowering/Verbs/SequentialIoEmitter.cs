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

/// <summary>The sequential file-I/O emitter (P7 Step 9j — a real collaborator over the per-unit
/// <see cref="EmitContext"/>): registration (incl. LINAGE/SHARING), OPEN/CLOSE/UNLOCK/WRITE/READ/REWRITE, and
/// the file-I/O common services every I/O verb shares — the post-status USE-declarative hook, the FILE STATUS
/// store (§2023:12.4.5.8.4 GR1 NOTE 1: an inherited GLOBAL file stores into its owner's item, one of the file's clause operands), the
/// record-area image splice, and the RETRY/lock renders KeyedIo consumes.</summary>
internal sealed class SequentialIoEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places,
    DispatchState dispatch, EcState ecState,
    ArithmeticEmitter arith, EcEmitter ec, MoveEmitter move, IStatementSink statements, DebugTriggerEmitter debug, ConditionRenderer conditions)
{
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
    /// throws the SORT's termination signal (<c>CobolSort.AfterUseProcedure</c>, kb/Work PB1177), so for a SORT this
    /// arm lands only an exception-checking PERFORM handler's RESUME, which is not a USE procedure. Returns whether
    /// that arm was emitted, so the caller emits the label only when something jumps to it.</para>
    /// <para>The hook does NOT tell the selector which verb raised: §2023:14.9.49.4 GR6's tiers are the same for
    /// every I-O statement and at every edition (the determination is on <see cref="UseTierEmitter"/> —
    /// kb/Work PB344), and the only per-statement inputs are the phrases it wrote, which are the flags
    /// below.</para></summary>
    /// <para>⛔ THE RESULT CARRIES THE NOT-PHRASE GATE (kb/Work PB1120). A raised-and-handled nonfatal condition on a
    /// SUCCESSFUL statement (EC-I-O-WARNING on a '0x' status) runs the WHEN / USE and then "the imperative-statement in
    /// [the NOT] phrase is not executed" (§2023:14.6.13.1.4 2)/3); §2023:9.1.14 item 2 gives the NOT INVALID KEY phrase to a
    /// successful completion that nothing interrupted). <see cref="UseHookResult.NotPhraseGate"/> is the C#
    /// condition a statement's NOT phrase must also satisfy — null where no EC hook can interrupt it.
    /// <paramref name="successArm"/> is a call from a statement's SUCCESS branch (a sequential READ, whose failure
    /// branch owns the plain hook): only the EC bridge can raise there, so nothing is emitted without an EC-I-O
    /// mask.</para></summary>
    /// <para>⛔ §2023:14.6.13.1.3 ITEM 8's ROLLBACK is the one rule <see cref="Item8Applies"/>,
    /// <see cref="EmitItem8Question"/> and <see cref="EmitItem8Rollback"/> state (kb/Work PB3542, PB3543, PB3544): every
    /// arm below asks its question before the declarative dispatch and runs the ROLLBACK after it, before a RESUME
    /// transfers control or DOC-A.1-103 ends the run unit.</para>
    public UseHookResult EmitUseHook(FileModel file, string verb, bool atEndHandled = false, bool invalidKeyHandled = false,
        bool onExceptionHandled = false, string? notNormalLabel = null, bool sortMergeTransfer = false, bool verbDisposes = false,
        string? useCompletedVar = null, bool successArm = false)
    {
        return Hook();

        // Item 8's question where no EC-I-O name is enabled for the file at this statement (checking not enabled), or
        // null — nothing emitted — where item 8 cannot apply.
        string? Item8Question() => Item8Applies(file, sortMergeTransfer, onExceptionHandled, successArm)
            ? EmitItem8Question(FileKeyExpr(file), "false")
            : null;

        // The hook proper: every arm ends in its UseHookResult (the parameters are the method's own).
        UseHookResult Hook()
        {
            var w = ctx.Writer;
            if (successArm && ec.IoMaskFor(file) == 0) return default;
            // sortMergeTransfer / verbDisposes / useCompletedVar — the SORT/MERGE implicit transfers only (kb/Work PB993). sortMergeTransfer
            // defers the uncovered-fatal termination to the verb's own disposition (the GIVING WRITE boundary) and turns item 8 off;
            // verbDisposes (2023 only, EcEmitter.SortMergeDisposesFatalConditions)
            // tells __IoCheckEc that the VERB's rules dispose of a fatal status (§2023:14.6.13.1.3 GR2 precedes 5)/7)), so
            // it must not end the run unit; useCompletedVar, where the verb's rule turns on it, declares a bool that is
            // true when an applicable procedure ran and completed normally (§2023:14.9.24.4 GR7a, GR12 a)/b)). A
            // not-normal completion never reaches the declaration: the notNormalLabel jump and the RESUME transfer
            // above it have already left.
            void Completed(string expr)
            {
                if (useCompletedVar is { } name) w.Line($"bool {name} = {expr};   // an applicable USE procedure ran and completed normally");
            }
            // §2023:14.6.13.1.2 #1: a declarative that executes a RESUME does not complete normally. The ≥ 0 arm above
            // each of these already leaves the statement (a transfer of control), so the arm this adds is the
            // RESUME AT NEXT STATEMENT one, which otherwise falls through into the rest of the enclosing statement.
            void NotNormal(int id)
            {
                if (notNormalLabel is null) return;
                w.Line($"if ({RuntimeApi.Access.DispatchResultTerminatesSortMerge}(__ior{id})) goto {notNormalLabel};"
                    + "   // the procedure did not complete normally (§2023:14.6.13.1.2 #1) — the SORT/MERGE statement ends (§2023:14.9.33.4 GR2 a) 1.; §2023:14.9.24.4 GR7, GR12)");
            }
            if (ec.IoMaskFor(file) is not 0 and var mask)
            {
                int id = EmitIoCheckEc(FileKeyExpr(file), file, mask, atEndHandled, invalidKeyHandled, onExceptionHandled,
                    sortMergeTransfer, verbDisposes, successArm);
                NotNormal(id);
                Completed($"__ior{id} == {RuntimeApi.Access.DispatchResultNormal} || __ior{id} == {RuntimeApi.Access.DispatchResultHandledNonfatal}");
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
                EmitItem8Rollback(Item8Question());   // no declarative: the question and the ROLLBACK are adjacent
                Completed("false");
                return new UseHookResult(false, null, Uncovered(null));
            }
            // An ON EXCEPTION phrase is the statement's own handler for EVERY unsuccessful family (§2023:14.9.10.4
            // GR20c) — no declarative runs, and the plain path has no EC to raise, so the hook is a no-op (item 1
            // processes the condition, so item 8 is never reached: Item8Applies).
            if (onExceptionHandled) { Completed("false"); return default; }
            // The plain format 1 hook: the question, the selection, item 8's ROLLBACK and the RESUME transfer, written once
            // (EmitPlainIoCheck) for this file and for another element's (EmitForeignFileIoCheck). The termination below
            // turns on whether a procedure ran, so the answer is captured when the file has no FILE STATUS clause.
            var plain = EmitPlainIoCheck(FileKeyExpr(file), Item8Question(), atEndHandled, invalidKeyHandled, useCompletedVar,
                needRan: file.FileStatusOperand is null);
            if (plain.EcId is { } plainId)
            {
                NotNormal(plainId);
                Completed($"__ior{plainId} == {RuntimeApi.Access.DispatchResultNormal}");
                return new UseHookResult(notNormalLabel is not null, null, Uncovered($"__ior{plainId} == {RuntimeApi.Access.DispatchResultNoHandler}"));
            }
            return new UseHookResult(false, null, Uncovered(plain.RanVar is null ? null : $"!{plain.RanVar}"));

            // ⛔ A FATAL I-O STATUS WITH NEITHER A FILE STATUS CLAUSE NOR AN APPLICABLE USE PROCEDURE TERMINATES THE RUN
            // UNIT (kb/Work PB322 E, Annex A.1 item 103, docs/CONFORMANCE.md DOC-A.1-103). §2023:9.1.13.1 leaves the action
            // after a fatal exception condition to the implementor — "The implementor may either continue or terminate the
            // execution of the run unit" — and CLAUDE.md rule 1 takes GnuCOBOL's, whose default error handler ends the run
            // unit when the file has no FILE STATUS clause (cobc/codegen.c). A program that wrote a FILE STATUS clause sees
            // the status and carries on; so does one with an applicable USE procedure (`noProcedure` is the C# test that
            // none ran), and a statement's own ON EXCEPTION phrase covers every family (§2023:14.9.10.4 GR20c: the early
            // return above). The test is on the STATUS VALUE (§2023:9.1.13.1 fatal classes) and the CLAUSE, both fixed per
            // file at compile time, so a program whose files all carry FILE STATUS emits nothing new.
            // ⛔ A SORT/MERGE IMPLICIT TRANSFER (`sortMergeTransfer`) ASKS THE SAME QUESTION, AT EVERY EDITION (kb/Work PB2700). Each as-if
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

    /// <summary>⛔ THE PLAIN FORMAT 1 HOOK, WRITTEN ONCE (kb/Work PB3554): the selection of a statement's USE procedure by the
    /// file's I-O status where no EC-I-O name is enabled for it at the statement — the <c>__IoCheck</c> call (the file-name
    /// tier, the open-mode tier and the GR4 b) outward GLOBAL walk of §2023:14.9.49.4, whichever file it is asked about), item
    /// 8's ROLLBACK after it (<paramref name="item8"/>, <see cref="EmitItem8Question"/>'s bool or null: after the
    /// declarative, before the transfer) and the RESUME transfer. Used by <see cref="EmitUseHook"/> for the statement's own
    /// file and by <see cref="EmitForeignFileIoCheck"/> for another element's, so the two cannot drift.
    /// <para>The EC-model <c>__IoCheck</c> returns the declarative's RESUME action, consumed exactly like the
    /// <c>__IoCheckEc</c> arm's (the old void call discarded it, swallowing RESUME AT — kb/Work PB141); the id of its
    /// <c>__ior</c> variable is the result's <see cref="PlainIoCheck.EcId"/>. The non-EC form cannot report a resume
    /// action and does not need to: RESUME is a §2023:14.9.33 statement of the EC model, so a group without it has no declarative
    /// that can end in one. It answers only whether a procedure ran (and, returning, completed normally): captured into
    /// <paramref name="ranVar"/> (else a generated <see cref="PlainIoCheck.RanVar"/> when <paramref name="needRan"/>), and
    /// discarded when neither is wanted.</para></summary>
    private PlainIoCheck EmitPlainIoCheck(string fileKey, string? item8, bool atEnd, bool invalidKey, string? ranVar, bool needRan)
    {
        var w = ctx.Writer;
        string call = $"__IoCheck({fileKey}, {(atEnd ? "true" : "false")}, {(invalidKey ? "true" : "false")})";
        if (ecState.Active)
        {
            int id = ctx.Names.NextEc();
            w.Line($"int __ior{id} = {call};");
            EmitItem8Rollback(item8);
            w.Line(dispatch.ResumeTransfer($"__ior{id}"));
            return new PlainIoCheck(id, null);
        }
        if (ranVar is null && needRan) ranVar = $"__ran{ctx.Names.NextEc()}";
        if (ranVar is not null) w.Line($"bool {ranVar} = {call};   // an applicable USE procedure ran and completed normally");
        else w.Line($"{call};");
        EmitItem8Rollback(item8);
        return new PlainIoCheck(null, ranVar);
    }

    /// <summary>What <see cref="EmitPlainIoCheck"/> left behind: the <c>__ior</c> id under the EC model, else the bool that
    /// a procedure ran (null when not wanted).</summary>
    private readonly record struct PlainIoCheck(int? EcId, string? RanVar);

    /// <summary>The EC-I-O raise of one statement on one file: the <c>__IoCheckEc</c> call under the statement's mask for
    /// the file and the transfer a declarative's RESUME asks for. Returns the call's id (<c>__ior</c>id). The literals
    /// travel whenever ANY pair for the file carries WITH LOCATION; <c>__locMask</c> decides PER RAISED NAME inside
    /// <c>__IoCheckEc</c> (§2023:15.32.3 RV1 per-condition — kb/Work R06). Item 8's question is asked before the call, under
    /// the statement's own checking for the raised name, and its ROLLBACK runs after it, before the transfer
    /// (<see cref="Item8Applies"/>; <paramref name="file"/> null is another element's file, whose commit control only
    /// the runtime knows).</summary>
    private int EmitIoCheckEc(string fileKey, FileModel? file, int mask, bool atEnd, bool invalidKey, bool onException,
        bool sortMergeTransfer, bool verbDisposes, bool successArm)
    {
        var w = ctx.Writer;
        string? item8 = Item8Applies(file, sortMergeTransfer, onException, successArm)
            ? EmitItem8Question(fileKey, CheckingEnabled(fileKey, mask))
            : null;
        int id = ctx.Names.NextEc();
        int locMask = ec.IoLocMaskFor(file);
        var (stmt, loc) = locMask != 0
            ? (CsLiteral(ecState.Info!.StatementName), CsLiteral(ecState.Info!.Location))
            : ("null", "null");
        w.Line($"int __ior{id} = __IoCheckEc({fileKey}, {(atEnd ? "true" : "false")}, "
            + $"{(invalidKey ? "true" : "false")}, {(onException ? "true" : "false")}, {mask}, {locMask}, {stmt}, {loc}"
            + $"{(verbDisposes ? ", __verbRule: true" : "")});");
        EmitItem8Rollback(item8);
        w.Line(dispatch.ResumeTransfer($"__ior{id}"));
        return id;
    }

    /// <summary>The C# test that checking for the EC-I-O condition the file's last operation raised is enabled at this
    /// statement: the raised name's bit in the statement's <paramref name="mask"/> for the file — the
    /// <c>__en</c> the generated <c>__IoCheckEc</c> computes for the same status.</summary>
    private static string CheckingEnabled(string fileKey, int mask) =>
        $"(({mask} & {RuntimeApi.Access.ExceptionCatalogIoBit}({RuntimeApi.FileIoConditionName(fileKey)} ?? \"\")) != 0)";

    /// <summary>⛔ §2023:14.6.13.1.3 ITEM 8's ROLLBACK — THE ONE RULE, written once (kb/Work PB3542, PB3543, PB3544).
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
    private string EmitItem8Question(string fileKey, string checkingEnabled)
    {
        string due = $"__item8_{ctx.Names.NextEc()}";
        ctx.Writer.Line($"bool {due} = {RuntimeApi.RollbackDueOnFatal(fileKey, checkingEnabled)};   // ISO §2023:14.6.13.1.3 item 8, asked at the raise");
        return due;
    }

    /// <summary>Item 8's ROLLBACK (<see cref="Item8Applies"/>): after the declarative, before any transfer; nothing when
    /// <paramref name="due"/> is null (item 8 cannot apply).</summary>
    private void EmitItem8Rollback(string? due)
    {
        if (due is not null) ctx.Writer.Line($"if ({due}) {RuntimeApi.RollbackOnFatal()};   // ISO §2023:14.6.13.1.3 item 8");
    }

    /// <summary>⛔ A FATAL I-O STATUS ON A FILE THIS ELEMENT DOES NOT DESCRIBE (kb/Work PB3338, review finding w1154a
    /// R1-3): the file of another element's APPLY COMMIT clause whose COMMIT or ROLLBACK the medium refused, named at run
    /// time by <paramref name="fileKeyExpr"/>. Its EC-I-O condition is raised through <c>__IoCheckEc</c> when checking for
    /// it is enabled at the statement for it: by a directive that names no file (<see cref="EcEmitter.IoMaskFor"/> of no
    /// file) or, when this element can name the file (<paramref name="named"/>, a container's GLOBAL file), by the
    /// directives that name it too (<see cref="EcEmitter.IoMaskFor"/> of the file; §2023:7.3.25.4 GR6/GR8: "if file-name-1 is
    /// specified, checking is enabled only for exception conditions associated with that file-name"). Item 8's ROLLBACK
    /// is emitted in both arms (<see cref="Item8Applies"/>).
    /// <para>⛔ THIS ELEMENT'S FORMAT 1 DECLARATIVES APPLY TO THE FOREIGN FILE WITH OR WITHOUT CHECKING (kb/Work PB3554).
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
    public string? EmitForeignFileIoCheck(string fileKeyExpr, FileModel? named = null)
    {
        if (ec.IoMaskFor(named) is not (not 0 and var mask))
        {
            string item8 = EmitItem8Question(fileKeyExpr, "false");
            if (!ctx.Element.UseDecls)
            {
                EmitItem8Rollback(item8);   // no declarative: question and ROLLBACK adjacent
                return null;
            }
            var plain = EmitPlainIoCheck(fileKeyExpr, item8, atEnd: false, invalidKey: false, ranVar: null, needRan: true);
            return plain.EcId is { } plainId ? $"__ior{plainId} == {RuntimeApi.Access.DispatchResultNoHandler}" : $"!{plain.RanVar}";
        }
        int id = EmitIoCheckEc(fileKeyExpr, named, mask, atEnd: false, invalidKey: false, onException: false,
            sortMergeTransfer: false, verbDisposes: false, successArm: false);
        return $"__ior{id} == {RuntimeApi.Access.DispatchResultNoHandler}";
    }

    /// <summary>Does a directive that NAMES <paramref name="file"/> (a container's GLOBAL file this element can name) make
    /// the checking of its refusal differ from the checking of an unnamed foreign file — a different EC-I-O mask or
    /// WITH LOCATION mask at the statement (§2023:7.3.25.4 GR6/GR8)? Only then does the refusal of that file need its own arm
    /// (<see cref="EmitForeignFileIoCheck"/> with <c>named</c>); otherwise the unnamed foreign arm is byte-identical.</summary>
    public bool ForeignFileCheckedApart(FileModel file) =>
        ec.IoMaskFor(file) != ec.IoMaskFor(null) || ec.IoLocMaskFor(file) != ec.IoLocMaskFor(null);

    /// <summary>⛔ THE ONE RENDERING OF DOC-A.1-103's ABNORMAL TERMINATION (kb/Work PB322 E, PB2700): a FATAL I-O status
    /// (§2023:9.1.13.1) on a file whose unsuccessful statement nothing covered ends the run unit through
    /// <c>CobolFile.TerminateOnUncoveredFatalStatus</c>. <paramref name="noProcedure"/> is the C# test that nothing
    /// covered it (null: nothing could). Called by every explicit statement's hook (<see cref="EmitUseHook"/>) and by the
    /// SORT/MERGE implicit transfers' disposition; <paramref name="verb"/> names the statement in the message.</summary>
    internal void EmitUncoveredFatalTermination(FileModel file, string verb, string? noProcedure)
    {
        string key = FileKeyExpr(file);
        string cond = IoStatusClass.Fatal(RuntimeApi.FileStatus(key)) + (noProcedure is null ? "" : $" && {noProcedure}");
        ctx.Writer.Line($"if ({cond}) {RuntimeApi.TerminateOnUncoveredFatalStatus(key, CsLiteral(verb))};");
    }

    /// <summary>A NOT phrase's body (rendered by <see cref="ConditionalPhrase.EmitNot"/>), behind <see cref="UseHookResult.NotPhraseGate"/> when the statement's hook can
    /// interrupt a successful completion (kb/Work PB1120) — else the bare list, so a build with no enabled EC-I-O
    /// name emits byte-identical text. It takes the whole <paramref name="hook"/>, never its gate string: a caller
    /// with no hook to pass cannot render a NOT phrase here, so the gate cannot be dropped on the way
    /// (kb/Work PB3237, review round 1).</summary>
    internal void EmitNotPhrase(UseHookResult hook, IReadOnlyList<BoundStatement> body) =>
        ConditionalPhrase.EmitNot(ctx.Writer, statements, body, new NotPhraseCondition(null, ComplementsPhrase: false, hook.NotPhraseGate));



    /// <summary>What <see cref="EmitUseHook"/> tells its statement: whether the hook can leave the statement by a
    /// transfer the USE-procedure's completion rules turn on (<see cref="Terminable"/>, the SORT/MERGE
    /// implicit transfers), and the C# condition the statement's NOT phrase must also satisfy
    /// (<see cref="NotPhraseGate"/>, kb/Work PB1120 — null when no EC-I-O hook can interrupt a success).
    /// <para><see cref="Uncovered"/> is set for the SORT/MERGE implicit transfers only (kb/Work PB2700): the question
    /// DOC-A.1-103 asks of a fatal status, which the verb's disposition renders; null when the file's FILE STATUS
    /// clause covers the status. An explicit statement's hook renders that termination itself.</para></summary>
    internal readonly record struct UseHookResult(bool Terminable, string? NotPhraseGate, UncoveredFatal? Uncovered = null);

    /// <summary>DOC-A.1-103's "nothing covers this status" for a file with no FILE STATUS clause:
    /// <see cref="NoProcedure"/> is the C# test that no USE procedure applied and no checking is enabled for the raised
    /// condition, or null when nothing could apply (the unit has no declaratives) — the argument
    /// <see cref="EmitUncoveredFatalTermination"/> takes.</summary>
    internal readonly record struct UncoveredFatal(string? NoProcedure);

    /// <summary>Emit one <c>Register</c> per SELECTed file (at <c>Main</c> start): a sequential file and a report file here; a relative
    /// or indexed file through <paramref name="keyedIo"/>'s <see cref="KeyedIoEmitter.EmitRegistration"/>, which the caller hands in so
    /// that this emitter holds no reference to the keyed one (the keyed emitter takes this one at construction; kb/Work PB6264). The
    /// ASSIGN target becomes a host path at run time (the runtime's <c>ResolveHostPath</c>); the record width is the FD record-area
    /// image width.</summary>
    public void EmitFileRegistration(CodeWriter w, KeyedIoEmitter keyedIo)
    {
        foreach (var file in ctx.Data.Files.Declared)
        {
            if (file.IsSortMerge) continue;   // an SD is the runtime's sort work (ISO §2023:13.4.6; D-SWK) — never a host file
            // ⛔ THE RECORD-LESS ARM IS DECIDED ONCE, ABOVE THE ORGANIZATION SPLIT (kb/Work PB345). It used to be
            // asked TWICE and answered differently — here it registered only a REPORT file, and
            // KeyedIoEmitter.EmitRegistration returned outright — so a legal record-description-less FD
            // (ISO §2023:13.4.5.3 SR3) produced NO file connector on either arm and its first I-O verb aborted the run
            // unit. Since PB345 every such FD carries §2023:14.9.30.4 GR6's implied record description, synthesized at
            // bind time (FileControlBinder.MaterializeImpliedRecord), so exactly TWO shapes reach here with no record:
            //   • a REPORT FILE, which legally has none (ISO §2023:9.1.22 / §2023:13.18.46 / §2023:13.4.5.3 SR8) and MUST still
            //     register, or its OPEN falls through to the keyed registries and the report engine's writes go
            //     into a void (the silent-OPEN-no-op hazard, REPORT_WRITER_DESIGN §7); its record width
            //     is the widest hosted report's line width;
            //   • a SELECT with NO file description entry at all, which §2023:13.4.5.4 GR1 leaves connector-less and
            //     the front end has already diagnosed — there is nothing to register.
            if (file.Records.Count == 0)
            {
                if (file.IsReportFile)
                {
                    int width = Math.Max(1, ctx.Data.Reports.Declared
                        .Where(r => ReferenceEquals(r.File, file))
                        .Select(r => r.LineWidth).DefaultIfEmpty(1).Max());
                    // The width is the widest RD's LINE WIDTH, not a record length: the connector is registered as a
                    // file with NO record description, so no rule comparing its bytes with a record length (the
                    // layout notice) applies to it (kb/Work PB677).
                    w.Line($"{RuntimeApi.FileRegisterReport(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{width}", file.Optional ? "true" : "false", ctx.Data.DialectLevel, CsLiteral(file.SelectName))};");
                    // ⛔ The SAME connector properties every other registration declares (kb/Work PB643): a report
                    // file has input-output areas (§2023:12.4.5.14.3 GR1), §2023:13.4.5.2 Format 3 prints CODE-SET for it
                    // (§2023:13.18.13.4 GR1 converts "during output operations"), and its SELECT is a Format 3 entry
                    // that may write SHARING / LOCK MODE (§2023:12.4.5.15, §2023:12.4.5.9). This arm used to `continue` past
                    // all three, so `FD RPT CODE-SET IS EB REPORT IS R` wrote native "ABC" where the EBCDIC medium
                    // holds C1C2C3, and a report file declared SHARING WITH ALL OTHER refused a reader '61' as if it
                    // had written no clause.
                    EmitAreaRegistrations(w, file);
                    EmitSharingRegistration(w, file);
                }
                continue;
            }
            if (!file.IsSequential) { keyedIo.EmitRegistration(w, file); EmitSharingRegistration(w, file); continue; }   // relative/indexed connectors
            bool lineSeq = file.Organization == FileOrganization.LineSequential;
            // A variable-length file registers its record-size bounds (ISO §2023:13.18.43.4 GR9/GR10) — the connector
            // length-frames its records and enforces the GR14 '44' boundary checks.
            // A variable-length record (D-FRA; kb/Work PB981) implies Format 2 (§2023:13.18.43.4 GR5) and reaches past
            // the character area, so the connector learns the record descriptions' own maximum (GR14/GR15's
            // truncation bound) separately from the area width it pads to.
            string vary = file.RecordSizeVaries ? $", {file.VaryMin}, {file.VaryMax}" : "";
            int recordMax = file.RecordMax > file.RecordWidth ? file.RecordMax : 0;
            w.Line($"{RuntimeApi.FileRegister(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{file.RecordWidth}", lineSeq ? "true" : "false", file.Optional ? "true" : "false", ctx.Data.DialectLevel, vary, CsLiteral(file.SelectName), recordMax, file.WrittenWithAdvancing)};");
            EmitAreaRegistrations(w, file);
            EmitRecordFormatRegistration(w, file);
            EmitSharingRegistration(w, file);
        }
    }

    /// <summary>⛔ THE EXECUTING RUNTIME ELEMENT'S OWN FILE-STATEMENT OPERANDS — the <c>assign, assignDynamic,
    /// page</c> triple every emitted OPEN (and the SORT/MERGE implicit opens) passes, rendered HERE, inside the
    /// element that runs the statement (kb/Work PB673).
    /// <para><b>The rule.</b> ISO §2023:12.4.5.3 GR3 makes the association an act of the STATEMENT — <i>"The
    /// association occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced
    /// file-name-1"</i> — and both arms name the element that performs it: a) <i>"identified by the specification
    /// of device-name-1 or the value of literal-1 in the source unit that specifies the OPEN, SORT, or MERGE
    /// statement"</i>, b) <i>"identified by the content of the data item referenced by data-name-1 in the runtime
    /// element that executes the OPEN, SORT, or MERGE statement"</i>. §2023:13.18.34.4 GR6b 1 does the same for the
    /// LINAGE operands at the completion of an OPEN OUTPUT.</para>
    /// <para><b>Why it cannot be installed on the connector.</b> A file connector is not per-element and not
    /// per-activation: an EXTERNAL one is a single object per run unit shared by every describing element
    /// (§2023:13.18.22.4 GR4 a, whose file control entries §2023:12.4.5.3 GR1 b requires only to be CONSISTENT — unlike
    /// GR1 i's FILE STATUS, which must name the same external item), and a RECURSIVE unit's internal one is
    /// unit-scoped last-used state across activations (§2023:8.6.4 / §2023:14.6.2.3.3, kb/Work PB168). A connector-held
    /// closure therefore answered with whichever element/activation installed it LAST, which is the executing one
    /// only by accident. Rendering the operands at the statement makes the right answer structural: the emitting
    /// unit IS the executing element, and the emitted expression reads the LIVE activation's storage.</para>
    /// <para>An unresolvable USING operand falls back to the static specification — <c>COBOL1810</c>/
    /// <c>COBOL1811</c> (§2023:12.4.5.2 SR7) have already rejected the program, so this only keeps emission
    /// total.</para></summary>
    internal string ExecutingElementArgs(FileModel file)
    {
        var (assign, dynamic) = ExecutingAssignment(file);
        return RuntimeApi.ExecutingElementArgs(assign, dynamic, LinageArg(file));
    }

    /// <summary>⛔ THE ONE RENDERING OF THE EXECUTING ELEMENT'S ASSIGN SPECIFICATION (§2023:12.4.5.3 GR3 a)/b)): the
    /// content of data-name-1 when the file control entry writes the USING phrase, else the literal/device value.
    /// Shared by the OPEN entries (<see cref="ExecutingElementArgs"/>) and by the SORT/MERGE statement's association
    /// of its OWN sort-merge file (<see cref="SortEmitter"/>, kb/Work PB1097), so the two cannot render the
    /// operand differently.</summary>
    internal (string Assign, bool Dynamic) ExecutingAssignment(FileModel file)
    {
        if (file.AssignUsingItem is { } item && places.Of(item) is { } p)
            // OperandText.FieldImage is THE operand-to-character-image renderer for every shape — an elementary
            // alphanumeric leaf reads its carrier, an alphanumeric group its generated AsImage(). No second arm.
            return (OperandText.FieldImage(p), true);
        return (CsLiteral(file.AssignTarget), false);
    }

    /// <summary>The executing element's LINAGE operand values (ISO §2023:13.18.34.4 GR6) as a <c>LinagePage</c>, or
    /// <c>null</c> for an FD with no LINAGE clause. ONE rendering for both operand forms — GR6 a) literals fold to
    /// constants, GR6 b) data-names render this element's field reads, evaluated by the runtime at the three GR6 b)
    /// times (OPEN OUTPUT completion, WRITE ADVANCING PAGE, page-overflow WRITE). Passed by every OPEN and every
    /// sequential WRITE entry, which is what makes the OO path (a class's FD) carry LINAGE for free: the statement
    /// supplies it, so there is no per-registration install for a second emit path to forget.</summary>
    internal string LinageArg(FileModel file) =>
        file.Linage is { } lin
            ? RuntimeApi.LinagePageExpr(LinageOpExpr(lin.Body, absent: "0"),
                LinageOpExpr(lin.Footing, absent: "null"),           // GR1 — an ABSENT phrase, not the value 0
                LinageOpExpr(lin.Top, absent: "0"), LinageOpExpr(lin.Bottom, absent: "0"))
            : "null";

    /// <summary>⛔ §2023:14.9.30.4 GR15's RECORD-AREA CATEGORY, told to the connector (kb/Work PB327): "If the
    /// record-area associated with file-name-1 is specified implicitly or explicitly as ALPHANUMERIC, a trailing
    /// space is defined to be the alphanumeric space character. If the record-area associated with file-name-1 is
    /// specified implicitly or explicitly as NATIONAL, a trailing space is defined to be the national space
    /// character." The connector pads a short record to the record width, and it is the only place that knows how
    /// long the physical record was — so it, not the emitter, must know which space to use. The area is national
    /// exactly when a record description is (<see cref="FileModel.RecordAreaIsNational"/> over
    /// <see cref="FileModel.IsNationalRecord"/>, the ONE category reader, never a re-derivation from the leaves).
    /// Emitted only for a national area, so every other program's registration is unchanged byte for byte.
    /// <para>⛔ ANY record description of the FD, not merely the WIDEST one (kb/Work PB329). §2023:13.18.33.4 GR3 —
    /// "Multiple level 1 entries subordinate to a FD or SD entry represent implicit redefinitions of the same
    /// area" (§2023:9.1.2's NOTE says the same) — makes every record description of an FD describe the SAME record
    /// area, so an area one of them declares national IS "specified … as national", which is what the READ's pad and
    /// decoding key on. Keying on <see cref="FileModel.AreaRecord"/> alone read the
    /// category off whichever description happened to be widest: <c>01 L-REC PIC N(4). 01 L-BYTES PIC X(8).</c>
    /// (the shape of golden <c>2002/pb327_national_line_sequential_fill</c>) registered NOTHING, so that file's
    /// READ padded alphanumerically and the record area held half a national position.</para>
    /// <para>⛔ THE FLAG IS THE AREA'S, NEVER A WRITE'S. §2023:14.9.51.4 GR21/GR22 and §2023:14.9.35.4 GR17 key on
    /// <i>record-name-1</i>, which an FD carrying BOTH a national and an alphanumeric record description does not
    /// share with its area, so a WRITE / REWRITE names its own category (<see cref="EmitWrite"/>,
    /// <see cref="EmitRewrite"/>: <c>nationalRecord:</c>) and the connector's trailing-space strip, space fill,
    /// character-set screen and on-medium encoding of a written record never read this flag (kb/Work PB1191).</para></summary>
    internal static void EmitNationalAreaRegistration(CodeWriter w, FileModel file)
    {
        if (file.RecordAreaIsNational)
            w.Line($"{RuntimeApi.FileRegisterNationalArea(FileKeyExpr(file))};");
    }

    /// <summary>⛔ THE CONNECTOR PROPERTIES a file description (or, for RESERVE, the file control entry) declares
    /// ABOUT ITS RECORD AREA, ITS INPUT-OUTPUT AREAS AND ITS MEDIUM,
    /// emitted immediately after the registration for every organization alike — ONE call site per registration
    /// so the next such property is a line HERE and not three edits at the registrations (kb/Work PB793).</summary>
    internal static void EmitAreaRegistrations(CodeWriter w, FileModel file)
    {
        EmitNationalAreaRegistration(w, file);   // §2023:14.9.30.4 GR15 (kb/Work PB327)
        // §2023:14.9.51.4 GR21 / GR22 (kb/Work PB1191): a RECORD clause WITH the DEPENDING phrase keeps a line sequential
        // record at data-name-1's length — the connector's trailing-space strip is off for it.
        if (file.Varying is { DependingOperand: not null })
            w.Line($"{RuntimeApi.FileRegisterRecordLengthFromDepending(FileKeyExpr(file))};");
        EmitCodeSetRegistration(w, file);        // §2023:13.18.13.4 GR2/GR6 (kb/Work PB793)
        EmitReserveRegistration(w, file);        // §2023:12.4.5.14.3 GR1 (kb/Work PB643)
        EmitRerunRegistration(w, file);          // §1985:VII.2.12.4 GR2 d (kb/Work PB5198)
    }

    /// <summary>The I-O-CONTROL RERUN clause's integer-1 RECORDS form (§1985:VII.2.12.4 GR2d), told to the connector:
    /// the device implementor-name-1 names and the number of records of this file (file-name-2) between rerun points.
    /// Emitted ONLY for a file such a clause names, so every other program's registration is unchanged byte for byte;
    /// reached through <see cref="EmitAreaRegistrations"/>, which every registering arm calls.</summary>
    private static void EmitRerunRegistration(CodeWriter w, FileModel file)
    {
        if (file.RerunRecords is { } point)
            w.Line($"{RuntimeApi.FileRegisterRerunRecords(FileKeyExpr(file), point.Every, CsLiteral(point.Device), CsLiteral(file.SelectName))};");
    }

    /// <summary>§2023:12.4.5.14.3 GR1's input-output area count, told to the connector: <i>"If the RESERVE clause is
    /// specified, the number of input-output areas allocated is equal to the value of integer-1"</i>. Emitted ONLY
    /// when the file control entry writes the clause — without it the connector keeps the implementor's count
    /// (<c>HostFile.ImplementorInputOutputAreas</c>, docs/CONFORMANCE.md DOC-A.1-164) — so every other program's
    /// registration is unchanged byte for byte. Reached through <see cref="EmitAreaRegistrations"/>, which every
    /// registering arm calls — the report-file arm included.</summary>
    private static void EmitReserveRegistration(CodeWriter w, FileModel file)
    {
        if (file.ReserveAreas is { } areas)
            w.Line($"{RuntimeApi.FileRegisterReserve(FileKeyExpr(file), areas)};");
    }

    /// <summary>⛔ THE FILE'S RECORD FORMAT, told to the connector (ISO §2023:13.18.24 FORMAT clause, §2023:13.18.51 SELECT WHEN clause; ISO/IEC
    /// 1989:2002 §2002:13.16.22, §2002:13.16.49): the FORMAT clause's kinds, one <c>RecordPlan</c> per record description entry in the order written (the
    /// order SELECT WHEN GR3 evaluates), the byte offset of the conditional variable all the clauses share (SR4), and the CODE-SET alphabet,
    /// which a file translated item by item carries here and not in <see cref="EmitCodeSetRegistration"/>'s whole-record conversion. A file
    /// with several record description entries then registers the SELECT WHEN selector: the entries' conditions compiled, in order, over the
    /// internal image the runtime hands it — stored into the file's record area, which every record description of the file overlays
    /// (§2023:13.18.33.4 GR3) and which the READ or WRITE that follows replaces or sends anyway. Emitted ONLY for such a file, so every other
    /// program's registration is unchanged byte for byte.</summary>
    internal void EmitRecordFormatRegistration(CodeWriter w, FileModel file)
    {
        if (!file.TranslatesByRecord) return;
        var records = file.WrittenRecords.ToList();
        string plans = string.Join(", ", records.Select(r => RenderPlan(RecordPlans.Of(r), FileModel.IsNationalRecord(r))));
        var kinds = file.Format ?? RecordFormatKinds.None;
        string kindsExpr = kinds is RecordFormatKinds.None ? $"{RuntimeApi.Access.RecordFormatKindsNone}"
            : string.Join(" | ", new[] { (RecordFormatKinds.Bit, "Bit"), (RecordFormatKinds.Character, "Character"), (RecordFormatKinds.Numeric, "Numeric") }
                .Where(k => kinds.HasFlag(k.Item1)).Select(k => $"RecordFormatKinds.{k.Item2}"));
        var selecting = records.Select(r => r.SelectWhen).ToList();
        int selector = records.Count > 1
            ? selecting.Select((sw, i) => sw?.Condition is { } c ? RecordLayout.OffsetInRecord(Root(c.Parent), c.Parent) : null).First(o => o is not null) ?? 0
            : -1;
        string codeSet = file.CodeSetCorrespondence is { } map
            ? "new char[] { " + string.Join(", ", map.Select(c => $"(char){(int)c}")) + " }"
            : "null";
        string key = FileKeyExpr(file);
        w.Line($"{RuntimeApi.FileRegisterRecordFormat(key, $"new {nameof(RecordFormat)}({kindsExpr}, new {nameof(RecordPlan)}[] {{ {plans} }}, {selector}, {codeSet})")};");
        if (records.Count <= 1) return;
        var area = places.RecordArea(file);
        w.Line($"{RuntimeApi.FileRegisterRecordSelector(key, "(string __sw) =>")}");
        w.Line("{");
        w.Indent();
        if (area is not null) EmitImageInto(area, "__sw", storesIntoOwnItem: false);
        for (int i = 0; i < records.Count; i++)
        {
            if (selecting[i] is not { } sw) continue;
            if (sw.IsOther) { w.Line($"return {i};   // SELECT WHEN OTHER (§2023:13.18.51.4 GR3: always true)"); break; }
            if (sw.Condition is not { } cond || places.Of(cond.Parent) is not { } parent) continue;
            w.Line($"if ({conditions.Render(new BoundCondition88(parent, cond))}) return {i};   // SELECT WHEN {sw.ConditionName} of '{records[i].CobolName}'");
        }
        w.Line($"return {nameof(RecordFormat)}.{nameof(RecordFormat.NoSelection)};   // no record description entry selected: I-O status 45 (§2023:13.18.51.4 GR4)");
        w.Outdent();
        w.Line("});");
    }

    /// <summary>The index, among the file's written record description entries, of the one a WRITE or REWRITE of record-name-1 names, or null when the
    /// statement selects its entry by the SELECT WHEN conditions: the FILE phrase's statement always does (§2023:13.18.51.4 GR2: the clauses have effect
    /// for "REWRITE statements with the FILE phrase, and WRITE statements with the FILE phrase"), and so does every statement at <c>--std 2002</c>
    /// (§2002:13.16.49.3 GR1: "evaluated for READ, REWRITE, and WRITE statements associated with that file"), which
    /// <see cref="DialectBehavior.SelectWhenOnlyForFilePhraseStatements"/> separates. A file with one entry has nothing to select (kb/Work PB5578).</summary>
    private string? NamedRecordEntry(FileModel file, Place record, bool filePhrase)
    {
        if (filePhrase || !file.TranslatesByRecord) return null;
        if (!DialectBehaviors.IsActive(DialectBehavior.SelectWhenOnlyForFilePhraseStatements, ctx.Data.DialectLevel)) return null;
        var records = file.WrittenRecords.ToList();
        if (records.Count < 2) return null;
        int index = records.IndexOf(Root(record.Item));
        return index < 0 ? null : index.ToString();
    }

    private static DataItem Root(DataItem item)
    {
        while (item.Parent is { } parent) item = parent;
        return item;
    }

    /// <summary>One record description entry's plan as the runtime's <c>RecordPlan</c> constructor call.</summary>
    private string RenderPlan(RecordPlanModel plan, bool national) =>
        $"new {nameof(RecordPlan)}({plan.Width}, " + string.Join(", ", plan.Steps.Select(RenderStep)) + ")" + (national ? " { National = true }" : "");

    private string RenderStep(PlanStep step)
    {
        string profile = step.Pic is { } pic && step.Kind is RecordStepKind.Zoned or RecordStepKind.NationalNumeric or RecordStepKind.Numeric or RecordStepKind.Float
            ? $", {EmitHole.Text(NumProfileTree.Of(step.Pic!, ctx.SignEncoding))}" : "";
        string bits = step.Bits is { } b ? $"{(profile.Length == 0 ? ", default" : "")}, Bits: new int[] {{ {string.Join(", ", b)} }}" : "";
        return $"new {nameof(RecordStep)}({nameof(RecordStepKind)}.{step.Kind}, {step.Offset}, {step.Length}{profile}{bits})";
    }

    /// <summary>§2023:13.18.13.4 GR2's on-medium coded character set, told to the connector: the GR7 c / GR7 i
    /// correspondence the CODE-SET clause's alphabet defines, as a char[] literal indexed by medium code unit — one
    /// entry per character of the set (<c>CodedCharacterSet.MediumCorrespondence</c>). Emitted ONLY when the set
    /// is not the whole-channel identity (§2023:13.18.13.4 GR7's default and NATIVE / UTF-16 need no conversion at
    /// all), so every other program's registration is unchanged byte for byte.</summary>
    private static void EmitCodeSetRegistration(CodeWriter w, FileModel file)
    {
        if (file.CodeSetCorrespondence is not { } map || file.TranslatesByRecord) return;   // a file translated by record plan carries its alphabet in the plan's format (EmitRecordFormatRegistration)
        string literal = "new char[] { " + string.Join(", ", map.Select(c => $"(char){(int)c}")) + " }";
        w.Line($"{RuntimeApi.FileRegisterCodeSet(FileKeyExpr(file), literal)};");
    }

    /// <summary>Emit the RECORD-LOCKING registration for a file that declares a SHARING and/or LOCK MODE clause
    /// (Phase 4d M2-FILE-1) — it routes the file's READs through record-lock governance (§2023:9.1.16) and records the
    /// SHARING clause's mode. Files with neither clause emit nothing: they have no LOCK MODE, so §2023:12.4.5.9.4 GR1
    /// sets no record locks for them. They are NOT outside the sharing arbitration — every OPEN is arbitrated
    /// against ISO §2023:14.9.27.4 Table 19 by <c>FileRegistry.SharedOpenAttempt</c> whether this call is emitted or
    /// not (kb/Work PB321).
    /// <para>⛔ A LOCK-MODE-ONLY FILE HAS NO SHARING MODE OF ITS OWN, so it registers <c>null</c> — the
    /// UNDETERMINED implementor default of §2023:9.1.15 (<i>"If no specification is made in either location, the
    /// implementor defines the sharing mode in which the file is opened"</i>; a LOCK MODE clause is not such a
    /// specification). It used to register ALL OTHER, which answered kb/Work PB322's owner determination here, in
    /// the emitter, for one file shape only — while a clause-less file's default stayed undecided.</para></summary>
    private void EmitSharingRegistration(CodeWriter w, FileModel file)
    {
        if (file.Sharing == SharingMode.None && file.LockMode is null) return;
        // SharingMode.None (LOCK-MODE-only): the undetermined implementor default — §2023:9.1.15 / kb/Work PB322. Every
        // named mode goes through the ONE rendering, RuntimeSharing (kb/Work PB714, PB6343).
        string sharing = file.Sharing == SharingMode.None ? "(FileSharing?)null" : RuntimeSharing(file.Sharing);
        string lockMode = (file.LockMode?.Kind ?? LockKind.None) switch
        {
            LockKind.Manual => $"{RuntimeApi.Access.FileLockModeManual}",
            LockKind.Automatic => $"{RuntimeApi.Access.FileLockModeAutomatic}",
            _ => $"{RuntimeApi.Access.FileLockModeNone}",
        };
        bool multiple = file.LockMode?.Multiple ?? false;
        w.Line($"{RuntimeApi.FileRegisterSharing(FileKeyExpr(file), $"{sharing}, {lockMode}, {(multiple ? "true" : "false")}")};");
    }

    /// <summary>The C# <c>int</c> expression for one LINAGE clause operand (ISO §2023:13.18.34.4 GR6): the fixed literal
    /// (GR6 a), or the data item's current value (GR6 b — scale 0 by SR2's elementary-unsigned-integer rule, with
    /// a defensive rescale). A declared data-name that does not resolve to storage fails loud (§1.4).
    /// <para><paramref name="absent"/> is what an OMITTED phrase renders, and it is the caller's decision because
    /// the standard gives the two kinds of omission different meanings (kb/Work PB525): §2023:13.18.34.4 GR1 says the
    /// TOP and BOTTOM values ARE zero when their phrases are absent, so <c>"0"</c> is their value; an absent
    /// FOOTING phrase has no value at all — GR1's <i>"If the FOOTING phrase is not specified, no end-of-page
    /// condition independent of the page overflow condition exists"</i> — so it renders <c>"null"</c> and GR6
    /// b) 2's value rule applies to every footing start that IS specified, zero included.</para></summary>
    private string LinageOpExpr(LinageOperand? op, string absent)
    {
        if (op is null) return absent;
        if (op.Literal is { } lit) return lit.ToString();
        if (op.Item is { } item && places.Of(item) is { } p)
            // The integer landing (a P-scaled or unsigned-wide item by VALUE), then the ONE saturating narrowing
            // (kb/Work PB1033) — a bare `(int)` wrapped a 10-digit LINAGE value back into a small page.
            return RuntimeApi.HostInt32(NumericRenderer.Align(num.FieldNum(p), 0));
        return LoudValue("int", $"LINAGE operand '{op.DataName}' is not resolvable to storage (ISO §2023:13.18.34.3 SR2)");
    }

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
                    var (retryKind, retryAmount) = RenderRetry(retry);
                    string shHas = sharing is not null ? "true" : "false";
                    string shVal = sharing is { } sm ? RuntimeSharing(sm) : $"{RuntimeApi.Access.FileSharingAllOther}";
                    // ⛔ THE TAPE PHRASE TRAVELS ON BOTH ARMS. SHARING/RETRY and the per-file-name tape phrase are
                    // independent phrases of one general format (§2023:14.9.27.2), so an OPEN may carry both; a phrase
                    // honoured on only the plain arm would report '07' for `OPEN INPUT F WITH NO REWIND` and '00'
                    // for the same statement once a SHARING phrase was added — the two-arm dispatch this whole
                    // item is an instance of (kb/Work PB317), and the same hole swallowed REVERSED (kb/Work PB668).
                    w.Line($"{RuntimeApi.FileOpenShared(FileKeyExpr(file), $"{modeEnum}, {shHas}, {shVal}, {retryKind}, {retryAmount}, {RuntimeApi.OpenTapePhraseExpr(tape)}, {ExecutingElementArgs(file)}")};");
                }
                else
                {
                    w.Line($"{RuntimeApi.FileOpen(FileKeyExpr(file), mode, tape, ExecutingElementArgs(file))};");
                }
                EmitStoreFileStatus(file);
                EmitUseHook(file, "OPEN");   // a failed OPEN reaches a mode-scoped USE via the being-opened mode (GR6b)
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
            EmitStoreFileStatus(file);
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

    /// <summary>⛔ THE ONE rendering of a bound SHARING mode as the runtime <c>FileSharing</c> enum member
    /// (Phase 4d). <c>internal</c> rather than private because the SORT/MERGE implicit opens name a sharing mode
    /// too — §2023:14.9.40.4 GR12a/GR15 a) and §2023:14.9.24.4 GR7a/GR12 a) render "as if an OPEN statement with the
    /// … SHARING WITH READ ONLY / NO OTHER phrase" — and a second copy of this switch is a second place a new
    /// <see cref="SharingMode"/> member could be forgotten (kb/Work PB714). The file-control registration
    /// (<see cref="EmitSharingRegistration"/>) calls it too, once it has rendered <see cref="SharingMode.None"/> itself
    /// as the undetermined implementor default. <see cref="SharingMode.None"/> names no mode to open a file in, so it
    /// reaches this switch only through a caller's bug, and that bug fails loudly here instead of opening the file
    /// ALL OTHER (kb/Work PB6343).</summary>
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
    /// saturating <c>RuntimeApi.HostInt64</c> (kb/Work PB1033: an <c>(int)</c> cast made 4294967297 ONE re-attempt, turned
    /// [2^31, 2^32) negative — which GR4 a) then screened as "negative" — and was CS0221 on a literal).</summary>
    private string RetryTimes(BoundExpr? amount) =>
        amount is null ? "0"
        : RuntimeApi.HostInt64(NumericRenderer.AlignRoundedUp(num.Render(amount, ReceiverContext.None)));

    /// <summary>§2023:14.7.9.3 GR2 — the timeout period, truncated to the implementor's m (= 0).</summary>
    private string RetrySeconds(BoundExpr? amount) =>
        amount is null ? "0"
        : RuntimeApi.HostInt64(NumericRenderer.Align(num.Render(amount, ReceiverContext.None), 0));

    /// <summary>Map a bound lock-RETENTION phrase (§2023:14.9.30.2 bracket 2) to the runtime <c>FileRecordLock</c>
    /// enum member (Phase 4d). IGNORING LOCK is NOT here — it is bracket 1 and travels as its own bool argument
    /// (kb/Work PB331), because §2023:5.2.6.1 lets a READ select from both brackets at once.</summary>
    public static string RuntimeRecordLock(BoundRecordLock l) => l switch
    {
        BoundRecordLock.WithLock => $"{RuntimeApi.Access.FileRecordLockWithLock}",
        BoundRecordLock.WithNoLock => $"{RuntimeApi.Access.FileRecordLockWithNoLock}",
        _ => $"{RuntimeApi.Access.FileRecordLockNone}",
    };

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
            EmitCloseStatement(file, kind, useProcedures: () => EmitUseHook(file, "CLOSE"));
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
        EmitStoreFileStatus(ul.File);
        EmitUseHook(ul.File, "UNLOCK");
    }

    /// <summary>⛔ THE ONE RENDERER OF ISO §2023:9.1.14's transfer-of-control contract, over a captured status local —
    /// shared by every I-O verb that can carry the phrase, sequential arm and keyed arm alike (this class is the
    /// home of the file-I/O common services KeyedIo consumes; a second copy there was how the sequential WRITE
    /// came to have no branch at all — kb/Work PB691). The INVALID KEY imperative runs on the <c>'2x'</c> family
    /// ONLY (§2023:9.1.13.5 — 3x/4x route to exception processing, never this branch); the NOT INVALID KEY imperative
    /// ONLY on successful completion (<c>'0x'</c>, §2023:9.1.14 final rule item 2). On a sequential-organization file
    /// no '2x' status is reachable at all (§2023:9.1.13.5 items 1–4 all name a relative or indexed file), so the
    /// INVALID arm renders as a branch that provably never fires — dead, never silently rerouted.</summary>
    internal void EmitInvalid(string st, KeyedInvalidKey? ik, UseHookResult hook)
    {
        if (ik is null) return;
        EmitPhrasePair(IoStatusClass.InvalidKey(st), ik.Invalid, ik.NotInvalid, IoStatusClass.Successful(st), hook);
    }

    /// <summary>⛔ AN I-O STATEMENT'S CONDITIONAL-PHRASE / NOT-PHRASE PAIR, rendered by <see cref="ConditionalPhrase"/> (kb/Work PB3238,
    /// PB3237, PB1120): the phrase runs on <paramref name="phraseCond"/> and the NOT phrase on
    /// <paramref name="successCond"/> AND the <see cref="UseHookResult.NotPhraseGate"/> of the statement's
    /// <paramref name="hook"/> (taken whole, so the gate cannot be dropped or defaulted), because "If a conditional phrase with a NOT phrase is specified in the interrupted
    /// statement, the imperative-statement in that phrase is not executed" once a WHEN phrase or a USE declarative
    /// has handled the nonfatal condition a successful completion raised (§2023:14.6.13.1.4 2)/3)). The INVALID KEY pair
    /// (<see cref="EmitInvalid"/>) and the DELETE FILE ON EXCEPTION pair (<c>KeyedIoEmitter.EmitDeleteFile</c>)
    /// both render through it, so a NOT phrase cannot have a gate in one pair and none in the other.</summary>
    internal void EmitPhrasePair(string phraseCond, IReadOnlyList<BoundStatement>? phrase,
        IReadOnlyList<BoundStatement>? notPhrase, string successCond, UseHookResult hook)
        => ConditionalPhrase.EmitPair(ctx.Writer, statements, phraseCond, phrase, notPhrase,
            new NotPhraseCondition(successCond, ComplementsPhrase: false, hook.NotPhraseGate));

    /// <summary>WRITE record [FROM x] [ADVANCING …] (ISO §2023:14.9.51): a FROM operand first MOVEs into the record area,
    /// then the record's character image is written (plain, or with print-control advancing).</summary>
    public void EmitWrite(BoundWrite wr)
    {
        var w = ctx.Writer;
        if (wr.Unsupported is { } u) { w.Line(LoudStmt(u)); debug.LandBeforeIo(); return; }
        if (wr.FromMove is { } fromMove) move.Emit(fromMove);   // §2023:14.9.51.4 GR5a — the BOUND implicit MOVE
        debug.LandBeforeIo();   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        string name = FileKeyExpr(wr.File);
        string image = SentRecordImage(wr.File, wr.Record);   // THE ONE record-area channel (kb/Work PB327; D-WRT1, PB1907)
        // ⛔ ONE CALL FOR EVERY WRITE SHAPE (kb/Work PB683). §2023:9.1.16/§2023:14.9.51.4 GR10-GR11 (P10 Step 8): the governed
        // WRITE — single locking releases the connector's prior lock, WITH LOCK locks the record written — and
        // both are ALL FILES rules, so the ADVANCING phrases are the statement's PRESENTATION shape and travel
        // as an argument, never as a choice of runtime entry. This used to be a three-arm dispatch whose two
        // print-control arms rendered `WriteAdvancing`/`WriteBeforeAndAfter`, which have no lock or RETRY
        // parameter, so `WRITE R AFTER ADVANCING 1 LINE WITH LOCK RETRY 5 TIMES` — one legal statement of
        // §2023:14.9.51.2's Format 1, which prints the ADVANCING phrase, the retry-phrase and the WITH LOCK bracket
        // together — silently dropped both phrases. UNCONDITIONAL: the decision is made where the OPEN's own
        // SHARING phrase is visible (§2023:9.1.15), and the runtime body governs every connector (kb/Work PB669).
        // Status lands on the connector either way.
        var (retryKind, retryAmount) = RenderRetry(wr.Retry);
        string lenArg = VaryingLengthArg(wr.File) ?? "-1";
        // §2023:14.9.51.4 GR4 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause (kb/Work PB1195): held in a local so the statement and the store after it see the SAME record.
        string? released = BeginReleasedRecord(wr.File, wr.Record, ref image);
        // §2023:14.9.51.4 GR21 / GR22 key the line sequential strip, fill and character set on RECORD-NAME-1's category,
        // so the statement carries it (kb/Work PB1191). The image sent is record-name-1's own on a line sequential
        // file (FileModel.TransfersPastRecord is false for it), so the category is the Place's.
        w.Line($"{RuntimeApi.FileWriteShared(name, image, lenArg, RuntimeRecordLock(wr.Lock), retryKind, retryAmount, LinageArg(wr.File), AdvanceArg(wr), RecordAreaImage.SendExtents(wr.Record), FileModel.IsNationalRecord(wr.Record.Item), NamedRecordEntry(wr.File, wr.Record, wr.FilePhrase))};");
        EndReleasedRecord(wr.File, wr.Record, released, lenArg, RuntimeApi.FileStatus(name));
        // The §2023:9.1.14 status SNAPSHOT for a --permissive INVALID KEY phrase (kb/Work PB691). Taken HERE, before
        // the FILE STATUS store and the USE hook, for the same reason the end-of-page flag is read in the `if`
        // header below: a declarative or a phrase body may operate on this same connector and move its status.
        // It reads the CONNECTOR rather than capturing the entry's return value — that is exactly what §2023:9.1.14
        // means by "the I-O status of the file connector associated with the statement", and it keeps the
        // snapshot independent of which runtime entry the write rendered. Emitted ONLY when the forbidden phrase
        // is present, so the legal Format-1 WRITE renders byte-for-byte as before.
        // ⛔ THE END-OF-PAGE PHRASES NEED THE SAME SNAPSHOT, AND FOR A STRONGER REASON (kb/Work PB526): they are
        // guarded on SUCCESSFUL COMPLETION. §2023:14.9.51.4 GR27 — "When an end-of-page condition occurs, the WRITE
        // statement is successful and then the following actions take place" — and GR28 — "If, during the
        // SUCCESSFUL EXECUTION of a WRITE statement with the NOT END-OF-PAGE phrase, the end-of-page condition
        // does not occur, then ... control is transferred to imperative-statement-2" — so an UNSUCCESSFUL write
        // runs neither phrase. Without the guard the NOT arm runs on every unsuccessful write of a LINAGE file:
        // a '48' write to a closed file, a '71' bad line-sequential character, and — the case that made it
        // observable — the '90' LINAGE value-rule violation, on which the connector's per-write end-of-page flag
        // is not even the failed write's own.
        string? wst = null;
        if (wr.InvalidKey is not null || wr.AtEop is not null || wr.NotAtEop is not null)
        {
            wst = $"__wst{ctx.Names.NextKeyedSeq()}";
            w.Line($"var {wst} = {RuntimeApi.FileStatus(name)};");
        }
        EmitStoreFileStatus(wr.File);
        // invalidKeyHandled stays FALSE even with the phrase present: §2023:9.1.14 item 2 suppresses exception
        // processing only "if the invalid key condition exists", and on a sequential organization it never can
        // (§2023:9.1.13.5 items 1–4 all name a relative or indexed file), so every unsuccessful status here is a
        // §2023:9.1.14 final-rule item 1 completion that the declarative must still see.
        // The END-OF-PAGE phrase travels as the hook's condition-phrase flag: §2023:14.9.51.4 GR27 c)/d) run the
        // exception-checking PERFORM's WHEN or the USE declarative for GR27 a)'s EC-I-O-EOP / -OVERFLOW only
        // "If the END-OF-PAGE phrase is not specified" (kb/Work PB854). NOT END-OF-PAGE alone does not count —
        // it is GR28's arm for the ABSENCE of the condition.
        var hook = EmitUseHook(wr.File, "WRITE", atEndHandled: wr.AtEop is not null);
        // END-OF-PAGE branches (ISO §2023:14.9.51.4 GR27b/GR28): an end-of-page WRITE is SUCCESSFUL — the branch runs
        // after the status store and the hook (which sets GR27 a)'s condition and, with the phrase present,
        // dispatches nothing). The flag is read in the
        // `if` HEADER before either body runs: a branch body may WRITE the same file again (SQ208M's footing loop
        // inside the AT phrase), which clobbers the connector's per-write flag. The `__wst[0] == '0'` guard is
        // GR27/GR28's "successful" — see the snapshot above.
        if (wr.AtEop is not null || wr.NotAtEop is not null)
        {
            using (w.Block($"if ({IoStatusClass.Successful(wst!)} && {RuntimeApi.FileEndOfPage(name)})"))
            {
                if (wr.AtEop is { } at) statements.EmitStatementList(at);
            }
            if (wr.NotAtEop is { } not)
                using (w.Block($"else if ({IoStatusClass.Successful(wst!)})"))
                    EmitNotPhrase(hook, not);
        }
        // The forbidden-but-tolerated INVALID KEY pair, through THE ONE §2023:9.1.14 renderer the keyed arm uses.
        // Last, after the END-OF-PAGE branches: both are end-of-statement phrase transfers, and GR27b's EOP
        // imperative belongs to the WRITE's own general rules while §2023:9.1.14 is the outer transfer contract.
        if (wst is not null) EmitInvalid(wst, wr.InvalidKey, hook);
    }

    /// <summary>The ADVANCING phrase of ONE WRITE statement as the runtime's <c>WriteAdvance</c> descriptor
    /// (ISO §2023:14.9.51.2 Format 1 — the print-control bracket). TWO shapes, one argument: no phrase; or the one
    /// phrase, whose <c>-1</c> line count is ADVANCING PAGE and whose kind is the §2023:14.9.51.4 GR25 e)/f)
    /// PLACEMENT the binder already decided. ⛔ There was a third arm for COBOL-2023's combined form carrying a
    /// SECOND amount; §2023:14.9.51.2 prints one operand and GR25 a) defines one advance, so the combination is a
    /// placement (present, then advance) and renders through the Before arm (kb/Work PB712).</summary>
    private string AdvanceArg(BoundWrite wr)
    {
        if (wr.Advancing is { } adv)
            return $"new WriteAdvance(WriteAdvanceKind.{(adv.Before ? "Before" : "After")}, "
                + $"{(adv.Page ? "-1" : LinesExpr(adv.Lines!))})";
        return $"{RuntimeApi.Access.WriteAdvanceNone}";
    }

    /// <summary>Render the governed sequential-organization READ call (§2023:14.9.30.4 GR9–GR12 over the ordinal lock
    /// identity, plus the GR22 skip-scan) as the plain read's BOOL. The runtime entry is the ONE governed
    /// Format-1 read shared with the keyed emitter, so <c>previous</c> is passed explicitly — taken from the
    /// <see cref="BoundRead.Kind"/> §2023:14.9.30.4 GR19 carries (kb/Work PB334).</summary>
    private string EmitReadSharedCall(BoundRead rd, string name, string tmp)
    {
        var (retryKind, retryAmount) = RenderRetry(rd.Retry);
        return RuntimeApi.FileReadSharedOk(name, rd.Kind == ReadKind.Previous ? "true" : "false", RuntimeRecordLock(rd.Lock),
            rd.AdvancingOnLock ? "true" : "false", rd.IgnoringLock ? "true" : "false",
            retryKind, retryAmount, tmp);
    }

    /// <summary>The resolved <c>RECORD VARYING … DEPENDING ON</c> item of <paramref name="file"/> (ISO §2023:13.18.43
    /// data-name-1), or null when the phrase is absent or the name did not resolve. ⛔ THE ONE resolution: GR13 a)
    /// (the length WRITTEN), GR15 (the length READ BACK) and GR16 a) (the INTO sending size) are three rules over
    /// the SAME data item, and they were re-spelling the same four-part pattern independently.</summary>
    public Place? VaryingDepending(FileModel file) =>
        file is { Varying.DependingOperand: not null, VaryingDependingItem: { } d } ? places.Of(d) : null;

    /// <summary>The record-length argument for a WRITE/REWRITE on a RECORD VARYING … DEPENDING file (ISO
    /// §2023:13.18.43.4 GR13a — the DEPENDING item's content names the record length), or null when the statement
    /// writes the record's own size (GR13b/c — on a varying file the runtime takes the image's length; on a
    /// fixed file it pads to the record width).</summary>
    public string? VaryingLengthArg(FileModel file) =>
        VaryingDepending(file) is { } dep ? RuntimeApi.HostInt32(PlaceRenderer.CountRead(dep)) : null;

    /// <summary>The record-length argument of a WRITE, REWRITE or RELEASE of <paramref name="record"/> whose file sends it no shorter than
    /// <see cref="FileModel.ReleaseFloor"/> (--std 85, a format 3 clause of an indexed or sort-merge file; kb/Work PB6827): the larger of the
    /// record's current size (its OCCURS DEPENDING ON occurrences, §1985:II.2.1.4.2) and the floor. The image sent with it is the record AREA's
    /// (<see cref="SentRecordImage"/>, <see cref="FileModel.TransfersPastRecord"/>), so the runtime's cut keeps the area's content past the record.
    /// Null when the floor does not apply.</summary>
    public static string? FloorLengthArg(FileModel file, Place record) =>
        file.ReleaseFloor(record.Item) is { } floor
            ? $"global::System.Math.Max(({RecordAreaImage.SendImage(record)}).Length, {floor})"
            : null;

    /// <summary>The record-length argument of a sequential-organization REWRITE — §2023:13.18.43.4 GR13's number of
    /// bytes in the record, which §2023:14.9.35.4 GR16 (record sequential: '44' unless it EQUALS the replaced record's)
    /// and GR17 b)/c) (line sequential: '44' when greater, space-filled when less) compare. The DEPENDING item's
    /// content when the file has one (GR13 a)); on a FIXED-length file the byte size of record-name-1 itself
    /// (GR13 b)), a compile-time constant in the same byte basis that sizes the file's records
    /// (<see cref="FileModel.RecordWidth"/> is the widest of these) — the runtime's −1 on a fixed file means the
    /// WRITE's whole-record-area rule, which is exactly what a shorter record-name-1 must NOT get here (kb/Work
    /// PB1168), and an image's character count is not a byte count for every record shape (a pointer-class
    /// record sends no character image); and −1 on a variable-length file without DEPENDING, whose image is the
    /// record at its current length (GR13 b)/c)).
    /// <para>⛔ A VARIABLE-LENGTH record-name-1 in a FIXED-length file (D-FRA (vi), <see cref="FileModel.FixedFormRecords"/>)
    /// is the size it occupies in the fixed form — every member at its maximum, <see cref="RecordLayout.MaxRecordSize"/>
    /// (the sum §2023:13.18.43.4 GR8b states) — never <see cref="RecordLayout.PhysicalWidth"/>, which is only the record's FIXED run:
    /// a REWRITE of a record that exactly fills the file's integer-1 bytes was refused '44' as "3 bytes".</para></summary>
    private static string RewriteLengthArg(BoundRewrite rw, string? dependingArg) =>
        dependingArg ?? (rw.File.RecordSizeVaries ? "-1"
            : (RecordLayout.IsVariableLengthRecord(rw.Record.Item) ? RecordLayout.MaxRecordSize(rw.Record.Item)
                : RecordLayout.PhysicalWidth(rw.Record.Item)).ToString());

    /// <summary>After a SUCCESSFUL read of a RECORD VARYING … DEPENDING file, store the just-read record's length
    /// into the DEPENDING item (ISO §2023:13.18.43.4 GR15; GR12 — an unsuccessful READ leaves it unchanged, so the call
    /// site sits inside the success branch).</summary>
    public void EmitReadLengthStore(FileModel file)
    {
        if (VaryingDepending(file) is not { } dep) return;
        arith.StoreArith(dep, new NumX(RuntimeApi.FileLastReadLength(FileKeyExpr(file)), 0), CobolRounding.Truncation);
    }

    /// <summary>READ file [INTO x] [AT END …][NOT AT END …] (ISO §2023:14.9.30): on success the record image is
    /// distributed into the FD record area (and, with INTO, MOVEd to the target); the AT END / NOT AT END imperative
    /// branches on the at-end condition. After an UNSUCCESSFUL read the record area's content is spec-UNDEFINED
    /// (§2023:14.9.30.4 GR18 "unless otherwise specified…"); WiseOwl COBOL's documented refinement is that the area is
    /// UNCHANGED — the store sits in the success branch only — extending the spec's own rule for every other
    /// unsuccessful I-O verb (REWRITE GR14 / WRITE GR15 / DELETE GR8 / START GR2 all say "unaffected"). The
    /// legacy's LOW-VALUE fill there was a byte-engine artifact (ST146A's golden is re-baselined over it,
    /// DEVLOG 570).
    /// <para>⚠ THE ONE EXCEPTION is §2023:9.1.13.6 item 4 b)'s '34' (kb/Work PB1513): the READ is unsuccessful BECAUSE of what
    /// the landed record's OCCURS DEPENDING ON item says, so the verdict is known only after the record has landed in
    /// the area (<see cref="OdoRecordExceedsMaximum"/>) and the area then HOLDS that record. Its content after an
    /// unsuccessful READ is undefined anyway (§2023:14.9.30.4 GR18), so this is within the standard, not a divergence; the
    /// success-only steps — the DEPENDING length store, INTO, NOT AT END — still follow the verdict. The keyed READ
    /// (<c>KeyedIoEmitter.EmitRead</c>) and the SORT/MERGE USING transfer have the same shape.</para></summary>
    public void EmitRead(BoundRead rd)
    {
        var w = ctx.Writer;
        if (rd.Unsupported is { } u) { w.Line(LoudStmt(u)); debug.LandAfterAction(); return; }
        string name = FileKeyExpr(rd.File);
        string tmp = $"__rd{ctx.Names.NextRead()}";
        // The read record is made available in the WHOLE record area — store through the LARGEST record's view
        // (PlaceTable.RecordArea, ISO §2023:13.18.33.4 GR3); a shorter Records[0] window would truncate the
        // splice (ST111A).
        Place? area = places.RecordArea(rd.File);
        // §2023:9.1.16 record locking on the sequential organization (P10 Step 8): EVERY READ routes through the
        // governed runtime entry — the next ordinal's pre-read conflict check (§2023:14.9.30.4 GR9, FPI unchanged on a
        // 51 per GR10a), the GR11 lock discipline, and the GR22 ADVANCING ON LOCK skip-scan. Unconditional
        // (kb/Work PB683): only the runtime can see an OPEN statement's own SHARING phrase (§2023:9.1.15), and it
        // governs the retrieval for EVERY connector — §2023:9.1.16 makes a locked record inaccessible to another file
        // connector whatever that connector's own LOCK MODE clause says (kb/Work PB669).
        // §2023:14.9.30.4 GR19's read kind rides INSIDE that one call as the direction of the retrieval; GR21's
        // sequential-file rules b)/c) then select the record NUMBER from it (kb/Work PB334). With one call shape
        // there is no longer a second place to drop it — which is how `READ … PREVIOUS` became a forward read.
        string readCall = EmitReadSharedCall(rd, name, tmp);
        // §2023:9.1.13.6 item 4 b) (kb/Work PB1513): a record that LANDS with an OCCURS DEPENDING ON item making it too long
        // makes the READ unsuccessful — '34' — so the verdict on the READ is known only after the area store, and
        // every success-only step (length store, INTO, NOT AT END) follows the verdict, not the physical retrieval.
        string cond = readCall;
        bool stored = false;
        if (OdoRecordExceedsMaximum(rd.File) is { } tooLong)
        {
            cond = $"__rok{ctx.Names.NextRead()}";
            w.Line($"bool {cond} = {readCall};");
            using (w.Block($"if ({cond})"))
            {
                EmitRecordAreaStore(rd.File, area, tmp, RuntimeApi.FileCurrentRecord(name), RuntimeApi.FileCurrentRecordExtents(name));
                using (w.Block($"if ({tooLong})"))
                {
                    w.Line($"{RuntimeApi.FileReadExceedsRecordMaximum(name)};   // §2023:9.1.13.6 item 4 b) — the READ is unsuccessful");
                    w.Line($"{cond} = false;");
                }
            }
            stored = true;
        }
        using (w.Block($"if ({cond})"))
        {
            if (!stored) EmitRecordAreaStore(rd.File, area, tmp, RuntimeApi.FileCurrentRecord(name), RuntimeApi.FileCurrentRecordExtents(name));
            EmitReadLengthStore(rd.File);   // §2023:13.18.43.4 GR15 — the just-read length into DEPENDING
            EmitStoreFileStatus(rd.File);
            // ⛔ A SUCCESSFUL READ RUNS THE EC HOOK TOO (kb/Work PB1382): a '0x' status (04, 06, 09 …) is
            // EC-I-O-WARNING (§2023:9.1.13.1) and, with it enabled (§2023:7.3.25.4 GR4), a WHEN / USE handles it and the NOT
            // phrase below is not executed (§2023:14.6.13.1.4 2)/3, kb/Work PB1120). OPEN and the keyed verbs already did.
            var hook = EmitUseHook(rd.File, "READ", atEndHandled: rd.AtEnd is not null, successArm: true);
            // READ … INTO is READ then MOVE THE CURRENT RECORD to the target (ISO §2023:14.9.30.4 GR4b) — the
            // move is BOUND (kb/Work PB348), its sender the record sliced to the §2023:13.18.43.4 GR16 byte count
            // through the ONE builder the keyed READ and the sort RETURN also use (kb/Work PB339).
            // X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c: the INTO phrase ran, so its receiver's section runs; rule 2 b: a READ that
            // delivered a record runs its file-name section, with the record read in DEBUG-CONTENTS (D20).
            if (rd.IntoMove is { } intoMove) move.Emit(intoMove);
            using (debug.OweAfterAction())
            {
                if (rd.NotAtEnd is { } not) EmitNotPhrase(hook, not);
                // §2023:14.9.30.4 GR13c — on a successful READ "control is transferred to the end of the READ statement,
                // or, if the NOT AT END phrase or NOT INVALID KEY phrase is specified, to imperative-statement-2".
                // The phrase is never conforming source on this arm (Format 1 has no INVALID KEY bracket — the
                // binder reports COBOL1720), so this renders only under --permissive, where the bind stands and
                // the block has to MEAN something rather than vanish. There is deliberately NO invalid-key arm: a
                // sequential-organization READ raises no '2x' status (§2023:9.1.13.5), so the condition cannot exist.
                if (rd.InvalidKey?.NotInvalid is { } notInvalid) EmitNotPhrase(hook, notInvalid);
            }
            debug.LandAfterActionKeeping();   // after the NOT phrases, which are inside the READ (kb/Work PB5295); kept for the arm below: a READ that delivered none runs the section too unless its AT END statement ran
        }
        using (w.Block("else"))
        {
            EmitStoreFileStatus(rd.File);
            EmitUseHook(rd.File, "READ", atEndHandled: rd.AtEnd is not null);
            // The AT END imperative runs ONLY for the at end status class (§2023:14.9.30.4 GR24c) — "If, during the
            // execution of the READ statement, the at end condition exists"); every other unsuccessful status,
            // GR21's '46' included (a LOGIC ERROR, §2023:9.1.13.7 GR6), is §2023:14.9.30.4 GR13's "neither an at end nor an invalid
            // key condition" and reaches a USE declarative through §2023:9.1.12 instead. The determination is on
            // IoStatusClass (kb/Work PB810).
            // X3.23-1985 USE FOR DEBUGGING general rule 2 b: the file-name section runs "after the execution of any READ statement (after any
            // other specified USE procedure) not resulting in the execution of an associated AT END or INVALID KEY imperative statement" —
            // so after the USE hook above, on every unsuccessful READ whose AT END statement did not run (D20).
            if (rd.AtEnd is { } at)
            {
                using (w.Block($"if ({IoStatusClass.AtEnd(RuntimeApi.FileStatus(name))})"))
                    statements.EmitStatementList(at);
                if (debug.HasFileNameAfterAction)
                    using (w.Block("else"))
                        debug.LandFileNameAfterFailure();
            }
            else debug.LandFileNameAfterFailure();
            debug.DiscardAfterAction();
        }
    }

    public void EmitRewrite(BoundRewrite rw)
    {
        var w = ctx.Writer;
        if (rw.Unsupported is { } u) { w.Line(LoudStmt(u)); debug.LandBeforeIo(); return; }
        if (rw.FromMove is { } fromMove) move.Emit(fromMove);   // §2023:14.9.35.4 GR7a — the BOUND implicit MOVE
        debug.LandBeforeIo();   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        string image = SentRecordImage(rw.File, rw.Record);   // THE ONE record-area channel (kb/Work PB327; D-WRT1, PB1907)
        // §2023:9.1.16/§2023:14.9.35.4 GR11-GR12 (P10 Step 8): EVERY sequential REWRITE routes through the governed runtime
        // entry — the pre-operation conflict check on the last-read record (51 leaves the record unrewritten)
        // and the GR12 lock discipline. Unconditional (kb/Work PB683), and the runtime body governs every
        // connector, opted in or not (kb/Work PB669). The status lands on the connector either way.
        var (retryKind, retryAmount) = RenderRetry(rw.Retry);
        string rwLenArg = RewriteLengthArg(rw, VaryingLengthArg(rw.File));
        // §2023:14.9.35.4 GR6 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record (kb/Work PB1195).
        string? released = BeginReleasedRecord(rw.File, rw.Record, ref image);
        // §2023:14.9.35.4 GR17c's space fill keys on record-name-1's category, carried by the statement (kb/Work PB1191).
        w.Line($"{RuntimeApi.FileRewriteShared(FileKeyExpr(rw.File), image, rwLenArg, RuntimeRecordLock(rw.Lock), retryKind, retryAmount, RecordAreaImage.SendExtents(rw.Record), FileModel.IsNationalRecord(rw.Record.Item), NamedRecordEntry(rw.File, rw.Record, rw.FilePhrase))};");
        EndReleasedRecord(rw.File, rw.Record, released, rwLenArg, RuntimeApi.FileStatus(FileKeyExpr(rw.File)));
        // The §2023:9.1.14 status snapshot for a --permissive INVALID KEY phrase, taken before the status store and
        // the USE hook — the WRITE arm above carries the full reasoning (kb/Work PB691).
        string? rst = null;
        if (rw.InvalidKey is not null)
        {
            rst = $"__rwst{ctx.Names.NextKeyedSeq()}";
            w.Line($"var {rst} = {RuntimeApi.FileStatus(FileKeyExpr(rw.File))};");
        }
        EmitStoreFileStatus(rw.File);
        var hook = EmitUseHook(rw.File, "REWRITE");   // invalidKeyHandled stays false: no '2x' status is reachable here (§2023:9.1.13.5)
        if (rst is not null) EmitInvalid(rst, rw.InvalidKey, hook);
    }

    /// <summary>⛔ THE ONE RECORD-AREA STORE of a READ / RETURN — "the record is made available in the record
    /// area" (ISO §2023:14.9.30.4 / §2023:14.9.34.4 GR3), and the area is EVERY record of the file (§2023:13.18.33.4 GR3) and of
    /// every file sharing it (§2023:12.4.6.4.4 GR2). Its two halves are determination D-FRA (docs/CONFORMANCE.md §3;
    /// kb/Work PB981): the CHARACTER half — <paramref name="area"/>, the largest character-window record, whose
    /// view spans the shared backing — takes the area image <paramref name="areaImage"/>; each OUT-OF-LINE
    /// record (<see cref="FileModel.OutOfLineRecords"/>, or the area itself when every record is out of line)
    /// takes the CURRENT RECORD <paramref name="currentRecord"/> at its own length, with the extent table it was
    /// sent with (<paramref name="currentExtents"/> — D-FRA (v), kb/Work PB1053), through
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
                EmitOutOfLineInto(area, currentRecord, currentExtents, fixedForm);
                // A file whose every record is out of line has no character window of its own, but a file of its
                // SAME RECORD AREA clause may: the shared character area holds the record too (§2023:12.4.6.4.4 GR2;
                // the READ twin of the released-record rule, kb/Work PB1195). It takes the CURRENT RECORD, not the
                // area image: an out-of-line file's area image is cut to its own character width, which is not the record.
                if (AreaCharacterViewFor(file, area.Item) is { } peerChars) EmitImageInto(peerChars, currentRecord, storesIntoOwnItem: false);
            }
            else EmitImageInto(area, areaImage, storesIntoOwnItem: file.AreaHasOneDescription);
        }
        foreach (var record in file.OutOfLineRecords)
            if (places.Of(record) is { } place)
                EmitOutOfLineInto(place, currentRecord, currentExtents, fixedForm);
    }

    /// <summary>Make the current record available in ONE out-of-line record (D-FRA; kb/Work PB981) — the
    /// receiving inverse of <see cref="RecordAreaImage.SendImage"/>'s out-of-line arms, arm for arm: a
    /// variable-length group decomposes the contiguous record (§2023:8.5.1.11.2) through its generated
    /// <c>FromContiguousImage</c>; a dynamic-length record takes the record as its new content (§2023:8.5.1.10.4 —
    /// "the new value becomes the content of the item", truncated on the right at its maximum; a NATIONAL one
    /// decodes the record's byte pairs first, the inverse of its NatBytes image); a pointer or message-tag record decodes the 8-position token the file carried (kb/Work PB4838);
    /// an object-reference record has no character image, so the record does not reach it and its value is unchanged.</summary>
    internal void EmitOutOfLineInto(Place record, string currentRecord, string currentExtents, bool fixedForm = false)
    {
        var w = ctx.Writer;
        var item = record.Item;
        if (item.IsGroup)
        {
            w.Line(PlaceRenderer.WriteVarGroupContiguous(record, currentRecord, currentExtents,
                $"record area '{item.CobolName}' read", fixedForm));
            return;
        }
        if (item.IsDynamicLength)
        {
            // §2023:12.3.7.4 GR18 / GR19 (kb/Work PB1094): a record that names a DYNAMIC LENGTH STRUCTURE holds its data
            // between its length field and its delimiter, and the structure itself says where the data ends — the
            // exact inverse of RecordAreaImage.SendImage's elementary arm. The data is then the item's image.
            var structure = RecordLayout.StructureOf(item);
            string data = currentRecord;
            if (structure is not null)
            {
                data = $"__dyn{ctx.Names.NextKeyedSeq()}";
                w.Line($"string {data} = {RuntimeApi.DynStructureUnframe(structure.Code, currentRecord)};");
            }
            string content = ReceivingStore.ContentCharacters(item, data);
            // D-FRA (vi): the fixed form of a dynamic-length record fills its whole field with the content and spaces;
            // the spaces are padding, never data (the group arm drops them member by member, in Decompose). A
            // STRUCTURED record's data is already exact — its length field or delimiter ended it — so a trailing space
            // of the data is data, never padding.
            if (fixedForm && structure is null) content = $"({content}).TrimEnd(' ')";
            w.Line(PlaceRenderer.Write(record, ReceivingStore.Characters(item, content, "0")));   // the ONE elementary character store (PB871)
            return;
        }
        // A pointer or message-tag record decodes the 8-position token the file carried (kb/Work PB4838; the exact inverse of
        // RecordAreaImage.Of's elementary slot arm); an object-reference record has no character image, so nothing of
        // the record lands in it (A.1 items 210/216, D-FRA).
        if (SlotWindow.CarriesTokenImage(item))
        {
            w.Line(PlaceRenderer.Write(record, RuntimeApi.SlotFromImage(item, RuntimeApi.StrStore(currentRecord, $"{item.ByteWidth}"))));
            return;
        }
        w.Line($"// '{item.CobolName}' — object-reference record: no character image, the READ leaves its value unchanged (D-FRA)");
    }

    /// <summary>⛔ THE C# CONDITION "the record the READ just landed is made too long by its OCCURS DEPENDING ON item",
    /// or null when the rule has nothing to ask (kb/Work PB1513). §2023:9.1.13.6 item 4 b): <i>"A READ statement is
    /// unsuccessfully executed because the records are variable in length because of an OCCURS DEPENDING ON clause
    /// in the record in the associated record description entry and the associated DEPENDING ON item contains a
    /// value that makes the number of bytes in the record exceed the value specified or implied by the file
    /// description entry"</i> — '34'. The record's byte size at a count <c>n</c> is §2023:13.18.43.4 GR13c's: the fixed
    /// portion plus the table at <c>n</c> occurrences (the very arithmetic <see cref="OdoModel.WrapGroup"/> sizes a
    /// group operand by, bit-granular when the subtree holds a USAGE BIT leaf), and "the value specified or
    /// implied by the file description entry" is the file's maximum record size (<see cref="FileModel.VaryMax"/>
    /// for a variable-length file, else <see cref="FileModel.RecordWidth"/> — which an explicit
    /// <c>RECORD CONTAINS</c> raises above the largest description). The test is therefore a compile-time constant
    /// LIMIT on the count, the largest <c>n</c> whose size still fits, so the emitted code is one comparison of the
    /// DEPENDING ON item against a literal.
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md D-ODO2): the rule speaks of "THE record in the associated record
    /// description entry" — one description. A file description with several record descriptions (implicit
    /// redefinitions of one area, §2023:13.18.33.4 GR3) has no one description the READ is associated with, and
    /// evaluating a description's count over bytes that belong to another record type would reject every legal
    /// record of the other types, so the rule is asked of a file with exactly ONE record description. The
    /// DEPENDING ON item may lie in the record or outside it; it is read AFTER the record has landed, which is the
    /// only moment a count carried in the record has a value.</para></summary>
    internal string? OdoRecordExceedsMaximum(FileModel file)
    {
        // ⛔ EDITION (kb/Work PB5811): the rule is 2023's alone — the 1985, 2002 and 2014 permanent-error lists have no such
        // condition (cite.py --find over each edition: the text is only in §2023:9.1.13.6 GR4b), and §1985:IX.4.5.4 GR18 makes a
        // READ of a record longer than the file's maximum successful. An older edition's READ is plain success.
        if (ctx.Data.DialectLevel < 2023) return null;
        if (file.Records.Count != 1) return null;
        var record = file.Records[0];
        if (DataItem.OdoTableBeneath(record) is not { OccursSpec: { } spec } table || spec.Depending is not { } depItem
            || places.Of(depItem) is not { } dep)
            return null;
        int max = table.Occurs ?? spec.Max;
        bool bits = record.HasBitDescendant && BitLayout.StartBitOf(record, table) >= 0;
        int elem = bits ? BitLayout.StrideBits(table) : RecordLayout.PhysicalOccurrenceWidth(table);
        long fixedUnits = bits ? BitLayout.StartBitOf(record, table) : RecordLayout.PhysicalWidth(record) - RecordLayout.Product(elem, max);
        // The record's size in BYTES at n occurrences (GR13 c) — bits round up to the byte the last one ends in (GR4). ⛔ n is a
        // HYPOTHETICAL count, past the table's maximum while the search runs, so the size is no item's: it stays in 64 bits and is
        // never narrowed (kb/Work PB5695 review R2-2: a bit + OCCURS DEPENDING record under RECORD VARYING TO 500000000 crashed).
        long BytesAt(long n) => bits
            ? BitLayout.Characters(RecordLayout.Plus(fixedUnits, BitLayout.TableBitsAtCount(table, n)))
            : RecordLayout.Plus(fixedUnits, RecordLayout.Product(n, elem));
        long fdMax = file.RecordSizeVaries ? file.VaryMax : file.RecordWidth;
        long limit = max;
        for (int guard = 0; BytesAt(limit + 1) <= fdMax && guard < (1 << 22); guard++) limit++;
        while (limit >= 0 && BytesAt(limit) > fdMax) limit--;
        return $"{PlaceRenderer.CountRead(dep)} > {limit}L";
    }

    /// <summary>Land the record an IMPLICIT READ (the SORT/MERGE USING transfer) just retrieved into the file's record
    /// area, through the same store a READ statement uses — what a file whose record description is judged by its own
    /// content (<see cref="OdoRecordExceedsMaximum"/>) needs before the judgment can be made.</summary>
    internal void EmitImplicitReadLanding(FileModel file, string areaImage)
    {
        string name = FileKeyExpr(file);
        EmitRecordAreaStore(file, places.RecordArea(file), areaImage, RuntimeApi.FileCurrentRecord(name),
            RuntimeApi.FileCurrentRecordExtents(name));
    }

    /// <summary>⛔ THE CHARACTER-WINDOW RECORD a released OUT-OF-LINE (or FILE-phrase) record must reach for the shared character area to
    /// hold it, or null when none is needed: the released record is itself a character-window record (it IS the
    /// shared backing — the other character-window records of the area see it for free), or no file of the area
    /// has a character-window record. Among the area files' views it is the WIDEST, so the store spans the whole
    /// shared backing (§2023:13.18.33.4 GR3: every record of the area redefines the same storage).</summary>
    private Place? AreaCharacterViewFor(FileModel file, DataItem released)
    {
        // ⛔ A released record that is one of the area's own character-window records IS the shared backing. The FROM operand of a
        // WRITE / REWRITE with the FILE phrase is not one (it is the implicit record, §2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9; kb/Work PB5579),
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

    /// <summary>⛔ THE IMAGE A WRITE / REWRITE SENDS (determination D-WRT1, docs/CONFORMANCE.md §3; kb/Work PB1907).
    /// <see cref="RecordAreaImage.SendImage"/> of record-name-1, except where the statement transfers more bytes
    /// than record-name-1 holds (<see cref="FileModel.TransfersPastRecord"/>): §2023:14.9.51.4 GR13 and §2023:14.9.35.4 GR15
    /// leave the content of those bytes undefined (Annex A.2 items 64 and 49), as §2002:14.8.47.3 GR12 and §2002:14.8.33.3 GR15 do at
    /// COBOL-2002 (the 2002 Annex B.2 items 68 and 48), and the compiler's determination is
    /// the record area's content at those positions — so the statement sends the image of the area
    /// (<c>PlaceTable.RecordArea</c>, the widest record's view over the one shared backing,
    /// §2023:13.18.33.4 GR3), whose leading positions ARE record-name-1. The runtime's <c>Stored</c> then cuts it to the
    /// transferred length or pads it past the backing with spaces, unchanged. The FROM phrase needs no case of its
    /// own: its implicit MOVE into record-name-1 has already run when this is asked (§2023:14.9.51.4 GR5a).</summary>
    internal string SentRecordImage(FileModel file, Place record) =>
        file.TransfersPastRecord(record.Item) && RecordAreaSendImage(file) is { } area
            ? area
            : RecordAreaImage.SendImage(record);

    /// <summary>⛔ THE IMAGE OF THE WHOLE RECORD AREA (kb/Work PB5217) - what a WRITE or REWRITE sends for the bytes past a
    /// shorter record-name-1 (<see cref="SentRecordImage"/>) and what a keyed READ, DELETE or START reads its key out of. The
    /// area is the storage every level-1 entry of the file implicitly redefines (§2023:13.18.33.4 GR3), so it is read at its
    /// full width (<see cref="AreaUse.Whole"/>), never through its widest record's OCCURS DEPENDING view: that
    /// record's DEPENDING item describes that record's current size, not the area's or another record's, and cutting the
    /// image to it lost the rest of a shorter record and any key that lies past it. Null for a file whose record area could
    /// not be resolved.</summary>
    internal string? RecordAreaSendImage(FileModel file) =>
        places.RecordArea(file) is { } area ? RecordAreaImage.SendImage(area, AreaUse.Whole) : null;

    /// <summary>⛔ DOES THE RECORD A STATEMENT JUST RELEASED HAVE ANYWHERE TO BE "ALSO AVAILABLE"? (§2023:14.9.51.4 GR4
    /// for WRITE, §2023:14.9.35.4 GR6 for REWRITE, §2023:14.9.32.4 GR3 for RELEASE — one rule, three statements; kb/Work
    /// PB1195.) The rule is the SAME RECORD AREA clause's: <i>"The logical record is also available as a record of
    /// other file-names referenced in the same SAME RECORD AREA clause ... as well as the file associated with
    /// record-name-1"</i>. Character-window records share one backing, so among them it holds for free; it needs
    /// an emitted store exactly where an OUT-OF-LINE record (D-FRA, <see cref="RecordLayout.IsOutOfLineRecord"/>) is on
    /// either side — the released record is out of line (the shared character area must be told), or some other
    /// record of the area is (<see cref="FileModel.OutOfLineRecordsOfArea"/>). Decided at compile time, so a
    /// program with no such pair renders byte-for-byte as before.</summary>
    internal bool ReleasedRecordNeedsAlsoAvailable(FileModel file, Place released) =>
        file.SameRecordAreaPeers.Any()
        && (AreaCharacterViewFor(file, released.Item) is not null
            || file.OutOfLineRecordsOfArea(released.Item).Any());

    /// <summary>The first half of a released record's "also available" rule (see
    /// <see cref="ReleasedRecordNeedsAlsoAvailable"/>): when it applies, declares the local that holds the record
    /// image the statement sends and rewrites <paramref name="image"/> to that local, so the statement and the store
    /// after it (<see cref="EndReleasedRecord"/>) use one evaluation. Returns the local's name, or null when the rule
    /// has nowhere to store and the statement renders exactly as before.</summary>
    internal string? BeginReleasedRecord(FileModel file, Place record, ref string image)
    {
        if (!ReleasedRecordNeedsAlsoAvailable(file, record)) return null;
        string local = $"__rel{ctx.Names.NextKeyedSeq()}";
        ctx.Writer.Line($"string {local} = {image};");
        image = local;
        return local;
    }

    /// <summary>The second half: after the statement, on a SUCCESSFUL completion only (§2023:14.9.35.4 GR6 "a successful
    /// execution"; the status is the connector's, read as the statement's own <paramref name="statusExpr"/>), store
    /// the released record — at the length GR13 gives it (<paramref name="lengthArg"/>) — into the other records of
    /// the area. A null <paramref name="released"/> (the rule has nothing to do) emits nothing.</summary>
    internal void EndReleasedRecord(FileModel file, Place record, string? released, string lengthArg, string statusExpr)
    {
        if (released is null) return;
        using (ctx.Writer.Block($"if ({IoStatusClass.Successful(statusExpr)})"))
            EmitReleasedRecordAlsoAvailable(file, record, RuntimeApi.FileReleasedRecord(released, lengthArg),
                RecordAreaImage.SendExtents(record));
    }

    /// <summary>⛔ THE ONE "ALSO AVAILABLE" STORE of a released record — the WRITE / REWRITE / RELEASE twin of
    /// <see cref="EmitRecordAreaStore"/>, and built from the same two halves so a record released and a record read
    /// reach the same records of the area: the CHARACTER half (<see cref="AreaCharacterViewFor"/>) through
    /// <see cref="EmitImageInto"/>, each OTHER out-of-line record of the area through <see cref="EmitOutOfLineInto"/>.
    /// Emitted only after a SUCCESSFUL statement (§2023:14.9.35.4 GR6 says "a successful execution"). The released
    /// record is the statement's own — <paramref name="releasedRecord"/> is a C# string expression of it at its
    /// released length (<see cref="RuntimeApi.FileReleasedRecord"/>) and <paramref name="extents"/> its extent table
    /// expression or null — never re-read from the record area after the statement.</summary>
    internal void EmitReleasedRecordAlsoAvailable(FileModel file, Place released, string releasedRecord, string? extents)
    {
        if (AreaCharacterViewFor(file, released.Item) is { } chars) EmitImageInto(chars, releasedRecord, storesIntoOwnItem: false);
        foreach (var record in file.OutOfLineRecordsOfArea(released.Item))
            if (places.Of(record) is { } place)
                EmitOutOfLineInto(place, releasedRecord, extents ?? "null");
    }

    /// <summary>Store a read record image into the FD record area: a character-image group distributes via FromImage;
    /// an elementary record decodes the image into its own representation through
    /// <see cref="ReceivingStore.StorageArea"/> (kb/Work PB1556).
    /// <para>⛔ <paramref name="storesIntoOwnItem"/> is whether the image is a STORE of characters into the record's own
    /// item (D-B5 converts a boolean item's characters, <see cref="ReceivingStore.StorageArea"/>) or the BYTES of storage
    /// other descriptions share (<see cref="ReceivingStore.VerbatimStorageArea"/>): true only for a READ / RETURN into an
    /// area with one description (<see cref="FileModel.AreaHasOneDescription"/>). A shared area (a multi-record FD, a SAME
    /// RECORD AREA peer's view, the "also available" store of a released record) and an APPLY COMMIT restore (§2023:14.9.36.4
    /// GR3, back to the state at the last COMMIT) hold bytes another description reads, so converting them would rewrite
    /// that description's content (kb/Work PB3697, review R1-1 and R1-2).</para></summary>
    public void EmitImageInto(Place record, string imageExpr, bool storesIntoOwnItem)
    {
        var w = ctx.Writer;
        // A character-image group record distributes the read image into its typed leaves via the generated FromImage.
        // A Tier-B view record (a multi-01 FD whose shared area is a synthesized REDEFINES) has no struct to call
        // FromImage on — its Read() is a string window — so splice the padded image into its backing via Write, as for
        // an elementary record. (Mirrors EmitGroupImage's RedefViewPlace handling.)
        if (record.Item.IsGroup)
        {
            // A STORAGE-boundary write: the WHOLE record image, whatever the record area's storage shape (a
            // record struct, a Tier-B view over a shared area, an occurs-depending record — kb/Work PB80) — the
            // ONE full-image store. A mixed-usage record area distributes through the generated FromImage (its
            // BINARY/PACKED/COMP-5/float leaves decode their byte slices — DESIGN §14.4/§8.2); a
            // record that is variable-length or pointer/object-leafed is the loud Tier-C island inside the helper (§1.4; kb/Work PB164 + R40).
            // ⛔ THE FIT WIDTH IS THE RECORD'S BYTE EXTENT (kb/Work PB327) — §2023:14.9.30.4 GR14/GR15 measure a
            // record in BYTES, and FromImage distributes a byte image. ByteWidth IS ImageWidth for every leaf
            // kind but NATIONAL, so this is byte-identical for national-free records.
            w.Line(PlaceRenderer.WriteRecordAreaImage(record, RuntimeApi.StrStore(imageExpr, $"{record.Item.ByteWidth}"),
                $"record area '{record.Item.CobolName}' read"));
            return;
        }
        // ⛔ AN ELEMENTARY RECORD AREA DECODES ITS STORAGE BYTES (kb/Work PB1556) — the receiving inverse of
        // RecordAreaImage.Of, arm for arm, through THE ONE elementary storage-area store: a record
        // description entry may be a single elementary item of ANY usage, and §2023:14.9.30.4 GR13c / §2023:14.9.34.4
        // GR3 make the record "available in the record area" — its bytes, whatever the item's representation.
        // The area is fitted to the record's BYTE extent (§2023:14.9.30.4 GR14/GR15 measure a record in bytes).
        // ⛔ A NATIONAL record area is NOT fitted first (kb/Work PB327): NatReadWindow fills a position the image
        // is too short to hold with the NATIONAL space, which is precisely §2023:14.9.30.4 GR15's "If the record-area
        // associated with file-name-1 is specified implicitly or explicitly as national, a trailing space is
        // defined to be the national space character" — a byte-level space pad would manufacture U+2020 instead.
        var item = record.Item;
        string area = item.Pic is { Usage: Usage.National } ? imageExpr : RuntimeApi.StrStore(imageExpr, $"{item.ByteWidth}");
        string positions = ReceivingStore.StoragePositions(record);
        w.Line(storesIntoOwnItem
            ? ReceivingStore.StorageArea(record, area, positions)
            : ReceivingStore.VerbatimStorageArea(record, area, positions));
    }

    /// <summary>After an I/O verb, store the file's two-character I-O status into its FILE STATUS item (ISO §2023:9.1.13),
    /// when the SELECT declared one.</summary>
    public void EmitStoreFileStatus(FileModel file)
    {
        // ISO §2023:12.4.5.8 / §2023:9.1.13.1 — the two-character status is stored into the FILE STATUS item as part of
        // the I/O statement's execution, BEFORE any exception processing.
        if (file.FileStatusOperand is null) return;   // no FILE STATUS clause — nothing to store
        // An INHERITED GLOBAL file stores into the OWNER's status item (§2023:12.4.5.8.4 GR1 NOTE 1 - the item is updated by
        // contained-program references to the global file-name even though it is a LOCAL name of the owner): the item
        // is one of the file's clause operands, which the contained unit's table holds like every other (kb/Work PB4454).
        Place? place = places.FileStatusOf(file);
        if (file.FileStatusItem is not { } item || place is null)
        {
            // §1.4 loud-guard doctrine: a DECLARED FILE STATUS name that did not resolve is never silent.
            ctx.Writer.Line(LoudStmt($"FILE STATUS item '{file.FileStatusOperand?.Name}' is not resolvable to storage (ISO §2023:12.4.5.8)"));
            return;
        }
        string status = RuntimeApi.StrStore(RuntimeApi.FileStatus(FileKeyExpr(file)), $"{item.Pic?.Length ?? item.ImageWidth}");
        if (item.IsGroup && place is not RedefViewPlace)
        {
            // Same image-capability rule as every other group receiver (DESIGN §14.4): a mixed-usage
            // status group distributes via FromImage; only a VARIABLE-LENGTH group or a group with a pointer/object-class leaf stays loud (§1.4; kb/Work PB164 + R40).
            if (!item.IsImageCapable)
            {
                ctx.Writer.Line(LoudStmt(TierCIsland.Reason(item, "FILE STATUS into group")));
                return;
            }
            // A GROUP status item fills without conversion through the image facility (§2023:14.9.25.4 GR4 — the
            // CCVS shape `01 SQ-FS2-STATUS. 03 KEY-1 PIC X. 03 KEY-2 PIC X.`); a struct field cannot take the
            // raw string write.
            ctx.Writer.Line(PlaceRenderer.WriteFullGroupImage(place, status, "FILE STATUS group"));   // the ONE full-image store (kb/Work PB80)
            return;
        }
        ctx.Writer.Line(PlaceRenderer.Write(place, status));
    }

    /// <summary>The C# <c>int</c> expression for an ADVANCING line count (a literal or a numeric data-name), narrowed
    /// only through the saturating <c>RuntimeApi.HostInt32</c> / <c>HostInt32Literal</c> (kb/Work PB1033): a cast wrapped
    /// a 10-digit count, and a literal past <c>int</c> was CS0221. A count past the carrier advances
    /// 2,147,483,647 lines — docs/CONFORMANCE.md §3 "Integer operands and host carriers".</summary>
    private string LinesExpr(BoundOperand lines) => lines switch
    {
        BoundNumericLiteral n => RuntimeApi.HostInt32Literal(n.Text),
        BoundOperandError e => LoudValue("int", e.Feature),
        // An integer identifier (§2023:14.9.51.3 SR14 — identifier-2 an integer data item) reads by VALUE through the ONE integer
        // landing (kb/Work PB86's sweep: the raw read mis-counted a P-scaled item; the `_ => "1"` default was a swallow).
        _ => RuntimeApi.HostInt32(NumericRenderer.Align(num.AsNum(lines, ReceiverContext.None), 0)),
    };
}
