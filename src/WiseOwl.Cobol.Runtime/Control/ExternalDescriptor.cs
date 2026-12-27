// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>One runtime element's compile-time description of an external data record or an external file connector:
/// the facts §2023:14.8.4 compares across the run unit's describers. Every field is a compile-time constant emitted at the
/// describing element's activation entry. The family is closed: the kind
/// of external object a description is of is its type, never a string, so <see cref="ExternalTable.Describe(string, string, ExternalDescriptor, Exceptions.ExternalChecks)"/> switches over
/// the two leaves exhaustively and a description that names no kind cannot be written.</summary>
[GeneratedCodeCallable]
public closed record ExternalDescriptor;

/// <summary>The description of an EXTERNAL data record (§2023:14.8.4.3: "For external data items, the rules specified in
/// 13.18.22, EXTERNAL clause, General rule 6 apply"; §2023:13.18.22.4 GR6). <see cref="ByteCount"/> is the record's byte count,
/// or null for a variable-length record (one holding a dynamic-length item or a dynamic-capacity table), which defines no
/// fixed number of bytes, so GR6's byte agreement does not reach it and a description of its table that disagrees is
/// EC-DATA-INCOMPATIBLE at the reference (§2023:14.6.13.2 GR6). <see cref="ValueImage"/> is the record name's
/// own value clause specification as a canonical key, else null (GR6's "identical VALUE clause specification": the clause's
/// words are case-folded, a literal's characters are kept exactly, <c>ExternalRecordDescription.ValueSpecificationKey</c>; it
/// is not a composed image); a complete-record REDEFINES contributes nothing (GR6 exempts it for records that are not
/// strongly typed, so the description is built from the base record only). <see cref="StrongTypeKey"/> is the identity of the external
/// strong type declaration (§2023:8.5.3.1's equivalence as one key; null when not strongly typed) and <see cref="ConstantRecord"/> the CONSTANT RECORD presence
/// (§2023:14.8.4.3).
/// <para>The one agreement rule of two descriptions of one external record is <see cref="Disagreement"/>, which the run
/// time's EC-EXTERNAL-FORMAT-CONFLICT check (<see cref="ExternalTable.Describe(string, string, ExternalDescriptor, Exceptions.ExternalChecks)"/>) and the compile-time agreement of one
/// compilation group's describers (<c>ExternalRecordDescriptionRules</c>, COBOL7735) both ask; each names the facts its
/// edition's rule compares.</para></summary>
/// <param name="ByteCount">The record's size in bytes, or null for a variable-length record.</param>
/// <param name="ValueImage">The record's VALUE clause as a key to compare, or null without one.</param>
/// <param name="StrongTypeKey">The identity of the record's strong type, or null when it is not strongly typed.</param>
/// <param name="ConstantRecord">Whether the entry has the CONSTANT RECORD clause.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record ExternalRecordDescriptor(
    int? ByteCount = null,
    string? ValueImage = null,
    string? StrongTypeKey = null,
    bool ConstantRecord = false) : ExternalDescriptor
{
    /// <summary>The first of the <paramref name="compared"/> facts in which <paramref name="other"/> does not describe the
    /// record as this description does, or <see cref="ExternalRecordFacts.None"/> when they agree in every one. The size is
    /// compared only between two records that each define one (a null <see cref="ByteCount"/> is a variable-length record,
    /// which defines none, so it agrees with every description). Whether two type declarations are equivalent is the rule of the edition of
    /// <paramref name="clauses"/>.</summary>
    /// <param name="other">The description of another runtime element.</param>
    /// <param name="compared">The facts the edition's rule compares.</param>
    /// <param name="clauses">The rules of the edition that decides whether two type declarations are equivalent.</param>
    public ExternalRecordFacts Disagreement(ExternalRecordDescriptor other, ExternalRecordFacts compared, ConformanceClauses clauses) =>
        compared.HasFlag(ExternalRecordFacts.Size) && ByteCount is { } mine && other.ByteCount is { } theirs && mine != theirs
            ? ExternalRecordFacts.Size
        : compared.HasFlag(ExternalRecordFacts.ValueClause) && !string.Equals(ValueImage, other.ValueImage, StringComparison.Ordinal)
            ? ExternalRecordFacts.ValueClause
        : compared.HasFlag(ExternalRecordFacts.StrongType) && !TypeIdentityText.Same(StrongTypeKey, other.StrongTypeKey, clauses)
            ? ExternalRecordFacts.StrongType
        : compared.HasFlag(ExternalRecordFacts.ConstantRecord) && ConstantRecord != other.ConstantRecord
            ? ExternalRecordFacts.ConstantRecord
        : ExternalRecordFacts.None;
}

