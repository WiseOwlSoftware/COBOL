// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The COMMITs since the last checkpoint of a log, after the machine has failed: they are decided (§2023:9.1.18.3), and the medium may have any part of what they wrote to the file, or nothing. Every
/// byte that they put there has its place, so this compares place by place and writes what is missing. It can stop at any point and be run again.
/// <para>Between the failure and this, a program that knows the file by another name can have used it, and a program outside every transaction can have rewritten records before the failure. What such a
/// program wrote stays. Where it stands in the place of a record of ours that the medium did not get, the records from there on MOVE behind the last one of the file. That is a section of its own
/// (<see cref="LogSection.RedoId"/>), written down before it is done, and it stands for everything before it.</para>
/// <para>The lock of the log is held.</para>
/// </summary>
internal sealed class PowerFailureRedo
{
    /// <summary>How many bytes of ours behind a place prove that the space was once complete there, so that what differs in it was rewritten later. Fewer can be another program's by chance; then the
    /// records move: one that stands in the file twice is less bad than one that is lost.</summary>
    private const int ProvingBytes = 8;

    private readonly IHostMedium _medium;
    private readonly TransactionLog _log;
    private readonly IReadOnlyList<LogSection> _sections;
    private readonly PlainFile _file;
    private readonly string _hostPath;
    private readonly RecordForm _form;
    private readonly List<Place> _places = [];
    private readonly List<PlacedRewrite> _rewrites = [];
    private readonly List<SpaceTag> _tags = [];
    private int _longestRewrite;

    /// <summary>The first place of the last section when that one has given its space back: from there on no place has anything of ours.</summary>
    private int? _gone;

    /// <summary>A record, or what ended an unfinished one, that a section put at <paramref name="At"/>. Its bytes are in the log at <paramref name="LogAt"/>, but for a lead (-1).</summary>
    private readonly record struct Place(long At, int Length, int Section, long LogAt)
    {
        internal long End => At + Length;
        internal bool IsLead => LogAt < 0;
    }

    private readonly record struct PlacedRewrite(int Section, LoggedRewrite Rewrite);

    /// <summary>Bring the file to what the COMMITs make of it. <see cref="ApplyResult.Busy"/> when another program keeps the lock of a record.</summary>
    internal static ApplyResult Run(IHostMedium medium, string hostPath, TransactionLog log, PlainFile file)
    {
        using var reader = log.ReadWithEverySection(out var sections);
        return new PowerFailureRedo(medium, hostPath, log, sections, file).Run();
    }

    private PowerFailureRedo(IHostMedium medium, string hostPath, TransactionLog log, IReadOnlyList<LogSection> sections, PlainFile file)
    {
        (_medium, _hostPath, _log, _sections, _file) = (medium, hostPath, log, sections, file);
        _form = sections.Select(s => s.Changes.Form).LastOrDefault(f => f is not null) ?? default;
        for (int i = 0; i < sections.Count; i++) Collect(i);
        _rewrites.Sort((a, b) => a.Rewrite.Offset != b.Rewrite.Offset ? a.Rewrite.Offset.CompareTo(b.Rewrite.Offset) : a.Section.CompareTo(b.Section));
        _tags.Sort((a, b) => a.At.CompareTo(b.At));
    }

    private void Collect(int number)
    {
        var section = _sections[number];
        if (section.IsNotCommitted) return;
        if (section.Mark is not null)
        {
            _places.Clear();
            _rewrites.Clear();
            _tags.Clear();
            _gone = null;
        }
        if (section.Before is { } before) AddRecords(before.Offset, before, number);
        if (section.Space is { Length: > 0 } space)
        {
            if (!space.IsGone) _tags.Add(PlainFileCommit.TagOf(_log, section));
            _gone = space.IsGone ? _places.Count : null;
            if (space.Lead.Length > 0) _places.Add(new(space.Offset, space.Lead.Length, number, -1));
            long at = space.Offset + space.Lead.Length;
            for (int record = 0; record < section.Changes.AppendedCount; record++)
            {
                var (offset, length) = section.Changes.AppendedExtent(record);
                if (length > 0) _places.Add(new(at + offset, length, number, section.Changes.AppendedLogAt(record)));
            }
            at += section.Changes.AppendedLength;
            foreach (var others in section.Followers)
            {
                AddRecords(at, others, number);
                at += others.Length;
            }
        }
        foreach (var rewrite in section.Changes.Rewrites)
        {
            _rewrites.Add(new(number, rewrite));
            _longestRewrite = Math.Max(_longestRewrite, rewrite.Length);
        }
    }

