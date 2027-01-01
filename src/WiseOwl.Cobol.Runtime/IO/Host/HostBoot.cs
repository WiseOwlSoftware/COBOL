// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.Versioning;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Win32;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// Which start of which machine this is. What a program wrote and did not sync is there for every other program until the machine stops, and perhaps gone after that, so whoever finds a COMMIT in
/// a transaction log asks whether the machine has been started since (<see cref="Sharing.TransactionLog"/>).
/// </summary>
internal static class HostBoot
{
    /// <summary>This start of this machine, or null where the host does not tell one start from another.</summary>
    internal static Guid? Id { get; } = Read();

    private static Guid? Read()
    {
        try
        {
            if (OperatingSystem.IsLinux()) return Guid.TryParse(File.ReadAllText("/proc/sys/kernel/random/boot_id"), out var id) ? id : null;
            return OperatingSystem.IsWindows() ? ReadWindows() : null;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or System.Security.SecurityException) { return null; }
    }

    /// <summary>Windows counts its starts. The count is told apart from another machine's by the number that machine was given when Windows was installed.</summary>
    [SupportedOSPlatform("windows")]
    private static Guid? ReadWindows()
    {
        using var memory = Registry.LocalMachine.OpenSubKey(@"SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters");
        using var machine = Registry.LocalMachine.OpenSubKey(@"SOFTWARE\Microsoft\Cryptography");
        if (memory?.GetValue("BootId") is not int count || machine?.GetValue("MachineGuid") is not string name) return null;
        return new Guid(SHA256.HashData(Encoding.UTF8.GetBytes($"{name}:{count}")).AsSpan(0, 16));
    }

    /// <summary>Whether <paramref name="directory"/> is on a volume that another machine keeps: that machine can stop while this one runs.</summary>
    internal static bool IsKeptByAnotherMachine(string directory)
    {
        if (OperatingSystem.IsWindows() && directory.StartsWith(@"\\", StringComparison.Ordinal)) return true;
        try { return new DriveInfo(OperatingSystem.IsWindows() ? Path.GetPathRoot(directory)! : directory).DriveType is DriveType.Network; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException) { return false; }
    }
}
