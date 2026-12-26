// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The RETRY phrase kind (ISO §2023:14.7.9).</summary>
[GeneratedCodeCallable]
public enum FileRetryKind
{
    /// <summary>No RETRY phrase — a single lock attempt (GR4a).</summary>
    None,
    /// <summary>RETRY n TIMES — the lock check is attempted n+1 times (GR1), each re-attempt against a holder outside
    /// the run unit after <c>RetryDiscipline.RetryInterval</c> (A.1 item 165); a zero or negative n makes no further
    /// attempt (GR4a).</summary>
    Times,
    /// <summary>RETRY FOR n SECONDS — attempts during a timeout period of n seconds (GR2; A.1 item 166), each after
    /// <c>RetryDiscipline.RetryInterval</c> and the last at the period's end, while the holder is outside the run unit. Against a
    /// holder inside it, which cannot release while the statement runs, one re-check. A zero or negative n makes no further
    /// attempt (GR4a). The conflict's OWN §2023:9.1.13 status stands when no attempt completes the operation. The amount
    /// passed with it is in milliseconds.</summary>
    Seconds,
    /// <summary>RETRY FOREVER — GR3: attempts until the operation completes, waiting between attempts while the
    /// holder is outside the run unit. A holder inside it — another file connector of this run unit — can never
    /// release while the statement runs, so there the conflict's own §2023:9.1.13 status stands, except that a wait on
    /// a record locked by another file connector is the deadlock §2023:9.1.13.8 GR2 defines and this implementation
    /// detects ('52'; A.1 item 109). See <c>RetryDiscipline.RetryLoop</c> and <c>ExhaustionStatus</c>.</summary>
    Forever,
}
