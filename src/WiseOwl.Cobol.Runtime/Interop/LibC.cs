// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// ⛔ THE RUNTIME'S ONE BINDING OF THE C LIBRARY ON UNIX (kb/Work PB6542, PB6550): every <c>libc</c> function the runtime
/// calls is declared here once, source-generated (<see cref="LibraryImportAttribute"/>, so the marshalling is compiled, not
/// built at run time, and the trimmer and the AOT compiler see it), with its string marshalling (UTF-8) and its library
/// search stated in the declaration. These are the host's WORDS only; what an answer MEANS (a lock that is Unavailable, a
/// sync that was refused, an identity the host cannot tell) is decided by the class that asks: <c>HostFile</c>,
/// <c>HostFileIdentity</c>, <c>OfdRegionLocks</c>, <c>McsSocketDirectory</c>.
/// <para><b>Search path.</b> <see cref="DllImportSearchPath.SafeDirectories"/> leaves the application's own directory out of
/// the probe (on Unix the only flag the loader reads is <see cref="DllImportSearchPath.AssemblyDirectory"/>), so a
/// <c>libc</c> planted beside the application is never the one loaded; the system's is found as before.</para>
/// <para>A function whose declaration is specific to one process shape says so; its caller asks <see cref="HostAbi"/>
/// first. A host with no <c>libc</c> under this name answers <see cref="DllNotFoundException"/> at the call, which each
/// caller reads as "this host cannot".</para>
/// </summary>
internal static partial class LibC
{
    private const string Library = "libc";

    /// <summary><c>O_RDONLY</c>, 0 on every Unix this runtime runs on.</summary>
    internal const int O_RDONLY = 0;

    /// <summary>Linux <c>struct flock</c> on a 64-bit process (<see cref="HostAbi.IsLinux64"/>):
    /// <c>{ short l_type; short l_whence; off_t l_start; off_t l_len; pid_t l_pid; }</c>, 32 bytes with its padding.
    /// ⛔ <c>Size = 32</c> IS THE NATIVE SIZE AND IS LOAD-BEARING (kb/Work PB6544): <c>fcntl</c> copies the WHOLE struct back
    /// (the kernel writes <c>l_pid</c> on <c>F_OFD_GETLK</c>), so a smaller managed struct would let it write past the
    /// argument into the caller's frame. <c>l_pid</c> is never read here (an open-file-description lock has no owning
    /// process to report, and the kernel writes -1), so it has no field and the size carries it;
    /// <c>OfdFlockLayoutDriftTests</c> pins the size and the offsets.</summary>
    [StructLayout(LayoutKind.Sequential, Size = 32)]
    internal struct Flock
    {
        public short Type;
        public short Whence;
        public long Start;
        public long Length;
    }

    /// <summary><c>open(2)</c> with no mode argument: <paramref name="flags"/> must not include <c>O_CREAT</c> (the variadic
    /// mode is then never read, so the fixed signature is right on Apple's arm64 too). A descriptor, or -1 with
    /// <c>errno</c>.</summary>
    [LibraryImport(Library, EntryPoint = "open", SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Open(string path, int flags);

    /// <summary><c>close(2)</c>.</summary>
    [LibraryImport(Library, EntryPoint = "close", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Close(int fd);

    /// <summary><c>fsync(2)</c>.</summary>
    [LibraryImport(Library, EntryPoint = "fsync", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fsync(int fd);

    /// <summary><c>fcntl(2)</c> with a <see cref="Flock"/> argument — the record-lock commands. ⛔ LINUX 64-BIT ONLY
    /// (<see cref="HostAbi.IsLinux64"/>): <c>fcntl</c> is variadic, which this fixed signature calls correctly on Linux
    /// x86-64 and arm64 and NOT on Apple's arm64, and <see cref="Flock"/> is that host's layout.</summary>
    [LibraryImport(Library, EntryPoint = "fcntl", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fcntl(int fd, int command, ref Flock request);

    /// <summary><c>statx(2)</c> into <paramref name="buffer"/> (at least <c>sizeof(struct statx)</c>, 256 bytes; the struct's
    /// layout is the same on every architecture). ⛔ LINUX ONLY, and glibc 2.28 or later: an older libc answers
    /// <see cref="EntryPointNotFoundException"/>.</summary>
    [LibraryImport(Library, EntryPoint = "statx", SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Statx(int dirfd, string path, int flags, uint mask, Span<byte> buffer);

    /// <summary><c>geteuid(2)</c>: the effective user id. It cannot fail.</summary>
    [LibraryImport(Library, EntryPoint = "geteuid")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial uint Geteuid();
}
