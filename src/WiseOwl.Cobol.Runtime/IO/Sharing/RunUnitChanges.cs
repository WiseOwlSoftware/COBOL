// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The run unit's transaction as it stands: its id, and its changes to each physical file (<see cref="FileChanges"/>), found by the file's path as every table of the run unit
/// finds a physical file (<see cref="HostFile.PhysicalFileComparer"/>). It keeps the log of each file from one transaction to the next, so that a COMMIT in a loop makes and removes no
/// name.</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="nextOrder">Draws the place of a file in the order in which the run unit's files are committed.</param>
internal sealed class RunUnitChanges(IHostMedium medium, Func<long> nextOrder)
{
    /// <summary>A log longer than this whose transaction is over is replaced by a new one.</summary>
    private const long LongestKeptLog = 16 * 1024 * 1024;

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

    private readonly Dictionary<string, FileChanges> _files = new(HostFile.PhysicalFileComparer);
    private readonly Dictionary<string, TransactionLog> _logs = new(HostFile.PhysicalFileComparer);
    private TransactionId? _id;

    /// <summary>The run unit's transaction: drawn at its first change, the same in every file.</summary>
    internal TransactionId Id => _id ??= TransactionId.Draw();

    /// <summary>The changes to every file, in the order in which the files are committed.</summary>
    internal IEnumerable<FileChanges> InOrder => _files.Values.OrderBy(f => f.Order);

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, or null when the transaction has none.</summary>
    internal FileChanges? Of(string hostPath) =>
        _files.Count == 0 || hostPath.Length == 0 ? null : OfFull(Path.GetFullPath(hostPath));

    /// <summary><see cref="Of"/> for an absolute path.</summary>
    internal FileChanges? OfFull(string fullPath) => _files.GetValueOrDefault(fullPath);

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, begun when there are none. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where
    /// the host makes no log for them: the statement is unsuccessful and has changed nothing.</summary>
    /// <param name="hostPath">The physical file's path as the connector has it.</param>
    /// <param name="organization">The organization of the connector.</param>
    /// <param name="identity">The identity of the file now; null when it is not there, or the host does not tell.</param>
    internal FileChanges Begin(string hostPath, LoggedOrganization organization, PhysicalFileIdentity? identity)
    {
        if (Of(hostPath) is { } standing) return standing;
        string full = Path.GetFullPath(hostPath);
        if (_logs.GetValueOrDefault(full) is { Length: > LongestKeptLog }) RemoveLog(full);
        if (!_logs.TryGetValue(full, out var log)) _logs[full] = log = TransactionLog.Create(Medium, full);
        log.Begin(new(Id, organization, identity, hostPath));
        return _files[full] = new(log, full, nextOrder());
    }

    /// <summary>Create the physical file at <paramref name="hostPath"/> with <paramref name="create"/>, which refuses a file that is there. The log says so before there is a file: a run unit
    /// that is killed at any moment leaves no file that nothing accounts for, and a log that the host refuses leaves none either (§2023:14.9.27.4 GR25). The identity follows with the next
    /// unit that is sent; without it, an empty file at the path that nobody has open is the one.</summary>
    internal FileStream Create(string hostPath, LoggedOrganization organization, Func<FileStream> create)
    {
        bool isNew = Of(hostPath) is null;
        var changes = Begin(hostPath, organization, identity: null);
        try
        {
            if (isNew)
            {
                changes.Log.Created(null);
                changes.Log.Send();
            }
            var file = create();
            changes.Log.Created(HostFile.IdentityOf(file.SafeFileHandle));
            // What the transaction had to do to a file that is not there any more is not to be done to this one.
            if (!isNew) changes.Log.Replaced(new(organization, ContentSignature.Of(file), NewContentName: null));
            return file;
        }
        catch when (isNew)
        {
            End(changes, isInUse: false);
            throw;
        }
    }

    /// <summary>The changes to one file are over and its log says so (<see cref="TransactionLog.Finish"/>). The log is kept while <paramref name="isInUse"/>, for the next transaction, and
    /// removed otherwise.</summary>
    internal void End(FileChanges changes, bool isInUse)
    {
        _files.Remove(changes.HostPath);
        changes.LetGo();
        if (!isInUse) RemoveLog(changes.HostPath);
    }

    /// <summary>The run unit has the physical file at <paramref name="hostPath"/> open no more: remove its log, unless a transaction on the file is still open.</summary>
    internal void Release(string hostPath)
    {
        if (_logs.Count == 0 || hostPath.Length == 0) return;
        string full = Path.GetFullPath(hostPath);
        if (!_files.ContainsKey(full)) RemoveLog(full);
    }

    /// <summary>The run unit ends: a log whose transaction is not over stays, for the entry step of the next program, and the others go.</summary>
    internal void Leave()
    {
        foreach (var (path, log) in _logs)
            if (_files.ContainsKey(path)) log.Abandon();
            else Remove(log);
        foreach (var changes in _files.Values) changes.LetGo();
        _logs.Clear();
        _files.Clear();
        _id = null;
    }

    /// <summary>The run unit's transaction is over: its next change begins another.</summary>
    internal void NextTransaction() => _id = null;

    private void RemoveLog(string full)
    {
        if (_logs.Remove(full, out var log)) Remove(log);
    }

    /// <summary>A log that is over and that the host does not give up is left to the entry step, which finds nothing to do in it.</summary>
    private static void Remove(TransactionLog log)
    {
        try { log.Remove(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { log.Abandon(); }
    }
}
