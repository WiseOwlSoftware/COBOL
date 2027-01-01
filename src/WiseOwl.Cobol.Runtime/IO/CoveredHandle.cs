// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The host handle of a sequential connector under commit control, and whose it is: one value (<c>SequentialConnector._covered</c>, null when the connector has nothing of the file), so that a
/// handle that is kept is there, and one that is not there is not kept.
/// <code>
///   null             OPEN takes a handle                     Open
///   Open             CLOSE                                   Kept
///   Kept             OPEN in the same share mode             Open, the same handle
///   Kept             a question or an OPEN it would refuse   GivenBack
///   GivenBack        OPEN takes a handle of its own          Open
///   GivenBack        the question is answered                Kept, taken again; or null, the file being removed
///   Open             the OPEN is unsuccessful                what it was before
///   Kept, GivenBack  COMMIT, ROLLBACK, the run unit's end    null
/// </code>
/// </summary>
internal closed record CoveredHandle
{
    /// <summary>The handle of the open connector, or of the OPEN in progress.</summary>
    /// <param name="File">The handle.</param>
    /// <param name="Share">The share mode it was taken with.</param>
    /// <param name="Before">What the connector had before the OPEN in progress; null when the OPEN has ended.</param>
    internal sealed record Open(FileStream File, FileShare Share, CoveredHandle? Before) : CoveredHandle;

    /// <summary>The closed connector's: §2023:14.9.6.4 GR9 keeps the file lock, which the handle's share mode is a part of, and the record locks until the COMMIT (§2023:14.9.7.4 GR4) or the
    /// ROLLBACK (§2023:9.1.15).</summary>
    /// <param name="File">The handle.</param>
    /// <param name="Share">The share mode it was taken with.</param>
    /// <param name="FileLock">The Table 19 file lock that the CLOSE kept.</param>
    internal sealed record Kept(FileStream File, FileShare Share, KeptFileLockSlot FileLock) : CoveredHandle;

    /// <summary>A kept handle that was given back, because its own share mode would refuse a question or the OPEN in progress, and how to take it again. It stays this when the host refuses that
    /// (another program has the file by then): the file lock and the record locks are the connector's still.</summary>
    /// <param name="Access">The access it had.</param>
    /// <param name="Share">The share mode it had.</param>
    /// <param name="FileLock">The Table 19 file lock that the CLOSE kept.</param>
    /// <param name="RecordLocks">The record locks that were published through the handle.</param>
    internal sealed record GivenBack(FileAccess Access, FileShare Share, KeptFileLockSlot FileLock, IReadOnlyList<string> RecordLocks) : CoveredHandle;
}
