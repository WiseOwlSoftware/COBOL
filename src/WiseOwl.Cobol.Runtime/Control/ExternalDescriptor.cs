// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>One runtime element's compile-time description of an external data record or an external file connector:
/// the facts §2023:14.8.4 compares across the run unit's describers. Every field is a compile-time constant emitted at the
/// describing element's activation entry. The family is CLOSED (DESIGN-architecture-review §8.5): the kind
/// of external object a description is of is its type, never a string, so <see cref="ExternalTable.Describe"/> switches over
/// the two leaves exhaustively and a description that names no kind cannot be written.</summary>
[GeneratedCodeCallable]
public closed record ExternalDescriptor;

/// <summary>The description of an EXTERNAL data record (§2023:14.8.4.3: "For external data items, the rules specified in
/// 13.18.22, EXTERNAL clause, General rule 6 apply"; §2023:13.18.22.4 GR6). <see cref="ByteCount"/> is the record's byte count,
/// or null for a variable-length record (one holding a dynamic-length item or a dynamic-capacity table), which defines no
/// fixed number of bytes, so GR6's byte agreement does not reach it and a description of its table that disagrees is
/// EC-DATA-INCOMPATIBLE at the reference (§2023:14.6.13.2 GR6). <see cref="ValueImage"/> is the record name's
/// OWN VALUE clause specification as a canonical KEY, else null (GR6's "identical VALUE clause specification": the clause's
/// words are case-folded, a literal's characters are kept exactly, <c>ExternalRecordDescription.ValueSpecificationKey</c>; it
/// is NOT a composed image); a complete-record REDEFINES contributes nothing (GR6 exempts it for records that are not
/// strongly typed, so the description is built from the base record only). <see cref="StrongTypeKey"/> is the identity of the external
/// strong type declaration (§2023:8.5.3.1's equivalence as one key; null when not strongly typed) and <see cref="ConstantRecord"/> the CONSTANT RECORD presence
/// (§2023:14.8.4.3).
/// <para>⛔ THE ONE AGREEMENT RULE of two descriptions of one external record is <see cref="Disagreement"/>, which the run
/// time's EC-EXTERNAL-FORMAT-CONFLICT check (<see cref="ExternalTable.Describe"/>) and the compile-time agreement of one
/// compilation group's describers (<c>ExternalRecordDescriptionRules</c>, COBOL7735) both ask; each names the facts its
/// edition's rule compares.</para></summary>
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
/// file-referencing control items (the compiler's length-prefixed identity key, "!" in the place of an item that exists but is
/// NOT external, null when the clause is absent), compared ONLY for equality and never split or searched, because an
/// <c>AS literal-1</c> record name inside a key may hold any character, ';' and '!' included;
/// <see cref="NonExternalItem"/> is whether any of the three names an item that is NOT an external data item (§2023:14.8.4.2
/// conjunct 1), its own field so no reader parses text. <see cref="SelectFingerprint"/> is the §2023:12.4.5.3 GR1 a–m canonical
/// fingerprint of the file control entry, every item an entry compares by equality; <see cref="RecordDelimiter"/> is GR1 c),
/// the RECORD DELIMITER clause's written arm (STANDARD-1 or the implementor-name), null when the entry writes no such clause.
/// GR1 c) is the one item whose agreement is not an equality, so it travels beside the fingerprint and is compared by
/// <see cref="RecordDelimitersAgree"/>.</summary>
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
    /// <summary>§2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be
    /// external data items and shall refer to the same corresponding storage in each runtime element". Either describer's
    /// <see cref="NonExternalItem"/> mark is the violation of the first conjunct, so two non-external describers never compare
    /// equal and pass (the both-"!" false negative); the second is the equality of the three identities.</summary>
    public bool ControlItemsDisagree(ExternalFileDescriptor other) =>
        NonExternalItem || other.NonExternalItem
        || FileStatusRef != other.FileStatusRef || RelativeKeyRef != other.RelativeKeyRef || LinageRef != other.LinageRef;

    /// <summary>§2023:14.8.4.4: "For each external file connector, the rules specified in 12.4.5, File control entry General
    /// rule 1 apply": the entries' fingerprints are equal and their RECORD DELIMITER clauses agree.</summary>
    public bool EntriesDisagree(ExternalFileDescriptor other) =>
        SelectFingerprint != other.SelectFingerprint || !RecordDelimitersAgree(RecordDelimiter, other.RecordDelimiter);

    /// <summary>⛔ THE ONE AGREEMENT RELATION of two entries' RECORD DELIMITER clauses, read by the compile-time
    /// check (<c>FileEntrySegment.Agrees</c>) and the run-time one (<see cref="EntriesDisagree"/>). Two WRITTEN clauses agree
    /// when they say the same thing: §1985:VII.2.8.4 GR6, "all RECORD DELIMITER clauses in the run unit which are associated with
    /// that file connector must have the same specifications", so STANDARD-1 differs from every implementor-name, and two
    /// implementor-names agree when they name the same method (each name names its own, so the same name). An entry that writes
    /// NO clause agrees with every other (null): it has the implementor's method (§1985:VII.2.8.4 GR4), which both the declined
    /// STANDARD-1 and BINARY-SEQUENTIAL leave in force, and a method it cannot share is the organization's
    /// difference, which the fingerprint compares. The relation is therefore not transitive, which is why it is checked pairwise.</summary>
    public static bool RecordDelimitersAgree(string? a, string? b) => a is null || b is null || string.Equals(a, b, StringComparison.Ordinal);
}
