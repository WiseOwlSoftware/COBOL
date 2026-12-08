// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The called-program return signal (ISO §2023:14.9.18.4 GR2 / §2023:14.9.14.4 GR3): GOBACK (or EXIT PROGRAM in a called
/// program) raises it; the raising program's activation entry catches it and returns control to the activator.
/// In a MAIN program the activation entry is the run-unit wrapper, so a main-program GOBACK terminates the run
/// unit (§2023:14.9.18.4 GR3 — GOBACK in a main program acts as a STOP statement). Distinct from <see cref="StopRun"/>,
/// which unwinds the WHOLE run unit from anywhere (§2023:14.9.42.4 GR1). Thrown only below a dispatch frame that does not
/// test for the direct form, <see cref="ElementReturn.Returned"/> (kb/Work PB6140).
/// </summary>
[GeneratedCodeCallable]
public sealed class ProgramReturn : Exception
{
    /// <summary>The signal, thrown by a program's own code.</summary>
    [GeneratedCodeCallable]
    public ProgramReturn() { }
}
