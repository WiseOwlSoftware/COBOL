// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>The production <see cref="IHostMedium"/>: <see cref="HostFile"/>, <see cref="SidecarLockFiles"/> and
/// <see cref="HostRegionLocks"/>, unchanged.</summary>
internal sealed class HostMedium : IHostMedium
{
    /// <summary>The one production medium; it holds no state.</summary>
    internal static readonly HostMedium Production = new();

    private HostMedium() { }

    public FileStream OpenConnectorStream(string hostPath, FileMode mode, FileAccess access, FileShare share, FileOptions options) =>
        HostFile.OpenConnectorStream(hostPath, mode, access, share, options);

    public Stream OpenConnectorWriteStream(string hostPath, FileMode mode, FileAccess access, FileShare share) =>
        HostFile.OpenConnectorWriteStream(hostPath, mode, access, share);

    public FileStream OpenAuxiliary(string hostPath, FileMode mode, FileAccess access) => HostFile.OpenAuxiliary(hostPath, mode, access);

    public FileStream OpenTransient(string path, FileMode mode, FileAccess access) => HostFile.OpenTransient(path, mode, access);

    public FileStream CreateTransactionLog(string directory, string name) => SidecarLockFiles.CreateTransactionLog(directory, name, HostFile.CreateTransactionLog);

    public HostFile.LockFileState TakeTransactionLog(string path, out FileStream? log) => HostFile.TakeTransactionLog(path, HostFile.OpenTransactionLog, out log);

    public FileStream OpenRerunDevice(string hostPath) => HostFile.OpenRerunDevice(hostPath);

    public FileStream OpenMessageDevice(string hostPath, FileMode mode) => HostFile.OpenMessageDevice(hostPath, mode);

    public bool AllowsSeveralThreads => true;

    public void Rename(string path, string kept)
    {
        File.Move(path, kept);
        HostFile.SyncDirectory(Path.GetDirectoryName(kept)!);
    }

    public void DeleteFile(string hostPath) => File.Delete(hostPath);

    public void SyncDirectory(string directory) => HostFile.SyncDirectory(directory);

    public IReadOnlyList<string> ListNames(string directory, string prefix)
    {
        try { return [.. Directory.EnumerateFileSystemEntries(directory, prefix + "*").Select(p => Path.GetFileName(p))]; }
        catch (DirectoryNotFoundException) { return []; }
    }

    public RegionLockResult PublishHolder(string directory, string name, out SidecarLockFiles.LockFileHolder? holder) =>
        SidecarLockFiles.Publish(directory, _ => name, out holder);

    public HostFile.LockFileState ProbeHolder(string path) => HostFile.ProbeLockFile(path);

    public void RetireName(string path) => SidecarLockFiles.Retire(path);

    public void RetireDirectory(string directory) => SidecarLockFiles.RetireDirectory(directory);

    public EntryMutex EntryMutex(string hostPath) => Host.EntryMutex.For(hostPath);
}
