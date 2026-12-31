// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The file organization (ISO/IEC 1989:2023 §2023:12.4.5.10).</summary>
public enum FileOrganization { Sequential, LineSequential, Relative, Indexed }

/// <summary>The reasons a file cannot be OPENed in the extend mode, one flag per cause (<see cref="FileModel.ExtendRefusals"/>): the
/// causes the OPEN statement's syntax rule names, each of which draws its own diagnostic.</summary>
[Flags]
public enum ExtendRefusal
{
    None = 0,
    /// <summary>The access mode is not sequential (§1985:VIII.4.4.3 SR1, §1985:IX.4.4.3 SR1, §2023:14.9.27.3 SR2).</summary>
    AccessMode = 1,
    /// <summary>The file description entry specifies LINAGE (§1985:VII.4.3.3 SR3, §2023:14.9.27.3 SR2).</summary>
    Linage = 2,
    /// <summary>The file resides on a multiple file reel and is no report file (§1985:VII.4.3.3 SR2).</summary>
    MultipleFileReel = 4,
}

/// <summary>The LOCK MODE clause as written (ISO §2023:12.4.5.9): <paramref name="Kind"/> is MANUAL or AUTOMATIC (an entry with
/// no clause has no <see cref="LockModeInfo"/>), and <paramref name="Multiple"/> is WITH LOCK ON MULTIPLE RECORDS (else single:
/// any I-O except START releases the prior lock, §2023:12.4.5.9.4 GR6).</summary>
public sealed record LockModeInfo(FileLockMode Kind, bool Multiple)
{
    /// <summary>The implicit lock mode of a file subject to commit and rollback (ISO §2023:9.1.16).</summary>
    public static readonly LockModeInfo UnderCommitControl = new(FileLockMode.Automatic, Multiple: true);
}

/// <summary>Which I-O-CONTROL SAME clause format (ISO §2023:12.4.6.4.2): Format 1 <c>SAME AREA</c> (file-area), Format 2
/// <c>SAME RECORD AREA</c> (record-area), Format 3 <c>SAME SORT AREA</c> / <c>SAME SORT-MERGE AREA</c>
/// (sort-merge-area). §2023:12.4.6.4.3 SR1 makes SORT and SORT-MERGE equivalent, so the spellings are one format here;
/// <see cref="SameClause.Written"/> keeps the words the program used for the messages that quote them.</summary>
public enum SameClauseKind { Area, RecordArea, SortMergeArea }

/// <summary>One SAME clause: its format, the files it names (those that resolve to a declared file; a name that does
/// not is the clause's own error, reported where the clause is bound) and its opening words as written
/// (<c>SAME SORT AREA</c>).</summary>
public sealed record SameClause(SameClauseKind Kind, IReadOnlyList<FileModel> Members, string Written);

/// <summary>One X3.23-1985 MULTIPLE FILE TAPE clause: the files it names reside on one multiple file reel (§1985:VII.2.11.1:
/// "specifies the location of files on a multiple file reel"; §1985:VII.2.11.3 GR1: "required when more than one file
/// shares the same physical reel of tape"). The clause is the source text that places a file on a reel, so it is the
/// membership the OPEN statement's SR2 (EXTEND) and GR20 d, and MERGE's SR6, ask. Members are the
/// names that resolve to a declared file; one that does not is the clause's own error, reported where it is bound.</summary>
public sealed record MultipleFileReel(IReadOnlyList<FileModel> Members);

/// <summary>One X3.23-1985 RERUN clause of the integer-1 RECORDS form (§1985:VII.2.12.2: <c>RERUN ON implementor-name-1
/// EVERY integer-1 RECORDS OF file-name-2</c>): the rerun information goes to the device implementor-name-1 names
/// <i>"whenever integer-1 records of file-name-2 have been processed"</i> (§1985:VII.2.12.4 GR2d).
/// <see cref="Every"/> is at least 1.</summary>
public sealed record RerunRecordsClause(string Device, long Every);

/// <summary>One ALTERNATE RECORD KEY clause of a file control entry, as written (ISO §2023:12.4.5.6.2, data-name-1,
/// its IN/OF qualifiers, the WITH DUPLICATES and SUPPRESS WHEN phrases), plus the item data-name-1 resolved to
/// and the source position its syntax rules report at.
/// <para>It is a carrier for the clause, not for the resolved key: <c>FileModel.AlternateKeys</c> holds only the
/// clauses that resolved (its index is the runtime key index), and a clause that resolved to nothing is simply
/// missing from it. §2023:12.4.5.6.3's syntax rules are stated about the clause, so the screen reads this list, which
/// is why <c>Item</c> is nullable here and not there.</para></summary>
public sealed class AlternateKeyClause
{
    /// <summary>The clause's key name as written: data-name-1, or record-key-name-1 when <see cref="Source"/> is
    /// set.</summary>
    public required WrittenDataName Operand { get; init; }

    /// <summary>The integer-literal subscripts written on data-name-1 (COBOL-2002, §2002:12.3.4.5.2 SR1); empty
    /// for the SOURCE form and at every other edition.</summary>
    public IReadOnlyList<int> Subscripts { get; init; } = [];
    public bool Duplicates { get; init; }

    /// <summary>The SOURCE phrase (§2023:12.4.5.6.2's second key form), or null for the data-name-1 form.</summary>
    public RecordKeySource? Source { get; init; }

    /// <summary>The SUPPRESS WHEN phrase's literal-1 as the literal position read it (ISO §2023:12.4.5.6.2): set by
    /// <c>FileResolver.ResolveFiles</c>, because a constant-name operand (§2023:13.10.3 SR2) is declared in the DATA
    /// DIVISION, after the file control entry. Null when the clause has no SUPPRESS WHEN phrase, or when its
    /// operand is no literal at all (already reported by the literal-position screen).</summary>
    public SuppressWhenOperand? SuppressWhen { get; set; }

    /// <summary>Where data-name-1 is written: the cursor §2023:12.4.5.6.3's post-build screens report at.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; init; }

    /// <summary>What data-name-1 resolved to (set by <c>FileResolver.ResolveFiles</c>); null when the name
    /// references nothing describable (itself a §2023:12.4.5.6.3 SR2 violation) and always null for the SOURCE form,
    /// whose operands resolve on <see cref="Source"/>.</summary>
    public DataItem? Item { get; set; }

    /// <summary>Whether data-name-1 was refused and reported while it was resolved (an ambiguity, a report item, a written shape or
    /// a subscript the rules refuse), so the key screen's rows say nothing more about it (<c>FileControlKeyScreen.Screen</c>). Set by <c>FileResolver.ResolveFiles</c>.</summary>
    public bool Refused { get; set; }

    /// <summary>Whether the clause was refused: data-name-1 (<see cref="Refused"/>) or a data-name-2 of its SOURCE phrase, so the
    /// clause names no key of the file.</summary>
    public bool ClauseRefused => Refused || (Source?.Operands.Any(o => o.Refused) ?? false);
}

/// <summary>The SOURCE phrase of a RECORD KEY or ALTERNATE RECORD KEY clause as written (ISO §2023:12.4.5.12.2 /
/// §2023:12.4.5.6.2 <c>record-key-name-1 SOURCE IS { data-name-2 } …</c>) the second of the two key forms both general
/// formats print. record-key-name-1 is its own name class (§2023:8.3.2.2.24, scoped by §2023:8.4.6.2.4) and names the key
/// that is "the concatenation of all occurrences of data-name-2 in the order specified" (§2023:12.4.5.12.4 GR2,
/// §2023:12.4.5.6.4 GR2), so the phrase is a name plus an ordered operand list.</summary>
public sealed class RecordKeySource
{
    /// <summary>record-key-name-1 as written.</summary>
    public required string Name { get; init; }

    /// <summary>The data-name-2 operands, in the order specified.</summary>
    public required IReadOnlyList<KeySourceOperand> Operands { get; init; }
}

/// <summary>One data-name-2 of a SOURCE phrase: the operand as written (its base word and IN/OF qualifiers,
/// innermost first), where it is written (the cursor §2023:12.4.5.12.3 / §2023:12.4.5.6.3 report at) and the item it
/// resolved to post-build (null when it references nothing describable).</summary>
public sealed class KeySourceOperand
{
    /// <summary>data-name-2 as written.</summary>
    public required WrittenDataName Operand { get; init; }

    /// <summary>The integer-literal subscripts written on this data-name-2 (COBOL-2002, §2002:12.3.4.12.2 SR1 "may be qualified" with
    /// §2002:5.1.3's subscription); empty at every other edition.</summary>
    public IReadOnlyList<int> Subscripts { get; init; } = [];
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; init; }
    public DataItem? Item { get; set; }

    /// <summary>Whether this data-name-2 was refused and reported while it was resolved (<see cref="AlternateKeyClause.Refused"/>).</summary>
    public bool Refused { get; set; }
}

/// <summary>A PADDING CHARACTER clause as written (§1985:VII.2.7.2: <c>PADDING CHARACTER IS {data-name-1 | literal-1}</c>):
/// exactly one of <see cref="Literal"/> (literal-1's characters) and <see cref="DataName"/> (data-name-1 as written, with
/// the item it resolved to post-build). <see cref="At"/> is the operand's
/// position, where its syntax rules report.</summary>
public sealed class PaddingCharacterSpec
{
    public string? Literal { get; init; }
    public WrittenDataName? DataName { get; init; }

    /// <summary>The occurrence data-name-1's subscripts name, which COBOL-2002 admits in any form, bound once the operand resolves
    /// (<c>PaddingClauseBinder</c>); none when no subscript is written: the item read "at the time the OPEN
    /// statement that creates the file is executed" (§2002:12.3.4.10.3 GR3). Wise Owl COBOL has no device to which padding characters are
    /// applicable, so no padding character is created or recognized (GR2, docs/conformance §3.6) and the item is never read.</summary>
    public ClauseOccurrence Occurrence { get; set; } = ClauseOccurrence.None;

    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; init; }
    public DataItem? Item { get; set; }

    /// <summary>Whether the targeted edition has the clause at all: COBOL-85 and COBOL-2002 (obsolete there) do, 2014 deleted it
    /// (the version gate refuses it, IoConstructGate.CheckPaddingCharacterClause). Only a clause the edition has
    /// specifies a file control format (<c>FileEntryFormats.EntryClauses</c>).</summary>
    public bool InEdition { get; set; }
}

/// <summary>A resolved record key of an indexed file (ISO §2023:12.4.5.12 / §2023:12.4.5.6): the data items whose bytes,
/// concatenated in order, are the key. One shape for both KEY forms: data-name-1's key is
/// one segment, and the SOURCE form's is one segment per data-name-2 (§2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4 GR2), so
/// registration, the connector's extraction and every key rule read the same list and neither form is a
/// special case of the other.</summary>
public sealed class RecordKey
{
    private RecordKey(string? recordKeyName, IReadOnlyList<DataItem> segments, IReadOnlyList<int> subscripts,
                      IReadOnlyList<IReadOnlyList<int>> segmentSubscripts) =>
        (RecordKeyName, Segments, Subscripts, _segmentSubscripts) = (recordKeyName, segments, subscripts, segmentSubscripts);

    private readonly IReadOnlyList<IReadOnlyList<int>> _segmentSubscripts;

    /// <summary>The data-name-1 form's key: the one item, and, written subscripted at COBOL-2002 (§2002:5.1.3), the one
    /// occurrence of it the integer-literal <paramref name="subscripts"/> select.</summary>
    public static RecordKey OfItem(DataItem item, IReadOnlyList<int> subscripts) => new(null, [item], subscripts, [subscripts]);

    /// <summary>The SOURCE form's key: record-key-name-1 over its resolved data-name-2 items, in order.</summary>
    public static RecordKey OfSource(string recordKeyName, IReadOnlyList<DataItem> segments,
                                     IReadOnlyList<IReadOnlyList<int>> segmentSubscripts) =>
        segments.Count > 0 ? new(recordKeyName, segments, [], segmentSubscripts)
            : throw new ArgumentException("a SOURCE phrase names at least one data-name-2", nameof(segments));

    /// <summary>record-key-name-1 for a SOURCE-form key; null for data-name-1's.</summary>
    public string? RecordKeyName { get; }

    /// <summary>The key's data items in concatenation order: exactly one for data-name-1.</summary>
    public IReadOnlyList<DataItem> Segments { get; }

    /// <summary>True when the key was declared with the SOURCE phrase: the fact §2023:12.4.5.6.3 SR4's last sentence and
    /// §2023:14.9.41.3 SR6b.1 ("defined without the SOURCE phrase") are stated on.</summary>
    public bool IsSourceForm => RecordKeyName is not null;

    /// <summary>data-name-1's item, or null for a SOURCE-form key, which no data item IS.</summary>
    public DataItem? Item => IsSourceForm ? null : Segments[0];

    /// <summary>The integer-literal subscripts data-name-1 was written with (COBOL-2002), outermost table level first; empty
    /// for an unsubscripted key and for the SOURCE form, whose data-name-2 operands each carry their own
    /// (<see cref="OccurrenceOf"/>).</summary>
    public IReadOnlyList<int> Subscripts { get; }

    /// <summary>The occurrence of <see cref="Segments"/>[<paramref name="segment"/>] the key names: the integer-literal subscripts
    /// its data-name-1 or data-name-2 was written with (COBOL-2002; empty at every other edition).</summary>
    public IReadOnlyList<int> OccurrenceOf(int segment) => _segmentSubscripts[segment];

    /// <summary>True when this is the data-name-1 key of exactly <paramref name="item"/> at exactly the occurrence
    /// <paramref name="occurrence"/> selects: the identity §2002:14.8.29.2 SR10 and §2002:14.8.37.2 SR6a ask of an operand,
    /// where <c>K(1)</c> and <c>K(2)</c> are two different keys.</summary>
    public bool Names(DataItem item, IReadOnlyList<int> occurrence) =>
        !IsSourceForm && ReferenceEquals(Segments[0], item) && Subscripts.SequenceEqual(occurrence);

    /// <summary>The key's length in bytes: the sum of its segments' (a national position is two bytes, D-N1).</summary>
    public int ByteWidth => RecordLayout.ItemSize(Segments.Aggregate(0L, (sum, s) => RecordLayout.Plus(sum, s.ByteWidth)));

    /// <summary>The item the key takes its class and category from: data-name-1, or (§2023:12.4.5.12.3 SR5 /
    /// §2023:12.4.5.6.3 SR6, "Record-key-name-1 has the class and category of data-name-2") the first data-name-2,
    /// SR2's "All occurrences of data-name-2 shall be of the same category" making every one the same answer.</summary>
    public DataItem CategorySource => Segments[0];

    /// <summary>The key as a diagnostic names it.</summary>
    public string Face => RecordKeyName ?? (Segments[0].CobolName ?? "") + (Subscripts.Count == 0 ? "" : $"({string.Join(", ", Subscripts)})");
}

