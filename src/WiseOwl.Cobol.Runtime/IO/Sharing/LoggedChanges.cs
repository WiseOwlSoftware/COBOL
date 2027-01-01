// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The bytes of changes, wherever they are: in the run unit's memory (<see cref="ChangeBuffer"/>), or in a log (<see cref="TransactionLog"/>).</summary>
internal interface ITransactionLogBytes
{
    /// <summary>Fill <paramref name="into"/> from byte <paramref name="position"/> on.</summary>
    void Read(long position, Span<byte> into);
}

/// <summary>The file a transaction created, or removes. The identity is null where the host does not tell it.</summary>
internal sealed record LoggedFile(PhysicalFileIdentity? Identity)
{
    /// <summary>The symbolic link by which a DELETE FILE came to the file: the link is removed, and the file stays. Null when the file itself is removed.</summary>
    internal LoggedLink? Link { get; init; }
}

/// <summary>A symbolic link that a transaction removes.</summary>
/// <param name="Path">Its absolute path, whose directories are no links.</param>
/// <param name="Identity">The identity of the link itself; null where the host does not tell it.</param>
internal sealed record LoggedLink(string Path, PhysicalFileIdentity? Identity);

/// <summary>The file that takes the place of the one the transaction removes: a relative or indexed one, complete, which waits for the COMMIT in the log's directory.</summary>
/// <param name="Name">Its name there (<see cref="TransactionLogFormat.NewFileName"/>).</param>
/// <param name="Identity">Its identity, by which the COMMIT is known to be carried out; null where the host does not tell it.</param>
internal sealed record LoggedNewFile(string Name, PhysicalFileIdentity? Identity);

/// <summary>An OPEN OUTPUT of the transaction has replaced the content of the file: how much that was.</summary>
/// <param name="Length">The length of the file at the OPEN. What came behind that since, other programs have appended, and it is not replaced.</param>
internal sealed record LoggedReplacement(long Length);

/// <summary>A place in the file that a transaction rewrote: <paramref name="Length"/> bytes at <paramref name="Offset"/>. The bytes the file holds there are kept at
/// <paramref name="At"/>, and the ones that replace them behind those. <paramref name="Ordinal"/> is the number of the record in the file, from 1, by which it is locked
/// (<see cref="HostRegionLocks.RecordLockByte"/>).</summary>
internal readonly record struct LoggedRewrite(long Offset, long Ordinal, long At, int Length)
{
    internal long End => Offset + Length;
    internal long BeforeAt => At;
    internal long AfterAt => At + Length;
}

/// <summary>Where the appended records go, or went: the <paramref name="Length"/> bytes at <paramref name="Offset"/> are
/// <paramref name="Lead"/> and then the records.</summary>
/// <param name="Offset">The length the file had.</param>
/// <param name="Length">The bytes of the lead and of all records.</param>
/// <param name="Random">What marks the space as this transaction's (<see cref="LoggedSpace.RandomBytes"/>).</param>
/// <param name="Lead">What ends the line the file ended in; empty when it ended in none.</param>
/// <param name="IsMade">A <see cref="TransactionLogFormat.Unit.SpaceMade"/> follows it, and nothing says since that it was given back.</param>
/// <param name="IsGivenBack">A <see cref="TransactionLogFormat.Unit.SpaceGivenBack"/> follows it, and nothing says since that it is there (the cut can be refused, and then the space stays).</param>
/// <param name="IsGone">A <see cref="TransactionLogFormat.Unit.SpaceIsGone"/> follows that: the medium has the cut.</param>
internal sealed record LoggedSpace(long Offset, long Length, byte[] Random, byte[] Lead, bool IsMade = false, bool IsGivenBack = false, bool IsGone = false)
{
    /// <summary>A WIRE VALUE: how many random bytes a space has.</summary>
    internal const int RandomBytes = 16;

    internal long End => Offset + Length;
}

/// <summary>Records that others put into the file at <paramref name="Offset"/>: <paramref name="Length"/> bytes, in the log at <paramref name="At"/>.</summary>
internal readonly record struct LoggedOthers(long Offset, long At, int Length);

/// <summary>
/// What a transaction has done to one file (§2023:9.1.18): the same for the run unit that is still at it, whose bytes are in memory, and for whoever reads the section of a COMMIT in a log. It keeps
/// the places of the bytes and not the bytes: 16 bytes for an appended record, 32 for a rewritten one, so no transaction is too large.
/// </summary>
internal sealed class LoggedChanges(ITransactionLogBytes bytes)
{
    /// <summary>The largest piece in which the appended records are handed on (<see cref="CopyAppended"/>).</summary>
    internal const int LargestPiece = 16 * 1024 * 1024;

    private readonly record struct AppendedRecord(long At, long End);

    private readonly List<AppendedRecord> _appended = [];
    private readonly RewriteTable _rewrites = new();

    /// <summary>The file was not there, and an OPEN of the transaction created it empty; null when it was there.</summary>
    internal LoggedFile? Created { get; private set; }

    /// <summary>The content is replaced: all of it is the transaction's own. Null while the file's own content stands.</summary>
    internal LoggedReplacement? Replaced { get; private set; }

