// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>⛔ WHICH §2023:12.4.5.1 GENERAL FORMAT A FILE CONTROL ENTRY SPECIFIES, AND WHICH CLAUSES THE FORMAT REQUIRES. The §2023:12.4.5.2 rules that tie a format to a file — SR8
/// (Format 1), SR9 (Format 2), SR11 (Format 3), SR13 (Format 4) — all ask which format a CLAUSE belongs to, and the four general-format
/// diagrams are the only source of that answer. They were two hand-written marker lists (Format 1's clauses, Format 2's) and the third
/// and fourth rule would have been two more; <see cref="EntryClauses"/> carries one row per clause that is not in every format, with the
/// SET of formats that print it. A clause printed in exactly one format SPECIFIES that format (SR8/SR9/SR11); a clause printed in several,
/// none of them Format 4 (ACCESS MODE, FILE STATUS, LOCK MODE, RESERVE, SHARING), is not in an SD's Format-4 entry whichever of the
/// others it was meant for (SR13). Every clause beyond Format 4 is therefore answered by exactly one row, and a clause a later edition
/// adds is one table row plus one oracle line in the drift test. §2023:12.4.5.1 Format 4 is a SUBSET of Format 3 (an entry with only
/// SELECT, ASSIGN and SEQUENTIAL is both), so an entry on an FD can never specify Format 4 alone and SR13's FD direction has nothing to
/// screen: the obligation it states for an SD is the one the SD rows carry.
/// <para>The rows of <see cref="FileControlKeyRules"/> ask the format questions (<see cref="SpecifiesIndexedFormat"/> and its
/// siblings); <see cref="FileControlKeyScreen"/> reports <see cref="RequiredClauses"/>. <c>FileControlKeyRuleDriftTests</c> re-reads
/// both tables from the printed diagrams.</para></summary>
internal static class FileEntryFormats
{
    // ── Which §2023:12.4.5.1 FORMAT an entry specifies ───────────────────────────────────────────────────────────
    // An entry specifies a format by writing a clause that ONLY that format carries, and a file control entry is
    // never in Format 4 by what it writes beyond SELECT, ASSIGN and SEQUENTIAL. The clauses are ONE table, read off
    // the four printed diagrams (FileControlKeyRuleDriftTests re-reads them on every run), in the order a message
    // names the first that applies.
    // ⚠ A clause carried by MORE THAN ONE format identifies none — ACCESS MODE IS RANDOM appears in Formats 1 and
    // 2 both, and the standard screens it with the ACCESS clause's own rule (§2023:12.4.5.5.2 SR2, FileControlKeyScreen), not
    // with SR8/SR9. The collating-sequence-clause is likewise screened at its own resolution site
    // (FileCollatingResolver.ResolveFileCollating, COBOL1582), which has to guard on the organization anyway.
    private const FileFormats Formats123 = FileFormats.Format1 | FileFormats.Format2 | FileFormats.Format3;
    private const FileFormats Formats12 = FileFormats.Format1 | FileFormats.Format2;

    internal static readonly ImmutableArray<EntryClause> EntryClauses =
    [
        new("ORGANIZATION IS INDEXED", FileFormats.Format1, f => f.Organization is FileOrganization.Indexed),
        new("a RECORD KEY clause", FileFormats.Format1, f => f.RecordKeyOperand is not null),
        new("an ALTERNATE RECORD KEY clause", FileFormats.Format1, f => f.AlternateKeyNames.Count > 0),
        new("a COLLATING SEQUENCE clause", FileFormats.Format1,
            f => f.FileLevelCollating is not null || f.KeyLevelCollating.Count > 0),
        new("ORGANIZATION IS RELATIVE", FileFormats.Format2, f => f.Organization is FileOrganization.Relative),
        new("a RELATIVE KEY clause", FileFormats.Format2, f => f.RelativeKeyOperand is not null),
        new("ORGANIZATION IS LINE SEQUENTIAL", FileFormats.Format3, f => f.LineSequentialPhraseWritten),
        new("a RECORD DELIMITER clause", FileFormats.Format3, f => f.RecordDelimiter is not null),
        // ⛔ A CLAUSE NO 2023 DIAGRAM PRINTS: §1985:VII.2.3.2 and §2002:12.3.4.1 Format 3 print PADDING CHARACTER,
        // and §1985:IX.2.3.2, §1985:VIII.2.3.2 and §2002:12.3.4.1 Formats 1 and 2 do not (the clause "specifies the character
        // which is to be used for block padding on sequential files", §1985:VII.2.7.4 GR1). 2014 deleted it, so a 2014 or
        // 2023 entry writes no clause of any format (FileControlBinder captures it as `InEdition`) and the version gate
        // refuses it. DiagramOracle covers the 2023 rows; the 1985 and 2002 oracle is PaddingClause_IsCarriedBySequentialFormatAlone.
        new("a PADDING CHARACTER clause", FileFormats.Format3, f => f.Padding is { InEdition: true }),
        // `RECORD SEQUENTIAL` and the bare `SEQUENTIAL` select one organization (RECORD is an optional word of the ORGANIZATION clause, §2023:12.4.5.10.2), but
        // Format 4 prints the bare word alone, so an entry that writes RECORD is a Format 3 entry.
        new("ORGANIZATION IS RECORD SEQUENTIAL", FileFormats.Format3, f => f.RecordSequentialPhraseWritten),
        new("ORGANIZATION IS SEQUENTIAL", FileFormats.Format3 | FileFormats.Format4,
            f => f.OrganizationWritten && f.Organization is FileOrganization.Sequential),
        new("ACCESS MODE IS SEQUENTIAL", Formats123, f => f.AccessModeWritten && f.AccessMode is FileAccessMode.Sequential),
        new("ACCESS MODE IS RANDOM or DYNAMIC", Formats12, f => f.AccessModeWritten && f.AccessMode is not FileAccessMode.Sequential),
        new("a FILE STATUS clause", Formats123, f => f.FileStatusOperand is not null),
        new("a LOCK MODE clause", Formats123, f => f.LockMode is { Multiple: false }),
        new("a LOCK MODE clause with WITH LOCK ON MULTIPLE RECORDS", Formats12, f => f.LockMode is { Multiple: true }),
        new("a RESERVE clause", Formats123, f => f.ReserveAreas is not null),
        new("a SHARING clause", Formats123, f => f.Sharing is not null),
    ];