/// <summary>Which of the shapes ISO §2023:12.4.5.6.3 SR7 names a SUPPRESS WHEN literal-1 was written in.</summary>
public enum SuppressWhenForm
{
    /// <summary>An alphanumeric, national or boolean literal (a concatenation expression and a constant-name
    /// arrive as the one literal they stand for, §2023:8.8.3.3 GR3, §2023:13.10.4 GR1).</summary>
    Literal,
    /// <summary>The Format-6 figurative <c>ALL literal-1</c>, or a symbolic-character (§2023:8.3.3.6.2 Format 7),
    /// which stands for the ALL form of its one character.</summary>
    AllLiteral,
    /// <summary>A keyword figurative constant: ZERO, SPACE, QUOTE, HIGH-VALUE or LOW-VALUE (§2023:8.3.3.6.2
    /// Formats 1-5), with or without the optional word ALL.</summary>
    Figurative,
    /// <summary>Neither an alphanumeric nor a national literal nor a character figurative: a numeric literal or
    /// the pointer figurative NULL. SR7 refuses it.</summary>
    NotAlphanumericOrNational,
}

/// <summary>The SUPPRESS WHEN literal-1 of one ALTERNATE RECORD KEY clause (ISO §2023:12.4.5.6.2), read once through the
/// data division's literal-position chokepoint, the operand §2023:12.4.5.6.3 SR7 screens and from which the §2023:12.4.5.6.4
/// GR6 key suppression value is built.</summary>
/// <param name="Written">The operand as written, for diagnostics.</param>
/// <param name="Form">Which SR7 shape it is.</param>
/// <param name="Class">The literal's class for <see cref="SuppressWhenForm.Literal"/> and
/// <see cref="SuppressWhenForm.AllLiteral"/>; null for a keyword figurative (§2023:8.3.3.6.4 GR1, it takes the class
/// of the context) and for <see cref="SuppressWhenForm.NotAlphanumericOrNational"/>.</param>
/// <param name="Characters">The decoded characters of literal-1 (the Format-6 literal-1 for ALL); empty for a
/// keyword figurative.</param>
/// <param name="FigurativeKind">The keyword figurative's kind (<c>FigurativeConstants.KindOf</c>'s letters);
/// null otherwise.</param>
public sealed record SuppressWhenOperand(string Written, SuppressWhenForm Form, WiseOwl.Cobol.Frontend.Common.LiteralClass? Class,
    string Characters, char? FigurativeKind);

/// <summary>The §2023:12.4.5.6.4 GR6 key suppression value of one resolved alternate key, as the relation condition
/// compares it with the key: <paramref name="Value"/> is in the key's own character positions, a figurative or
/// ALL literal repeated to the key's size (§2023:8.3.3.6.4 GR2), a shorter literal extended with spaces (§2023:8.8.4.2.7 GR2),
/// a longer one cut back to the key's size when every excess position is a space, and
/// <paramref name="National"/> says those positions are national characters, which the record image carries as
/// UTF-16BE byte pairs (determination D-N1).</summary>
public readonly record struct KeySuppression(string Value, bool National);

/// <summary>
/// A bound file connector: the SELECT clause's properties joined with the FD's record
/// description(s). The FD's record area is a typed field, for multiple <c>01</c>s under one FD they SHARE one
/// storage area (ISO §2023:9.1.2 / §2023:13.18, the file-edge analogue of REDEFINES), modeled by synthesizing each secondary
/// record as a REDEFINES of the first so the existing <see cref="RedefinesClass"/> tier machinery makes them alias
/// (the singular-pattern rule, no second storage-sharing mechanism). A WRITE/READ moves the record's character
/// image across the on-disk edge.
/// </summary>
public sealed class FileModel
{
    /// <summary>Whether any WRITE of this file in the program names the ADVANCING phrase - set by <c>SequentialIoBinder.BindWrite</c>,
    /// the one place a WRITE's phrase is bound, and passed to the connector at registration. A file so written
    /// is a print file from its OPEN, so a WRITE without the phrase is the §1985:VII.4.7.4 GR16 / §2023:14.9.51.4 GR25 automatic
    /// advance whichever of the file's WRITE statements runs first.</summary>
    public bool WrittenWithAdvancing { get; set; }

    /// <summary>The COBOL file-name, exactly as spelled in the SELECT clause (or in the FD or SD when no SELECT names it), never qualified and
    /// never case-folded: FUNCTION EXCEPTION-FILE / EXCEPTION-FILE-N return "the file-name exactly as specified in the
    /// SELECT clause" (ISO §2023:15.28.4 RV1c/r2b, §2023:15.29.4 RV1c/r2b), so the connector is registered with this name, and
    /// under <see cref="ConnectorKey"/>, from which the runtime never recovers a display name.</summary>
    public required string CobolName { get; init; }

    /// <summary><see cref="CobolName"/> as the declaring token wrote it, which a listing prints (<see cref="CobolName"/> is the lexer's
    /// edition spelling, the one comparer's key); null when the word is written as it is spelled.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The key the run unit registers this file's connector under. The binder states it once, when the group is bound
    /// (<see cref="FileConnectorKey.Of"/>): a reader before that has no key to read, and a file has one owner, so a second
    /// statement is a binder's fault.</summary>
    public FileConnectorKey ConnectorKey
    {
        get => field ?? throw new InvalidOperationException($"the connector key of file '{CobolName}' is read before the group is bound");
        set => field = field is null ? value : throw new InvalidOperationException($"the connector key of file '{CobolName}' is stated twice");
    }

    /// <summary>The name a diagnostic prints for this file: <see cref="WrittenName"/>, else <see cref="CobolName"/>.</summary>
    public string DisplayName => WrittenName ?? CobolName;

    /// <summary>The ASSIGN clause's TO-phrase target text: literal-1's decoded value or device-name-1 (ISO
    /// §2023:12.4.5.3 GR3a; resolved to a host path at run time by <c>CobolFile.ResolveHostPath</c>. Never defaulted
    /// to the file-name: an entry with no ASSIGN clause is refused (<see cref="AssignWritten"/>, §2023:12.4.5.1 prints the
    /// clause unbracketed in all four formats). Empty for the bare <c>ASSIGN USING data-name-1</c> form,
    /// which specifies no device-name-1/literal-1 at all: the connector then registers unassociated and
    /// <see cref="AssignUsingOperand"/>'s content associates it at each OPEN/SORT/MERGE (GR3 b).</summary>
    public string AssignTarget { get; set; } = "";

    /// <summary>Whether a SELECT clause named this file: false for the model built so a FILE SECTION entry's records
    /// resolve when its file-name is in no file control entry (ISO §2023:13.4.5.3 SR1, COBOL2636's subject), which has no
    /// entry for <c>FileControlKeyRules</c> to find a clause missing from.</summary>
    public bool HasSelect { get; init; }

    /// <summary>Whether the entry wrote an ASSIGN clause, in either of its two forms (<c>ASSIGN [TO] … [USING …]</c>
    /// and the bare <c>ASSIGN USING data-name-1</c>), which §2023:12.4.5.1 prints with no bracket around it in all four
    /// formats. <see cref="AssignTarget"/> cannot say: it is empty for the bare-USING form too.</summary>
    public bool AssignWritten { get; set; }

    /// <summary>The ASSIGN clause's USING data-name-1 as written (ISO §2023:12.4.5.3 GR3 b, dynamic file assignment,
    /// §2023:9.1.21), resolved post-build to <see cref="AssignUsingItem"/>; null when the clause has no USING phrase.
    /// Present on both general-format arms: <c>ASSIGN TO device-name-1 … USING data-name-1</c> and the bare
    /// <c>ASSIGN USING data-name-1</c>, GR3 b applies "when the USING phrase … is specified", with no condition on
    /// the TO phrase, so the USING content wins over literal-1 whenever both are written.
    /// <para>§2023:12.4.5.2 SR7 lets data-name-1 be any alphanumeric item outside this file's FD, so it can need
    /// qualification exactly as a RECORD KEY reference can (§2023:8.4.2.2): the operand keeps its qualifiers.</para></summary>
    public WrittenDataName? AssignUsingOperand { get; set; }

    /// <summary>The occurrence the USING data-name-1's subscripts name: every edition that has the phrase admits a subscript, no rule
    /// of the clause refusing one (<c>SubscriptedClauseOperand.AssignUsing</c>), and any subscript form is read when the
    /// executing element's OPEN, SORT or MERGE associates the file (§2002:12.3.4.3 GR3b, §2023:12.4.5.3 GR3b); none when no subscript
    /// is written.</summary>
    public ClauseOccurrence AssignUsingOccurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>The resolved ASSIGN … USING data item (set post-build, the <see cref="FileStatusItem"/> pattern);
    /// null when the clause has no USING phrase or the name resolves to nothing.</summary>
    public DataItem? AssignUsingItem { get; set; }

    /// <summary>The source position of the USING data-name-1 reference: the cursor §2023:12.4.5.2 SR7's diagnostics
    /// report at, since the rule can only be checked once the data forest is indexed (post-build).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor AssignUsingAt { get; set; }

    /// <summary>The file organization (default SEQUENTIAL).</summary>
    public FileOrganization Organization { get; set; } = FileOrganization.Sequential;

    /// <summary>Whether the entry wrote an ORGANIZATION clause. False is the §2023:12.4.5.10.3 GR6 default
    /// (<i>"When the ORGANIZATION clause is not specified, sequential organization with the RECORD SEQUENTIAL
    /// phrase is implied"</i>) which <see cref="Organization"/> alone cannot distinguish from a written
    /// <c>ORGANIZATION IS SEQUENTIAL</c>. Every rule that reports a file's organization needs the difference:
    /// the common shape of a §2023:12.4.5.2 SR8 violation is `SELECT F ASSIGN … RECORD KEY IS K.` with no clause at
    /// all, and a message that just said "this file is sequential" would name something the source does not
    /// contain.</summary>
    public bool OrganizationWritten { get; set; }

    /// <summary>The one English face of this entry's organization, for a diagnostic that has to name it: the
    /// written phrase, or GR6's implied default said as the default it is. Three rules render it (§2023:12.4.5.5.2
    /// SR2's ACCESS screen, §2023:12.4.5.2 SR8 over the COLLATING SEQUENCE clause, and SR8/SR9 over the key clauses in
    /// <c>FileControlKeyRules</c>); one phrasing keeps them from drifting into three different names for
    /// the same file. A SORT-MERGE file has no organization to name (§2023:12.4.5.1 Format 4 admits only the
    /// SEQUENTIAL phrase and the entry is described by an SD) so it says what it is instead. The omitted clause's default
    /// is said in the edition in force: COBOL-85 implies "sequential organization" (§1985:VII.2.6.3 GR3), which
    /// has no RECORD SEQUENTIAL phrase to name.</summary>
    public string OrganizationFace(EditionInfo edition) =>
        IsSortMerge ? "a sort-merge file (described by a sort-merge file description entry)"
        : LineSequentialByDelimiter ? "LINE SEQUENTIAL, by its RECORD DELIMITER IS LINE-SEQUENTIAL clause"
        : !OrganizationWritten ? edition.Cite(
            "sequential by default, the ORGANIZATION clause being omitted (ANSI §1985:VII.2.6.3 GR3)",
            "record sequential by default, the ORGANIZATION clause being omitted (ISO §2023:12.4.5.10.3 GR6)",
            y2002: "record sequential by default, the ORGANIZATION clause being omitted (ISO §2002:12.3.4.9.2 GR5)",
            y2014: "record sequential by default, the ORGANIZATION clause being omitted (ISO §2014:12.4.4.9.2 GR5)")
        : Organization switch
        {
            FileOrganization.LineSequential => "LINE SEQUENTIAL",
            FileOrganization.Relative => "RELATIVE",
            FileOrganization.Indexed => "INDEXED",
            _ => "sequential",
        };

    /// <summary>The access mode (default SEQUENTIAL).</summary>
    public FileAccessMode AccessMode { get; set; } = FileAccessMode.Sequential;

    /// <summary>Whether the entry wrote an ACCESS MODE clause, the fact <see cref="AccessMode"/>'s SEQUENTIAL
    /// default cannot distinguish from a written <c>ACCESS MODE IS SEQUENTIAL</c>. §2023:12.4.5.1 Format 4 (sort-merge)
    /// carries no ACCESS clause at all, so an SD's entry that writes one, whatever its mode, is not a Format 4
    /// entry (<c>FileControlKeyRules</c>, §2023:12.4.5.2 SR13).</summary>
    public bool AccessModeWritten { get; set; }

    /// <summary>True for a SELECT OPTIONAL file.</summary>
    public bool Optional { get; set; }

    /// <summary>What the file control entry writes after SELECT and beside file-name-1: the OPTIONAL phrase, then each clause, in source
    /// order, as written and where. A rule about a clause stands at it (<see cref="ClauseOrEntryAt(FileControlClause)"/>).</summary>
    public List<WrittenFileControlClause> WrittenClauses { get; } = [];

    /// <summary>Everything the file control entry wrote beyond <c>SELECT file-name-1 ASSIGN …</c>: the <see cref="WrittenClauses"/> other than
    /// ASSIGN; none when the entry is exactly SELECT and ASSIGN. It is the 1985 sort-merge entry's one question: §1985:XI.2.3.2 prints
    /// <c>SELECT file-name-1 ASSIGN TO …</c> and nothing else, and §1985:XI.2.3.3 SR2 says "only the ASSIGN clause is
    /// permitted to follow file-name-1" (<c>FileControlKeyRules</c>). Every clause counts,
    /// including the ones no 2023 format carries (PADDING CHARACTER), so it is captured as written rather than
    /// re-derived from the per-clause facts.</summary>
    public IEnumerable<WrittenFileControlClause> BeyondAssign => WrittenClauses.Where(static c => c.Kind != FileControlClause.Assign);

    /// <summary>The ASSIGN clause's refusals that are rules of the entry's FORMAT rather than of one operand's lexical shape,
    /// a figurative constant as literal-1 (§2023:12.4.5.2 SR4) and a list the SR5 determination does not allow
    /// (COBOL2256), recorded when the TO phrase is read and reported by <c>FileControlKeyScreen.Screen</c>, because the
    /// 1985 sort-merge entry (§1985:XI.2.3.2, §1985:XI.2.3.3) restricts neither and whether this entry is a sort-merge file's
    /// is known only once its SD has been read. The COBOL-85
    /// rule is chosen where the message is reported: <c>Message</c> takes the one of the module the entry turned out to belong to
    /// (<c>AssignTargetRule.Rule1985Of</c>).</summary>
    public List<(WiseOwl.Cobol.Editions.DiagnosticCursor At, Func<string, WiseOwl.Cobol.Editions.Diagnostics.DiagnosticMessage> Message)>
        EntryShapeFindings { get; } = [];

    /// <summary>The FILE STATUS data-name as written, resolved to <see cref="FileStatusItem"/> post-build; null if none. Its
    /// qualifiers are kept because the clause's operand is a qualified-data-name and a same-named item elsewhere in the source
    /// element makes the qualifier the only thing that identifies it: dropping it would resolve the first declaration in order
    /// (as on the LINAGE clause).</summary>
    public WrittenDataName? FileStatusOperand { get; set; }

    /// <summary>The occurrence the FILE STATUS data-name's subscripts name, outermost table level first, set when the operand resolves,
    /// COBOL-2002 only (§2002:5.1.3: data-name-n "including qualification and subscription if needed"; §2002:12.3.4.7.2 SR1 says only
    /// "may be qualified"); <see cref="ClauseOccurrence.None"/> at every other edition, which refuses the subscript
    /// (<c>SubscriptedClauseOperand.FileStatus</c>). A subscript that is not a literal is evaluated each time an input-output statement
    /// stores the I-O status (§2002:12.3.4.7.3 GR1).</summary>
    public ClauseOccurrence FileStatusOccurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>The source position of the FILE STATUS clause's data-name, where its post-build resolution
    /// reports (the operand resolves only once the data forest is indexed).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor FileStatusAt { get; set; }