/// <summary>The description of an EXTERNAL file connector (§2023:14.8.4.2, §2023:14.8.4.4). <see cref="FileStatusRef"/>,
/// <see cref="RelativeKeyRef"/> and <see cref="LinageRef"/> are the corresponding-external-item identities of the
/// file-referencing control items (the compiler's length-prefixed identity key, <see cref="NotExternal"/> in the place of an item that exists but is
/// not external, null when the clause is absent), compared only for equality and never split or searched, because an
/// <c>AS literal-1</c> record name inside a key may hold any character, ';' and '!' included;
/// <see cref="NonExternalItem"/> is whether any of the three names an item that is not an external data item (§2023:14.8.4.2
/// conjunct 1), its own field so no reader parses text. <see cref="SelectFingerprint"/> is the §2023:12.4.5.3 GR1 a-m canonical
/// fingerprint of the file control entry, every item an entry compares by equality (h) and i) are the references above); <see cref="RecordDelimiter"/> is GR1 c),
/// the RECORD DELIMITER clause's written arm (STANDARD-1 or the implementor-name), null when the entry writes no such clause.
/// GR1 c) is the one item whose agreement is not an equality, so it travels beside the fingerprint and is compared by
/// <see cref="RecordDelimitersAgree"/>.</summary>
/// <param name="FileStatusRef">The identity of the FILE STATUS item, or null without the clause.</param>
/// <param name="RelativeKeyRef">The identity of the RELATIVE KEY item, or null without the clause.</param>
/// <param name="LinageRef">The identity of the items the LINAGE clause names, or null without the clause.</param>
/// <param name="SelectFingerprint">The rest of the file control entry as a key to compare.</param>
/// <param name="RecordDelimiter">The method the RECORD DELIMITER clause names, or null without the clause.</param>
/// <param name="NonExternalItem">Whether an item the entry references is not external.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record ExternalFileDescriptor(
    string? FileStatusRef = null,
    string? RelativeKeyRef = null,
    string? LinageRef = null,
    string? SelectFingerprint = null,
    string? RecordDelimiter = null,
    bool NonExternalItem = false) : ExternalDescriptor
{
    /// <summary>The token of a data item that is not an external data item in the place of its identity key. A key begins with a length, so no key equals it.</summary>
    public const string NotExternal = "!";

    /// <summary>The one table of which condition a difference of two descriptions is, read by the run time's check
    /// (<see cref="Violated"/>) and by the compile-time one (<c>ExternalFileConnectorRules</c>). §2023:14.8.4.4 makes every item a) to m) of
    /// §2023:12.4.5.3 GR1 EC-EXTERNAL-FILE-MISMATCH; §2023:14.8.4.2 makes the file status, linage and relative key data items that are not the same
    /// external storage EC-EXTERNAL-DATA-MISMATCH (Table 13: "the linage, file status or relative key references are not to the same item in storage").
    /// <list type="table">
    /// <item><term>a) to g), j) to m)</term><description>the entry's rule alone: FILE</description></item>
    /// <item><term>h) RELATIVE KEY, i) FILE STATUS, written in one entry only</term><description>the entry's rule alone, for no two items are there to be compared: FILE</description></item>
    /// <item><term>h), i), both written, for other storage or an item that is not external</term><description>both rules: FILE and DATA</description></item>
    /// <item><term>LINAGE</term><description>no item of GR1 (the clause is the file description entry's, §2023:13.4.5.4 GR2): DATA</description></item>
    /// </list></summary>
    /// <param name="item">What the two descriptions differ in.</param>
    /// <param name="itemsCompared">True when each of the two names a data item, or one names an item that is not external, so that the rule of the items is broken too.</param>
    public static Exceptions.ExternalChecks ConditionsOf(ExternalFileItem item, bool itemsCompared) => item switch
    {
        ExternalFileItem.Entry => Exceptions.ExternalChecks.FileMismatch,
        ExternalFileItem.RelativeKey or ExternalFileItem.FileStatus => itemsCompared
            ? Exceptions.ExternalChecks.FileMismatch | Exceptions.ExternalChecks.DataMismatch
            : Exceptions.ExternalChecks.FileMismatch,
        ExternalFileItem.Linage => Exceptions.ExternalChecks.DataMismatch,
        _ => throw new ArgumentOutOfRangeException(nameof(item), item, "no item of an external file's description"),
    };

    /// <summary>The conditions of two references to the RELATIVE KEY or the FILE STATUS item: none when both name one external data item or neither names any.
    /// A reference is the item's identity key, <see cref="NotExternal"/>, or null when the clause is absent.</summary>
    /// <param name="item">Which of the two items the references are to.</param>
    /// <param name="a">The reference in one description.</param>
    /// <param name="b">The reference in the other.</param>
    public static Exceptions.ExternalChecks ConditionsOfReferences(ExternalFileItem item, string? a, string? b) =>
        a == b && a != NotExternal ? Exceptions.ExternalChecks.None
        : ConditionsOf(item, itemsCompared: (a is not null && b is not null) || a == NotExternal || b == NotExternal);

    /// <summary>The conditions of §2023:14.8.4.2 and §2023:14.8.4.4 that hold between this description and <paramref name="other"/>, whether or not checking for them is
    /// enabled (<see cref="ConditionsOf"/>). An item that is not external breaks the rule in either description, so two of them never pass as equal.</summary>
    /// <param name="other">The description of another runtime element.</param>
    public Exceptions.ExternalChecks Violated(ExternalFileDescriptor other)
    {
        var violated = ConditionsOfReferences(ExternalFileItem.FileStatus, FileStatusRef, other.FileStatusRef)
            | ConditionsOfReferences(ExternalFileItem.RelativeKey, RelativeKeyRef, other.RelativeKeyRef);
        if (LinageRef != other.LinageRef || NonExternalItem || other.NonExternalItem) violated |= ConditionsOf(ExternalFileItem.Linage, itemsCompared: true);
        if (SelectFingerprint != other.SelectFingerprint || !RecordDelimitersAgree(RecordDelimiter, other.RecordDelimiter))
            violated |= ConditionsOf(ExternalFileItem.Entry, itemsCompared: false);
        return violated;
    }

    /// <summary>The one agreement relation of two entries' RECORD DELIMITER clauses, read by the compile-time
    /// check (<c>FileEntrySegment.Agrees</c>) and the run-time one (<see cref="Violated"/>). Two written clauses agree
    /// when they say the same thing: §1985:VII.2.8.4 GR6, "all RECORD DELIMITER clauses in the run unit which are associated with
    /// that file connector must have the same specifications", so STANDARD-1 differs from every implementor-name, and two
    /// implementor-names agree when they name the same method (each name names its own, so the same name). An entry that writes
    /// no clause agrees with every other (null): it has the implementor's method (§1985:VII.2.8.4 GR4), which both the declined
    /// STANDARD-1 and BINARY-SEQUENTIAL leave in force, and a method it cannot share is the organization's
    /// difference, which the fingerprint compares. The relation is therefore not transitive, which is why it is checked pairwise.</summary>
    /// <param name="a">The method one entry names, or null when it has no clause.</param>
    /// <param name="b">The method the other entry names, or null when it has no clause.</param>
    public static bool RecordDelimitersAgree(string? a, string? b) => a is null || b is null || string.Equals(a, b, StringComparison.Ordinal);
}

/// <summary>What two descriptions of one external file connector can differ in, as the conditions of §2023:14.8.4 divide it (<see cref="ExternalFileDescriptor.ConditionsOf"/>).</summary>
public enum ExternalFileItem
{
    /// <summary>§2023:12.4.5.3 GR1 a) OPTIONAL, b) ASSIGN, c) RECORD DELIMITER, d) RESERVE, e) organization, f) access mode, g) COLLATING SEQUENCE, j) RECORD KEY,
    /// k) ALTERNATE RECORD KEY, l) sharing mode and m) lock mode.</summary>
    Entry,
    /// <summary>§2023:12.4.5.3 GR1 h), the RELATIVE KEY clause and its data item.</summary>
    RelativeKey,
    /// <summary>§2023:12.4.5.3 GR1 i), the FILE STATUS clause and its data item.</summary>
    FileStatus,
    /// <summary>§2023:13.4.5.4 GR2 c), the LINAGE clause and its data items.</summary>
    Linage,
}
