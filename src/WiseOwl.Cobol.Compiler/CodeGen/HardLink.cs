// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Compiler.CodeGen;

/// <summary>
/// The operating system's hard link (kb/Work PB6825): a second directory entry for a file that already exists, so
/// deploying the 5.8 MB runtime beside a program writes no bytes, and the volume holds one copy however many programs
/// are compiled. .NET has no API for it, so each platform's own call is made: <c>CreateHardLinkW</c> on Windows,
/// <c>link(2)</c> elsewhere.
/// </summary>
internal static partial class HardLink
{
    /// <summary>Make <paramref name="link"/> a second name of the existing file <paramref name="existing"/>. False when the
    /// system declines (the two paths are on different volumes, the volume has no hard links, the link already exists):
    /// the caller then takes the copy, which works wherever the link does not.</summary>
    internal static bool TryCreate(string link, string existing) =>
        OperatingSystem.IsWindows() ? CreateHardLinkW(link, existing, 0) : LinkUnix(existing, link) == 0;

    [LibraryImport("kernel32.dll", StringMarshalling = StringMarshalling.Utf16)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static partial bool CreateHardLinkW(string fileName, string existingFileName, nint securityAttributes);

    [LibraryImport("libc", EntryPoint = "link", StringMarshalling = StringMarshalling.Utf8)]
    private static partial int LinkUnix(string existingPath, string newPath);
}
