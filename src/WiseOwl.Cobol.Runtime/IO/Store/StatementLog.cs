// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Security.Cryptography;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A run of pages of the file that holds a stretch of the statement log.</summary>
internal readonly record struct LogSegment(uint First, uint Pages)
{
    /// <summary>Where the segment starts in the file.</summary>
    public long Offset => (long)First * PageHeader.PageSize;

    /// <summary>The bytes it has.</summary>
    public int Bytes => checked((int)(Pages * PageHeader.PageSize));

    /// <summary>The first page behind it.</summary>
    public ulong End => (ulong)First + Pages;
}

/// <summary>A place in the log: before the record of <see cref="Next"/>, at <see cref="Offset"/> in the segment of index <see cref="Segment"/>, behind a record
/// whose checksum is <see cref="Chain"/>.</summary>
internal readonly record struct LogPosition(int Segment, int Offset, ulong Next, uint Chain);

/// <summary>Why <see cref="StatementLog.TryNext"/> handed out no record.</summary>
internal enum LogEnd
{
    /// <summary>Nothing whole is at the position: the log ends there.</summary>
    Here,

    /// <summary>A whole record leads into a segment whose header does not say so. In a file nobody has open a power failure took the header, and the log ends before the record. In one that is open the
    /// segment was used again since, and the position is of a time the metas know nothing of any more.</summary>
    SegmentGone,

    /// <summary>The medium refused a read.</summary>
    Refused,
}

/// <summary>A segment the log goes on in without a record that leads to it: the meta of a checkpoint says so (<see cref="StatementLog.TryJump"/>). <paramref name="Lead"/> is what its header says, and what its first
/// record follows.</summary>
internal readonly record struct LogJump(LogSegment To, uint Lead);

/// <summary>The pages of the store that the log has its segments in (<see cref="PagedFile"/>).</summary>
internal interface ILogPages
{
    /// <summary>The bytes of log that make a checkpoint due.</summary>
    long LogCap { get; }

    /// <summary>The first of <paramref name="pages"/> neighbouring free pages, which are the log's from now on; null when there are none.</summary>
    uint? TakeFree(uint pages);

    /// <summary><paramref name="segment"/>, whose pages were <see cref="TakeFree"/>'s, did not become a part of the log.</summary>
    void GiveBack(LogSegment segment);

    /// <summary>A record leads on into <paramref name="segment"/>, whoever wrote it: its pages are not free.</summary>
    void Entered(LogSegment segment);
}

/// <summary>What the statement log answered to a reservation (<see cref="StatementLog.Reserve"/>).</summary>
internal enum LogRoom
{
    /// <summary>The record fits.</summary>
    Ready,

    /// <summary>The record has no room, and no segment can be entered: the table of segments is full, or the one written now has no room for the record that leads on. Checkpoints change that.</summary>
    NeedsCheckpoint,

    /// <summary>The medium refused.</summary>
    Refused,
}

/// <summary>The statement log of a store: records one after the other (<see cref="LogRecord"/>) in segments that lie in the store's own file. It is at a place
/// (<see cref="Position"/>), the end as this store knows it. Reading (<see cref="TryNext"/>) takes the record that stands there and goes behind it; writing
/// (<see cref="Append(StatementEdits)"/>) puts one there and goes behind it. So a recovery, the records of another run unit and this store's own records move one place through one
/// log, and a store writes only where it has read to the end.
/// <para><b>Two forms of a write, one content.</b> On a disk of this machine the segment is mapped and a record is stored through the view; elsewhere it is
/// written with one call. The bytes and the place are the same.</para>
/// <para><b>Segments.</b> The table holds first the segments some meta on the medium may still need, in the order of the log (<see cref="Held"/> of them, the
/// last being the one written now), then the spare ones. A segment begins with 16 bytes, the magic and the checksum of the record that led to it, written before
/// that record: who finds the record finds the segment made, and who stands in a segment that was given another use sees that it is not his.</para>
/// <para><b>Room.</b> A record is written only where one checkpoint record, one doubt and one record leading to the next segment fit behind it, so none of
/// these ever needs a segment of its own.</para>
/// <para><b>A checkpoint needs nothing of the log</b>, so that one can always be made: it is what gives the log its segments back. The record of its sync takes the last room of the segment when there is no
/// other, which every other record leaves (<see cref="CanLeadOn"/>). From there no record leads on. The meta of the checkpoint does, or of a later one (<see cref="TryJump"/>), and who stands there asks the
/// metas.</para></summary>
internal sealed class StatementLog
{
    /// <summary>The bytes at the start of a segment.</summary>
    public const int SegmentHeaderBytes = 16;

