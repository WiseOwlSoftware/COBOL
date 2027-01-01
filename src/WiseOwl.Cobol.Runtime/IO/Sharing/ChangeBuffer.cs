// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The changes of the run unit's open transaction to one file, and their bytes: in memory, and in a private file beside the physical one when they are many. Nobody else reads them. A run unit that
/// dies leaves at most that file, which means nothing (<see cref="PendingCommits"/> removes it).
/// <para>A statement whose bytes the host refuses has changed nothing: <see cref="Changes"/> gets a change once its bytes are kept.</para>
/// </summary>
internal sealed class ChangeBuffer(IHostMedium medium, string hostPath) : ITransactionLogBytes, IDisposable
{
    /// <summary>How many bytes are held in memory before they go to the private file.</summary>
    private const int LargestInMemory = 1024 * 1024;

    private byte[] _memory = new byte[1024];
    private int _held;

    /// <summary>The private file, and how many bytes are in it: those before the ones in memory.</summary>
    private FileStream? _spill;
    private string? _spillPath;
    private long _spilled;

    /// <summary>What was last read back from the file, so that a reader of small records does not ask the host for each.</summary>
    private byte[]? _window;
    private long _windowAt;
    private int _windowLength;

    /// <summary>What the transaction has done to the file.</summary>
    internal LoggedChanges Changes => field ??= new(this);

    /// <summary>An OPEN created the file, empty, with <paramref name="identity"/>.</summary>
    internal void Created(PhysicalFileIdentity? identity) => Changes.NoteCreated(new(identity));

    /// <summary>The file that the transaction created is gone again.</summary>
    internal void NotCreated() => Changes.NoteNotCreated();

    /// <summary>The content is replaced: what the transaction did to it before is void.</summary>
    internal void Replaced(LoggedReplacement replacement) => Changes.NoteReplaced(replacement);

    /// <summary>The file <paramref name="removed"/> is removed, or the symbolic link that leads to it.</summary>
    internal void Removed(LoggedFile removed) => Changes.NoteRemoved(removed);

    /// <summary>The file is not removed after all: an OPEN of the transaction gives its store new content.</summary>
    internal void NotRemoved() => Changes.NoteNotRemoved();

    /// <inheritdoc cref="LoggedChanges.NoteNewFile"/>
    internal void NewFile(LoggedNewFile? newFile) => Changes.NoteNewFile(newFile);

    /// <summary>How the records of the file lie in it.</summary>
    internal void Form(RecordForm form) => Changes.NoteForm(form);

    /// <summary>What ends the file's last record before the first appended one.</summary>
    internal void LineEnd(LineEndRule rule) => Changes.NoteLineEnd(rule);

    /// <summary>One more record behind the last one, as its bytes go into the file.</summary>
    internal void Appended(ReadOnlySpan<byte> record) => Changes.AddAppended(Keep(record), record.Length);

    /// <summary>Appended record <paramref name="number"/> is rewritten: <paramref name="record"/> is all of it, as long as before.</summary>
    internal void AppendedAgain(int number, ReadOnlySpan<byte> record) => Changes.MoveAppended(number, Keep(record));

    /// <summary>The bytes at <paramref name="offset"/> of the file, <paramref name="before"/>, in the record with number <paramref name="ordinal"/>, are rewritten to
    /// <paramref name="after"/>, which has as many.</summary>
    internal void Rewritten(long offset, long ordinal, ReadOnlySpan<byte> before, ReadOnlySpan<byte> after) =>
        Changes.AddRewrite(new(offset, ordinal, Keep(before, after), before.Length));

    /// <summary>Keep the bytes of <paramref name="first"/> and <paramref name="second"/>, one behind the other, and say where they are.</summary>
    private long Keep(ReadOnlySpan<byte> first, ReadOnlySpan<byte> second = default)
    {
        int length = checked(first.Length + second.Length);
        if (length > LargestInMemory - _held && _held > 0) Spill();
        if (length > _memory.Length - _held) Array.Resize(ref _memory, Math.Max(_held + length, Math.Min(2 * _memory.Length, LargestInMemory)));
        first.CopyTo(_memory.AsSpan(_held));
        second.CopyTo(_memory.AsSpan(_held + first.Length));
        long at = _spilled + _held;
        _held += length;
        return at;
    }

    private void Spill()
    {
        if (_spill is null)
        {
            string directory = SidecarLockFiles.LockDirectoryOf(hostPath), name = TransactionLogFormat.SpillPrefix + Guid.NewGuid().ToString("N");
            try { _spill = medium.CreateHeldFile(directory, name); }
            catch (UnauthorizedAccessException e) { throw new IOException(e.Message, e); }
            _spillPath = Path.Combine(directory, name);
        }
        _spill.Position = _spilled;
        _spill.Write(_memory.AsSpan(0, _held));
        _spilled += _held;
        _held = 0;
    }

    /// <inheritdoc/>
    public void Read(long position, Span<byte> into)
    {
        while (into.Length > 0)
        {
            int taken;
            if (position >= _spilled)
            {
                taken = into.Length;
                _memory.AsSpan((int)(position - _spilled), taken).CopyTo(into);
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

    /// <summary>Kept bytes never change, so the window stays true.</summary>
    private void FillWindow(long position)
    {
        _window ??= new byte[64 * 1024];
        _windowLength = 0;
        _spill!.Position = position;
        int length = (int)Math.Min(_window.Length, _spilled - position);
        _spill.ReadExactly(_window, 0, length);
        (_windowAt, _windowLength) = (position, length);
    }

    /// <summary>The transaction is over: nobody needs the bytes any more.</summary>
    public void Dispose()
    {
        if (_spill is null) return;
        try { medium.RetireName(_spillPath!); }
        finally { _spill.Dispose(); }
        medium.RetireDirectory(Path.GetDirectoryName(_spillPath!)!);
        _spill = null;
    }
}
