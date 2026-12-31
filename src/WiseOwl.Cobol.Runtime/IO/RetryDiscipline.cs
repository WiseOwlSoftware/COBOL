// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The RETRY phrase (ISO §2023:14.7.9), executed in one place for every statement that can meet a file sharing or
/// record operation conflict: how many further attempts the phrase makes, when a wait lies between them, and the I-O status
/// an exhausted retry leaves.</summary>
internal static class RetryDiscipline
{
    /// <summary>Evaluate <paramref name="attempt"/> under the RETRY discipline (ISO §2023:14.7.9.3).
    /// <para>GR4 scopes the whole discipline: it engages only "if the I/O operation is unsuccessful on the first
    /// attempt because of a file sharing conflict condition or a record operation conflict condition"
    /// (<see cref="IsConflict"/>). Success (and every other unsuccessful status, an OPEN's '35' included) is
    /// the statement's own answer and is returned untouched, un-retried.</para>
    /// <para>GR4a: no RETRY phrase, or an arithmetic-expression evaluating negative or zero, makes no further
    /// attempt. GR1: n TIMES makes n further attempts after the initial failure. GR2: FOR n SECONDS makes attempts during a
    /// timeout period of <paramref name="amount"/> milliseconds, the last of them at its end (A.1 item 166). GR3: FOREVER
    /// attempts "until the input-output operation has been completed".</para>
    /// <para>Who holds the locked resource decides whether a later attempt can succeed, and every
    /// attempt says (<see cref="RetryAttempt.HolderOutsideRunUnit"/>). A holder outside the executing run unit
    /// (another run unit, or another process holding the host file) can let go while this statement waits, so a
    /// re-attempt against it waits <see cref="RetryInterval"/> first (A.1 item 165), whichever form asks for it. A holder
    /// INSIDE the run unit is one of its own file connectors, which cannot close a file or release a record while this
    /// statement executes, so nothing waits for it: n TIMES makes its attempts back to back, and the two forms that wait,
    /// SECONDS and FOREVER, make one re-check and stop. For FOREVER that is the deadlock <see cref="ExhaustionStatus"/>
    /// names (A.1 item 109).</para>
    /// <para>Every landing goes through <see cref="ExhaustionStatus"/>: the status is a function of the
    /// conflict's own class, never a literal at a call site.</para></summary>
    /// <param name="attempt">One attempt at the operation.</param>
    /// <param name="kind">The form of the RETRY phrase.</param>
    /// <param name="amount">The number of further attempts (TIMES) or the timeout period in milliseconds (SECONDS); not read
    /// for the other two.</param>
    /// <param name="waiter">The connector whose store statement a wait lets go of, or null when there is none.</param>
    public static string RetryLoop(Func<RetryAttempt> attempt, FileRetryKind kind, long amount,
        FileConnector? waiter = null)
    {
        var a = attempt();
        if (!IsConflict(a.Status)) return a.Status;   // GR4: success, or an unsuccessful status that is not a conflict
        var clock = new WaitClock();
        for (long made = 0; IsConflict(a.Status) && AnotherIsDue(kind, amount, made, a.HolderOutsideRunUnit, clock); made++)
        {
            if (a.HolderOutsideRunUnit)
            {
                TimeSpan interval = kind == FileRetryKind.Seconds ? clock.IntervalWithin(PeriodOf(amount)) : RetryInterval;
                if (waiter is not null)
                    waiter.WaitOutsideStatement(() =>
                    {
                        waiter.Transactions.SendUnsent();   // the holder may itself be waiting for these records
                        clock.Pause(interval);
                    });
                else clock.Pause(interval);
            }
            a = attempt();
        }
        return IsConflict(a.Status) ? ExhaustionStatus(a.Status, kind) : a.Status;
    }

