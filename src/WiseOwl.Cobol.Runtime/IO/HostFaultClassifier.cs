// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>A write the host refused: the file and the offset its last byte would have ended at.</summary>
/// <param name="File">The open file.</param>
/// <param name="End">The offset past the last byte.</param>
internal readonly record struct RefusedWrite(SafeFileHandle File, long End);

/// <summary>
/// ⛔ THE ONE PLACE A HOST FAILURE IS CLASSIFIED (the errno and HRESULT tables): whether an
/// <see cref="IOException"/> the operating environment raised is a sharing refusal, a file or directory already at the path, a file
/// that is gone, or the medium's boundary, and the I-O status a DELETE FILE or a WRITE answers for one
/// (<see cref="DeleteFileStatus"/>, <see cref="WriteStatus"/>). Each errno is a per-host fact, asked here once; the I-O status
/// vocabulary (<see cref="FileStatusCode"/>) names values and has no edge into the host. <see cref="HostFile"/> asks the operating
/// environment its questions and opens its streams; this type reads the host's answer when it is a failure.
/// </summary>
public static class HostFaultClassifier
{
    /// <summary>⛔ THE ONE HOST CLASSIFICATION OF A REFUSAL AS A SHARING CONFLICT: did the operating
    /// environment refuse this operation because another handle holds the physical file in a manner that
    /// excludes it? That is §2023:9.1.13.9's condition — <i>"that physical file is already open by another file
    /// connector in a manner that conflicts with this request"</i> — and the host SAYS so, so it must never be
    /// answered with §2023:9.1.13.6 GR1's '30', whose whole definition is that <i>"no further information is
    /// available"</i>.
    /// <para>The host's own words, and nothing else: Windows reports <c>ERROR_SHARING_VIOLATION</c> (32) for a
    /// share-mode refusal and <c>ERROR_LOCK_VIOLATION</c> (33) for a byte-range one, both surfaced by .NET as
    /// the HRESULT <c>0x8007xxxx</c>; .NET on Unix implements <see cref="FileShare"/> with <c>flock(LOCK_NB)</c>
    /// and surfaces its refusal, <c>EWOULDBLOCK</c>, as the raw errno — 11 on Linux, 35 on the BSD family
    /// (macOS). The errno is a per-host fact, so the platform question is asked HERE, once, and never at a call
    /// site.</para>
    /// <para>The caller decides what the refusal MEANS for its statement — '61' for an OPEN (§2023:9.1.13.9 GR1),
    /// '62' for a DELETE FILE (§2023:9.1.13.9 GR2) — because the standard gives the two statements different values
    /// for the one host fact.</para></summary>
    public static bool IsSharingRefusal(IOException refusal) => refusal.HResult switch
    {
        unchecked((int)0x80070020) or unchecked((int)0x80070021) => true,   // ERROR_SHARING/LOCK_VIOLATION
        int errno when !OperatingSystem.IsWindows() => errno == UnixWouldBlock,
        _ => false,
    };

    /// <summary>⛔ THE ONE HOST CLASSIFICATION OF A REFUSAL AS "NO FILE IS THERE" (the opposite direction of
    /// <see cref="IsAlreadyExists"/>): did a handle opened <see cref="FileMode.Open"/> fail because the path names no file — or its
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

    /// <summary><c>EWOULDBLOCK</c> (= <c>EAGAIN</c>) on this Unix host — 11 on Linux, 35 on the BSD family.</summary>
    private static readonly int UnixWouldBlock = OperatingSystem.IsLinux() || OperatingSystem.IsAndroid() ? 11 : 35;

    /// <summary><c>EEXIST</c> on every Unix host — 17 on Linux and on the BSD family alike — which .NET surfaces as the
    /// raw errno in <see cref="Exception.HResult"/>.</summary>
    internal const int UnixAlreadyExists = 17;