    /// <summary>The resolved FILE STATUS data item (set post-build), or null if the file has no FILE STATUS clause.</summary>
    public DataItem? FileStatusItem { get; set; }

    /// <summary>Whether the FILE STATUS clause's data-name-1 was refused and reported while it was resolved: the clause is written
    /// and names no item, which the resolution leaves only after it has reported why (an unresolved or ambiguous name, a refused
    /// occurrence). A rule about the item asks this first, so it never speaks again about an operand already refused.</summary>
    public bool FileStatusRefused => FileStatusOperand is not null && FileStatusItem is null;

    /// <summary>The FD's record description(s), in declaration order. The first is the canonical storage area; every
    /// other shares it (synthesized REDEFINES). A record joins it only through <see cref="AddRecord"/>.</summary>
    public IReadOnlyList<DataItem> Records => _records;

    private readonly List<DataItem> _records = [];

    /// <summary>The one place a record description joins a file: it appends <paramref name="record"/> and points the record back
    /// at this file (<see cref="DataItem.RecordOfFile"/>), so the record answers the FD half of the external and global
    /// attributes (§2023:13.18.22.4 GR4b, §2023:13.18.27.4 GR1) without a reader scanning the files.</summary>
    public void AddRecord(DataItem record)
    {
        _records.Add(record);
        record.RecordOfFile = this;
    }

    /// <summary>A record description entry written under a repeated description of this file, which is refused (COBOL4250) and is no
    /// part of the file: it joins no record area, so it is not in <see cref="Records"/>, but it answers to this file, whose
    /// name its entry writes. A statement, a qualifier or a key clause that names it names this file, whose description is undecided
    /// (<see cref="KindUndecided"/>), and is never told that it belongs to no file.</summary>
    public void RecordOfRepeatedEntry(DataItem record) => record.RecordOfFile = this;

    /// <summary>Whether <paramref name="record"/> is one of this file's record description entries (<see cref="Records"/>, and those of a
    /// refused second description of it, <see cref="RecordOfRepeatedEntry"/>), by reference identity. Read off the record's own <see cref="DataItem.RecordOfFile"/>, which <see cref="AddRecord"/> writes
    /// beside the list, so every record-to-file question asks one fact rather than scanning the list. A subordinate item is no record and answers false; <see cref="FileKeyMatching.IsInRecordOfFile"/> asks it of the root.</summary>
    public bool HoldsRecord(DataItem record) => ReferenceEquals(record.RecordOfFile, this);

    /// <summary>The run-unit cell an EXTERNAL file's <paramref name="record"/> lies in (determination D-FRA), or null
    /// for a file that is not external. ISO §2023:13.18.22.4 GR4b makes "the data contained in all record description entries"
    /// external and GR5 externalizes the FILE name, so every describer of the file computes the same cell whatever it names its
    /// records: the character half of the area (every record with a window) is one cell named for the file, and each
    /// out-of-line record (<see cref="RecordLayout.IsOutOfLineRecord"/>) has its own, numbered by its ordinal among the file's out-of-line
    /// records in declaration order. Read by the re-basing (<c>LinkageBinder.CallBindExternalAndGlobal</c>) and by the
    /// corresponding-external-item identity (<see cref="ExternalItem.extension(DataItem).ExternalItemIdentity(IReadOnlyList{int})"/>), so the two agree.</summary>
    public string? ExternalAreaName(DataItem record)
    {
        if (!IsExternal || ExternalName is not { } file) return null;
        if (!RecordLayout.IsOutOfLineRecord(record)) return FileRegistryKey.ExternalRecordAreaPrefix + file;
        int k = 0;
        foreach (var r in _records)
            if (RecordLayout.IsOutOfLineRecord(r))
            {
                k++;
                if (ReferenceEquals(r, record)) break;
            }
        return $"{FileRegistryKey.ExternalRecordAreaPrefix}{file}#{k}";
    }

    /// <summary>The record description entries the program wrote under this FD: <see cref="Records"/> without the
    /// record implied for an FD that has none (<see cref="DataItem.IsImpliedRecord"/>). The one answer to "which records does a
    /// rule about record description entries range over": a syntax rule whose antecedent is "if there are record description
    /// entries associated with the file" (§2023:13.18.13.3 SR3) asks it, never <see cref="Records"/>.</summary>
    public IEnumerable<DataItem> WrittenRecords => Records.Where(r => !r.IsImpliedRecord);

    /// <summary>True for a file description entry of a sequential, relative or indexed file (the "FORMATS 1 AND 2"
    /// heading SR3 is written under) that specifies no record description entries: the antecedent of ISO §2023:13.4.5.3 SR3, "When no record description
    /// entries are specified:". Asked of <see cref="WrittenRecords"/>, so it holds whether or not
    /// <c>FileSectionBinder.MaterializeImpliedRecord</c> could synthesize the implied record (an entry with no RECORD
    /// maximum, COBOL1836, or an indexed one, COBOL1837, has none, and still has no record description
    /// entries). A REPORT file (Format 3, SR8) and a sort-merge file description entry (§2023:13.4.6) are not SR3's
    /// subject, and a SELECT no entry describes has nothing to ask (COBOL2635).</summary>
    public bool HasNoRecordDescriptionEntries => HasFd && !IsSortMerge && !IsReportFile && !WrittenRecords.Any();

    /// <summary>True when this record-less file description entry was itself refused (COBOL1837): at COBOL-85, where every
    /// file description entry requires record description entries (§1985:VII.3.2.3 SR3, §1985:VIII.3.2.3 SR3,
    /// §1985:IX.3.2.3 SR3), and for an indexed file at every later edition (§2023:13.4.5.3 SR7). §2023:13.4.5.3 SR3's verb
    /// rules for a record-less entry (the READ INTO rule, COBOL3983) speak of an entry SR3 permits; over a refused one they
    /// would be a cascade of the one error. Set by <c>FileSectionBinder.MaterializeImpliedRecord</c>, which reports it.</summary>
    public bool RecordLessEntryRefused { get; set; }

    /// <summary>The source position of the file control entry itself: the cursor the entry's own syntax rules
    /// report at when the violation is the absence of a clause (ISO §2023:12.4.5.1's required members and §2023:12.4.5.2
    /// SR10), since there is no clause to point at. See <c>FileControlKeyRules</c>.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor EntryAt { get; set; }

    /// <summary>Where a rule about one clause of this entry reports: the clause's own source position
    /// when it has one, else the file control entry's, never an unset cursor, which leaves the enclosing position
    /// standing and, from a post-build or group-level pass, prints the diagnostic with no file and line.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor ClauseOrEntryAt(WiseOwl.Cobol.Editions.DiagnosticCursor clause) =>
        clause.IsSet ? clause : EntryAt;

    /// <summary>Where a rule about the clauses of <paramref name="kind"/> reports: at the first of them this entry writes, else at the entry.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor ClauseOrEntryAt(FileControlClause kind) =>
        ClauseOrEntryAt(WrittenClauses.Find(c => c.Kind == kind)?.At ?? default);

    /// <summary>The source position of the file description entry (FD) or sort-merge file description entry (SD), set with
    /// <see cref="HasFd"/>: where a rule about that entry reports. The file control entry is another entry, in another
    /// division, and is not at fault for what the description says or lacks (<see cref="EntryAt"/>).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor DescriptionAt { get; set; }

    /// <summary>The twin of <see cref="ClauseOrEntryAt(WiseOwl.Cobol.Editions.DiagnosticCursor)"/> for a clause of the file description entry: the clause's own position,
    /// else the description entry's.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor ClauseOrDescriptionAt(WiseOwl.Cobol.Editions.DiagnosticCursor clause) =>
        clause.IsSet ? clause : DescriptionAt;

    /// <summary>The RECORD KEY clause's key name as written (ISO §2023:12.4.5.12), data-name-1 with its IN/OF qualifiers
    /// (identically named key items under different areas of the record are legal and selected by qualification, ISO
    /// §2023:8.4.2.2; IX215A's three IX-FD3-KEY items), or record-key-name-1, unqualified, when <see cref="RecordKeySource"/> is
    /// set, resolved post-build to <see cref="PrimeKey"/>; null when the clause is absent (it is required for ORGANIZATION
    /// INDEXED, §2023:12.4.5.1 Format 1).</summary>
    public WrittenDataName? RecordKeyOperand { get; set; }

    /// <summary>Whether the RECORD KEY clause's data-name-1 was refused and reported while it was resolved
    /// (<see cref="AlternateKeyClause.Refused"/>).</summary>
    public bool RecordKeyRefused { get; set; }

    /// <summary>Whether the RECORD KEY clause (data-name-1, or a data-name-2 of its SOURCE phrase) was refused and reported while it
    /// was resolved, so the file has no prime key the program wrote: GR15's substituted key of reference has no item.</summary>
    public bool PrimeKeyClauseRefused => RecordKeyRefused || (RecordKeySource?.Operands.Any(o => o.Refused) ?? false);

    /// <summary>Whether <paramref name="operand"/> could be a RECORD KEY that a KEY clause of this FILE wrote and was refused. A refused RECORD KEY or ALTERNATE RECORD KEY clause leaves the file's set of keys short of the program's,
    /// so a KEY operand that is no key of the remaining set may still be the refused one, and READ's SR11 or START's SR6 about it
    /// would be a cascade of the clause's own error. But every key a repaired clause can name lies in a record description entry of
    /// this file (§1985:IX.2.7.3 SR2, §1985:IX.2.5.3 SR2; §2023:12.4.5.12.3 SR2, §2023:12.4.5.6.3 SR2), and so do the implicit keys
    /// of the other record descriptions (GR4) and START's generic keys (SR6 b) 1. "within a record of the file"): an operand
    /// outside the file's records can never be the refused key, its fault is its own, and it is judged as if no clause were
    /// refused. One predicate, <see cref="FileKeyMatching.IsInRecordOfFile"/>, the one those rules are stated on.</summary>
    public bool CouldBeRefusedRecordKey(DataItem? operand) =>
        (PrimeKeyClauseRefused || AlternateKeyNames.Any(a => a.ClauseRefused)) && FileKeyMatching.IsInRecordOfFile(this, operand);

    /// <summary>The source position of the RECORD KEY clause's data-name-1, where §2023:12.4.5.12.3's syntax rules
    /// report, since they are screened post-build (the operand resolves only once the data forest is indexed).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor RecordKeyAt { get; set; }

    /// <summary>The RECORD KEY clause's SOURCE phrase (§2023:12.4.5.12.2's second key form), or null for the
    /// data-name-1 form.</summary>
    public RecordKeySource? RecordKeySource { get; set; }

    /// <summary>The integer-literal subscripts written on the RECORD KEY data-name, outermost table level first: COBOL-2002 only
    /// (§2002:5.1.3; §2002:12.3.4.12.2 SR1 "may be qualified"); empty at every other edition and for the SOURCE form.
    /// The resolved key carries them (<see cref="RecordKey.Subscripts"/>).</summary>
    public IReadOnlyList<int> RecordKeySubscripts { get; set; } = [];

    /// <summary>The resolved prime record key (ISO §2023:12.4.5.12): data-name-1's item, or the SOURCE phrase's
    /// data-name-2 items in order; null when the clause is absent or an operand references nothing describable.</summary>
    public RecordKey? PrimeKey { get; set; }

    /// <summary>The ALTERNATE RECORD KEY clauses as written, in declaration order (ISO §2023:12.4.5.6), each carrying
    /// what its data-name-1 resolved to. This is the §2023:12.4.5.6.3 screen's subject list, not
    /// <see cref="AlternateKeys"/>: a clause whose data-name-1 references nothing describable is absent from the
    /// resolved list, so the two are not index-aligned in exactly the case a syntax rule has to talk about.</summary>
    public List<AlternateKeyClause> AlternateKeyNames { get; } = [];

    /// <summary>The resolved alternate keys, in declaration order (the clause index: the connector's key index is the emitter's <c>ConnectorKeyIndex</c>, which orders the keys by their physical descriptors).
    /// <c>Suppress</c> is the §2023:12.4.5.6.4 GR6 key suppression value sized to the key (null = no SUPPRESS WHEN
    /// phrase, or an operand §2023:12.4.5.6.3 SR7 refused).</summary>
    public List<(RecordKey Key, bool Duplicates, KeySuppression? Suppress, AlternateKeyClause Clause)> AlternateKeys { get; } = [];

    /// <summary>The resolved key at <paramref name="keyIndex"/> (−1 = prime), or null.</summary>
    public RecordKey? KeyAt(int keyIndex) =>
        keyIndex < 0 ? PrimeKey : keyIndex < AlternateKeys.Count ? AlternateKeys[keyIndex].Key : null;

    // ── §2023:12.4.5.7 COLLATING SEQUENCE (INDEXED record-key collating): raw capture, resolved post-build ──────────

    /// <summary>Format 1 (file-level) COLLATING SEQUENCE as written: (alphabet-name-1 [ALPHANUMERIC], alphabet-name-2
    /// [NATIONAL]); null when no file-level clause is present. <see cref="FileLevelCollatingCount"/> counts them for
    /// §2023:12.4.5.7.3 SR3 (at most one per file control entry).</summary>
    public (CollatingAlphabet? Alnum, CollatingAlphabet? Nat)? FileLevelCollating { get; set; }
    public int FileLevelCollatingCount { get; set; }

    /// <summary>Where the (first) file-level clause is written: §2023:12.4.5.7.3 SR1/SR2 report there.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor FileLevelCollatingAt { get; set; }

    /// <summary>Format 2 (key-level) COLLATING SEQUENCE clauses: each names one or more RECORD KEY / ALTERNATE
    /// RECORD KEY items and their alphabet-name-3 (§2023:12.4.5.7.2 Format 2), and where the clause is written
    /// (§2023:12.4.5.7.3 SR4/SR5/SR7/SR8 report there). Each operand is captured as a qualified data-name and resolved
    /// post-build to the key item it names.</summary>
    public List<KeyLevelCollatingClause> KeyLevelCollating { get; } = [];

    /// <summary>The resolved prime key collating sequence (a literal-phrase table or a LOCALE sequence, the
    /// <see cref="AlphabetDef"/> the emitter renders as a runtime <c>CobolCollation</c>); null = native ordinal (no
    /// applicable COLLATING SEQUENCE clause, §2023:12.4.5.3 GR6). Emitted into the runtime registration.</summary>
    public AlphabetDef? PrimeKeyCollation { get; set; }

    /// <summary>The resolved per-alternate-key collating sequences, index-aligned with <see cref="AlternateKeys"/>;
    /// each null = native ordinal.</summary>
    public List<AlphabetDef?> AlternateKeyCollations { get; } = [];

    /// <summary>True when a record key's collating sequence is locale based (§2023:12.4.5.7.4 GR2, GR3 and GR6 with
    /// §2023:12.3.7.4 GR7e): the input-output statements on the file can then set EC-LOCALE-MISSING (§2023:8.2.1) and
    /// EC-LOCALE-INCOMPATIBLE (§2023:8.8.4.2.11) to exist themselves.</summary>
    public bool OrdersKeysByLocale => PrimeKeyCollation?.Locale is not null || AlternateKeyCollations.Any(a => a?.Locale is not null);

