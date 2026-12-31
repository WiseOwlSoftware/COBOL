// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The run unit's transaction journals:
/// one per physical file, told by its absolute host path, owned by the run unit's registry
/// (<see cref="FileRegistry"/>) and not by any connector (the holder file is the registry's, held from the first change to
/// the retirement whatever the connector does) so a connector that is closed, displaced or associated with another file
/// leaves its file's transaction standing for the COMMIT, the ROLLBACK and the run unit's end. Each carries its place in the order
/// of the run unit's open files (<see cref="StoreTable.NextOrder"/>), the one order a COMMIT and a ROLLBACK reach the keyed and the
/// the journaled files in. It also carries the run unit's <see cref="IHostMedium"/>, which every covered connector and every
/// journal of the run unit writes through.
/// </summary>
internal sealed class FileJournals(IHostMedium medium, Func<long> nextOrder)
{
    /// <summary>The run unit's host medium.</summary>
    internal IHostMedium Medium { get; } = medium;

    private readonly Dictionary<string, (FileJournal Journal, long Order)> _open = new(HostFile.PhysicalFileComparer);

    /// <summary>A table for a connector no registry holds (a unit test's standalone connector): the production medium, its own
    /// order.</summary>
    internal static FileJournals Standalone()
    {
        long order = 0;
        return new FileJournals(HostMedium.Production, () => ++order);
    }

    /// <summary>The run unit's open transaction on the physical file at <paramref name="hostPath"/>, or null.</summary>
    internal FileJournal? Of(string hostPath) =>
        hostPath.Length > 0 && _open.TryGetValue(Path.GetFullPath(hostPath), out var open) ? open.Journal : null;

    /// <summary>Begin the run unit's transaction on <paramref name="hostPath"/> (<see cref="FileJournal.Begin"/>), under the
    /// entry mutex <paramref name="mutex"/> the caller holds; <paramref name="ofKeyedFile"/> for a RELATIVE or INDEXED file's creation or capture
    /// (<see cref="FileJournal.OfKeyedFile"/>).</summary>
    internal FileJournal Begin(string hostPath, FileJournal.StartState start, EntryMutex? mutex, bool ofKeyedFile = false)
    {
        var journal = FileJournal.Begin(Medium, hostPath, start, mutex, ofKeyedFile);
        _open[journal.HostPath] = (journal, nextOrder());
        return journal;
    }

    /// <summary>The transaction on <paramref name="journal"/>'s file is over (committed, or rolled back and retired).</summary>
    internal void End(FileJournal journal) => _open.Remove(journal.HostPath);

    /// <summary>Withdraw <paramref name="journal"/>, begun by an OPEN that is unsuccessful with the file not affected
    /// (<see cref="FileJournal.Withdraw"/>); it stays open when the medium refuses the withdrawal.</summary>
    internal void Withdraw(FileJournal journal)
    {
        journal.Withdraw();
        if (journal.Retired) End(journal);
    }

    /// <summary>Every open transaction with its place in the order of the run unit's open files.</summary>
    internal IEnumerable<(FileJournal Journal, long Order)> Open => _open.Values;

    // ── Unsent records ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The run unit's connectors that hold the byte of unsent records on their file's entry mutex (<see cref="EntryMutex.HoldUnsent"/>).</summary>
    private readonly HashSet<SequentialConnector> _unsent = [];

    /// <summary><paramref name="connector"/> has come to have unsent records, or has none any more.</summary>
    internal void NoteUnsent(SequentialConnector connector, bool has)
    {
        if (has) _unsent.Add(connector); else _unsent.Remove(connector);
    }

    /// <summary>Whether a connector of the run unit has unsent records for the physical file of <paramref name="asking"/>.</summary>
    internal bool HasUnsent(SequentialConnector asking) => _unsent.Count != 0 && UnsentOf(asking).Any();

    /// <summary>Send the records of the run unit's connectors that keep a transaction from the end of a file: those of the physical file of
    /// <paramref name="asking"/>, or all of them (null). One that the host refuses stays and goes on keeping the transaction. No entry mutex is held by the caller: each send
    /// takes the one of its file.</summary>
    internal void SendUnsent(SequentialConnector? asking = null)
    {
        if (_unsent.Count == 0) return;
        foreach (var connector in UnsentOf(asking).ToArray()) connector.SendWaitingRecords();
    }

    private IEnumerable<SequentialConnector> UnsentOf(SequentialConnector? asking) => asking is null ? _unsent
        : _unsent.Where(connector => HostFile.PhysicalFileComparer.Equals(Path.GetFullPath(connector.HostPath), Path.GetFullPath(asking.HostPath))
            || AreOneFile(connector.FileLock, asking.FileLock));

    /// <summary>Whether two handles are on one physical file, which two names may have (a hard link).</summary>
    private static bool AreOneFile(FileStream? one, FileStream? other) => one is not null && other is not null
        && HostFile.IdentityOf(one.SafeFileHandle) is { } identity && HostFile.IdentityOf(other.SafeFileHandle) == identity;

    /// <summary>The run unit's connectors that claim the end of a file for its transaction (<see cref="EndClaim.Kind.Transaction"/>).</summary>
    private readonly HashSet<SequentialConnector> _claiming = [];

    /// <summary><paramref name="connector"/> has claimed the end of its file for the run unit's transaction, or has given it up.</summary>
    internal void NoteClaim(SequentialConnector connector, bool has)
    {
        if (has) _claiming.Add(connector); else _claiming.Remove(connector);
    }

    /// <summary>Whether it is this run unit's own transaction that has claimed the end of <paramref name="file"/>. No other run unit's has then.</summary>
    internal bool ClaimsTheEndOf(FileStream file) => _claiming.Any(connector => AreOneFile(connector.HandleForCommit, file));

    /// <summary>Hold the entry mutex of the physical file at <paramref name="hostPath"/> (<see cref="EntryMutex"/>),
    /// waiting for another run unit's entry step: the returned endpoint holds it until disposed. A host that cannot hold it here (a
    /// lock directory this process may not create or list, a file system that does not keep a lock file) is a refused first change: <see cref="IOException"/>, the statement's
    /// '30', with F unchanged.</summary>
    internal EntryMutex HoldEntryMutex(string hostPath)
    {
        var mutex = Medium.EntryMutex(hostPath);
        if (mutex.Hold(exclusive: true) == RegionLockResult.Ok) return mutex;
        mutex.Dispose();
        throw new IOException($"the entry mutex of '{hostPath}' cannot be held: its lock directory cannot be written, or its file system does not keep a lock file (DOC-A.1-75)");
    }
}