    /// <summary>⛔ THE ONE HOST CLASSIFICATION OF A WRITE FAILURE AS THE MEDIUM'S BOUNDARY: did
    /// the operating environment refuse to store bytes because the medium is full, a quota is exhausted, or the
    /// file has reached the largest size the host allows? That is the manner in which WiseOwl COBOL defines the
    /// externally-defined boundary of a physical sequential file — ISO §2023:9.1.13.6 GR3, <i>"The implementor
    /// specifies the manner in which these boundaries are defined"</i> (Annex A.1 item 108, docs/CONFORMANCE.md
    /// <c>DOC-A.1-108</c>).
    /// <para>The host's own words, and nothing else, exactly as <see cref="IsSharingRefusal"/> reads them:
    /// Windows reports <c>ERROR_HANDLE_DISK_FULL</c> (39), <c>ERROR_DISK_FULL</c> (112),
    /// <c>ERROR_FILE_TOO_LARGE</c> (223) and <c>ERROR_DISK_QUOTA_EXCEEDED</c> (1295) as the HRESULT
    /// <c>0x8007xxxx</c>; .NET on Unix surfaces the raw errno — <c>EFBIG</c> 27 and <c>ENOSPC</c> 28 on every
    /// Unix, <c>EDQUOT</c> 122 on Linux and 69 on the BSD family (macOS). The errno is a per-host fact, so it is
    /// asked HERE, once.</para></summary>
    public static bool IsMediumBoundary(IOException failure) => IsMediumBoundary(failure, null);

    /// <summary><see cref="IsMediumBoundary(IOException)"/> of a refusal whose <paramref name="write"/> is known, which <see cref="IsFileSizeLimit"/> needs on Windows.</summary>
    internal static bool IsMediumBoundary(IOException failure, RefusedWrite? write) => IsFileSizeLimit(failure, write) || failure.HResult switch
    {
        unchecked((int)0x80070027) or unchecked((int)0x80070070) or unchecked((int)0x8007050F) => true,
        int errno when !OperatingSystem.IsWindows() => errno == UnixNoSpace || errno == UnixQuotaExceeded,
        _ => false,
    };

    /// <summary>The narrower half of <see cref="IsMediumBoundary"/>: did the operating environment refuse the write
    /// because the FILE has reached the largest size the host allows — <c>ERROR_FILE_TOO_LARGE</c> (223) on Windows,
    /// <c>EFBIG</c> (27) on every Unix — rather than because the medium is full? A relative or indexed file's boundary is
    /// this answer and the paged format's own 2^32 pages (§2023:9.1.13.5 GR4's '24', Annex A.1 item 107,
    /// docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.9); a full medium there is §2023:9.1.13.6 GR1's '30'.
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

    /// <summary><c>EFBIG</c> — 27 on Linux and on the BSD family.</summary>
    private const int UnixFileTooLarge = 27;

    /// <summary><c>ENOSPC</c> — 28 on Linux and on the BSD family.</summary>
    private const int UnixNoSpace = 28;

    /// <summary><c>EDQUOT</c> on this Unix host — 122 on Linux, 69 on the BSD family.</summary>
    private static readonly int UnixQuotaExceeded = OperatingSystem.IsLinux() || OperatingSystem.IsAndroid() ? 122 : 69;

    /// <summary>Classify a DELETE FILE IOException (ISO §2023:14.9.10.4 GR17 vs §2023:9.1.13.6 GR1): a storage medium
    /// that does not allow deletion — a write-protected volume (Windows ERROR_WRITE_PROTECT, HResult
    /// 0x80070013) or a read-only mount (Unix EROFS = errno 30, which .NET surfaces as the IOException's
    /// HResult) — is the '37' GR17 states; anything else is the generic permanent error '30'. Annex E.3.3
    /// item 35 lists '37' (never '30' from a medium refusal) among the statuses DELETE FILE sets. Public so
    /// the mapping is directly unit-testable.</summary>
    public static string DeleteFileStatus(IOException ex) =>
        ex.HResult is unchecked((int)0x80070013) or 30 ? FileStatusCode.PermissionDenied
        // §2023:9.1.13.9 GR2 — "a DELETE FILE statement is attempted on a physical file and that physical file is
        // currently open by another file connector": the host's sharing refusal, when the other connector is
        // not this run unit's.
        : IsSharingRefusal(ex) ? FileStatusCode.DeleteFileSharing
        : FileStatusCode.PermanentError;

    /// <summary>The I-O status of a WRITE or REWRITE whose bytes the host refused to store: the
    /// medium's boundary ('34', §2023:9.1.13.6 GR3 — <see cref="IsMediumBoundary"/>) or, for any other
    /// host failure, §2023:9.1.13.6 GR1's '30' — never an escaping .NET exception.</summary>
    public static string WriteStatus(IOException ex) => WriteStatus(ex, null);

    /// <summary><see cref="WriteStatus(IOException)"/> of a refusal whose <paramref name="write"/> is known.</summary>
    internal static string WriteStatus(IOException ex, RefusedWrite? write) =>
        IsMediumBoundary(ex, write) ? FileStatusCode.PermanentBoundary : FileStatusCode.PermanentError;
}