    /// <summary>The most segments a meta page has room for.</summary>
    public const int MaxSegments = 16;

    /// <summary>With more than these a checkpoint gives spare ones up.</summary>
    private const int FewSegments = MaxSegments - 2;

    /// <summary>Whether the log can soon go on only behind a checkpoint: the table is so full that a checkpoint gives spare segments up, or the segment written now is at its end.</summary>
    public bool IsNearlyFull => _segments.Count >= FewSegments || !CanLeadOn;

    /// <summary>The checkpoints that bring the log on from any state. Each gives back what the one before it still needed: with a full table of segments that the slots of a relative file need, the third
    /// makes the others spare, and where the segment is at its end as well, the fourth jumps into one.</summary>
    public const int CheckpointsToGoOn = 4;

    /// <summary>The first segment of a new store, in pages.</summary>
    public const uint FirstPages = 4;

    private const uint SegmentMagic = 0x474C_4357;   // "WCLG"

    /// <summary>What a statement leaves behind it in its segment: room for a <see cref="LogKind.Syncing"/>, for a <see cref="LogKind.Checkpoint"/> or <see cref="LogKind.Synced"/>, and for the
    /// <see cref="LogKind.Segment"/> that leads on, each with its random bytes. A small record leaves the last of them.</summary>
    private const int TailBytes = SyncingBytes + 40 + LeadBytes, LeadBytes = 40, SyncingBytes = 32;

    private readonly PageIo _io;
    private readonly ILogPages? _pages;
    private readonly List<LogSegment> _segments = [];
    private readonly byte[] _random = new byte[LogRecord.RandomBytes];
    private readonly byte[] _small = new byte[LogRecord.HeaderBytes + LogRecord.RandomBytes + 16 + LogRecord.ChecksumBytes];
    private LogPosition _at;
    private uint _lead;
    private bool _firstOfLife = true;

    /// <summary>The view of the segment written now, and whether one was asked for.</summary>
    private ILogView? _view;
    private bool _viewAsked;

    /// <summary>The view a run unit that has not written into the segment looks through for the records of the others, and how often it has asked without one: a file opened for a few statements
    /// is not worth a view.</summary>
    private ILogView? _look;
    private int _asked;
    private const int AsksWithoutView = 4;

    /// <summary>The views made to write through, by segment; null where the segment is written with calls. The log comes back to its segments, and a host that is writing a file to its disk lets nobody
    /// make a view of it meanwhile: each stays while the records in it can be needed, and the next segment has one before a checkpoint's sync (<see cref="MakeNextReady"/>).</summary>
    private readonly Dictionary<LogSegment, ILogView?> _views = [];

    /// <summary>The bytes last read ahead of the position: <see cref="_ahead"/> from <see cref="_aheadFrom"/> in the segment of the position.</summary>
    private byte[] _ahead = new byte[PageHeader.PageSize];
    private int _aheadFrom, _aheadBytes;

    /// <summary>A log that is nowhere until <see cref="Start"/> or <see cref="Create"/>.</summary>
    public StatementLog(PageIo io, ILogPages? pages = null)
    {
        (_io, _pages) = (io, pages);
        RandomNumberGenerator.Fill(_random);
    }

    /// <summary>The end of the log as this store knows it.</summary>
    public LogPosition Position => _at;

    /// <summary>Whether the log has no segment: the store is of a format that has no log.</summary>
    public bool IsNowhere => _segments.Count == 0;