    /// <summary>The FD CODE-SET clause's resolved §2023:13.18.13.4 GR6 correspondence (the NATIVE character each
    /// medium code unit of the named coded character set represents) or null when the file's medium is the
    /// native character set (no CODE-SET clause, GR7; or a clause naming NATIVE / UTF-16, whose correspondence
    /// is the identity over the whole channel and needs no conversion). An ISO/IEC 646 set (STANDARD-1,
    /// STANDARD-2, ASCII) carries its 128-entry identity so the connector can refuse what the set lacks. The emitter renders it as the connector's <c>RegisterCodeSet</c>
    /// argument; it is a compile-time artifact of the alphabet, exactly as <see cref="PrimeKeyCollation"/>'s
    /// weights are.</summary>
    public char[]? CodeSetCorrespondence { get; set; }

    /// <summary>The coded character set the FD CODE-SET clause's alphabet-name-2 names, or null when it names none.</summary>
    public CodedCharacterSet? CodeSetNational { get; set; }

    /// <summary>The coded characters the FD CODE-SET clause's national alphabet puts on the medium when they are not the native UTF-16
    /// (UCS-4, UTF-8; §2023:12.3.7.4 GR7 f and g), or null. <c>CheckCodeSetRecordItemsPass</c> refuses it for a file whose records are not
    /// converted whole, and takes it away from a line sequential file, whose lines are UTF-8 without it.</summary>
    public WiseOwl.Cobol.Runtime.IO.NationalMediumCode? CodeSetNationalMedium { get; set; }

    /// <summary>Which class the FD's CODE-SET clause selected for its §2023:13.18.13.3 SR3 a)/b) record screen:
    /// <c>true</c> = alphabet-name-2 / national (b), <c>false</c> = alphabet-name-1 / alphanumeric (a),
    /// <c>null</c> = no clause, or a clause whose alphabet failed SR1/SR2 and is not screened against.
    /// <para>The screen itself is <c>CheckCodeSetRecordItemsPass</c>, a declared pass at
    /// <c>PassPhase.SignResolved</c>, not the FD walk: SR3's "described with the SIGN IS SEPARATE
    /// clause" and "described as usage display" are both facts a later pass settles (§2023:13.18.52.4 GR1 group-SIGN
    /// inheritance; §2023:13.18.60.4 GR1 group-USAGE inheritance), and reading them at the FD would refuse legal source.
    /// This property is the only thing that travels between the two.</para></summary>
    public bool? CodeSetRecordClass { get; set; }

    /// <summary>The CODE-SET clause names both alphabet-name-1 and alphabet-name-2 (§2023:13.18.13.2); §2023:13.18.13.3 SR3 admits that only for a file
    /// with no record description entry or with SELECT WHEN clauses (<see cref="HasSelectWhen"/>), which
    /// <c>CheckCodeSetRecordItemsPass</c> asks once the entries are bound.</summary>
    public bool CodeSetBothAlphabets { get; set; }

    /// <summary>The kinds of data item the FD's FORMAT clause (ISO §2023:13.18.24; ISO/IEC 1989:2002 §13.16.22) selects for formatting,
    /// BIT, CHARACTER and NUMERIC, any combination (§2023:5.2.6.4's choice indicators), or null without the clause. The runtime's
    /// <see cref="WiseOwl.Cobol.Runtime.IO.RecordFormat"/> performs the formatting; the emitter registers this beside the
    /// record plans.</summary>
    public WiseOwl.Cobol.Runtime.IO.RecordFormatKinds? Format { get; set; }

    /// <summary>Where the FORMAT clause is written (the screens of its syntax rules report there).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor FormatAt { get; set; }

    /// <summary>Whether a record's medium form differs from its record-area form by the selected record description entry: a FORMAT
    /// clause (§2023:13.18.24.4 GR8, GR9), or SELECT WHEN clauses over a CODE-SET clause (§2023:13.18.13.4 GR4, the alphabets then
    /// convert item by item and not the record whole; §2023:13.18.51.4 GR1, the clauses are evaluated "if the associated file
    /// description entry also contains a CODE-SET clause or FORMAT clause"). Such a file registers a <c>RecordFormat</c> with a plan
    /// for each record description entry, and its CODE-SET alphabet travels inside it.</summary>
    public bool TranslatesByRecord => HasFd && !IsSortMerge && Format is not null || CodeSetRecordClass is not null && HasSelectWhen;

    /// <summary>The data description entries of the READ INTO, WRITE FROM and REWRITE FROM operands of the statements that reference this file, when it has a
    /// FORMAT clause and no record description entry: the items to format are those of the operand's entry (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2c; §2023:13.18.24.4
    /// GR2c); and those of the WRITE FROM and REWRITE FROM operands a CODE-SET alphabet converts item by item (<see cref="ConvertsByStatementOperand"/>). One for each
    /// distinct data item, in the order the statements bind; a statement names its entry by its index.</summary>
    public IReadOnlyList<DataItem> StatementFormatEntries => _statementFormatEntries;
    private readonly List<DataItem> _statementFormatEntries = [];

    /// <summary>Whether the items to format are those of each statement's operand (<see cref="StatementFormatEntries"/>): a FORMAT clause with no record
    /// description entry.</summary>
    public bool FormatsByStatementOperand => HasFd && !IsSortMerge && Format is not null && !WrittenRecords.Any();

    /// <summary>Whether the record a WRITE or REWRITE statement puts on the medium is converted by the description of its FROM operand: a CODE-SET clause whose alphabet
    /// converts, no FORMAT clause and no record description entry (ISO §2023:13.18.13.4 GR4: "If there are no record description entries associated with the file, the
    /// record description used for conversion is the description of the identifier or literal specified in the FROM phrase of a WRITE or REWRITE statement specifying
    /// the FILE phrase"). A READ is not such a statement: its record is one alphanumeric group item (§2023:14.9.30.4 GR6), which the alphabet converts whole.</summary>
    public bool ConvertsByStatementOperand => HasNoRecordDescriptionEntries && Format is null && CodeSetCorrespondence is not null;

    /// <summary>The index of <paramref name="entry"/> among <see cref="StatementFormatEntries"/>, added when this is the first statement to name it.</summary>
    public int StatementFormatEntryIndex(DataItem entry)
    {
        int at = _statementFormatEntries.FindIndex(e => ReferenceEquals(e, entry));
        if (at >= 0) return at;
        _statementFormatEntries.Add(entry);
        return _statementFormatEntries.Count - 1;
    }

    /// <summary>Whether any record description entry the program wrote carries a SELECT WHEN clause (§2023:13.18.51.3 SR2 makes it all
    /// of them or none).</summary>
    public bool HasSelectWhen => WrittenRecords.Any(r => r.SelectWhen is not null);

    /// <summary>Whether the SELECT WHEN clauses select the record description entry of a record of this file (§2023:13.18.51.4 GR1). The number of
    /// entries does not matter: when the condition of the only entry is false, no entry is selected and the statement is unsuccessful, I-O status 45 (GR4).</summary>
    public bool SelectsRecordEntry => TranslatesByRecord && HasSelectWhen;

    /// <summary>The RELATIVE KEY data-name as written (ISO §2023:12.4.5.13), resolved post-build; the item lives outside
    /// the file's record (SR3) and holds the 1-based relative record number (GR1).
    /// <para>Its qualifiers are kept for the reason <see cref="FileStatusOperand"/> gives.</para></summary>
    public WrittenDataName? RelativeKeyOperand { get; set; }

    /// <summary>The occurrence the RELATIVE KEY data-name's subscripts name: COBOL-2002 only (§2002:5.1.3; §2002:12.3.4.13.2 SR1
    /// "may be qualified"); see <see cref="FileStatusOccurrence"/>. A subscript that is not a literal is evaluated each time an
    /// input-output statement reads or sets the relative key (§2002:12.3.4.13.3 GR2).</summary>
    public ClauseOccurrence RelativeKeyOccurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>The source position of the RELATIVE KEY clause's data-name-1, where §2023:12.4.5.13.3's three syntax
    /// rules report (screened post-build, once the operand resolves).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor RelativeKeyAt { get; set; }

    /// <summary>The resolved RELATIVE KEY item (an unsigned integer item, ISO §2023:12.4.5.13.3 SR2).</summary>
    public DataItem? RelativeKeyItem { get; set; }

    /// <summary>Whether the RELATIVE KEY clause was refused and reported: its data-name-1 while it was resolved (no item), or the
    /// resolved item by one of the clause's own syntax rules (§2023:12.4.5.13.3, <c>FileControlKeyRules</c>; the item is
    /// kept for the rules beside it). The file then has no relative key the program may use, so no statement of the file is
    /// judged against it: START's "data-name-1 shall be the RELATIVE KEY item" (§1985:VIII.4.7.3 SR4, §2023:14.9.41.3 SR5) and
    /// its substituted key (GR8), and the external file's RELATIVE KEY agreement.</summary>
    public bool RelativeKeyRefused { get; set; }

    /// <summary>Whether what kind of file this is was refused and reported where the file is described: no file control entry specifies it, or
    /// the entry's clauses belong to file control entries of different organizations (an ACCESS MODE or a key clause that
    /// the entry's organization does not have, a sort-merge file's entry written in the format of another file), or its file description
    /// entry has a clause that only the entry of another kind of file contains (a REPORT or LINAGE clause for a relative file, a LINAGE
    /// clause beside a REPORT clause), or two entries describe it. Every rule that asks a
    /// statement about the file's organization would judge it by an organization the program may not mean, so a
    /// statement that references the file is rejected without a further report, as one is that names no file.</summary>
    public bool KindUndecided { get; set; }

    /// <summary>True once an FD or SD was matched to this SELECT. A SELECT that never gets one is ISO §2023:12.4.5.2 SR3's
    /// error, reported by <c>FileSectionBinder.ScreenSelectsHaveDescriptions</c>.</summary>
    public bool HasFd { get; set; }

    /// <summary>True for an <c>FD … IS EXTERNAL</c> file (ISO §2023:13.18.22.4 GR4a/GR4b): the file connector is an
    /// EXTERNAL file connector (one per run unit, shared by every program describing it) and the record data
    /// is external (one record area per run unit). The connector keys the run-unit registry by
    /// <see cref="FileRegistryKey.ExternalFileBand"/> + <see cref="ExternalName"/> instead of the per-program qualification (<see cref="ConnectorKey"/>), and the record
    /// area re-bases onto a run-unit <c>ExternalTable</c> cell (the WS-EXTERNAL Tier-B machinery). FILE STATUS
    /// items stay per-program (§2023:13.18.22 is about the connector and record data, not the status item).</summary>
    public bool IsExternal { get; set; }

    /// <summary>True for an <c>FD … IS GLOBAL</c> file (ISO §2023:13.18.27.4 GR1 / §2023:13.18.27.3 SR1d): the file-name and its
    /// record-names are GLOBAL names, visible in every directly/indirectly contained program; the contained
    /// program's verbs reach the owner's one connector and record storage.</summary>
    public bool IsGlobal { get; set; }

    /// <summary>The externalized name of an EXTERNAL file connector: literal-1 of the FD's <c>IS EXTERNAL AS literal-1</c> clause,
    /// else the FD name (ISO §2023:13.18.22.4 GR5). Null for a non-EXTERNAL file.</summary>
    public string? ExternalName { get; set; }

    /// <summary>The §2023:12.4.5.3 GR1 identity of an EXTERNAL file connector's file control entry: the string two describers'
    /// registrations compare for EC-EXTERNAL-FILE-MISMATCH (§2023:14.8.4.4). Built by <c>FileEntryIdentity.Of</c> at the end of the
    /// bind (<c>BackendAnswers</c>), over the finished entry; null for a file that is not EXTERNAL.</summary>
    public string? SelectFingerprint { get; set; }

    /// <summary>True when this file is described by an SD (sort-merge file description, ISO §2023:13.4.6): it has no
    /// host storage, only SORT/MERGE/RELEASE/RETURN may reference it (SR3/SR4); its runtime store is the
    /// in-memory <c>CobolSort</c> buffer.</summary>
    public bool IsSortMerge { get; set; }

    /// <summary>The RECORD clause's variable-length model (ISO §2023:13.18.43, RECORD IS VARYING / RECORD CONTAINS m
    /// TO n), or null when the records are fixed-length. All the record verbs consume it: WRITE/REWRITE/RELEASE
    /// take the record length from the DEPENDING item (GR13a) or the record's own size (GR13b/c) and fail with
    /// I-O status '44' outside [min,max] (GR14); READ/RETURN restore the just-read record's length (GR15).</summary>
    public VaryingRecordInfo? Varying { get; set; }

    /// <summary>The resolved RECORD VARYING … DEPENDING ON data item (set post-build, like
    /// <see cref="FileStatusItem"/>); null when fixed-length or no DEPENDING phrase. The length register is the occurrence
    /// <see cref="VaryingDependingOccurrence"/> names.</summary>
    public DataItem? VaryingDependingItem { get; set; }

    /// <summary>The occurrence the DEPENDING ON data-name's subscripts name: every edition from COBOL-2002 on admits a subscript, no rule of
    /// the clause refusing one (<c>SubscriptedClauseOperand.RecordDependingOn</c>), and any subscript form is read where a
    /// RELEASE, REWRITE or WRITE reads the record length (§2002:13.16.41.3 GR13a) and a READ or RETURN sets it (GR15); none when no
    /// subscript is written.</summary>
    public ClauseOccurrence VaryingDependingOccurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>The report-names of the FD's REPORT(S) clause (ISO §2023:13.18.46), in written order: a report file
    /// is exactly an FD with a non-empty list (§2023:9.1.22; it legally has no record description entries). The
    /// names resolve to <see cref="ReportModel"/>s post-build (<c>ReportResolver.ResolveReports</c>).</summary>
    public List<ReportClauseName> ReportNames { get; } = [];

    /// <summary>The report-names of the REPORT clauses this file does not have: written in an entry of the file whose format contains no
    /// REPORT clause, or in a repeated description of it, and refused there. The file is no report file by them, but each names its
    /// report, so §2023:13.14.3 SR1's "one and only one REPORT clause specifying report-name-1" is not asked of that report: the program
    /// wrote the clause, and its refusal is the report of it.</summary>
    public List<ReportClauseName> RefusedReportNames { get; } = [];

    /// <summary>Whether an entry that describes this file writes a LINAGE clause, bound (<see cref="Linage"/>) or refused with its
    /// entry's format or with a repeated description. A file with a refused one has no LINAGE-COUNTER, but no reference to the register is
    /// told that no entry contains the clause.</summary>
    public bool LinageWritten { get; set; }

    /// <summary>True for a report file: an FD whose REPORT clause names at least one report (§2023:9.1.22,
    /// §2023:13.18.46). The one spelling of that test.</summary>
    public bool IsReportFile => ReportNames.Count > 0;

