// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The run unit's transaction as it stands: its id, and its changes to each physical file (<see cref="FileChanges"/>), found by any path that leads to the file
/// (<see cref="OfFull"/>). And the logs of the files that it commits to (<see cref="Logs"/>), which it keeps from one COMMIT to the next.</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="nextOrder">Draws the place of a file in the order in which the run unit came to its files.</param>
internal sealed class RunUnitChanges(IHostMedium medium, Func<long> nextOrder)
{
    /// <summary>The run unit's host medium.</summary>
    internal IHostMedium Medium { get; } = medium;

    /// <summary>For a connector no registry holds: the production medium and an order of its own.</summary>
    internal static RunUnitChanges Standalone()
    {
        long order = 0;
        return new(HostMedium.Production, () => ++order);
    }

    /// <summary>Whether a COMMIT of the run unit over the file at a path did not end, and does not end now either (<see cref="TransactionCoordinator.CannotBeUsed"/>).</summary>
    internal Func<string, bool> CannotBeUsed { get; init; } = static _ => false;

    /// <summary>Whether a connector of the run unit has the file at an absolute path open under commit control, or holds what its CLOSE kept: its next COMMIT writes to the same log.</summary>
    internal Func<string, bool> IsInUse { get; init; } = static _ => false;

    private readonly Dictionary<string, FileChanges> _files = new(HostFile.PhysicalFileComparer);
    private readonly Dictionary<PhysicalFileIdentity, FileChanges> _byIdentity = [];
    private readonly Dictionary<LogLockPlace, FileChanges> _byPlace = [];

    /// <summary>Where the paths lead by which the transaction has no changes, asked of the host once in a transaction.</summary>
    private readonly Dictionary<string, (LogLockPlace Place, PhysicalFileIdentity? Identity)> _whereTo = new(HostFile.PhysicalFileComparer);
    private TransactionId? _id;

    /// <summary>The files that the run unit leaves at the end of the COMMIT or ROLLBACK, unless it has them open then: those that it has changed or closed.</summary>
    private readonly HashSet<string> _toLeave = new(HostFile.PhysicalFileComparer);

    /// <summary>How often a connector of the run unit has come, gone, or been associated with another file.</summary>
    internal int Associations { get; private set; }

    /// <summary>A connector comes, goes, or is associated with another file.</summary>
    internal void NoteAssociation() => Associations++;

    /// <summary>The logs of the files that the run unit has committed to and has open.</summary>
    internal RunUnitLogs Logs { get; } = new(medium);

    /// <summary>The run unit's transaction: drawn at its first change, the same in every file.</summary>
    internal TransactionId Id => _id ??= TransactionId.Draw();

    /// <summary>The changes to every file, in the order in which the run unit came to them.</summary>
    internal IEnumerable<FileChanges> InOrder => _files.Values.Distinct().OrderBy(f => f.Order);

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, or null when the transaction has none.</summary>
    internal FileChanges? Of(string hostPath) =>
        _files.Count == 0 || hostPath.Length == 0 ? null : OfFull(Path.GetFullPath(hostPath));

    /// <summary><see cref="Of"/> for an absolute path. Another path leads to the same file when it is the same name in the same directory, which a link or a junction gives several paths, or a hard link.
    /// The transaction's file that is removed is that of its name only: another hard link names what the removal leaves.</summary>
    internal FileChanges? OfFull(string fullPath)
    {
        if (_files.Count == 0) return null;
        if (_files.TryGetValue(fullPath, out var changes)) return changes;
        if (!_whereTo.TryGetValue(fullPath, out var where)) _whereTo[fullPath] = where = (PlaceOf(fullPath), HostFile.IdentityAt(fullPath));
        if (!_byPlace.TryGetValue(where.Place, out changes)) changes = OfIdentity(where.Identity);
        if (changes is null) return null;
        changes.Names.Add(fullPath);
        return _files[fullPath] = changes;
    }