    /// <summary>What a meta written now says of the log: it goes on at <see cref="Position"/>, or where <paramref name="jump"/> says, and the segments before <paramref name="needed"/> are needed by
    /// no meta any more. They go behind the held ones, spare. Of a table that is nearly full the smallest spare ones are handed to <paramref name="dropped"/> instead: the log has
    /// larger ones by then. The log itself is as it was until <see cref="Take"/>.</summary>
    public LogState StateFrom(LogSegment needed, List<LogSegment> dropped, LogJump? jump = null)
    {
        int first = _segments.IndexOf(needed);
        List<LogSegment> table = [.. _segments[first..], .. _segments[..first]];
        int held = Held - first;
        if (jump is { } on)
        {
            table.Remove(on.To);
            table.Insert(held++, on.To);
        }
        while (table.Count > FewSegments && table.Count > held)
        {
            int smallest = held;
            for (int i = held + 1; i < table.Count; i++)
                if (table[i].Pages < table[smallest].Pages) smallest = i;
            dropped.Add(table[smallest]);
            table.RemoveAt(smallest);
        }
        return jump is { Lead: var lead }
            ? new LogState(table, held, new LogPosition(held - 1, SegmentHeaderBytes, _at.Next, lead), lead)
            : new LogState(table, held, _at with { Segment = _at.Segment - first }, _lead);
    }

    /// <summary>The spare ones of <paramref name="dropped"/> are not written any more: a meta that is on its way hands their pages to somebody else.</summary>
    public void LetGo(List<LogSegment> dropped)
    {
        if (dropped.Count == 0) return;
        for (int i = _segments.Count - 1; i >= Held; i--)
            if (dropped.Contains(_segments[i])) _segments.RemoveAt(i);
        ForgetViews();
    }

    /// <summary>Give back the views of the segments the table does not have any more: no meta needs what they hold.</summary>
    private void ForgetViews()
    {
        foreach (var (segment, view) in _views)
            if (!_segments.Contains(segment))
            {
                view?.Dispose();
                _views.Remove(segment);
            }
    }

    /// <summary>The meta that says <paramref name="state"/> (<see cref="StateFrom"/>) was written, <paramref name="bytes"/> bytes after the last one, and what follows them is the log from now on. The
    /// segments before the first of <paramref name="state"/> are spare, but for the <paramref name="dropped"/> ones.</summary>
    public void Take(LogState state, List<LogSegment> dropped, long bytes)
    {
        int first = _segments.IndexOf(state.Segments[0]);
        var before = _segments[..first];
        _segments.RemoveRange(0, first);
        _segments.AddRange(before);
        Held -= first;
        _at = _at with { Segment = _at.Segment - first };
        BytesSinceStart -= bytes;
        LetGo(dropped);
        ForgetSpareViews();
    }

    /// <summary>The meta that says <paramref name="state"/> was written, and it says that the log goes on in another segment (<see cref="TryJump"/>). Nothing was written since.</summary>
    public void Jump(LogState state)
    {
        Start(state.Segments, state.Held, state.Start, state.Lead);
        ForgetSpareViews();
    }

    /// <summary>Nobody needs what the spare segments hold, so only the next one keeps its view: the process has as much of the log mapped as it writes between two checkpoints.</summary>
    private void ForgetSpareViews()
    {
        for (int i = Held + 1; i < _segments.Count; i++)
            if (_views.Remove(_segments[i], out var view)) view?.Dispose();
    }

    /// <summary>The segments some meta may need, then the spare ones.</summary>
    public IReadOnlyList<LogSegment> Segments => _segments;

    /// <summary>How many of <see cref="Segments"/> some meta may need; the last of them is the one written now.</summary>
    public int Held { get; private set; }

    /// <summary>The bytes this store wrote or read since the last <see cref="Start"/> or <see cref="Take"/>: what a recovery from there reads.</summary>
    public long BytesSinceStart { get; private set; }

    /// <summary>Whether a record was written or stored that no <see cref="Sync"/> followed.</summary>
    public bool HasUnsynced { get; private set; }