    /// <summary>Whether the RETRY phrase asks for a further attempt after <paramref name="made"/> of them and a conflict whose holder
    /// is <paramref name="outside"/> the run unit or inside it.</summary>
    private static bool AnotherIsDue(FileRetryKind kind, long amount, long made, bool outside, WaitClock clock) => kind switch
    {
        FileRetryKind.Times => made < amount,                                                                 // GR1; GR4a
        FileRetryKind.Seconds => amount > 0 && (outside ? clock.Elapsed < PeriodOf(amount) : made == 0),      // GR2; GR4a
        FileRetryKind.Forever => outside || made == 0,                                                        // GR3
        FileRetryKind.None => false,                                                                          // GR4a
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "a form of the RETRY phrase"),
    };

    /// <summary>The timeout period of a SECONDS amount, which arrives in milliseconds: §2023:14.7.9.3 GR2's temporary has three
    /// fraction digits (A.1 item 166).</summary>
    private static TimeSpan PeriodOf(long amount) => TimeSpan.FromMilliseconds(amount);

    /// <summary>§2023:14.7.9.3 GR1's <i>"The implementor determines the interval between these attempts"</i>: Wise Owl
    /// COBOL's interval (Annex A.1 item 165, docs/conformance/7): 100 milliseconds before a re-attempt against a
    /// holder outside the executing run unit, and none against a holder inside it. The same interval paces the attempts of
    /// a timeout period (GR2, A.1 item 166) and of a FOREVER wait (GR3).</summary>
    public static readonly TimeSpan RetryInterval = TimeSpan.FromMilliseconds(100);

    /// <summary>The time since a statement met its conflict, and the waits between its attempts. While a test observes the
    /// waits (<see cref="PauseObserver"/>) none is performed, and the elapsed time is the sum of those reported.</summary>
    private sealed class WaitClock
    {
        private readonly long _start = Stopwatch.GetTimestamp();
        private TimeSpan _reported;

        /// <summary>The time since the conflict, on a clock no change of the date moves.</summary>
        public TimeSpan Elapsed => PauseObserver.Value is null ? Stopwatch.GetElapsedTime(_start) : _reported;

        /// <summary>The wait before the next attempt within <paramref name="period"/>: one interval, or what is left of the period in
        /// whole milliseconds, so the last attempt is made at its end.</summary>
        public TimeSpan IntervalWithin(TimeSpan period)
        {
            double left = Math.Ceiling((period - Elapsed).TotalMilliseconds);
            return TimeSpan.FromMilliseconds(Math.Clamp(left, 0, RetryInterval.TotalMilliseconds));
        }

        /// <summary>One wait, observed instead of slept when a test is watching.</summary>
        public void Pause(TimeSpan interval)
        {
            if (PauseObserver.Value is not { } observe) { Thread.Sleep(interval); return; }
            _reported += interval;
            observe(interval);
        }
    }

    /// <summary>Test seam: when set, a retry pause is reported instead of performed, so a test asserts whether the
    /// discipline waits, and for how long, without timing a real sleep (the pattern of <c>CobolTiming.SuspensionObserver</c>).
    /// An <see cref="AsyncLocal{T}"/>, so only the calling test's own flow observes.</summary>
    internal static readonly AsyncLocal<Action<TimeSpan>?> PauseObserver = new();

    /// <summary>True when <paramref name="status"/> is one of the two conditions §2023:14.7.9.3 GR4 names as the
    /// RETRY phrase's subject: a record operation conflict (§2023:9.1.13.8, first digit '5') or a FILE SHARING
    /// conflict (§2023:9.1.13.9, first digit '6'). The first digit is the standard's own classification of these
    /// clauses (§2023:9.1.13.1, which maps '5' → EC-I-O-RECORD-OPERATION and '6' → EC-I-O-FILE-SHARING).</summary>
    private static bool IsConflict(string status) =>
        status.Length == 2 && (status[0] == '5' || status[0] == '6');

    /// <summary>The status an exhausted retry lands on. §2023:14.7.9.3 GR4a and that clause's closing paragraph give
    /// the same landing ("the appropriate value is placed in the I-O status associated with the file connector
    /// according to the rules for 9.1.13") so the answer is the conflict's own status, with exactly one
    /// documented implementor exception.
    /// <para>The exception applies to one class only: treating file sharing conflicts and record conflicts alike
    /// would be wrong for one of them. §2023:9.1.13.9 (file sharing) defines exactly two values, '61'
    /// for OPEN and '62' for DELETE FILE, and no deadlock value, so a file-sharing conflict has no landing but
    /// its own; §2023:14.9.10.4 GR15b is imperative there ("The value … is placed") where its record-conflict twin
    /// GR6b says only "A value". §2023:9.1.13.8 GR2's '52' is a RECORD-conflict value whose detection conditions
    /// the implementor defines (A.1 item 109, recorded in docs/conformance/7): Wise Owl COBOL detects a deadlock
    /// exactly when a FOREVER retry waits on a record locked by another file connector (§2023:9.1.13.8 GR1), since
    /// that holder is inside the executing run unit and can never release while this statement runs, so GR3's
    /// "until the operation has been completed" would never terminate.</para>
    /// <para>Answering '52' for a FILE conflict would also raise the wrong exception-name, §2023:9.1.13.1 maps the
    /// first digit, so a USE declarative or exception-checking PERFORM keyed on EC-I-O-FILE-SHARING would
    /// silently not fire.</para></summary>
    private static string ExhaustionStatus(string conflict, FileRetryKind kind) =>
        kind == FileRetryKind.Forever && conflict == FileStatusCode.RecordLocked
            ? FileStatusCode.Deadlock   // §2023:9.1.13.8 GR2: the implementor-detected deadlock
            : conflict;                 // §2023:14.7.9.3 closing paragraph → §2023:9.1.13
}
