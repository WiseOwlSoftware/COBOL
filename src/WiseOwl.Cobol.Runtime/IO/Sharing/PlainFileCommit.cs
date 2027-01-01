// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Security.Cryptography;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>How the changes of a decided COMMIT went into one file.</summary>
internal enum ApplyResult
{
    /// <summary>They are in the file.</summary>
    Done,

    /// <summary>Another program has changed what they were made to, so that nobody can tell what is right. The file is left as it is.</summary>
    LeftAlone,

    /// <summary>Another program holds a record that is to be rewritten. Nothing is wrong, and it is to be tried again.</summary>
    Busy,
}

/// <summary>
/// The changes of a decided COMMIT, the last section of a log, go into the physical file (§2023:14.9.7.4 GR3, <i>"permanently applies any changes made to the files"</i>): one routine for the run
/// unit's own COMMIT, for its later tries after a refusal, and for whoever finishes the COMMIT of a run unit that died while the machine ran on (<see cref="LogKeeper"/>). It can stop at any point and
/// be run again. After a power failure it is <see cref="PowerFailureRedo"/>'s. The lock of the log and the end of the file are held.
/// <para>THE APPENDED RECORDS go into a space that is made first and completed in place (<see cref="LoggedSpace"/>). Programs outside the transaction append to the file at any time, so records
/// that stand in it cannot be told from equal ones of theirs, and what a stopped COMMIT left cannot be cut off once something follows it. The space can: it is made by one write that lengthens the
/// file to its end, its last bytes are a tag that only this transaction has, and whatever others append lands behind it.</para>
/// <para>A COMMIT whose machine does not fail needs no sync here: the section, which is on the medium, has every byte and its place.</para>
/// </summary>
/// <param name="log">The log.</param>
/// <param name="file">The physical file.</param>
/// <param name="machineHasFailed">Whether the machine has been started since the COMMIT.</param>
internal sealed class PlainFileCommit(TransactionLog log, PlainFile file, bool machineHasFailed)
{
    private LogSection Section => log.Last ?? throw new InvalidOperationException("the log has no COMMIT to carry out");

    private LoggedChanges Changes => Section.Changes;

    /// <summary>Bring every change into the file. Throws what the host refuses: the COMMIT is decided, so it is owed and tried again. <paramref name="isFirst"/>: the owner's own first try, under the
    /// hold of the end of the file in which the space was measured.</summary>
    internal ApplyResult Apply(bool isFirst)
    {
        if (!IsTheOldContentCut(Section, file))
        {
            CutTheOldContent();
            isFirst = true;   // the end of the file is held, so nobody can have come between
        }
        return !Section.HasRecords || BringTheRecords(isFirst) ? Rewrite() : ApplyResult.Busy;
    }

    // ── The appended records ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The space for <paramref name="length"/> bytes of records behind the last one of <paramref name="file"/> as it is now.</summary>
    internal static LoggedSpace Measure(PlainFile file, LoggedChanges changes, long length)
    {
        byte[] lead = LeadBehind(file, changes, file.Length);
        return new(file.Length, lead.Length + length, RandomNumberGenerator.GetBytes(LoggedSpace.RandomBytes), lead);
    }

    /// <summary>What ends the record that ends <paramref name="file"/> at <paramref name="at"/>, where it is not whole.</summary>
    internal static byte[] LeadBehind(PlainFile file, LoggedChanges changes, long at) =>
        changes.Form?.LackingBehind(at) is > 0 and var lacking ? new byte[lacking]
        : changes.LineEnd is { } rule ? rule.OwedBehind(file.Handle, at).ToArray() : [];

