// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>The run unit's transaction as it stands: its id, and its changes to each physical file (<see cref="FileChanges"/>), found by the file's path as every table of the run unit
/// finds a physical file (<see cref="HostFile.PhysicalFileComparer"/>).</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="nextOrder">Draws the place of a file in the order in which the run unit's files are committed.</param>
internal sealed class RunUnitChanges(IHostMedium medium, Func<long> nextOrder)
{
    private readonly Dictionary<string, FileChanges> _files = new(HostFile.PhysicalFileComparer);
    private TransactionId? _id;

    /// <summary>The run unit's transaction: drawn at its first change, the same in every file.</summary>
    internal TransactionId Id => _id ??= TransactionId.Draw();

    /// <summary>The changes to every file, in the order in which the files are committed.</summary>
    internal IEnumerable<FileChanges> InOrder => _files.Values.OrderBy(f => f.Order);

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, or null when the transaction has none.</summary>
    internal FileChanges? Of(string hostPath) =>
        _files.Count == 0 || hostPath.Length == 0 ? null : _files.GetValueOrDefault(Path.GetFullPath(hostPath));

    /// <summary>The changes to the physical file at <paramref name="hostPath"/>, begun when there are none. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where
    /// the host makes no log for them: the statement is unsuccessful and has changed nothing.</summary>
    /// <param name="hostPath">The physical file's path as the connector has it.</param>
    /// <param name="organization">The organization of the connector.</param>
    /// <param name="identity">The identity of the file now; null when it is not there, or the host does not tell.</param>
    internal FileChanges Begin(string hostPath, LoggedOrganization organization, PhysicalFileIdentity? identity)
    {
        if (Of(hostPath) is { } standing) return standing;
        string full = Path.GetFullPath(hostPath);
        return _files[full] = FileChanges.Begin(medium, full, Id, organization, identity, hostPath, nextOrder());
    }

    /// <summary>The changes to one file are over, committed or rolled back, and its log is retired or left to the next entry step.</summary>
    internal void End(FileChanges changes) => _files.Remove(changes.HostPath);

    /// <summary>The run unit's transaction is over: its next change begins another.</summary>
    internal void NextTransaction() => _id = null;
}
