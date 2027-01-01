// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The last record of a sequential file that another writer left, as a connector sees it that is about to add records behind it outside a transaction. A writer that dies in a write can leave a part of a
/// record. Of a COMMIT that was decided, the entry step makes it whole (<see cref="PendingCommits.Enter"/>; §2023:9.1.18.3), and that comes before anything is added behind it. What nobody can make
/// whole is filled up in a file of records of one length: every record behind it would be read shifted otherwise. A line is ended by <see cref="LineJoin"/>.
/// </summary>
/// <param name="medium">The run unit's medium.</param>
/// <param name="hostPath">The physical file.</param>
/// <param name="form">What tells the records in the file apart, as the statement in progress has it.</param>
/// <param name="identity">That of the file the connector has open.</param>
internal sealed class LastRecord(IHostMedium medium, string hostPath, Func<RecordForm> form, PhysicalFileIdentity? identity) : IDisposable
{
    private readonly LogDirectory _logDirectory = new(Path.GetFullPath(hostPath));

    /// <summary>Whether a dead run unit may have left a part of a COMMIT at the end of the file. The end is held, so no living one is at it. That the last record is whole says nothing: the write can
    /// have ended between two.</summary>
    internal bool MayBeOfAnUnfinishedCommit() => _logDirectory.Exists() && !PendingCommits.IsQuiet(medium, _logDirectory.FullName, identity);

    /// <summary>End what dead run units left. The end is not held. Where that cannot be done now, records can be added all the same, but for those with a length word: behind a part of one they could not
    /// be found.</summary>
    internal void Finish()
    {
        if (PendingCommits.Enter(medium, hostPath) is not PendingCommit.None && form().Kind is RecordFormKind.Framed)
            throw PendingCommits.Unfinished(hostPath);
    }

    /// <summary>How many bytes the last record lacks, in a file of <paramref name="length"/> bytes whose records have one length.</summary>
    internal int LackingBehind(long length) => form().LackingBehind(length);

    /// <inheritdoc/>
    public void Dispose() => _logDirectory.Dispose();
}