    /// <summary>False when another program keeps the lock of a record.</summary>
    private bool BringTheRecords(bool isFirst)
    {
        bool isMade = !isFirst && IsMade(Section.Space!);
        if (!isMade && !isFirst)
        {
            // Nothing of it is in the file, and others may have written since: it gets a new place, and the log says so first.
            var old = Section.Space!;
            if (EndsInsideTheTag(old, Tag())) file.SetLength(old.Offset);
            file.CutTheUnfinishedRecord(old.Offset, Form, log);   // one of those others, too, can have died in its write
            file.Sync(log);
            log.Append(TransactionLogFormat.Unit.Space, LogSection.EncodeSpace(Measure(file, Changes, Section.RecordsLength)));
            log.Sync();
        }
        var space = Section.Space!;
        if (space.Length == 0) return true;
        byte[] tag = Tag();
        try
        {
            if (!isMade) file.WriteAt(space.End - tag.Length, tag);
            if (!space.IsMade) log.Append(TransactionLogFormat.Unit.SpaceMade);
            if (isMade)
            {
                if (!HasAPieceOf(tag, space)) return true;   // the tag goes last, so without it everything was completed once
                if (Stands(tag, space) && !StandsAt(space.End - tag.Length, tag)) file.WriteAt(space.End - tag.Length, tag);
                return Complete(space, tag);
            }
            Fill(space, tag);
            return true;
        }
        catch (IOException) when (!isMade)
        {
            GiveBack(space, tag);
            throw;
        }
    }

    /// <summary>The tag of the space of <paramref name="section"/>.</summary>
    internal static SpaceTag TagOf(TransactionLog log, LogSection section) =>
        SpaceTag.Of(section.Space!, section.Changes, section.Followers.Count > 0, LastByteOf(log, section));

    private byte[] Tag() => TagOf(log, Section).Bytes;

    /// <summary>The last byte that the COMMIT of <paramref name="section"/> put into its space.</summary>
    internal static byte LastByteOf(TransactionLog log, LogSection section)
    {
        Span<byte> last = stackalloc byte[1];
        ReadBody(log, section, section.Space!.Length - 1, last);
        return last[0];
    }

    /// <summary>Whether the space was made in this file, by whoever tried before. This is the question on which everything rests.</summary>
    private bool IsMade(LoggedSpace space)
    {
        if (space.Length == 0) return true;
        byte[] tag = Tag();
        return Stands(tag, space) || (!space.IsGivenBack && space.IsMade);
    }

    /// <summary>Whether the tag stands in the file, whole, or as far as the host took the write that makes the space (<see cref="CacheBlock"/>) and with zeros for the rest, which another program put there
    /// to end the record before it added its own.</summary>
    private bool Stands(byte[] tag, LoggedSpace space)
    {
        long at = space.End - tag.Length;
        if (file.Length < space.End) return false;
        int first = (int)Math.Min(tag.Length, ((at / CacheBlock) + 1) * CacheBlock - at);
        return StandsAt(at, tag.AsSpan(0, first)) && (StandsAt(at + first, tag.AsSpan(first)) || StandsAt(at + first, new byte[tag.Length - first]));
    }

    /// <summary>The host took a part of the write that makes the space (a full disk): the file ends inside the tag, and nothing of others stands behind it.</summary>
    private bool EndsInsideTheTag(LoggedSpace space, byte[] tag)
    {
        long at = space.End - tag.Length, have = file.Length - at;
        return tag.Length > 1 && have > 0 && have < tag.Length && StandsAt(at, tag.AsSpan(0, (int)have));
    }

    /// <summary>Whether something of the tag still stands in the space, so that the space is not complete. The write that ends it can be refused in the middle, between two blocks of the file, and other
    /// programs rewrite whole records, so the tag is looked at in pieces: what each record has of it in each block.</summary>
    private bool HasAPieceOf(byte[] tag, LoggedSpace space)
    {
        long tagAt = space.Length - tag.Length;
        foreach (var (at, length) in Slots(space))
            for (long from = Math.Max(at, tagAt), to; from < at + length; from = to)
            {
                to = Math.Min(at + length, ((space.Offset + from) / CacheBlock + 1) * CacheBlock - space.Offset);
                var piece = tag.AsSpan((int)(from - tagAt), (int)(to - from));
                if (StandsAt(space.Offset + from, piece) && !piece.SequenceEqual(Body(from, piece.Length))) return true;
            }
        return false;
    }

    /// <summary>The unit in which an operating system takes a write: whole, or not at all.</summary>
    private const int CacheBlock = 4096;

