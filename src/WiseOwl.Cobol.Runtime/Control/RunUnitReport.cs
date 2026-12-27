// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The one way the runtime tells the person at the terminal what no statement of the program can: standard error. The abnormal
/// termination of a run unit (<see cref="ProgramTable"/>, with the place in the source from <see cref="TerminationPlace"/>), the records its end lost
/// (<see cref="IO.LostRecords"/>) and an implicit CLOSE that failed at process exit are written here, one report to a call.
/// <para>A report changes nothing about the run unit's end: when standard error cannot be written (a closed pipe, a full disk), the report is lost, and the
/// termination status and the files' epilogue are what they would have been.</para></summary>
internal static class RunUnitReport
{
    /// <summary>Write <paramref name="report"/>, one or more lines, to standard error, its 2023 citations restated in the edition of the element that is running
    /// (<see cref="ExceptionEngine.CitingInForce"/>).</summary>
    public static void Write(string report) => WriteAsIs(ExceptionEngine.CitingInRunUnit(report));

    /// <summary>Write <paramref name="report"/> as it is: a report of the process, or of a thread that runs no element of a run unit.</summary>
    public static void WriteAsIs(string report)
    {
        try { Console.Error.WriteLine(report); }
        catch (Exception e) when (e is IOException or ObjectDisposedException or UnauthorizedAccessException) { }
    }
}
