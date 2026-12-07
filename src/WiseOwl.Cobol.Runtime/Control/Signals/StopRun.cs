// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Control-flow signal for <c>STOP RUN</c> (and a main program's <c>GOBACK</c>): it terminates the run unit,
/// unwinding out of however many nested paragraph/PERFORM method calls are active (ISO §2023:14.9.42.4 GR1). A program's
/// entry point catches it; reaching the end of the procedure division falls through normally without throwing.
/// </summary>
[GeneratedCodeCallable]
public sealed class StopRun : Exception
{
    /// <summary>The signal, thrown by a program's own code.</summary>
    [GeneratedCodeCallable]
    public StopRun() => IO.IoStatusTrace.Stop();   // the I-O status trace's record of where STOP RUN begins (kb/Work PB6883)
}