    private bool StandsAt(long offset, ReadOnlySpan<byte> bytes)
    {
        byte[] have = new byte[bytes.Length];
        return file.ReadAt(offset, have) == have.Length && bytes.SequenceEqual(have);
    }

    /// <summary>This call made the space, and nothing stands in it but zeros and the tag: write it all, the tag's bytes last.</summary>
    private void Fill(LoggedSpace space, byte[] tag)
    {
        long beforeTheTag = space.Length - tag.Length;
        for (long at = 0, end; at < space.Length; at = end)
        {
            end = at < beforeTheTag ? Math.Min(at + LoggedChanges.LargestPiece, beforeTheTag) : space.Length;
            byte[] piece = new byte[(int)(end - at)];
            ReadBody(log, Section, at, piece);
            file.WriteAt(space.Offset + at, piece);
        }
    }

    /// <summary>The space was there, and its tag stands: complete it, one record at a time, front to back. What stands before the last byte that is ours was whole once, and is not looked at again. A
    /// record that another program has rewritten since is left, and what somebody has cut off since is not made again. False when another program keeps the lock of a record.</summary>
    private bool Complete(LoggedSpace space, byte[] tag)
    {
        long tagAt = space.Length - tag.Length;
        var ordinals = new OrdinalCounter(Changes.Form ?? default, file.ReadAt);
        var slots = Slots(space).ToList();
        for (int number = Math.Max(0, slots.FindLastIndex(HasBeenBegun)); number < slots.Count; number++)
        {
            var (at, length) = slots[number];
            byte[] ours = Body(at, length);
            if (StandsAt(space.Offset + at, ours)) continue;
            if (!file.WithTheRecord(ordinals.At(space.Offset + at), () =>
                {
                    byte[] have = new byte[length];
                    if (file.ReadAt(space.Offset + at, have) < length) return;
                    if (SpaceTag.CanBeLeft(new(space.Offset + tagAt, tag), space.Offset + at, have, ours, endsThePlace: true)) file.WriteAt(space.Offset + at, ours);
                })) return false;
        }
        return true;

        bool HasBeenBegun((long At, int Length) slot)
        {
            byte[] have = new byte[(int)Math.Clamp(tagAt - slot.At, 0, slot.Length)], ours = Body(slot.At, have.Length);
            int read = file.ReadAt(space.Offset + slot.At, have);
            for (int i = 0; i < read; i++)
                if (have[i] != 0 && have[i] == ours[i]) return true;
            return false;
        }
    }

    private byte[] Body(long at, int length)
    {
        byte[] ours = new byte[length];
        ReadBody(log, Section, at, ours);
        return ours;
    }

    /// <summary>The lead, the transaction's records and those of others behind them, as places in the space.</summary>
    private IEnumerable<(long At, int Length)> Slots(LoggedSpace space)
    {
        if (space.Lead.Length > 0) yield return (0, space.Lead.Length);
        for (int number = 0; number < Changes.AppendedCount; number++)
        {
            var (offset, length) = Changes.AppendedExtent(number);
            if (length > 0) yield return (space.Lead.Length + offset, length);
        }
        long at = space.Lead.Length + Changes.AppendedLength;
        foreach (var others in Section.Followers)
        {
            yield return (at, others.Length);
            at += others.Length;
        }
    }

    /// <summary>Fill <paramref name="into"/> with what belongs into the space of <paramref name="section"/> from its byte <paramref name="at"/> on.</summary>
    private static void ReadBody(TransactionLog log, LogSection section, long at, Span<byte> into)
    {
        var (space, changes) = (section.Space!, section.Changes);
        if (at < space.Lead.Length)
        {
            var lead = space.Lead.AsSpan((int)at);
            if (lead.Length > into.Length) lead = lead[..into.Length];
            lead.CopyTo(into);
            at += lead.Length;
            into = into[lead.Length..];
        }
        at -= space.Lead.Length;
        int read = changes.ReadAppended(at, into);
        at += read - changes.AppendedLength;
        into = into[read..];
        foreach (var others in section.Followers)
        {
            if (into.IsEmpty) return;
            if (at < others.Length)
            {
                int taken = (int)Math.Min(others.Length - at, into.Length);
                log.Read(others.At + at, into[..taken]);
                into = into[taken..];
                at += taken;
            }
            at -= others.Length;
        }
        if (!into.IsEmpty) throw new InvalidOperationException("the space is longer than what goes into it");
    }

