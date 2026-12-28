// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// Whether the host has memory for the next piece of work. An allocation of the compiler's own that fails is an <see cref="OutOfMemoryException"/>, which the command reports; an allocation of the
/// .NET runtime that fails, for a stack that grows or a method it compiles, ends the process with a text that says nothing of memory, or with none. So the question is asked before a phase
/// starts, where the answer is an exception.
/// </summary>
public static class HostMemory
{
    /// <summary>What a phase of a compilation of ordinary size takes: a program of 3,100 lines needs no more for any of its phases.</summary>
    private const int PhaseBytes = 48 * 1024 * 1024;

    /// <summary>Ask the host for the memory of a phase and give it back untouched, which costs microseconds and no memory. A host that promises more than it has (Linux, by default) always
    /// answers yes.</summary>
    /// <exception cref="OutOfMemoryException">The host has not that much left.</exception>
    public static void Require() => Marshal.FreeHGlobal(Marshal.AllocHGlobal(PhaseBytes));
}
