// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>⛔ THE RETRY PHRASE (ISO §2023:14.7.9), executed in one place for every statement that can meet a file sharing or
/// record operation conflict: how many further attempts the phrase makes, when a wait lies between them, and the I-O status
/// an exhausted retry leaves.</summary>
internal static class RetryDiscipline
{
    /// <summary>Evaluate <paramref name="attempt"/> under the RETRY discipline (ISO §2023:14.7.9.3 — see
    /// docs/FILES_DESIGN.md "D8. The RETRY phrase and the conflict-status class rule").
    /// <para>GR4 scopes the WHOLE discipline: it engages only "if the I/O operation is unsuccessful on the first
    /// attempt because of a file sharing conflict condition or a record operation conflict condition"
    /// (<see cref="IsConflict"/>). Success — and every other unsuccessful status, an OPEN's '35' included — is
    /// the statement's own answer and is returned untouched, un-retried.</para>
    /// <para>GR4a: no RETRY phrase, or an arithmetic-expression evaluating negative or zero, makes NO further
    /// attempt. GR1: n TIMES makes n further attempts after the initial failure. GR2: FOR n SECONDS clamps the
    /// timeout period to the implementor's maximum meaningful value, which WiseOwl COBOL defines as ZERO (A.1 item
    /// 166, docs/CONFORMANCE.md §7), so its period is zero-length and it likewise makes none. GR3: FOREVER attempts
    /// "until the input-output operation has been completed".</para>
    /// <para>⛔ WHO HOLDS THE LOCKED RESOURCE DECIDES WHETHER A LATER ATTEMPT CAN SUCCEED, and every
    /// attempt says (<see cref="RetryAttempt.HolderOutsideRunUnit"/>). A holder OUTSIDE the executing run unit —
    /// another run unit, or another process holding the host file — can let go while this statement waits, so a
    /// re-attempt against it waits <see cref="RetryInterval"/> first (A.1 item 165) and FOREVER keeps attempting
    /// until the operation completes. A holder INSIDE the run unit is one of its own file connectors, which cannot
    /// close a file or release a record while this statement executes: re-attempts against it are made back to back
    /// (waiting could only delay the same answer), and FOREVER makes one re-check and then stops, because that wait
    /// could never end — the deadlock <see cref="ExhaustionStatus"/> names (A.1 item 109). The loop does not assume
    /// no releaser exists, which would make FOREVER give up after one re-attempt on a file another run
    /// unit holds and releases moments later.</para>
    /// <para>Every landing goes through <see cref="ExhaustionStatus"/> — the status is a function of the
    /// conflict's own class, NEVER a literal at a call site.</para></summary>
    public static string RetryLoop(Func<RetryAttempt> attempt, FileRetryKind kind, long amount,
        FileConnector? waiter = null)
    {
        var a = attempt();
        if (!IsConflict(a.Status)) return a.Status;   // GR4 — success, or an unsuccessful status that is not a conflict
        if (kind == FileRetryKind.Times)
            // GR1 — n further attempts after the initial failure; a zero or negative n makes none (GR4a).
            for (long i = 0; i < amount && IsConflict(a.Status); i++) a = Reattempt(attempt, a, waiter);
        else if (kind == FileRetryKind.Forever)
            // GR3 — until the operation completes, for as long as the holder is one that can release.
            do a = Reattempt(attempt, a, waiter);
            while (IsConflict(a.Status) && a.HolderOutsideRunUnit);
        // The two arms with no `else` are deliberate, not forgotten: FileRetryKind.None makes no further
        // attempt by GR4a, and FileRetryKind.Seconds makes none because GR2 clamps its period to this
        // implementation's maximum meaningful value of ZERO (A.1 item 166) — a zero-length timeout period
        // during which no retry can be attempted. Seconds still RECEIVES its amount because that value is
        // GR4a's screen input, even though the clamp then makes it inert.
        return IsConflict(a.Status) ? ExhaustionStatus(a.Status, kind) : a.Status;
    }

