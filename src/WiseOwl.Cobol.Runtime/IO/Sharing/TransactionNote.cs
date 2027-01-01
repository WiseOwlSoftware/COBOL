// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The note of an open transaction that has done something beside its changes which its death must undo: an OPEN created the physical file, empty, or a paged store with new content waits beside a
/// relative or indexed file. It lies beside the file, is named by the transaction, and says which file was created. Its run unit holds it exclusively, so one that can be had is of a transaction that
/// is over: committed when a log there says so (<see cref="TransactionLogView.HasDecided"/>), and otherwise not.
/// <para>After the COMMIT the note of a creation stays until the log is removed: one that came back alone after a power failure would have a file taken away that is rightly empty.</para>
/// </summary>
internal sealed class TransactionNote : IDisposable
{
    /// <summary>A WIRE VALUE: the unit with the identity of the created file (<see cref="ChainedUnits"/>).</summary>
    private const byte CreatedUnit = (byte)'N';

    private readonly IHostMedium _medium;
    private readonly string _path;
    private readonly FileStream _held;

    private TransactionNote(IHostMedium medium, string path, FileStream held) => (_medium, _path, _held) = (medium, path, held);

    /// <summary>Make the note of transaction <paramref name="id"/> beside the physical file at <paramref name="hostPath"/>, before what it is about is done. Throws what the host refuses.</summary>
    internal static TransactionNote Create(IHostMedium medium, string hostPath, TransactionId id)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath), name = TransactionLogFormat.NoteName(id);
        return new(medium, Path.Combine(directory, name), medium.CreateHeldFile(directory, name));
    }

    /// <summary>The transaction has created the file with <paramref name="identity"/>.</summary>
    internal void TellTheCreated(PhysicalFileIdentity? identity)
    {
        byte[] payload = new byte[TransactionLogFormat.IdentityBytes], unit = new byte[ChainedUnits.Overhead + payload.Length];
        TransactionLogFormat.WriteIdentity(payload, identity);
        uint check = 0;
        ChainedUnits.Encode(unit, CreatedUnit, ref check, payload);
        _held.Position = 0;
        _held.Write(unit);
    }

    /// <summary>The transaction is over without a COMMIT, and undone: the note goes.</summary>
    internal void Remove()
    {
        try { _medium.RetireName(_path); }
        finally { _held.Dispose(); }
        _medium.RetireDirectory(Path.GetDirectoryName(_path)!);
    }

    /// <summary>Let go of the note, and leave it.</summary>
    public void Dispose() => _held.Dispose();

    // ── Those of others ───────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>End what the notes beside the physical file at <paramref name="hostPath"/> tell of transactions that are over: a created file goes unless <paramref name="isDecided"/> says that the
    /// transaction was committed, and the new content of a relative or indexed file goes. The lock of the directory is held, and nothing is left to do in its logs. Returns whether there was a
    /// note.</summary>
    internal static bool EndTheDead(IHostMedium medium, string hostPath, Predicate<TransactionId> isDecided)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath);
        bool hadOne = false;
        var living = new HashSet<string>(StringComparer.Ordinal);
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.NotePrefix))
        {
            string id = name[TransactionLogFormat.NotePrefix.Length..];
            if (medium.TakeHeldFile(Path.Combine(directory, name), out var held) is not HostFile.LockFileState.Dead || held is null)
            {
                living.Add(id);
                continue;
            }
            using (held)
            {
                hadOne = true;
                if (ReadTheCreated(held) is { } identity && TransactionId.TryParse(id, out var transaction) && !isDecided(transaction)) CreatedFile.Remove(medium, hostPath, identity);
                medium.RetireName(Path.Combine(directory, name));
            }
        }
        foreach (string name in medium.ListNames(directory, ReplacementNote.Prefix))
            if (!living.Contains(name[ReplacementNote.Prefix.Length..])) medium.RetireName(Path.Combine(directory, name));
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.NewContentPrefix))
            if (!living.Contains(name[TransactionLogFormat.NewContentPrefix.Length..])) FileChanges.RemoveNewContent(medium, Path.Combine(directory, name));
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.SpillPrefix))
        {
            if (medium.TakeHeldFile(Path.Combine(directory, name), out var held) is not HostFile.LockFileState.Dead || held is null) continue;
            using (held) medium.RetireName(Path.Combine(directory, name));
        }
        return hadOne;
    }

    /// <summary>Remove, for good, the notes of the creations that <paramref name="isDecided"/> says were committed.</summary>
    internal static void RemoveTheAnswered(IHostMedium medium, string hostPath, Predicate<TransactionId> isDecided)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath);
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.NotePrefix))
        {
            string path = Path.Combine(directory, name);
            if (!TransactionId.TryParse(name.AsSpan(TransactionLogFormat.NotePrefix.Length), out var id) || !isDecided(id)) continue;
            if (medium.TakeHeldFile(path, out var held) is not HostFile.LockFileState.Dead || held is null) continue;
            using (held) medium.RetireName(path);
        }
        medium.SyncDirectory(directory);
    }

    /// <summary>The identity of the created file; null when the note tells of none, or its run unit died before it could.</summary>
    private static PhysicalFileIdentity? ReadTheCreated(FileStream note)
    {
        PhysicalFileIdentity? identity = null;
        ChainedUnits.Read(note, 0, 0, (unit, payload) =>
        {
            if (unit.Kind == CreatedUnit && payload.Length == TransactionLogFormat.IdentityBytes) identity = TransactionLogFormat.ReadIdentity(payload);
        });
        return identity;
    }
}
