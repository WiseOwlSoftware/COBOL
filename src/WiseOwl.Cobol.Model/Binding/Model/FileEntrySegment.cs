// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One §2023:12.4.5.3 GR1 item of an external file control entry's identity: its key in the fingerprint, the
/// clause it is (for a diagnostic), where the entry writes it (the entry itself when it does not), and its value as the entry specifies it. <paramref name="OmittedAgrees"/> marks the
/// item whose clause, when the entry omits it (a null value), agrees with every specification of it: GR1 c), the RECORD
/// DELIMITER clause. <paramref name="Entries"/>, when set, is the item as an unordered set of clause entries, one per
/// key clause the entry writes, null for a clause refused where it is written: two sets agree when they
/// have as many entries and every decided entry of each is matched by an equal entry of the other or by one of its undecided
/// entries. Every other item agrees by equality.</summary>
internal readonly record struct FileEntrySegment(string Key, string Clause, DiagnosticCursor At, string? Value, bool OmittedAgrees = false,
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