    /// <summary>Be at <paramref name="at"/>, the place a meta names, with its table of segments. Views are kept when they are of the same segment.</summary>
    public void Start(IReadOnlyList<LogSegment> segments, int held, LogPosition at, uint lead)
    {
        _segments.Clear();
        _segments.AddRange(segments);
        Held = held;
        (_at, _lead) = (at, lead);
        BytesSinceStart = 0;
        ForgetAhead();
        ForgetViews();
        LookAtSegment();
    }

    /// <summary>The value the header of the segment written now has: what led to it.</summary>
    public uint Lead => _lead;

    /// <summary>The first segment of a new store, at <paramref name="segment"/>, whose pages are on the medium.</summary>
    public void Create(LogSegment segment, Guid storeId) =>
        Start([segment], held: 1, new LogPosition(0, SegmentHeaderBytes, 1, LogRecord.FirstChain(storeId)), lead: 0);

    /// <summary>Make sure the segment the position is in has its header: a power failure can keep the meta that names a segment and lose the segment's first page. False when
    /// the medium refused.</summary>
    public bool MendHeader()
    {
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        if (!Fetch(_segments[_at.Segment], 0, head)) return false;
        return HeaderIs(head, _lead) || WriteHeader();
    }

    /// <summary>Write the header of the segment the position is in; false when the medium refused.</summary>
    public bool WriteHeader()
    {
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        WriteSegmentHeader(head, _lead);
        return _io.TryWriteAt(_segments[_at.Segment].Offset, head);
    }

    /// <summary>Hand every byte of the log from the place <paramref name="from"/> says to the position to the medium again, headers included. A host that refused a sync can take pages for written that it
    /// lost, and only a write makes it write them. False when the medium refused, or has them no more.</summary>
    public bool WriteAgain(LogState from)
    {
        var walk = new StatementLog(_io);
        walk.Start(from.Segments, from.Held, from.Start, from.Lead);
        var part = new byte[MostAhead];
        while (true)
        {
            var (segment, at) = (walk._segments[walk._at.Segment], walk._at);
            while (walk._at.Segment == at.Segment && walk._segments[walk._at.Segment] == segment && walk._at.Next < _at.Next)
                if (!walk.TryNext(out _, out _, out _)) return false;
            bool last = walk._segments[walk._at.Segment] == segment;
            int end = last ? walk._at.Offset : segment.Bytes;
            for (int done = 0; done < end; done += part.Length)
            {
                var share = part.AsSpan(0, Math.Min(part.Length, end - done));
                if (!_io.TryReadAt(segment.Offset + done, share) || !_io.TryWriteAt(segment.Offset + done, share)) return false;
            }
            if (last) return walk._at.Next == _at.Next && walk._at.Chain == _at.Chain;
        }
    }

    private static void WriteSegmentHeader(Span<byte> head, uint lead)
    {
        head[..SegmentHeaderBytes].Clear();
        if (lead == 0) return;
        BinaryPrimitives.WriteUInt32LittleEndian(head, SegmentMagic);
        BinaryPrimitives.WriteUInt32LittleEndian(head[4..], lead);
    }

    // ── Reading ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Forget what was read ahead: the file may have more now.</summary>
    public void ForgetAhead() => _aheadBytes = 0;

    /// <summary>Whether the segment the position is in <paramref name="stands"/> still as the one this store knows, by its header. A run unit that slept while others made checkpoints can
    /// find another one there. False when the medium refused the read, which is no answer.</summary>
    public bool TryAskItsSegment(out bool stands)
    {
        if (_view is null && _asked <= AsksWithoutView && _asked++ == AsksWithoutView)
            _look = _io.Map(_segments[_at.Segment].Offset, _segments[_at.Segment].Bytes, storedFrom: null);
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        bool read = Fetch(_segments[_at.Segment], 0, head);
        stands = read && HeaderIs(head, _lead);
        return read;
    }

    /// <summary>The first segment of a store has no header: a creation writes its meta and nothing else, so nothing else of it can be lost.</summary>
    private static bool HeaderIs(ReadOnlySpan<byte> head, uint lead) =>
        BinaryPrimitives.ReadUInt32LittleEndian(head) == SegmentMagic && BinaryPrimitives.ReadUInt32LittleEndian(head[4..]) == lead
        || lead == 0 && !head.ContainsAnyExcept((byte)0);

