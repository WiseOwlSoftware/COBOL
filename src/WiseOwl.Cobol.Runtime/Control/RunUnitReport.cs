// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>The one way the runtime tells the person at the terminal what no statement of the program can: standard error. The abnormal
/// termination of a run unit (<see cref="ProgramTable"/>, with the place in the source from <see cref="TerminationPlace"/>), the records its end lost
/// (<see cref="IO.LostRecords"/>) and an implicit CLOSE that failed at process exit are written here, one report to a call.
/// <para>A report changes nothing about the run unit's end: when standard error cannot be written (a closed pipe, a full disk), the report is lost, and the
/// termination status and the files' epilogue are what they would have been.</para></summary>
internal static class RunUnitReport
{
    /// <summary>Write <paramref name="report"/>, one or more lines, to standard error.</summary>
    public static void Write(string report)
    {
        try { Console.Error.WriteLine(report); }
        catch (Exception e) when (e is IOException or ObjectDisposedException or UnauthorizedAccessException) { }
    }
}
