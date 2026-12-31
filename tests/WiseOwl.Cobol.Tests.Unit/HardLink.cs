// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.ComponentModel;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A second name of a file, which .NET has no call for.</summary>
internal static class HardLink
{
    /// <summary>Give the file at <paramref name="existing"/> the name <paramref name="name"/> as well.</summary>
    internal static void Create(string name, string existing)
    {
        bool made = OperatingSystem.IsWindows() ? CreateHardLinkW(name, existing, 0) : Link(existing, name) == 0;
        if (!made) throw new Win32Exception(Marshal.GetLastPInvokeError(), $"no hard link '{name}' to '{existing}'");
    }

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CreateHardLinkW(string name, string existing, nint security);

    [DllImport("libc", EntryPoint = "link", SetLastError = true)]
    private static extern int Link([MarshalAs(UnmanagedType.LPUTF8Str)] string existing, [MarshalAs(UnmanagedType.LPUTF8Str)] string name);
}