    /// <summary>A refusal in the call that made the space, so that a full disk leaves the file as it was. The end of the file has been held since then, so nobody has read a record of the space and
    /// nobody can hold one; while the space is the end of the file and holds nothing of others it is cut off again. The log says so before, and again when the medium has the cut: records that others
    /// write there later must not be taken for the space.</summary>
    private void GiveBack(LoggedSpace space, byte[] tag)
    {
        try
        {
            bool isTorn = EndsInsideTheTag(space, tag), isNothing = file.Length == space.Offset;
            if (!isTorn && !isNothing && !(file.Length == space.End && StandsAt(space.End - tag.Length, tag) && HoldsNothingOfOthers(space, tag))) return;
            log.Append(TransactionLogFormat.Unit.SpaceGivenBack);
            try
            {
                if (!isNothing) file.SetLength(space.Offset);
            }
            catch (IOException)
            {
                if (!isTorn) log.Append(TransactionLogFormat.Unit.SpaceMade);   // it is still there
                throw;
            }
            file.Sync(log);   // before anybody writes where our bytes stood
            log.Append(TransactionLogFormat.Unit.SpaceIsGone);
            log.Sync();
        }
        catch (IOException) { }   // the space stays, or has no place: the next try goes on from what the log says
    }

    private bool HoldsNothingOfOthers(LoggedSpace space, byte[] tag)
    {
        long tagAt = space.Length - tag.Length;
        for (long at = 0; at < tagAt; at += LoggedChanges.LargestPiece)
        {
            byte[] ours = Body(at, (int)Math.Min(LoggedChanges.LargestPiece, tagAt - at)), have = new byte[ours.Length];
            if (file.ReadAt(space.Offset + at, have) < have.Length) return false;
            for (int i = 0; i < have.Length; i++)
                if (have[i] != 0 && have[i] != ours[i]) return false;
        }
        return true;
    }

    // ── Replaced content ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether the content that the COMMIT of <paramref name="section"/> replaces, if it does, was cut off: the medium has had the mark behind it, and the mark does not stand.</summary>
    internal static bool IsTheOldContentCut(LogSection section, PlainFile file)
    {
        if (section.Mark is not { } mark) return true;
        if (!section.IsMarked) return false;
        byte[] ours = mark.Bytes(section.Changes.Form ?? default), have = new byte[ours.Length];
        return file.ReadAt(mark.At, have) < have.Length || !have.AsSpan().SequenceEqual(ours);
    }

    /// <summary>Mark the end of the old content, and cut it off. The place of the new records goes into the log with the news of the mark, before one of them is in the file.</summary>
    private void CutTheOldContent()
    {
        TakeWhatOthersAppended();
        if (!Section.IsMarked)
        {
            var mark = Section.Mark!;
            try { file.WriteAt(mark.At, mark.Bytes(Form)); }
            catch (IOException)
            {
                try
                {
                    if (file.Length > mark.At) file.SetLength(mark.At);
                }
                catch (IOException) { }   // a part of the mark stays, and the next try knows it
                throw;
            }
            if (Section.Space is null) log.Append(TransactionLogFormat.Unit.Space, LogSection.EncodeSpace(SpaceAtTheStart(Section.RecordsLength)));
            file.Sync(log);
            log.Append(TransactionLogFormat.Unit.OldContentMarked);
            log.Sync();
        }
        file.SetLength(0);
        file.Sync(log);
    }

    private RecordForm Form => Changes.Form ?? default;

    /// <summary>The space for <paramref name="length"/> bytes of records in a file whose content is cut off.</summary>
    internal static LoggedSpace SpaceAtTheStart(long length) => new(0, length, RandomNumberGenerator.GetBytes(LoggedSpace.RandomBytes), []);

