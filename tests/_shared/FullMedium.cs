// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// The one host medium that is full by construction: Linux's <c>/dev/full</c>, which refuses every write with ENOSPC. A test of a write
/// beyond a sequential file's boundary (§2023:9.1.13.6 GR3) writes to it, and is marked <see cref="FullMediumFactAttribute"/> or
/// <see cref="FullMediumTheoryAttribute"/>: a host that has no such medium reports the test as skipped, never as passed, and a Linux
/// host runs it whether or not the device is there, so its absence fails the test.
/// </summary>
internal static class FullMedium
{
    /// <summary>The path of the device.</summary>
    public const string Path = "/dev/full";

    /// <summary>Why a test of the boundary does not run on this host, or null where it runs.</summary>
    public static string? SkipReason => OperatingSystem.IsLinux() ? null : $"this host has no medium that is full by construction ({Path} is Linux's)";
}

/// <summary>A <see cref="FactAttribute"/> for a test that writes to <see cref="FullMedium.Path"/>.</summary>
[AttributeUsage(AttributeTargets.Method)]
internal sealed class FullMediumFactAttribute : FactAttribute
{
    /// <summary>Skips the test where the host has no such medium.</summary>
    public FullMediumFactAttribute() => Skip = FullMedium.SkipReason;
}

/// <summary>A <see cref="TheoryAttribute"/> for a test that writes to <see cref="FullMedium.Path"/>.</summary>
[AttributeUsage(AttributeTargets.Method)]
internal sealed class FullMediumTheoryAttribute : TheoryAttribute
{
    /// <summary>Skips the test where the host has no such medium.</summary>
    public FullMediumTheoryAttribute() => Skip = FullMedium.SkipReason;
}