    private static LogLockPlace PlaceOf(string fullPath) => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(fullPath));

    private FileChanges? OfIdentity(PhysicalFileIdentity? identity) =>
        identity is { } file && _byIdentity.TryGetValue(file, out var changes) && changes.Changes.Removed is null && HostFile.IdentityAt(changes.HostPath) == file ? changes : null;

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, begun when there are none. A file that the transaction already changes by another name is that file.</summary>
    /// <param name="hostPath">The physical file's path as the connector has it.</param>
    /// <param name="identity">The identity of the file now; null when it is not there, or the host does not tell.</param>
    internal FileChanges Begin(string hostPath, PhysicalFileIdentity? identity)
    {
        if (Of(hostPath) is { } standing) return standing;
        string full = Path.GetFullPath(hostPath);
        if (OfIdentity(identity) is not { } changes)
        {
            var place = PlaceOf(full);
            changes = _byPlace[place] = new(Medium, full, nextOrder()) { FoundAt = (place, identity) };
            if (identity is { } own) _byIdentity[own] = changes;
        }
        changes.Names.Add(full);
        return _files[full] = changes;
    }

    /// <summary>The absolute paths that lead the run unit to the physical file at <paramref name="fullPath"/>: that one, and those by which the transaction has changed it.</summary>
    internal IReadOnlyList<string> NamesOf(string fullPath) =>
        OfFull(fullPath) is { } changes && HostFile.PhysicalFileComparer.Equals(changes.HostPath, fullPath) ? changes.Names : [fullPath];

    /// <summary>Create the physical file at <paramref name="hostPath"/> with <paramref name="create"/>, which refuses a file that is there. The note of the creation is made before there is a file: a
    /// host that refuses it leaves none (§2023:14.9.27.4 GR25), and the death of the run unit has it removed, but for a death between the file and what the note then says of it, which leaves
    /// the file, empty.</summary>
    internal FileStream Create(string hostPath, LoggedOrganization organization, Func<FileStream> create)
    {
        bool isNew = Of(hostPath) is null;
        string full = Path.GetFullPath(hostPath);
        string made = HostFile.CreatedAt(full, FileMode.CreateNew);   // through a link that leads to no file, its target: that is what a ROLLBACK removes again
        var changes = Begin(made, identity: null);
        if (_files.TryAdd(full, changes)) changes.Names.Add(full);
        try
        {
            var note = changes.HoldTheNote(Id);
            var file = create();
            var identity = HostFile.IdentityOf(file.SafeFileHandle);
            changes.Log.Created(identity);
            if (identity is { } own) _byIdentity[own] = changes;   // from here on a link that named no file leads to this one
            _whereTo.Clear();
            // What the transaction had to do to a file that is not there any more is not to be done to this one.
            if (!isNew) changes.Log.Replaced(new(organization, Length: 0, NewContentName: null));
            try { note.TellTheCreated(identity); }
            catch
            {
                file.Dispose();
                changes.LetGo();
                CreatedFile.Remove(Medium, changes.HostPath, identity);
                throw;
            }
            return file;
        }
        catch when (isNew)
        {
            changes.RemoveTheNote();
            End(changes);
            throw;
        }
    }

    /// <summary>The changes to one file are over: they are in it, or rolled back. Its log stays for the next COMMIT, or is let go of by <see cref="LeaveTheClosed"/>.</summary>
    internal void End(FileChanges changes)
    {
        foreach (string path in changes.Names) _files.Remove(path);
        _byPlace.Remove(changes.FoundAt.Place);
        foreach (var identity in new[] { changes.FoundAt.Identity, changes.Changes.Created?.Identity })   // of a file that was removed and created anew there are two
            if (identity is { } own && ReferenceEquals(_byIdentity.GetValueOrDefault(own), changes)) _byIdentity.Remove(own);
        if (_files.Count == 0) _whereTo.Clear();
        _toLeave.Add(changes.HostPath);
        changes.Dispose();
    }

    /// <summary>The run unit has closed the physical file at <paramref name="hostPath"/>.</summary>
    internal void Release(string hostPath)
    {
        if (hostPath.Length == 0 || (Logs.IsEmpty && _files.Count == 0)) return;
        string full = Path.GetFullPath(hostPath);
        if (OfFull(full) is { } changes) _toLeave.Add(changes.HostPath);   // at the end of the transaction
        else if (Logs.Has(full) || _toLeave.Contains(full))
        {
            _toLeave.Add(full);
            LeaveWhatIsClosed(full);
        }
    }

    /// <summary>A COMMIT or ROLLBACK is over, and what every CLOSE kept is given back: let go of the logs of the files that the run unit has open no more.</summary>
    internal void LeaveTheClosed()
    {
        foreach (string path in _toLeave.ToArray())
            if (!LeaveWhatIsClosed(path) && Logs.Has(path) && !_files.ContainsKey(path) && !CannotBeUsed(path)) _toLeave.Remove(path);   // open: its CLOSE comes back to it
    }

    private bool LeaveWhatIsClosed(string full)
    {
        if (_files.ContainsKey(full) || IsInUse(full) || CannotBeUsed(full)) return false;
        if (Logs.Has(full)) Logs.Leave(full);
        else if (Directory.Exists(SidecarLockFiles.LockDirectoryOf(full))) PendingCommits.Leave(Medium, full);   // another program has looked beside the file while the transaction had its notes there
        return _toLeave.Remove(full);
    }

    /// <summary>The run unit ends: changes that are not committed are dropped, and what its death would leave beside the files is left to the entry step of the next program.</summary>
    internal void Leave()
    {
        var open = _files.Keys.ToHashSet(HostFile.PhysicalFileComparer);
        foreach (var changes in InOrder.ToArray()) changes.Dispose();
        _files.Clear();
        _byIdentity.Clear();
        _byPlace.Clear();
        _whereTo.Clear();
        _toLeave.Clear();
        foreach (string path in Logs.Paths)
            if (open.Contains(path)) Logs.Abandon(path);
            else Logs.Leave(path);
        _id = null;
    }

    /// <summary>The run unit's transaction is over: its next change begins another.</summary>
    internal void NextTransaction()
    {
        _id = null;
        _whereTo.Clear();
    }
}