    /// <summary>integer-1 of a Format 1 <c>RECORD CONTAINS integer-1</c> clause (ISO §2023:13.18.43.2), a count of
    /// BYTES (§2023:13.18.43.4 GR1: "Each integer in a RECORD clause specifies a record size in terms of bytes"), or
    /// null when the clause is absent or variable-length. It sizes the file: <see cref="RecordWidth"/> reads it
    /// (§2023:13.18.43.4 GR6: "Integer-1 specifies the number of bytes contained in each record in the file"). A report
    /// file's line width reads the clause's upper operand in every format through <see cref="RecordClause"/>
    ///.</summary>
    public int? RecordContains { get; set; }

    /// <summary>How a diagnostic names the entry that describes this file: a sort-merge file description
    /// entry (ISO §2023:13.4.6) or an ordinary file description entry (§2023:13.4.5). The two are different general
    /// formats, so calling an SD an FD sends the reader to the wrong clause, and the RECORD clause is shared
    /// by both, which is exactly where the confusion is reachable. The <see cref="OrganizationFace"/>
    /// pattern: written once, read by every message that needs it.</summary>
    public string EntryFace => IsSortMerge ? "sort-merge file description entry" : "file description entry";

    /// <summary>Whether the RECORD clause was refused by its own rules, an integer that has no value or an inverted range: no record
    /// description and no other file is then compared with a size the clause does not state.</summary>
    public bool RecordClauseRefused { get; set; }

    /// <summary>The source position of the RECORD clause, where §2023:13.18.43.3's syntax rules report: they are
    /// screened post-build (<c>RecordClauseRules</c>, run from <c>FileResolver.ResolveFiles</c>), because a
    /// record description's byte count is a §2023:13.18.43.4 GR8 quantity over a forest that is not complete while
    /// the file description entry is being read. Unset when the entry writes no RECORD clause, in which case
    /// there is nothing for these rules to speak about.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor RecordClauseAt { get; set; }

    /// <summary>The SHARING clause mode (ISO §2023:12.4.5.15), or null when the entry writes no clause: the implementor then
    /// defines the sharing mode (§2023:9.1.15). An OPEN SHARING phrase overrides it per-OPEN (§2023:14.9.27; carried on
    /// the bound OPEN).</summary>
    public FileSharing? Sharing { get; set; }

    /// <summary>The LOCK MODE clause as the file control entry writes it (ISO §2023:12.4.5.9), or null when it writes none. A rule
    /// about the clause reads this; a rule about how the file's records are locked reads <see cref="EffectiveLockMode"/>.</summary>
    public LockModeInfo? LockMode { get; set; }

    /// <summary>The lock mode in effect for the file: AUTOMATIC WITH LOCK ON MULTIPLE RECORDS for a file named in an APPLY COMMIT
    /// clause (ISO §2023:9.1.16: "an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS is applied automatically"), otherwise
    /// the LOCK MODE clause; null when neither is written: such a file sets no record locks (§2023:12.4.5.9.4 GR1). The rules of the
    /// statements ask this one property (the lock phrases of READ, REWRITE and WRITE; §2023:14.9.27.3 SR8 of OPEN). The entries of an
    /// external file are compared by the clause as written (<c>FileEntryIdentity</c>), because this mode ends with the APPLY COMMIT clause's
    /// activity. Decided once the I-O-CONTROL paragraph is bound. The run
    /// time gives the connector the same mode when the APPLY COMMIT clause is activated (<c>SharingPolicy.PutUnderCommitControl</c>).</summary>
    public LockModeInfo? EffectiveLockMode => SubjectToApplyCommit ? LockModeInfo.UnderCommitControl : LockMode;

    /// <summary>The file description clauses the X3.23-1985 external-connector agreement rules compare across the run unit's entries (LABEL RECORDS, BLOCK CONTAINS,
    /// CODE-SET, VALUE OF; <c>FileDescriptionIdentity</c> names the keys and reads the LINAGE clause from <see cref="Linage"/>), each as the value the entry
    /// specifies and the clause's position, for the clauses the entry writes.</summary>
    public Dictionary<FdClause, FdClauseValue> FdClauses { get; } = [];

    /// <summary>The RESERVE clause's integer-1 (ISO §2023:12.4.5.14), or null when the entry writes no RESERVE clause.
    /// It has two readers: the connector's input-output area count (§2023:12.4.5.14.3 GR1, "the number of input-output
    /// areas allocated is equal to the value of integer-1"; <c>FileRegistrationEmitter.AreaRegistrations</c>),
    /// and the external file connector's entry identity, which §2023:12.4.5.3 GR1d makes include "The
    /// same value for integer-1 in the RESERVE clause" (<c>FileEntryIdentity.Of</c>).</summary>
    public int? ReserveAreas { get; set; }

    /// <summary>The RECORD DELIMITER clause's phrase as written, <c>STANDARD-1</c> or the uppercased implementor-name
    /// (§1985:VII.2.8.2) or feature-name-1 (§2023:12.4.5.11.2), or null when the entry writes no such clause. What the
    /// phrase selects is <c>RecordDelimiterNames</c>' one table: BINARY-SEQUENTIAL the length
    /// prefix every record sequential file already has, LINE-SEQUENTIAL the line sequential file
    /// (<see cref="LineSequentialByDelimiter"/>); STANDARD-1 is declined (COBOL1778). Its readers: the binder that
    /// applies it, the §2023:12.4.5.11.3 SR1 screen (<c>FileResolver.ScreenRecordDelimiter</c>), the format marker of
    /// <c>FileControlKeyRules</c>, and the external file connector's identity, whose item c) is this written arm, null
    /// agreeing with every arm (<c>FileEntryIdentity.Segments</c>, <c>ExternalFileDescriptor.RecordDelimitersAgree</c>).</summary>
    public string? RecordDelimiter { get; set; }

    /// <summary>The source position of the RECORD DELIMITER clause's operand, where the clause's post-build rule
    /// (§2023:12.4.5.11.3 SR1, §1985:VII.2.8.3 SR1) reports; unset when the entry writes no such clause.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor RecordDelimiterAt { get; set; }

    /// <summary>True when the file is LINE SEQUENTIAL because its RECORD DELIMITER clause names LINE-SEQUENTIAL, the
    /// implementor-name whose method is the line sequential file's (<c>RecordDelimiterNames</c>),
    /// and not because the entry writes the LINE SEQUENTIAL phrase of the ORGANIZATION clause. The file is then line
    /// sequential in every respect the statements and the runtime see (<see cref="Organization"/>); only the syntax
    /// rules whose subject is the written phrase ask <see cref="LineSequentialPhraseWritten"/> instead.</summary>
    public bool LineSequentialByDelimiter { get; set; }

    /// <summary>True when the entry writes the LINE SEQUENTIAL phrase of the ORGANIZATION clause: the subject of
    /// §2023:12.4.5.2 SR12 and §2023:13.4.5.3 SR4 ("If the LINE SEQUENTIAL phrase of the ORGANIZATION clause … is
    /// specified") and of the format marker that names the phrase, none of which a file made line sequential by its
    /// RECORD DELIMITER clause writes.</summary>
    public bool LineSequentialPhraseWritten => Organization is FileOrganization.LineSequential && !LineSequentialByDelimiter;

    /// <summary>True when the entry writes the word RECORD of the ORGANIZATION clause's SEQUENTIAL phrase, which only Format 3 of the file control entry prints
    /// (ISO §2023:12.4.5.1).</summary>
    public bool RecordSequentialPhraseWritten { get; set; }

    /// <summary>The one answer to "are this file's records variable-length", which §2023:12.4.5.11.3 SR1 (the RECORD
    /// DELIMITER clause), §1985:VII.2.8.3 SR1 and the FORMAT clause's rule ("variable-length records shall be specified
    /// for the file") ask: the RECORD clause's variable formats and the implied Format 2 (<see cref="RecordSizeVaries"/>,
    /// the determinations of A.1 items 147 and 148), or a LINE SEQUENTIAL file, whose record's length is "the number of
    /// characters between the preceding line delimiter and the following line delimiter" (§2023:9.1.7.2), unless its
    /// entry writes a format 1 RECORD clause, which "is used to specify fixed-length records" (§2023:13.18.43.4 GR6,
    /// §1985:VII.3.8.4 GR3) whatever the organization. (A file whose ORGANIZATION clause writes LINE SEQUENTIAL cannot
    /// write one, §2023:13.4.5.3 SR4; a file made line sequential by its RECORD DELIMITER clause can, and that
    /// clause is then on fixed-length records.)</summary>
    public bool HasVariableLengthRecords =>
        RecordSizeVaries || (Organization is FileOrganization.LineSequential && RecordContains is null);

    /// <summary>The PADDING CHARACTER clause as written (§1985:VII.2.7, §2002:12.3.4.10; deleted from 2014), or null when
    /// the entry writes none. Wise Owl COBOL has no blocking model, so the padding character
    /// changes no I-O; the clause's readers are its own syntax rules and the external file connector's entry identity,
    /// which §1985:VII.2.7.4 GR6 and §2002:12.3.4.3 GR1h make include "the same specification of the PADDING CHARACTER
    /// clause" (<c>FileEntryIdentity.Segments</c>).</summary>
    public PaddingCharacterSpec? Padding { get; set; }

    /// <summary>Whether an I-O-CONTROL APPLY COMMIT clause (ISO §2023:12.4.6.3) names this file: the static,
    /// source-level property the standard calls "subject to an APPLY COMMIT clause", as distinct from
    /// §2023:12.4.6.3.4 GR5's runtime notion of a clause being <i>active</i>. Set by
    /// <c>IoControlBinder.BindIoControl</c>, which runs after the file control entries are bound (the clause is in a
    /// different paragraph, so this fact is not knowable while a SELECT is being bound).
    /// <para>It is also the fact that the file is under commit control at run time, for every organization §2023:9.1.18.2
    /// admits: §2023:14.6.13.1.3 GR8's emission (<c>SequentialIoEmitter.Item8Applies</c>), its
    /// EC-FLOW-ROLLBACK declaration (<c>StatementRaiseDeclarations.NodeKindRaises</c>) and the syntax rules that key on subject-hood
    /// (§2023:14.9.27.3 SR8's leading conjunct, read at <c>OpenRules.CheckOpenSharingAllOther</c>)
    /// read it.</para></summary>
    public bool SubjectToApplyCommit { get; set; }

    /// <summary>The LINAGE clause's logical-page model (ISO §2023:13.18.34), or null when the FD has no LINAGE clause.
    /// Its presence generates the file's LINAGE-COUNTER register (§2023:8.4.3.14 / §2023:13.18.34.4 GR7a) and enables the
    /// WRITE END-OF-PAGE phrases (§2023:14.9.51.3 SR19). Data-name operands resolve post-build in
    /// <c>FileResolver.ResolveFiles</c> (the <see cref="VaryingDependingItem"/> pattern).</summary>
    public LinageInfo? Linage { get; set; }

    /// <summary>The implicit description of the file's LINAGE-COUNTER as a data item (ISO §2023:8.4.3.14.4 GR1), made by the first reference that
    /// modifies the register (<c>CounterResolver.ModifiedLinageCounter</c>); null before it.</summary>
    public DataItem? LinageCounterRegister { get; set; }

    /// <summary>The one rule of whether a file can be opened EXTEND, as the causes that say it cannot: only a file
    /// in the sequential access mode (§1985:VIII.4.4.3 SR1, §1985:IX.4.4.3 SR1), with no LINAGE clause (§1985:VII.4.3.3 SR3), that
    /// does not reside on a multiple file reel (§1985:VII.4.3.3 SR2; a report file's OPEN is the Report Writer's, which restates
    /// only GR20 d) is ever opened EXTEND. <c>OpenRules.CheckOpenModeForFile</c> draws one diagnostic per flag set and
    /// <see cref="CanOpenExtend"/> is "none set", so the refusal and the applicability of a USE ... ON EXTEND procedure cannot
    /// disagree about a file (<c>FileModelExtendTests.ExtendRefusals_*</c> walks the attribute combinations).</summary>
    public ExtendRefusal ExtendRefusals =>
        (AccessMode is not FileAccessMode.Sequential ? ExtendRefusal.AccessMode : ExtendRefusal.None)
        | (Linage is not null ? ExtendRefusal.Linage : ExtendRefusal.None)
        | (!IsReportFile && MultipleFileReels.Count > 0 ? ExtendRefusal.MultipleFileReel : ExtendRefusal.None);

    /// <summary>Whether the file can ever be open in the extend mode (<see cref="ExtendRefusals"/> names none). A USE ... ON EXTEND
    /// procedure runs "for any file open in the extend mode" (§1985:VII.4.6.4 GR5e), so for a file that is never open in it the
    /// procedure is never applicable.</summary>
    public bool CanOpenExtend => ExtendRefusals == ExtendRefusal.None;

    /// <summary>The occurrences this file's own clauses name (<see cref="ClauseOccurrence"/>): FILE STATUS, RELATIVE KEY, ASSIGN USING, RECORD
    /// VARYING DEPENDING ON, each LINAGE operand and PADDING CHARACTER. Every input-output statement on the file identifies those it reads
    /// (<c>FileOperandResolution.ScreenEvaluatedClauseOccurrences</c>).</summary>
    public IEnumerable<ClauseOccurrence> ClauseOccurrences
    {
        get
        {
            yield return FileStatusOccurrence;
            yield return RelativeKeyOccurrence;
            yield return AssignUsingOccurrence;
            yield return VaryingDependingOccurrence;
            foreach (var op in Linage?.Operands ?? []) yield return op.Occurrence;
            if (Padding is { } padding) yield return padding.Occurrence;
        }
    }

    /// <summary>The one list of the data items this FILE's own clauses name outside its RECORD AREA:
    /// the ASSIGN … USING item (ISO §2023:12.4.5.3), the FILE STATUS item (§2023:12.4.5.8), the RELATIVE KEY item (§2023:12.4.5.13), the
    /// RECORD VARYING … DEPENDING ON item (§2023:13.18.43), the LINAGE operands' items (§2023:13.18.34), and the items a subscript of
    /// one of them reads (<see cref="ClauseOccurrence.ItemsRead"/>, identified with the item). Each is an operand
    /// of the file, not a name a statement writes, so every input-output statement on the file reads it - including a
    /// statement of a program contained in the one that declares a GLOBAL file, which may not name the item
    /// (§2023:13.18.27.4 GR2: only a global name is referenced without being described again) and still reaches its storage
    /// through the file. <c>DataForests.GlobalOperandRoots</c> reads this list; a new data-item operand of this
    /// class belongs on it unless it is record-resident.</summary>
    public IEnumerable<DataItem> ClauseOperandItems
    {
        get
        {
            if (AssignUsingItem is { } assign) yield return assign;
            if (FileStatusItem is { } status) yield return status;
            if (RelativeKeyItem is { } relative) yield return relative;
            foreach (var read in FileStatusOccurrence.ItemsRead.Concat(RelativeKeyOccurrence.ItemsRead)
                         .Concat(AssignUsingOccurrence.ItemsRead).Concat(VaryingDependingOccurrence.ItemsRead)
                         .Concat(Linage?.Operands.SelectMany(o => o.Occurrence.ItemsRead) ?? []))
                yield return read;
            if (VaryingDependingItem is { } depending) yield return depending;
            foreach (var op in Linage?.Operands ?? [])
                if (op.Item is { } linage) yield return linage;
        }
    }

