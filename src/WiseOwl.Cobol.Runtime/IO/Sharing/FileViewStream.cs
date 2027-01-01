// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// A plain file as one connector sees it, over the connector's own handle: the bytes the file has and, for a connector under commit control, what the run unit's transaction has done to them
/// (<see cref="FileChanges"/>). The transaction's rewritten bytes stand in their places, and the records it added follow the last record of the file, behind what ends its last line
/// (<see cref="LineEndRule"/>). Where the content is replaced the file has no bytes of its own. A connector that is not under commit control sees the file alone.
/// <para>Another run unit may add records to the file while the transaction stands. The view has them until it is read past the end of the file; from then on the file keeps the length it had in
/// this view (<see cref="Edge"/>), so that no record moves under a reader, until the COMMIT or ROLLBACK.</para>
/// <para>A read of a file that another run unit may write sees no write in part, and none of a COMMIT whose run unit died in the middle: it holds
/// <see cref="HostRegionLocks.AppendByte"/> shared, and asks first whether a transaction has left anything beside the file (<see cref="PendingCommits"/>).</para>
/// </summary>
internal sealed class FileViewStream : Stream
{
    private readonly IHostMedium _medium;
    private readonly RunUnitChanges? _runUnit;
    private readonly string _hostPath, _fullPath;
    private readonly bool _ownsFile;
    private readonly bool _admitsAnotherWriter;

    /// <summary>The directory in which a transaction on the file leaves its log.</summary>
    private readonly LogDirectory? _logDirectory;

    private readonly PhysicalFileIdentity? _identity;

    private readonly RegionLocks? _end;
    private long _position;

    /// <summary>Where the file ends in this view and the added records begin, once the view was read past it.</summary>
    /// <param name="Of">The changes it belongs to.</param>
    /// <param name="Length">The length of the file then, without an unfinished record that the COMMIT cuts off.</param>
    /// <param name="LineEnd">What ends its last record, where that is not whole.</param>
    internal sealed record Edge(FileChanges Of, long Length, byte[] LineEnd)
    {
        /// <summary>The place of the first added record.</summary>
        internal long First => Length + LineEnd.Length;
    }

    private Edge? _edge;

    /// <summary>The view of <paramref name="file"/>.</summary>
    /// <param name="file">The connector's handle.</param>
    /// <param name="hostPath">The physical file's path as the connector has it.</param>
    /// <param name="runUnit">The run unit's changes, for a connector under commit control; null for any other.</param>
    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="admitsAnotherWriter">Whether another run unit may write the file while the handle is open.</param>
    /// <param name="ownsFile">Whether the handle ends with the view.</param>
    internal FileViewStream(FileStream file, string hostPath, RunUnitChanges? runUnit, IHostMedium medium, bool admitsAnotherWriter, bool ownsFile)
    {
        (File, _hostPath, _runUnit, _medium, _ownsFile) = (file, hostPath, runUnit, medium, ownsFile);
        _fullPath = Path.GetFullPath(hostPath);
        _admitsAnotherWriter = admitsAnotherWriter && file.CanSeek;
        if (!_admitsAnotherWriter) return;
        _logDirectory = new LogDirectory(_fullPath);
        _identity = HostFile.IdentityOf(file.SafeFileHandle);
        _end = HostRegionLocks.OpenTheEnd(file, writable: false);
    }

    /// <summary>What tells that the content the view reads is gone; null when there is nothing to ask, or the first look at the file is still to come.</summary>
    private ReplacementNote? _replacement;
    private bool _hasLooked;

    /// <summary>Read from now on whatever content the file has. The connector's places in the content before mean nothing in it.</summary>
    internal void TakeTheContentAsItIs()
    {
        _replacement?.Dispose();
        _replacement = null;   // an open file meets one replacement at most
        Changes?.DropTheRewritesOfReplacedContent();
        _edge = null;
    }