/// <summary>The logs of the files to which a run unit commits, by the absolute path of the file, from its first COMMIT to a file until it has the file open no more. While it is a user of a log nobody
/// removes it, so a COMMIT in a loop makes and removes no name.</summary>
internal sealed class RunUnitLogs(IHostMedium medium)
{
    private readonly Dictionary<string, TransactionLog> _logs = new(HostFile.PhysicalFileComparer);

    internal bool IsEmpty => _logs.Count == 0;

    /// <summary>Whether the run unit has the log of the file at the absolute path <paramref name="hostPath"/>.</summary>
    internal bool Has(string hostPath) => _logs.ContainsKey(hostPath);

    internal IReadOnlyList<string> Paths => [.. _logs.Keys];

    /// <summary>The log of the file with <paramref name="identity"/> at the absolute path <paramref name="hostPath"/>, whose directory's lock is among <paramref name="locks"/>; made when there is none.</summary>
    /// <param name="hostPath">The file's absolute path.</param>
    /// <param name="identity">The identity of the file.</param>
    /// <param name="locks">The locks that the caller holds.</param>
    /// <param name="wasKept">Whether the run unit has used the log since it opened the file.</param>
    internal TransactionLog Of(string hostPath, PhysicalFileIdentity? identity, LogLocks locks, out bool wasKept)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath), path = Path.Combine(directory, TransactionLogFormat.LogName(identity));
        wasKept = _logs.TryGetValue(hostPath, out var log) && log.Path == path && log.HasItsName;
        if (wasKept)
        {
            log!.HeldBy(locks);
            return log;
        }
        Abandon(hostPath);
        log = TransactionLog.Open(medium, path, locks) ?? TransactionLog.Create(medium, directory, identity, locks);
        log.BecomeUser();
        return _logs[hostPath] = log;
    }

    /// <summary>The run unit is done with the file: what its COMMITs did is brought to the medium, and the log goes when nobody else uses it (<see cref="PendingCommits.Leave"/>).</summary>
    internal void Leave(string hostPath)
    {
        if (!_logs.TryGetValue(hostPath, out var log)) return;
        try
        {
            using var locks = new LogLocks(medium);
            if (locks.Take(SidecarLockFiles.LockDirectoryOf(hostPath), makes: false))
            {
                // This run unit knows of the other files of its COMMITs that they have their changes.
                using var keeper = new LogKeeper(medium, hostPath, locks, log);
                if (keeper.CatchUp() is PendingCommit.None && log.Sections.Count > 0) keeper.Checkpoint();
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the log stays, and says what is left to do
        Abandon(hostPath);
        PendingCommits.Leave(medium, hostPath);
        if (!File.Exists(log.Path)) DoubtfulSyncs.Forget(DoubtfulSyncs.KeyOf(log.Identity, hostPath));
    }

    /// <summary>Let go of the log, and leave it.</summary>
    internal bool Abandon(string hostPath)
    {
        if (!_logs.Remove(hostPath, out var log)) return false;
        log.StopBeingUser();
        log.Dispose();
        return true;
    }
}
