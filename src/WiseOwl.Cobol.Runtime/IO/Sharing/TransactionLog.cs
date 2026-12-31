// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// A transaction log (<see cref="TransactionLogFormat"/>) and what its last section says (<see cref="Changes"/>): the run unit's own, or that of a run unit which died
/// (<see cref="TakeOver"/>). Whoever has it holds it exclusively, so a log that can be had is one whose owner is dead.
/// <para>Units are appended through a buffer and are not synced: before the COMMIT nobody needs them but this run unit. <see cref="Sync"/> makes them durable. A write that the host
/// refuses leaves in the buffer what earlier statements put there, and withdraws the unit of the statement in progress, which is unsuccessful.</para>
/// </summary>
internal sealed class TransactionLog : ITransactionLogBytes
{
    private const int BufferBytes = 64 * 1024;

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly byte[] _buffer = new byte[BufferBytes];

    /// <summary>How many bytes of the log are in the file, and how many bytes of <see cref="_buffer"/> wait to follow them.</summary>
    private long _sent;
    private int _waiting;

    /// <summary>The check of the last unit (<see cref="ChainedUnits"/>).</summary>
    private uint _check;

    /// <summary>The file may have bytes behind <see cref="_sent"/>, of a write that did not end or was refused. They can be whole units, so they are cut off before anything is appended or
    /// synced.</summary>
    private bool _hasTornEnd;

    /// <summary>The last sync of the file was refused (<see cref="WriteAgain"/>).</summary>
    private bool _wasSyncRefused;

    /// <summary>The names of the log and of its directory are on the medium.</summary>
    private bool _nameIsDurable;

    /// <summary>What was last read back from the file, so that a reader of small records does not ask the host for each.</summary>
    private byte[]? _window;
    private long _windowAt;
    private int _windowLength;

    /// <summary>Where the request to commit begins and the check of the unit before it, while that request is the last unit; null otherwise.</summary>
    private (long At, uint CheckBefore)? _request;

    private TransactionLog(IHostMedium medium, string path, FileStream file)
    {
        (_medium, Path, _file) = (medium, path, file);
        Changes = new(this);
    }

    /// <summary>The log's own path.</summary>
    internal string Path { get; }

    /// <summary>The directory the log is in, beside the physical file.</summary>
    internal string Directory => System.IO.Path.GetDirectoryName(Path)!;

    /// <summary>What the last section says. A log without a whole header says nothing (<see cref="LoggedChanges.Header"/> is null).</summary>
    internal LoggedChanges Changes { get; private set; }

    /// <summary>The bytes of the log.</summary>
    internal long Length => _sent + _waiting;

    /// <summary>Whether this process may append to the log. It may not where the log of a dead run unit belongs to a user whose files it can only read.</summary>
    internal bool CanAppend => _file.CanWrite;