    /// <summary>Go on where <paramref name="before"/>, the view that the connector had of the same handle, stood.</summary>
    internal void GoOnFrom(FileViewStream before) =>
        (_replacement, _hasLooked, before._replacement) = (before._replacement, before._hasLooked, null);

    /// <summary>Whether another run unit's COMMIT has replaced the content the view read. For the caller who holds <see cref="HostRegionLocks.AppendByte"/>, as the COMMIT does while it replaces it.</summary>
    private bool IsOfReplacedContent()
    {
        if (!_hasLooked)
        {
            _hasLooked = true;
            if (LogDirectoryExists()) _replacement = ReplacementNote.Find(_medium, _logDirectory!.FullName, _runUnit?.Id);
        }
        return _replacement is { IsTold: true };
    }

    /// <summary>The connector's handle.</summary>
    internal FileStream File { get; }

    /// <summary>What ends the last line of the file before the first record added to it; null for a file without lines. The connector's, told before it adds one.</summary>
    internal LineEndRule? LineEnd { get; set; }

    /// <summary>How the connector's records lie in the file: told before it changes one.</summary>
    internal RecordForm Form { get; set; }

    /// <summary>Where in the file the line ends that this connector left open at the last COMMIT; null when it left none.</summary>
    internal long? OpenLineEnd { get; set; }

    /// <summary>The changes that the view has: none once a COMMIT has brought them into the file.</summary>
    private FileChanges? Changes => _runUnit?.OfFull(_fullPath) is { AppendedAt: null } changes ? changes : null;

    private Edge? EdgeOf(FileChanges changes) => ReferenceEquals(_edge?.Of, changes) ? _edge : null;

    // ── Reading ──

    /// <inheritdoc/>
    public override int Read(Span<byte> into)
    {
        if (into.IsEmpty) return 0;
        int read = ReadAt(_position, into);
        _position += read;
        return read;
    }

    private int ReadAt(long position, Span<byte> into)
    {
        if (Changes is not { } changes) return ReadFile(position, into);
        while (true)
        {
            var edge = EdgeOf(changes);
            if (changes.Changes.Replaced is null && (edge is null || position < edge.Length))
            {
                var part = edge is null ? into : into[..(int)Math.Min(into.Length, edge.Length - position)];
                int read = ReadFile(position, part);
                changes.Changes.Overlay(position, part[..read]);
                if (read > 0 && edge is null && changes.Changes.AppendedCount > 0 && Form.Kind is RecordFormKind.Framed && position + read >= File.Length && LookForTheEdge(changes) is var whole
                    && position + read > whole.Length)
                {
                    _edge = whole;   // the unfinished record there is none, and the added ones follow where it begins
                    read = (int)Math.Max(0, whole.Length - position);
                    if (read == 0) continue;
                }
                if (read > 0) return read;
                if (edge is not null) throw new EndOfStreamException($"'{_hostPath}' has become shorter than the records read from it");
            }
            if (changes.Changes.AppendedCount == 0) return 0;
            if (edge is null)
            {
                edge = LookForTheEdge(changes);
                if (position < edge.Length) continue;   // records have come since the file had no more
                _edge = edge;
            }
            long behind = position - edge.Length;
            if (behind >= edge.LineEnd.Length) return changes.Changes.ReadAppended(behind - edge.LineEnd.Length, into);
            var lineEnd = edge.LineEnd.AsSpan((int)behind);
            if (lineEnd.Length > into.Length) lineEnd = lineEnd[..into.Length];
            lineEnd.CopyTo(into);
            return lineEnd.Length;
        }
    }

    /// <summary>The bytes of the file itself.</summary>
    private int ReadFile(long position, Span<byte> into)
    {
        if (!File.CanSeek) return File.Read(into);
        using var held = HoldTheEndOfWholeContent();
        if (IsOfReplacedContent()) throw new ContentReplacedException(_hostPath);
        File.Position = position;
        return File.Read(into);
    }

