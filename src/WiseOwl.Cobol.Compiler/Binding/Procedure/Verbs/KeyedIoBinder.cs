// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  RELATIVE + INDEXED file organizations — the keyed-I/O bound nodes and binder (ISO/IEC 1989:2023 §2023:9.1.7.3/.4,
//  §2023:12.4.5, §2023:14.9.10 DELETE, §2023:14.9.30 READ F1/F2, §2023:14.9.35 REWRITE, §2023:14.9.41 START, §2023:14.9.51 WRITE; DESIGN
//  §8). The sequential subsystem is extended, never forked: BindRead/BindWrite/BindRewrite route non-sequential
//  organizations here; OPEN/CLOSE flow through the existing nodes (the CobolFile facade dispatches by connector).
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>P7 Step 10h: a real collaborator over <see cref="BinderContext"/> — the SeqIo↔KeyedIo cycle
/// mirrors the emitter side (SequentialIoBinder holds THIS binder for the org reroutes; the WRITE/REWRITE
/// FROM/INTO phrases bind through <c>host.Move</c>, the ONE home of every MOVE - kb/Work PB348). The nine bound
/// types stayed in <c>Binding/Bound/BoundKeyedIo.cs</c>. This binder is edition-AGNOSTIC and holds ZERO
/// <c>Check</c> calls: every I/O phrase gate fires on RECOGNITION in the VersionConformancePass PARSE arm, so a
/// statement this binder refuses — an undeclared file, an unresolvable key operand, an SD — still names the
/// edition of the phrase it wrote (kb/Work PB353; the Kind/Mode/Length/AdvancingOnLock members no longer carry a
/// gate at all).
/// <para>⛔ IT SCREENS STATEMENTS, NOT ENTRIES. A <c>KeyedValidateFile</c> here used to check the FILE CONTROL
/// ENTRY's own syntax rules on the first keyed verb that named the file, behind a <c>_keyedCheckedFiles</c> memo
/// that existed only to make that once-per-file — so an entry whose keys break those rules compiled clean when
/// no keyed verb named it (kb/Work PB699). Those rules moved WHOLE to <see cref="FileControlKeyRules"/>, which
/// <c>FileControlBinder.ResolveFiles</c> runs over every declared file. Nothing about a key clause belongs here; a rule
/// belongs here only if the standard states it about a STATEMENT.</para></summary>
internal sealed class KeyedIoBinder(BinderContext ctx, StatementBinder host, FileLockBinder fileLock)
{
    // ── READ (ISO §2023:14.9.30 Formats 1 and 2 on relative/indexed organizations) ─────────────────────────────────

