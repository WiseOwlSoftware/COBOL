// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A test that gives a run unit the lock files of a host without byte locks (<see cref="SidecarRegionLocks"/>). It is skipped where the directory of the tests cannot carry them: a Windows drive under WSL
/// loses a file that is renamed while it is open (<see cref="SidecarLockFiles"/>). The runtime never uses lock files there, because Linux has byte locks.</summary>
[AttributeUsage(AttributeTargets.Method)]
internal sealed class LockFileHostFactAttribute : FactAttribute
{
    private static readonly Lazy<string?> Reason = new(() =>
    {
        string directory = ScratchDirectory.Create("lockfiles-");
        try
        {
            var result = SidecarLockFiles.Publish(directory, _ => "probe", out var holder);
            holder?.Dispose();
            return result == RegionLockResult.Ok ? null : "the file system of the tests' directory cannot carry lock files (a Windows drive under WSL is one such)";
        }
        finally { ScratchDirectory.Remove(directory); }
    });

    /// <summary>Skips the test where no lock file can be held.</summary>
    public LockFileHostFactAttribute() => Skip = Reason.Value;
}
