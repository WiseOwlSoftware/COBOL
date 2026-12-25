// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The §2023:12.4.5.3 GR1 identity of an EXTERNAL file connector's file control entry, built at the end of the bind
/// (<c>BackendAnswers</c>) into <see cref="FileModel.SelectFingerprint"/>: it describes each record key with the binder's one
/// description builder (<see cref="ActivationDescriptions"/>), so the backend renders a value and asks no binder rule.</summary>
internal static class FileEntryIdentity
{
    // §2023:12.4.5.3 GR1 j)/k) "The same data description entry for data-name-… as well as their relative location
    // within the associated record": the key's name as written (part of its data description entry), its
    // elementary/group shape and byte extent, its §2023:14.8 conformance description (category, usage, PICTURE clause
    // identity, sign) and its byte offset within the record area (RecordLayout.OffsetOf, the same offset the
    // connector registers the key window at).
    // At COBOL-2002 the key may be written subscripted (§2002:5.1.3): K(1) and K(2) are two keys, so the written
    // subscripts are part of the name and the occurrence's offset is the location.
    private static string KeyEntry(string name, DataItem? item, IReadOnlyList<int> subscripts) => item is null ? CobolNames.UpperFold(name)
        : $"{CobolNames.UpperFold(name)}{(subscripts.Count == 0 ? "" : $"({string.Join(",", subscripts)})")}"
          + $"@{RecordLayout.OffsetOf(item, subscripts)?.ToString(System.Globalization.CultureInfo.InvariantCulture) ?? "?"}"
          + $":{(item.IsGroup ? "G" : "E")}{item.ByteWidth}:"
          + (ActivationDescriptions.Of(item, classes: null) is { } d ? $"{d.Category}/{d.Clauses}/{(item.IsAligned ? "ALIGNED" : "-")}/{d.Positions}" : "-");
    // j)/k) "each data-name-6" / "each data-name-3": a SOURCE-form key is its record-key-name and every operand's
    // entry in the order specified, since that order IS the key (§2023:12.4.5.12.4 GR2).
    private static string ClauseKey(string name, RecordKeySource? source, DataItem? item, IReadOnlyList<int> subscripts) => source is null
        ? KeyEntry(name, item, subscripts)
        : $"{CobolNames.UpperFold(source.Name)}=SOURCE[{string.Join("+", source.Operands.Select(o => KeyEntry(o.Operand.Name, o.Item, o.Subscripts)))}]";
    // k) "the same SUPPRESS WHEN phrase" — the operand as the literal position read it (form, class, characters,
    // figurative kind), so `SUPPRESS WHEN "XX"` and `SUPPRESS WHEN SPACE` differ and an absent phrase is empty. A figurative constant is also the
    // character it stands for in this element: HIGH-VALUE and LOW-VALUE are its program collating sequence's (§2023:8.3.3.6.4 GR6, GR7).
    private static string Suppress(SuppressWhenOperand? s, KeySuppression? value) => s is null ? ""
        : $"{s.Form}/{s.Class}/{s.FigurativeKind}/{s.Characters.Length}:{s.Characters}"
          + (s.FigurativeKind is not null && value is { Value: [var fill, ..] } ? $"={(int)fill:X4}" : "");

    private static string AlternateEntry(FileModel f, AlternateKeyClause a) =>
        $"{ClauseKey(a.Operand.Name, a.Source, a.Item, a.Subscripts)}:{a.Duplicates}:{Suppress(a.SuppressWhen, f.AlternateKeys.Find(k => ReferenceEquals(k.Clause, a)).Suppress)}";