    /// <summary>Bind a READ of a RELATIVE/INDEXED file. The format decision follows the syntax rules: an explicit
    /// NEXT/PREVIOUS is sequential (GR19); ACCESS SEQUENTIAL implies NEXT (SR8); ACCESS DYNAMIC implies NEXT only
    /// when an AT END / NOT AT END phrase is present — otherwise it is a Format-2 random read (SR9); ACCESS RANDOM
    /// is always Format 2 and forbids NEXT/PREVIOUS/AT END (SR6). The KEY phrase is printed in Format 2 only, so it
    /// is refused beside a sequential-read phrase and on a SEQUENTIAL file, where SR8's implied NEXT makes the READ
    /// sequential (GR19) — the same reading the <c>kind</c> switch below binds
    /// (<c>StatementValidation.CheckReadKeyFormat</c>, kb/Work PB3569). The INVALID KEY / NOT INVALID KEY bracket is
    /// Format 2 only too, so it is screened on a READ that binds sequential (PB3569's sibling arm).</summary>
    public BoundStatement BindRead(Core.ReadStatementContext r, FileModel file)
    {
        // Bracket 1 of §2023:14.9.30.2 — [ADVANCING ON LOCK | IGNORING LOCK | retry-phrase] (kb/Work PB331).
        var contention = r.readLockContentionPhrase();
        // READ ... INTO is an IMPLICIT MOVE and is bound as one (ISO §2023:14.9.30.4 GR4b; kb/Work PB348) - the
        // SAME call the sequential arm makes, so the two organizations cannot disagree about which rules the
        // phrase carries (feedback_two_arm_dispatch).
        // identifier-1 is identified after the record has been read (§2023:14.9.30.4 GR4b; kb/Work PB5386): ResolveReceivingAtStore.
        BoundMove? into = r.readInto()?.receivingIdentifier() is { } d && host.Expr.ResolveReceivingAtStore(d) is { } recv
            && ctx.Refs.Places.RecordArea(file) is { } readArea
            ? host.Move.BindIntoPhrase(file, readArea, recv, IntoPhraseRules.Read)
            : null;
        var (atEnd, notAtEnd) = PhraseBlocks.Bind(r.conditionalPhrases(), ConditionalPhraseFamily.AtEnd, b => host.BindBlocks([b]));
        KeyedInvalidKey? invalid = KeyedInvalidPhrase(r.conditionalPhrases());

        bool next = r.readDirection()?.NEXT() is not null;
        bool previous = r.readDirection()?.PREVIOUS() is not null;
        // READ PREVIOUS (§2023:14.9.30 Format 1) is a COBOL-2002 introduction; the edition gate lives in the
        // VersionConformancePass PARSE arm (VisitReadDirection), firing on the printed phrase, not on this
        // binder's BoundKeyedRead.Kind — which a refused READ never reaches (kb/Work PB353).

        // §2023:14.9.30.3 SR6 — the ONE check, shared with the sequential arm (kb/Work PB334). Gated through the ONE
        // severity seam (kb/Work PB144): an error under strict, a warning under --permissive with the bind
        // UNCHANGED, because the CCVS-85 corpus is lenient about phrase placement (the L1–L3 family) and the
        // emitter's status-first branches make a phrase that cannot fire ('1x' on a random read) simply dead,
        // never silently rerouted. SR10/SR11 (the KEY phrase) are hard errors below and always were.
        ctx.Validation.CheckReadRandomAccessPhrases(file, contention?.readAdvancingOnLock() is not null,
            atEnd is not null, notAtEnd is not null, next, previous);
        // §1985:VIII.4.5.3 SR3 / §1985:IX.4.5.3 SR5 — a dynamic file read sequentially at COBOL-85 writes NEXT (kb/Work PB5102);
        // the READ still binds as the SR9-implied NEXT below, the refusal reported beside it.
        ctx.Validation.CheckReadDynamicNextWritten(file, atEnd is not null, notAtEnd is not null, next);
        ReadKind kind = file.AccessMode switch
        {
            FileAccessMode.Random => ReadKind.Random,
            // §2023:14.9.30.3 SR9 — dynamic: "the NEXT phrase is implied if any of the following phrases is
            // specified: ADVANCING, AT END, or NOT AT END". ⛔ ALL THREE, not two: while ADVANCING was missing
            // from this test, `READ f ADVANCING ON LOCK` on a DYNAMIC file bound as the Format-2 random read,
            // where ADVANCING ON LOCK is not even in the general format — so the GR22 skip-scan could not run
            // for the one spelling SR9 exists to name (kb/Work PB340). A bare READ under dynamic access, with
            // none of the three, stays the Format-2 random read.
            FileAccessMode.Dynamic => previous ? ReadKind.Previous
                : next || contention?.readAdvancingOnLock() is not null
                       || ConditionalPhrases.HasFamily(r.conditionalPhrases(), ConditionalPhraseFamily.AtEnd)
                    ? ReadKind.Next
                    : ReadKind.Random,
            // §2023:14.9.30.3 SR8 — sequential access: NEXT implied.
            _ => previous ? ReadKind.Previous : ReadKind.Next,
        };

        // The INVALID KEY / NOT INVALID KEY bracket is printed in Format 2 only (§2023:14.9.30.2), and a READ that binds
        // sequential (an explicit or SR8/SR9-implied NEXT, or PREVIOUS: GR19) is a Format-1 read, so writing the
        // bracket on one is never conforming source — the SAME screen, with the SAME seam and wording, as the
        // sequential-organization arm (SequentialIoBinder.BindRead): an error under strict, a warning under
        // --permissive with the bind UNCHANGED (the CCVS-85 corpus misplaces the phrase), the INVALID arm dead in
        // the status-first branches. A KEY phrase beside a sequential read is CheckReadKeyFormat's refusal below,
        // which names the KEY phrase, so it is not screened a second time here (kb/Work PB3569 review lead R1-2).
        if (kind != ReadKind.Random && r.readKey() is null
            && ConditionalPhrases.FirstOf(r.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey) is { } misplaced)
            ctx.Validation.ScreenForbiddenPhrase(true, ConditionalPhrases.KindOf(misplaced).Words, "READ",
                "a file whose READ is a Format-1 sequential read (the NEXT phrase written or implied, SR8, SR9)",
                ctx.Validation.IoRule(file, "§1985:VII.4.4.2", "§1985:VIII.4.5.2 Format 1 · §1985:VIII.4.5.3 SR2",
                    "§1985:IX.4.5.2 Format 1 · §1985:IX.4.5.3 SR4", "§2023:14.9.30.2 Format 1 · §2023:14.9.30.4 GR19"));

        int keyIndex = -1;   // the prime record key (GR31) / the relative key item (GR29) when no KEY phrase
        if (r.readKey()?.dataReference() is { } keyRef)
        {
            // SR10 — ⛔ NOT WRITTEN HERE: `StatementValidation.CheckReadKeyOrganization` is the ONE site, so the
            // sequential arm enforces the SAME rule with the SAME diagnostic (kb/Work PB334). A violation is
            // REPORTED and the bind continues with the default key of reference (kb/Work PB236); SR11 below is
            // then not asked, because a file that is not INDEXED has no RECORD KEY for it to name.
            // SR11: the operand names a declared (prime or alternate) key — matched by identity OR by STORAGE
            // POSITION (§2023:12.4.5.12.4 GR4: the key's identical BYTE POSITIONS are implicitly keys in EVERY record
            // description of the file; covers REDEFINES and duplicate names). ⛔ SR11 has NO generic-key arm —
            // "Data-name-1 or record-key-name-1 shall be specified in the RECORD KEY clause or an ALTERNATE
            // RECORD KEY clause associated with file-name-1" — so it asks `RecordLayout.KeyIndexOfKeyItem`, the
            // IDENTITY answer, never START's SR6 b) generic screen (kb/Work PB354).
            if (ctx.Validation.CheckReadKeyOrganization(file))
            {
                // ⛔ The KEY phrase is printed in Format 2 (random) only: a sequential-read phrase written beside it, or
                // a SEQUENTIAL file whose SR8-implied NEXT makes the READ sequential (GR19), is refused by the ONE
                // check that names which of the two it is (kb/Work PB3569) — never by a message that lists phrases the
                // statement did not write.
                // Refused and reported, the bind continues with the default key of reference, as SR10's refusal above.
                if (!ctx.Validation.CheckReadKeyFormat(file, contention?.readAdvancingOnLock() is not null,
                        atEnd is not null, notAtEnd is not null, next, previous))
                    keyIndex = -1;
                // The operand's SHAPE (kb/Work PB5883): data-name-1 or record-key-name-1 may be qualified and nothing more.
                else if (!ScreenKeyOperandShape(keyRef, $"READ on '{file.CobolName}': KEY IS", ReadKeyShapeRule))
                    return BoundRejected.Reported(ctx.Edition);
                // SR11's record-key-name-1 arm (kb/Work PB1099): a SOURCE-form key is named by its record-key-name
                // and by nothing else, so the name is asked BEFORE the operand is read as a data-name.
                else if (RecordKeyNameOf(file, keyRef, $"READ on '{file.CobolName}': KEY IS") is var (use, rki) && use is not RecordKeyNameUse.None)
                {
                    if (use is RecordKeyNameUse.Refused) return BoundRejected.Reported(ctx.Edition);
                    if (use is RecordKeyNameUse.OtherFile)
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY IS {WrittenSource.Of(keyRef)} on "
                            + $"'{file.CobolName}': '{WrittenSource.Of(keyRef)}' is a record-key-name of another file; "
                            + "record-key-name-1 shall be specified in the RECORD KEY clause or an ALTERNATE RECORD KEY "
                            + $"clause associated with file-name-1 ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.30.3 SR11")})");
                    keyIndex = rki;
                }
                else if (host.Expr.ResolveSending(keyRef).PlaceOrReported(ctx.Edition) is not { } keyPlace)
                    return BoundRejected.Reported(ctx.Edition);   // the resolver's diagnostic, never SR11's (kb/Work PB1030)
                // ⛔ SR11 IS AN IDENTITY OVER DATA ITEMS, SO IT ASKS DenotedItem — START's SR5/SR6 twin (kb/Work
                // PB602), fixed there and not here until kb/Work PB481's key sweep. A reference-modified operand
                // denotes §2023:8.4.3.3.4 GR5's "unique data item that is a subset of the data item referenced by
                // identifier-1", which no RECORD KEY clause names; asked of Item it inherited the key's answer and
                // `READ IXF KEY IS IX-KEY(1:3)` compiled clean and read on the whole key.
                else if (keyPlace.DenotedItem is not { } keyItem
                    || keyPlace.ConstantOccurrence() is not { } keyOccurrence
                    || Model.RecordLayout.KeyIndexOfKeyItem(file, keyItem, keyOccurrence) is not { } ki)
                {
                    // A key clause of the file was refused where it is written, so the set SR11 names is not the program's: an
                    // operand that could be the very key refused is not asked SR11 (kb/Work PB6041), and one that cannot (outside
                    // the file's records, review R1-1) is. The bind continues with the default key of reference, as SR10's refusal
                    // above; the clause's error fails the compile.
                    if (file.CouldBeRefusedRecordKey(keyPlace.DenotedItem)) keyIndex = -1;
                    else return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ReadKeyOnNonIndexedFile, $"READ KEY IS {WrittenSource.Of(keyRef)} on '{file.CobolName}': the "
                        + $"operand shall be the RECORD KEY or an ALTERNATE RECORD KEY of the file ({ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.30.3 SR11")})");
                }
                else keyIndex = ki;
            }
        }
        // READ … ADVANCING ON LOCK (§2023:14.9.30 record-lock phrase, COBOL-2002); the edition gate lives in the
        // VersionConformancePass PARSE arm (VisitReadAdvancingOnLock), beside its two printed siblings
        // (IGNORING LOCK, the retention phrase) — one construct id, one arm (kb/Work PB353).
        // The two INDEPENDENT lock brackets of §2023:14.9.30.2 (kb/Work PB331): bracket 2 (retention) binds first,
        // because SR3 tests bracket 1's IGNORING LOCK against it. Same shape as SequentialIoBinder.BindRead —
        // both READ arms, so the split cannot be half-applied (feedback_two_arm_dispatch).
        BoundRecordLock retention = fileLock.CheckRecordLockPhrase(file, r.recordLockPhrase(), "READ");
        // COBOL-85: AT END or INVALID KEY is mandatory where no applicable USE procedure takes the exception (kb/Work PB5076).
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Read, r.conditionalPhrases());
        return new BoundKeyedRead(file, kind, keyIndex, into, atEnd, notAtEnd, invalid)
        {
            Lock = retention,
            Retry = fileLock.BindVerbRetry(contention?.retryPhrase()),
            AdvancingOnLock = contention?.readAdvancingOnLock() is not null,
            IgnoringLock = fileLock.CheckIgnoringLock(file, contention, retention),
        };
    }

    // ── WRITE / REWRITE (ISO §2023:14.9.51 / §2023:14.9.35 on relative/indexed organizations) ────────────────────────────

    /// <summary>Bind a WRITE on a RELATIVE/INDEXED file (called from <c>BindWrite</c> with the record, owning
    /// file, and the already-validated lock/RETRY phrases resolved — §2023:14.9.51 [retry-phrase] [WITH LOCK|WITH NO
    /// LOCK]). The print-control phrases (ADVANCING / END-OF-PAGE) apply to sequential print files only and fail
    /// loud here.</summary>
    public BoundStatement BindWrite(Core.WriteStatementContext w, FileModel file, Place record,
        BoundRecordLock lock_, RetrySpec? retry, Func<BoundMove?> bindFrom)
    {
        if (w.writeBeforeAfter() is not null || ConditionalPhrases.HasFamily(w.conditionalPhrases(), ConditionalPhraseFamily.EndOfPage))
            // ⛔ A SYNTAX RULE, NOT A DEFERRAL (kb/Work PB909): SR3 is SR2's mirror, and COBOL1720 is where SR2
            // already lands. It is an error in BOTH lanes — Format 2 gives a print-control phrase no meaning to bind.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IoPhraseForbiddenHere, $"the "
                + (w.writeBeforeAfter() is not null ? "ADVANCING" : "END-OF-PAGE")
                + $" phrase shall not be specified for a WRITE statement that references the "
                + $"{file.Organization.ToString().ToLowerInvariant()} file '{file.CobolName}': "
                // COBOL-85 has one WRITE format per I-O module, and the relative (§1985:VIII.4.9.2) and indexed (§1985:IX.4.9.2)
                // ones print "WRITE record-name-1 [FROM identifier-1]" and the INVALID KEY phrases, no print-control phrase; 2002
                // on, SR3 sends such a file to Format 2 (kb/Work PB4950 review R3-2).
                + ctx.Edition.Edition.Cite(
                    $"the {file.Organization.ToString().ToLowerInvariant()} I-O module's WRITE statement is \"WRITE record-name-1 [FROM "
                    + "identifier-1]\" with the INVALID KEY phrases, and no print-control phrase ("
                    + ctx.Validation.IoRule(file, "§1985:VII.4.7.2", "§1985:VIII.4.9.2", "§1985:IX.4.9.2", "") + ")",
                    "\"If the organization of the write file is indexed or relative, format 2 shall be specified\" (ISO "
                    + "§2023:14.9.51.3 SR3), and Format 2 prints no print-control phrase"));
        KeyedInvalidKey? invalid = KeyedInvalidPhrase(w.conditionalPhrases());
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Write, w.conditionalPhrases());   // COBOL-85's mandatory INVALID KEY (PB5076)
        return new BoundKeyedWrite(file, record, bindFrom(), invalid)
        { Lock = lock_, Retry = retry };
    }

    /// <summary>Bind a REWRITE on a RELATIVE/INDEXED file. §2023:14.9.35.3 SR2: the INVALID KEY phrases shall not be
    /// specified for a relative-organization file in SEQUENTIAL access mode (its rewrite has no key condition —
    /// only '43'/'49' logic errors, which route to exception processing).</summary>
    public BoundStatement BindRewrite(Core.RewriteStatementContext rw, FileModel file, Place record,
        BoundRecordLock lock_, RetrySpec? retry, Func<BoundMove?> bindFrom)
    {
        // §2023:14.9.35.3 SR2, arm (b) — "… or a file with relative organization and sequential access mode". Arm (a),
        // sequential ORGANIZATION, never reaches here and is screened at SequentialIoBinder.BindRewrite, which
        // dropped the phrase entirely; the rule has two arms and only this one was even commented (kb/Work
        // PB144). Gated through the ONE severity seam: error under strict, warning + unchanged bind under
        // --permissive, where the phrase stays dead in the status-first branches.
        KeyedInvalidKey? invalid = null;
        if (ConditionalPhrases.FirstOf(rw.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey) is { } ik)
        {
            ctx.Validation.ScreenForbiddenPhrase(
                file.Organization == FileOrganization.Relative
                    && file.AccessMode == FileAccessMode.Sequential,
                ConditionalPhrases.KindOf(ik).Words, "REWRITE",
                "a file with relative organization and sequential access mode",
                ctx.Edition.Edition.CiteRule("§1985:VIII.4.6.3 SR3", "§2023:14.9.35.3 SR2"));
            invalid = KeyedInvalidPhrase(rw.conditionalPhrases());
        }
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Rewrite, rw.conditionalPhrases());   // COBOL-85's mandatory INVALID KEY (PB5076)
        return new BoundKeyedRewrite(file, record, bindFrom(), invalid)
        { Lock = lock_, Retry = retry };
    }

    // ── DELETE (ISO §2023:14.9.10 Formats 1 and 2) ──────────────────────────────────────────────────────────────────

    /// <summary>Bind <c>DELETE file RECORD</c> (ISO §2023:14.9.10 Format 1). SR1: never for sequential organization;
    /// SR2: no INVALID KEY phrases in sequential access mode (the deletion target is the prior READ's record, GR2
    /// — there is no key condition to raise).</summary>
    public BoundStatement BindDelete(Core.DeleteStatementContext del)
    {
        string name = del.fileName().GetText();
        // The ONE file-name resolution step (kb/Work PB236 — §2023:8.4.2.1 through COBOL1639).
        if (!ctx.Validation.ResolveFile(del.fileName(), "DELETE", out var file)) return BoundRejected.Reported(ctx.Edition);
        // §2023:13.4.6.3 SR3: an SD file (its SELECT may even carry ORGANIZATION RELATIVE/INDEXED) previously bound
        // and ran against an unregistered connector — the fail-open status read '00' (kb/Work PB140).
        if (ctx.Validation.ScreenSortMergeFile(file, "DELETE") is not null)
            return BoundRejected.Reported(ctx.Edition);   // the screen REPORTED; a loud runtime stage on top would re-answer it (PB236)
        if (file.IsSequential)
        {
            // COBOL-85 has no rule that says "not on a sequential file" because its sequential I-O module has no DELETE
            // statement at all: DELETE is a statement of the relative and indexed I-O modules only. That is the 1985 ground
            // the message cites at --std 85 (kb/Work PB5933), the convention of the WRITE ADVANCING refusal above.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.DeleteRecordOnSequentialFile, $"DELETE RECORD shall not be specified for sequential-organization "
                + $"file '{name}' ("
                + ctx.Edition.Edition.Cite(
                    "the sequential I-O module has no DELETE statement: \"the Sequential I-O level 2 provides full capabilities for the "
                    + "CLOSE, OPEN, READ, REWRITE, USE, and WRITE statements\" (§1985:VII.1.2); \"DELETE file-name-1 RECORD\" is a "
                    + "statement of the relative and indexed I-O modules (§1985:VIII.4.3.2, §1985:IX.4.3.2)",
                    "ISO §2023:14.9.10.3 SR1")
                + ")");
        }
        // §2023:14.9.10.3 SR2 — the INVALID KEY / NOT INVALID KEY phrases shall not be specified for a DELETE RECORD
        // that references a file in SEQUENTIAL ACCESS MODE. Gated through the ONE severity seam (kb/Work PB144):
        // an error under strict, a warning under --permissive with the bind unchanged — a sequential-access
        // DELETE raises only 4x statuses, so the tolerated phrase stays dead in the status-first branches and is
        // never silently rerouted.
        KeyedInvalidKey? invalid = null;
        if (ConditionalPhrases.FirstOf(del.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey) is { } ik)
        {
            ctx.Validation.ScreenForbiddenPhrase(file.AccessMode == FileAccessMode.Sequential,
                ConditionalPhrases.KindOf(ik).Words, "DELETE RECORD",
                "a file that is in sequential access mode",
                ctx.Validation.IoRule(file, "§1985:VIII.4.3.3 SR1", "§1985:VIII.4.3.3 SR1", "§1985:IX.4.3.3 SR1", "§2023:14.9.10.3 SR2"));
            invalid = KeyedInvalidPhrase(del.conditionalPhrases());
        }
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Delete, del.conditionalPhrases());   // COBOL-85's mandatory INVALID KEY (PB5076)
        return new BoundKeyedDelete(file, invalid)
        { Retry = fileLock.BindVerbRetry(del.retryPhrase()) };   // §2023:14.7.9 / §2023:14.9.10.4 GR6
    }

    /// <summary>Bind <c>DELETE FILE file</c> (ISO §2023:14.9.10 Format 2 — COBOL-2023). The construct parses at every
    /// edition; its introduction gate fires on RECOGNITION in the VersionConformancePass parse arm
    /// (<c>VisitDeleteFileStatement</c>, Step 14h.2 — COBOL0900 below 2023), so an undeclared file-name names
    /// its edition too; no <c>BoundKeyedDeleteFile</c> node is involved in the gate.</summary>
    public BoundStatement BindDeleteFile(Core.DeleteFileStatementContext df)
    {
        // §2023:14.9.10.2 Format 2 (kb/Work PB134): [OVERRIDE] {file-name-1}…. GR12: multiple names execute as if
        // a separate DELETE FILE statement had been written for EACH, in order — each element re-binds the
        // phrase blocks, the exact textual-duplication semantics the rule states. The OVERRIDE phrase precedes
        // the WHOLE name list, so GR12's as-if duplication carries it onto every element (kb/Work PB196).
        bool overridden = df.OVERRIDE() is not null;   // §2023:14.9.10.4 GR18 second sentence
        var steps = new List<BoundStatement>();
        foreach (var fn in df.fileName())
        {
            string name = fn.GetText();
            // The ONE file-name resolution step (kb/Work PB236 — §2023:8.4.2.1 through COBOL1639). GR12's as-if
            // duplication means each name is its own statement, so a bad one drops its own element and the
            // others still bind.
            if (!ctx.Validation.ResolveFile(fn, "DELETE FILE", out var file)) continue;
            // §2023:14.9.10.3 SR3 / §2023:13.4.6.3 SR3: DELETE FILE of the sort-merge file rejects at bind time —
            // it previously compiled and the statement's TWO status channels answered oppositely (kb/Work PB140).
            if (ctx.Validation.ScreenSortMergeFile(file, "DELETE FILE") is not null)
                continue;   // the screen REPORTED; a loud runtime stage on top would re-answer it (PB236)
            var (on, notOn) = PhraseBlocks.Bind(df.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.BindBlocks([b]));
            steps.Add(new BoundKeyedDeleteFile(file, on, notOn)
            {
                Retry = fileLock.BindVerbRetry(df.retryPhrase()),   // §2023:14.7.9 / §2023:14.9.10.4 GR15 — the '62' re-attempt
                Override = overridden,                              // §2023:14.9.10.4 GR18 — suppress the attribute match
            });
        }
        return steps.Count == 1 ? steps[0] : new BoundSequence(steps);
    }

    // ── START (ISO §2023:14.9.41) ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Bind START, all THREE organizations. SR1: access shall be sequential or dynamic; SR2: a
    /// sequential-organization file admits ONLY the FIRST/LAST forms; SR3: NOT EQUAL is not a valid operator;
    /// SR4: neither operand may be subject to an OCCURS clause; SR5: a relative operand shall be the RELATIVE
    /// KEY item; SR6: an indexed operand is a record key (a) or a same-class/category/usage leftmost-coincident
    /// shorter item (b — the generic key); SR8: WITH LENGTH requires indexed organization; GR8/GR15: a missing
    /// KEY phrase means EQUAL on the relative key / prime key. FIRST/LAST are 2002+, gated on RECOGNITION in the
    /// VersionConformancePass parse arm (VisitStartStatement) — never on the node this method may not build.</summary>
    public BoundStatement BindStart(Core.StartStatementContext st)
    {
        string name = st.fileName().GetText();
        // The ONE file-name resolution step (kb/Work PB236 — §2023:8.4.2.1 through COBOL1639).
        if (!ctx.Validation.ResolveFile(st.fileName(), "START", out var file)) return BoundRejected.Reported(ctx.Edition);
        // §2023:9.1.19 / §2023:13.4.6.3 SR3: "The only statements that may reference a sort file are the RELEASE, RETURN,
        // and SORT statements." START was the ONE keyed verb that skipped this screen (BindDelete,
        // BindDeleteFile, BindClose and SequentialIoBinder.UnsupportedOrg all call it — the PB140 consolidation),
        // so an SD whose SELECT carried ORGANIZATION INDEXED accepted a START and ran against an unregistered
        // connector (kb/Work PB352).
        if (ctx.Validation.ScreenSortMergeFile(file, "START") is not null)
            return BoundRejected.Reported(ctx.Edition);   // the screen REPORTED; a loud runtime stage on top would re-answer it (PB236)
        if (file.AccessMode == FileAccessMode.Random)
            ctx.Edition.Error(DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': the access mode shall be sequential or "
                + $"dynamic ({EditionInfo.Designated(StartRule(file, "SR1", "SR1"))})");
        KeyedInvalidKey? invalid = KeyedInvalidPhrase(st.conditionalPhrases());
        ctx.ExceptionPhrases.Require(file, InvalidKeyVerb.Start, st.conditionalPhrases());   // COBOL-85's mandatory INVALID KEY (PB5076)

        if (st.FIRST() is not null || st.LAST() is not null)
        {
            // START FIRST/LAST (§2023:14.9.41) is a COBOL-2002 introduction; the edition gate fires on RECOGNITION in
            // the VersionConformancePass parse arm (VisitStartStatement), never on BoundKeyedStart.Mode. This is the
            // ONLY form §2023:14.9.41.3 SR2 leaves open on a sequential-organization file, and it binds for all three
            // organizations — the connector answers GR11/GR12 (relative), GR18/GR19 (indexed) or GR20/GR21
            // (sequential) on the ONE CobolFile.StartFirstLast entry.
            return new BoundKeyedStart(file, st.LAST() is not null ? KeyedStartMode.Last : KeyedStartMode.First,
                "==", -1, null, null, invalid);
        }

        // ── The organization-INDEPENDENT syntax rules, ALL of them, before any arm bails ────────────────────
        // ⛔ EVERY RULE A STATEMENT VIOLATES GETS REPORTED (kb/Work PB352). SR3, SR4 and SR8 constrain the KEY
        // phrase whatever the organization is, so they are screened here, above SR2's sequential rejection and
        // above the operand-resolution bail — each of which used to swallow the rules below it. Measured before
        // the reorder: `START SQF KEY IS = SQ-REC WITH LENGTH 2` on a sequential file violates SR8 AND SR2 and
        // reported NEITHER.
        var kp = st.startKeyPhrase();
        RelationalOperator op = kp?.comparisonOperator() is { } oc ? RelationalOperators.Of(oc) : RelationalOperator.Equal;   // GR8/GR15 — EQUAL
        // §2023:14.9.41.3 SR3 has TWO halves: relational-operator "is a relational operator specified in the
        // general-relation format of 8.8.4.2, Simple relation conditions, with the exception of the relational
        // operators 'IS NOT EQUAL TO' or 'IS NOT='". The MEMBERSHIP half is the grammar's: comparisonOperator IS
        // the printed general-relation operator set, so `NOT >=` and its spellings never reach this binder (kb/Work
        // PB333 screened them here; kb/Work PB1034 moved the screen to the one rule every condition shares). Only
        // the EXCLUSION half is START's own. COBOL-85 states it as the KEY phrase's general format, whose operator list has no
        // NOT EQUAL (§1985:VIII.4.7.2 relative, §1985:IX.4.7.2 indexed; kb/Work PB6712).
        if (op == RelationalOperator.NotEqual)
        {
            ctx.Edition.Error(DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': the relational operator shall not be "
                + "'IS NOT EQUAL TO' (" + ctx.Edition.Edition.CiteRule(
                    file.Organization == FileOrganization.Relative ? "§1985:VIII.4.7.2" : "§1985:IX.4.7.2", "§2023:14.9.41.3 SR3",
                    y2002: "§2002:14.8.37.2 SR3", y2014: "§2014:14.9.37.2 SR3") + ")");
            op = RelationalOperator.Equal;
        }
        // WITH LENGTH (§2023:14.9.41.4 GR13–GR14 partial-key count) is a COBOL-2002 introduction; the edition gate fires
        // on RECOGNITION in the VersionConformancePass parse arm (VisitStartWithLength). SR8 tests
        // the PHRASE against the ORGANIZATION and needs no operand, so it is screened before the operand resolves.
        BoundExpr? length = kp?.startWithLength()?.arithmeticExpression() is { } le ? host.Expr.BindExpr(le) : null;
        if (length is not null && file.Organization != FileOrganization.Indexed)
            ctx.Edition.Error(DiagnosticCatalog.IoStatementOperandRule, $"START WITH LENGTH on '{name}': the LENGTH phrase requires "
                + "indexed organization (" + ctx.Edition.Edition.CiteRule(
                    "§1985:IX.4.7.2 — START has no LENGTH phrase in COBOL-85, and the relative and indexed formats of START are the only ones",
                    "§2023:14.9.41.3 SR8") + ")");
        Place? operand = null;
        // §2023:14.9.41.3 SR7 — "Record-key-name-1 shall be specified with the SOURCE phrase in the RECORD KEY clause or in
        // the ALTERNATE RECORD KEY clause in the file control entry for file-name-1" (kb/Work PB1099). The name is
        // asked before the operand is read as data-name-1, because a SOURCE-form key is no data item. SR4 needs no
        // test of its own here: record-key-name-1's data-name-2 operands are screened by their clause's SR1.
        int? namedKeyIndex = null;
        // The operand's SHAPE first, for both readings (kb/Work PB5883): a refused shape is reported, the organization-
        // independent SR2 below is still asked, and the statement stops before any key screen reads an operand it has not got.
        bool shapeRefused = kp?.dataReference() is { } shapeRef
            && !ScreenKeyOperandShape(shapeRef, $"START on '{name}': KEY IS", StartKeyShapeRule(file));
        if (!shapeRefused && kp?.dataReference() is { } rkRef && RecordKeyNameOf(file, rkRef, $"START on '{name}': KEY IS") is var (use, rkIndex)
            && use is not RecordKeyNameUse.None)
        {
            if (use is RecordKeyNameUse.Refused) return BoundRejected.Reported(ctx.Edition);
            if (use is RecordKeyNameUse.OtherFile)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': "
                    + $"'{WrittenSource.Of(rkRef)}' is a record-key-name of another file; record-key-name-1 shall be specified "
                    + "with the SOURCE phrase in the RECORD KEY clause or in the ALTERNATE RECORD KEY clause in the "
                    + "file control entry for file-name-1 (ISO §2023:14.9.41.3 SR7)");
            namedKeyIndex = rkIndex;
        }
        else if (!shapeRefused && kp?.dataReference() is { } dref && host.Expr.ResolveSending(dref) is var keyAnswer
            && (operand = keyAnswer.Place) is null)
            return keyAnswer.Refusal(ctx.Edition);   // the resolver's answer (kb/Work PB1030)

        // §2023:14.9.41.3 SR4 — "Data-name-1 or record-key-name-1 shall not be subject to any OCCURS clauses." ANSWERED BY THE
        // SHAPE SCREEN ABOVE, both organization arms at once (kb/Work PB354 gave it a named check; kb/Work PB5883 review R1-3
        // removed that check as unreachable): an item subject to an OCCURS clause is a table element, so a reference to it is
        // either subscripted, refused by ScreenKeyOperandShape quoting SR4, or not, refused by the resolver (§2023:8.4.2.3.3 SR5,
        // COBOL2270) before an operand exists. COBOL-2002 prints no such rule (§2002:14.8.37.2 SR4 says only "may be qualified"):
        // its operand names a table element by its subscripts (§2002:5.1.3), which the key identity below compares (kb/Work PB5602).

        // §2023:14.9.41.3 SR2 — "If the organization of the file referenced by file-name-1 is sequential, either the
        // FIRST or the LAST phrase shall be specified." The general format makes FIRST / KEY / LAST mutually
        // exclusive (the bracket is plain — verified against the printed page), so on a sequential file every
        // remaining form — the bare START and the KEY phrase alike — violates SR2. ⛔ This is a REJECTION of an
        // ill-formed statement, never a refusal of the organization: the FIRST/LAST arm above accepts it.
        if (file.IsSequential)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IoStatementOperandRule, $"START on sequential-organization file '{name}': either the "
                + "FIRST or the LAST phrase shall be specified (" + ctx.Edition.Edition.CiteRule(
                    "§1985:VIII.4.7.1 — START positions a relative or an indexed file, the sequential I-O module (§1985:VII) has no START statement, "
                    + "and FIRST and LAST begin in COBOL-2002",
                    "§2023:14.9.41.3 SR2") + ")");
        }
        // A refused shape is reported; the key screens below have no operand to read, so the statement stops here.
        if (shapeRefused) return BoundRejected.Reported(ctx.Edition);

        if (file.Organization == FileOrganization.Relative)
        {
            // ⛔ A REFUSED RELATIVE KEY IS NO KEY TO JUDGE THE STATEMENT AGAINST (kb/Work PB6041). The clause's refusal was reported
            // where it is written; SR4/SR5's identity below would add a second verdict about the same operand (naming the key
            // '(none)', or the very item the clause's own rule refused), and GR8's substitution has no key to substitute. Every
            // rule of the statement's own text was asked above.
            if (file.RelativeKeyRefused) return BoundRejected.OnRefusedClause(ctx.Edition);
            // ⛔ "SHALL BE THE DATA ITEM" IS AN IDENTITY OVER DATA ITEMS, SO IT ASKS DenotedItem (kb/Work PB602).
            // Asked of Place.Item — which answers about the ATTRIBUTES AND STORAGE a reference reads — a
            // reference-modified slice of the relative key reported the key itself and `START RLF KEY IS =
            // WS-RK(1:2)` compiled clean, positioning the file on the relative record number the key's first two
            // characters spell (§2023:12.4.5.13.4 GR1 makes 1 the first legal one). §2023:8.4.3.3.4 GR5 makes that slice "a
            // unique data item that is a subset of the data item referenced by identifier-1" — not it — and
            // §2023:13.18.45.4 GR1 makes a non-THROUGH level-66 alias another data item over the same storage.
            if (operand is not null && (!ReferenceEquals(operand.DenotedItem, file.RelativeKeyItem)
                    || operand.ConstantOccurrence() is not { } writtenOccurrence
                    || !writtenOccurrence.SequenceEqual(file.RelativeKeySubscripts)))
                ctx.Edition.Error(DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': data-name-1 shall be the RELATIVE KEY "
                    + $"item '{file.RelativeKeyItem?.CobolName ?? "(none)"}' ({EditionInfo.Designated(StartRule(file, "SR5", "SR4"))})");
            bool operandImplied = operand is null;
            operand ??= file.RelativeKeyItem is { } rk ? ctx.Refs.Places.ResolveOccurrence(rk, file.RelativeKeySubscripts) : null;
            // ⛔ GR8's SUBSTITUTION HAS NO OPERAND, SO THE STATEMENT HAS NO MEANING (kb/Work PB236, row
            // GR-14.9.41.4-8). §2023:14.9.41.4 GR8: "If the KEY phrase is omitted, the START statement behaves as
            // though KEY IS EQUAL TO data-name-1 had been specified, where data-name-1 is the name of the key
            // specified in the RELATIVE KEY clause associated with file-name-1." A relative file in ACCESS
            // SEQUENTIAL may legally omit the RELATIVE KEY clause (§2023:12.4.5.1 Format 2 BRACKETS it and §2023:12.4.5.2
            // SR10 requires it only for DYNAMIC or RANDOM), so this program is syntactically
            // legal and semantically empty: there is no data-name-1 to substitute. §2023:4.2.2 ¶4 leaves flagging a
            // general rule to the implementor ("An implementation may, but is not required to, flag violations
            // of such rules"), and the alternative to flagging is emitting code that cannot work — so this
            // rejects, in the SAME COBOL0862 channel this method already uses for SR1/SR3/SR5/SR6/SR8, and
            // no longer as a silent compile followed by a run-time abort.
            if (operand is null)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': the KEY phrase is omitted, so "
                    + ctx.Edition.Edition.CiteRule("§1985:VIII.4.7.4 GR2 and GR10 imply KEY IS EQUAL TO", "§2023:14.9.41.4 GR8 substitutes KEY IS EQUAL TO")
                    + " the RELATIVE KEY item — but this file control "
                    + "entry has no RELATIVE KEY clause, so there is no key to compare. Add a RELATIVE KEY "
                    + "clause to the SELECT, or write an explicit KEY phrase.");
            }
            return new BoundKeyedStart(file, KeyedStartMode.Key, RelationConditionBinder.BoundOperatorOf(op), -1, operand, null, invalid) { OperandImplied = operandImplied };
        }

        int keyIndex = -1;
        RecordKey? namedKey = null;
        bool primeKeyImplied = false;   // GR15's substituted prime key: an operand the START did not write
        if (namedKeyIndex is { } nk)
            (keyIndex, namedKey) = (nk, file.KeyAt(nk));   // SR7 — the record-key-name's key IS the key of reference
        else if (operand is not null)
        {
            // §2023:14.9.41.3 SR6 — the operand is EITHER a) a prime or alternate record key of the file, OR b) a
            // generic key: leftmost-coincident within a record OF THE FILE (b1), of the same class, category and
            // usage as that key (b2), and no longer than it (b3). The two arms are separate rules with separate
            // homes in RecordLayout, so b2 could finally be written down (kb/Work PB354 part 4).
            // ⛔ BOTH ARMS ARE IDENTITIES OVER DATA ITEMS, so they ask DenotedItem, not Item (kb/Work PB602) —
            // a) names "a prime or alternate record key OF THE FILE", b) "a data item … within a record of the
            // file". A reference-modified operand denotes §2023:8.4.3.3.4 GR5's "unique data item", which no record
            // description declares and which therefore satisfies neither arm; asked of Item it inherited the
            // base item's answer and `START IXF KEY IS = K(1:2)` compiled clean.
            if (operand.DenotedItem is not { } keyItem
                || operand.ConstantOccurrence() is not { } keyOccurrence
                || (Model.RecordLayout.KeyIndexOfKeyItem(file, keyItem, keyOccurrence)
                    ?? Model.RecordLayout.GenericKeyIndex(file, keyItem, keyOccurrence)) is not { } ki)
            {
                // The file's keys are not the program's when one of its key clauses was refused (kb/Work PB6041): an operand that
                // could be the refused key (or a generic key of it) is not asked SR6; one outside the file's records cannot, and is
                // (review R1-1).
                if (file.CouldBeRefusedRecordKey(operand.DenotedItem)) return BoundRejected.OnRefusedClause(ctx.Edition);
                string written = WrittenSource.Of(kp?.dataReference(), operand.Item.CobolName ?? "data-name-1");
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IoStatementOperandRule, $"START on '{name}': '{written}' is neither a "
                    + "record key of the file nor an item that begins at the leftmost character position of one "
                    + "within a record of that file, has the same class, category and usage as that key, and is "
                    + $"no longer than it ({EditionInfo.Designated(StartRule(file, "SR6", "SR4"))})");
            }
            keyIndex = ki;
        }
        // GR15 — "the same as if KEY IS EQUAL TO data-name-1 or record-key-name-1 had been specified, with
        // data-name-1 or record-key-name-1 being the prime record key for the file".
        else if (file.PrimeKey is { IsSourceForm: true } sourcePrime)
            namedKey = sourcePrime;
        else
        {
            operand = file.PrimeKey is { Item: { } pk } primeKey ? ctx.Refs.Places.ResolveOccurrence(pk, primeKey.Subscripts) : null;
            primeKeyImplied = true;
        }
        if (operand is null && namedKey is null && file.PrimeKeyClauseRefused)
            return BoundRejected.OnRefusedClause(ctx.Edition);   // GR15's prime key was refused where it is written (kb/Work PB6041)
        if (operand is null && namedKey is null)
            return new BoundUnsupported($"START on '{name}' with no resolvable RECORD KEY item");
        return new BoundKeyedStart(file, KeyedStartMode.Key, RelationConditionBinder.BoundOperatorOf(op), keyIndex, operand, length, invalid)
            { NamedKey = namedKey, OperandImplied = primeKeyImplied };
    }

    /// <summary>Whether a KEY phrase operand names a record-key-name (ISO §2023:8.3.2.2.24) — a key defined by the
    /// SOURCE phrase of a RECORD KEY or ALTERNATE RECORD KEY clause — and which key of <paramref name="file"/> it
    /// is (−1 = prime): one of this file's, one only ANOTHER visible file declares (the SR7 / SR11 violation), or
    /// none, when it is to be read as data-name-1 (kb/Work PB1099). The operand may carry §2023:8.4.2.2.2 Format 6's one
    /// file-name qualifier, which <see cref="FileNames.RecordKeyNamesOf"/> reads; the files asked are the
    /// VISIBLE set (<c>FileNames.VisibleFiles</c>, a container's GLOBAL file included — §2023:8.4.6.2.4 gives a GLOBAL file's
    /// record-key-names its scope).
    /// <para>⛔ EVERY READING IS COUNTED, NONE IS "ASKED FIRST" (kb/Work PB1099 review R1-2). The KEY phrase admits
    /// data-name-1 or record-key-name-1, §2023:8.3.2.2 lets one word be a data-name and a record-key-name, and two files
    /// (or two clauses of one file) may declare the same record-key-name. The record-key-names of every visible file
    /// and EVERY data item the written qualifiers reach (<c>SymbolTable.IdentifyDataName</c> over the
    /// statement's scope, the set the data-name resolution itself counts) are one candidate set for the one
    /// ambiguity verdict: more than one is §2023:8.4.2.2.3 SR1's error, never the statement's own file's record-key-name
    /// chosen in silence. A <c>--permissive</c> verdict naming a data item answers
    /// <see cref="RecordKeyNameUse.None"/>, so the operand is read as data-name-1.</para>
    /// <para>⛔ THE DATA-NAME READINGS ARE COUNTED, NOT PROBED (kb/Work PB1099 review R2-1). A probe answers only a
    /// UNIQUE data item, so it dropped the data-name readings out of the count exactly when there were more of
    /// them: one same-spelled data item made the record-key-name ambiguous, and a second one made it compile clean
    /// and bind silently to the record key (§2023:8.4.2.2.1 SR1, "No other name has the identical
    /// spelling").</para></summary>
    private (RecordKeyNameUse Use, int KeyIndex) RecordKeyNameOf(FileModel file, Core.DataReferenceContext dref,
                                                                string face)
    {
        var written = DataBinder.KeyReference(dref);
        var names = ctx.Data.Symbols.Files.RecordKeyNamesOf(file, written);
        foreach (var other in ctx.Data.Symbols.Files.VisibleFiles)
            if (!ReferenceEquals(other, file)) names = names.Plus(ctx.Data.Symbols.Files.RecordKeyNamesOf(other, written));
        if (names.Count == 0)
            return (RecordKeyNameUse.None, 0);
        // KeyReference keeps the qualifiers and DROPS a subscript or reference-modifier (kb/Work PB481), and a
        // record-key-name carries neither — §2023:8.4.2.2.2 Format 6 prints only the file-name qualifier — so the
        // operand's shape is screened before the name is taken as one. The caller's ScreenKeyOperandShape has refused
        // every other shape already; what can reach here is COBOL-2002's subscript, which data-name-1 may carry
        // (§2002:5.1.3) and a record-key-name may not.
        if (!DataBinder.ScreenDataNameShape(dref, "the KEY phrase's record-key-name", ctx.Edition,
                "a record-key-name is qualified only by its file-name (ISO §2023:8.4.2.2.2 Format 6)"))
            return (RecordKeyNameUse.Refused, 0);
        names = names.Plus(ctx.Data.Symbols.IdentifyDataName(written, ctx.Data.ActiveScope)
            .Select(KeyNameReading (i) => new KeyNameReading.DataName(i)));
        return ctx.Data.UniqueOrReportAmbiguous(names, face, written.Written, out _) switch
        {
            KeyNameReading.RecordKeyName rk when ReferenceEquals(rk.File, file) => (RecordKeyNameUse.ThisFile, rk.KeyIndex),
            KeyNameReading.RecordKeyName => (RecordKeyNameUse.OtherFile, 0),
            KeyNameReading.DataName => (RecordKeyNameUse.None, 0),
            _ => (RecordKeyNameUse.Refused, 0),   // SR1's ambiguity, reported
        };
    }

    /// <summary>⛔ THE ONE SHAPE SCREEN OF A KEY PHRASE OPERAND, asked by READ and START before the operand is read either as a
    /// record-key-name or as data-name-1 (kb/Work PB5883). Each edition prints the operand as a data-name that may be
    /// qualified and nothing more (READ: §1985:IX.4.5.3 SR3, §2002:14.8.29.2 SR11, §2014:14.9.29.2 SR10, §2023:14.9.30.3 SR12;
    /// START: §1985:VIII.4.7.3 SR2, §1985:IX.4.7.3 SR2, §2002:14.8.37.2 SR4, §2014:14.9.37.2 SR4, §2023:14.9.41.3 SR4), so a
    /// subscripted table element, a reference-modified slice and a special register are refused here, by the same screen the
    /// file-control key clauses ask (<see cref="DataBinder.ScreenDataNameShape"/>). COBOL-2002 alone reads a data-name-n "including
    /// qualification and subscription if needed" (§2002:5.1.3, kb/Work PB5602), so its integer-literal subscript passes and the
    /// key identity compares the occurrence it selects. Until this screen, READ asked no shape question of data-name-1 at all:
    /// <c>READ IXF KEY IS IX-T (1)</c>, a table element over the prime key's positions in another record, compiled and read by
    /// the prime key.</summary>
    private bool ScreenKeyOperandShape(Core.DataReferenceContext dref, string face, string subscriptRule) =>
        DataBinder.ScreenDataNameShape(dref, face, ctx.Edition, subscriptRule, admitsSubscript2002: true);

    /// <summary>The READ KEY phrase's own rule about the operand's shape, in the targeted edition's text (kb/Work PB5883).</summary>
    private string ReadKeyShapeRule => ctx.Edition.Edition.Cite(
        "data-name-1 may be qualified (§1985:IX.4.5.3 SR3), and a table element reference is subscripted "
            + "(§1985:IV.4.3.8.2.3 SR4), so no table element is data-name-1",
        "data-name-1 or record-key-name-1 may be qualified (ISO §2023:14.9.30.3 SR12) and carries no subscript",
        y2002: "data-name-1 or record-key-name-1 may be qualified (ISO §2002:14.8.29.2 SR11)",
        y2014: "data-name-1 or record-key-name-1 may be qualified (ISO §2014:14.9.29.2 SR10) and carries no subscript");

    /// <summary>The citation of a START syntax rule in the edition in force (kb/Work PB4950): the 2023 rule, or at --std 85 the
    /// rule of the module the file's organization puts START in (§1985:VIII.4.7.3 relative, §1985:IX.4.7.3 indexed; the sequential
    /// I-O module has no START, so §1985:VIII.4.7.1 stands for it). Each argument is the rule's designator (<c>SR4</c>).</summary>
    private string StartRule(FileModel file, string rule2023, string rule1985) => ctx.Edition.Edition.Cite(
        file.Organization switch
        {
            FileOrganization.Relative => $"§1985:VIII.4.7.3 {rule1985}",
            FileOrganization.Indexed => $"§1985:IX.4.7.3 {rule1985}",
            _ => "§1985:VIII.4.7.1",
        },
        $"§2023:14.9.41.3 {rule2023}");

    /// <summary>The START KEY phrase's own rule about the operand's shape, in the targeted edition's text (kb/Work PB5883).</summary>
    private string StartKeyShapeRule(FileModel file) => ctx.Edition.Edition.Cite(
        $"data-name-1 may be qualified (§1985:{(file.Organization == FileOrganization.Relative ? "VIII" : "IX")}.4.7.3 SR2), "
            + "and a table element reference is subscripted (§1985:IV.4.3.8.2.3 SR4), so no table element is data-name-1",
        "data-name-1 or record-key-name-1 shall not be subject to any OCCURS clauses (ISO §2023:14.9.41.3 SR4)",
        y2002: "data-name-1 or record-key-name-1 may be qualified (ISO §2002:14.8.37.2 SR4)",
        y2014: "data-name-1 or record-key-name-1 shall not be subscripted (ISO §2014:14.9.37.2 SR4)");

    /// <summary>What a KEY phrase operand is as a record-key-name (<see cref="RecordKeyNameOf"/>).</summary>
    private enum RecordKeyNameUse
    {
        /// <summary>No visible file declares the name: the operand is data-name-1.</summary>
        None,
        /// <summary>A record-key-name of the statement's own file.</summary>
        ThisFile,
        /// <summary>A record-key-name only another visible file declares — the SR11 / SR7 violation.</summary>
        OtherFile,
        /// <summary>A record-key-name written with a subscript or reference-modifier, or a reference §2023:8.4.2.2.3 SR1
        /// finds ambiguous — already reported.</summary>
        Refused,
    }

    // ── Shared keyed-I/O helpers ───────────────────────────────────────────────────────────────────────────────

    /// <summary>Build the INVALID/NOT INVALID pair, or null when neither phrase is written — the shared two-branch
    /// shape via the ONE <see cref="PhraseBlocks.Bind"/> (P7 Step 10b; kb/Work PB3830), splitting an
    /// <c>INVALID KEY</c> / <c>NOT INVALID KEY</c> bracket into its two imperatives (§2023:14.9.30.2 /
    /// §2023:14.9.51.2 / §2023:14.9.35.2 / §2023:14.9.10.2 / §2023:14.9.41.2 — a §2023:5.2.6.4 choice-indicator group, so either
    /// order). Internal rather than private because the SEQUENTIAL arm binds the pair too: §2023:14.9.30.2 Format 1
    /// has no INVALID KEY phrase and §2023:14.9.51.3 SR2 forbids the phrase on a sequential-organization WRITE, but
    /// the report routes through <c>EditionContext.Removed</c>, which under <c>--permissive</c> leaves the bind
    /// standing — and §2023:9.1.14 still governs what a standing bind MEANS, so both binders build the node here
    /// rather than each writing the split out (kb/Work PB334, PB691).</summary>
    internal KeyedInvalidKey? KeyedInvalidPhrase(Core.ConditionalPhrasesContext phrases)
    {
        var (inv, not) = PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.InvalidKey, b => host.BindBlocks([b]));
        return inv is null && not is null ? null : new KeyedInvalidKey(inv, not);
    }

}