    /// <summary>The variable-length minimum record size in BYTES: integer-2 when the clause states it, else
    /// ISO §2023:13.18.43.4 GR9's "the least number of bytes described for a record in that file" (each record by
    /// <see cref="RecordLayout.MinRecordSize"/>, GR8 a); −1 for fixed-length records.
    /// <para>One formula for both arms that reach it: an explicit Format 2/3 clause that omits integer-2, and
    /// the implied Format 2 clause of <see cref="ImpliesVariableFormat"/> (§2023:13.18.43.4 GR5b) states the implied
    /// integer-2 as the same smallest record). <see cref="VaryMax"/> is its twin.</para></summary>
    public int VaryMin => !RecordSizeVaries ? -1
        : Varying is { BoundsEnforced: true, Min: { } stated } ? stated
        : Records.Count == 0 ? 1 : Records.Min(RecordLayout.MinRecordSize);

    /// <summary>The variable-length maximum record size in BYTES, integer-3 when the clause states it, else
    /// ISO §2023:13.18.43.4 GR10's "the greatest number of bytes described for a record in that file" (each record by
    /// <see cref="RecordLayout.MaxRecordSize"/>, GR8 b, a dynamic-length member at its maximum), which is
    /// <see cref="RecordMax"/>; −1 for fixed-length records.
    /// <para>One formula for both arms. Reading <see cref="RecordWidth"/> in the explicit arm
    /// (the character area's width, which leaves out every out-of-line and dynamic extent) while the implied
    /// Format 2 arm reads <see cref="RecordMax"/> would make `RECORD IS VARYING IN SIZE` over a record with a
    /// DYNAMIC LENGTH member refuse (status 44) the very record the same program without the clause
    /// writes.</para></summary>
    public int VaryMax => !RecordSizeVaries ? -1
        : Varying is { BoundsEnforced: true, Max: { } stated } ? stated
        : Math.Max(1, RecordMax);

    /// <summary>True when the file's record size varies: an explicit variable-length RECORD clause, or the
    /// implied Format 2 clause of <see cref="ImpliesVariableFormat"/>. The one question every registration asks
    /// before passing <see cref="VaryMin"/>/<see cref="VaryMax"/> to its connector.</summary>
    public bool RecordSizeVaries => Varying is not null || ImpliesVariableFormat;

    /// <summary>The smallest and the largest record, in BYTES, this file description entry describes: the quantity
    /// the SORT and MERGE record-size syntax rules compare between a sort-merge file and the USING and GIVING files
    /// of the statement (§2023:14.9.40.3 SR5 / SR11, §2023:14.9.24.3 SR3 / SR12). A variable-length file describes the range
    /// <see cref="VaryMin"/>..<see cref="VaryMax"/> (the clause's integers, else GR9 / GR10's smallest and largest
    /// record description); a fixed-length file describes the one record <see cref="RecordWidth"/>: integer-1 of an
    /// explicit Format 1 clause, else the largest record description entry (§2023:13.18.43.4 GR5a, GR6), so the rules'
    /// "the record described for file-name-n" is that size.
    /// <para>A FORMAT 3 clause whose integers do not bound the RECORDS (<see cref="VaryingRecordInfo.BoundsEnforced"/> false, --std 85)
    /// describes each record at its maximum: §1985:VII.3.8.4 GR15 makes the size of a format 3 record "the sum of the
    /// maximum number of characters in any variable length item subordinate to the record", so an OCCURS DEPENDING ON table counts at its
    /// maximum occurrences (<see cref="RecordLayout.MaxRecordSize"/>), not at the minimum GR5a gives a Format 2 record (<see cref="RecordLayout.MinRecordSize"/>).
    /// That is the size the SORT/MERGE rules compare. <see cref="VaryMin"/> stays the descriptions' own minimum: it is the bound of
    /// the connector, which §1985:VII.3.8.4 GR13 lets carry variable length records, so a WRITE of a shorter ODO record stays legal (sent no
    /// shorter than <see cref="ReleaseFloor"/> on a keyed file).</para></summary>
    public (int Min, int Max) RecordSizeRange => !RecordSizeVaries ? (RecordWidth, RecordWidth)
        : Varying is { BoundsEnforced: false } ? (Records.Count == 0 ? 1 : Records.Min(RecordLayout.MaxRecordSize), VaryMax)
        : (VaryMin, VaryMax);

    /// <summary>The minimum record size "SPECIFIED FOR THE FILE": the x of §1985:IX.2.7.3 SR4 and §1985:IX.2.5.3 SR5 (a key of an
    /// indexed file) and of the SORT and MERGE key rule (§1985:VII.3.8.4 GR14 names the RECORD clause's integer-4 "the minimum number of characters
    /// in the smallest size data record"), and §2023:12.4.5.12.3 SR4's n: the RECORD clause's own lower integer (integer-2 or integer-4) when it
    /// writes one, else the descriptions' smallest (<see cref="RecordSizeRange"/>, §2023:13.18.43.4 GR9). Meaningful only when <see cref="RecordSizeVaries"/>.
    /// <para>At --std 85 a format 3 integer-4 is not a floor, so the minimum is the smaller of it and the smallest record described.
    /// §1985:VII.3.8.4 GR14 goes on: "the size of each data record is completely defined in the record description entry", and no 1985 rule makes a
    /// WRITE shorter than integer-4 unsuccessful (<see cref="VaryingRecordInfo.BoundsEnforced"/> false), so a record described smaller than integer-4 is
    /// written at its own size. Taking integer-4 alone would admit a key past such a record (RECORD CONTAINS 30 TO 50 over a 10-character record, a key at 21..25:
    /// the WRITE would answer 00 and a READ by the key 23). The smallest record described is measured as GR15 sizes a format 3 record, "the sum of the maximum number of
    /// characters in any variable length item subordinate to the record" (<see cref="RecordSizeRange"/>'s minimum), not by
    /// <see cref="VaryMin"/>'s minimum occurrences: an OCCURS DEPENDING ON record's described size is its maximum. (GR15's next sentence, "This sum may
    /// be different from the actual size of the record", points at the Selection of Character Representation, SYNCHRONIZED and USAGE rules, the slack of
    /// a representation; it says nothing of OCCURS DEPENDING.) Such a record can still be written at fewer occurrences, shorter than x, and a key near
    /// x's edge would then be missing from it, so the WRITE, REWRITE and RELEASE never send it shorter than x (<see cref="ReleaseFloor"/>).
    /// Where the integers bound the WRITE (format 2, and format 3 from 2002 under §2023:13.18.43.4 GR19, which makes a WRITE unsuccessful
    /// when the record "is less than integer-4 or greater than integer-5") no shorter record is ever written, and the stated integer is the answer.</para></summary>
    public int SpecifiedMinRecordSize => Varying switch
    {
        { BoundsEnforced: false, Min: { } stated } => Math.Min(stated, RecordSizeRange.Min),
        { Min: { } stated } => stated,
        _ => RecordSizeRange.Min,
    };

    /// <summary>The fewest characters a WRITE, REWRITE or RELEASE of <paramref name="record"/> transfers, or null when the
    /// record's own current size always serves. Non-null only at --std 85 for a format 3 clause (<see cref="VaryingRecordInfo.BoundsEnforced"/>
    /// false) of a file whose records are keyed by position, an indexed file or a sort-merge file, for a record whose OCCURS DEPENDING ON
    /// minimum is shorter than <see cref="SpecifiedMinRecordSize"/> (x): the answer is x.
    /// <para>The key rules admit a record key or a sort key that lies within x (§1985:IX.2.7.3 SR4, §1985:IX.2.5.3 SR5, §1985:XI.4.4.3 SR4f), and x
    /// counts an OCCURS DEPENDING ON table at its maximum (GR15). The record is sent at its current occurrences (§1985:II.2.1.4.2:
    /// "The length of a record is affected by ... the DEPENDING phrase of an OCCURS clause"; §1985:VII.3.8.4 GR13 leaves format 3's fixed or variable
    /// length to the implementor, and the connector carries variable length records), so at few occurrences it can end before such a key. Yet the
    /// WRITE of an indexed file keys the record by "the contents of the record keys" in the record area (§1985:IX.4.9.4 GR11), whose prime key "must be
    /// set by the program to the desired value prior to the execution of the WRITE statement" (GR13) and be unique (GR12), and the 1985 I-O status
    /// has no boundary violation for a format 3 record ('44' is the RECORD IS VARYING clause's alone, §1985:IX.1.3.4). Sending the record cut short
    /// would key it by spaces: two WRITEs of distinct prime keys would answer 22 and a READ by either key 23. So a record shorter than x is sent at x, the
    /// positions past its current occurrences being the record area's content there (determination D-WRT1, <see cref="TransfersPastRecord"/>):
    /// every key the rules admitted is inside the record, as the program set it. x never exceeds the record's GR15 size, so the record stays within
    /// its own description.</para></summary>
    public int? ReleaseFloor(DataItem record) =>
        Varying is { BoundsEnforced: false } && (Organization == FileOrganization.Indexed || IsSortMerge)
        && HoldsRecord(record) && !RecordLayout.IsOutOfLineRecord(record)
        && RecordLayout.MinRecordSize(record) < SpecifiedMinRecordSize ? SpecifiedMinRecordSize : null;

    /// <summary>Determination D-FRA (docs/conformance/3), ISO §2023:13.18.43.4 GR5: "If the
    /// RECORD clause is not specified, an implicit format 1 or format 2 RECORD clause is assumed to be
    /// specified. This implicit RECORD clause is defined by the implementor". Wise Owl COBOL implies format 2 exactly
    /// when a record description is VARIABLE-LENGTH (a dynamic-length elementary record, or a variable-length
    /// group, §2023:8.5.1.12.1): such a record has no one size, and §2023:13.18.43.4 GR13c already sizes a record containing a
    /// variable-occurrence item by its extent at the time of the output statement, which is what WRITE sends.
    /// Every other file has the implied Format 1.
    /// <para>An explicit format 1 clause keeps the file fixed. The implied clause above is
    /// GR5's, for a file whose entry writes NO RECORD clause; an explicit <c>RECORD CONTAINS integer-1</c> states
    /// the record type, and GR6 reads "Format 1 is used to specify fixed-length records" while §2023:9.1.6 makes that
    /// type and size a fixed file attribute every program using the file shares: a second program describing
    /// the same file as <c>RECORD CONTAINS 20</c> over <c>PIC X(20)</c> has the same attributes and must read the
    /// same bytes. Such a file therefore registers as FIXED, and a record of it that holds variable-length
    /// members is carried in the FIXED form (<see cref="FixedFormRecords"/>), not framed.</para>
    /// <para>RECORDING MODE V or S (<see cref="RecordingMode"/>), an extension, says the same of a file whose records are described
    /// with fixed lengths: the implied clause is then format 2, whatever the lengths, and a <c>RECORD CONTAINS integer-1</c>
    /// states the largest record.</para></summary>
    public bool ImpliesVariableFormat => Varying is null
        && (RecordingMode is { IsVariable: true } || RecordContains is null && Records.Any(RecordLayout.IsVariableLengthRecord));

    /// <summary>The RECORDING MODE clause of the entry (an extension, <c>ExtensionIds.RecordingMode</c>), or null when it writes none or the file is not
    /// record sequential, where the clause chooses nothing.</summary>
    public RecordingModeClause? RecordingMode { get; set; }

    /// <summary>Determination D-FRA (vi) (docs/conformance/3): a file whose RECORD clause is an
    /// explicit Format 1 (<c>RECORD CONTAINS integer-1</c>, fixed-length records, §2023:13.18.43.4 GR6) and whose records
    /// hold VARIABLE-LENGTH members. Its physical records are the plain fixed blocks of every Format 1 file, with
    /// no frame to carry a control table, so each such record is carried in the FIXED form: every member at the
    /// position it has when it holds its maximum size, padded with spaces
    /// (<c>CobolContiguousLayout.ToFixedForm</c>), and a READ takes each member back at that width and drops the
    /// padding (<c>CobolContiguousLayout.Decompose</c> with <c>fixedForm</c>). Its consumers: the READ landing
    /// (<c>SequentialIoEmitter.EmitRecordAreaStore</c>, which every READ organization and the sort RETURN route through) and
    /// the indexed key registration (<c>KeyedIoEmitter.KeyWindow</c>: the key sits at one position, its fixed-form offset);
    /// the WRITE side needs no answer, because a fixed-type connector applies the form to every record it is sent with
    /// its layout's extent table, and a REWRITE's record-name-1 size is <see cref="RecordLayout.MaxRecordSize"/>
    /// (<c>WriteEmitter.RewriteLengthArg</c>).</summary>
    public bool FixedFormRecords =>
        !IsSortMerge && !RecordSizeVaries && RecordContains is not null && Records.Any(RecordLayout.IsVariableLengthRecord);

    /// <summary>The maximum size specified by the record description entries: ISO §2023:14.9.30.4 GR14/GR15's
    /// truncation bound ("the record is truncated on the right to the maximum size"), computed by
    /// <see cref="RecordLayout.MaxRecordSize"/>. It equals <see cref="RecordWidth"/> for every file whose records are all
    /// character-window records; it exceeds it only for a variable-length record, whose dynamic members reach
    /// past the character area (D-FRA).</summary>
    public int RecordMax => Records.Count == 0 ? 0 : Math.Max(RecordWidth, Records.Max(RecordLayout.MaxRecordSize));

    /// <summary>The RECORD clause sizes a record larger than every record description: a Format 1
    /// <c>RECORD CONTAINS integer-1</c> whose integer-1 exceeds the largest description (legal, the descriptions may be
    /// smaller, §1985:VII.3.8.3 SR1, §2023:13.18.43.3 SR3), or a Format 2 <c>RECORD IS VARYING … TO integer-3</c> whose
    /// integer-3 does. The record the file holds is then longer than any record area item: §2023:13.18.43.4 GR6 /
    /// GR7 and §1985:VII.3.8.4 GR3 give each record the clause's size, §2023:14.9.30.4 GR4b (§1985:VII.4.4.4 GR8b) moves the
    /// current record sized by the RECORD clause, and §2023:13.18.43.4 GR16 / §1985:VII.3.8.4 GR12 count its bytes, so the
    /// implied move of an INTO phrase sends the record at its own length and not the area's description-wide image. False
    /// for Format 3, whose records the descriptions size completely (§2023:13.18.43.4 GR18), and for a file with a
    /// variable-length record, whose contiguous image the area already states (D-FRA).</summary>
    public bool RecordClauseExceedsDescriptions =>
        Records.Count > 0 && !Records.Any(RecordLayout.IsVariableLengthRecord)
        && (Varying is { } v ? v.VaryingClause && VaryMax > Records.Max(RecordLayout.MaxRecordSize) : RecordContains > Records.Max(RecordLayout.MaxRecordSize));

