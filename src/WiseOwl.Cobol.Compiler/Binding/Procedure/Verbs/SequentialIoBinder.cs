// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The sequential file-I/O verb binder (P7 Step 10h — a real collaborator over
/// <see cref="BinderContext"/>, carved from the core partial; ISO §2023:14.9.27/.6/.51/.30/.35; DESIGN
/// §8): OPEN/CLOSE/WRITE/READ/REWRITE with the keyed reroutes (the emitter-mirror SeqIo↔KeyedIo cycle), ADVANCING
/// (the SPECIAL-NAMES mnemonic zero-advance via <see cref="BinderContext.Mnemonics"/>), and the SD loud-guard
/// seam. The <c>… FROM</c> / <c>… INTO</c> phrases are IMPLICIT MOVES and are bound as such by
/// <c>MoveBinder.BindFromPhrase</c> / <c>BindIntoPhrase</c> — the former <c>WriteSource</c>
/// operand hand-off, which applied none of the three verbs' phrase rules, is gone. The WRITE SR13/SR18/SR19 and OPEN
/// checks live in <see cref="WriteRules"/> and <see cref="OpenRules"/> (pure checks);
/// <c>BindRetry</c> stays a shared spine member on the host.</summary>
internal sealed class SequentialIoBinder(BinderContext ctx, StatementBindContext host, KeyedIoBinder keyedIo,
    FileLockBinder fileLock)
{
    private readonly OpenRules _openRules = new(ctx.Edition);
    private readonly WriteRules _writeRules = new(ctx.Edition);

    private ReadPhraseBinder readPhrases => keyedIo.ReadPhrases;

    public BoundStatement BindOpen(Core.OpenStatementContext o)
    {
        var opens = new List<BoundStatement>();
        foreach (var clause in o.openClause())
        {
            BoundOpenMode mode = OpenModeOperand.Of(clause.openMode());
            // ⛔ THE PHRASES ARE SCOPED TO THIS GROUP, WHICH IS WHY THEY ARE DECLARED INSIDE THIS LOOP.
            // §2023:14.9.27.2's general format nests [sharing-phrase] and [retry-phrase] INSIDE the outer repeated
            // group, beside the open mode and the file-names they govern; the outer group carries the trailing
            // ellipsis. §2023:14.9.27.4 GR20 then lists all four together — "These separate OPEN statements would
            // each have the same open mode specification, the sharing-phrase, retry-phrase, and REWIND phrase
            // as specified in the OPEN statement" — and the open mode is unarguably per-group, so the phrases
            // beside it are too. Hoisting either to statement scope let one group's phrase govern every file
            // in the statement, which both destroyed a sibling file's file-control sharing at run time and
            // rejected legal source at SR8.
            // The 2002 EDITION gate is elsewhere: the post-bind VersionConformancePass (Step 14c) recognizes
            // the SHARING phrase on the parse tree; the binder just records it.
            SharingMode? sharing = clause.sharingPhrase() is { } sp && sp.sharingMode() is { } sm
                ? FileControlBinder.MapSharing(sm)   // ONE mapper for both writers of the `sharingMode` production
                : null;
            // What evaluates the RETRY phrase's expression is each separate OPEN's own (GR20), so it is taken off the statement's queues here and
            // given to every implicit statement of this group (StatementBinder.ImplicitStatement).
            var retryMark = host.Window.Mark;
            RetrySpec? retry;
            List<BoundStatement>? retrySteps;
            using (ctx.Data.Procedure.OperandEvaluations.Enter(default))
            {
                retry = fileLock.BindVerbRetry(clause.retryPhrase());
                retrySteps = host.Window.DrainPerEvaluation(retryMark);
            }
            foreach (var spec in clause.openFileSpec())
            {
                using var atFile = ctx.Edition.At(spec.dataReference());
                // The ONE file-name resolution step (§2023:8.4.2.1 through COBOL1639).
                if (!ctx.FileOperands.ResolveFile(spec.dataReference(), "OPEN", out var file, admitsReportFile: true)) return BoundRejected.Reported(ctx.Edition);
                // §2023:14.9.27.3 SR8: OPEN … SHARING WITH ALL OTHER (clause or phrase) requires a LOCK MODE clause,
                // unless file-name-1 is subject to an APPLY COMMIT clause. The effective mode is THIS group's
                // phrase over the file-control clause — §2023:14.9.27.4 GR23: "If there is no SHARING phrase on the
                // OPEN statement, then file sharing is completely specified in the file control entry."
                // ⛔ THIS IS SR8's ONLY SITE: the rule speaks about the OPEN statement's
                // operand, so a file control entry cannot host it. The full antecedent lives in the callee.
                ctx.Data.ApplyCommit.ScreenApplyCommitSubject(file, clause.sharingPhrase() is not null, "OPEN with a SHARING phrase",
                    "ISO §2023:14.9.27.3 SR7: \"The sharing phrase shall not be specified for a file subject to an APPLY "
                    + "COMMIT clause\"");   // SR7 — the phrase, never the file control entry's clause
                _openRules.CheckOpenSharingAllOther(file, sharing ?? file.Sharing);   // SR8 — pure check
                _openRules.CheckOpenModeForFile(file, mode);                          // SR1 + SR2 — pure check
                // ⛔ THE ONE READ of the per-file-name TAPE PHRASE — `openFileSpec`'s
                // `(REVERSED | WITH? NO REWIND)?` alternation, which §2023:14.9.27.2 prints as one bracket beside
                // each file-name. BOTH alternatives land in ONE enum slot on the bound entry, because the
                // grammar makes them mutually exclusive and a bool per phrase is a second place for the next
                // one to be dropped — which is exactly the failure: NO REWIND given a field of its own and
                // REVERSED left reading nothing, so `OPEN INPUT F REVERSED` compiles at --std 85 and delivers
                // the records FORWARD with no diagnostic. Reading `spec.REWIND()` — not
                // `spec.NO()` — keeps the NO REWIND arm keyed on the phrase's own required word rather than on
                // a word the grammar shares with other phrases.
                // The 2002 EDITION gate for REVERSED stays where every removal gate lives, the post-bind
                // VersionConformancePass (`open-reversed-removed-2002`, COBOL0902); NO REWIND survives into
                // 2023 ungated. This binder is edition-agnostic and binds the phrase the source wrote.
                BoundOpenTapePhrase tape =
                    spec.REWIND() is not null ? BoundOpenTapePhrase.NoRewind
                    : spec.REVERSED() is not null ? BoundOpenTapePhrase.Reversed
                    : BoundOpenTapePhrase.None;
                // The phrase's own syntax rules — ONE table-driven screen for both alternatives (§2023:14.9.27.3
                // SR5 + SR6 for NO REWIND; the COBOL-85 general format's INPUT/record-sequential restrictions
                // for REVERSED). A screen, not a branch: a violation is REPORTED and the statement still binds
                // with the phrase DROPPED, so the run-time phrase effects only ever see the medium/mode
                // combinations their general rules define (the rows are
                // SR-14.9.27.3-5/-6). Screening here is what makes §2023:14.9.27.4 GR11's "does not apply to the
                // storage medium" answerable — the CLOSE twin of SR5 (§2023:14.9.6.3 SR1) plays exactly this role
                // for Table 14's N/A cells — and what keeps REVERSED off the LINE SEQUENTIAL medium that has
                // no backward walk (§2023:14.9.30.3 SR7).
                if (!_openRules.CheckOpenTapePhrase(file, mode, tape)) tape = BoundOpenTapePhrase.None;
                opens.Add(host.Statements.ImplicitStatement(() => new BoundOpen([new BoundOpenFile(file, mode, sharing, retry, tape, UnsupportedOrg(file, "OPEN"))]), retrySteps)!);
            }
        }
        // ISO §2023:14.9.27.4 GR20 — one implicit OPEN statement per file-name, in source order, each carrying its own
        // group's phrases (already true of BoundOpenFile), and "processing resumes at the next implicit OPEN
        // statement, if any". The per-file __IoCheck hook is that landing for an I-O declarative (a -2 action
        // falls into the next file's open); the series is what gives the same boundary to a condition that
        // UNWINDS to the statement's EC guard, which otherwise abandons every remaining file.
        return BoundImplicitSeries.Of(opens);
    }

    public BoundStatement BindClose(Core.CloseStatementContext c)
    {
        var closes = new List<(FileModel, BoundCloseKind)>();
        foreach (var phrase in c.closeFilePhrase())
        {
            using var atFile = ctx.Edition.At(phrase.fileName());
            string name = phrase.fileName().GetText();
            // The ONE file-name resolution step (§2023:8.4.2.1 through COBOL1639).
            if (!ctx.FileOperands.ResolveFile(phrase.fileName(), "CLOSE", out var file, admitsReportFile: true)) return BoundRejected.Reported(ctx.Edition);
            // §2023:13.4.6.3 SR3: an SD file-name in a CLOSE — the statement previously compiled and ran against an
            // unregistered connector whose fail-open status read '00'.
            if (ctx.SortMerge.ScreenSortMergeFile(file, "CLOSE") is not null)
                return BoundRejected.Reported(ctx.Edition);   // the screen REPORTED; a loud runtime stage on top would re-answer it
            // §2023:14.9.6.3 SR1: "The NO REWIND, REEL, and UNIT phrases may be used only with files that are of
            // sequential organization" (record and line sequential both, §2023:9.1.7.2). WITH LOCK is not
            // organization-restricted. The old acceptance degraded to a stale FILE STATUS value at run time.
            if (phrase.closeOption() is { } o && o.LOCK() is null && !file.IsSequential)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ClosePhraseOrganization,
                    $"CLOSE '{name}' with the {(o.REWIND() is not null ? "NO REWIND" : "REEL/UNIT")} phrase — "
                    + $"the phrase may be used only with a sequential-organization file ({ctx.Edition.Edition.CiteRule("§1985:VIII.4.2.2 and §1985:IX.4.2.2: the relative and indexed CLOSE formats print WITH LOCK alone", "§2023:14.9.6.3 SR1", y2002: "§2002:14.8.6.2 SR1", y2014: "§2014:14.9.6.2 SR1")})");
            }
            // The WRITTEN FORM only — the four rows of Table 14 (§2023:14.9.6.4 GR3) plus WITH LOCK. What each form
            // DOES is the runtime's Table14 lookup against the file's §2023:14.9.6.4 GR2 category; the binder no
            // longer pre-resolves the Non-unit column here, which is what let REEL/UNIT and REEL/UNIT FOR
            // REMOVAL collapse into one kind and left opt.REMOVAL() with no consumer.
            BoundCloseKind kind = phrase.closeOption() is { } opt
                ? opt.LOCK() is not null ? BoundCloseKind.WithLock
                : opt.REEL() is not null || opt.UNIT() is not null
                    ? opt.REMOVAL() is not null ? BoundCloseKind.ReelUnitForRemoval : BoundCloseKind.ReelUnit
                : opt.REWIND() is not null ? BoundCloseKind.NoRewind
                : BoundCloseKind.Normal
                : BoundCloseKind.Normal;
            closes.Add((file, kind));
        }
        // ISO §2023:14.9.6.4 GR10 — one implicit CLOSE statement per file-name, in source order, with "processing
        // resumes at the next implicit CLOSE statement, if any" as the resumption point. The
        // §2023:14.9.6.4 GR5 raise site is the emitter's, and its CHECKING state is the statement's enabled set like every
        // other raise (StatementRaiseDeclarations.NodeKindRaises declares EC-REPORT-NOT-TERMINATED on BoundClose).
        return BoundImplicitSeries.Of([.. closes.Select(f => (BoundStatement)new BoundClose([f]))]);
    }

    /// <summary>⛔ THE ONE SITE of the <c>FILE file-name-1</c> alternative of <c>{ record-name-1 | FILE file-name-1 }</c> (Annex A.4.13),
    /// shared by WRITE (§2023:14.9.51.2, both formats) and REWRITE (§2023:14.9.35.2): it resolves file-name-1, asks
    /// the statements' rule on the file's kind (§2023:14.9.51.3 SR12, §2023:14.9.35.3 SR11) and binds the FROM operand as the
    /// statement's implicit record (<see cref="MoveBinder.BindFilePhraseRecord"/>). Returns false after reporting; the caller
    /// yields <see cref="BoundRejected"/>.
    /// <para>Called BEFORE the sequential/keyed reroute, so Format 1 and Format 2 take the same arm: the record it yields goes to
    /// the organization's own binder like any record-name-1's. It replaced the refusal this class carried (COBOL1706), and
    /// before that a live arm that wrote the WHOLE record area, which §2023:14.9.51.4 GR8 does not describe: the implicit record
    /// has the description of identifier-1, not the largest record's view (feedback_two_arm_dispatch).</para></summary>
    private bool BindFileFormat(Core.FileNameContext fileName, Core.RecordFromPhraseContext? from, string verb,
        FromPhraseRules rules, out FileModel file, out Place record)
    {
        record = null!;
        string statementRule = verb == "WRITE"
            ? ctx.Edition.Edition.Cite("", "ISO §2023:14.9.51.3 SR12", y2002: "ISO §2002:14.8.47.2 SR12", y2014: "ISO §2014:14.9.47.2 SR12")
            : ctx.Edition.Edition.Cite("", "ISO §2023:14.9.35.3 SR11", y2002: "ISO §2002:14.8.33.2 SR11", y2014: "ISO §2014:14.9.33.2 SR10");
        if (!ctx.FileOperands.ResolveFile(fileName, verb, out file!, statementRule: statementRule)) return false;
        if (host.Move.BindFilePhraseRecord(rules, file, from, out var sending) is not { } implicitRecord) return false;
        ScreenFormatFromOperand(file, sending, verb);
        record = implicitRecord;
        return true;
    }

    /// <summary>The write file and record of a WRITE: the <c>FILE file-name-1</c> alternative's implicit record
    /// (<see cref="BindFileFormat"/>) or record-name-1's own (§2023:14.9.51.3 SR5), with the FROM phrase's implicit MOVE as a
    /// deferred bind (<paramref name="bindFrom"/>: the record-name arm's, null for the FILE arm, whose record IS identifier-1).
    /// Returns the statement that refuses the operand, or null. Resolved BEFORE the sequential/keyed reroute so both organizations
    /// are under every rule here (feedback_two_arm_dispatch).</summary>
    private BoundStatement? ResolveWriteRecord(Core.WriteStatementContext w, out FileModel file, out Place record,
        out Func<BoundMove?> bindFrom)
    {
        file = null!; record = null!; bindFrom = () => null;
        if (w.fileName() is { } fileName)   // Annex A.4.13 item 2
            return BindFileFormat(fileName, w.recordFromPhrase(), "WRITE", FromPhraseRules.WriteFile, out file, out record)
                ? null : BoundRejected.Reported(ctx.Edition);
        // ⛔ THE record-name-1 IDENTITY RULE IS THE SHARED ONE — §2023:14.9.51.3 SR5 is RELEASE's
        // §2023:14.9.32.3 SR1 and REWRITE's §2023:14.9.35.3 SR1 written a third time, so all three ask
        // FileOperandResolution.ResolveRecordName. Its two arms are DIFFERENT diagnoses and are kept apart: a
        // name that resolves to nothing already had COBOL1639 (§2023:8.4.2.1) from the resolver and stays a
        // deferral here, while a reference that resolves but is not a logical record is the SOURCE's error and
        // is refused at bind (§2023:4.2.2 ¶2). Conflated, `WRITE WS-REC` drew only the COBOL1756 deferral
        // warning — the compiler announcing ITS gap for what is the program's mistake.
        // The call sits BEFORE the `file.IsSequential` reroute, so the RELATIVE and INDEXED arms are under
        // the rule too and not just this file's sequential one (feedback_two_arm_dispatch).
        if (w.recordName()?.dataReference() is not { } rn)
            return new BoundUnsupported($"WRITE record '{WrittenSource.Of(w.recordName(), "")}' not resolvable to a file");
        string rule = "record-name-1 \"is the name of a logical record in the file section of the data division and "
            + "may be qualified\" ("
            + ctx.Edition.Edition.CiteRule("§1985:VII.4.7.3 SR2, §1985:VIII.4.9.3 SR2, §1985:IX.4.9.3 SR2", "§2023:14.9.51.3 SR5", y2002: "§2002:14.8.47.2 SR5", y2014: "§2014:14.9.47.2 SR5") + ")";
        if (ctx.FileOperands.RefuseCounterAsRecordName(rn, "WRITE", rule)) return BoundRejected.Reported(ctx.Edition);
        if (host.Operand.ResolveSending(rn) is var recordAnswer && recordAnswer.Place is not { } resolved)
            return recordAnswer.Refusal(ctx.Edition);   // the resolver's answer
        if (!ctx.FileOperands.ResolveRecordName(rn, resolved, "WRITE", rule,
                "ISO §2023:14.9.51.3 SR21 — \"If record-name-1 is defined in a containing program and is referenced in a "
                + "contained program, the file description entry for the file-name associated with record-name-1 shall "
                + "contain a GLOBAL clause.\"", out file!))
            return BoundRejected.Reported(ctx.Edition);   // ResolveRecordName REPORTED; a refused operand is not an unbuilt one
        record = resolved;
        var (f, r) = (file, resolved);
        bindFrom = () => host.Move.BindFromPhrase(FromPhraseRules.Write, f, r, w.recordFromPhrase()?.sendingOperand());
        return null;
    }

    public BoundStatement BindWrite(Core.WriteStatementContext w)
    {
        using var atFile = ctx.Edition.At((ParserRuleContext?)w.fileName() ?? w.recordName());
        if (ResolveWriteRecord(w, out var file, out var record, out var bindFrom) is { } refused) return refused;
        // §2023:14.9.51.3 SR12's REPORT half (its sort-merge half is UnsupportedOrg's).
        if (!ctx.FileOperands.ScreenReportFileReference(file, "WRITE", ctx.Edition.Edition.Cite("", "ISO §2023:14.9.51.3 SR12 — \"The file description "
                + "entry associated with the write file shall not contain the REPORT clause\"",
                y2002: "ISO §2002:14.8.47.2 SR12 — \"The file description "
                + "entry associated with the write file shall not contain the REPORT clause\"",
                y2014: "ISO §2014:14.9.47.2 SR12 — \"The file description "
                + "entry associated with the write file shall not contain the REPORT clause\"")))
            return BoundRejected.Reported(ctx.Edition);
        if (!ctx.FileOperands.ScreenImplicitLinkageFileOperands(file, "WRITE", w))
            return BoundRejected.Reported(ctx.Edition);
        // The WRITE lock/RETRY phrases (§2023:14.9.51 Format 1/2 — [retry-phrase] [WITH LOCK | WITH NO LOCK]) bind
        // for EVERY organization; the emitter routes a lock-relevant statement through the governed runtime entry.
        // The pair is ONE retryLockPhrases element in whichever place the edition prints it.
        BoundRecordLock wlock = fileLock.CheckRecordLockPhrase(file, w.retryLockPhrases()?.recordLockPhrase(), "WRITE");   // §2023:14.9.51 SR22 → COBOL1512
        RetrySpec? wretry = fileLock.BindVerbRetry(w.retryLockPhrases()?.retryPhrase());                                    // §2023:14.7.9 / §2023:14.9.51.4 GR16
        if (!file.IsSequential) return keyedIo.BindWrite(w, file, record, wlock, wretry, bindFrom);   // relative/indexed WRITE (ISO 14.9.51 GR29-42)

        // §2023:14.9.51.3 SR2 — "If the organization of the write file is sequential, format 1 shall be specified."
        // Format 1 (§2023:14.9.51.2) has no INVALID KEY bracket at all, so the phrase is not admissible on THIS arm.
        // It was nevertheless PARSED and then dropped on the floor with no diagnostic and no branch: the program
        // compiled clean at every edition and neither imperative ran. That is the third arm of
        // one silent drop — REWRITE just below and READ screen it as well — and the reason it hides is
        // that WRITE's INVALID KEY phrase is consumed by the KEYED binder only (feedback_two_arm_dispatch).
        // Gated through the ONE severity seam (StatementPhraseRules.ScreenForbiddenPhrase → COBOL1720): an
        // error under strict, a warning under --permissive with the phrase BOUND, not dropped — because
        // §2023:9.1.14's final rule item 2 gives the NOT INVALID KEY imperative a live meaning even here ("If the I-O
        // status indicates a successful completion, control is transferred to … the imperative-statement
        // specified in the NOT INVALID KEY phrase if it is specified"). The INVALID arm is provably dead on this
        // organization — every invalid-key status (§2023:9.1.13.5 items 1–4, '21'–'24') names a relative or indexed
        // file — so the emitter renders it as a status-first branch that simply never fires, never a reroute.
        // The ONE print-control phrase (§2023:14.9.51.2 Format 1 prints one bracket, one `ADVANCING`, one operand),
        // read once: SR13, SR17, SR18 and the bind all ask about the SAME phrase.
        Core.WriteBeforeAfterContext? adv = w.writeBeforeAfter();
        KeyedInvalidKey? winvalid = null;
        if (ConditionalPhrases.FirstOf(w.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey) is { } wik)
        {
            ctx.Phrases.ScreenForbiddenPhrase(true,
                ConditionalPhrases.KindOf(wik).Words, "WRITE",
                "a file with sequential organization",
                ctx.Edition.Edition.CiteRule("§1985:VII.4.7.2", "§2023:14.9.51.3 SR2", y2002: "§2002:14.8.47.2 SR2", y2014: "§2014:14.9.47.2 SR2"));
            winvalid = keyedIo.KeyedInvalidPhrase(w.conditionalPhrases());
        }

        // END-OF-PAGE phrases (ISO §2023:14.9.51.4 GR27b/GR28): either may be written first (§2023:5.2.6.4), and
        // PhraseBlocks binds each by its role.
        List<BoundStatement>? atEop = null, notAtEop = null;
        if (ConditionalPhrases.HasFamily(w.conditionalPhrases(), ConditionalPhraseFamily.EndOfPage))
        {
            // SR19 (the silent-drop bug class): the END-OF-PAGE / NOT END-OF-PAGE phrase requires a LINAGE clause
            // in the file's file description entry — a bind-time rejection, never a dropped branch.
            _writeRules.CheckWriteEopLinage(file);                                     // SR19 — pure check
            // SR18 names the END-OF-PAGE phrase — the AT phrase, imperative-statement-1's (GR27 b) — and SR19 names
            // it and the NOT END-OF-PAGE phrase separately, so a NOT-only phrase beside ADVANCING PAGE is legal
            // (and its imperative never runs: ADVANCING PAGE is a page overflow, GR7 c) 1 → GR26 a)).
            _writeRules.CheckWriteEopAdvancingPage(AnyAdvancePage(adv) && ConditionalPhrases.Find(w.conditionalPhrases(),
                new(ConditionalPhraseFamily.EndOfPage, Negated: false)) is not null);   // SR18 — pure check
            (atEop, notAtEop) = PhraseBlocks.Bind(w.conditionalPhrases(), ConditionalPhraseFamily.EndOfPage, b => host.Statements.BindBlocks([b]));
        }
        // SR13: with a LINAGE clause, the ADVANCING phrase shall not name a SPECIAL-NAMES mnemonic (the
        // implementor positioning rules and the logical-page model are mutually exclusive).
        _writeRules.CheckWriteAdvancingMnemonic(file, MnemonicOperand(adv) is not null);   // SR13 — pure check
        // SR17: the COBOL-2023 pair of words may not carry the PAGE operand (GR25 g)/h) place the record
        // "depending on the phrase used", which the pair leaves unanswered).
        _writeRules.CheckWriteBeforeAfterPage(
            adv is not null && adv.BEFORE() is not null && adv.AFTER() is not null,
            AnyAdvancePage(adv));   // SR17 — pure check

        // The FROM phrase is an implicit MOVE and is BOUND as one (§2023:14.9.51.4 GR5a; §2023:14.9.51.3 SR6),
        // so it carries the MOVE statement's syntax rules and the storage facts codegen needs.
        // It is executed before the WRITE without the phrase of GR5 b), so an activation the ADVANCING operand makes follows
        // it: the MOVE then goes to the pre-ops, ahead of the activation (§2023:14.6.4 GR7).
        var fromMove = bindFrom();
        ScreenFormatFromOperand(file, fromMove?.Source, "WRITE");
        var beforeAdvancing = host.Window.Mark;
        var advancing = BindAdvancing(adv);
        host.Window.PlacePropertyGetsAtArgument(beforeAdvancing);
        var pending = ctx.Data.Procedure.PendingPreOps;
        if (fromMove is not null && pending.AnyAfter(beforeAdvancing.PreOps))
        {
            pending.InsertAt(beforeAdvancing.PreOps, [fromMove]);
            fromMove = null;
        }
        // The file's positioning is a property of the PROGRAM (any WRITE of it names ADVANCING), not of the history of the run.
        if (advancing is not null) file.WrittenWithAdvancing = true;
        int? writeEntry = NameFormatEntry(file, record, "WRITE");
        return new BoundWrite(file, record, fromMove,
            advancing, UnsupportedOrg(file, "WRITE"), atEop, notAtEop)
        { Lock = wlock, Retry = wretry, InvalidKey = winvalid, FilePhrase = w.fileName() is not null, FormatEntry = writeEntry };
    }

    public BoundStatement BindRead(Core.ReadStatementContext r)
    {
        using var atFile = ctx.Edition.At(r.fileName());
        // The ONE file-name resolution step (§2023:8.4.2.1 through COBOL1639).
        if (!ctx.FileOperands.ResolveFile(r.fileName(), "READ", out var file)) return BoundRejected.Reported(ctx.Edition);
        // §2023:13.4.5.3 SR3c is a rule of the FILE DESCRIPTION ENTRY, so it is asked BEFORE the organization reroute
        // and the relative arm is under it too (feedback_two_arm_dispatch).
        ctx.Read.CheckReadIntoOnRecordLessFile(file, r.readInto() is not null);   // SR3 c) — pure check
        if (!file.IsSequential) return keyedIo.BindRead(r, file);   // relative/indexed READ F1/F2 (ISO 14.9.30; KeyedIo partial)
        // READ … INTO (§2023:14.9.30.4 GR4b) and the AT END imperatives bind once for every organization (ReadPhraseBinder).
        BoundMove? intoMove = readPhrases.BindInto(r, file);
        int? readEntry = intoMove is { Targets: [var intoTarget, ..] } ? NameFormatEntry(file, intoTarget, "READ") : null;
        var (atEnd, notAtEnd) = readPhrases.BindAtEnd(r);
        // The READ lock phrases bind on the sequential organization too — §2023:14.9.30's GR7–GR12 lock rules are
        // ALL-FORMATS rules, and the sequential record's lock identity is its ordinal position (§2023:9.1.16).
        // The two INDEPENDENT lock brackets of §2023:14.9.30.2, bound in the order the rules read them: bracket 2
        // (retention) first, because SR3 tests bracket 1's IGNORING LOCK against it.
        var contention = r.readLockContentionPhrase();
        BoundRecordLock retention = readPhrases.BindRetention(r, file);   // §2023:14.9.30 SR4 → COBOL1512

        // ── The three phrases this arm MUST NOT PARSE AND DROP ──────────────────────────────
        // §2023:14.9.30.4 GR19 is the rule that decides a READ's format: "An implicit or explicit NEXT phrase or a
        // PREVIOUS phrase results in a sequential read: otherwise, the read is a random read and the rules for
        // format 2 apply." On THIS arm that decision is unconditional — §2023:12.4.5.5.2 SR2 bars ACCESS MODE
        // RANDOM/DYNAMIC on a sequential file, so §2023:14.9.30.3 SR8 implies NEXT whenever no direction is written
        // and every READ here is a Format-1 read. That is why the KEY and INVALID KEY phrases below are
        // screened outright rather than conditioned on an access mode.
        bool previous = r.readDirection()?.PREVIOUS() is not null;
        // §2023:14.9.30.3 SR6 — the ONE check, shared with KeyedIoBinder.BindRead. Reachable here only while
        // §2023:12.4.5.5.2 SR2 goes unenforced at the file control entry; the phrases are forbidden either way.
        ctx.Read.CheckReadRandomAccessPhrases(file, contention?.readAdvancingOnLock() is not null,
            atEnd is not null, notAtEnd is not null, r.readDirection()?.NEXT() is not null, previous);
        // PREVIOUS on a file whose records end at a line delimiter: every such file takes this arm.
        if (previous) ctx.Read.CheckReadPreviousOrganization(file);
        // §2023:14.9.30.3 SR10 — the ONE check, shared with the keyed arm. A SEQUENTIAL or LINE SEQUENTIAL file is
        // never INDEXED, so the phrase is always forbidden here; the keyed arm reached only RELATIVE files,
        // which is why the diagnostic LOOKED present (the two-arm dispatch — feedback_two_arm_dispatch).
        if (r.readKey() is not null) ctx.Read.CheckReadKeyOrganization(file);
        // The INVALID KEY bracket is a FORMAT-2 phrase (§2023:14.9.30.2) and every READ on this arm is Format 1 by
        // GR19, so writing it is never conforming source; the screen WARNS under --permissive and the bind stands, so the phrase is
        // bound rather than dropped (§2023:14.9.30.4 GR13c: the NOT INVALID KEY imperative runs on a successful read).
        readPhrases.ScreenInvalidKeyOnFormat1(file, r.conditionalPhrases(),
            "a file with sequential organization, whose READ is a Format-1 sequential read");
        KeyedInvalidKey? invalid = keyedIo.KeyedInvalidPhrase(r.conditionalPhrases());
        // COBOL-85: AT END is mandatory where no applicable USE procedure takes the exception.
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Read, r.conditionalPhrases());
        return new BoundRead(file, intoMove, atEnd, notAtEnd, UnsupportedOrg(file, "READ"))
        {
            Kind = previous ? ReadKind.Previous : ReadKind.Next,                          // §2023:14.9.30.4 GR19; SR8
            FormatEntry = readEntry,                                                      // §2002:13.16.22.3 GR2 c1
            InvalidKey = invalid,                                                         // §2023:14.9.30.4 GR13c (permissive only)
            Locks = readPhrases.BindBrackets(r, file, retention),   // §2023:14.9.30.4 GR9, GR12 (SR3 → COBOL1818), GR22
        };
    }

    /// <summary>The rewrite file and record of a REWRITE, the twin of <see cref="ResolveWriteRecord"/>: the <c>FILE file-name-1</c>
    /// alternative's implicit record (<see cref="BindFileFormat"/>) or record-name-1's own (§2023:14.9.35.3 SR1).</summary>
    private BoundStatement? ResolveRewriteRecord(Core.RewriteStatementContext rw, out FileModel file, out Place record,
        out Func<BoundMove?> bindFrom)
    {
        file = null!; record = null!; bindFrom = () => null;
        if (rw.fileName() is { } fileName)   // Annex A.4.13 item 1
            return BindFileFormat(fileName, rw.recordFromPhrase(), "REWRITE", FromPhraseRules.RewriteFile, out file, out record)
                ? null : BoundRejected.Reported(ctx.Edition);
        // §2023:14.9.35.3 SR1 is WRITE's §2023:14.9.51.3 SR5 word for word — but they are two rules that happen to share a
        // sentence, not one rule, so each site quotes its OWN clause and the shared MECHANISM is the helper, not
        // the message. Placed, like WRITE's, BEFORE the `file.IsSequential` reroute, so the
        // relative and indexed arms are under the rule too (feedback_two_arm_dispatch).
        if (rw.recordName()?.dataReference() is not { } rn)
            return new BoundUnsupported($"REWRITE record '{WrittenSource.Of(rw.recordName(), "")}' not resolvable to a file");
        string rule = "record-name-1 \"is the name of a logical record in the file section of the data division and "
            + "may be qualified\" ("
            + ctx.Edition.Edition.CiteRule("§1985:VII.4.5.3 SR2, §1985:VIII.4.6.3 SR2, §1985:IX.4.6.3 SR2", "§2023:14.9.35.3 SR1", y2002: "§2002:14.8.33.2 SR2", y2014: "§2014:14.9.33.2 SR1") + ")";
        if (ctx.FileOperands.RefuseCounterAsRecordName(rn, "REWRITE", rule)) return BoundRejected.Reported(ctx.Edition);
        if (host.Operand.ResolveSending(rn) is var recordAnswer && recordAnswer.Place is not { } resolved)
            return recordAnswer.Refusal(ctx.Edition);   // the resolver's answer
        if (!ctx.FileOperands.ResolveRecordName(rn, resolved, "REWRITE", rule,
                "ISO §2023:14.9.35.3 SR3 — \"If record-name-1 is defined in a containing program and is referenced in a "
                + "contained program, the file description entry for the file associated with record-name-1 shall "
                + "contain a GLOBAL clause.\"", out file!))
            return BoundRejected.Reported(ctx.Edition);   // ResolveRecordName REPORTED; a refused operand is not an unbuilt one
        record = resolved;
        var (f, r) = (file, resolved);
        bindFrom = () => host.Move.BindFromPhrase(FromPhraseRules.Rewrite, f, r, rw.recordFromPhrase()?.sendingOperand());
        return null;
    }

    public BoundStatement BindRewrite(Core.RewriteStatementContext rw)
    {
        using var atFile = ctx.Edition.At((ParserRuleContext?)rw.fileName() ?? rw.recordName());
        if (ResolveRewriteRecord(rw, out var file, out var record, out var bindFrom) is { } refused) return refused;
        // §2023:14.9.35.3 SR11's REPORT half, asked of the record's file (the FILE format asks it in ResolveFile).
        if (!ctx.FileOperands.ScreenReportFileReference(file, "REWRITE", ctx.Edition.Edition.Cite("", "ISO §2023:14.9.35.3 SR11 — \"File-name-1 shall "
                + "not reference a report file or a sort-merge file description entry\"",
                y2002: "ISO §2002:14.8.33.2 SR11 — \"File-name-1 shall "
                + "not reference a report file or a sort-merge file description entry\"",
                y2014: "ISO §2014:14.9.33.2 SR10 — \"File-name-1 shall "
                + "not reference a report file or a sort-merge file description entry\"")))
            return BoundRejected.Reported(ctx.Edition);
        if (!ctx.FileOperands.ScreenImplicitLinkageFileOperands(file, "REWRITE", rw))
            return BoundRejected.Reported(ctx.Edition);
        BoundRecordLock rlock = fileLock.CheckRecordLockPhrase(file, rw.retryLockPhrases()?.recordLockPhrase(), "REWRITE");   // §2023:14.9.35 SR4 → COBOL1512
        RetrySpec? rretry = fileLock.BindVerbRetry(rw.retryLockPhrases()?.retryPhrase());                                      // §2023:14.7.9 / §2023:14.9.35.4 GR11
        if (!file.IsSequential) return keyedIo.BindRewrite(rw, file, record, rlock, rretry, bindFrom);   // relative/indexed REWRITE (ISO 14.9.35 GR18-25)
        // §2023:14.9.35.3 SR2, arm (a) — "Neither the INVALID KEY phrase nor the NOT INVALID KEY phrase shall be
        // specified for a REWRITE statement that references a file with SEQUENTIAL ORGANIZATION". This arm
        // dropped the parsed phrase on the floor with no diagnostic at all, which is a strictly worse shape than
        // its relative twin in KeyedIoBinder (which at least bound it as dead): the rule has TWO arms and only
        // one of them was ever noticed (the two-arm dispatch again). A sequential REWRITE raises
        // only 4x statuses, so nothing is rerouted either way.
        // ⛔ THE SCREEN ALONE IS NOT ENOUGH: dropping the phrase after it, on the reasoning that
        // "there is no '2x' invalid-key condition
        // for it to carry". That is true of the INVALID arm and FALSE of the NOT INVALID arm — §2023:9.1.14's final
        // rule item 2 runs the NOT INVALID imperative on a SUCCESSFUL completion, which a sequential REWRITE
        // certainly has — so under --permissive the tolerated phrase would still mean nothing and print nothing.
        // Bound, exactly as the WRITE arm above and as the keyed twin in KeyedIoBinder.BindRewrite.
        KeyedInvalidKey? rinvalid = null;
        if (ConditionalPhrases.FirstOf(rw.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey) is { } ik)
        {
            ctx.Phrases.ScreenForbiddenPhrase(true,
                ConditionalPhrases.KindOf(ik).Words, "REWRITE",
                "a file with sequential organization",
                ctx.Edition.Edition.CiteRule("§1985:VII.4.5.2", "§2023:14.9.35.3 SR2", y2002: "§2002:14.8.33.2 SR3", y2014: "§2014:14.9.33.2 SR2"));
            rinvalid = keyedIo.KeyedInvalidPhrase(rw.conditionalPhrases());
        }
        var rewriteFrom = bindFrom();
        ScreenFormatFromOperand(file, rewriteFrom?.Source, "REWRITE");
        int? rewriteEntry = NameFormatEntry(file, record, "REWRITE");
        return new BoundRewrite(file, record, rewriteFrom,
            UnsupportedOrg(file, "REWRITE"))
        { Lock = rlock, Retry = rretry, InvalidKey = rinvalid, FilePhrase = rw.fileName() is not null, FormatEntry = rewriteEntry };
    }

    /// <summary>FORMAT clause SR2 and SR3 over the identifier of a FROM phrase: "The REDEFINES clause and the RENAMES clause shall not be
    /// specified in a record description entry associated with a file description entry in which a FORMAT clause is specified or in the data
    /// description entry of the identifier specified in a FROM phrase in a REWRITE or WRITE statement referencing that file description
    /// entry", and "Data items of class index, message-tag, object, and pointer shall not be specified" in either (ISO §2023:13.18.24.3 SR2,
    /// SR3; ISO/IEC 1989:2002 §13.16.22.2). The identifier's entry is its own description and the entries beneath it. A literal has none. Both forms of the
    /// statements reference the entry, record-name-1 through its record and FILE file-name-1 by name, so both operands are asked (<paramref name="from"/>: the implicit
    /// MOVE's sender, or <see cref="MoveBinder.BindFilePhraseRecord"/>'s). A record of the file itself is not asked again: the rule about the record description
    /// entries reports it where it is written (<see cref="Passes.ResolveRecordFormatPass"/>).</summary>
    private void ScreenFormatFromOperand(FileModel file, BoundOperand? from, string verb)
    {
        using var atSender = ctx.Edition.On(from);
        if (file.Format is null || from is not BoundFieldOperand { Place.Item: { } item } || file.HoldsRecord(item.Root)) return;
        int level = ctx.Edition.DialectLevel;
        if (item.Renames is not null)
            ctx.Edition.Error(DiagnosticCatalog.FormatClauseViolation,
                $"the FROM identifier '{item.DisplayName}' of this {verb} is a RENAMES entry, and file '{file.DisplayName}' has a FORMAT clause ({RecordFormatCitations.Format(level, "SR2")})");
        Walk(item);

        void Walk(DataItem d)
        {
            if (d.RedefinesTargetName is not null)
                ctx.Edition.Error(DiagnosticCatalog.FormatClauseViolation,
                    $"'{d.DisplayName}' has a REDEFINES clause and is in the data description entry of the FROM identifier '{item.DisplayName}' of this {verb}, and file "
                    + $"'{file.DisplayName}' has a FORMAT clause ({RecordFormatCitations.Format(level, "SR2")})");
            if (Passes.ResolveRecordFormatPass.ClassOfItem(d) is { } excluded)
                ctx.Edition.Error(DiagnosticCatalog.FormatClauseViolation,
                    $"'{d.DisplayName}' is a data item of class {excluded} in the data description entry of the FROM identifier '{item.DisplayName}' of this {verb}, and file "
                    + $"'{file.DisplayName}' has a FORMAT clause ({RecordFormatCitations.Format(level, "SR3")})");
            foreach (var child in d.Children) Walk(child);
        }
    }

    /// <summary>⛔ THE ITEMS A STATEMENT FORMATS WHEN THE FILE HAS NO RECORD DESCRIPTION ENTRY (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2c; §2023:13.18.24.4 GR2c): "the data
    /// description entry of the identifier that is specified in the INTO phrase" of a READ, and of the identifier specified in the FROM phrase of a WRITE or REWRITE
    /// (a literal's implicit description entry, GR2c3, is the held operand's: <see cref="MoveBinder.BindFilePhraseRecord"/>). The entry is recorded on the file
    /// (<see cref="FileModel.StatementFormatEntries"/>) for the registration to plan, and refused by name when no plan describes it (COBOL7344).</summary>
    private int? NameFormatEntry(FileModel file, Place operand, string verb)
    {
        if (file.ConvertsByStatementOperand && verb != "READ") return NameConvertedEntry(file, operand, verb);
        if (!file.FormatsByStatementOperand) return null;
        var edition = ctx.Edition;
        string phrase = verb == "READ" ? "INTO" : "FROM";
        var entry = FormatEntryOf(operand);
        string why = entry is null
            ? $"a reference-modified item of usage bit has no data description entry of its own, only a part of the description of '{operand.Item.DisplayName}', and its positions are bits"
            : RecordPlans.UnplannableReason(entry, file) is { } reason ? $"'{entry.DisplayName}' {reason}" : "";
        if (why.Length > 0)
        {
            edition.Error(DiagnosticCatalog.RecordFormatLayoutUnsupported,
                $"this {verb} names a {phrase} operand with no plan for the items to format, and file '{file.DisplayName}' has a FORMAT clause and no record description entry, "
                + $"so the items are those of the {phrase} operand's entry ({RecordFormatCitations.FormatGeneral(edition.DialectLevel, "GR2c")}): {why}");
            return null;
        }
        return file.StatementFormatEntryIndex(entry!);
    }

    /// <summary>⛔ THE DESCRIPTION A WRITE OR REWRITE STATEMENT'S RECORD IS CONVERTED BY WHEN THE FILE HAS A CODE-SET CLAUSE AND NO RECORD DESCRIPTION ENTRY (ISO
    /// §2023:13.18.13.4 GR4): the FROM operand's, whose items of usage display alphabet-name-1 converts and no other. Null when every item is of usage display: the
    /// record is then converted whole, whatever its layout. An operand that mixes usages and has an item with no fixed place is refused by name (COBOL7344).</summary>
    private int? NameConvertedEntry(FileModel file, Place operand, string verb)
    {
        var entry = FormatEntryOf(operand) ?? RefModEntry(PicCategory.National, Usage.National);   // positions of a usage bit item: like a national item's, bytes no alphabet converts
        if (RecordPlans.HoldsOnlyDisplayItems(entry)) return null;
        if (RecordPlans.UnplaceableReason(entry) is not { } why) return file.StatementFormatEntryIndex(entry);
        ctx.Edition.Error(DiagnosticCatalog.RecordFormatLayoutUnsupported,
            $"this {verb} names a FROM operand with an item of a usage other than display, and file '{file.DisplayName}' has a CODE-SET clause and no record description entry, "
            + $"so the items to convert are those of the operand's entry ({RecordFormatCitations.CodeSetGeneral(ctx.Edition.DialectLevel, "GR4")}): '{entry.DisplayName}' {why}");
        return null;
    }

    /// <summary>The data description entry GR2c selects for a statement's INTO or FROM operand: the item the operand denotes, or, for a reference-modified operand, the
    /// unique data item reference modification creates (§2023:8.4.3.3.4 GR5, GR6: "the same class, category, and usage as that defined for identifier-1", with the numeric and
    /// edited categories alphanumeric, or national under usage national), held as an elementary item of run-time length, which is what the operand's slice is. Null for the
    /// slice of a usage bit item, whose positions are bits and whose class a FORMAT clause formats.</summary>
    private static DataItem? FormatEntryOf(Place operand)
    {
        if (operand is RefModPlace rm)
        {
            var usage = ItemCategory.UsageOf(rm.Inner.Item) ?? Usage.Display;
            if (usage is Usage.Bit) return null;
            return RefModEntry(rm.Category, usage is Usage.National ? Usage.National : Usage.Display);
        }
        return operand.DenotedItem;
    }

    /// <summary>An elementary item of run-time length, which is what a reference-modified operand's slice is.</summary>
    private static DataItem RefModEntry(PicCategory category, Usage usage) => new()
    {
        Level = 1, CobolName = "__REFMOD-ENTRY", ClrName = "__refModEntry", IsDynamicLength = true,
        Pic = new PicInfo(category, usage, Length: 0, Digits: 0, Scale: 0, Signed: false),
    };

    /// <summary>The §2023:14.9.51.3 SR18 test — does this WRITE's print-control phrase name the PAGE operand?
    /// One operand per statement (§2023:14.9.51.2 Format 1 prints one), so this is one nullable check.</summary>
    private static bool AnyAdvancePage(Core.WriteBeforeAfterContext? wba) => wba?.PAGE() is not null;

    /// <summary>Bind the ONE <c>[BEFORE] [AFTER] ADVANCING …</c> phrase of a WRITE (ISO §2023:14.9.51.2 Format 1), or
    /// null for a plain WRITE. An ADVANCING operand naming a SPECIAL-NAMES mnemonic (<c>XXXXX073 IS
    /// MNEMONIC-NAME</c>, SQ207M — the NIST preprocessor supplies the feature-name CSP) positions per the
    /// IMPLEMENTOR's rules for the associated feature (§2023:14.9.51.4 GR25d), which are the feature-name's row in
    /// <see cref="ImplementorNames"/> — see <see cref="FeatureAdvancing"/>.
    /// <para>⛔ THE PHRASE IS ONE ADVANCE, NOT ONE PER WORD, AND THE TWO WORDS ONLY PLACE IT.
    /// §2023:14.9.51.4 GR25 a)–d) fix the AMOUNT from the single printed operand — a) says the page "is advanced the
    /// number of lines equal to that value", once. GR25 e)–h) then say WHERE that one advance goes relative to
    /// the presentation: e) <i>"If the BEFORE phrase is used, the line is presented before the … page is advanced
    /// according to General rule 25a, 25b, 25c, and 25d"</i>; f) <i>"If the AFTER phrase is used and the BEFORE
    /// phrase is not used, the line is presented after …[;] If the AFTER phrase is used and the BEFORE phrase is
    /// also used, the printed page is advanced … AFTER THE LINE WAS PRESENTED as specified in General rule
    /// 25e."</i> So BEFORE and BEFORE-AFTER bind IDENTICALLY — present, then advance once — and only a lone
    /// AFTER advances first. (g)/h) place the PAGE operand "depending on the phrase used", which the pair leaves
    /// unanswered — which is exactly what SR17 removes.) This binder therefore emits ONE
    /// <see cref="BoundAdvancing"/> whose <c>Before</c> IS that placement decision; the tree carries no second
    /// amount, because the format prints no second operand.</para></summary>
    private BoundAdvancing? BindAdvancing(Core.WriteBeforeAfterContext? wba)
    {
        if (wba is null) return null;
        bool before = wba.BEFORE() is not null;   // §2023:14.9.51.4 GR25 e)/f): BEFORE, alone or with AFTER, presents first
        if (wba.PAGE() is not null) return new BoundAdvancing(before, true, null);
        if (MnemonicOperand(wba) is (var m, var name, var system))
        {
            using var atMnemonic = ctx.Edition.At(m);
            // A mnemonic-name is a WORD (§2023:8.3.2.2.16), so it takes no subscript, reference modification or
            // qualifier. The grammar cannot refuse one in THIS slot (it is identifier-2's
            // dataReference too), so this arm does, with the one message the parse layer gives the other three.
            if (m.dataReferenceSuffix().Length > 0)
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape,
                    MnemonicNameSlot.SuffixMessage("WRITE … ADVANCING", name, MnemonicNameSlot.SlotFormat.Write,
                        (y1985, later, y2002, y2014) => ctx.Edition.Edition.Cite(y1985, later, y2002, y2014)));
            // ⛔ LINE / LINES BELONG TO THE COUNT ALTERNATIVE ONLY. §2023:14.9.51.2 Format 1 prints
            // `{ identifier-2 | integer-1 } [ LINE | LINES ]` and `{ mnemonic-name-1 | PAGE }` as the two operand
            // alternatives, so `mnemonic-name-1 LINES` is no WRITE statement. The grammar cannot tell a mnemonic
            // from identifier-2 (both are a dataReference), so the refusal lives here, on the arm that knows; the
            // PAGE twin is a parse error because PAGE is a keyword. The word is not dropped in silence.
            if ((wba.LINE() ?? wba.LINES()) is { } word)
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape,
                    $"WRITE ADVANCING {WrittenSource.Of(m)} {word.GetText()}: '{name}' "
                    + "is a mnemonic-name, and " + ctx.Edition.Edition.CiteRule("§1985:VII.4.7.2", "§2023:14.9.51.2 Format 1", y2002: "§2002:14.8.47.1 Format 1", y2014: "§2014:14.9.47.1 Format 1")
                    + " writes LINE or LINES only after the count "
                    + "alternative { identifier-2 | integer-1 } — the other alternative is { mnemonic-name-1 | PAGE } "
                    + $"with no such word. Remove '{word.GetText()}'.");
            return FeatureAdvancing(before, name, system);
        }
        BoundOperand lines =
            wba.integerLiteral() is { } il ? new BoundNumericLiteral(il.Digits())
            // identifier-2 in any identifier format, a temporary item among them, screened below.
            : wba.sendingIdentifier() is { } id ? host.SendingId.Bind(id, "WRITE ADVANCING")
            : wba.literal() is { } lit ? host.Literal.LiteralOperand(lit)
            : new BoundNumericLiteral("1");
        ScreenAdvancingCount(lines, wba);
        return new BoundAdvancing(before, false, lines);
    }

    /// <summary>⛔ THE ADVANCING COUNT'S TWO ALTERNATIVES, SCREENED ON THE BOUND SHAPE. §2023:14.9.51.2
    /// prints `{ identifier-2 | integer-1 } [ LINE | LINES ]`, and each alternative has its own rule: SR14 —
    /// "Identifier-2 shall reference an integer data item" — is the <see cref="OperandPositions.WriteAdvancingIdentifier"/>
    /// row of the ONE operand-class screen; SR15 — "Integer-1 shall be positive or zero" — closes the literal, which
    /// is an INTEGER literal by its name (§2023:8.3.3.3.2: "An integer literal is a fixed-point numeric literal that
    /// contains no decimal point"), asked of the ONE integer classifier. The screen keys on the BOUND shape, not the
    /// parse arm, because a constant-name parses as a dataReference and stands for integer-1 (§2023:13.10.4 GR1), and
    /// the grammar's wide `literal` arm admits shapes neither alternative names. Before this, a PIC X item holding
    /// "2" advanced two lines, a PIC 9V9 holding 1.5 advanced one, and `ADVANCING 1.5 LINES` / `"2" LINES` /
    /// `-1 LINES` compiled — every one silently.</summary>
    private void ScreenAdvancingCount(BoundOperand lines, Core.WriteBeforeAfterContext wba)
    {
        switch (lines)
        {
            case BoundOperandError:
                return;   // reported where it was made
            // identifier-2 in every identifier format (a data reference, or a function-identifier's or inline
            // method invocation's temporary item, a folded function value among them): the ONE
            // operand-class screen classes each.
            case BoundFieldOperand or BoundComputedOperand or BoundNumericLiteral { FunctionValue: true }:
                OperandClassScreen.Screen(ctx.Edition, OperandPositions.WriteAdvancingIdentifier, lines,
                    WrittenSource.Of(wba.sendingIdentifier()));
                return;
            // integer-1 is UNSIGNED: the integer of a general format "must be neither signed nor zero
            // unless explicitly allowed by the rules for that format" (§1985:III.2), "unsigned and nonzero unless
            // otherwise specified" (§2023:5.5; §2002:5.4, §2014:5.5 the same), and the rule of this format allows ZERO
            // only ("Integer-1 may be positive or zero, but must not be negative", §1985:VII.4.7.3 SR5; "Integer-1 shall
            // be positive or zero", §2023:14.9.51.3 SR15). Where the standard allows a sign it says so ("Integer-1 may be
            // signed", §1985:IV.4.3.8.2.3 SR6), so a written '+' is refused as a written '-' is, at every edition. A sign
            // written as the integer literal's leftmost character ('+2') is the integer-n screen's (IntegerOperandPass,
            // COBOL7737), which binds the literal by its digits; a sign this arm still sees is a literal
            // that is not that one character-string ('+ 2', '-1.5').
            case BoundNumericLiteral n when OperandClass.IsIntegerOperand(n)
                                            && WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsUnsignedForm(n.Text):
            case BoundFigurative { Kind: 'Z' }:   // ZERO read numerically is the integer 0 (§2023:8.3.3.6.4 GR4)
                return;
            default:
                string text = wba.sendingIdentifier() is { } id ? WrittenSource.Of(id)
                    : wba.literal() is { } l ? WrittenSource.Of(l)
                    : WrittenSource.Of(wba.integerLiteral());
                ctx.Edition.Error(DiagnosticCatalog.WriteAdvancingOperand,
                    $"WRITE ADVANCING integer-1 '{text}' shall be an unsigned integer literal, positive or zero ("
                    + ctx.Edition.Edition.Cite(
                        "§1985:VII.4.7.3 SR5; §1985:III.2 — an integer \"must be neither signed nor zero unless "
                            + "explicitly allowed by the rules for that format\"), or identifier-2 an integer data item (SR4)",
                        "ISO §2023:14.9.51.3 SR15; §2023:5.5 — integer-n \"shall be unsigned and nonzero unless "
                            + "otherwise specified\"), or identifier-2 an integer data item (SR14)",
                        y2002: "ISO §2002:14.8.47.2 SR15; §2002:5.4 — integer-n \"shall be unsigned and non-zero unless "
                            + "otherwise specified\"), or identifier-2 an integer data item (SR14)",
                        y2014: "ISO §2014:14.9.47.2 SR15; §2014:5.5 — integer-n \"shall be unsigned and nonzero unless "
                            + "otherwise specified\"), or identifier-2 an integer data item (SR14)"));
                return;
        }
    }

    /// <summary>⛔ mnemonic-name-1 OR identifier-2 — ASKED OF THE REFERENCE'S WORD.
    /// §2023:14.9.51.2 Format 1 prints both in the ADVANCING operand and the grammar parses both as one
    /// <c>dataReference</c>, so only the SPECIAL-NAMES registry tells them apart. The lookup does not key on the
    /// reference's WHOLE text: <c>ADVANCING MYTOP (1)</c> would miss the mnemonic, fall through to the data
    /// resolver and draw "'MYTOP (1)' is not defined — no declaration … gives the name 'MYTOP'" for a name
    /// SPECIAL-NAMES does declare. Keyed on the word, the suffixed mnemonic reaches its own arm, where
    /// <see cref="BindAdvancing"/> refuses the suffix by name. Pure (no report), because the SR13 screen asks it
    /// too. A mnemonic-name a CONTAINING element declares yields to the referring element's own item of the same
    /// spelling (§2023:8.4.6.1: "a source element's reference to such a name, even when it is a different type of
    /// user-defined word, is to the item which that source element describes"), so
    /// <see cref="ReferenceResolver.DescribesOwnItem"/> is asked first (an own data item OR an own integer
    /// constant-name, which §2023:13.10.3 SR2 admits as integer-1) and only the mnemonic reading records the §2023:8.3.2.2
    /// use.</summary>
    private (Core.DataReferenceContext Ref, string Name, ImplementorName System)? MnemonicOperand(
        Core.WriteBeforeAfterContext? wba)
        => wba?.sendingIdentifier()?.dataReference() is { } m && m.cobolWord() is { } word
           && ctx.Mnemonics.TryPeek(word, out _) && !ctx.Refs.DescribesOwnItem(m)
           && ctx.Mnemonics.TryUse(word, out var system)
            ? (m, word.GetText(), system)
            : null;

    /// <summary>The ADVANCING operand is a SPECIAL-NAMES mnemonic-name. §2023:14.9.51.3 SR16: "<i>When mnemonic-name-1
    /// is specified, the name is associated with a feature-name specified by the implementor.</i>" — so a switch's
    /// or a device's mnemonic is COBOL2243 (it does not bind as a zero-line advance, whatever it
    /// names). A feature-name advances per its row in the ONE table (§2023:14.9.51.4 GR25 d — "according to the rules
    /// specified by the implementor", Annex A.1 item 222): <see cref="FeatureAdvance.TopOfPage"/> (C01) is the
    /// <c>ADVANCING PAGE</c> advance, <see cref="FeatureAdvance.SuppressSpacing"/> (CSP) a zero-line advance.</summary>
    private BoundAdvancing FeatureAdvancing(bool before, string mnemonic, ImplementorName system)
    {
        if (system.Kind != SystemNameKind.Feature)
            ctx.Edition.Error(DiagnosticCatalog.WriteAdvancingMnemonicNotFeature, $"WRITE ADVANCING '{mnemonic}': "
                + $"'{mnemonic}' is the mnemonic-name of the {ImplementorNames.KindWord(system.Kind)} '{system.Name}' — "
                + ctx.Edition.Edition.Cite(
                    "\"When mnemonic-name-1 is specified, the name is associated with a particular feature specified by the "
                    + "implementor\" (§1985:VII.4.7.3 SR6), and a mnemonic-name that is not a feature's may not be "
                    + "specified in WRITE (§1985:VI.4.5.3 SR1, SR2)",
                    "\"When mnemonic-name-1 is specified, the name is associated with a feature-name specified by the "
                    + "implementor\" (ISO §2023:14.9.51.3 SR16), and a mnemonic-name that is not a feature-name's may not be "
                    + "specified in WRITE (§2023:12.3.7.3 SR5, SR7)",
                    y2002: "\"When mnemonic-name-1 is specified, the name is associated with a feature-name specified by the "
                    + "implementor\" (ISO §2002:14.8.47.2 SR16), and a mnemonic-name that is not a feature-name's may not be "
                    + "specified in WRITE (§2002:12.2.6.2 SR5, SR7)",
                    y2014: "\"When mnemonic-name-1 is specified, the name is associated with a feature-name specified by the "
                    + "implementor\" (ISO §2014:14.9.47.2 SR16), and a mnemonic-name that is not a feature-name's may not be "
                    + "specified in WRITE (§2014:12.3.6.2 SR5, SR7)"));
        return system.Advance == FeatureAdvance.TopOfPage
            ? new BoundAdvancing(before, true, null)
            : new BoundAdvancing(before, false, new BoundNumericLiteral("0"));
    }

    // ⛔ `FileOfRecord` LIVED HERE AND IS GONE. It answered "which file owns the record
    // CONTAINING this reference" while all three of its callers — WRITE, REWRITE and RELEASE — asked "which
    // file has this reference AS a record", so a subordinate item or a reference-modified record passed at
    // every one of them. The rule now has ONE home in the syntax-rule catalog,
    // `FileOperandResolution.ResolveRecordName`, which owns both the identity test and the diagnosis.

    /// <summary>The §2023:13.4.6.3 SR3/SR4 sort-merge screen (a BIND-TIME error, routed through the
    /// ONE <c>SortMergeRules.ScreenSortMergeFile</c>), returning the message the verb's bound node keeps
    /// as its loud belt. Every ISO §2023:12.4.5.10 organization (sequential, line sequential, relative, indexed)
    /// has a dedicated bind/emit path — the relative/indexed verbs route through the KeyedIo partial —
    /// so this seam fires only for an SD file, and stays the single seam a future organization gates on.</summary>
    private string? UnsupportedOrg(FileModel file, string verb) => ctx.SortMerge.ScreenSortMergeFile(file, verb);
}
