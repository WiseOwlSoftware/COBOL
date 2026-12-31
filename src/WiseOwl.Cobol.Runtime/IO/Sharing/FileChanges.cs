// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The changes of the run unit's transaction to one physical file (§2023:9.1.18), which the file gets when the COMMIT is decided and not before. Every connector under commit control on
/// the file shares it and sees the file through it (<see cref="FileViewStream"/>); a connector that is not, in this run unit or another, sees the file alone.
/// <para>A ROLLBACK drops it (§2023:14.9.36.4 GR3): the file was never changed, except that a file the transaction created is there, empty, so that its file lock has something to
/// hold.</para>
/// </summary>
internal sealed class FileChanges
{
    private readonly TransactionLog _log;

    /// <summary>The changes of a transaction whose section <paramref name="log"/> has begun.</summary>
    internal FileChanges(TransactionLog log, string hostPath, long order) => (_log, Changes, HostPath, Order) = (log, log.Changes, hostPath, order);

    /// <summary>The physical file's absolute host path.</summary>
    internal string HostPath { get; }

    /// <summary>The place of the file in the order in which the run unit's files are committed.</summary>
    internal long Order { get; }

    /// <summary>What is to be done to the file.</summary>
    internal LoggedChanges Changes { get; }

    /// <summary>The log, whose last section is this transaction's until it is over (<see cref="TransactionLog.Finish"/>).</summary>
    internal TransactionLog Log => _log;

    /// <summary>Where the COMMIT put the first appended record: the file's length then, behind what ended its last line. Told by the COMMIT (<see cref="NoteApplied"/>), for the connectors
    /// that stay open and whose position is in the appended records.</summary>
    internal long? AppendedAt { get; private set; }

    /// <summary>The COMMIT wrote the changes to the file, the first appended record at <paramref name="appendedAt"/>.</summary>
    internal void NoteApplied(long appendedAt) => AppendedAt = appendedAt;

    /// <summary>The view through which the last record was added (<see cref="FileViewStream"/>): of the connectors that write a line sequential or print file, the one whose line may be open.</summary>
    internal object? LastAppender { get; set; }

    private FileStream? _alone;

    /// <summary>Hold the physical file, which the transaction removes, against every other file connector until the transaction is over (§2023:14.9.10.4 GR15's NOTE: <i>"file and record
    /// locking persists"</i>). Throws the host's sharing refusal (<see cref="HostFaultClassifier.IsSharingRefusal"/>) when another handle is on it.</summary>
    internal void HoldAlone(IHostMedium medium) =>
        _alone ??= medium.OpenConnectorStream(HostPath, FileMode.Open, FileAccess.Read, FileShare.None, FileOptions.None);

    /// <summary>Let go of what <see cref="HoldAlone"/> holds: an OPEN of the transaction takes the file, or the COMMIT removes it, or the transaction is over.</summary>
    internal void LetGo()
    {
        _alone?.Dispose();
        _alone = null;
    }

    /// <summary>Whether a connector under commit control finds the file there, which the host answers with <paramref name="isThere"/>.</summary>
    internal bool FindsTheFile(bool isThere) => isThere && Changes.Removed is null;

    /// <summary>The path of the paged store that a relative or indexed file consists of in the run unit's view; null while its own content stands.</summary>
    internal string? NewContentPath =>
        Changes.Replaced?.NewContentName is { } name ? Path.Combine(_log.Directory, name) : null;
}
