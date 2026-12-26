// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// ⛔ A LOCK FILE THAT IS HELD AND GIVEN BACK IN PLACE, for a holder that takes and gives back one byte once per statement
/// (<see cref="SidecarRegionLocks.ParkingForPath"/>) on a host whose share modes are mandatory (Windows,
/// <see cref="HostFile.ShareModesAreMandatory"/>). A parked plain holder costs two renames of its file per statement, and a rename
/// is a journaled metadata operation under the volume's lock and every filter on the path: SQ214A's 4,000 WRITEs made about
/// 8,000 of them, and in a gate that saturates the volume each took long enough that the program was killed after 120 s
/// (five captured stacks of the killed programs, every one inside the rename). This holder renames nothing after its publication.
/// <para><b>Two bytes, both locked EXCLUSIVELY through the holder's own handle, which is opened with every share mode.</b> Byte 0
/// is the holder's LIFE: locked from before publication until the handle closes, so the kernel drops it with a killed process
/// and a prober reads a file whose byte 0 is free as <see cref="HostFile.LockFileState.Dead"/>, to be swept. Byte 1 is the HOLD:
/// locked while the byte it stands for is held, unlocked (<see cref="Release"/>) when it is given back and locked again
/// (<see cref="Hold"/>) when it is taken. A prober opens the file with every share mode and READS the two bytes
/// (<see cref="Read"/>): a lock a handle holds is mandatory, so a read of a locked byte through another handle is refused with
/// ERROR_LOCK_VIOLATION, and the probe takes no lock of its own that could make a holder's lock attempt lose. Byte 0 readable:
/// Dead. Byte 0 refused and byte 1 refused: Live, a holder. Byte 0 refused and byte 1 readable: Idle, alive and holding nothing.</para>
/// <para>The publish-then-test protocol is unchanged: <see cref="SidecarLockFiles.Publish"/> publishes the file under the holder's
/// name, locked on both bytes, and the hold's look at the other holders follows; the name of a toggling holder is the one it was
/// published under, for as long as it lives. The file is two bytes long so that both ranges lie inside it. A plain holder's file
/// (share mode Delete only) is refused at the open and reads Live exactly as before, so toggling and plain holders of one byte
/// see each other.</para>
/// </summary>
[SupportedOSPlatform("windows")]
internal static class ToggleLockFile
{
    private const long LifeByte = 0;
    private const long HoldByte = 1;

    /// <summary>Make <paramref name="handle"/>, a new lock file opened by <see cref="HostFile.OpenToggleLockHolder"/>, a toggling holder's:
    /// two bytes long, with its life byte and hold byte locked. A host that carries no byte-range lock leaves them unlocked, which the
    /// publication's own probe reads as <see cref="HostFile.LockFileState.Dead"/> and answers <see cref="RegionLockResult.Unavailable"/>.</summary>
    internal static void Establish(FileStream stream)
    {
        stream.Write(new byte[2]);   // unbuffered (the stream is opened with a buffer of one byte)
        WindowsByteRangeLocks.Lock(stream.SafeFileHandle, LifeByte, 1, exclusive: true, wait: false);
        WindowsByteRangeLocks.Lock(stream.SafeFileHandle, HoldByte, 1, exclusive: true, wait: false);
    }

    /// <summary>Give the hold back: unlock the hold byte. The life byte stays locked.</summary>
    internal static bool Release(SafeFileHandle handle)
    {
        WindowsByteRangeLocks.Unlock(handle, HoldByte, 1);
        return true;
    }

    /// <summary>Take the hold again: lock the hold byte.</summary>
    internal static bool Hold(SafeFileHandle handle) =>
        WindowsByteRangeLocks.Lock(handle, HoldByte, 1, exclusive: true, wait: false) == RegionLockResult.Ok;

    /// <summary>What an opened lock file says (class remarks): <paramref name="stream"/> is opened UNBUFFERED, so each read asks the host for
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
