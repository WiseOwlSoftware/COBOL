// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The one place a host failure is classified (the errno and HRESULT tables): whether an
/// <see cref="IOException"/> the operating environment raised is a sharing refusal, a file or directory already at the path, a file
/// that is gone, or the medium's boundary, and the I-O status a DELETE FILE or a WRITE answers for one
/// (<see cref="HostFaultStatus"/>). Each errno is a per-host fact, asked here once; the I-O status
/// vocabulary (<see cref="FileStatusCode"/>) names values and has no edge into the host. <see cref="HostFile"/> asks the operating
/// environment its questions and opens its streams; this type reads the host's answer when it is a failure.
/// </summary>
internal static class HostFaultClassifier
{
    /// <summary>The one host classification of a refusal as a sharing conflict: did the operating
    /// environment refuse this operation because another handle holds the physical file in a manner that
    /// excludes it? That is §2023:9.1.13.9's condition (<i>"that physical file is already open by another file
    /// connector in a manner that conflicts with this request"</i>) and the host says so, so it must never be
    /// answered with §2023:9.1.13.6 GR1's '30', whose whole definition is that <i>"no further information is
    /// available"</i>.
    /// <para>The host's own words, and nothing else: Windows reports <c>ERROR_SHARING_VIOLATION</c> (32) for a
    /// share-mode refusal and <c>ERROR_LOCK_VIOLATION</c> (33) for a byte-range one, both surfaced by .NET as
    /// the HRESULT <c>0x8007xxxx</c>; .NET on Unix implements <see cref="FileShare"/> with <c>flock(LOCK_NB)</c>
    /// and surfaces its refusal, <c>EWOULDBLOCK</c>, as the raw errno, 11 on Linux, 35 on the BSD family
    /// (macOS). The errno is a per-host fact, so the platform question is asked here, once, and never at a call
    /// site.</para>
    /// <para>The caller decides what the refusal means for its statement, '61' for an OPEN (§2023:9.1.13.9 GR1),
    /// '62' for a DELETE FILE (§2023:9.1.13.9 GR2), because the standard gives the two statements different values
    /// for the one host fact.</para></summary>
    public static bool IsSharingRefusal(IOException refusal) => refusal.HResult switch
    {
        unchecked((int)0x80070020) or unchecked((int)0x80070021) => true,   // ERROR_SHARING/LOCK_VIOLATION
        int errno when !OperatingSystem.IsWindows() => errno == UnixWouldBlock,
        _ => false,
    };

    /// <summary>The one host classification of a refusal as "no file is there" (the opposite direction of
    /// <see cref="IsExistsRefusal"/>): did a handle opened <see cref="FileMode.Open"/> fail because the path names no file, or its
    /// directory is gone? That is what an OPEN that decided on its presence probe to USE an existing file meets when another run unit
    /// removed it between the probe and the handle, and the OPEN is made again from its start over the path as it now stands
    /// (<c>FileConnector.Open</c>). .NET reports the host's <c>ERROR_FILE_NOT_FOUND</c> / <c>ERROR_PATH_NOT_FOUND</c> and Unix's
    /// <c>ENOENT</c> as these two types on every host, so the type is the host's own word.</summary>
    internal static bool IsRemoved(IOException refusal) => refusal is FileNotFoundException or DirectoryNotFoundException;

    /// <summary>Did a creating handle fail because the path names something already: the host's own word for it, read as
    /// <see cref="IsSharingRefusal"/> reads its words (<c>ERROR_FILE_EXISTS</c> / <c>ERROR_ALREADY_EXISTS</c>, or Unix
    /// <c>EEXIST</c>)? Whether it is a file or a directory is the host's next question (<c>HostFile.IsAlreadyExists</c>,
    /// <c>HostFile.IsDirectoryInTheWay</c>).</summary>
    internal static bool IsExistsRefusal(IOException refusal) => refusal.HResult switch
    {
        unchecked((int)0x80070050) or unchecked((int)0x800700B7) => true,
        int errno when !OperatingSystem.IsWindows() => errno == UnixAlreadyExists,
        _ => false,
    };

    /// <summary><c>EWOULDBLOCK</c> (= <c>EAGAIN</c>) on this Unix host: 11 on Linux, 35 on the BSD family.</summary>
    private static readonly int UnixWouldBlock = OperatingSystem.IsLinux() || OperatingSystem.IsAndroid() ? 11 : 35;

    /// <summary><c>EEXIST</c> on every Unix host (17 on Linux and on the BSD family alike) which .NET surfaces as the
    /// raw errno in <see cref="Exception.HResult"/>.</summary>
    internal const int UnixAlreadyExists = 17;