    /// <summary>How often the content was replaced or removed: a record that was added to one content is none of the next.</summary>
    internal int Contents { get; private set; }

    /// <summary>The file, or the symbolic link that leads to it, is removed; null while it is not.</summary>
    internal LoggedFile? Removed { get; private set; }

    /// <summary>The COMMIT leaves another file or none at the path of the file. One that the transaction created itself does not stay when a link to it is removed: the last COMMIT left none.</summary>
    internal bool IsFileGone => NewFile is not null || (Removed is { } removed && (removed.Link is null || Created is not null));

    /// <summary>What takes the place of the removed file; null when nothing does.</summary>
    internal LoggedNewFile? NewFile { get; private set; }

    /// <summary>What ends the file's last record before the first appended one; null while there is none.</summary>
    internal LineEndRule? LineEnd { get; private set; }

    /// <summary>How the records of a plain file lie in it; null for a file that is only removed, and for one that is not plain.</summary>
    internal RecordForm? Form { get; private set; }

    /// <summary>How many records go behind the last one of the file.</summary>
    internal int AppendedCount => _appended.Count;

    /// <summary>How many bytes they are, without what <see cref="LineEnd"/> may put before the first.</summary>
    internal long AppendedLength => _appended.Count == 0 ? 0 : _appended[^1].End;

    /// <summary>Whether a place in the file is rewritten.</summary>
    internal bool HasRewrites => _rewrites.Count > 0;

    /// <summary>The rewritten places, by offset. No two overlap.</summary>
    internal IEnumerable<LoggedRewrite> Rewrites => _rewrites.InOrder();

    /// <summary>Whether the COMMIT has nothing to write: no file created, replaced, removed, no record.</summary>
    internal bool IsEmpty => Created is null && Replaced is null && Removed is null && _appended.Count == 0 && _rewrites.Count == 0;

    /// <summary>Where appended record <paramref name="number"/> (from 0) begins among the appended bytes, and its length.</summary>
    internal (long Offset, int Length) AppendedExtent(int number)
    {
        long from = number == 0 ? 0 : _appended[number - 1].End;
        return (from, (int)(_appended[number].End - from));
    }

    /// <summary>Where the bytes of appended record <paramref name="number"/> are kept.</summary>
    internal long AppendedLogAt(int number) => _appended[number].At;

    /// <summary>The number of the appended record that holds byte <paramref name="offset"/> of the appended bytes.</summary>
    internal int AppendedRecordAt(long offset)
    {
        int low = 0, high = _appended.Count - 1;
        while (low < high)
        {
            int middle = low + ((high - low) >>> 1);
            if (_appended[middle].End > offset) high = middle;
            else low = middle + 1;
        }
        return low;
    }

    /// <summary>The bytes of appended record <paramref name="number"/>.</summary>
    internal byte[] AppendedBytes(int number) => Bytes(_appended[number].At, AppendedExtent(number).Length);

    /// <summary>Fill <paramref name="into"/> with the appended bytes from <paramref name="offset"/> on; returns how many there were, 0 at their end.</summary>
    internal int ReadAppended(long offset, Span<byte> into)
    {
        int read = 0;
        for (int number = offset < AppendedLength ? AppendedRecordAt(offset) : AppendedCount; number < AppendedCount && read < into.Length; number++)
        {
            var (start, length) = AppendedExtent(number);
            int skipped = (int)(offset + read - start), wanted = Math.Min(length - skipped, into.Length - read);
            bytes.Read(_appended[number].At + skipped, into.Slice(read, wanted));
            read += wanted;
        }
        return read;
    }

    /// <summary>Hand the appended bytes from record <paramref name="from"/> on to <paramref name="write"/>, whole records in pieces of at most <see cref="LargestPiece"/> bytes (a record
    /// larger than that is a piece of its own).</summary>
    internal void CopyAppended(int from, SpanAction write)
    {
        for (int first = from; first < AppendedCount;)
        {
            var (start, length) = AppendedExtent(first);
            int next = first + 1;
            while (next < AppendedCount && _appended[next].End - start <= LargestPiece) next++;
            byte[] piece = new byte[(int)(_appended[next - 1].End - start)];
            ReadAppended(start, piece);
            write(piece);
            first = next;
        }
    }

    internal delegate void SpanAction(ReadOnlySpan<byte> piece);

    /// <summary>The bytes the file held at <paramref name="rewrite"/>.</summary>
    internal byte[] BytesBefore(LoggedRewrite rewrite) => Bytes(rewrite.BeforeAt, rewrite.Length);

    /// <summary>The bytes that replace them.</summary>
    internal byte[] BytesAfter(LoggedRewrite rewrite) => Bytes(rewrite.AfterAt, rewrite.Length);

    private byte[] Bytes(long at, int length)
    {
        byte[] image = new byte[length];
        bytes.Read(at, image);
        return image;
    }

