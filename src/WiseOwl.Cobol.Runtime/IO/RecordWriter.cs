// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The writer of a sequential connector: its input-output areas, out of which only whole records go
/// (the determination is docs/conformance/7/DOC-A.1-164.md). A WRITE appends the
/// pieces of its record (an advance, a frame head, the data, a delimiter) and says the record is whole
/// (<see cref="EndRecord"/>); only then may its bytes reach the operating environment, in one write with the whole records that
/// waited before it. So a process that dies leaves a file that ends at a record boundary: the records still in the areas are not in
/// it, and no record is there in part (a record torn at the end of a full buffer would shift every record the next OPEN EXTEND adds).
/// <para>Records go out when the next one would pass the areas' size (<see cref="IoAreaSizing.InputOutputAreaBuffer"/>), at once for a
/// record as large as the areas (one write), and at every <see cref="Flush"/>: the CLOSE, the COMMIT, a release another connector may
/// observe, the points where the run unit waits or opens a file (<c>FileRegistry.ReleaseWaitingRecords</c>), and a termination
/// signal (<see cref="ReleaseAll"/>).</para>
/// <para>A refused WRITE keeps what was promised and withdraws what was not. The records whose WRITE answered '00' stay in the
/// areas for the next attempt; the record of the refused WRITE is withdrawn (<see cref="Withdraw"/>), because its statement was
/// unsuccessful. What the host took of a refused write is cut off again, here or, where other writers share the file, by
/// <see cref="SharedAppendStream"/>.</para>
/// <para>In a line sequential file the bytes that go out may have to follow a line that has no end: the one the file ended in when it was opened, or one that another connector has left open since. What
/// is between is settled where the end of the file is known, as the bytes go out (<see cref="LineJoin"/>).</para>
/// <para>Two threads: the run unit's own appends and marks records; the operating environment's signal thread only sends whole
/// records out, and from then on each WRITE sends its own (<see cref="IsEnding"/>). Everything that moves bytes to the host or changes the marks holds <see cref="_gate"/>, and an append touches only
/// bytes past the last mark, which the signal thread never reads.</para></summary>
internal sealed class RecordWriter : IDisposable
{
    private readonly object _gate = new();
    private readonly Encoding _encoding;
    private readonly int _areas;
    private readonly bool _alone;
    private readonly LineJoin? _join;

    /// <summary>The bytes before the areas, room for the delimiter that a <see cref="LineJoin"/> puts before them.</summary>
    private readonly int _head;

    private byte[] _buffer;

    /// <summary>The first byte not yet handed to the host; the end of the last whole record; the end of the bytes appended.</summary>
    private int _start, _whole, _end;

    /// <summary>A writer over <paramref name="stream"/>, which holds no buffer of its own.</summary>
    /// <param name="stream">The host stream.</param>
    /// <param name="encoding">The file coded character set: one byte per character, strict.</param>
    /// <param name="areaBytes">The size of the connector's input-output areas.</param>
    /// <param name="alone">No other writer can be on the file, so the end of the file is this writer's own.</param>
    /// <param name="join">What ends an open line before the bytes that follow it; null for a file whose records are no lines, and under commit control, where the COMMIT decides it.</param>
    public RecordWriter(Stream stream, Encoding encoding, int areaBytes, bool alone, LineJoin? join = null)
    {
        BaseStream = stream;
        _encoding = encoding;
        _areas = areaBytes;
        _alone = alone;
        _join = join;
        _head = join?.Delimiter.Length ?? 0;
        _buffer = new byte[_head + areaBytes];
        _start = _whole = _end = _head;
        Live.Add(this, null);
        UnwoundlessEnds.Watch();
    }

    /// <summary>The host stream.</summary>
    public Stream BaseStream { get; }

    /// <summary>The bytes of the last write the host refused: with the stream's position, where it would have ended.</summary>
    public int RefusedBytes { get; private set; }

    /// <summary>Append characters of the record being written, one byte each.</summary>
    public void Write(ReadOnlySpan<char> characters)
    {
        if (_buffer.Length - _end < characters.Length) Grow(characters.Length);
        _end += _encoding.GetBytes(characters, _buffer.AsSpan(_end));
    }

    /// <inheritdoc cref="Write(ReadOnlySpan{char})"/>
    public void Write(char character) => Write(new ReadOnlySpan<char>(in character));

    /// <summary>Append <paramref name="delimiter"/>, the first line that a record's own advance moves the device down.</summary>
    public void WriteAdvance(ReadOnlySpan<char> delimiter)
    {
        Lead(RecordLead.Advance);
        Write(delimiter);
    }

    /// <summary>Append the return to the start of the line this connector left open, on which the record is presented.</summary>
    public void WriteOverprint()
    {
        Lead(RecordLead.Overprint);
        Write('\r');
    }

