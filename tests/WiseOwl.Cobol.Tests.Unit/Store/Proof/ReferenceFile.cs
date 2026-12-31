// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>One record key of the reference (§2023:12.4.5.12, §2023:12.4.5.6): the parts of the record it is made of, in order, whether the
/// file admits equal values (DUPLICATES), the value a record of which has no access path by it (SUPPRESS WHEN), and the ordinal
/// position of every character in the key's collating sequence (§2023:12.4.5.7; null: the native one).</summary>
internal sealed record ReferenceKey((int Offset, int Length)[] Parts, bool Duplicates = false, string? Suppress = null, int[]? Order = null)
{
    public int Length => Parts.Sum(p => p.Length);

    public string Of(string image) => string.Concat(Parts.Select(p => image.Substring(p.Offset, p.Length)));

    /// <summary>The comparison of two operands of equal length by the collating sequence (§2023:8.8.4.2.7).</summary>
    public int Compare(string left, string right)
    {
        for (int i = 0; i < left.Length; i++)
        {
            int l = Order is null ? left[i] : Order[left[i]], r = Order is null ? right[i] : Order[right[i]];
            if (l != r) return l < r ? -1 : 1;
        }
        return 0;
    }

    /// <summary>§2023:14.9.51.4 GR41: no access path is provided to a record whose value is the literal's.</summary>
    public bool Suppressed(string value) => Suppress is not null && Compare(value, Suppress) == 0;
}

/// <summary>The fixed file attributes: no key at all for a relative file; the prime key and then the alternate ones for an indexed file.
/// A record has from <paramref name="Minimum"/> to <paramref name="Maximum"/> bytes.</summary>
internal sealed record ReferenceShape(int Minimum, int Maximum, ReferenceKey[] Keys)
{
    public bool Indexed => Keys.Length > 0;

    public bool Varying => Minimum != Maximum;
}

/// <summary>A record of the physical file. <paramref name="Number"/> is the relative record number (0 in an indexed file). <paramref name="Arrivals"/>
/// holds, for each key, when the record came into the set of records with its value: §2023:9.1.8.2, <i>"The order of retrieval from a set of
/// records that have duplicate key of reference values is the original order of arrival of those records into that set."</i></summary>
internal sealed record ReferenceRecord(long Number, string Image, long[] Arrivals);

/// <summary>
/// The physical file of the reference: a list of records in no order, searched from end to end, as the general rules describe the search.
/// Nothing here is taken from the runtime. A statement of <see cref="ReferenceConnector"/> asks it for the least or the greatest record
/// that satisfies a condition; that is all the index there is.
/// </summary>
internal sealed class ReferenceFile(ReferenceShape shape)
{
    private long _arrivals;

    public ReferenceShape Shape { get; } = shape;

    /// <summary>Whether there is a physical file (§2023:14.9.27.4 GR4, "available").</summary>
    public bool Present { get; set; }

    public List<ReferenceRecord> Records { get; set; } = [];

    /// <summary>The connectors that are open on the physical file.</summary>
    public List<ReferenceConnector> Openers { get; } = [];

    public long NextArrival() => ++_arrivals;

    /// <summary>The images of the records in the order a reader sees them by key <paramref name="key"/>, or by number in a relative file.</summary>
    public string[] InOrder(int key) => InOrder(Records, key);

    /// <summary><see cref="InOrder(int)"/> of the records the file had at an earlier moment.</summary>
    public string[] InOrder(IEnumerable<ReferenceRecord> records, int key) => Shape.Indexed
        ? [.. Visible(records, key).Order(Comparer<ReferenceRecord>.Create((a, b) => Compare(key, a, b))).Select(r => r.Image)]
        : [.. records.OrderBy(r => r.Number).Select(r => $"{r.Number}:{r.Image}")];

    public string ValueOf(int key, ReferenceRecord record) => Shape.Keys[key].Of(record.Image);

    /// <summary>The first record, or with <paramref name="reverse"/> the last, in the order of <paramref name="key"/> that satisfies the condition.</summary>
    public ReferenceRecord? First(int key, Func<ReferenceRecord, bool> satisfies, bool reverse = false)
    {
        ReferenceRecord? best = null;
        foreach (var r in Shape.Indexed ? Visible(Records, key) : Records)
        {
            if (!satisfies(r)) continue;
            int c = best is null ? 0 : Shape.Indexed ? Compare(key, r, best) : r.Number.CompareTo(best.Number);
            if (best is null || (reverse ? c > 0 : c < 0)) best = r;
        }
        return best;
    }

    /// <summary>The records that exist for a search by <paramref name="key"/>: §2023:14.9.30.4 GR21 c), a suppressed one <i>"is not considered to
    /// exist"</i>.</summary>
    private IEnumerable<ReferenceRecord> Visible(IEnumerable<ReferenceRecord> records, int key) =>
        records.Where(r => !Shape.Keys[key].Suppressed(ValueOf(key, r)));

    /// <summary>The order of a key: its value, and among equal values the arrival.</summary>
    private int Compare(int key, ReferenceRecord a, ReferenceRecord b) =>
        Shape.Keys[key].Compare(ValueOf(key, a), ValueOf(key, b)) is not 0 and var byValue ? byValue : a.Arrivals[key].CompareTo(b.Arrivals[key]);
}

/// <summary>What a statement answered: the I-O status, for a READ that made a record available the record, and for a relative file the relative
/// record number that the RELATIVE KEY item receives (§2023:14.9.30.4 GR25, §2023:14.9.51.4 GR29 a).</summary>
internal readonly record struct Answer(string Status, string? Record = null, long Number = 0)
{
    public override string ToString() =>
        Status + (Record is null ? "" : $" [{(Record.Length > 60 ? $"{Record[..60]}... {Record.Length}" : Record)}]") + (Number == 0 ? "" : $" #{Number}");
}

/// <summary>How a file connector is declared.</summary>
internal sealed record Declaration(FileAccessMode Access, FileSharing Sharing, FileLockMode LockMode, bool Multiple, bool Optional, int RelativeKeyDigits,
    bool CommitControlled);
