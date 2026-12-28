// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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
    /// entry mutex the caller holds; <paramref name="ofKeyedFile"/> for a RELATIVE or INDEXED file's creation or capture
    /// (<see cref="FileJournal.OfKeyedFile"/>).</summary>
    internal FileJournal Begin(string hostPath, FileJournal.StartState start, bool ofKeyedFile = false)
    {
        var journal = FileJournal.Begin(Medium, hostPath, start, ofKeyedFile);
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

    /// <summary>Hold the entry mutex of the physical file at <paramref name="hostPath"/> (<see cref="HostRegionLocks.EntryMutexByte"/>),
    /// waiting for another run unit's entry step: the returned endpoint holds it until disposed. A host that cannot hold it here (a
    /// lock directory this process may not create or list, a file system that does not keep a lock file) is a refused first change: <see cref="IOException"/>, the statement's
    /// '30', with F unchanged.</summary>
    internal RegionLocks HoldEntryMutex(string hostPath)
    {
        var mutex = Medium.EntryMutex(hostPath);
        if (mutex.Hold(HostRegionLocks.EntryMutexByte, exclusive: true, wait: true) == RegionLockResult.Ok) return mutex;
        mutex.Dispose();
        throw new IOException($"the entry mutex of '{hostPath}' cannot be held: its lock directory cannot be written, or its file system does not keep a lock file (DOC-A.1-75)");
    }
}
