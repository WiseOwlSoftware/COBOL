// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;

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
/// <para>Two threads: the run unit's own appends and marks records; the operating environment's signal thread only sends whole
/// records out, and from then on each WRITE sends its own (<see cref="IsEnding"/>). Everything that moves bytes to the host or changes the marks holds <see cref="_gate"/>, and an append touches only
/// bytes past the last mark, which the signal thread never reads.</para></summary>
internal sealed class RecordWriter : IDisposable
{
    private readonly object _gate = new();
    private readonly Encoding _encoding;
    private readonly int _areas;
    private readonly bool _leaveOpen;
    private readonly bool _alone;
    private readonly Func<IDisposable?> _holdAtTheEnd;
    private byte[] _buffer;

    /// <summary>The first byte not yet handed to the host; the end of the last whole record; the end of the bytes appended.</summary>
    private int _start, _whole, _end;

    /// <summary>A writer over <paramref name="stream"/>, which holds no buffer of its own.</summary>
    /// <param name="stream">The host stream.</param>
    /// <param name="encoding">The file coded character set: one byte per character, strict.</param>
    /// <param name="areaBytes">The size of the connector's input-output areas.</param>
    /// <param name="alone">No other writer can be on the file, so the end of the file is this writer's own.</param>
    /// <param name="leaveOpen">The stream outlives the writer (a CLOSE under commit control keeps the handle).</param>
    /// <param name="holdAtTheEnd">Holds what the connector holds when it sends its areas (null: nothing), for <see cref="ReleaseAll"/>, on the thread that ends the
    /// process.</param>
    public RecordWriter(Stream stream, Encoding encoding, int areaBytes, bool alone, bool leaveOpen, Func<IDisposable?> holdAtTheEnd)
    {
        BaseStream = stream;
        _encoding = encoding;
        _areas = areaBytes;
        _alone = alone;
        _leaveOpen = leaveOpen;
        _holdAtTheEnd = holdAtTheEnd;
        _buffer = new byte[areaBytes];
        if (stream is SharedAppendStream shared) shared.OwesRecords = () => HasWholeRecords;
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

    /// <summary>Whether a record of about <paramref name="bytes"/> bytes would send the areas to the host (<see cref="EndRecord"/>).</summary>
    public bool WouldSend(int bytes) => (long)_end - _start + bytes >= _areas;

    /// <summary>Whether nothing waits in the areas.</summary>
    public bool IsEmpty
    {
        get { lock (_gate) return _end == _start; }
    }

    /// <summary>Whether a record whose WRITE was successful waits in the areas. The record of the WRITE in progress is not whole before it is sent.</summary>
    private bool HasWholeRecords
    {
        get { lock (_gate) return _whole > _start; }
    }

    /// <summary>The process has been told to end (<see cref="ReleaseAll"/>). The run unit's thread executes statements until it does, and no other thread sends what they
    /// leave in the areas, so nothing stays there.</summary>
    private bool IsEnding => _isEnding || s_isEnding;

    private volatile bool _isEnding;
    private static volatile bool s_isEnding;

    /// <summary>The record is whole: it may go out, and it does when the areas are full or the process is ending. Not <paramref name="mayBeSent"/>: it stays in them, and what is in
    /// them goes out with the next record that may be sent.</summary>
    public void EndRecord(bool mayBeSent = true)
    {
        lock (_gate)
        {
            if (IsEnding)
            {
                Send(_end);
                _whole = _end;
                Compact();
                return;
            }
            if (!mayBeSent)
            {
                _whole = _end;
                return;
            }
            if (_end - _start > _areas && _whole > _start) Send(_whole);   // the records before it, in one write
            if (_end - _start >= _areas) Send(_end);                       // a record as large as the areas, alone
            _whole = _end;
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
        long at = _alone && BaseStream.CanSeek ? BaseStream.Position : -1;
        try { BaseStream.Write(_buffer, _start, to - _start); }
        catch (IOException)
        {
            RefusedBytes = to - _start;
            CutBackTo(at);
            throw;
        }
        _start = to;
    }

    /// <summary>Cut off what the host took of a refused write. A host that refuses this too leaves the part in the file, and the next
    /// OPEN EXTEND reports it ('39', and '30' for RECORD VARYING).</summary>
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
        if (_start == 0) return;
        if (_end > _start) Buffer.BlockCopy(_buffer, _start, _buffer, 0, _end - _start);
        (_whole, _end, _start) = (Math.Max(_whole, _start) - _start, _end - _start, 0);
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
        finally { if (!_leaveOpen) BaseStream.Dispose(); }
    }

    /// <summary>Forget what waits, and the writer: a ROLLBACK's discarded appends. The stream stays open.</summary>
    public void Abandon()
    {
        Live.Remove(this);
        lock (_gate) (_start, _whole, _end) = (0, 0, 0);
    }

    private bool TrySendAtTheEnd()
    {
        _isEnding = true;   // before the areas are looked at: a record that comes after the look is sent by its own WRITE
        var shared = BaseStream as SharedAppendStream;
        if (shared is not null) shared.IsEnding = true;   // a WRITE that waits in Send holds the gate
        try
        {
            if (IsEmpty) return true;
            using (_holdAtTheEnd()) return TrySendWholeRecords();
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
