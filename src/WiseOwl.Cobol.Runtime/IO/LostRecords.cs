// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>Records are never lost silently: where no I-O status can say it, standard error does (docs/conformance/3/D-LOST-RECORDS.md).
/// <para><b>While the run unit goes on</b>, three rules of the standard take records away and leave the program with nothing to look at: the as-if CLOSE of a SORT's or
/// MERGE's transfer replaces the I-O status of the as-if WRITE or READ that was unsuccessful (<see cref="ReportGiving"/>, <see cref="ReportUsing"/>); the ROLLBACK
/// of §2023:14.6.13.1.3 GR8 restores the FILE STATUS item that held the fatal status (<see cref="ReportRollback"/>); and a RELEASE that releases nothing has no I-O status
/// (<see cref="ReportRelease"/>). The report changes nothing else: execution, the items and the termination status are what the rules give.</para>
/// <para><b>At the end of the run unit</b>, the implicit CLOSE (§2023:14.6.11 GR2) and the implicit
/// commit (§2023:9.1.18.5) have no statement whose I-O status, declarative or exception condition a program could still look at, and the
/// WRITEs of the records concerned were successful; without this the loss has no trace. The run unit then ends with an error
/// termination status (<c>RunUnit.Terminate</c>). An end that runs no CLOSE, a signal or an exception no one handles, reports the same loss (<see cref="RecordWriter"/>),
/// and its termination status is the operating environment's.</para></summary>
internal static class LostRecords
{
    /// <summary>The as-if WRITEs of a SORT or MERGE did not write <paramref name="records"/> of its records to the GIVING file, the first one refused with
    /// <paramref name="status"/>, and nothing in the program was told (<see cref="GivingLoss"/>).</summary>
    public static void ReportGiving(string sortFile, string fileName, long records, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: the SORT or MERGE of {sortFile} did not write {records} of its records to the GIVING file {fileName}: an implicit WRITE had "
            + $"I-O status {status}, and no USE procedure applies "
            + $"({RunUnit.Current.Exceptions.EditionRule("§1985:XI.4.4.4 GR12, §1985:XI.4.1.4 GR11", "ISO §2023:14.9.40.4 GR15, §2023:14.9.24.4 GR12")})");

    /// <summary>The as-if READs of a SORT or MERGE met the at end condition of <paramref name="status"/> before the end of the USING file.</summary>
    public static void ReportUsing(string sortFile, string fileName, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: the SORT or MERGE of {sortFile} did not take the last records of the USING file {fileName}: an implicit READ had I-O status {status}, "
            + "a relative record number with more digits than the RELATIVE KEY item holds "
            + $"({RunUnit.Current.Exceptions.EditionRule("§1985:VIII.1.3.4 GRL2.2b", "ISO §2023:9.1.13.4 GR2")})");

    /// <summary>A RELEASE released nothing: <paramref name="why"/>, with the rule.</summary>
    public static void ReportRelease(string sortFile, string why) =>
        RunUnitReport.Write($"Wise Owl COBOL: a RELEASE for the sort file {sortFile} released no record: {why}; others for the same reason are not reported");

    /// <summary>The unconditional ROLLBACK after the fatal I-O status <paramref name="status"/> of a file under commit control: it takes back the changes since the last
    /// COMMIT and gives the FILE STATUS items the values they had then.</summary>
    public static void ReportRollback(string fileName, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: I-O status {status} on file {fileName} is a fatal exception condition for a file under APPLY COMMIT, so a ROLLBACK is executed: the "
            + "changes since the last COMMIT are taken back, and the FILE STATUS items are as they were then (ISO §2023:14.6.13.1.3 GR8, §2023:14.9.36.4 GR3)");

    /// <summary>The same ROLLBACK when the last COMMIT is decided and not yet in every file (<see cref="ReportOwed"/>) and nothing was changed after it: it takes nothing back.</summary>
    public static void ReportRollbackOfNothing(string fileName, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: I-O status {status} on file {fileName} is a fatal exception condition for a file under APPLY COMMIT, so a ROLLBACK is executed: the "
            + "last COMMIT stands, nothing was changed after it, and the FILE STATUS items are as they were at that COMMIT (ISO §2023:14.6.13.1.3 GR8, §2023:14.9.36.4 GR3)");