    /// <summary>⛔ THE ONE §2023:12.4.5.3 GR1 IDENTITY of an external file connector's file control entry — the string two
    /// describers' <c>ExternalStore.Describe</c> registrations compare for EC-EXTERNAL-FILE-MISMATCH (§2023:14.8.4.4: "the
    /// rules specified in 12.4.5, File control entry General rule 1 apply"). One segment per GR1 item that the entry
    /// can make differ: a) OPTIONAL, b) the ASSIGN operands, c) the RECORD DELIMITER phrase, d) RESERVE integer-1,
    /// e) organization, f) access mode, g) the COLLATING SEQUENCE clauses, j) the prime key's description and relative
    /// location, k) each alternate key's description, relative location, DUPLICATES and SUPPRESS WHEN phrase (and so
    /// their number), l) sharing mode, m) lock mode. h) RELATIVE KEY and i) FILE STATUS are external-item
    /// references (<see cref="RelativeKeyRef"/>, <see cref="FileStatusRef"/>), which the descriptor carries beside it, because §2023:14.8.4.2 has a rule for their items too. The split-key
    /// <c>SOURCE IS</c> operands of j)/k) ("each data-name-6" / "each data-name-3") enter as the record-key-name
    /// followed by each operand's own entry in order (kb/Work PB1099). Every segment is built from the bound <see cref="FileModel"/> measured c), d), g), j)'s and k)'s descriptions and locations, and k)'s SUPPRESS WHEN missing from it,
    /// so a mismatch in any of them ran the activated program with no condition.
    /// <para>⛔ The SAME segments decide the rule at compile time for the describers of one compilation group
    /// (<see cref="ExternalFileConnectorRules"/>, COBOL6847), so the compile-time and the run-time checks
    /// cannot disagree on what "the same specification" is, and a segment added here is checked by both.</para></summary>
    public static IReadOnlyList<FileEntrySegment> Segments(FileModel f)
    {
        // g) "The same specification of COLLATING SEQUENCE clauses": the sequences the file-level clause's alphabet-names reference, and the one each
        // key-level clause's alphabet-name-3 does (AlphabetDef.SequenceIdentity: the name is each element's own), against the KEY POSITION it names (P = the prime key, A:<name> = the
        // alternate that key names, never its place among the ALTERNATE RECORD KEY clauses: their order is not part of the specification), so the rule compares what the clause says about the file's keys; sorted, because the clauses'
        // order in the entry is not part of their specification.
        // The operand is matched by the key ITEM the binder resolved it to (a qualified operand).
        string KeyPosition(CollatingKeyOperand k)
        {
            if (k.Key is not null && ReferenceEquals(f.PrimeKey, k.Key)) return "P";
            int i = k.Key is null ? -1 : f.AlternateKeys.FindIndex(a => ReferenceEquals(a.Key, k.Key));
            return i >= 0 ? $"A:{CobolNames.UpperFold(k.Key!.Face)}" : CobolNames.UpperFold(k.Operand.Name);
        }
        // a name that references no alphabet is refused where it is written, and stands for itself here
        static string? Sequence(CollatingAlphabet? a) => a is null ? null : a.Declared?.SequenceIdentity ?? CobolNames.UpperFold(a.Name);
        string fileColl = f.FileLevelCollating is { } level ? $"{Sequence(level.Alnum)}/{Sequence(level.Nat)}" : "";
        string keyColl = string.Join(",", f.KeyLevelCollating
            .SelectMany(c => c.Keys.Select(k => $"{KeyPosition(k)}={Sequence(c.Alphabet)}"))
            .Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal));
        // b) "A consistent specification for data-name-1, device-name-1, and literal-1 in the ASSIGN clause" — all
        // THREE operands, so the USING data-name is part of the identity, not just the TO target. Consistency rule
        // (the implementor's, GR1 b's second sentence; docs/CONFORMANCE.md §7 DOC-A.1-72): the same data-name
        // spelling, qualifiers included.
        string? primeKey = f.RecordKeyOperand is { } rk ? ClauseKey(rk.Name, f.RecordKeySource, f.PrimeKey?.Item, f.RecordKeySubscripts) : null;
        return
        [
            new("OPT", "the OPTIONAL phrase", $"{f.Optional}"),
            new("ASSIGN", "the ASSIGN clause", f.AssignTarget.ToUpperInvariant()),
            new("USING", "the ASSIGN clause's USING phrase",
                CobolNames.UpperFold(string.Join(" OF ", new[] { f.AssignUsingOperand?.Name ?? "" }.Concat(f.AssignUsingOperand?.Qualifiers ?? [])))),
            // c) "Either the STANDARD-1 phrase or a consistent value of feature-name-1" (§1985:VII.2.8.4 GR6: "the same
            // specifications"): the clause's WRITTEN arm, STANDARD-1 or the implementor-name, which names its method one to one
            // (RecordDelimiterNames; docs/CONFORMANCE.md DOC-A.1-149), or null when the entry writes no clause.
            // Its agreement is NOT an equality: an omitted clause agrees with every arm (it has the implementor's
            // method, which STANDARD-1 leaves in force and BINARY-SEQUENTIAL names), while STANDARD-1 and an implementor-name
            // disagree. So it is the one OmittedAgrees segment, compared pairwise by ExternalFileDescriptor.RecordDelimitersAgree and
            // carried beside the fingerprint (Of leaves it out) as the descriptor's own RecordDelimiter. An omitted RESERVE is
            // the implementor's one area, which RESERVE 1 AREA writes (§1985:VII.2.9.3 GR1, A.1 item 164): an equality, read as
            // the effective value. The organization and the access mode are read the same way.
            new("DELIM", "the RECORD DELIMITER clause", f.RecordDelimiter, OmittedAgrees: true),
            new("RESERVE", "the RESERVE clause", $"{f.ReserveAreas ?? DefaultReserveAreas}"),
            new("ORG", "the organization", $"{f.Organization}"),
            new("ACC", "the access mode", $"{f.AccessMode}"),
            new("COLL", "the COLLATING SEQUENCE clauses", $"{fileColl};{keyColl}"),
            // ⛔ A KEY CLAUSE REFUSED WHERE IT IS WRITTEN SPECIFIES NO KEY TO AGREE WITH: its entry is
            // UNDECIDED (null in Entries), which agrees with any one entry of the other describer, so the refusal is not reported a
            // second time as a disagreement, while every key the entry did specify is still compared.
            new("KEY", "the RECORD KEY clause", primeKey ?? "", Entries: primeKey is null ? [] : [f.PrimeKeyClauseRefused ? null : primeKey]),
            new("ALT", "the ALTERNATE RECORD KEY clauses",
                // §2023:12.4.5.3 GR1k and §1985:IX.2.3.4 GR1 name the alternate keys' number, descriptions and DUPLICATES
                // phrases, not their order, and §1985:IX.2.3.3 SR1 lets the clauses appear in any order: sorted like COLL.
                string.Join(",", f.AlternateKeyNames.Select(a => AlternateEntry(f, a)).Order(StringComparer.Ordinal)),
                Entries: [.. f.AlternateKeyNames.Select(a => a.ClauseRefused ? null : AlternateEntry(f, a))]),
            new("SHARE", "the sharing mode", $"{f.Sharing}"),
            new("LOCK", "the lock mode", f.LockMode is { } lm ? $"{lm.Kind},{lm.Multiple}" : ""),
            // §1985:VII.2.7.4 GR6 / §2002:12.3.4.3 GR1h) "The same specification of the PADDING CHARACTER clause": literal-1's character, or data-name-1's corresponding external data item (its identity, the
            // RELATIVE KEY rule's reading of "the same"). Empty where no clause is written, so the editions that have no
            // such clause (2014 and later) compare equal.
            new("PAD", "the PADDING CHARACTER clause", f.Padding switch
            {
                null => "",
                { DataName: { } pn } p => "@" + (p.Item?.ExternalItemIdentity(p.Occurrence)?.Key ?? CobolNames.UpperFold(pn.Name)),
                { Literal: { } lit } => "=" + lit,
                _ => "",
            }),
        ];
    }

    /// <summary>§2023:12.4.5.3 GR1 i): the FILE STATUS item of <paramref name="f"/> as the two checks compare it (<see cref="ExternalFileDescriptor.ConditionsOfReferences"/>).</summary>
    public static string? FileStatusRef(FileModel f) =>
        f.FileStatusOperand is null ? null : Ref(f.FileStatusItem?.ExternalItemIdentity(f.FileStatusOccurrence));

    /// <summary>§2023:12.4.5.3 GR1 h): the RELATIVE KEY item of <paramref name="f"/>, as <see cref="FileStatusRef"/>.</summary>
    public static string? RelativeKeyRef(FileModel f) =>
        f.RelativeKeyOperand is null ? null : Ref(f.RelativeKeyItem?.ExternalItemIdentity(f.RelativeKeyOccurrence));

    private static string Ref(ExternalDataItemIdentity? identity) => identity?.Key ?? ExternalFileDescriptor.NotExternal;

    /// <summary>The number of input-output areas an entry that writes no RESERVE clause has (DOC-A.1-164: one area).</summary>
    private const int DefaultReserveAreas = 1;

    /// <summary>The identity as one string (<see cref="FileModel.SelectFingerprint"/>): the segments whose agreement is an equality,
    /// joined in order. The <see cref="FileEntrySegment.OmittedAgrees"/> segment is not in it: the descriptor carries it as its
    /// own field (<c>ExternalFileDescriptor.RecordDelimiter</c>, the value <see cref="FileModel.RecordDelimiter"/>), compared pairwise.</summary>
    public static string Of(FileModel f) =>
        string.Join("|", Segments(f).Where(s => !s.OmittedAgrees).Select(s => $"{s.Key}={s.Value}"));
}