    /// <summary>Whether <paramref name="failure"/>, raised by an operation on an open host file whose arguments are right, is the operating environment's refusal in a
    /// type other than <see cref="IOException"/>: .NET raises the host's "file too large" as an <see cref="ArgumentOutOfRangeException"/> and a permission
    /// the host took back as an <see cref="UnauthorizedAccessException"/>.</summary>
    internal static bool IsRefusalOfAnotherType(Exception failure) => failure is ArgumentOutOfRangeException or UnauthorizedAccessException;

    /// <summary>The refusal <paramref name="failure"/> (<see cref="IsRefusalOfAnotherType"/>) as the <see cref="IOException"/> every catch at the
    /// medium's boundary reads, with the host's code: "file too large" (<see cref="IsFileSizeLimit"/>), or the code the refusal carries.</summary>
    internal static IOException AsIOException(Exception failure) => new(failure.Message, failure)
    {
        HResult = failure is not ArgumentOutOfRangeException ? failure.HResult
            : OperatingSystem.IsWindows() ? unchecked((int)0x800700DF) : UnixFileTooLarge,
    };

    /// <summary>The one host classification of a WRITE failure as the medium's boundary: did
    /// the operating environment refuse to store bytes because the medium is full, a quota is exhausted, or the
    /// file has reached the largest size the host allows? That is the manner in which Wise Owl COBOL defines the
    /// externally-defined boundary of a physical sequential file: ISO §2023:9.1.13.6 GR3, <i>"The implementor
    /// specifies the manner in which these boundaries are defined"</i> (Annex A.1 item 108, docs/conformance
    /// <c>DOC-A.1-108</c>).
    /// <para>The host's own words, and nothing else, exactly as <see cref="IsSharingRefusal"/> reads them:
    /// Windows reports <c>ERROR_HANDLE_DISK_FULL</c> (39), <c>ERROR_DISK_FULL</c> (112),
    /// <c>ERROR_FILE_TOO_LARGE</c> (223) and <c>ERROR_DISK_QUOTA_EXCEEDED</c> (1295) as the HRESULT
    /// <c>0x8007xxxx</c>; .NET on Unix surfaces the raw errno, <c>EFBIG</c> 27 and <c>ENOSPC</c> 28 on every
    /// Unix, <c>EDQUOT</c> 122 on Linux and 69 on the BSD family (macOS). The errno is a per-host fact, so it is
    /// asked here, once.</para></summary>
    public static bool IsMediumBoundary(IOException failure) => IsMediumBoundary(failure, null);

    /// <summary><see cref="IsMediumBoundary(IOException)"/> of a refusal whose <paramref name="write"/> is known, which <see cref="IsFileSizeLimit"/> needs on Windows.</summary>
    internal static bool IsMediumBoundary(IOException failure, RefusedWrite? write) => IsFileSizeLimit(failure, write) || failure.HResult switch
    {
        unchecked((int)0x80070027) or unchecked((int)0x80070070) or unchecked((int)0x8007050F) => true,
        int errno when !OperatingSystem.IsWindows() => errno == UnixNoSpace || errno == UnixQuotaExceeded,
        _ => false,
    };

    /// <summary>The narrower half of <see cref="IsMediumBoundary(IOException)"/>: did the operating environment refuse the write
    /// because the FILE has reached the largest size the host allows, <c>ERROR_FILE_TOO_LARGE</c> (223) on Windows,
    /// <c>EFBIG</c> (27) on every Unix, rather than because the medium is full? A relative or indexed file's boundary is
    /// this answer and the paged format's own 2^32 pages (§2023:9.1.13.5 GR4's '24', Annex A.1 item 107);
    /// a full medium there is §2023:9.1.13.6 GR1's '30'.
    /// <para>NTFS and ReFS have no word of their own for it: they refuse such a write with <c>ERROR_INVALID_PARAMETER</c> (87), as they refuse a request that is
    /// wrong in itself. That code is this answer only when <paramref name="write"/> ends past the largest file of its volume
    /// (<see cref="WindowsFileSizeLimit"/>), so a caller that writes says what it wrote.</para></summary>
    internal static bool IsFileSizeLimit(IOException failure, RefusedWrite? write = null) => failure.HResult switch
    {
        unchecked((int)0x800700DF) => true,
        unchecked((int)0x80070057) => OperatingSystem.IsWindows() && write is { } refused && WindowsFileSizeLimit.IsPassed(refused.File, refused.End),
        int errno when !OperatingSystem.IsWindows() => errno == UnixFileTooLarge,
        _ => false,
    };

    /// <summary><c>EFBIG</c> - 27 on Linux and on the BSD family.</summary>
    private const int UnixFileTooLarge = 27;

    /// <summary><c>ENOSPC</c> - 28 on Linux and on the BSD family.</summary>
    private const int UnixNoSpace = 28;

    /// <summary><c>EDQUOT</c> on this Unix host: 122 on Linux, 69 on the BSD family.</summary>
    private static readonly int UnixQuotaExceeded = OperatingSystem.IsLinux() || OperatingSystem.IsAndroid() ? 122 : 69;
}