    /// <summary>The record at the position, and go behind it. False when there is none, and <paramref name="end"/> says why; the position stays. A record that leads to the next segment is followed and not handed out. The payload is good until the next call.</summary>
    public bool TryNext(out LogKind kind, out ReadOnlySpan<byte> payload, out LogEnd end)
    {
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        while (true)
        {
            kind = default;
            payload = default;
            var segment = _segments[_at.Segment];
            int room = segment.Bytes - _at.Offset;
            end = LogEnd.Here;
            if (room < LogRecord.HeaderBytes) return false;
            end = LogEnd.Refused;
            if (!Ahead(segment, LogRecord.HeaderBytes)) return false;
            int length = LogRecord.ClaimedLength(AheadOfPosition(), room);
            end = LogEnd.Here;
            if (length == 0 || BinaryPrimitives.ReadUInt64LittleEndian(AheadOfPosition()[8..]) != _at.Next) return false;
            if (!Ahead(segment, length))
            {
                end = LogEnd.Refused;
                return false;
            }
            if (!LogRecord.TryRead(AheadOfPosition()[..length], _at.Next, _at.Chain, out kind, out payload, out uint checksum)) return false;
            var behind = new LogPosition(_at.Segment, _at.Offset + LogRecord.Room(length), _at.Next + 1, checksum);
            if (kind != LogKind.Segment)
            {
                _at = behind;
                BytesSinceStart += LogRecord.Room(length);
                return true;
            }
            var next = new LogSegment(BinaryPrimitives.ReadUInt32LittleEndian(payload), BinaryPrimitives.ReadUInt32LittleEndian(payload[4..]));
            head.Clear();
            if (!_io.TryLength(out long bytes) || next.Pages != 0 && next.End * PageHeader.PageSize <= (ulong)bytes && !_io.TryReadAt(next.Offset, head))
            {
                end = LogEnd.Refused;
                return false;
            }
            if (!HeaderIs(head, checksum))
            {
                end = LogEnd.SegmentGone;
                return false;
            }
            _pages?.Entered(next);
            GoTo(next, behind.Next, checksum);
        }
    }

    private ReadOnlySpan<byte> AheadOfPosition() => _ahead.AsSpan(_at.Offset - _aheadFrom, _aheadBytes - (_at.Offset - _aheadFrom));

    /// <summary>Have <paramref name="bytes"/> bytes from the position on in memory, and what comes with them: each read brings twice what the last one brought, up to
    /// <see cref="MostAhead"/>.</summary>
    private bool Ahead(LogSegment segment, int bytes)
    {
        int have = _aheadBytes == 0 ? 0 : _aheadFrom + _aheadBytes - _at.Offset;
        if (have >= bytes) return true;
        int want = Math.Max(bytes, _aheadBytes == 0 ? PageHeader.PageSize : Math.Min(MostAhead, 2 * _ahead.Length));
        want = Math.Min(want, segment.Bytes - _at.Offset);
        if (want > _ahead.Length) _ahead = new byte[want];
        (_aheadFrom, _aheadBytes) = (_at.Offset, want);
        if (Fetch(segment, _at.Offset, _ahead.AsSpan(0, want))) return true;
        _aheadBytes = 0;
        return false;
    }

    private const int MostAhead = 1 << 18;

    private bool Fetch(LogSegment segment, int at, Span<byte> into)
    {
        if ((_view ?? _look) is { } view && segment == _segments[_at.Segment])
        {
            view.Read(at, into);
            return true;
        }
        return _io.TryReadAt(segment.Offset + at, into);
    }

    /// <summary>Go into <paramref name="segment"/>, which a record with <paramref name="checksum"/> led to: it is the last held one now.</summary>
    private void GoTo(LogSegment segment, ulong next, uint checksum)
    {
        // A spare one; or one that is held, when the checkpoint that gave it back was lost with its meta after it was used again.
        int known = _segments.IndexOf(segment);
        if (known >= 0) _segments.RemoveAt(known);
        if (known >= 0 && known < Held) Held--;
        _segments.Insert(Held++, segment);
        (_at, _lead) = (new LogPosition(Held - 1, SegmentHeaderBytes, next, checksum), checksum);
        ForgetAhead();
        LookAtSegment();
    }

