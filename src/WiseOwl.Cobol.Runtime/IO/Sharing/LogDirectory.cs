// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The directory in which a transaction on a physical file leaves its log, as a connector that has the file open asks for it at every fill of its input areas: whether it is there.
/// <para>Where the host counts the changes of the folder it is in (<see cref="FolderNamesWatch"/>), a directory that was not there is not looked for again until the count moves. While it is there
/// it is looked for every time: a log that comes into it changes nothing in the folder around it. The count is taken before the look, so what comes between the two is seen the next time.</para>
/// <para>A notification that comes a little late does no harm: a COMMIT makes the directory, writes the log and syncs it before it changes the first byte of the file. Nothing rests on more than
/// that.</para>
/// </summary>
internal sealed class LogDirectory : IDisposable
{
    private readonly DirectoryInfo _directory;   // has its full path, which Directory.Exists would work out each time
    private FolderNamesWatch? _watch;
    private long? _countAtTheLook;
    private bool _isThere, _hasLooked, _hasAskedForTheWatch;

    /// <summary>That of the physical file at <paramref name="fullPath"/>.</summary>
    internal LogDirectory(string fullPath) => _directory = new(SidecarLockFiles.LockDirectoryOf(fullPath));

    /// <summary>The directory's full path.</summary>
    internal string FullName => _directory.FullName;

    /// <summary>Whether it is there.</summary>
    internal bool Exists()
    {
        if (OperatingSystem.IsWindows())
        {
            if (_hasLooked && !_hasAskedForTheWatch)   // a connector that asks once needs none
            {
                _hasAskedForTheWatch = true;
                _watch = _directory.Parent is { } parent ? FolderNamesWatch.Of(parent.FullName) : null;
            }
            long? count = _watch?.Count();
            if (count is not null && count == _countAtTheLook && !_isThere) return false;
            _countAtTheLook = count;
        }
        _hasLooked = true;
        _directory.Refresh();
        return _isThere = _directory.Exists;
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        if (OperatingSystem.IsWindows()) _watch?.Dispose();
        _watch = null;
        _hasAskedForTheWatch = true;
    }
}