    /// <summary>What the first bytes in the areas are, and what those of the record being written are.</summary>
    private RecordLead _areasLead, _recordLead;

    private void Lead(RecordLead lead)
    {
        if (_end != _whole) return;   // not the first bytes of the record
        _recordLead = lead;
        if (_end == _start) _areasLead = lead;
    }

    /// <summary>Whether nothing waits in the areas.</summary>
    public bool IsEmpty
    {
        get { lock (_gate) return _end == _start; }
    }

    /// <summary>The process has been told to end (<see cref="ReleaseAll"/>). The run unit's thread executes statements until it does, and no other thread sends what they
    /// leave in the areas, so nothing stays there.</summary>
    private bool IsEnding => _isEnding || s_isEnding;

    private volatile bool _isEnding;
    private static volatile bool s_isEnding;

    /// <summary>The record is whole: it may go out, and it does when the areas are full or the process is ending.</summary>
    public void EndRecord()
    {
        lock (_gate)
        {
            if (IsEnding) Send(_end);
            if (_end - _start > _areas && _whole > _start) Send(_whole);   // the records before it, in one write
            if (_end - _start >= _areas) Send(_end);                       // a record as large as the areas, alone
            _whole = _end;
            _recordLead = RecordLead.None;
            Compact();
        }
    }

    /// <summary>Drop what was appended since the last whole record: its WRITE was unsuccessful. False when nothing was.</summary>
    public bool Withdraw()
    {
        lock (_gate)
        {
            bool any = _end > _whole;
            _end = _whole;
            _recordLead = RecordLead.None;
            if (_end == _start) _areasLead = RecordLead.None;
            return any;
        }
    }

    /// <summary>Send everything appended to the host, text that no <see cref="EndRecord"/> followed included (a CLOSE's line end, the line
    /// a refused page transition left presented): every caller stands at the end of a statement.</summary>
    public void Flush()
    {
        lock (_gate)
        {
            if (_end > _start) Send(_end);
            _whole = _end;
            _recordLead = RecordLead.None;
            Compact();
        }
        BaseStream.Flush();
    }

    /// <summary>Send the whole records to the host, from any thread. A refusal (false) leaves them in the areas for the statement that sends
    /// them next.</summary>
    public bool TrySendWholeRecords()
    {
        try
        {
            lock (_gate)
                if (_whole > _start) Send(_whole);
            return true;
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException or UnauthorizedAccessException) { return false; }
    }

    private void Send(int to)
    {
        using var end = _join is not null && BaseStream is SharedAppendStream shared ? shared.HoldTheEnd() : default;
        int from = _join?.Join(_buffer, _start, _areasLead) ?? _start;
        if (to > from)
        {
            long at = _alone && BaseStream.CanSeek ? BaseStream.Position : -1;
            try { BaseStream.Write(_buffer, from, to - from); }
            catch (IOException)
            {
                RefusedBytes = to - from;
                CutBackTo(at);
                throw;
            }
            _join?.NoteSent(_buffer[to - 1]);
        }
        _start = to;
        _areasLead = to == _whole && to < _end ? _recordLead : RecordLead.None;
    }

    /// <summary>Cut off what the host took of a refused write. A host that refuses this too leaves the part in the file: the next
    /// OPEN EXTEND reports it ('39'), or cuts it off in a file of RECORD VARYING.</summary>
    private void CutBackTo(long at)
    {
        if (at < 0) return;
        try
        {
            if (BaseStream.Length > at) BaseStream.SetLength(at);
            BaseStream.Position = at;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or NotSupportedException) { }
    }

    /// <summary>Move what waits to the front of the areas. The run unit's own thread only.</summary>
    private void Compact()
    {
        int waiting = _end - _start, moved = _start - _head;
        if (moved == 0) return;
        if (waiting > 0) Buffer.BlockCopy(_buffer, _start, _buffer, _head, waiting);
        (_whole, _end, _start) = (Math.Max(_whole, _start) - moved, _end - moved, _head);
    }

    private void Grow(int by)
    {
        lock (_gate)
        {
            Compact();
            if (_buffer.Length - _end < by)
                Array.Resize(ref _buffer, Math.Max(checked(_end + by), (int)Math.Min(2L * _buffer.Length, Array.MaxLength)));
        }
    }

    /// <summary>Flush and give the stream up; the stream goes whatever the flush throws.</summary>
    public void Dispose()
    {
        Live.Remove(this);
        try { Flush(); }
        finally { BaseStream.Dispose(); }
    }

    /// <summary>Forget what waits, and the writer: a ROLLBACK's discarded appends. The stream stays open.</summary>
    public void Abandon()
    {
        Live.Remove(this);
        lock (_gate) (_start, _whole, _end) = (_head, _head, _head);
    }