    private void AddRecords(long at, LoggedOthers others, int section)
    {
        byte[] bytes = new byte[others.Length];
        _log.Read(others.At, bytes);
        foreach (var (from, length) in _form.Split(bytes)) _places.Add(new(at + from, length, section, others.At + from));
    }

    private ApplyResult Run()
    {
        using var end = _file.HoldTheEnd();
        try
        {
            // A part of a record at the end is another program's, or one of ours, which is in the log whole. Left there it would be taken for a beginning of ours.
            if (_places.Count > 0) _file.CutTheUnfinishedRecord(_places[0].At, _form, _log);
        }
        catch (TornRecordException) { }   // a space of ours that is not complete: the end behind it is looked at when it is
        long length = _file.Length;
        var isChanged = new bool[_places.Count];
        int moved = FindTheFirstToMove(length, isChanged);
        if (moved == _places.Count) ReserveTheLast(length, isChanged);
        else if (_gone is null) CutTheUnfinishedEnd(_places[moved].At, length);

        var ordinals = new OrdinalCounter(_form, _file.ReadAt);
        for (int i = 0; i < moved; i++)
            if (!isChanged[i] && !Complete(_places[i], ordinals)) return ApplyResult.Busy;
        if (!RewriteAgain()) return ApplyResult.Busy;
        if (moved < _places.Count) Move(moved);
        return ApplyResult.Done;
    }

    // ── What a place must hold ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The bytes that the last COMMIT left at <paramref name="place"/>, and whether <paramref name="have"/>, what the file holds there as far as it goes, can be what a failure leaves of them (<see cref="SpaceTag.CanBeLeft"/>).</summary>
    private byte[] Expected(Place place, ReadOnlySpan<byte> have, out bool fits)
    {
        byte[] wanted = new byte[place.Length];
        if (place.IsLead) _sections[place.Section].Space!.Lead.CopyTo(wanted, 0);
        else _log.Read(place.LogAt, wanted);
        List<byte[]> versions = [wanted];
        foreach (var (section, rewrite) in Overlapping(place.At, place.End).Where(r => r.Section >= place.Section).OrderBy(r => r.Section))
        {
            var changes = _sections[section].Changes;
            foreach (byte[] image in new[] { changes.BytesBefore(rewrite), changes.BytesAfter(rewrite) })
            {
                wanted = [.. wanted];
                Overlay(place.At, wanted, rewrite, image);
                versions.Add(wanted);
            }
        }
        // Every block of the place by itself has one of the versions, or what was there before all of them.
        fits = true;
        var tag = TagAt(place.At, place.End);
        for (int from = 0, to; from < have.Length && fits; from = to)
        {
            to = (int)Math.Min(have.Length, (((place.At + from) / SpaceTag.MediumBlock + 1) * SpaceTag.MediumBlock) - place.At);
            fits = false;
            foreach (byte[] version in versions)
                fits |= SpaceTag.CanBeLeft(tag, place.At + from, have[from..to], version.AsSpan(from, to - from), endsThePlace: to == place.Length);
        }
        return wanted;
    }

    /// <summary>Put <paramref name="image"/>, one of the images of <paramref name="rewrite"/>, over <paramref name="bytes"/>, which are for the file's place <paramref name="at"/>.</summary>
    private static void Overlay(long at, byte[] bytes, LoggedRewrite rewrite, byte[] image)
    {
        long from = Math.Max(at, rewrite.Offset), to = Math.Min(at + bytes.Length, rewrite.End);
        if (from < to) image.AsSpan((int)(from - rewrite.Offset), (int)(to - from)).CopyTo(bytes.AsSpan((int)(from - at)));
    }

    private IEnumerable<PlacedRewrite> Overlapping(long from, long to)
    {
        int low = 0, high = _rewrites.Count;
        while (low < high)
        {
            int middle = low + ((high - low) >>> 1);
            if (_rewrites[middle].Rewrite.Offset <= from - _longestRewrite) low = middle + 1;
            else high = middle;
        }
        for (; low < _rewrites.Count && _rewrites[low].Rewrite.Offset < to; low++)
            if (_rewrites[low].Rewrite.End > from) yield return _rewrites[low];
    }

