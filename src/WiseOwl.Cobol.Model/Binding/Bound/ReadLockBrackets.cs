// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The two INDEPENDENT lock brackets of a READ (ISO §2023:14.9.30.2, §2023:5.2.6.1), bound once and carried by
/// <see cref="BoundRead"/> and <see cref="BoundKeyedRead"/> alike: the §2023:14.9.30.4 GR7–GR12 lock rules are ALL-FORMATS rules.
/// <para><paramref name="Lock"/> is bracket 2, the retention phrase (WITH LOCK / WITH NO LOCK), or None; it is combined at run time with
/// the file's declared LOCK MODE (AUTOMATIC auto-locks on any READ). <paramref name="Retry"/> is the RETRY phrase of bracket 1
/// (§2023:14.7.9), carried to the runtime unchanged: the node holds the FORM and its arithmetic expression and never a status, because
/// §2023:14.9.30.4 GR9 delegates both halves of the answer to the one place that executes §2023:14.7.9.3, <c>RetryDiscipline.RetryLoop</c>.
/// <paramref name="AdvancingOnLock"/> is ADVANCING ON LOCK (GR22, Format 1 only, SR6): skip-scan locked records.
/// <paramref name="IgnoringLock"/> is IGNORING LOCK (GR12), bracket 1, INDEPENDENT of <paramref name="Lock"/>, so
/// <c>IGNORING LOCK WITH NO LOCK</c> sets both.</para></summary>
public sealed record ReadLockBrackets(FileRecordLock Lock, RetrySpec? Retry, bool AdvancingOnLock, bool IgnoringLock)
{
    /// <summary>No lock phrase written.</summary>
    public static ReadLockBrackets None { get; } = new(FileRecordLock.None, null, false, false);
}