    /// <summary>What stands behind the old content and is not the mark, others have appended since the run unit died that began this, and their WRITE statements were successful: it goes behind the
    /// transaction's records, and the mark behind it. It is on the medium before the log says so: after a power failure whoever appends next must come behind it, and not to a place in it, which the
    /// cut takes.</summary>
    private void TakeWhatOthersAppended()
    {
        long at = Section.Mark!.At + OfTheMark(Section.Mark), length = file.Length;
        if (at >= length) return;
        file.Sync(log);
        while (at < length)
        {
            byte[] piece = new byte[(int)Math.Min(length - at, LoggedChanges.LargestPiece)];
            if (file.ReadAt(at, piece) < piece.Length) throw new EndOfStreamException("a file became shorter while its end was held");
            at += piece.Length;
            byte[] payload = new byte[sizeof(long) + piece.Length];
            BinaryPrimitives.WriteInt64LittleEndian(payload, at);
            piece.CopyTo(payload, sizeof(long));
            log.Append(TransactionLogFormat.Unit.Others, payload);
        }
        log.Sync();
    }

    /// <summary>How many bytes that stand at the place of <paramref name="mark"/> are its own. A write that was refused or did not reach the medium leaves whole blocks of it (after a power failure zeros
    /// for some), and what the next program put there to end a record before it added its own belongs to it too. A few bytes that are equal can be another program's: they are taken for
    /// its.</summary>
    private int OfTheMark(OldContentMark mark)
    {
        const int Telling = 4;
        byte[] ours = mark.Bytes(Form), have = new byte[ours.Length + 2];
        have = have[..file.ReadAt(mark.At, have)];
        int own = 0;
        while (own < Math.Min(ours.Length, have.Length))
        {
            int to = (int)Math.Min(Math.Min(ours.Length, have.Length), (((mark.At + own) / SpaceTag.MediumBlock + 1) * SpaceTag.MediumBlock) - mark.At);
            var piece = have.AsSpan(own..to);
            if (!piece.SequenceEqual(ours.AsSpan(own..to)) && !(machineHasFailed && !piece.ContainsAnyExcept((byte)0))) break;
            own = to;
        }
        if (own == 0 || own >= Math.Min(ours.Length, have.Length)) return own;
        int behind = Form.LackingBehind(mark.At + own);
        if (Form.Kind is RecordFormKind.Lines) behind = have.AsSpan(own).StartsWith("\r\n"u8) ? 2 : have[own] == '\n' ? 1 : 0;
        else if (behind > have.Length - own || have.AsSpan(own, behind).ContainsAnyExcept((byte)0)) behind = 0;
        return own + behind >= Telling ? own + behind : 0;
    }

    // ── Rewritten records ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Write each rewritten place that still holds what it held before. One that holds something else has been rewritten since. The look and the write are one step for every other
    /// program.</summary>
    private ApplyResult Rewrite()
    {
        foreach (var rewrite in Changes.Rewrites)
            if (!file.WithTheRecord(rewrite.Ordinal, () =>
                {
                    byte[] after = Changes.BytesAfter(rewrite);
                    if (IsStillToBeRewritten(rewrite.Offset, Changes.BytesBefore(rewrite), after)) file.WriteAt(rewrite.Offset, after);
                })) return ApplyResult.Busy;
        return ApplyResult.Done;
    }

    /// <summary>Whether the place holds the bytes <paramref name="before"/>, or a part of the medium's blocks of them and the rest of <paramref name="after"/>, which a write that the host refused in
    /// the middle leaves.</summary>
    private bool IsStillToBeRewritten(long offset, byte[] before, byte[] after)
    {
        byte[] have = new byte[before.Length];
        if (file.ReadAt(offset, have) < have.Length || have.AsSpan().SequenceEqual(after)) return false;
        for (int at = 0, end; at < have.Length; at = end)
        {
            end = (int)Math.Min(have.Length, (((offset + at) / SpaceTag.MediumBlock + 1) * SpaceTag.MediumBlock) - offset);
            var block = have.AsSpan(at..end);
            if (!block.SequenceEqual(before.AsSpan(at..end)) && !block.SequenceEqual(after.AsSpan(at..end))) return false;
        }
        return true;
    }
}