    /// <summary>Nobody is in the middle of adding records or of a COMMIT until the answer is disposed, and no COMMIT on the file is unfinished (§2023:9.1.18.3).</summary>
    private EndHeld HoldTheEndOfWholeContent()
    {
        if (_holdsOfTheEnd > 0) return HoldTheEnd();   // asked when the outer one was taken
        for (bool hasEntered = false; ; hasEntered = true)
        {
            var held = HoldTheEnd();
            if (!_admitsAnotherWriter || hasEntered || !LogDirectoryExists() || PendingCommits.IsQuiet(_medium, _logDirectory!.FullName, _identity)) return held;
            held.Dispose();
            if (PendingCommits.Enter(_medium, _hostPath) is not PendingCommit.None) throw PendingCommits.Unfinished(_hostPath);
        }
    }

    private bool LogDirectoryExists() => _logDirectory is not null && _logDirectory.Exists();

    /// <summary>A record is read until the answer is disposed: no COMMIT of another run unit comes between two parts of it, so the READ gives it as it was before the COMMIT or as it is after it.</summary>
    internal EndHeld HoldForARecord() => _admitsAnotherWriter && File.CanSeek ? HoldTheEndOfWholeContent() : default;

    private int _holdsOfTheEnd;

    /// <summary>Nobody is in the middle of adding records until the answer is disposed. Where the byte cannot be had the file is read all the same. Holds nest.</summary>
    private EndHeld HoldTheEnd()
    {
        if (_end is null) return default;
        if (_holdsOfTheEnd == 0 && HostRegionLocks.HoldTheEnd(_end, () => _end.Hold(HostRegionLocks.AppendByte, exclusive: false, wait: false)) is not RegionLockResult.Ok) return default;
        _holdsOfTheEnd++;
        return new(this);
    }

    /// <summary>A hold of the end of the file, or none.</summary>
    internal readonly struct EndHeld(FileViewStream? view) : IDisposable
    {
        /// <summary>Whether it is held: no program is in the middle of a write there.</summary>
        internal bool IsHeld => view is not null;

        public void Dispose()
        {
            if (view is not null && --view._holdsOfTheEnd == 0) view._end!.Release(HostRegionLocks.AppendByte);
        }
    }

    private Edge LookForTheEdge(FileChanges changes)
    {
        if (changes.Changes.Replaced is not null) return new(changes, 0, []);
        using var held = HoldTheEnd();
        long length = EndOfTheLastRecord();
        return new(changes, length, Form.LackingBehind(length) is > 0 and var lacking ? new byte[lacking] : changes.Changes.LineEnd is { } rule ? rule.OwedBehind(File, length).ToArray() : []);
    }

    private readonly EndOfTheRecords _records = new();

    /// <summary>Where the file ends for the records behind it: an unfinished one at the end is none (<see cref="EndOfTheRecords"/>). Of a damaged file the end is the file's: the READ that meets the
    /// damage says so, and the COMMIT. The end is held.</summary>
    private long EndOfTheLastRecord()
    {
        long length = File.Length;
        try { return _records.Of(EndOfTheRecords.Places(File), length, Form); }
        catch (TornRecordException) { return length; }
    }

    // ── What the connector asks ──

    /// <summary>The identity of the record at <paramref name="position"/>, which the next READ would make available, when it is one that the transaction added, and null for a record of the file. The
    /// view is then read past the end of the file, so the READ gives that record whatever others add meanwhile.</summary>
    internal string? NextAdded(long position)
    {
        if (Changes is not { } changes || changes.Changes.AppendedCount == 0) return null;
        if (EdgeOf(changes) is null && LookForTheEdge(changes) is var edge && position >= edge.Length) _edge = edge;
        return AddedAt(position);
    }