    private bool TrySendAtTheEnd()
    {
        _isEnding = true;   // before the areas are looked at: a record that comes after the look is sent by its own WRITE
        var shared = BaseStream as SharedAppendStream;
        if (shared is not null) shared.IsEnding = true;   // a WRITE that waits in Send holds the gate
        try
        {
            if (IsEmpty) return true;
            return TrySendWholeRecords();
        }
        finally { if (shared is not null) shared.IsEnding = false; }
    }

    // ── The end of the process ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>The writers of the process that are open; one whose connector was dropped without a CLOSE is not kept alive.</summary>
    private static readonly ConditionalWeakTable<RecordWriter, object?> Live = [];

    /// <summary>Send the whole records of every open writer to the operating environment: the process was told to end, and no run
    /// unit will CLOSE its files. A writer the host refuses does not keep the others back, and is named (<see cref="LostRecords"/>). <paramref name="only"/>: the
    /// writers of that file alone, for a witness in a process whose other run units go on.</summary>
    internal static void ReleaseAll(string? only = null)
    {
        if (only is null) s_isEnding = true;   // for the files that are opened from here on
        foreach (var (writer, _) in Live)
        {
            if (only is not null && HostFile.FileOf(writer.BaseStream)?.Name != only) continue;
            if (!writer.TrySendAtTheEnd()) LostRecords.ReportUnsent(HostFile.FileOf(writer.BaseStream).Name);
        }
    }
}

/// <summary>What the first bytes of a record are to the line before it.</summary>
internal enum RecordLead
{
    /// <summary>The record itself: it stands on a line of its own.</summary>
    None,

    /// <summary>An advance: its first line end ends the line that stands before it, whoever wrote that.</summary>
    Advance,

    /// <summary>The return to the start of the line this connector left open.</summary>
    Overprint,
}

/// <summary>
/// What stands between the last line of a line sequential file and the bytes that a connector adds. §2023:9.1.7.2 makes the characters after the last delimiter a record of the file (<i>"or the
/// end of file if no line delimiter is present"</i>), and the first record added is its successor (§2023:14.9.51.4 GR18), so without a delimiter between them two records would become one; and an advance
/// that would end a line which another connector's record has ended already would add a line.
/// <para>Asked as the bytes go out, with the end of the file held: another connector may have added a line, open or not, since the record was written.</para>
/// </summary>
/// <param name="delimiter">The bytes that end a line of the file.</param>
/// <param name="file">The host stream the bytes go to.</param>
/// <param name="isAlone">No other connector can add to the file.</param>
/// <param name="owed">What the last line lacked when the OPEN found the file ending in an open line, else null. The first bytes added end it, and an advance begins behind it.</param>
/// <param name="lacks">What the last line of the file lacks (<see cref="LineEndRule.OwedBehind"/>); empty when it has its end.</param>
internal sealed class LineJoin(byte[] delimiter, FileStream file, bool isAlone, byte[]? owed, Func<byte[]> lacks)
{
    private bool _isOwed = owed is not null, _isLeftOpen;

    /// <summary>Where the last bytes of this connector ended; -1 before the first.</summary>
    private long _sentTo = -1;

    internal byte[] Delimiter { get; } = delimiter;

    /// <summary>Settle what stands before the bytes at <paramref name="start"/> of <paramref name="buffer"/>, whose lead is <paramref name="lead"/>.</summary>
    /// <returns>Where the bytes to send begin: at <paramref name="start"/>, before it with a delimiter, or behind it where the first bytes have nothing left to end.</returns>
    internal int Join(byte[] buffer, int start, RecordLead lead)
    {
        if (!_isOwed && (isAlone || !file.CanSeek || file.Length == _sentTo)) return start;
        byte[] end = isAlone ? owed! : lacks();   // alone: as the OPEN found it, and no other handle may ask
        if (end.Length > 0)
        {
            if (lead == RecordLead.Advance && !_isOwed) return start + Delimiter.Length - end.Length;
            if (lead == RecordLead.Overprint) start++;   // the line to return on is not the last any more
            end.CopyTo(buffer, start - end.Length);
            return start - end.Length;
        }
        return !_isLeftOpen ? start : lead switch
        {
            RecordLead.Advance => start + Delimiter.Length,
            RecordLead.Overprint => start + 1,
            _ => start,
        };
    }

    /// <summary>This connector's last bytes, which it added under commit control, ended at <paramref name="sentTo"/>, in a line that is open or not.</summary>
    internal void Follow(long sentTo, bool isLeftOpen) => (_sentTo, _isLeftOpen) = (sentTo, isLeftOpen);

    /// <summary>The bytes are in the file; <paramref name="last"/> is their last.</summary>
    internal void NoteSent(byte last)
    {
        (_isOwed, _isLeftOpen) = (false, last is not ((byte)'\n' or (byte)'\f'));
        _sentTo = file.CanSeek ? file.Position : -1;
    }
}
