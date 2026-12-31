// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The host primitive under ISO §2023:9.1.15's file lock where <see cref="FileShare"/> cannot carry it: Linux
/// <b>open-file-description</b> byte-range locks (<c>fcntl</c> <c>F_OFD_SETLK</c> / <c>F_OFD_GETLK</c>, kernel 3.15),
/// and nothing else. The policy that uses it (which columns a connector publishes and tests) is
/// <see cref="RunUnitFileLock"/>'s, spoken to this host by <see cref="OfdColumnLockHost"/>; this class is only the
/// host's words for "hold a shared lock on byte N" and "does anybody else hold one on byte N". A host whose process
/// shape it was not written for (<see cref="Available"/> false: macOS, any other Unix) is served by
/// <see cref="SidecarColumnLockHost"/> instead.
/// <para><b>Why these locks and not .NET's.</b> .NET on Unix maps every <see cref="FileShare"/> but
/// <see cref="FileShare.None"/> onto one advisory <c>flock</c> <c>LOCK_SH</c>, which admits another run unit's
/// writer under every posture but NO OTHER; <c>FileStream.Lock</c> takes a classic <c>F_SETLK</c> lock, which the
/// kernel keys on the process and drops when any descriptor the process holds on the file closes, and this
/// runtime opens and closes bookkeeping handles on a connector's file all the time. An open-file-description
/// lock belongs to the one descriptor that took it: it conflicts with every other descriptor, in this process or
/// another, and it dies with that descriptor alone. That ownership is also what the test needs, because
/// <c>F_OFD_GETLK</c> never reports a lock the asking description holds itself, so a connector can publish its
/// own presence first and then ask whether anybody else is there (<see cref="RunUnitFileLock"/>).</para>
/// <para><b>Capability is measured, not assumed.</b> Nothing here switches on the platform
/// beyond the ABI constants below, which are a per-host fact asked in one place (the
/// <see cref="HostFaultClassifier.IsSharingRefusal"/> pattern). Whether the host actually carries the locks is what the
/// first <c>F_OFD_GETLK</c> says: <c>EINVAL</c> (a kernel before 3.15, or a host whose <c>fcntl</c> number 36 is
/// something else), <c>ENOLCK</c>/<c>EOPNOTSUPP</c> (a filesystem without byte-range locks) and a missing
/// <c>libc</c> (Windows, where <see cref="FileShare"/> is mandatory and per-access already) all answer
/// <see cref="RegionLockResult.Unavailable"/>, and the connector then has exactly the file lock its <see cref="FileShare"/> gives.
/// The constants are the Linux x86-64/arm64 values and <c>struct flock</c> is the 64-bit layout
/// (<see cref="LibC.Flock"/>); any other process shape (<see cref="HostAbi.IsLinux64"/> false) is
/// <see cref="RegionLockResult.Unavailable"/> without a call being made. The native calls themselves are
/// <see cref="LibC"/>'s, declared once for the runtime.</para>
/// </summary>
internal static class OfdRegionLocks
{
    private const int F_OFD_GETLK = 36;
    private const int F_OFD_SETLK = 37;
    private const int F_OFD_SETLKW = 38;
    private const short F_RDLCK = 0;
    private const short F_WRLCK = 1;
    private const short F_UNLCK = 2;
    private const int O_CLOEXEC = 0x80000;
    private const int O_NONBLOCK = 0x800;
    private const int EACCES = 13;
    private const int EAGAIN = 11;
    private const int EINTR = 4;
    private const int ENOLCK = 37;

    /// <summary>Open <paramref name="hostPath"/> read-only for the sole purpose of holding region locks on it,
    /// or null when this host cannot (the ABI is not Linux x86-64/arm64, the kernel lacks OFD locks, the file is
    /// absent or this process may not read it, each is the OPEN's own question to answer, never this one's).
    /// <para>The descriptor is made with <c>open(2)</c> directly and not through <see cref="FileStream"/>, because
    /// .NET would take a <c>flock</c> on it: a <c>LOCK_SH</c> that a sibling connector's own
    /// <see cref="FileShare.None"/> handle would then be refused by, in this very process. <c>O_CLOEXEC</c> keeps a
    /// <c>CALL "SYSTEM"</c> child from inheriting the description and so from outliving the CLOSE as a lock
    /// holder.</para>
    /// <para>Only a regular file is locked. A device node (<c>/dev/null</c>), a FIFO or a terminal is not a
    /// file whose bytes a second run unit can damage, and the lock lives on the inode: every run unit that
    /// assigns <c>/dev/null</c> would be arbitrated against every other on the machine. The open is
    /// <c>O_NONBLOCK</c> so that a FIFO answers at once instead of waiting for a writer that is this very program's
    /// next statement, and the kind is read from the descriptor (<c>statx</c>, whose layout is the same on every
    /// architecture, <see cref="HostFileIdentity.IsRegularFile"/>: the runtime's one reading of it) rather than guessed from the path.</para></summary>
    internal static SafeFileHandle? Open(string hostPath)
    {
        if (!HostAbi.IsLinux64) return null;
        try
        {
            int fd = LibC.Open(hostPath, LibC.O_RDONLY | O_CLOEXEC | O_NONBLOCK);
            if (fd < 0) return null;
            var handle = new SafeFileHandle(fd, ownsHandle: true);
            if (HostFileIdentity.IsRegularFile(fd)) return handle;
            handle.Dispose();
            return null;
        }
        catch (DllNotFoundException) { return null; }          // no libc under this name
    }

