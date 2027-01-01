// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// Where the lock of a physical file's logs is, whatever name leads there: the directory that the file is in, told by its identity, because a link or a junction gives it several names, and the name
/// of the lock's own directory in it. It is known before there is a file. Whoever takes the locks of several files takes them in the order of their places, so no two programs wait for each other.
/// </summary>
/// <param name="Beside">The identity of the directory that the file is in; null where the host gives none, and its path is then in <paramref name="Name"/>.</param>
/// <param name="Name">The name of the lock's directory.</param>
internal readonly record struct LogLockPlace(PhysicalFileIdentity? Beside, string Name) : IComparable<LogLockPlace>
{
    /// <summary>The place of the lock whose directory is at the absolute path <paramref name="directory"/>.</summary>
    internal static LogLockPlace Of(string directory) =>
        HostFile.IdentityAt(Path.GetDirectoryName(directory)!) is { } beside ? new(beside, Path.GetFileName(directory)) : new(null, HostFile.PhysicalFileKey(directory));

    /// <inheritdoc/>
    public int CompareTo(LogLockPlace other) => PhysicalFileIdentity.Order(Beside, other.Beside) is not 0 and var order ? order : string.CompareOrdinal(Name, other.Name);
}

/// <summary>The locks of the directories beside physical files that one step holds: a COMMIT those of all its files, and a log that answers for several files those of the others.</summary>
internal sealed class LogLocks(IHostMedium medium) : IDisposable
{
    /// <summary>How long one waits for another program: a COMMIT takes as long as its records and syncs do.</summary>
    internal static readonly TimeSpan LongestWait = TimeSpan.FromMinutes(1);

    /// <summary>How long one waits for a lock that comes before one that is held here: its holder may be waiting for that one.</summary>
    private static readonly TimeSpan LongestWaitOutOfOrder = TimeSpan.FromMilliseconds(100);

    private readonly List<(LogLockPlace Place, LogLock Lock)> _held = [];

    /// <summary>Hold the lock of <paramref name="directory"/>. False when there is no such directory and <paramref name="makes"/> is false. A lock that is asked for out of the order of the places is
    /// waited for only briefly; then it cannot be had now (<see cref="LogLockTimeoutException"/>).</summary>
    internal bool Take(string directory, bool makes)
    {
        var place = LogLockPlace.Of(directory);
        if (_held.Exists(h => h.Place == place)) return true;
        bool isInOrder = _held.TrueForAll(h => h.Place.CompareTo(place) < 0);
        if (LogLock.Hold(medium, directory, makes, isInOrder ? LongestWait : LongestWaitOutOfOrder, joinsTheLine: isInOrder) is not { } held) return false;
        _held.Add((place, held));
        return true;
    }

    /// <summary>Hold the lock of <paramref name="directory"/> if it is there and free: nobody is waited for.</summary>
    internal bool TakeIfFree(string directory)
    {
        try
        {
            if (LogLock.Hold(medium, directory, makes: false, TimeSpan.Zero, joinsTheLine: false) is not { } held) return false;
            _held.Add((LogLockPlace.Of(directory), held));
            return true;
        }
        catch (LogLockTimeoutException) { return false; }
    }

    /// <summary>The lock of <paramref name="directory"/>, by whatever name it was taken; null when it is not held here.</summary>
    internal LogLock? Of(string directory) =>
        _held.Find(h => HostFile.PhysicalFileComparer.Equals(h.Lock.Directory, directory)).Lock ?? (LogLockPlace.Of(directory) is var place ? _held.Find(h => h.Place == place).Lock : null);

    /// <summary>Give back the lock of <paramref name="directory"/>, and remove what is left there when nothing else is.</summary>
    internal void ReleaseAndTidy(string directory)
    {
        var place = LogLockPlace.Of(directory);
        int at = _held.FindIndex(h => h.Place == place);
        if (at < 0) return;
        var held = _held[at].Lock;
        _held.RemoveAt(at);
        held.ReleaseAndTidy();
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        foreach (var (_, held) in _held) held.Dispose();
        _held.Clear();
    }
}