    // ── Writing ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether a record with <paramref name="payload"/> bytes of payload fits where the log stands.</summary>
    public bool Fits(int payload) => Needed(payload) <= _segments[_at.Segment].Bytes - _at.Offset;

    private static long Needed(int payload) => LogRecord.Room(LogRecord.Length(payload, random: true)) + (long)TailBytes;

    /// <summary>Make sure a record with <paramref name="payload"/> bytes of payload fits at the position, going on in another segment when it does not: a spare one,
    /// or a new one at the end of the file. Where that cannot get longer, free pages of the store do if the caller says so (<paramref name="takesFree"/>); a checkpoint gives segments back and is better.
    /// Nothing of the record is written.</summary>
    public LogRoom Reserve(int payload, bool takesFree)
    {
        long needed = Needed(payload);
        if (Fits(payload))
        {
            ChooseForm();
            return LogRoom.Ready;
        }
        if (!CanLeadOn) return LogRoom.NeedsCheckpoint;
        needed += SegmentHeaderBytes;
        int spare = _segments.FindIndex(Held, s => s.Bytes >= needed);
        LogSegment next;
        bool wasFree = false;
        if (spare >= 0) next = _segments[spare];
        else if (_segments.Count >= MaxSegments) return LogRoom.NeedsCheckpoint;
        else if (!TryMake(needed, out next) && !(wasFree = takesFree && TryTakeFree(needed, out next))) return LogRoom.Refused;

        // The header before the record that leads to it: a record is followed only into a segment that is made.
        Span<byte> lead = stackalloc byte[8];
        BinaryPrimitives.WriteUInt32LittleEndian(lead, next.First);
        BinaryPrimitives.WriteUInt32LittleEndian(lead[4..], next.Pages);
        var record = Small(lead);
        uint checksum = Seal(record, LogKind.Segment);
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        WriteSegmentHeader(head, checksum);
        if (!_io.TryWriteAt(next.Offset, head) || !Put(record, checksum))
        {
            if (wasFree && !IsInDoubt) _pages!.GiveBack(next);
            return LogRoom.Refused;
        }
        GoTo(next, _at.Next, checksum);
        ChooseForm();
        return LogRoom.Ready;
    }

    private int RoomLeft => _segments[_at.Segment].Bytes - _at.Offset;

    /// <summary>Whether the record that leads on into another segment has room at the position. Only the record of a checkpoint's sync can have taken it. Then the log goes on where the next meta says.</summary>
    public bool CanLeadOn => RoomLeft >= LeadBytes;

    /// <summary>Whether nothing can lead on behind the record of a checkpoint's sync: it takes the last room of the segment, or has none because one before it did.</summary>
    public bool EndsWithCheckpoint => RoomLeft - LogRecord.Room(LogRecord.Length(0, _firstOfLife)) < LeadBytes;

    /// <summary>Say that the sync of a checkpoint begins. It always can be said: this record alone may take the room of the one that leads on, and where there is not even that, the last record says it already.
    /// False when the medium refused.</summary>
    public bool AppendCheckpointSyncing()
    {
        var record = Small([]);
        return LogRecord.Room(record.Length) > RoomLeft || Put(record, Seal(record, LogKind.CheckpointSyncing));
    }

    /// <summary>Whether a checkpoint can have begun its sync here without a word: some run unit had no room to say it (<see cref="AppendCheckpointSyncing"/>).</summary>
    public bool CanHideASync => RoomLeft < SyncingBytes;