    /// <summary>§2023:14.7.9.3 GR1's <i>"The implementor determines the interval between these attempts"</i> — WiseOwl
    /// COBOL's interval (Annex A.1 item 165, docs/CONFORMANCE.md §7): 100 milliseconds before a re-attempt against a
    /// holder outside the executing run unit, and none against a holder inside it. The same interval paces a
    /// FOREVER wait (GR3).</summary>
    public static readonly TimeSpan RetryInterval = TimeSpan.FromMilliseconds(100);

    /// <summary>The next attempt after <paramref name="previous"/> failed: it waits <see cref="RetryInterval"/> first
    /// only when the previous conflict's holder is outside the run unit, the one case a wait can change the
    /// answer.</summary>
    private static RetryAttempt Reattempt(Func<RetryAttempt> attempt, RetryAttempt previous, FileConnector? waiter)
    {
        if (previous.HolderOutsideRunUnit)
        {
            if (waiter is not null) waiter.WaitOutsideStatement(Pause);
            else Pause();
        }
        return attempt();
    }

    /// <summary>One RETRY interval — observed instead of slept when a test is watching.</summary>
    private static void Pause()
    {
        if (PauseObserver.Value is { } observe) observe(RetryInterval);
        else Thread.Sleep(RetryInterval);
    }

    /// <summary>Test seam: when set, a retry pause is REPORTED instead of performed, so a test asserts WHETHER the
    /// discipline waits without timing a real sleep (the pattern of <c>CobolTiming.SuspensionObserver</c>).
    /// An <see cref="AsyncLocal{T}"/>, so only the calling test's own flow observes.</summary>
    internal static readonly AsyncLocal<Action<TimeSpan>?> PauseObserver = new();

    /// <summary>True when <paramref name="status"/> is one of the two conditions §2023:14.7.9.3 GR4 names as the
    /// RETRY phrase's subject: a RECORD OPERATION conflict (§2023:9.1.13.8, first digit '5') or a FILE SHARING
    /// conflict (§2023:9.1.13.9, first digit '6'). The first digit IS the standard's own classification of these
    /// clauses (§2023:9.1.13.1, which maps '5' → EC-I-O-RECORD-OPERATION and '6' → EC-I-O-FILE-SHARING).</summary>
    private static bool IsConflict(string status) =>
        status.Length == 2 && (status[0] == '5' || status[0] == '6');

    /// <summary>The status an exhausted retry lands on. §2023:14.7.9.3 GR4a and that clause's closing paragraph give
    /// the SAME landing — "the appropriate value is placed in the I-O status associated with the file connector
    /// according to the rules for 9.1.13" — so the answer is the CONFLICT'S OWN status, with exactly one
    /// documented implementor exception.
    /// <para>⛔ THE EXCEPTION IS CLASS-SCOPED, and harmonizing the two classes breaks conformance in one
    /// direction or two green goldens in the other. §2023:9.1.13.9 (file sharing) defines exactly TWO values — '61'
    /// for OPEN and '62' for DELETE FILE — and NO deadlock value, so a file-sharing conflict has no landing but
    /// its own; §2023:14.9.10.4 GR15b is imperative there ("The value … is placed") where its record-conflict twin
    /// GR6b says only "A value". §2023:9.1.13.8 GR2's '52' is a RECORD-conflict value whose detection conditions
    /// the implementor defines (A.1 item 109, recorded in docs/CONFORMANCE.md §7): WiseOwl COBOL detects a deadlock
    /// exactly when a FOREVER retry waits on a record locked by another file connector (§2023:9.1.13.8 GR1), since
    /// that holder is inside the executing run unit and can never release while this statement runs, so GR3's
    /// "until the operation has been completed" would never terminate.</para>
    /// <para>Answering '52' for a FILE conflict would also raise the WRONG exception-name — §2023:9.1.13.1 maps the
    /// first digit — so a USE declarative or exception-checking PERFORM keyed on EC-I-O-FILE-SHARING would
    /// silently not fire.</para></summary>
    private static string ExhaustionStatus(string conflict, FileRetryKind kind) =>
        kind == FileRetryKind.Forever && conflict == FileStatusCode.RecordLocked
            ? FileStatusCode.Deadlock   // §2023:9.1.13.8 GR2 — the implementor-detected deadlock
            : conflict;                 // §2023:14.7.9.3 closing paragraph → §2023:9.1.13
}
