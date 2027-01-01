// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The host medium a RUN unit's sequential files, the logs of its transactions and its message devices are written through:
/// the roles of <see cref="HostFile"/> that change a
/// file or a name (the connector's own read and write handles, the bookkeeping handle, a log's transient files, the
/// lock directory and its holders, the removal of a file and the sync of a directory) made instance-scoped
/// on the run unit (<see cref="FileRegistry.Medium"/>), exactly as <c>Store.RunUnitPageMedium</c> is the production
/// <c>Store.IPageMedium</c> of the keyed store.
/// <para>Why a seam. The rules of a transaction's log are promises about what a process death, a refused write
/// or sync, and a power loss leave on the medium, at every operation. This seam lets them be tried over real bytes,
/// framings and checksums: the test medium logs every operation, refuses the n-th, dies at it, or loses every write not
/// synced, and the streams it hands out count their writes, syncs and truncations as operations
/// (<see cref="FileStream.Flush(bool)"/> is the sync). The production medium is <see cref="HostMedium.Production"/>, which is
/// <see cref="HostFile"/> and nothing else, so <c>SharedExtendOpenDriftTests</c>' ban on every other host-path open under
/// <c>Runtime/IO</c> keeps the seam complete, and the sequential connector and
/// the logs never reach past it.</para>
/// </summary>
internal interface IHostMedium
{
    /// <summary><see cref="HostFile.OpenConnectorStream"/>: a connector's own read or read-write handle.</summary>
    FileStream OpenConnectorStream(string hostPath, FileMode mode, FileAccess access, FileShare share, FileOptions options);

    /// <summary><see cref="HostFile.OpenConnectorWriteStream"/>: a connector's own write stream.</summary>
    Stream OpenConnectorWriteStream(string hostPath, FileMode mode, FileAccess access, FileShare share);

    /// <summary><see cref="HostFile.OpenAuxiliary"/>: a short-lived bookkeeping handle.</summary>
    FileStream OpenAuxiliary(string hostPath, FileMode mode, FileAccess access);

    /// <summary><see cref="HostFile.OpenTransient"/>: a journal's record or before file.</summary>
    FileStream OpenTransient(string path, FileMode mode, FileAccess access);

    /// <summary><see cref="SidecarLockFiles.CreateHeldFile"/>: the log of the run unit's own transaction on a file, held exclusively until it is closed.</summary>
    FileStream CreateHeldFile(string directory, string name);

    /// <summary><see cref="HostFile.TakeHeldFile"/>: the log of a transaction whose owner is dead, held exclusively from then on.</summary>
    HostFile.LockFileState TakeHeldFile(string path, out FileStream? log);

    /// <summary><see cref="HostFile.OpenRerunDevice"/>: the device of a RERUN clause's integer-1 RECORDS form, opened to append one
    /// rerun point.</summary>
    FileStream OpenRerunDevice(string hostPath);

    /// <summary><see cref="HostFile.OpenMessageDevice"/>: the file of a message device, opened to write a statement's messages or to cut it.</summary>
    FileStream OpenMessageDevice(string hostPath, FileMode mode);

    /// <summary>Whether operations on different files may be made on several threads at once.</summary>
    bool AllowsSeveralThreads { get; }

    /// <summary>This start of the machine (<see cref="HostBoot.Id"/>); null where it cannot be told from another.</summary>
    Guid? BootId { get; }

    /// <summary>Whether what is in <paramref name="directory"/> can be lost while this machine runs (<see cref="HostBoot.IsKeptByAnotherMachine"/>).</summary>
    bool IsKeptByAnotherMachine(string directory);

    /// <summary>Remove the physical file <paramref name="hostPath"/> (a DELETE FILE, a rollback of a creation). Throws what
    /// <see cref="File.Delete"/> throws: a removal the host refuses is the statement's to report.</summary>
    void DeleteFile(string hostPath);

    /// <summary>Give the file at <paramref name="from"/> the path <paramref name="to"/>, on the same volume, in the place of a file that is there: in one step, so the path leads to one of the two whatever
    /// happens. What has the file open keeps it.</summary>
    void MoveFile(string from, string to);

    /// <summary><see cref="HostFile.SyncDirectory"/>.</summary>
    void SyncDirectory(string directory);

    /// <summary>The names in <paramref name="directory"/> that begin with <paramref name="prefix"/>; empty when the directory
    /// does not exist. Throws <see cref="UnauthorizedAccessException"/> for a directory this process may not list.</summary>
    IReadOnlyList<string> ListNames(string directory, string prefix);

    /// <summary><see cref="SidecarLockFiles.Publish"/> of a holder whose published name is <paramref name="name"/>, answering the
    /// publication's <see cref="RegionLockResult"/> and not a bare "no holder", because its two ways to fail are different findings.
    /// <see cref="RegionLockResult.Ok"/>: published, in <paramref name="holder"/>.
    /// <see cref="RegionLockResult.Unavailable"/>: the host takes no lock here (a filesystem that does not hold the advisory lock,
    /// or no directory beside which to hold one). <see cref="RegionLockResult.Held"/>: every try lost its race, a failure to
    /// publish that says nothing about the host. <paramref name="holder"/> is null unless <c>Ok</c>.</summary>
    RegionLockResult PublishHolder(string directory, string name, out SidecarLockFiles.LockFileHolder? holder);

    /// <summary><see cref="HostFile.ProbeLockFile"/>.</summary>
    HostFile.LockFileState ProbeHolder(string path);

    /// <summary><see cref="SidecarLockFiles.Retire"/>: a lock-directory file removed so that no prober meets it delete-pending.</summary>
    void RetireName(string path);

    /// <summary><see cref="SidecarLockFiles.RetireDirectory"/>: the lock directory removed once it is empty.</summary>
    void RetireDirectory(string directory);
}