    /// <summary>The ABI this binding was written for: callers holding a descriptor they did not get from
    /// <see cref="Open"/> (a connector's own store handle) ask it before any native call.</summary>
    internal static bool Available => HostAbi.IsLinux64;

    /// <summary>Hold a lock on the <paramref name="length"/> bytes (one, for every byte of the region map) at <paramref name="offset"/> through <paramref name="handle"/>'s
    /// description: exclusive (incompatible with every other holder; the descriptor must be open for writing) or
    /// shared (compatible with every other shared holder, incompatible with an exclusive one). With
    /// <paramref name="wait"/> the call blocks until the byte can be had (<c>F_OFD_SETLKW</c>); without it a conflicting
    /// holder answers <see cref="RegionLockResult.Held"/> at once.</summary>
    internal static RegionLockResult Hold(SafeFileHandle handle, long offset, bool exclusive, bool wait, long length = 1)
    {
        var request = new LibC.Flock { Type = exclusive ? F_WRLCK : F_RDLCK, Whence = 0, Start = offset, Length = length };
        return Classify(handle, wait ? F_OFD_SETLKW : F_OFD_SETLK, ref request);
    }

    /// <summary>Does a description other than <paramref name="handle"/>'s hold one of the <paramref name="length"/> bytes at
    /// <paramref name="offset"/>? The question is asked as an exclusive request (<c>F_OFD_GETLK</c> with
    /// <c>F_WRLCK</c>), which any foreign holder of any kind conflicts with, or, with <paramref name="against"/> false, as a shared
    /// one, which only an exclusive holder does; nothing is taken.</summary>
    internal static RegionLockResult HeldByAnother(SafeFileHandle handle, long offset, long length = 1, bool against = true)
    {
        var request = new LibC.Flock { Type = against ? F_WRLCK : F_RDLCK, Whence = 0, Start = offset, Length = length };
        var result = Classify(handle, F_OFD_GETLK, ref request);
        return result == RegionLockResult.Ok && request.Type != F_UNLCK ? RegionLockResult.Held : result;
    }

    /// <summary>Give back every lock <paramref name="handle"/>'s description holds in
    /// [<paramref name="offset"/>, <paramref name="offset"/> + <paramref name="length"/>): explicitly, before the
    /// descriptor is closed. Closing alone releases an open-file-description lock only once every descriptor on
    /// the description is gone, and a <c>fork</c> in another thread (a <c>CALL "SYSTEM"</c>) holds a copy of this
    /// one until its <c>exec</c> closes it: the CLOSE statement would then leave the file locked for those
    /// milliseconds and a successor OPEN be refused '61' for a lock the program had already given back.</summary>
    internal static void Release(SafeFileHandle handle, long offset, long length)
    {
        var request = new LibC.Flock { Type = F_UNLCK, Whence = 0, Start = offset, Length = length };
        _ = Classify(handle, F_OFD_SETLK, ref request);
    }

    /// <summary>How many times an <c>ENOLCK</c> answer is asked in all before it stands (<see cref="Classify"/>).</summary>
    private const int LockRecordAttempts = 4;

    /// <summary>The one call of <c>fcntl</c> and the one reading of its answer, for every command: Ok, a
    /// conflict (<see cref="RegionLockResult.Held"/>), or a host that cannot carry the lock here
    /// (<see cref="RegionLockResult.Unavailable"/>), and never a transient failure read as either of the last two, because a
    /// caller reads Unavailable as "this host carries no such lock" and the dead-owner probe reads anything but Ok as an owner
    /// it may not roll back (<c>KeyedStore.OwnerOf</c>). <c>EINTR</c> (a signal delivered during the call; the .NET runtime
    /// itself signals threads to suspend them) is asked again for as long as it recurs, the POSIX idiom; <c>ENOLCK</c> (the
    /// kernel could not allocate the lock record now, or a remote locking protocol failed) is asked again up to
    /// <see cref="LockRecordAttempts"/> times in all and then stands as Unavailable, so a filesystem that never carries the
    /// lock costs a few calls, never a wait. <paramref name="request"/> is put back as the caller made it before each new
    /// attempt.</summary>
    private static RegionLockResult Classify(SafeFileHandle handle, int command, ref LibC.Flock request)
    {
        var asked = request;
        for (int attempts = 1; ; attempts++, request = asked)
        {
            int errno = Fcntl(handle, command, ref request);
            if (errno == 0) return RegionLockResult.Ok;
            if (errno is EAGAIN or EACCES) return RegionLockResult.Held;   // F_OFD_SETLK's refusal: another description holds an incompatible lock
            if (errno == EINTR) { attempts--; continue; }   // never counted: the call did not run to an answer
            if (errno == ENOLCK && attempts < LockRecordAttempts) { Thread.Yield(); continue; }
            return RegionLockResult.Unavailable;   // EINVAL (this kernel has no OFD locks), EOPNOTSUPP, ENOSYS, EBADF, a lasting ENOLCK, none of them is a conflict
        }
    }

    /// <summary>One <c>fcntl</c> through <paramref name="handle"/>'s descriptor: 0, or the call's <c>errno</c>.</summary>
    private static int Fcntl(SafeFileHandle handle, int command, ref LibC.Flock request)
    {
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            // Asked once more for its errno only when it fails: a question that is answered costs one transition to the host.
            if (command == F_OFD_GETLK && LibC.FcntlWithoutErrno((int)handle.DangerousGetHandle(), command, ref request) >= 0) return 0;
            return LibC.Fcntl((int)handle.DangerousGetHandle(), command, ref request) >= 0 ? 0 : Marshal.GetLastPInvokeError();
        }
        finally { if (added) handle.DangerousRelease(); }
    }
}