    /// <summary>The tag that has a byte between <paramref name="from"/> and <paramref name="to"/>, or null.</summary>
    private SpaceTag? TagAt(long from, long to)
    {
        int low = 0, high = _tags.Count - 1;
        while (low < high)
        {
            int middle = low + ((high - low + 1) >>> 1);
            if (_tags[middle].At < to) low = middle;
            else high = middle - 1;
        }
        return _tags.Count > 0 && _tags[low].At < to && _tags[low].End > from ? _tags[low] : null;
    }

    /// <summary>Whether <paramref name="value"/> at <paramref name="position"/> is a byte of the tag of a space, but for its last, which is a true one.</summary>
    private bool IsTag(long position, byte value) =>
        TagAt(position, position + 1) is { } tag && position < tag.At + Math.Max(1, tag.Bytes.Length - 1) && tag.Bytes[(int)(position - tag.At)] == value;

    private byte[] InTheFile(long at, int length)
    {
        byte[] have = new byte[length];
        int read = _file.ReadAt(at, have);
        return read == length ? have : have[..read];
    }

    // ── Which records move ────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The first place that holds something else, with nothing of ours behind it: somebody appended there because the medium had lost our records, so that one and all behind it move. Where there
    /// is enough of ours behind it, the record was rewritten after the COMMIT, which <paramref name="isChanged"/> notes. The number of places when none moves.</summary>
    private int FindTheFirstToMove(long length, bool[] isChanged)
    {
        int first = _gone ?? _places.Count, proving = 0;
        for (int i = first - 1; i >= 0; i--)
        {
            var place = _places[i];
            byte[] have = place.At < length ? InTheFile(place.At, place.Length) : [];
            _ = Expected(place, have, out bool fits);
            if (fits)
            {
                if (have.Length > 0 && proving < ProvingBytes) proving += CountProving(place, have);
                continue;
            }
            isChanged[i] = true;
            if (proving < ProvingBytes) first = i;
        }
        return first;
    }

    /// <summary>How many bytes of <paramref name="have"/> only the completing of <paramref name="place"/> can have written. Zeros and the tag are there without it, the tag's last byte with the tag, and
    /// the head of a framed record is the same in many records.</summary>
    private int CountProving(Place place, byte[] have)
    {
        int count = 0;
        for (int i = _form.Kind is RecordFormKind.Framed ? sizeof(uint) : 0; i < have.Length; i++)
            if (Proves(place.At + i, have[i], i > 0 ? have[i - 1] : (byte)0)) count++;
        return count;
    }

    private bool Proves(long position, byte value, byte previous) => value != 0 && !IsTag(position, value) && !(previous != 0 && IsTag(position - 1, previous));

    /// <summary>What is left of a space at the end of the file is zeros and the tag. Cut it off, from <paramref name="from"/> on, but nothing of a record that somebody has written: the cut is at the end
    /// of a record. A file that is longer than our places ends in what is not ours, and is left.</summary>
    private void CutTheUnfinishedEnd(long from, long length)
    {
        if (length > _places[^1].End) return;
        byte[] rest = InTheFile(from, checked((int)(length - from)));
        int keep = rest.Length;
        if (_tags.Count > 0 && _tags[^1] is var tag && tag.At >= from && length > tag.At && length <= tag.End
            && rest.AsSpan((int)(tag.At - from)).SequenceEqual(tag.Bytes.AsSpan(0, (int)(length - tag.At)))) keep = (int)(tag.At - from);
        while (keep > 0 && rest[keep - 1] == 0) keep--;
        long edge = _form.EndAtOrBehind(_file.ReadAt, from, from + keep);
        if (edge < length) _file.SetLength(edge);
    }

    /// <summary>The file is shorter than the last place that is to be completed: write its last byte first, so that whoever appends next comes behind it.</summary>
    private void ReserveTheLast(long length, bool[] isChanged)
    {
        int last = Array.FindLastIndex(isChanged, static c => !c);
        if (last < 0 || _places[last].End <= length) return;
        byte[] wanted = Expected(_places[last], [], out _);
        _file.WriteAt(_places[last].End - 1, wanted.AsSpan(wanted.Length - 1));
    }

    // ── The writes ────────────────────────────────────────────────────────────────────────────────────────────────

