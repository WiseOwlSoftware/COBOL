// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>⛔ RECORDS ARE NEVER LOST SILENTLY: WHERE NO I-O STATUS CAN SAY IT, STANDARD ERROR DOES (docs/conformance/3/D-LOST-RECORDS.md).
/// <para><b>While the run unit goes on</b>, three rules of the standard take records away and leave the program with nothing to look at: the as-if CLOSE of a SORT's or
/// MERGE's transfer replaces the I-O status of the as-if WRITE or READ that was unsuccessful (<see cref="ReportGiving"/>, <see cref="ReportUsing"/>); the ROLLBACK
/// of §2023:14.6.13.1.3 GR8 restores the FILE STATUS item that held the fatal status (<see cref="ReportRollback"/>); and a RELEASE that releases nothing has no I-O status
/// (<see cref="ReportRelease"/>). The report changes nothing else: execution, the items and the termination status are what the rules give.</para>
/// <para><b>At the end of the run unit</b>, the implicit CLOSE (§2023:14.6.11 GR2) and the implicit
/// commit (§2023:9.1.18.5) have no statement whose I-O status, declarative or exception condition a program could still look at, and the
/// WRITEs of the records concerned were successful; without this the loss has no trace. The run unit then ends with an error
/// termination status (<c>RunUnit.Terminate</c>). An end that runs no CLOSE, a signal or an exception no one handles, reports the same loss (<see cref="RecordWriter"/>),
/// and its termination status is the operating environment's. The OPEN of a relative or indexed file that gives up the statements a power failure took is
/// successful, and says so here too (<see cref="ReportOlderState"/>).</para></summary>
internal static class LostRecords
{
    /// <summary>The as-if WRITEs of a SORT or MERGE did not write <paramref name="records"/> of its records to the GIVING file, the first one refused with
    /// <paramref name="status"/>, and nothing in the program was told (<see cref="GivingLoss"/>).</summary>
    public static void ReportGiving(string sortFile, string fileName, long records, string status) =>
        RunUnitReport.Write($"WiseOwl COBOL: the SORT or MERGE of {sortFile} did not write {records} of its records to the GIVING file {fileName}: an implicit WRITE had "
            + $"I-O status {status}, and no USE procedure applies "
            + $"({ExceptionState.EditionRule("§1985:XI.4.4.4 GR12, §1985:XI.4.1.4 GR11", "ISO §2023:14.9.40.4 GR15, §2023:14.9.24.4 GR12")})");

    /// <summary>The as-if READs of a SORT or MERGE met the at end condition of <paramref name="status"/> before the end of the USING file.</summary>
    public static void ReportUsing(string sortFile, string fileName, string status) =>
        RunUnitReport.Write($"WiseOwl COBOL: the SORT or MERGE of {sortFile} did not take the last records of the USING file {fileName}: an implicit READ had I-O status {status}, "
            + "a relative record number with more digits than the RELATIVE KEY item holds "
            + $"({ExceptionState.EditionRule("§1985:VIII.1.3.4 GRL2.2b", "ISO §2023:9.1.13.4 GR2")})");

    /// <summary>A RELEASE released nothing: <paramref name="why"/>, with the rule.</summary>
    public static void ReportRelease(string sortFile, string why) =>
        RunUnitReport.Write($"WiseOwl COBOL: a RELEASE for the sort file {sortFile} released no record: {why}; others for the same reason are not reported");

    /// <summary>The unconditional ROLLBACK after the fatal I-O status <paramref name="status"/> of a file under commit control: it takes back the changes since the last
    /// COMMIT and gives the FILE STATUS items the values they had then.</summary>
    public static void ReportRollback(string fileName, string status) =>
        RunUnitReport.Write($"WiseOwl COBOL: I-O status {status} on file {fileName} is a fatal exception condition for a file under APPLY COMMIT, so a ROLLBACK is executed: the "
            + "changes since the last COMMIT are taken back, and the FILE STATUS items are as they were then (ISO §2023:14.6.13.1.3 GR8, §2023:14.9.36.4 GR3)");

    /// <summary>The implicit CLOSE of the file at <paramref name="hostPath"/> answered <paramref name="status"/>.</summary>
    public static void ReportClose(string fileName, string hostPath, string status) =>
        RunUnitReport.Write($"WiseOwl COBOL: the implicit CLOSE of file {fileName} ('{hostPath}') failed with I-O status "
            + $"{status}: records the program wrote may be missing from the file ({ExceptionState.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2")})");

    /// <summary>The implicit commit was refused with <paramref name="status"/> and the changes were rolled back.</summary>
    public static void ReportCommit(string status) =>
        RunUnitReport.Write($"WiseOwl COBOL: the implicit COMMIT at the end of the run unit failed with I-O status {status}: the changes since the last "
            + "COMMIT to the files of the APPLY COMMIT clauses are rolled back (ISO §2023:9.1.18.5)");

    /// <summary>The process is ending without a CLOSE and the host refused the records that waited for the file at <paramref name="hostPath"/>.</summary>
    public static void ReportUnsent(string hostPath) =>
        RunUnitReport.Write($"WiseOwl COBOL: the file '{hostPath}' could not be written at the end of the process: records the program wrote may be missing from it");

    /// <summary>The OPEN of the relative or indexed file at <paramref name="hostPath"/> found that the pages of its last statements are not all on the medium, and
    /// adopted the state of the last sync point (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.2, 2.2.1.6 R6).</summary>
    public static void ReportOlderState(string hostPath) =>
        RunUnitReport.Write($"WiseOwl COBOL notice: the file '{hostPath}' was not closed by the program that last changed it, and what its last statements wrote is "
            + "not whole on the disk (a power failure, or damage): it is opened as it was at its last COMMIT, CLOSE or checkpoint, and later changes are lost");
}
