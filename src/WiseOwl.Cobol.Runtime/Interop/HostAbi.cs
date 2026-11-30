// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// ⛔ THE ONE STATEMENT OF WHICH PROCESS SHAPE THE RUNTIME'S LINUX-SPECIFIC NATIVE BINDINGS WERE WRITTEN FOR (kb/Work PB6542).
/// The <c>fcntl</c> open-file-description commands and their <see cref="LibC.Flock"/> layout (<c>OfdRegionLocks</c>) and the
/// <c>statx</c> binding (<c>HostFileIdentity</c>) are Linux x86-64 / arm64 facts; a host where <see cref="IsLinux64"/> is false
/// (macOS, a 32-bit or other-architecture Linux, Windows) never reaches those calls. Supporting another shape is a change to
/// this one predicate and to the constants it guards, never a second copy of it.
/// </summary>
internal static class HostAbi
{
    /// <summary>Linux, a 64-bit process, on X64 or Arm64: the shape whose <c>struct flock</c> is 32 bytes, whose
    /// <c>F_OFD_*</c> commands are 36 to 38 and whose <c>O_CLOEXEC</c> / <c>O_NONBLOCK</c> are 0x80000 / 0x800.
    /// Asked once.</summary>
    internal static readonly bool IsLinux64 =
        OperatingSystem.IsLinux() && Environment.Is64BitProcess
        && RuntimeInformation.ProcessArchitecture is Architecture.X64 or Architecture.Arm64;
}