    /// <summary>Where the log goes on behind a checkpoint that ends its segment (<see cref="EndsWithCheckpoint"/>): in a spare segment, which gets its header here. The log is there when the checkpoint's meta says so
    /// (<see cref="Jump"/>), and until then the segment stays spare. Null when none is to be had: the log goes on behind a later checkpoint.</summary>
    public LogJump? TryJump()
    {
        if (Held == _segments.Count)
        {
            if (_segments.Count >= MaxSegments || !TryMake(needed: 0, out var made) && !TryTakeFree(needed: 1, out made)) return null;
            _segments.Add(made);
        }
        // A number of its own: what another life wrote behind the same jump, and lost with its meta, does not follow this one.
        uint lead = 0;
        while (lead == 0) lead = BinaryPrimitives.ReadUInt32LittleEndian(RandomNumberGenerator.GetBytes(sizeof(uint)));
        Span<byte> head = stackalloc byte[SegmentHeaderBytes];
        WriteSegmentHeader(head, lead);
        return _io.TryWriteAt(_segments[Held].Offset, head) ? new LogJump(_segments[Held], lead) : null;
    }

    /// <summary>Have the segments the log goes on in ready before the host begins to write the file to its disk: it holds up whoever makes the file longer or maps it until it is done. They are for twice
    /// what was written since the last checkpoint, and at least one. A refusal is no error of anybody: the statement that needs the segment asks for it again.</summary>
    public void MakeNextReady()
    {
        long ready = _segments[_at.Segment].Bytes - _at.Offset, enough = 2 * BytesSinceStart;
        for (int i = Held; i == Held || ready < enough; i++)
        {
            if (i == _segments.Count)
            {
                if (_segments.Count >= MaxSegments - 2 || !TryMake(needed: 0, out var made)) return;
                _segments.Add(made);
            }
            else if (!_views.ContainsKey(_segments[i])) _views[_segments[i]] = _io.Map(_segments[i].Offset, _segments[i].Bytes, storedFrom: 0);
            ready += _segments[i].Bytes;
        }
    }

    /// <summary>Decide the form the records of the current segment are written in, at the first of them. A segment another store made can share its blocks with a copy of
    /// the file: what this store will write gets blocks of its own then, before a record is stored through a view, where a full disk ends the process.</summary>
    private void ChooseForm()
    {
        if (_viewAsked) return;
        var segment = _segments[_at.Segment];
        _view = _views[segment] = _io.Map(segment.Offset, segment.Bytes, storedFrom: _at.Offset);
        _viewAsked = true;
        if (_view is not null) StopLooking();
    }

    /// <summary>A new segment at the real end of the file, as large as all there are together, so that a log of n bytes has made log n segments, and no larger than what makes a checkpoint due: the next
    /// checkpoints give back what is before them, and a larger one would be room in the file that nobody ever needs. A record that needs more gets more. Nobody has a copy of it, so its view is made at once.</summary>
    private bool TryMake(long needed, out LogSegment segment)
    {
        segment = default;
        long all = 0;
        foreach (var s in _segments) all += s.Pages;
        long least = PagesFor(needed), pages = Math.Max(least, _pages is null ? all : Math.Min(PagesFor(_pages.LogCap), all));
        if (pages * PageHeader.PageSize > int.MaxValue) return _io.Refuse(StoreStatus.PermanentError);
        if (!_io.TryLength(out long length)) return false;
        long first = (length + PageHeader.PageSize - 1) / PageHeader.PageSize;
        if ((ulong)(first + pages) > PagedFile.FormatPages) return _io.Refuse(StoreStatus.Boundary);
        if (!_io.TryAllocate((first + pages) * PageHeader.PageSize))
        {
            if (least == 0 || least == pages || !_io.TryAllocate((first + least) * PageHeader.PageSize)) return false;
            pages = least;
        }
        segment = new LogSegment((uint)first, (uint)pages);
        _views[segment] = _io.Map(segment.Offset, segment.Bytes, storedFrom: segment.Bytes);
        return true;
    }

    /// <summary>A segment in free pages of the store, as few as the record needs: the medium has no room for a longer file, and the log goes on all the same.</summary>
    private bool TryTakeFree(long needed, out LogSegment segment)
    {
        segment = default;
        uint pages = (uint)PagesFor(needed);
        if (_pages?.TakeFree(pages) is not { } first) return false;
        segment = new LogSegment(first, pages);
        return true;
    }

    private static long PagesFor(long bytes) => (bytes + PageHeader.PageSize - 1) / PageHeader.PageSize;

