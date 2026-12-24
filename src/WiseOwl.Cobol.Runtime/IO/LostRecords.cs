// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>⛔ RECORDS ARE NEVER LOST SILENTLY: WHERE NO I-O STATUS CAN SAY IT, STANDARD ERROR DOES. The implicit CLOSE (§2023:14.6.11 GR2) and the implicit
/// commit (§2023:9.1.18.5) have no statement whose I-O status, declarative or exception condition a program could still look at, and the
/// WRITEs of the records concerned were successful; without this the loss has no trace. The run unit then ends with an error
/// termination status (<c>RunUnit.Terminate</c>). An end that runs no CLOSE, a signal or an exception no one handles, reports the same loss (<see cref="RecordWriter"/>),
/// and its termination status is the operating environment's. The OPEN of a relative or indexed file that gives up the statements a power failure took is
/// successful, and says so here too (<see cref="ReportOlderState"/>).</summary>
internal static class LostRecords
{
    /// <summary>The implicit CLOSE of the file at <paramref name="hostPath"/> answered <paramref name="status"/>.</summary>
    public static void ReportClose(string fileName, string hostPath, string status) =>
        Console.Error.WriteLine($"WiseOwl COBOL: the implicit CLOSE of file {fileName} ('{hostPath}') failed with I-O status "
            + $"{status}: records the program wrote may be missing from the file ({ExceptionState.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2")})");

    /// <summary>The implicit commit was refused with <paramref name="status"/> and the changes were rolled back.</summary>
    public static void ReportCommit(string status) =>
        Console.Error.WriteLine($"WiseOwl COBOL: the implicit COMMIT at the end of the run unit failed with I-O status {status}: the changes since the last "
            + "COMMIT to the files of the APPLY COMMIT clauses are rolled back (ISO §2023:9.1.18.5)");

    /// <summary>The process is ending without a CLOSE and the host refused the records that waited for the file at <paramref name="hostPath"/>.</summary>
    public static void ReportUnsent(string hostPath) =>
        Console.Error.WriteLine($"WiseOwl COBOL: the file '{hostPath}' could not be written at the end of the process: records the program wrote may be missing from it");

    /// <summary>The OPEN of the relative or indexed file at <paramref name="hostPath"/> found that the pages of its last statements are not all on the medium, and
    /// adopted the state of the last sync point (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.2, 2.2.1.6 R6).</summary>
    public static void ReportOlderState(string hostPath) =>
        Console.Error.WriteLine($"WiseOwl COBOL notice: the file '{hostPath}' was not closed by the program that last changed it, and what its last statements wrote is "
            + "not whole on the disk (a power failure, or damage): it is opened as it was at its last COMMIT, CLOSE or checkpoint, and later changes are lost");
}
