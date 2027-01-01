// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// The runtime's one binding of the C library on unix: every <c>libc</c> function the runtime
/// calls is declared here once, source-generated (<see cref="LibraryImportAttribute"/>, so the marshalling is compiled, not
/// built at run time, and the trimmer and the AOT compiler see it), with its string marshalling (UTF-8) and its library
/// search stated in the declaration. These are the host's words only; what an answer means (a lock that is Unavailable, a
/// sync that was refused, an identity the host cannot tell) is decided by the class that asks: <c>HostFile</c>,
/// <c>HostFileIdentity</c>, <c>OfdRegionLocks</c>, <c>McsSocketDirectory</c>.
/// <para><b>Search path.</b> <see cref="DllImportSearchPath.SafeDirectories"/> leaves the application's own directory out of
/// the probe (on Unix the only flag the loader reads is <see cref="DllImportSearchPath.AssemblyDirectory"/>), so a
/// <c>libc</c> planted beside the application is never the one loaded; the system's is found by the usual search.</para>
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
    /// <c>Size = 32</c> is the native size and is load-bearing: <c>fcntl</c> copies the whole struct back
    /// (the kernel writes <c>l_pid</c> on <c>F_OFD_GETLK</c>), so a smaller managed struct would let it write past the
    /// argument into the caller's frame. <c>l_pid</c> is never read here (an open-file-description lock has no owning
    /// process to report, and the kernel writes -1), so it has no field and the size carries it;
    /// <c>NativeBindingHomeDriftTests</c> pins the size and the offsets.</summary>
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

    /// <summary><c>open(2)</c> with its mode argument, for <paramref name="flags"/> that may include <c>O_CREAT</c>. Linux 64-bit only
    /// (<see cref="HostAbi.IsLinux64"/>): the mode is variadic, which this fixed signature passes correctly there and not on
    /// Apple's arm64.</summary>
    [LibraryImport(Library, EntryPoint = "open", SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Open(string path, int flags, uint mode);

    /// <summary><c>flock(2)</c>: the advisory lock of a whole file, <paramref name="operation"/> as the call takes it.</summary>
    [LibraryImport(Library, EntryPoint = "flock", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int LockFile(int fd, int operation);

    /// <summary><c>fstatfs(2)</c> into <paramref name="buffer"/> (at least <c>sizeof(struct statfs)</c>, 120 bytes). Linux 64-bit only
    /// (<see cref="HostAbi.IsLinux64"/>): the first 8 bytes are the file system's type, <c>f_type</c>.</summary>
    [LibraryImport(Library, EntryPoint = "fstatfs", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fstatfs(int fd, Span<byte> buffer);

    /// <summary><c>ftruncate(2)</c>. Linux 64-bit only: <c>off_t</c> is 64 bits wide there.</summary>
    [LibraryImport(Library, EntryPoint = "ftruncate", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Ftruncate(int fd, long length);

    /// <summary><c>posix_fallocate(3)</c>, which returns its error and sets no <c>errno</c>. Linux 64-bit only.</summary>
    [LibraryImport(Library, EntryPoint = "posix_fallocate")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int PosixFallocate(int fd, long offset, long length);

    /// <summary><c>posix_fadvise(2)</c>, which returns its error and sets no <c>errno</c>. Linux 64-bit only.</summary>
    [LibraryImport(Library, EntryPoint = "posix_fadvise")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int PosixFadvise(int fd, long offset, long length, int advice);

    /// <summary><c>close(2)</c>.</summary>
    [LibraryImport(Library, EntryPoint = "close", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Close(int fd);

    /// <summary><c>fsync(2)</c>.</summary>
    [LibraryImport(Library, EntryPoint = "fsync", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fsync(int fd);

    /// <summary><c>fdatasync(2)</c>: the file's bytes, and of what is known about them what is needed to read them. Linux only.</summary>
    [LibraryImport(Library, EntryPoint = "fdatasync", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fdatasync(int fd);

    /// <summary><c>sync_file_range(2)</c>: with <see cref="SYNC_FILE_RANGE_WRITE"/> it begins to write what is changed in a stretch of the file, and promises nothing. Linux 64-bit only.</summary>
    [LibraryImport(Library, EntryPoint = "sync_file_range", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int SyncFileRange(int fd, long offset, long length, uint flags);

    internal const uint SYNC_FILE_RANGE_WRITE = 2;

    /// <summary><c>fcntl(2)</c> with a <see cref="Flock"/> argument: the record-lock commands. Linux 64-bit only
    /// (<see cref="HostAbi.IsLinux64"/>): <c>fcntl</c> is variadic, which this fixed signature calls correctly on Linux
    /// x86-64 and arm64 and not on Apple's arm64, and <see cref="Flock"/> is that host's layout.</summary>
    [LibraryImport(Library, EntryPoint = "fcntl", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fcntl(int fd, int command, ref Flock request);

    /// <summary><c>fcntl(2)</c> with a whole number for its argument, or with a command that reads none: the status flags of a descriptor. The argument is
    /// a variadic one, which Apple's arm64 reads from the stack; <see cref="AppleArmFcntl"/> is that host's.</summary>
    [LibraryImport(Library, EntryPoint = "fcntl", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Fcntl(int fd, int command, nint argument);

    /// <summary><see cref="Fcntl(int, int, nint)"/> of Apple's arm64: six arguments that nothing reads fill the registers, so that <paramref name="argument"/> is on the stack, where the variadic
    /// function looks for it.</summary>
    [LibraryImport(Library, EntryPoint = "fcntl", SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int AppleArmFcntl(int fd, int command, nint unused2, nint unused3, nint unused4, nint unused5, nint unused6, nint unused7, nint argument);

    /// <summary><see cref="Fcntl(int, int, ref Flock)"/> with no <c>errno</c>: for a question that is asked per input-output statement and seldom fails. A caller that is answered
    /// -1 asks the other for the reason.</summary>
    [LibraryImport(Library, EntryPoint = "fcntl")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int FcntlWithoutErrno(int fd, int command, ref Flock request);

    /// <summary><c>statx(2)</c> into <paramref name="buffer"/> (at least <c>sizeof(struct statx)</c>, 256 bytes; the struct's
    /// layout is the same on every architecture). Linux only, and glibc 2.28 or later: an older libc answers
    /// <see cref="EntryPointNotFoundException"/>.</summary>
    [LibraryImport(Library, EntryPoint = "statx", SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Statx(int dirfd, string path, int flags, uint mask, Span<byte> buffer);

    /// <summary><c>access(2)</c>: 0 when this process may do to <paramref name="path"/> what <paramref name="mode"/> says (write 2, search 1), else -1 with <c>errno</c>.</summary>
    [LibraryImport(Library, EntryPoint = "access", SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial int Access(string path, int mode);

    /// <summary><c>geteuid(2)</c>: the effective user id. It cannot fail.</summary>
    [LibraryImport(Library, EntryPoint = "geteuid")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]
    internal static partial uint Geteuid();
}