    /// <summary>Put the statement <paramref name="edits"/> into the log. <see cref="Reserve"/> said there is room. False when the medium refused it: then the log is as it
    /// was.</summary>
    public bool Append(StatementEdits edits)
    {
        var record = edits.Record(_firstOfLife);
        return Put(record, Seal(record, LogKind.Statement));
    }

    /// <summary>Put a record of <paramref name="kind"/> with <paramref name="payload"/> into the log, as <see cref="Append(StatementEdits)"/> does. False also when
    /// no room is left for it behind the last statement: nothing but a statement goes into another segment.</summary>
    public bool Append(LogKind kind, ReadOnlySpan<byte> payload)
    {
        var record = Small(payload);
        if (LogRecord.Room(record.Length) + LeadBytes > _segments[_at.Segment].Bytes - _at.Offset) return false;
        return Put(record, Seal(record, kind));
    }

    /// <summary>A record around <paramref name="payload"/>, not sealed yet.</summary>
    private Span<byte> Small(ReadOnlySpan<byte> payload)
    {
        int length = LogRecord.Length(payload.Length, _firstOfLife);
        var record = length <= _small.Length ? _small.AsSpan(0, length) : new byte[length];
        payload.CopyTo(record[^(payload.Length + LogRecord.ChecksumBytes)..]);
        return record;
    }

    private uint Seal(Span<byte> record, LogKind kind) => LogRecord.Seal(record, kind, _at.Next, _at.Chain, _firstOfLife ? _random : default);

    private bool Put(ReadOnlySpan<byte> record, uint checksum)
    {
        if (!Arrives(record)) return false;
        _at = new LogPosition(_at.Segment, _at.Offset + LogRecord.Room(record.Length), _at.Next + 1, checksum);
        BytesSinceStart += LogRecord.Room(record.Length);
        _firstOfLife = false;
        HasUnsynced = true;
        ForgetAhead();
        return true;
    }

    /// <summary>The record's bytes at the position. A write the host refused may have arrived whole, and then it is a statement every other run unit sees: the file
    /// is asked.</summary>
    private bool Arrives(ReadOnlySpan<byte> record)
    {
        var segment = _segments[_at.Segment];
        if (_view is { } view)
        {
            view.Write(_at.Offset, record);
            _io.CountStored(record.Length);
            return true;
        }
        if (_io.TryWriteAt(segment.Offset + _at.Offset, record)) return true;
        var refusal = _io.LastRefusal;
        var there = new byte[record.Length];
        if (_io.TryReadAt(segment.Offset + _at.Offset, there) && !there.AsSpan().SequenceEqual(record)) return _io.Refuse(refusal);
        if (there.AsSpan().SequenceEqual(record)) return true;
        IsInDoubt = true;
        return _io.Refuse(refusal);
    }

    /// <summary>A write of the log was refused and the file would not say whether it arrived: nothing can be written behind it.</summary>
    public bool IsInDoubt { get; private set; }

    /// <summary>The views records were stored through: flushed before a sync, they make it one of the log too.</summary>
    public IReadOnlyList<ILogView> Views => [.. _views.Values.OfType<ILogView>()];

    /// <summary>Make every record durable, and every page handed over: one wait for the medium. False when it refused.</summary>
    public bool Sync()
    {
        foreach (var view in _views.Values) view?.Flush();
        if (!_io.TrySync()) return false;
        HasUnsynced = false;
        return true;
    }

    /// <summary>Give every view back: the handle they were made through is about to go. The log maps its segment again at its next record. What was stored stays
    /// with the operating environment.</summary>
    public void ReleaseViews()
    {
        foreach (var view in _views.Values) view?.Dispose();
        _views.Clear();
        (_view, _viewAsked) = (null, false);
        StopLooking();
    }

    private void StopLooking()
    {
        _look?.Dispose();
        (_look, _asked) = (null, 0);
    }

    /// <summary>The position is in a segment it was not in: go on with that one's view, when there is one.</summary>
    private void LookAtSegment()
    {
        StopLooking();
        _view = null;
        _viewAsked = !IsNowhere && _views.TryGetValue(_segments[_at.Segment], out _view);
    }
}
