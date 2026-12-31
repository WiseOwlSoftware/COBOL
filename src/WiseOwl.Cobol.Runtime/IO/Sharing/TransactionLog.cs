// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The log of the run unit's own transaction on one physical file (<see cref="TransactionLogFormat"/>), and what it says (<see cref="Changes"/>). The run unit holds the file exclusively
/// for the life of the transaction (<see cref="IHostMedium.CreateTransactionLog"/>), so whoever else can open it knows that the owner is dead.
/// <para>Changes are appended through a buffer and are not synced: before the COMMIT nobody needs them but this run unit. <see cref="Ask"/> sends and syncs them. A write of the buffer
/// that the host refuses leaves in it what earlier statements put there, and withdraws the unit of the statement in progress, which is unsuccessful.</para>
/// </summary>
internal sealed class TransactionLog : ITransactionLogBytes
{
    private const int BufferBytes = 64 * 1024;

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly byte[] _buffer = new byte[BufferBytes];
    private readonly IncrementalHash _hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);

    /// <summary>How many bytes of the log are in the file, how many units precede the next one, and how many bytes of <see cref="_buffer"/> wait.</summary>
    private long _sent, _units;
    private int _waiting;

    /// <summary>What was last read back from the file, so that a reader of small records does not ask the host for each.</summary>
    private byte[]? _window;
    private long _windowAt;
    private int _windowLength;

    /// <summary>Where the request to commit begins, once one was made (<see cref="Ask"/>); -1 before.</summary>
    private long _askedAt = -1;

    private TransactionLog(IHostMedium medium, string directory, TransactionId id, FileStream file)
    {
        (_medium, Directory, Id, _file) = (medium, directory, id, file);
        Changes = new(this);
    }

    /// <summary>The directory the log is in, beside the physical file.</summary>
    internal string Directory { get; }

    internal TransactionId Id { get; }

    /// <summary>What the units so far say.</summary>
    internal LoggedChanges Changes { get; }

    internal string Path => System.IO.Path.Combine(Directory, TransactionLogFormat.LogName(Id));

    /// <summary>Begin the log of transaction <paramref name="id"/> on the physical file at the absolute path <paramref name="hostPath"/>. Throws <see cref="IOException"/> or
    /// <see cref="UnauthorizedAccessException"/> where the host makes none, or cannot hold it against another program: the statement is unsuccessful and has changed nothing.</summary>
    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="hostPath">The physical file's absolute path.</param>
    /// <param name="id">The run unit's transaction.</param>
    /// <param name="organization">The organization of the connector that makes the first change.</param>
    /// <param name="identity">The physical file's identity now; null when there is no file yet, or the host does not tell.</param>
    /// <param name="programsPath">The path as the program gave it.</param>
    internal static TransactionLog Begin(IHostMedium medium, string hostPath, TransactionId id, LoggedOrganization organization, PhysicalFileIdentity? identity, string programsPath)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath);
        var log = new TransactionLog(medium, directory, id, medium.CreateTransactionLog(directory, TransactionLogFormat.LogName(id)));
        var header = new TransactionLogHeader(id, organization, identity, programsPath);
        log.Append(Unit.Header, EncodeHeader(header));
        log.Changes.NoteHeader(header);
        return log;
    }

    private static byte[] EncodeHeader(TransactionLogHeader header)
    {
        int fixedPart = TransactionLogFormat.Magic.Length + sizeof(ushort) + TransactionId.Bytes + 1 + TransactionLogFormat.IdentityBytes;
        byte[] payload = new byte[fixedPart + Encoding.UTF8.GetByteCount(header.Path)];
        var rest = payload.AsSpan();
        TransactionLogFormat.Magic.CopyTo(rest);
        rest = rest[TransactionLogFormat.Magic.Length..];
        BinaryPrimitives.WriteUInt16LittleEndian(rest, TransactionLogFormat.Version);
        rest = rest[sizeof(ushort)..];
        header.Id.WriteTo(rest);
        rest = rest[TransactionId.Bytes..];
        rest[0] = (byte)header.Organization;
        TransactionLogFormat.WriteIdentity(rest[1..], header.Identity);
        Encoding.UTF8.GetBytes(header.Path, rest[(1 + TransactionLogFormat.IdentityBytes)..]);
        return payload;
    }

    // ── The changes ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>An OPEN created the file, empty, with <paramref name="identity"/>.</summary>
    internal void Created(PhysicalFileIdentity? identity)
    {
        Append(Unit.Created, EncodeIdentity(identity));
        Changes.NoteCreated(identity);
    }

    /// <summary>The content is replaced: what the transaction did to it before is void.</summary>
    internal void Replaced(LoggedReplacement replacement)
    {
        Span<byte> payload = stackalloc byte[1 + ContentSignature.Bytes];
        payload[0] = (byte)replacement.Organization;
        replacement.Before.WriteTo(payload[1..]);
        Append(Unit.Replaced, payload);
        Changes.NoteReplaced(replacement);
    }

    /// <summary>The file with <paramref name="identity"/> is removed.</summary>
    internal void Removed(PhysicalFileIdentity? identity)
    {
        Append(Unit.Removed, EncodeIdentity(identity));
        Changes.NoteRemoved(identity);
    }

    private static byte[] EncodeIdentity(PhysicalFileIdentity? identity)
    {
        byte[] payload = new byte[TransactionLogFormat.IdentityBytes];
        TransactionLogFormat.WriteIdentity(payload, identity);
        return payload;
    }

    /// <summary>What ends the file's last line before the first appended record.</summary>
    internal void LineEnd(LineEndRule rule)
    {
        Append(Unit.LineEnd, rule.ToPayload());
        Changes.NoteLineEnd(rule);
    }

    /// <summary>One more record behind the last one, as its bytes go into the file.</summary>
    internal void Appended(ReadOnlySpan<byte> record) => Changes.NoteAppend(Append(Unit.Append, record), record.Length);

    /// <summary>Appended record <paramref name="number"/> is rewritten: <paramref name="record"/> is all of it.</summary>
    internal void AppendedAgain(int number, ReadOnlySpan<byte> record)
    {
        Span<byte> head = stackalloc byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(head, number);
        Changes.NoteAppendAgain(number, Append(Unit.AppendAgain, head, record) + head.Length);
    }

    /// <summary>The bytes at <paramref name="offset"/> of the file, <paramref name="before"/>, are rewritten to <paramref name="after"/>, which has as many.</summary>
    internal void Rewritten(long offset, ReadOnlySpan<byte> before, ReadOnlySpan<byte> after)
    {
        Span<byte> head = stackalloc byte[12];
        BinaryPrimitives.WriteInt64LittleEndian(head, offset);
        BinaryPrimitives.WriteInt32LittleEndian(head[8..], before.Length);
        Changes.NoteRewrite(new(offset, Append(Unit.Rewrite, head, before, after) + head.Length, before.Length));
    }

    // ── The request to commit ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Ask for the COMMIT: everything in the log is sent and synced with the request behind it, and so are the names of the log and of its directory. With no
    /// <paramref name="decisionPath"/> the return of this call is the decision (§2023:14.9.7.4 GR3). Throws <see cref="IOException"/> when the host refuses a write or a sync; the caller
    /// then withdraws the request (<see cref="Withdraw"/>), and has not committed once that is acknowledged.</summary>
    internal void Ask(string? decisionPath)
    {
        Send();
        byte[] path = decisionPath is null ? [] : Encoding.UTF8.GetBytes(decisionPath);
        byte[] payload = new byte[8 + SHA256.HashSizeInBytes + path.Length];
        BinaryPrimitives.WriteInt64LittleEndian(payload, _units);
        _hash.GetCurrentHash(payload.AsSpan(8));
        path.CopyTo(payload, 8 + SHA256.HashSizeInBytes);
        _askedAt = _sent;
        byte[] unit = new byte[TransactionLogFormat.UnitOverhead + payload.Length];
        Encode(unit, Unit.Asked, payload, default, default);
        WriteAt(_sent, unit);
        _file.Flush(flushToDisk: true);
        _medium.SyncDirectory(Directory);
        _medium.SyncDirectory(System.IO.Path.GetDirectoryName(Directory)!);
        Changes.NoteAsked(new(decisionPath));
    }

    /// <summary>Take the request back, so that no one who reads the log finds it: the COMMIT was refused. The transaction stands as it was. Throws <see cref="IOException"/> when the host
    /// refuses: nobody can then say whether the request is on the medium.</summary>
    internal void Withdraw()
    {
        if (_askedAt < 0) return;
        _file.SetLength(_askedAt);
        _file.Flush(flushToDisk: true);
        _askedAt = -1;
        Changes.NoteAsked(null);
    }

    /// <summary>The transaction is over: close the log and remove it, and the new content of a keyed file, and the directory when nothing else is in it. A death before the last step
    /// leaves names that the next entry step removes.</summary>
    internal void Retire()
    {
        _medium.RetireName(Path);
        Abandon();
        string content = System.IO.Path.Combine(Directory, TransactionLogFormat.NewContentName(Id));
        if (_hadNewContent) _medium.RetireName(content);
        _medium.RetireDirectory(Directory);
    }

    /// <summary>Whether the transaction ever had a new content for a keyed file: a later unit may have voided it.</summary>
    private bool _hadNewContent;

    /// <summary>Note that <see cref="TransactionLogFormat.NewContentName"/> was made.</summary>
    internal void NoteNewContent() => _hadNewContent = true;

    /// <summary>Close the log and leave it where it is, for whoever finishes the COMMIT.</summary>
    internal void Abandon()
    {
        _file.Dispose();
        _hash.Dispose();
    }

    // ── The bytes ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Append one unit whose payload is the three parts; returns where the payload begins. A refusal leaves the log as it was before the unit.</summary>
    private long Append(Unit kind, ReadOnlySpan<byte> first, ReadOnlySpan<byte> second = default, ReadOnlySpan<byte> third = default)
    {
        int length = checked(TransactionLogFormat.UnitOverhead + first.Length + second.Length + third.Length);
        if (length > _buffer.Length - _waiting) Send();
        long at = _sent + _waiting;
        if (length > _buffer.Length)
        {
            byte[] unit = new byte[length];
            Encode(unit, kind, first, second, third);
            WriteAt(_sent, unit);
            _hash.AppendData(unit);
            _sent += length;
        }
        else
        {
            Encode(_buffer.AsSpan(_waiting, length), kind, first, second, third);
            _waiting += length;
        }
        _units++;
        return at + TransactionLogFormat.UnitHeadBytes;
    }

    private static void Encode(Span<byte> unit, Unit kind, ReadOnlySpan<byte> first, ReadOnlySpan<byte> second, ReadOnlySpan<byte> third)
    {
        unit[0] = (byte)kind;
        BinaryPrimitives.WriteInt32LittleEndian(unit[1..], first.Length + second.Length + third.Length);
        var rest = unit[TransactionLogFormat.UnitHeadBytes..];
        first.CopyTo(rest);
        second.CopyTo(rest[first.Length..]);
        third.CopyTo(rest[(first.Length + second.Length)..]);
        int checkedBytes = unit.Length - TransactionLogFormat.ChecksumBytes;
        BinaryPrimitives.WriteUInt32LittleEndian(unit[checkedBytes..], PageHeader.Crc32C(unit[..checkedBytes]));
    }

    /// <summary>Send what waits in the buffer to the host. A refusal leaves it there.</summary>
    private void Send()
    {
        if (_waiting == 0) return;
        var waiting = _buffer.AsSpan(0, _waiting);
        WriteAt(_sent, waiting);
        _hash.AppendData(waiting);
        _sent += _waiting;
        _waiting = 0;
    }

    /// <summary>Write at <paramref name="position"/>, where the log ends; what the host took of a write it refused is cut off, or written over by the next one.</summary>
    private void WriteAt(long position, ReadOnlySpan<byte> bytes)
    {
        try
        {
            _file.Position = position;
            _file.Write(bytes);
        }
        catch (IOException)
        {
            try { if (_file.Length > position) _file.SetLength(position); }
            catch (IOException) { }
            throw;
        }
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

    /// <summary>What was sent is never changed, so the window stays true.</summary>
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
