// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The last record of a sequential file that another writer left, as a connector sees it that is about to add records behind it outside a transaction. A writer that dies in a write can leave a part of a
/// record. Of a COMMIT that was decided, the entry step makes it whole (<see cref="PendingCommits.Enter"/>; §2023:9.1.18.3), and that comes before anything is added behind it. What nobody can make
/// whole is filled up in a file of records of one length: every record behind it would be read shifted otherwise. A line is ended by <see cref="LineJoin"/>. A part of a record with a length word is cut
/// off: no record behind it could be found.
/// </summary>
/// <param name="medium">The run unit's medium.</param>
/// <param name="hostPath">The physical file.</param>
/// <param name="form">What tells the records in the file apart, as the statement in progress has it.</param>
/// <param name="identity">That of the file the connector has open.</param>
/// <param name="records">What the connector knows of the end of the records.</param>
internal sealed class LastRecord(IHostMedium medium, string hostPath, Func<RecordForm> form, PhysicalFileIdentity? identity, EndOfTheRecords records) : IDisposable
{
    private readonly LogDirectory _logDirectory = new(Path.GetFullPath(hostPath));

    /// <summary>Whether a dead run unit may have left a part of a COMMIT at the end of the file. The end is held, so no living one is at it. That the last record is whole says nothing: the write can
    /// have ended between two.</summary>
    internal bool MayBeOfAnUnfinishedCommit() => _logDirectory.Exists() && !PendingCommits.IsQuiet(medium, _logDirectory.FullName, identity);

    /// <summary>End what dead run units left. The end is not held. Where that cannot be done now, records can be added all the same, but for those with a length word: behind a part of one they could not
    /// be found, and this part is not to be cut off, for the COMMIT may be decided.</summary>
    internal void Finish()
    {
        if (PendingCommits.Enter(medium, hostPath) is not PendingCommit.None && form().Kind is RecordFormKind.Framed)
            throw PendingCommits.Unfinished(hostPath);
    }

    /// <summary>How many bytes the last record lacks, in a file of <paramref name="length"/> bytes whose records have one length.</summary>
    internal int LackingBehind(long length) => form().LackingBehind(length);

    /// <summary>Where the last whole record of the file ends, which has <paramref name="length"/> bytes (<see cref="EndOfTheRecords.Of"/>). It is read through <paramref name="writer"/>, the connector's
    /// handle, or one beside it where that only writes. Where the file cannot be read, or has no name any more, nobody can tell, and the end of the file is the answer.</summary>
    internal long EndBehind(FileStream writer, long length)
    {
        if (form() is not { Kind: RecordFormKind.Framed } framed) return length;
        if (writer.CanRead) return records.Of(EndOfTheRecords.Places(writer), length, framed);
        try
        {
            using var file = medium.OpenAuxiliary(hostPath, FileMode.Open, FileAccess.Read);
            return HostFile.IdentityOf(file.SafeFileHandle) == identity ? records.Of(EndOfTheRecords.Places(file), length, framed) : length;
        }
        catch (Exception e) when (e is UnauthorizedAccessException or FileNotFoundException or DirectoryNotFoundException) { return length; }
    }

    /// <summary>Cut the unfinished record off that <paramref name="writer"/>'s file has behind <paramref name="end"/>, and return where the file ends then (<see cref="EndOfTheRecords.Cut"/>). The end of
    /// the file is held.</summary>
    internal long CutBehind(FileStream writer, long end) => EndOfTheRecords.Cut(writer, end, length => EndBehind(writer, length), hostPath, () => writer.Flush(flushToDisk: true));

    /// <summary>The connector has added whole records, which end the file at <paramref name="end"/>.</summary>
    internal void IsAt(long end) => records.Is(end, end);

    /// <inheritdoc/>
    public void Dispose() => _logDirectory.Dispose();
}
