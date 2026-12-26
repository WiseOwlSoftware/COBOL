// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The ISO §2023:9.1.13 I-O status a host failure is reported with, by statement: what the host refused is
/// <see cref="HostFaultClassifier"/>'s answer, and the status it takes is decided here.</summary>
internal static class HostFaultStatus
{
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
        : HostFaultClassifier.IsSharingRefusal(ex) ? FileStatusCode.DeleteFileSharing
        : FileStatusCode.PermanentError;

    /// <summary>The I-O status of a WRITE or REWRITE whose bytes the host refused to store: the
    /// medium's boundary ('34', §2023:9.1.13.6 GR3 — <see cref="HostFaultClassifier.IsMediumBoundary(IOException)"/>) or, for any other
    /// host failure, §2023:9.1.13.6 GR1's '30' — never an escaping .NET exception.</summary>
    public static string WriteStatus(IOException ex) => WriteStatus(ex, null);

    /// <summary><see cref="WriteStatus(IOException)"/> of a refusal whose <paramref name="write"/> is known.</summary>
    internal static string WriteStatus(IOException ex, RefusedWrite? write) =>
        HostFaultClassifier.IsMediumBoundary(ex, write) ? FileStatusCode.PermanentBoundary : FileStatusCode.PermanentError;
}