    private bool Complete(Place place, OrdinalCounter ordinals)
    {
        byte[] have = InTheFile(place.At, place.Length), wanted = Expected(place, have, out _);
        return have.AsSpan().SequenceEqual(wanted) || _file.WithTheRecord(ordinals.At(place.At), () =>
        {
            _ = Expected(place, InTheFile(place.At, place.Length), out bool fits);
            if (fits) _file.WriteAt(place.At, wanted);
        });
    }

    /// <summary>The rewritten records that no COMMIT since the checkpoint has added. Those that overlap (two descriptions of one record) are looked at together.</summary>
    private bool RewriteAgain()
    {
        for (int i = 0; i < _rewrites.Count;)
        {
            long from = _rewrites[i].Rewrite.Offset, to = _rewrites[i].Rewrite.End;
            int next = i + 1;
            for (; next < _rewrites.Count && _rewrites[next].Rewrite.Offset < to; next++) to = Math.Max(to, _rewrites[next].Rewrite.End);
            var together = _rewrites.GetRange(i, next - i);
            i = next;
            if (_places.Count > 0 && to > _places[0].At && IsInAPlace(from)) continue;
            byte[] wanted = new byte[checked((int)(to - from))];
            if (!_file.WithTheRecord(together[^1].Rewrite.Ordinal, () =>
                {
                    byte[] have = InTheFile(from, wanted.Length);
                    if (have.Length < wanted.Length) return;
                    var isOurs = new bool[have.Length];   // zeros are not: the record was on the medium before
                    foreach (var (section, rewrite) in together.OrderBy(r => r.Section))
                    {
                        var changes = _sections[section].Changes;
                        byte[] before = changes.BytesBefore(rewrite), after = changes.BytesAfter(rewrite);
                        Overlay(from, wanted, rewrite, after);
                        for (int i = 0, at = (int)(rewrite.Offset - from); i < before.Length; i++) isOurs[at + i] |= have[at + i] == before[i] || have[at + i] == after[i];
                    }
                    if (Array.TrueForAll(isOurs, static o => o) && !have.AsSpan().SequenceEqual(wanted)) _file.WriteAt(from, wanted);
                })) return false;
        }
        return true;
    }

    private bool IsInAPlace(long position)
    {
        int low = 0, high = _places.Count - 1;
        while (low < high)
        {
            int middle = low + ((high - low + 1) >>> 1);
            if (_places[middle].At <= position) low = middle;
            else high = middle - 1;
        }
        return position >= _places[low].At && position < _places[low].End;
    }

    /// <summary>The records from place <paramref name="first"/> on go behind the last one of the file, in a section that says so before it is done.</summary>
    private void Move(int first)
    {
        _file.CutTheUnfinishedRecord(_places[first].At, _form, _log);
        _file.Sync(_log);
        if (_places[first].IsLead) first++;   // it ended a record that is not before it any more
        using var buffer = new ChangeBuffer(_medium, _hostPath);
        buffer.Form(_form);
        if (_sections.Select(s => s.Changes.LineEnd).LastOrDefault(r => r is not null) is { } rule) buffer.LineEnd(rule with { ContinuedLineEnd = -1 });
        for (int i = first; i < _places.Count; i++) buffer.Appended(Expected(_places[i], [], out _));
        var participants = _sections.SelectMany(s => s.Others).Distinct().ToList();
        long length = _file.Length;
        _log.AppendSection(LogSection.RedoId, _medium.BootId, buffer.Changes, (length, []), PlainFileCommit.Measure(_file, buffer.Changes, buffer.Changes.AppendedLength), first: null, participants);
        _log.Sync();
        new PlainFileCommit(_log, _file, machineHasFailed: false).Apply(isFirst: true);
        _log.Append(TransactionLogFormat.Unit.Applied);
    }
}

/// <summary>Numbers the records of a file for whoever asks in the order in which they stand: what was counted once is not counted again.</summary>
internal sealed class OrdinalCounter(RecordForm form, RecordForm.ReadAt file)
{
    private long _offset, _before;

    /// <summary>The number, from 1, of the record that begins at <paramref name="offset"/>.</summary>
    internal long At(long offset)
    {
        if (offset < _offset) (_offset, _before) = (0, 0);
        _before += form.CountBetween(file, _offset, offset);
        _offset = offset;
        return _before + 1;
    }
}