    /// <summary>The implicit CLOSE of the file at <paramref name="hostPath"/> answered <paramref name="status"/>.</summary>
    public static void ReportClose(string fileName, string hostPath, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: the implicit CLOSE of file {fileName} ('{hostPath}') failed with I-O status "
            + $"{status}: records the program wrote may be missing from the file ({RunUnit.Current.Exceptions.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2")})");

    /// <summary>The implicit commit was refused for the file <paramref name="fileName"/> with <paramref name="status"/>, and the changes were rolled back.</summary>
    public static void ReportCommit(string fileName, string status) =>
        RunUnitReport.Write($"Wise Owl COBOL: the implicit COMMIT at the end of the run unit failed with I-O status {status} on file {fileName}: the changes since the last "
            + "COMMIT to the files of the APPLY COMMIT clauses are rolled back (ISO §2023:9.1.18.5)");

    /// <summary>The process is ending without a CLOSE and the host refused the records that waited for the file at <paramref name="hostPath"/>.</summary>
    public static void ReportUnsent(string hostPath) =>
        RunUnitReport.Write($"Wise Owl COBOL: the file '{hostPath}' could not be written at the end of the process: records the program wrote may be missing from it");

    /// <summary>A COMMIT over several files whose run unit has died can be neither finished nor taken back, because what says which is
    /// kept beside the file at <paramref name="firstPath"/>, and that place cannot be reached or read. Told once for each.</summary>
    public static void ReportUndecidable(string firstPath)
    {
        lock (Undecidable)
            if (!Undecidable.Add(firstPath)) return;
        RunUnitReport.Write($"Wise Owl COBOL: a program ended in the middle of a COMMIT over several files. Whether that COMMIT was decided is kept beside the file "
            + $"'{firstPath}', and that place cannot be read: the files of that COMMIT are not opened (I-O status 30) until it can be");
    }

    private static readonly HashSet<string> Undecidable = [];

    /// <summary>The run unit that executed a COMMIT ended before the changes were all in the file at <paramref name="hostPath"/>, and this process cannot bring them in.</summary>
    public static void ReportUnfinishable(string hostPath) =>
        RunUnitReport.Write($"Wise Owl COBOL: a program ended before its COMMIT was complete in the file '{hostPath}', and this program cannot complete it: it may not write the file or the "
            + "directory beside it, or a disk refused it. The file is not opened (I-O status 30) until a program that may write both opens it");

    /// <summary>The changes of a decided COMMIT were not brought into the file at <paramref name="hostPath"/>, because it is not the file they were made to any more; the log is kept at
    /// <paramref name="kept"/>.</summary>
    public static void ReportOrphan(string hostPath, string kept) =>
        RunUnitReport.Write($"Wise Owl COBOL: a program ended before its COMMIT was complete in the file '{hostPath}', and that file has been removed, replaced or changed since: "
            + $"it is left as it is, and the records of the COMMIT are kept in '{kept}'");

    /// <summary>The COMMIT of this run unit was decided, and the host has refused to put its changes into the file at <paramref name="hostPath"/>.</summary>
    public static void ReportOwed(string hostPath) =>
        RunUnitReport.Write($"Wise Owl COBOL: the COMMIT is decided, but the operating system refused to write its changes to the file '{hostPath}' (I-O status 30). They are not lost and are "
            + "not rolled back: each statement on the file tries again, and so does the next program that opens it");

    /// <summary>The COMMIT of this run unit was decided, and its log does not say so any more, before the changes were in the file at <paramref name="hostPath"/>.</summary>
    public static void ReportLostFromItsLog(string hostPath) =>
        RunUnitReport.Write($"Wise Owl COBOL: the COMMIT was decided, but another program has removed or changed the transaction log beside the file '{hostPath}' before its changes were all in the file: "
            + "what is missing there is lost (I-O status 30)");

    /// <summary>The COMMIT of this run unit was decided, but another program had changed the file at <paramref name="hostPath"/> meanwhile, so that the changes could not be brought in.</summary>
    public static void ReportLeftAlone(string hostPath) =>
        RunUnitReport.Write($"Wise Owl COBOL: another program replaced the content of the file '{hostPath}' during a transaction on it: the changes of the COMMIT are not in the file");

    /// <summary>The file at <paramref name="hostPath"/> ended in <paramref name="bytes"/> bytes of a record that its writer did not finish. Told once for each file.</summary>
    public static void ReportUnfinishedRecord(string hostPath, long bytes)
    {
        lock (Unfinished)
            if (!Unfinished.Add(Path.GetFullPath(hostPath))) return;
        RunUnitReport.Write($"Wise Owl COBOL: the file '{hostPath}' ended in {bytes} bytes of a record whose writing was interrupted: the program that wrote it was ended in the middle. They are no "
            + "record: a READ finds the end of the file there, and the next record that is added behind a whole one takes their place");
    }

    private static readonly HashSet<string> Unfinished = [];
}