/// <summary>One §2023:12.4.5.3 GR1 item of an external file control entry's identity: its key in the fingerprint, the
/// clause it is (for a diagnostic), and its value as the entry specifies it. <paramref name="OmittedAgrees"/> marks the
/// item whose clause, when the entry omits it (a null value), agrees with every specification of it: GR1 c), the RECORD
/// DELIMITER clause. <paramref name="Entries"/>, when set, is the item as an unordered set of clause entries, one per
/// key clause the entry writes, null for a clause refused where it is written: two sets agree when they
/// have as many entries and every decided entry of each is matched by an equal entry of the other or by one of its undecided
/// entries. Every other item agrees by equality.</summary>
internal readonly record struct FileEntrySegment(string Key, string Clause, string? Value, bool OmittedAgrees = false,
    IReadOnlyList<string?>? Entries = null)
{
    /// <summary>Whether this entry's item and <paramref name="other"/>'s (the same item of another entry) agree.</summary>
    public bool Agrees(FileEntrySegment other) =>
        OmittedAgrees ? ExternalFileDescriptor.RecordDelimitersAgree(Value, other.Value)
        : Entries is { } mine && other.Entries is { } theirs ? EntriesAgree(mine, theirs)
        : string.Equals(Value, other.Value, StringComparison.Ordinal);

    private static bool EntriesAgree(IReadOnlyList<string?> x, IReadOnlyList<string?> y)
    {
        if (x.Count != y.Count) return false;
        if (!x.Contains(null) && !y.Contains(null)) return x.Order(StringComparer.Ordinal).SequenceEqual(y.Order(StringComparer.Ordinal), StringComparer.Ordinal);
        // The decided entries each side has and the other lacks (as multisets) must each be covered by an undecided entry of the other.
        var unmatchedX = x.OfType<string>().ToList();
        var unmatchedY = new List<string>();
        foreach (var e in y.OfType<string>())
            if (!unmatchedX.Remove(e)) unmatchedY.Add(e);
        return unmatchedX.Count <= y.Count(e => e is null) && unmatchedY.Count <= x.Count(e => e is null);
    }
}