    /// <summary>The identity of the record that the view was read from <paramref name="position"/> for, when it is one that the transaction added, and null otherwise. It is the record's place among the
    /// added ones, which every connector of the run unit sees alike: one that stands behind records which others have added meanwhile too. No number of a record in the file looks like it.</summary>
    internal string? AddedAt(long position) =>
        Changes is { } changes && EdgeOf(changes) is { } edge && position >= edge.Length
            ? string.Create(CultureInfo.InvariantCulture, $"{AddedMark}{changes.Changes.Contents}.{Math.Max(0, position - edge.First)}") : null;

    /// <summary>What the identity of an added record begins with.</summary>
    internal const char AddedMark = '+';

    /// <summary>The COMMIT or ROLLBACK is over: the view has the file alone. The edge it had, null when it was not read past the end of the file.</summary>
    internal Edge? Settle()
    {
        var edge = _edge;
        _edge = null;   // new content of its own is what the view has read already
        return edge;
    }

    /// <summary>Whether the last record that the transaction added was added through this view.</summary>
    internal bool AddedLast => Changes is { } changes && ReferenceEquals(changes.LastAppender, this);

    /// <summary>Whether the transaction has added a record.</summary>
    internal bool HasAdded => Changes is { Changes.AppendedCount: > 0 };

    // ── Changing ──

    /// <summary>The changes of the transaction, begun when there are none.</summary>
    private FileChanges Begin()
    {
        var changes = Changes ?? _runUnit!.Begin(_hostPath, HostFile.IdentityOf(File.SafeFileHandle));
        changes.Log.Form(Form);
        changes.AdmitsAnotherWriter |= _admitsAnotherWriter;
        return changes;
    }

    /// <summary>The OPEN that made the handle replaces what the file holds.</summary>
    internal void NoteReplaced()
    {
        bool isNew = Changes is null;
        var changes = Begin();
        try
        {
            if (File.Length > 0) changes.NoteTheReplacement(_runUnit!.Id);
        }
        catch when (isNew)
        {
            changes.RemoveTheNote();
            _runUnit!.End(changes);
            throw;
        }
        using var held = HoldTheEnd();
        changes.Log.Replaced(new(EndOfTheLastRecord()));
    }

    /// <summary>Add <paramref name="record"/> behind the last record. Of a connector under commit control: the file gets it at the COMMIT.</summary>
    public override void Write(ReadOnlySpan<byte> record)
    {
        if (!File.CanSeek)   // a device, which no COMMIT control covers (§2023:9.1.18.2: "any type of file on a mass storage device")
        {
            File.Write(record);
            return;
        }
        var changes = Begin();
        if (changes.Changes.AppendedCount == 0 && LineEnd is { } rule)
        {
            // The line this connector left open is the file's last, or a record of another program has followed it and ended it. That is known at the COMMIT. A line end that this
            // record begins with is therefore the rule's to write or not; a record that goes on in the line does so only where the line is still the last.
            if (OpenLineEnd is { } open)
            {
                if (record.StartsWith(rule.Delimiter)) record = record[rule.Delimiter.Length..];
                else rule = rule with { ContinuedLineEnd = open };
            }
            changes.Log.LineEnd(rule);
        }
        changes.Log.Appended(record);
        changes.LastAppender = this;
    }

    /// <summary>Replace the bytes at <paramref name="position"/> by the as many of <paramref name="record"/>, which are those of the file's record <paramref name="ordinal"/>.</summary>
    /// <returns>False, and nothing is written, when a COMMIT of another run unit has replaced the content that the record was read from.</returns>
    internal bool Rewrite(long position, long ordinal, ReadOnlySpan<byte> record)
    {
        if (_replacement is null)
        {
            RewriteTheContent(position, ordinal, record);
            return true;
        }
        using var held = HoldTheEndOfWholeContent();   // no COMMIT comes between the question and the write
        if (IsOfReplacedContent()) return false;
        if (_runUnit is not null) Begin().RewritesContentThatAnotherReplaces(_runUnit.Id);
        RewriteTheContent(position, ordinal, record);
        return true;
    }

