// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.Versioning;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The lock file through which previews 1 and 2 hold the entry mutex on Windows, read and never made: an endpoint of this version waits for the
/// statement such a file holds the mutex for (<see cref="EntryMutex"/>). A WIRE FORMAT of those versions: the file is open with every share mode, its
/// byte 0 is locked for as long as its holder lives, and its byte 1 while the mutex is held. A lock a handle holds is mandatory, so a read of a locked
/// byte through another handle is refused, and the question takes no lock. A lock file of any other kind is refused at the open and never comes here,
/// unless its holder is dead.
/// </summary>
[SupportedOSPlatform("windows")]
internal static class ToggleLockFile
{
    private const long LifeByte = 0;
    private const long HoldByte = 1;

    /// <summary>What an opened lock file says: <paramref name="stream"/> is opened unbuffered, so each read asks the host for
    /// exactly one byte and a lock on the other byte cannot refuse it. Throws the host's other failures.</summary>
    internal static HostFile.LockFileState Read(FileStream stream)
    {
        if (!Refused(stream, LifeByte)) return HostFile.LockFileState.Dead;
        return Refused(stream, HoldByte) ? HostFile.LockFileState.Live : HostFile.LockFileState.Idle;
    }

    /// <summary>Did the host refuse to read the byte at <paramref name="at"/> because another handle holds a lock on it?</summary>
    private static bool Refused(FileStream stream, long at)
    {
        try
        {
            stream.Position = at;
            _ = stream.ReadByte();
            return false;
        }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return true; }
    }
}
