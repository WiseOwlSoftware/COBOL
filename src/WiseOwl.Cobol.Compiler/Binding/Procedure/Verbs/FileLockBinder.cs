// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The COBOL-2002 file-sharing / record-locking verb binder (ISO §2023:14.9.47 UNLOCK, the READ/WRITE/REWRITE
/// record-lock phrases §2023:14.9.30/.51/.35, the RETRY phrase §2023:14.7.9). The SHARING clause + OPEN SHARING phrase +
/// connector-registry semantics live in DataBinder / BindOpen / the runtime; this collaborator binds UNLOCK,
/// validates the per-verb lock-phrase syntax rules (COBOL5993 for the AUTOMATIC-locking ban §2023:14.9.30.3 SR4 and
/// its WRITE/REWRITE twins; COBOL1818 for §2023:14.9.30.3 SR3's IGNORING-LOCK/LOCK exclusion), and supplies the lock/RETRY services the
/// verb binders thread into their bound nodes — READ/WRITE/REWRITE carry <c>Lock</c>+<c>Retry</c> (all
/// organizations), DELETE RECORD / DELETE FILE carry <c>Retry</c> (§2023:14.9.10.4 GR6/GR15) — which the emitters
/// route through the runtime's governed entries (ReadShared/ReadKeyedShared/WriteShared/RewriteShared/
/// DeleteShared). <c>BindRetry</c> stays a shared spine member on the host (OPEN consumes it directly).
/// </summary>
internal sealed class FileLockBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind <c>UNLOCK file [RECORD[S]]</c> (ISO §2023:14.9.47): release this connector's record locks on the
    /// file. SR1 — not a sort/merge file.</summary>
    public BoundStatement BindUnlock(Core.UnlockStatementContext ul)
    {
        using var atFile = ctx.Edition.At(ul.fileName());
        // UNLOCK is a COBOL-2002 introduction (§2023:14.9.47), parsed at ALL editions (superset grammar). The edition
        // gate moved to the post-bind VersionConformancePass (rearch PHASE-03 Step 14b) — it fires on the
        // self-identifying BoundUnlock node this method produces, so the binder is edition-agnostic here.
        // The ONE file-name resolution step (§2023:8.4.2.1 through COBOL1639); a BoundUnsupported would
        // stage an UNDECLARED file-name to a run-time loud with no compile-time word.
        if (!ctx.FileOperands.ResolveFile(ul.fileName(), "UNLOCK", out var file)) return BoundRejected.Reported(ctx.Edition);
        // SR1 is the ONE sort-merge screen's: §2023:14.9.47.3 SR1 restates §2023:13.4.6.3 SR3 in UNLOCK's own
        // words, so the shared screen reports it (COBOL1692) and names the verb's own clause too.
        ctx.SortMerge.ScreenSortMergeFile(file, "UNLOCK", "§2023:14.9.47.3 SR1");
        ctx.Data.ApplyCommit.ScreenApplyCommitSubject(file, true, "UNLOCK", "ISO §2023:14.9.47.3 SR2: \"File-name-1 shall not be a "
            + "file specified in an APPLY COMMIT clause\"");
        return new BoundUnlock(file, ul.RECORDS() is not null || ul.RECORD() is not null);
    }

    /// <summary>Bind and validate a verb's LOCK-RETENTION phrase — the printed <c>[ WITH LOCK | WITH NO LOCK ]</c>
    /// bracket of ISO §2023:14.9.30.2 / §2023:14.9.51.2 / §2023:14.9.35.2 — against the file's effective LOCK MODE (§2023:14.9.30.3 SR4
    /// / §2023:14.9.51.3 SR22 / §2023:14.9.35.3 SR4 → COBOL5993): no explicit lock phrase is permitted when the effective
    /// LOCK MODE is AUTOMATIC, because the lock is then implicit. Called from the READ/WRITE/REWRITE binders,
    /// which thread the returned <see cref="FileRecordLock"/> into their bound nodes for the emitters'
    /// governed-verb routing (§2023:9.1.16).
    /// <para>⛔ THE BODY ENFORCES SR4 ONLY (the AUTOMATIC test); SR3 ("IGNORING LOCK and WITH LOCK are mutually
    /// exclusive") is <see cref="CheckIgnoringLock"/>'s. The forbidden pair would be unwritable if the grammar merged
    /// the two printed brackets, and splitting them correctly without that check would open a silent hole.
    /// This method's contract is exactly bracket 2.</para></summary>
    public FileRecordLock CheckRecordLockPhrase(FileModel file, Core.RecordLockPhraseContext? lock_, string verb)
    {
        if (lock_ is null) return FileRecordLock.None;
        // The lock-retention phrase is a COBOL-2002 introduction; its edition gate (RecordLockPhrase2002) fires on
        // RECOGNITION in the VersionConformancePass parse-arm (VisitRecordLockPhrase, the verb named from the parent
        // statement type); Step 14h.4a. This method keeps only the §2023:14.9.30/.51/.35 SR validation.
        var kind = lock_.NO() is not null ? FileRecordLock.WithNoLock : FileRecordLock.WithLock;
        ScreenLockPhraseAgainstAutomatic(file, verb, kind == FileRecordLock.WithNoLock ? "WITH NO LOCK" : "WITH LOCK");
        return kind;
    }

    /// <summary>Bind and validate the IGNORING LOCK alternative of READ's OTHER lock bracket — the printed
    /// <c>[ ADVANCING ON LOCK | IGNORING LOCK | retry-phrase ]</c> of ISO §2023:14.9.30.2, which §2023:5.2.6.1 makes an
    /// INDEPENDENT selection from the retention bracket. Enforces the two syntax rules that name the phrase:
    /// <list type="bullet">
    /// <item>SR3 — <i>"The LOCK phrase shall not be specified in the same READ statement as the IGNORING LOCK
    /// phrase."</i> ⚠ "The LOCK phrase" is WITH LOCK and NOT WITH NO LOCK: §2023:14.9.30.4 GR11b names "the NO LOCK
    /// phrase" and GR11 d) "the LOCK phrase" as different phrases in this same statement, so
    /// <c>IGNORING LOCK WITH NO LOCK</c> is legal and shall compile.</item>
    /// <item>SR4 — the AUTOMATIC-locking ban lists IGNORING LOCK among its three phrases, so it applies here too.
    /// </item></list></summary>
    public bool CheckIgnoringLock(FileModel file, Core.ReadLockContentionPhraseContext? contention,
        FileRecordLock retention)
    {
        if (contention?.readIgnoringLock() is null) return false;
        ScreenLockPhraseAgainstAutomatic(file, "READ", "IGNORING LOCK");
        if (retention == FileRecordLock.WithLock)
            ctx.Edition.Error(DiagnosticArms.ReadIgnoringWithLock.LockPhraseNotSpecifiedSameRead, file.DisplayName);
        return true;
    }

    /// <summary>§2023:14.9.30.3 SR4 / §2023:14.9.51.3 SR22 / §2023:14.9.35.3 SR4 — <i>"If automatic locking has been specified
    /// for file-name-1, none of the phrases IGNORING LOCK, WITH LOCK, or WITH NO LOCK shall be specified."</i>
    /// ONE screen for all three phrases, so the two brackets cannot drift apart on the rule that names both.
    /// <para>The question is the file's lock mode in effect (<see cref="FileModel.EffectiveLockMode"/>), so a file subject to an
    /// APPLY COMMIT clause, whose locking is automatic by §2023:9.1.16, is asked with the files that write LOCK MODE IS AUTOMATIC. For
    /// it the message names the APPLY COMMIT clause (COBOL2974) and the rule the statement breaks: READ and REWRITE have a rule of
    /// their own for such a file (§2023:14.9.30.3 SR5, §2023:14.9.35.3 SR5); WRITE's is §2023:14.9.51.3 SR22.</para></summary>
    private void ScreenLockPhraseAgainstAutomatic(FileModel file, string verb, string phrase)
    {
        if (file.EffectiveLockMode is not { Kind: FileLockMode.Automatic }) return;
        if (!file.SubjectToApplyCommit)
        {
            ctx.Edition.Error(DiagnosticArms.LockPhraseUnderAutomaticLocking.PhraseMayNotSpecifiedWhenFile, verb, file.DisplayName, phrase);
            return;
        }
        ctx.Data.ApplyCommit.ScreenApplyCommitSubject(file, true, $"{verb} with the {phrase} phrase", verb switch
        {
            "READ" => "ISO §2023:14.9.30.3 SR5: \"If file-name-1 is subject to an APPLY COMMIT clause, none of the phrases "
                + "IGNORING LOCK, WITH LOCK, or WITH NO LOCK shall be specified\"",
            "REWRITE" => "ISO §2023:14.9.35.3 SR5: \"If the rewrite file is subject to an APPLY COMMIT clause, neither the "
                + "WITH LOCK phrase nor the WITH NO LOCK phrase shall be specified\"",
            "WRITE" => "ISO §2023:14.9.51.3 SR22: \"If automatic locking has been specified for the write file, neither the WITH "
                + "LOCK phrase nor the WITH NO LOCK phrase shall be specified\"; automatic locking is implicit for such a file "
                + "(ISO §2023:9.1.16)",
            _ => throw new ArgumentOutOfRangeException(nameof(verb), verb, "no lock phrase in this statement's general format"),
        });
    }

    /// <summary>The RETRY phrase of a statement (OPEN, READ, WRITE, REWRITE, DELETE), or null when it is not written.</summary>
    public RetrySpec? BindVerbRetry(Core.RetryPhraseContext? rp) => rp is null ? null : BindRetry(rp);

    /// <summary>Bind a RETRY phrase (ISO §2023:14.7.9) — the FORM and, for the two that carry one, its arithmetic
    /// expression. NOTHING about the outcome is decided here: §2023:14.7.9 has no Syntax rules clause at all, so a
    /// non-integer or out-of-range amount is legal source that §2023:14.7.9.3 GR1/GR2/GR4 a) define at RUN time, and
    /// the one place that executes them is <c>RetryDiscipline.RetryLoop</c> (docs/FILES_DESIGN.md "D8").
    /// The three forms stay three: GR1's count is a bounded loop, GR2's timeout period is clamped to this
    /// implementation's maximum meaningful value of zero, and GR3's unbounded wait is the only one whose
    /// failure is reported as the §2023:9.1.13.8 GR2 deadlock — collapsing any two of them upstream is the defect.</summary>
    private RetrySpec BindRetry(Core.RetryPhraseContext rp) =>
        rp.FOREVER() is not null ? new RetrySpec(FileRetryKind.Forever, null)
        : rp.SECONDS() is not null ? new RetrySpec(FileRetryKind.Seconds, host.Expr.BindExpr(rp.arithmeticExpression()))
        : new RetrySpec(FileRetryKind.Times, host.Expr.BindExpr(rp.arithmeticExpression()));
}