    /// <summary>The largest record a line sequential READ delivers whole: the bound <see cref="RecordMax"/> gives
    /// the connector's truncation rule (§2023:14.9.30.4 GR15, a record longer than "the maximum size specified by the record
    /// description entries" is "truncated on the right to the maximum size", the READ '06'), widened to integer-3 of a Format 2
    /// clause that exceeds every description. GR15's descriptions' maximum is read as the record sizes the RECORD clause gives
    /// them when one is written (our reading of the 1985 text of the
    /// same sentence, §1985:VII.4.4.4 GR13, applied to 2023): §2023:13.18.43.4 GR7 makes integer-3
    /// "the maximum number of bytes in any record of the file" and GR2 makes the clause the size of the records in the record
    /// area, so a line of up to integer-3 bytes is one record of the file and not an over-length one; SR4 lets the descriptions
    /// be narrower than the clause (<see cref="RecordClauseExceedsDescriptions"/>), and the record the READ delivers is then
    /// wider than the area (<c>RecordArea.CurrentRecord</c>, which INTO sends, GR16, and whose positions past the area a REWRITE
    /// writes back, <c>RecordArea.WithAreaTail</c>). Equals <see cref="RecordMax"/> for every
    /// other file, Format 3 included (GR18: the descriptions size its records completely).</summary>
    public int RecordReadBound =>
        RecordClauseExceedsDescriptions && Varying is { VaryingClause: true } ? Math.Max(RecordMax, VaryMax) : RecordMax;

    /// <summary>The one reader of which §2023:13.18.43.2 general format this file description entry's RECORD clause
    /// was written in, and of the integers it states: the projection every §2023:13.18.43.3 syntax rule is stated
    /// over (<see cref="RecordClauseFacts"/>). Null when the entry writes no RECORD clause, which is the one case
    /// those rules have nothing to say about (§2023:13.18.43.4 GR5 then implies one, and an implied clause is derived
    /// from the record descriptions and cannot contradict them).
    /// <para>It is a projection of <see cref="Varying"/> and <see cref="RecordContains"/>, never a third copy of
    /// the clause: those two already discriminate all three formats between them (Format 1 is
    /// <c>Varying is null</c> with a stated <c>RecordContains</c>, Format 2 is
    /// <c>Varying.VaryingClause</c>, Format 3 is the remaining variable-length shape) and a stored duplicate is
    /// the copy that would drift.</para></summary>
    public RecordClauseFacts? RecordClause => Varying is { } v
        ? new RecordClauseFacts(v.VaryingClause ? RecordClauseFormat.Varying : RecordClauseFormat.FixedOrVariable,
            v.Min, v.Max, RecordClauseAt)
        : RecordContains is { } n ? new RecordClauseFacts(RecordClauseFormat.Fixed, null, n, RecordClauseAt)
        : null;

    /// <summary>The records of this file's area that ride out of line (<see cref="RecordLayout.IsOutOfLineRecord"/>) and are
    /// not <see cref="AreaRecord"/> itself, together with those of every file that shares the area through a
    /// record-area SAME clause (§2023:12.4.6.4.4 GR2, "two or more files ... are to share a memory area for
    /// processing the current logical record"). A READ / RETURN on this file makes the current record available
    /// in each of them: the out-of-line half of the one-area rule; the character half is the shared
    /// backing.</summary>
    public IEnumerable<DataItem> OutOfLineRecords => OutOfLineRecordsOfArea(except: AreaRecord);

    /// <summary>This file and every file that shares its record area through a record-area SAME clause
    /// (§2023:12.4.6.4.4 GR2): the files whose records are "the area" for every rule that names it.</summary>
    public IEnumerable<FileModel> AreaFiles => new[] { this }.Concat(SameRecordAreaPeers);

    /// <summary>The one enumeration of the out-of-line records of the shared area (D-FRA), other
    /// than <paramref name="except"/>: what a READ / RETURN (<see cref="OutOfLineRecords"/>, which excepts the
    /// area record it stores through) and a WRITE / REWRITE / RELEASE of a record (<c>except</c> = the released
    /// record, which already holds the value, §2023:14.9.51.4 GR4, §2023:14.9.35.4 GR6, §2023:14.9.32.4 GR3) make a
    /// record available in. One definition of "the other records of the area", so the two directions cannot
    /// disagree about which records they reach.</summary>
    public IEnumerable<DataItem> OutOfLineRecordsOfArea(DataItem? except) =>
        AreaFiles.SelectMany(f => f.Records)
            .Where(r => RecordLayout.IsOutOfLineRecord(r) && !ReferenceEquals(r, except)).Distinct();

    /// <summary>Every I-O-CONTROL SAME clause that names this file, in source order, the one model of the clause's
    /// membership (§2023:12.4.6.2 Formats 1-3: SAME AREA, SAME RECORD AREA, SAME SORT AREA, SAME SORT-MERGE AREA), recorded
    /// by <c>IoControlBinder.BindIoControl</c> for every format. It keeps every format, not the RECORD AREA format alone,
    /// so the SORT/MERGE rules that read the other three have something
    /// to look at (§2023:14.9.40.3 SR10, §2023:14.9.24.3 SR11).</summary>
    public List<SameClause> SameClauses { get; } = [];

    /// <summary>Every X3.23-1985 MULTIPLE FILE TAPE clause that names this file, in source order: the one model of "this
    /// file resides on a multiple file reel" (§1985:VII.2.11.3 GR1), recorded by <c>IoControlBinder.ScreenMultipleFileClause</c>
    /// at every edition the clause compiles (it is deleted from 2002, COBOL0902). Empty for a file no clause names.</summary>
    public List<MultipleFileReel> MultipleFileReels { get; } = [];

    /// <summary>This file's X3.23-1985 RERUN clause of the integer-1 RECORDS form (§1985:VII.2.12.4 GR2d): the device
    /// implementor-name-1 names and integer-1, recorded by <c>IoControlBinder.ScreenRerunClauses</c> for a clause whose
    /// syntax rules held and whose integer-1 is nonzero. At most one per file, by §1985:VII.2.12.3 SR4 a.
    /// Null for a file no such clause names. The code generator registers it on the file's connector, which writes the
    /// rerun information.</summary>
    public RerunRecordsClause? RerunRecords { get; set; }

    /// <summary>The other files named with this one in a record-area SAME clause that give the area a record
    /// (§2023:12.4.6.4.4 GR2): derived from <see cref="SameClauses"/>, so there is no second membership model.</summary>
    public IEnumerable<FileModel> SameRecordAreaPeers =>
        SameClauses.Where(c => c.Kind == SameClauseKind.RecordArea).SelectMany(c => c.Members)
            .Where(o => !ReferenceEquals(o, this) && o.Records.Count > 0).Distinct();

    /// <summary>The files whose record areas are this file's storage: <see cref="AreaFiles"/>, and every file
    /// named with this one in a SAME AREA clause, which shares "all storage areas assigned to the files" (§1985:VII.2.13.4 GR1)
    /// though not the current logical record. Derived from <see cref="SameClauses"/> like <see cref="SameRecordAreaPeers"/>;
    /// asked by the rule that a FROM or INTO operand is not the file's record area (<c>StorageSharing.IsRecordAreaOf</c>).</summary>
    public IEnumerable<FileModel> StorageSharingFiles =>
        AreaFiles.Concat(SameClauses.Where(c => c.Kind == SameClauseKind.Area).SelectMany(c => c.Members)
            .Where(o => !ReferenceEquals(o, this))).Distinct();

    /// <summary>The first record of this file that has a character window: the anchor every other
    /// character-window record implicitly redefines (§2023:13.18.33.4 GR3), or null when every record is out of
    /// line.</summary>
    public DataItem? CharacterAnchor => Records.FirstOrDefault(r => !RecordLayout.IsOutOfLineRecord(r));

    /// <summary>The record area's width in bytes, what every connector registration, the SORT/MERGE record
    /// length and the fixed-file attributes read (ISO §2023:13.18.43.4 GR2: "The implicit or explicit RECORD clause
    /// specifies the size of records in the record area"). Two sources, one answer:
    /// <list type="bullet">
    ///   <item>an explicit Format 1 clause, <see cref="RecordContains"/>: §2023:13.18.43.4 GR6, "Integer-1 specifies
    ///         the number of bytes contained in each record in the file". §2023:13.18.43.3 SR3 lets every record
    ///         description be smaller than integer-1, so the descriptions do not size such a file (sized by 10-byte descriptions, two WRITEs
    ///         under <c>RECORD CONTAINS 20</c> would make one 20-byte record);</item>
    ///   <item>otherwise the descriptions' PHYSICAL (codec) width, the max over the records of the extent the
    ///         emitted <c>AsImage()</c>/<c>FromImage()</c> spans, which is §2023:13.18.43.4 GR5a's implied
    ///         "record size of the largest record description entry" (<c>ImageWidth</c> would under-count a
    ///         record whose REDEFINES redefiner is wider than its target: the codec spans the class-max
    ///         backing, §2023:13.18.44).</item>
    /// </list>
    /// The maximum of the two is taken so a program SR3 has already refused (a description larger than
    /// integer-1) still sizes an area that holds its records. A variable-length file's bounds are
    /// <see cref="VaryMin"/>/<see cref="VaryMax"/>; this stays its character area.</summary>
    public int RecordWidth => Math.Max(RecordContains ?? 0,
        Records.Count == 0 ? 0 : Records.Max(Model.RecordLayout.PhysicalWidth));

    /// <summary>The one answer to "which space fills a short record of a SORT/MERGE transfer", asked
    /// of file-name-2/-3 on the USING side and of file-name-4/-3 on the GIVING side: <i>"If there is only one record
    /// description entry associated with the file … and that record is described as a national data item or as an
    /// elementary data item of usage national and of category numeric, numeric-edited, or boolean, the record is
    /// filled with national space characters"</i> (§2023:14.9.24.4 GR2a / GR13 a), §2023:14.9.40.4 GR7a / GR16 a)); otherwise
    /// it is <i>"filled with alphanumeric space characters"</i> (c). Written once, over the FD's own record
    /// descriptions, so the USING release and the GIVING write cannot answer differently, and it is not the
    /// connector's <c>RecordArea.National</c>, which is §2023:14.9.30.4 GR15's per-record-area test (any national record
    /// description of the FD) for the READ's own fill.
    /// <para>Determination, SORT GR16 a) / b) print <i>"file-name-2"</i> where the rule's own lead-in names the GIVING
    /// file (<i>"If the file referenced by file-name-3 contains only fixed-length records"</i>) and its MERGE twin
    /// (§2023:14.9.24.4 GR13a) names file-name-4; the printed name is a slip of the standard, so the GIVING side reads the
    /// record descriptions of the GIVING file.</para>
    /// <para>Arm b) (several record descriptions with a SELECT WHEN clause, the clause choosing the description) is decided at run time,
    /// <c>SortTransferEmitter.ShortRecordFillNational</c> asks <c>CobolFile.SelectedRecordIsNational</c> of the record being transferred, because the
    /// selected entry depends on the record (docs/conformance/3/D-SMF.md). This member answers every file that has no such
    /// selection.</para></summary>
    public bool ShortRecordFillNational => Records is [{ } only] && IsNationalRecord(only);

    /// <summary>The one answer to "is this record description national?": the standard's own wording, "described as a
    /// national data item or as an elementary data item of usage national and of category numeric, numeric-edited, or
    /// boolean" (§2023:14.9.40.4 GR7a / GR16 a)), over the item's operand category (<see cref="DataItem.OperandPic"/>, which
    /// answers a GROUP-USAGE NATIONAL group's as-if national picture, §2023:13.18.29.4 GR2b). The same question decides
    /// <see cref="ShortRecordFillNational"/> (a sort transfer's fill), a file's record-AREA category
    /// (<see cref="RecordAreaIsNational"/>, §2023:14.9.30.4 GR15) and a WRITE / REWRITE's record-name-1 category
    /// (§2023:14.9.51.4 GR21 / GR22, §2023:14.9.35.4 GR17), so the three cannot answer it differently.</summary>
    public static bool IsNationalRecord(DataItem record) =>
        // A usage-national item is of category boolean, national, national-edited, numeric or numeric-edited
        // (§2023:13.18.60.3 SR12), so its USAGE is the whole test (a national answer is usage-keyed).
        record.OperandPic is { Usage: Usage.National };

    /// <summary>§2023:14.9.30.4 GR15's record-area category ("the record-area associated with file-name-1 is specified
    /// implicitly or explicitly as national") true when any record description of the FD is national, because every
    /// level-1 entry under an FD redefines the same area (§2023:13.18.33.4 GR3). It is the category of the
    /// area a READ fills and a SORT's implicit WRITE has no record-name for; a WRITE or REWRITE is keyed on
    /// record-name-1 instead (<see cref="IsNationalRecord"/>).</summary>
    public bool RecordAreaIsNational => Records.Any(IsNationalRecord);

    /// <summary>The record description whose view spans the whole record area, the largest one (ISO §2023:13.18.33.4
    /// GR3: level-1 entries under an FD are "implicit redefinitions of the same area"; §2023:13.18.43.4 GR5a sizes it
    /// as "the record size of the largest record description entry"). Reading a record makes it available in the
    /// whole area, so every area-wide store/read (sequential and keyed READ, sort RETURN) must go through this
    /// record's view: a shorter <c>Records[0]</c> window would truncate the splice (ST111A's 50/75/100 FD,
    /// RL106A's 56/102 pair). Null when the FD has no record description.
    /// <para>An out-of-line record (<see cref="RecordLayout.IsOutOfLineRecord"/>) is never chosen while a character-window
    /// record exists: it has no window over the character area, and its image width is not the
    /// area's. When every record is out of line the first one is the area (the file's only storage).</para>
    /// <para>"Largest" is measured in bytes (<see cref="Model.RecordLayout.PhysicalWidth"/>), the unit
    /// <see cref="RecordWidth"/> sizes the area in (§2023:13.18.43.4 GR3's sibling). Measured in the
    /// carrier's character positions (<c>ImageWidth</c>) a <c>PIC N(10)</c> record (20 bytes, D-N1) would lose to a
    /// <c>PIC X(15)</c> one, and a READ would splice the 20-byte record through the 15-byte view, so the national
    /// record would receive seven and a half characters.</para></summary>
    public DataItem? AreaRecord => Records.Count == 0 ? null
        : Records.Where(r => !RecordLayout.IsOutOfLineRecord(r)).MaxBy(Model.RecordLayout.PhysicalWidth) ?? Records[0];

    /// <summary>Whether <see cref="AreaRecord"/> is the only description of this file's record area: the file has one
    /// record and no record-area SAME clause shares the area with another file's records (§2023:13.18.33.4 GR3: multiple
    /// level 1 entries of an FD are implicit redefinitions of the same area; §2023:12.4.6.4.4 GR2: so are a SAME RECORD
    /// AREA peer's), and the file is not EXTERNAL (§2023:13.18.22.4 GR4b: the data of an external file's records "may be
    /// accessed by any runtime element in the run unit that describes the same file and records as external", and this
    /// compiler binds that area to one run-unit cell every describing element reads, so another element's complete
    /// redefinition of it (GR6) reads what this element's READ deposits. A READ / RETURN into an area with one description
    /// is a store into the record's own item, so a boolean record converts the characters it receives (determination
    /// D-B5); into a shared area the bytes are every description's, and no record's conversion may
    /// rewrite what the others read.</summary>
    public bool AreaHasOneDescription => Records.Count == 1 && !IsExternal && !SameRecordAreaPeers.Any();