    private void RewriteTheContent(long position, long ordinal, ReadOnlySpan<byte> record)
    {
        if (_runUnit is null || !File.CanSeek)
        {
            File.Position = position;
            File.Write(record);
            File.Flush();   // §2023:14.9.35.4 GR4: released to the operating environment
            return;
        }
        var changes = Begin();
        long fileEnd = changes.Changes.Replaced is not null ? 0 : EdgeOf(changes)?.Length ?? File.Length;
        int inFile = (int)Math.Clamp(fileEnd - position, 0, record.Length);
        if (inFile > 0) RewriteInFile(changes, position, ordinal, record[..inFile]);
        if (inFile == record.Length) return;
        var edge = EdgeOf(changes) ?? throw new InvalidOperationException("a record that was not read is rewritten");
        RewriteAdded(changes, position + inFile - edge.First, record[inFile..]);
    }

    /// <summary>What the log keeps are whole places, no two of which overlap, so one that a record of another description has rewritten is taken into this one.</summary>
    private void RewriteInFile(FileChanges changes, long position, long ordinal, ReadOnlySpan<byte> record)
    {
        long from = position, to = position + record.Length;
        foreach (var earlier in changes.Changes.RewritesIn(from, to)) (from, to) = (Math.Min(from, earlier.Offset), Math.Max(to, earlier.End));
        byte[] before = new byte[to - from];
        File.Position = from;
        File.ReadExactly(before);
        byte[] after = [.. before];
        changes.Changes.Overlay(from, after);
        record.CopyTo(after.AsSpan((int)(position - from)));
        changes.Log.Rewritten(from, ordinal, before, after);
    }

    private static void RewriteAdded(FileChanges changes, long offset, ReadOnlySpan<byte> record)
    {
        while (!record.IsEmpty)
        {
            int number = changes.Changes.AppendedRecordAt(offset);
            var (start, length) = changes.Changes.AppendedExtent(number);
            byte[] unit = changes.Changes.AppendedBytes(number);
            int taken = (int)Math.Min(record.Length, start + length - offset);
            record[..taken].CopyTo(unit.AsSpan((int)(offset - start)));
            changes.Log.AppendedAgain(number, unit);
            offset += taken;
            record = record[taken..];
        }
    }

    // ── Stream ──

    /// <inheritdoc/>
    public override long Length
    {
        get
        {
            if (Changes is not { } changes) return File.Length;
            if (changes.Changes.AppendedCount == 0) return changes.Changes.Replaced is null ? File.Length : 0;
            return (EdgeOf(changes) ?? LookForTheEdge(changes)).First + changes.Changes.AppendedLength;
        }
    }

    /// <inheritdoc/>
    public override long Position { get => _position; set => _position = value; }

    /// <inheritdoc/>
    public override long Seek(long offset, SeekOrigin origin) => _position = offset + origin switch
    {
        SeekOrigin.Begin => 0,
        SeekOrigin.Current => _position,
        _ => Length,
    };

    /// <inheritdoc/>
    public override bool CanRead => File.CanRead;
    /// <inheritdoc/>
    public override bool CanSeek => File.CanSeek;
    /// <inheritdoc/>
    public override bool CanWrite => File.CanWrite;
    /// <inheritdoc/>
    public override int Read(byte[] buffer, int offset, int count) => Read(buffer.AsSpan(offset, count));
    /// <inheritdoc/>
    public override void Write(byte[] buffer, int offset, int count) => Write(buffer.AsSpan(offset, count));
    /// <inheritdoc/>
    public override void SetLength(long value) => throw new NotSupportedException();
    /// <inheritdoc/>
    public override void Flush() { }

    /// <inheritdoc/>
    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            _end?.Dispose();
            _replacement?.Dispose();
            _logDirectory?.Dispose();
            if (_ownsFile) File.Dispose();
        }
        base.Dispose(disposing);
    }
}