    /// <summary>The general format of the file control entry of the 1985 module that holds a file of <paramref name="kind"/>: the
    /// sequential module's (§1985:VII.2.3.2) for a record or line sequential file, the relative (§1985:VIII.2.3.2), the indexed
    /// (§1985:IX.2.3.2) and the sort-merge (§1985:XI.2.3.2) module's for theirs (kb/Work PB4950). Each prints its required clauses
    /// with no bracket.</summary>
    internal static string FileControlFormat1985(FileKinds kind) => kind switch
    {
        FileKinds.Indexed => "§1985:IX.2.3.2",
        FileKinds.Relative => "§1985:VIII.2.3.2",
        FileKinds.SortMerge => "§1985:XI.2.3.2",
        _ => "§1985:VII.2.3.2",
    };

    /// <summary>⛔ THE UNBRACKETED MEMBERS OF THE FOUR GENERAL FORMATS (ISO §2023:12.4.5.1) — the clauses an
    /// entry of the format shall specify. The old reading kept ONE of them, Format 1's RECORD KEY, as a row of the
    /// key-operand table, and nothing screened the clause printed unbracketed in all four formats: a SELECT with no
    /// ASSIGN compiled at every edition and bound the file to an invented <c>&lt;file-name&gt;.txt</c>. A requirement
    /// stated by a general format has no numbered rule and no operand, so it is a row of its own table; the drift
    /// test derives the set from the printed diagrams and refuses a line that opens unbracketed with no row.
    /// <para>SELECT is also unbracketed, and is the entry itself. SORT-MERGE: Format 4 prints ASSIGN, and an SD's
    /// entry is Format 4 (§2023:12.4.5.2 SR13), so the clause is required of it too.</para></summary>
    internal static readonly ImmutableArray<RequiredClause> RequiredClauses =
    [
        new("ASSIGN", FileFormats.Format1 | FileFormats.Format2 | FileFormats.Format3 | FileFormats.Format4,
            f => f.HasSelect, f => f.AssignWritten),
        // The prime key of the indexed entry; an indexed file without an FD is the FD's own diagnostic. Either key
        // form (data-name-5, or record-key-name-2 SOURCE …) names the clause (kb/Work PB1099).
        new("RECORD KEY", FileFormats.Format1, f => f.HasFd, f => f.RecordKeyOperand is not null, FileKeyRole.PrimeRecordKey),
    ];

    // ⛔ THE CLAUSE LIST IS WRITTEN ONCE (EntryClauses). Each `…Marker` NAMES the first written clause of its kind — a
    // message that only said "the indexed format" would leave the writer of an `SD` + `RECORD KEY` entry with nothing
    // to edit — and returns null when none is written, which is also the "does this entry specify the format?"
    // answer. A separate boolean predicate beside the marker would be the same list twice, and the second copy is
    // the one that would not learn about the next clause.
    private static string? WrittenClause(FileModel f, Func<FileFormats, bool> carriedBy)
    {
        foreach (var clause in EntryClauses)
            if (carriedBy(clause.Carried) && clause.Written(f)) return clause.Face;
        return null;
    }

    internal static string? IndexedFormatMarker(FileModel f) => WrittenClause(f, c => c == FileFormats.Format1);

    internal static string? RelativeFormatMarker(FileModel f) => WrittenClause(f, c => c == FileFormats.Format2);

    internal static string? SequentialFormatMarker(FileModel f) => WrittenClause(f, c => c == FileFormats.Format3);

    /// <summary>The first clause the entry writes that Format 4 does not print and that no single format owns —
    /// the clauses SR8, SR9 and SR11 cannot name a format for.</summary>
    internal static string? SharedClauseBeyondFormat4(FileModel f) =>
        WrittenClause(f, c => !c.HasFlag(FileFormats.Format4) && !System.Numerics.BitOperations.IsPow2((int)c));

    /// <summary>Whether the entry specifies a format that is not a sort-merge file's (Format 4): the entry of an indexed, a relative or a sequential file.</summary>
    internal static bool SpecifiesFormatOfAnotherFile(FileModel f) =>
        SpecifiesIndexedFormat(f) || SpecifiesRelativeFormat(f) || SpecifiesSequentialFormat(f);

    internal static bool SpecifiesIndexedFormat(FileModel f) => IndexedFormatMarker(f) is not null;

    internal static bool SpecifiesRelativeFormat(FileModel f) => RelativeFormatMarker(f) is not null;

    internal static bool SpecifiesSequentialFormat(FileModel f) => SequentialFormatMarker(f) is not null;
}