    /// <summary>Determination D-WRT1 (docs/conformance/3.1), the one answer to "does a WRITE or
    /// REWRITE of <paramref name="record"/> transfer bytes that extend outside the end of record-name-1?", the
    /// premise of §2023:14.9.51.4 GR13 and §2023:14.9.35.4 GR15 (Annex A.2 items 64 and 49), whose content those rules leave
    /// undefined, and of the same rules at COBOL-2002, §2002:14.8.47.3 GR12 and §2002:14.8.33.3 GR15 (the 2002 Annex B.2 items
    /// 68 and 48: "the bytes that extend beyond the end of the record"); the mechanism runs at every edition.
    /// Wise Owl COBOL's determination is that such a byte is the record AREA's content at its position
    /// (§2023:13.18.33.4 GR3: every level-1 entry is an implicit redefinition of the same area), so a statement that
    /// transfers more than record-name-1 sends <see cref="AreaRecord"/>'s image instead of record-name-1's own.
    /// <para>It transfers more exactly when all of these hold. (1) The number of bytes comes from somewhere other
    /// than record-name-1: the DEPENDING ON item (§2023:13.18.43.4 GR13a), a fixed-length file, whose every record is
    /// integer-1 bytes (GR6), or at --std 85 a keyed file's <see cref="ReleaseFloor"/>, a variable-length
    /// file without DEPENDING otherwise transfers record-name-1 itself (GR13 b/c).
    /// (2) The file is not LINE SEQUENTIAL, whose transfer is defined outright: a WRITE drops trailing spaces
    /// (§2023:14.9.51.4 GR21) or fills with spaces (GR22), and a REWRITE appends spaces (§2023:14.9.35.4 GR17c).
    /// (3) record-name-1 has a character window (<see cref="RecordLayout.IsOutOfLineRecord"/> records do not overlay the area,
    /// D-FRA), and (4) can be narrower than the area, whose widest such record <see cref="AreaRecord"/> is: it is a
    /// narrower description, or it holds an OCCURS DEPENDING table, whose current size is that of its occurrences at the time
    /// of execution (§2023:13.18.43.4 GR13c)) and so is the area's width only when the table is at its maximum (an ODO record of a fixed-length file sent at one occurrence would write spaces where the area holds the rest).</para>
    /// <para>(0) The statement's record is one of the file's. The implicit record of a <c>WRITE FILE</c> / <c>REWRITE FILE</c>
    /// (§2023:14.9.51.4 GR8, §2023:14.9.35.4 GR9) is the FROM operand under its own description, an item that
    /// overlays nothing in the area, so there is no area content to send past it: the statement sends that item's image and
    /// the runtime pads it as it pads any short record.</para></summary>
    public bool TransfersPastRecord(DataItem record) =>
        HoldsRecord(record) && Organization != FileOrganization.LineSequential && !RecordLayout.IsOutOfLineRecord(record)
        && AreaRecord is { } area
        && (Model.RecordLayout.PhysicalWidth(area) > Model.RecordLayout.PhysicalWidth(record) || RecordTree.HasOdoBeneath(record))
        && (Varying?.DependingOperand is not null || !RecordSizeVaries || ReleaseFloor(record) is not null);

    /// <summary>True for either sequential shape (record sequential or line sequential).</summary>
    public bool IsSequential => Organization is FileOrganization.Sequential or FileOrganization.LineSequential;
}

/// <summary>The variable-length record model of a RECORD clause (ISO §2023:13.18.43): the declared minimum/maximum
/// record sizes (null when unstated) and the <c>VARYING … DEPENDING ON</c> data-name (null when none, a
/// <c>RECORD CONTAINS m TO n</c> file varies without a length register).</summary>
/// <param name="Min">The smallest record size in bytes (integer-2 or integer-4), null when the clause states none.</param>
/// <param name="Max">The largest record size in bytes (integer-3 or integer-5), null when the clause states none.</param>
/// <param name="DependingOperand">Data-name-1 of the DEPENDING ON phrase as written, null when there is no such
/// phrase.</param>
/// <param name="VaryingClause">True for FORMAT 2 (<c>RECORD IS VARYING IN SIZE …</c>), false for FORMAT 3
/// (<c>RECORD CONTAINS integer-4 TO integer-5</c>). The two formats are not interchangeable even though both
/// describe variable-length records: §2023:13.18.43.4 GR16 (the READ/RETURN INTO sending size) is stated under the
/// FORMAT 2 heading, and §2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b designate the implied move an alphanumeric group
/// move only "If the file description entry contains a RECORD IS VARYING clause", a format-3 file's record size
/// is instead "completely defined in the record description entry" (GR18) and its move is classified normally.
/// This flag tells the two formats apart, which a rule keyed on the word
/// VARYING needs.</param>
public sealed record VaryingRecordInfo(int? Min, int? Max, WrittenDataName? DependingOperand, bool VaryingClause)
{
    /// <summary>Do the clause's integers bound the records a WRITE or REWRITE may send? Always for
    /// Format 2 (§2023:13.18.43.4 GR14; §1985:VII.1.3.5 names "the RECORD IS VARYING clause"). For Format 3
    /// (<c>RECORD CONTAINS integer-4 TO integer-5</c>) only where the edition's text states the rule
    /// (<see cref="WiseOwl.Cobol.Runtime.Control.DialectBehavior.RecordContainsRangeBindsRecordSize"/>: §2023:13.18.43.4 GR19);
    /// at --std 85 the integers only document the smallest and largest record sizes and "the size of each data record is
    /// completely defined in the record description entry" (§1985:VII.3.8.4 GR14).
    /// <see cref="FileModel.VaryMin"/>/<see cref="FileModel.VaryMax"/> then answer the record descriptions' own range,
    /// the one answer an unstated integer already gets (GR9/GR10), so the connector needs no second arm.
    /// Decided once, by <c>FileSectionBinder.BindRecordClause</c>.</summary>
    public bool BoundsEnforced { get; init; } = true;

    /// <summary>The source position of the DEPENDING ON data-name, where its post-build resolution reports.
    /// The RECORD clause is a file description entry clause, so the file control entry's cursor would point at
    /// a different line of the program.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor DependingAt { get; set; }
}

/// <summary>The RECORDING MODE clause of a record sequential file (IBM Enterprise COBOL): the mode as written, and where.</summary>
/// <param name="Mode">The mode the word names.</param>
/// <param name="Written">The word as written (<c>F</c>, <c>FIXED</c>).</param>
/// <param name="At">The clause's source position.</param>
public sealed record RecordingModeClause(RecordingMode Mode, string Written, WiseOwl.Cobol.Editions.DiagnosticCursor At)
{
    /// <summary>Whether the file keeps the length of each record: V, and S, whose spanning is a matter of blocks, which no file here has.</summary>
    public bool IsVariable => Mode is RecordingMode.Variable or RecordingMode.Spanned;
}

/// <summary>The recording modes of IBM Enterprise COBOL.</summary>
public enum RecordingMode
{
    /// <summary>F: every record has one length.</summary>
    Fixed,

    /// <summary>V: each record has its own length, which the file keeps.</summary>
    Variable,

    /// <summary>U: each record is a block, whose length the device keeps.</summary>
    Undefined,

    /// <summary>S: as V, and a record may span blocks.</summary>
    Spanned,
}

/// <summary>Which of the three general formats of ISO §2023:13.18.43.2 a RECORD clause was written in. The axis
/// §2023:13.18.43.3's syntax rules are cut on: SR3 is stated under FORMAT 1, SR4/SR5/SR6/SR7 under FORMAT 2, SR8/SR9
/// under FORMAT 3, and SR1/SR2 under all formats.</summary>
public enum RecordClauseFormat
{
    /// <summary>Format 1 (fixed-length): <c>RECORD CONTAINS integer-1 {BYTES|CHARACTERS}</c>.</summary>
    Fixed = 1,

    /// <summary>Format 2 (variable-length): <c>RECORD IS VARYING IN SIZE [FROM integer-2] [TO integer-3]
    /// {BYTES|CHARACTERS} [DEPENDING ON data-name-1]</c>.</summary>
    Varying = 2,

    /// <summary>Format 3 (fixed-or-variable-length): <c>RECORD CONTAINS integer-4 TO integer-5
    /// {BYTES|CHARACTERS}</c>.</summary>
    FixedOrVariable = 3,
}

/// <summary>One RECORD clause as written, reduced to what §2023:13.18.43.3's syntax rules speak about: the general
/// format, its lower and upper integer operands (null where the format has none or the program omitted it), and
/// where to report. Produced by <see cref="FileModel.RecordClause"/>; consumed by <c>RecordClauseRules</c>.</summary>
/// <param name="Format">The §2023:13.18.43.2 general format the clause was written in.</param>
/// <param name="Lower">integer-2 (Format 2) or integer-4 (Format 3); null for Format 1, which has no lower
/// operand, and for a Format-2 clause written without the FROM phrase (§2023:13.18.43.4 GR9 then supplies the
/// minimum from the record descriptions, so it cannot contradict them).</param>
/// <param name="Upper">integer-1 (Format 1), integer-3 (Format 2) or integer-5 (Format 3); null for a Format-2
/// clause written without the TO phrase (GR10 supplies it the same way).</param>
/// <param name="At">The clause's source position.</param>
public readonly record struct RecordClauseFacts(
    RecordClauseFormat Format, int? Lower, int? Upper, WiseOwl.Cobol.Editions.DiagnosticCursor At)
{
    /// <summary>The printed name of the lower operand in this clause's own general format, so a diagnostic
    /// names the operand the program's author actually wrote rather than a generic "minimum".</summary>
    public string LowerName => Format switch
    {
        RecordClauseFormat.Varying => "integer-2",
        RecordClauseFormat.FixedOrVariable => "integer-4",
        _ => "integer-1",
    };

    /// <summary>The printed name of the upper operand in this clause's own general format.</summary>
    public string UpperName => Format switch
    {
        RecordClauseFormat.Varying => "integer-3",
        RecordClauseFormat.FixedOrVariable => "integer-5",
        _ => "integer-1",
    };
}

/// <summary>One report-name-1 of an FD's REPORT clause (ISO §2023:13.18.46.2) and where it is written, so the rules over the
/// correspondence between REPORT clauses and report descriptions (§2023:13.18.46.3 SR1/SR2, §2023:13.14.3 SR1)
/// report at the name they are about.</summary>
public sealed record ReportClauseName(string Name, WiseOwl.Cobol.Editions.DiagnosticCursor At);

/// <summary>One LINAGE clause operand (ISO §2023:13.18.34.4 GR6): a fixed literal value (GR6a) or a data-name whose
/// content is read at the GR6b evaluation points (OPEN OUTPUT / WRITE ADVANCING PAGE / page overflow), resolved
/// post-build to <see cref="Item"/> (SR1/SR2, an elementary unsigned integer; at COBOL-2002 it may be a table element named by
/// <see cref="Occurrence"/>).</summary>
public sealed record LinageOperand(int? Literal, WrittenDataName? DataName)
{
    /// <summary>The resolved data item for the <see cref="DataName"/> form (set post-build); null for a literal.</summary>
    public DataItem? Item { get; set; }

    /// <summary>The occurrence the subscripts written on the data-name select, outermost table level first: COBOL-2002 admits any
    /// subscript form (<c>SubscriptedClauseOperand.Linage</c>), evaluated each time the runtime reads the operand,
    /// which is only at the GR6b points (§2002:13.16.32.3 GR6b). <see cref="ClauseOccurrence.None"/> when none is written.
    /// Set post-build by <c>FileResolver.ResolveLinage</c>.</summary>
    public ClauseOccurrence Occurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>Whether the integer was refused where it is written, so <see cref="Literal"/> is a recovery value no rule judges.</summary>
    public bool Refused { get; init; }

    /// <summary>The source position of this operand, where §2023:13.18.34.3's syntax rules and the operand's own
    /// resolution report (both run post-build, once the data forest is indexed).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; set; }
}

/// <summary>One operand of a key-level (Format 2) COLLATING SEQUENCE clause (ISO §2023:12.4.5.7.2 <c>OF { data-name-1 |
/// record-key-name-1 } …</c>) captured as a qualified data-name (a bare word would make a
/// qualified key a parse error) and resolved post-build to the RECORD KEY or ALTERNATE RECORD KEY item it names.
/// </summary>
public sealed class CollatingKeyOperand
{
    /// <summary>The operand as written, its IN/OF qualifiers innermost first (ISO §2023:8.4.2.2).</summary>
    public required WrittenDataName Operand { get; init; }

    /// <summary>The integer-literal subscripts written on the operand (COBOL-2002, §2002:5.1.3): the key it names is
    /// the one written with the same subscripts. Empty at every other edition.</summary>
    public IReadOnlyList<int> Subscripts { get; init; } = [];

    /// <summary>The record key the operand names (data-name-1's, or a SOURCE-form key by its record-key-name)
    /// set post-build by <c>FileCollatingResolver.ResolveFileCollating</c>; null when it names no key of the file
    /// (§2023:12.4.5.7.3 SR4/SR5, reported there) or was refused at capture.</summary>
    public RecordKey? Key { get; set; }
}

/// <summary>One key-level (Format 2) COLLATING SEQUENCE clause: the keys it names, alphabet-name-3, and where it is
/// written (ISO §2023:12.4.5.7.2 Format 2).</summary>
public sealed record KeyLevelCollatingClause(
    IReadOnlyList<CollatingKeyOperand> Keys, CollatingAlphabet Alphabet, WiseOwl.Cobol.Editions.DiagnosticCursor At);

/// <summary>The LINAGE clause's four operands (ISO §2023:13.18.34): the page-body size (GR2), the footing start
/// (GR3, the footing area is [footing, page size] inclusive), and the top/bottom margins (GR4/GR5). A null
/// <see cref="Footing"/>/<see cref="Top"/>/<see cref="Bottom"/> = the phrase is absent (margins 0, GR1; no
/// footing ⇒ no end-of-page condition independent of page overflow, GR1).</summary>
public sealed record LinageInfo(LinageOperand Body, LinageOperand? Footing, LinageOperand? Top, LinageOperand? Bottom)
{
    /// <summary>Where the clause is written: the place that describes the file's LINAGE-COUNTER (§2023:13.18.34.4 GR7).</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; init; }

    /// <summary>The non-null operands, for uniform post-build resolution.</summary>
    public IEnumerable<LinageOperand> Operands
    {
        get
        {
            yield return Body;
            if (Footing is not null) yield return Footing;
            if (Top is not null) yield return Top;
            if (Bottom is not null) yield return Bottom;
        }
    }
}

/// <summary>The file description clauses the X3.23-1985 external-connector agreement rules compare (<c>FileDescriptionIdentity.Rules</c>, one row
/// each): the key of <see cref="FileModel.FdClauses"/>. A clause of the standard is a fixed set, so it is a value of its own, never a
/// string (the one store of names holds the program's names; a clause is none).
/// <see cref="RecordLength"/> is the RECORD rule's second sentence (an entry that writes no RECORD clause, compared by its record descriptions).</summary>
public enum FdClause
{
    Label,
    Block,
    CodeSet,
    Linage,
    Record,
    RecordLength,
    ValueOf,
    Report,
}

/// <summary>What an entry specifies in one file description clause (<see cref="FileModel.FdClauses"/>) and where it wrote it: <paramref name="Value"/>
/// is what the clause's agreement rule compares, <paramref name="Written"/> how a diagnostic shows it. The two differ where the rule compares a meaning
/// rather than a spelling (the VALUE OF literal-1's value).</summary>
public readonly record struct FdClauseValue(string Value, string Written, WiseOwl.Cobol.Editions.DiagnosticCursor At);