    /// <summary>Put what the transaction rewrote over <paramref name="image"/>, which the file holds at <paramref name="offset"/>.</summary>
    internal void Overlay(long offset, Span<byte> image)
    {
        foreach (var rewrite in _rewrites.Overlapping(offset, offset + image.Length))
        {
            long from = Math.Max(rewrite.Offset, offset), to = Math.Min(rewrite.End, offset + image.Length);
            bytes.Read(rewrite.AfterAt + (from - rewrite.Offset), image[(int)(from - offset)..(int)(to - offset)]);
        }
    }

    /// <summary>The rewritten places that have a byte in [<paramref name="from"/>, <paramref name="to"/>), by offset.</summary>
    internal List<LoggedRewrite> RewritesIn(long from, long to) => _rewrites.Overlapping(from, to);

    // ── What each statement does ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>The file was not there: an OPEN of the transaction created it, empty.</summary>
    internal void NoteCreated(LoggedFile created) => Created = created;

    /// <summary>The content is replaced: every change of it before is void, and so is a removal.</summary>
    internal void NoteReplaced(LoggedReplacement replacement)
    {
        VoidTheContent();
        (Replaced, Removed) = (replacement, null);
    }

    /// <summary>The file is removed: every change of its content before is void.</summary>
    internal void NoteRemoved(LoggedFile removed)
    {
        VoidTheContent();
        (Replaced, Removed) = (null, removed);
    }

    /// <summary>The file is not removed after all, and how the records lay in what it held counts no more.</summary>
    internal void NoteNotRemoved() => (Removed, Form) = (null, null);

    /// <summary>The removed file has <paramref name="newFile"/> in its place, or nothing any more.</summary>
    internal void NoteNewFile(LoggedNewFile? newFile) => NewFile = newFile;

    /// <summary>The created file is gone again.</summary>
    internal void NoteNotCreated() => Created = null;

    /// <summary>Another run unit has replaced the content in which the places are.</summary>
    internal void VoidTheRewrites() => _rewrites.Clear();

    internal void NoteForm(RecordForm form) => Form = form;

    internal void NoteLineEnd(LineEndRule rule) => LineEnd = rule;

    /// <summary>One more record behind the last one, of <paramref name="length"/> bytes, which are at <paramref name="at"/>.</summary>
    internal void AddAppended(long at, int length) => _appended.Add(new(at, AppendedLength + length));

    /// <summary>Appended record <paramref name="number"/> has other bytes, as many, which are at <paramref name="at"/>.</summary>
    internal void MoveAppended(int number, long at) => _appended[number] = _appended[number] with { At = at };

    /// <summary>A place in the file is rewritten: in place of every earlier rewrite that it overlaps.</summary>
    internal void AddRewrite(LoggedRewrite rewrite) => _rewrites.Put(rewrite);

    private void VoidTheContent()
    {
        Contents++;
        _appended.Clear();
        _rewrites.Clear();
        LineEnd = null;
    }

    /// <summary>The rewritten places of a file, kept by the block of the file in which they begin, so that neither a new one nor a question about a place looks at more than a few blocks,
    /// in whatever order the places are rewritten.</summary>
    private sealed class RewriteTable
    {
        private const int BlockShift = 16;

        private readonly Dictionary<long, List<LoggedRewrite>> _blocks = [];

        /// <summary>The longest rewritten place: how far before a byte a place that holds it can begin.</summary>
        private int _longest;

        internal int Count { get; private set; }

        internal void Clear()
        {
            _blocks.Clear();
            (_longest, Count) = (0, 0);
        }

        /// <summary>Add <paramref name="rewrite"/>, in place of every one it overlaps.</summary>
        internal void Put(LoggedRewrite rewrite)
        {
            foreach (var old in Overlapping(rewrite.Offset, rewrite.End))
            {
                var holder = _blocks[old.Offset >> BlockShift];
                holder.RemoveAt(IndexOf(holder, old.Offset));
                Count--;
            }
            long key = rewrite.Offset >> BlockShift;
            if (!_blocks.TryGetValue(key, out var block)) _blocks[key] = block = [];
            block.Insert(IndexOf(block, rewrite.Offset), rewrite);
            Count++;
            _longest = Math.Max(_longest, rewrite.Length);
        }

        /// <summary>The place of the first entry of <paramref name="block"/> that begins at or after <paramref name="offset"/>.</summary>
        private static int IndexOf(List<LoggedRewrite> block, long offset)
        {
            int low = 0, high = block.Count;
            while (low < high)
            {
                int middle = low + ((high - low) >>> 1);
                if (block[middle].Offset < offset) low = middle + 1;
                else high = middle;
            }
            return low;
        }

        internal List<LoggedRewrite> Overlapping(long from, long to)
        {
            var found = new List<LoggedRewrite>();
            if (Count == 0 || from >= to) return found;
            for (long key = Math.Max(0, from - _longest) >> BlockShift; key <= (to - 1) >> BlockShift; key++)
                if (_blocks.TryGetValue(key, out var block))
                    for (int i = IndexOf(block, from - _longest + 1); i < block.Count && block[i].Offset < to; i++)
                        if (block[i].End > from) found.Add(block[i]);
            return found;
        }

        internal IEnumerable<LoggedRewrite> InOrder() => _blocks.OrderBy(b => b.Key).SelectMany(b => b.Value);
    }
}