    /// <summary>Make a log for the physical file at the absolute path <paramref name="hostPath"/>. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where the host
    /// makes none, or cannot hold it against another program.</summary>
    internal static TransactionLog Create(IHostMedium medium, string hostPath)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath), name = TransactionLogFormat.DrawLogName();
        return new(medium, System.IO.Path.Combine(directory, name), medium.CreateTransactionLog(directory, name));
    }

    /// <summary>Take over the log at <paramref name="path"/> if its owner is dead, without waiting: <see cref="HostFile.LockFileState.Dead"/> with <paramref name="log"/>, which is the caller's
    /// to <see cref="Remove"/> or <see cref="Abandon"/>. Any other answer is <see cref="IHostMedium.TakeTransactionLog"/>'s, and
    /// <see cref="HostFile.LockFileState.Unobservable"/> also when the host does not give the log's bytes, which says nothing about the transaction.</summary>
    internal static HostFile.LockFileState TakeOver(IHostMedium medium, string path, out TransactionLog? log)
    {
        log = null;
        var state = medium.TakeTransactionLog(path, out var file);
        if (state is not HostFile.LockFileState.Dead) return state;
        var taken = new TransactionLog(medium, path, file!);
        try { taken.ReadUnits(); }
        catch (IOException)
        {
            taken.Abandon();
            return HostFile.LockFileState.Unobservable;
        }
        log = taken;
        return state;
    }

    private void ReadUnits()
    {
        (_sent, _check) = ChainedUnits.Read(_file, 0, 0, (unit, payload) =>
        {
            if ((Unit)unit.Kind is Unit.Header) Changes = new(this);
            Changes.Take((Unit)unit.Kind, payload, unit.PayloadAt);
        });
        _hasTornEnd = _file.Length > _sent;
    }

    // ── The transaction and its changes ───────────────────────────────────────────────────────────────────────────

    /// <summary>Begin the section of the run unit's next transaction, which is <see cref="Changes"/> from then on. The one before is finished.</summary>
    internal void Begin(TransactionLogHeader header)
    {
        if (Changes is { Header: not null, IsFinished: false }) throw new InvalidOperationException("the log's transaction is not over");
        Append(Unit.Header, LoggedChanges.Encode(header));
    }

    /// <summary>An OPEN created the file, empty, with <paramref name="identity"/>.</summary>
    internal void Created(PhysicalFileIdentity? identity) => AppendIdentity(Unit.Created, identity);

    /// <summary>The content is replaced: what the transaction did to it before is void.</summary>
    internal void Replaced(LoggedReplacement replacement)
    {
        Span<byte> head = stackalloc byte[1 + ContentSignature.Bytes];
        head[0] = (byte)replacement.Organization;
        replacement.Before.WriteTo(head[1..]);
        Append(Unit.Replaced, head, Encoding.UTF8.GetBytes(replacement.NewContentName ?? ""));
    }

    /// <summary>The file with <paramref name="identity"/> is removed.</summary>
    internal void Removed(PhysicalFileIdentity? identity) => AppendIdentity(Unit.Removed, identity);

    private void AppendIdentity(Unit kind, PhysicalFileIdentity? identity)
    {
        Span<byte> payload = stackalloc byte[TransactionLogFormat.IdentityBytes];
        TransactionLogFormat.WriteIdentity(payload, identity);
        Append(kind, payload);
    }

    /// <summary>What ends the file's last line before the first appended record.</summary>
    internal void LineEnd(LineEndRule rule) => Append(Unit.LineEnd, rule.ToPayload());

    /// <summary>One more record behind the last one, as its bytes go into the file.</summary>
    internal void Appended(ReadOnlySpan<byte> record) => Append(Unit.Append, record);

    /// <summary>Appended record <paramref name="number"/> is rewritten: <paramref name="record"/> is all of it, as long as before.</summary>
    internal void AppendedAgain(int number, ReadOnlySpan<byte> record)
    {
        Span<byte> head = stackalloc byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(head, number);
        Append(Unit.AppendAgain, head, record);
    }

    /// <summary>The bytes at <paramref name="offset"/> of the file, <paramref name="before"/>, in the record with number <paramref name="ordinal"/>, are rewritten to
    /// <paramref name="after"/>, which has as many.</summary>
    internal void Rewritten(long offset, long ordinal, ReadOnlySpan<byte> before, ReadOnlySpan<byte> after)
    {
        Span<byte> head = stackalloc byte[LoggedChanges.RewriteHeadBytes];
        BinaryPrimitives.WriteInt64LittleEndian(head, offset);
        BinaryPrimitives.WriteInt64LittleEndian(head[8..], ordinal);
        BinaryPrimitives.WriteInt32LittleEndian(head[16..], before.Length);
        Append(Unit.Rewrite, head, before, after);
    }

    // ── The COMMIT and its end ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The transaction asks to commit: with no <paramref name="decisionPath"/> the next <see cref="Sync"/> that returns is the decision (§2023:14.9.7.4 GR3), else the decide file
    /// at that absolute path has it.</summary>
    internal void Ask(string? decisionPath)
    {
        Span<byte> head = stackalloc byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(head, Changes.Units);
        byte[] path = Encoding.UTF8.GetBytes(decisionPath ?? "");
        uint before = _check;
        Append(Unit.Asked, head, path);
        _request = (Length - ChainedUnits.Overhead - head.Length - path.Length, before);
    }

    /// <summary>Take the request back, which is still the last unit, so that no one who reads the log finds it: the COMMIT was refused, and the transaction stands as it was. Throws
    /// <see cref="IOException"/> when the host refuses: nobody can then say whether the request is on the medium.</summary>
    internal void Withdraw()
    {
        if (_request is not var (at, before)) throw new InvalidOperationException("the request to commit is not the last unit");
        if (at >= _sent) _waiting = (int)(at - _sent);
        else (_sent, _waiting, _windowLength, _hasTornEnd) = (at, 0, 0, true);
        (_check, _request) = (before, null);
        Changes.WithdrawTheRequest();
        Sync();
    }

    /// <summary>The appended records go, behind <paramref name="lead"/>, into the <paramref name="length"/> bytes at <paramref name="offset"/> of the file, which
    /// <paramref name="random"/> marks (<see cref="LoggedSpace"/>).</summary>
    internal void Space(long offset, long length, ReadOnlySpan<byte> random, ReadOnlySpan<byte> lead)
    {
        Span<byte> head = stackalloc byte[LoggedChanges.SpaceHeadBytes];
        BinaryPrimitives.WriteInt64LittleEndian(head, offset);
        BinaryPrimitives.WriteInt64LittleEndian(head[8..], length);
        random[..LoggedSpace.RandomBytes].CopyTo(head[16..]);
        Append(Unit.Space, head, lead);
    }

    /// <summary>The space is durable.</summary>
    internal void SpaceDurable() => Append(Unit.SpaceDurable, default);

    /// <summary>The space is given back: append and sync this before the file is cut.</summary>
    internal void SpaceGivenBack() => Append(Unit.SpaceGivenBack, default);

    /// <summary>Records of others that stood at <paramref name="offset"/> of the replaced content follow the appended ones.</summary>
    internal void Others(long offset, ReadOnlySpan<byte> records)
    {
        Span<byte> head = stackalloc byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(head, offset);
        Append(Unit.Others, head, records);
    }

    /// <summary>The transaction is over here, committed or rolled back.</summary>
    internal void Finish() => Append(Unit.Finished, default);

    /// <summary>Make every unit so far durable, whoever wrote it, with the names of the log and of its directory. Throws <see cref="IOException"/> when the host refuses a write or a
    /// sync.</summary>
    internal void Sync()
    {
        Send();
        CutTornEnd();
        if (_wasSyncRefused) WriteAgain();
        _wasSyncRefused = true;
        _file.Flush(flushToDisk: true);
        _wasSyncRefused = false;
        if (_nameIsDurable) return;
        _medium.SyncDirectory(Directory);
        _medium.SyncDirectory(System.IO.Path.GetDirectoryName(Directory)!);
        _nameIsDurable = true;
    }

    /// <summary>Write all of the log where it stands: an operating system may forget what a refused sync did not write, and answer the next sync with success.</summary>
    private void WriteAgain()
    {
        byte[] piece = new byte[(int)Math.Min(_sent, 1024 * 1024)];
        for (long at = 0; at < _sent; at += piece.Length)
        {
            var part = piece.AsSpan(0, (int)Math.Min(piece.Length, _sent - at));
            _file.Position = at;
            _file.ReadExactly(part);
            _file.Position = at;
            _file.Write(part);
        }
    }

    /// <summary>Remove the log, and its directory when nothing else is in it. It is held until its name is gone, so nobody takes it for a dead owner's.</summary>
    internal void Remove()
    {
        _medium.RetireName(Path);
        Abandon();
        _medium.RetireDirectory(Directory);
    }

    /// <summary>Close the log and leave it where it is, for whoever finishes the COMMIT.</summary>
    internal void Abandon() => _file.Dispose();

    // ── The bytes ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Append one unit whose payload is the three parts, and take it into <see cref="Changes"/>. A refusal leaves the log as it was before the unit.</summary>
    private void Append(Unit kind, ReadOnlySpan<byte> first, ReadOnlySpan<byte> second = default, ReadOnlySpan<byte> third = default)
    {
        int length = checked(ChainedUnits.Overhead + first.Length + second.Length + third.Length);
        if (length > _buffer.Length - _waiting) Send();
        long at = Length;
        bool isBuffered = length <= _buffer.Length;
        var unit = isBuffered ? _buffer.AsSpan(_waiting, length) : new byte[length];
        uint check = _check;
        ChainedUnits.Encode(unit, (byte)kind, ref check, first, second, third);
        if (isBuffered) _waiting += length;
        else
        {
            WriteAt(_sent, unit);
            _sent += length;
        }
        (_check, _request) = (check, null);
        if (kind is Unit.Header) Changes = new(this);
        Changes.Take(kind, unit[ChainedUnits.HeadBytes..^ChainedUnits.CheckBytes], at + ChainedUnits.HeadBytes);
    }

    /// <summary>Send what waits in the buffer to the host. A refusal leaves it there.</summary>
    internal void Send()
    {
        if (_waiting == 0) return;
        WriteAt(_sent, _buffer.AsSpan(0, _waiting));
        _sent += _waiting;
        _waiting = 0;
    }

    /// <summary>Write at <paramref name="position"/>, where the log ends.</summary>
    private void WriteAt(long position, ReadOnlySpan<byte> bytes)
    {
        CutTornEnd();
        _hasTornEnd = true;
        _file.Position = position;
        _file.Write(bytes);
        _hasTornEnd = false;
    }

    private void CutTornEnd()
    {
        if (!_hasTornEnd || !CanAppend) return;
        _file.SetLength(_sent);
        _hasTornEnd = false;
    }

    /// <inheritdoc/>
    public void Read(long position, Span<byte> into)
    {
        while (into.Length > 0)
        {
            int taken;
            if (position >= _sent)
            {
                taken = into.Length;
                _buffer.AsSpan((int)(position - _sent), taken).CopyTo(into);
            }
            else if (into.Length >= BufferBytes)
            {
                taken = (int)Math.Min(into.Length, _sent - position);
                _file.Position = position;
                _file.ReadExactly(into[..taken]);
            }
            else
            {
                if (_window is null || position < _windowAt || position >= _windowAt + _windowLength) FillWindow(position);
                taken = (int)Math.Min(into.Length, _windowAt + _windowLength - position);
                _window.AsSpan((int)(position - _windowAt), taken).CopyTo(into);
            }
            position += taken;
            into = into[taken..];
        }
    }

    /// <summary>What was sent is not changed while it stands, so the window stays true.</summary>
    private void FillWindow(long position)
    {
        _window ??= new byte[BufferBytes];
        _windowLength = 0;
        _file.Position = position;
        int length = (int)Math.Min(_window.Length, _sent - position);
        _file.ReadExactly(_window, 0, length);
        (_windowAt, _windowLength) = (position, length);
    }
}
