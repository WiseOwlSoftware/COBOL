// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

using static RecordLayout;

/// <summary>
/// The file-key matching rules: where a record key, an alternate record
/// key or a SORT/MERGE key lies in its record and how far it reaches (§2023:12.4.5.12.3 SR4, §2023:12.4.5.6.3 SR5, §2023:14.9.40.3
/// SR6g), which key of a file an operand is (§2023:14.9.41.3 SR6a, §2023:14.9.30.3 SR11, the implicit keys of §2023:12.4.5.12.4 GR4)
/// or is a generic key of (§2023:14.9.41.3 SR6b), and whether an item is in a record of the file. These are rules about a file's
/// keys, stated over the record geometry <see cref="RecordLayout"/> computes (offsets, the fixed run, the extent law), which this
/// type reads and never the reverse. It stays in the model layer because <see cref="FileModel"/> and
/// <c>ResolveRecordFormatPass</c> ask <see cref="IsInRecordOfFile"/>.
/// </summary>
internal static class FileKeyMatching
{
    // ── A key's window in a VARIABLE-LENGTH record (docs/conformance/3 D-KWV) ────────────────

    /// <summary>A key's byte window in its record (<see cref="KeyWindowOf"/>): <paramref name="Offset"/>, the
    /// record offset, or for a key a variable-length member precedes (<paramref name="FollowsVariable"/>) its
    /// fixed-run offset; <paramref name="Bytes"/>, its byte extent; <paramref name="MaxEnd"/>, the furthest byte
    /// past its end in any record of the type, the quantity the minimum-record-size rules bound.</summary>
    public readonly record struct KeyWindow(int Offset, int Bytes, bool FollowsVariable, long MaxEnd);

    /// <summary>The one answer to "where is this key in the record, and how far can it reach?": for a SORT/MERGE
    /// key (§2023:14.9.40.3 SR6g / §2023:14.9.24.3 SR4g) and an indexed RECORD KEY / ALTERNATE RECORD KEY (§2023:12.4.5.12.3
    /// SR4 / §2023:12.4.5.6.3 SR5), whose rules are the same sentence: in a file of variable-length records every key
    /// "shall be contained within the first n bytes of the record, where n equals the minimum record size".
    /// <para>A variable-length record is sent and held as its contiguous image (§2023:8.5.1.11.2, "behaves in all
    /// respects as though it were in fact contiguous with its neighbors"; <c>docs/conformance/3</c> D-FRA), so a key that a
    /// dynamic-length item precedes has no one position (a dynamic-capacity table cannot be in a record,
    /// §2023:8.5.1.9.1 SR3, COBOL1526; <see cref="RecordLayout.MaxDynamicExtent"/>): it starts at its offset in the
    /// record's fixed run plus whatever those members hold in this record. Such a key is
    /// <see cref="KeyWindow.FollowsVariable"/>, its <see cref="KeyWindow.Offset"/> is the fixed-run offset the
    /// record type's runtime layout (<c>CobolContiguousLayout.Position</c>) starts from, and its
    /// <see cref="KeyWindow.MaxEnd"/> charges every preceding member its maximum extent (§2023:13.18.43.4 GR8b): the
    /// furthest byte the key can occupy in any record, which is what "contained within the first n bytes" has to
    /// hold for. Every other key keeps <see cref="RecordLayout.OffsetInRecord(DataItem, DataItem, IReadOnlyList{int}, RecordOffsets)"/>'s fixed window.</para>
    /// <para>Null when the key does not lie in <paramref name="root"/>'s area, or is subject to OCCURS.</para></summary>
    public static KeyWindow? KeyWindowOf(DataItem root, DataItem key, int bytes, IReadOnlyList<int> occurrence, RecordOffsets offsets)
    {
        if (OffsetInRecord(root, key, occurrence, offsets) is not { } off) return null;
        if (ContiguousPlaceOf(root, key, occurrence, offsets) is { Preceding: > 0 } p)
        {
            int shift = OccurrenceDisplacement(key, occurrence);
            return new KeyWindow(p.FixedOffset + shift, bytes, true, p.FixedOffset + shift + p.PrecedingMaxBytes + bytes);
        }
        return new KeyWindow(off, bytes, false, off + bytes);
    }

    /// <summary><see cref="KeyWindowOf"/> for a key of <paramref name="file"/>'s own file control entry, the form
    /// every rule that reads a RECORD KEY or ALTERNATE RECORD KEY asks (§2023:12.4.5.12.3 SR4, §2023:12.4.5.6.3 SR4 and SR5):
    /// the key's window in the record that holds it, null when <paramref name="key"/> is null, is not in a record of
    /// the file (its SR2 reports that), or is subject to OCCURS (its SR1 reports that).</summary>
    public static KeyWindow? KeyWindowInFile(FileModel file, DataItem? key, IReadOnlyList<int> occurrence, RecordOffsets offsets)
    {
        if (key is null || !IsInRecordOfFile(file, key)) return null;
        var root = key.Root;
        return KeyWindowOf(root, key, key.ByteWidth, occurrence, offsets);
    }

    /// <summary>Where an item of a variable-length record begins: <paramref name="FixedOffset"/> in the record's fixed run (every variable-length member contributing zero, the §2023:8.5.1.12.3
    /// accounting the emitted layout's <c>FixedAt</c> uses, flattened through nested variable-length groups the same way), how many variable-length members precede it
    /// (<paramref name="Preceding"/>), and their summed maximum byte extents.</summary>
    public readonly record struct ContiguousPlace(int FixedOffset, int Preceding, long PrecedingMaxBytes);

    /// <summary><paramref name="key"/>'s place in the variable-length record <paramref name="root"/> (<see cref="ContiguousPlacesOf"/>), or null when the record has one length or the key is not of
    /// it. A fixed table of variable-length elements that holds the key counts at the occurrences before <paramref name="occurrence"/>'s, the place itself being the first occurrence's.</summary>
    private static ContiguousPlace? ContiguousPlaceOf(DataItem root, DataItem key, IReadOnlyList<int> occurrence, RecordOffsets offsets)
    {
        // A level-66 alias is no child of the walk; its storage begins where data-name-2's does (§2023:13.18.45.4).
        if (key.Renames is { From: { } renamed }) key = renamed;
        if (offsets.ContiguousPlacesOf(root) is not { } places || !places.TryGetValue(key, out var place)) return null;
        var levels = key.SubscriptLevels();
        for (int i = 0; i < levels.Count && i < occurrence.Count; i++)
            if (VariableLengthCompatibility.IsVariableLength(levels[i]) && levels[i].RedefinesTargetName is null)
                place = place with { PrecedingMaxBytes = place.PrecedingMaxBytes + MaximumBeneath(levels[i]) * (occurrence[i] - 1) };
        return place;

        // The largest number of bytes the variable-length members of one occurrence of a group can hold.
        static long MaximumBeneath(DataItem group) => group.Children.Where(c => c.RedefinesTargetName is null)
            .Sum(c => c.IsDynamicLength ? MaxDynamicExtent(c) : VariableLengthCompatibility.IsVariableLength(c) ? MaximumBeneath(c) * Occurrences(c) : 0);
    }

    /// <summary>The place of every item of the variable-length record <paramref name="root"/> at its first occurrence, from one walk. A fixed table of
    /// variable-length elements counts at every occurrence for the items after it. The fixed
    /// members advance by <see cref="RecordLayout.ExactPhysicalAdvance"/>, as <see cref="RecordLayout.OffsetOf(DataItem, RecordOffsets)"/> does (the codec basis), so the offset is the one the
    /// layout's take step starts from.</summary>
    public static IReadOnlyDictionary<DataItem, ContiguousPlace> ContiguousPlacesOf(DataItem root, RecordOffsets offsets)
    {
        int preceding = 0;
        long maxBytes = 0;
        var starts = new Dictionary<DataItem, long>(ReferenceEqualityComparer.Instance);
        var places = new Dictionary<DataItem, ContiguousPlace>(ReferenceEqualityComparer.Instance);
        Walk(root, 0);
        return places;

        // Returns the fixed-run offset just past node.
        long Walk(DataItem node, long start)
        {
            Place(node, start);
            long running = start;
            foreach (var c in node.Children)
            {
                long cStart = c.RedefinesTarget is { } t && starts.TryGetValue(t, out long tOff) ? tOff : running;
                if (c.IsDynamicLength)
                {
                    Place(c, cStart);
                    if (c.RedefinesTargetName is null) { preceding++; maxBytes += MaxDynamicExtent(c); }
                    continue;   // §2023:8.5.1.12.3: contributes nothing to the fixed run
                }
                if (VariableLengthCompatibility.IsVariableLength(c) && c.RedefinesTargetName is null)
                {
                    // a nested variable-length group flattens in place, each occurrence of a table of them after the one before it
                    long maxBefore = maxBytes, end = Walk(c, cStart);
                    running = Plus(cStart, (end - cStart) * Occurrences(c));
                    maxBytes = maxBefore + (maxBytes - maxBefore) * Occurrences(c);
                    continue;
                }
                Walk(c, cStart);
                running = Plus(running, ExactPhysicalAdvance(c));
            }
            return running;
        }

        // Bit items of one level share bytes (§2023:8.5.1.6.3), which the sum above does not see: a record that holds one is placed by
        // the one offset walk, whose fixed run counts a dynamic-length item as no bytes too.
        void Place(DataItem item, long start)
        {
            starts[item] = start;
            places[item] = new ContiguousPlace(root.HasBitDescendant && offsets.OffsetInRootWithEveryIndexOne(item) is { } bits ? bits : ItemSize(start), preceding, maxBytes);
        }
    }

    // ── Key-of-reference operand screens (ISO §2023:14.9.41.3 SR6 · §2023:14.9.30.3 SR11 · §2023:12.4.5.12.4 GR4) ─────────────
    //
    // Two rules, two entry points. One method answering both, with the SR6 b) test,
    // "leftmost position coincides and not longer than the key", standing in for both the "this is a record key"
    // question READ asks and the "this is a legal generic key" question START asks, would leave
    // §2023:14.9.41.3 SR6b) 2.'s class/category/usage condition unenforceable (it has no meaning for READ, so it
    // cannot live in a shared body), and would make READ's §2023:14.9.30.3 SR11, which carries no generic-key arm
    // at all, accept a short item where the rule names the key itself. The two rules have one method each, and
    // each names the clause it enforces.

    /// <summary>ISO §2023:14.9.41.3 SR6a / §2023:14.9.30.3 SR11, the operand is a prime or alternate record key of
    /// <paramref name="file"/> (−1 = prime, i = the i-th alternate, null = it is not a key of this file): the
    /// declared key item itself, or the item occupying the identical byte positions in another record
    /// description entry of the same file. §2023:12.4.5.12.4 GR4, <i>"the identical byte positions … in any one
    /// record description entry are implicitly referenced as keys for all other record description entries"</i>,
    /// is what makes the second form a key, and it is why the positional arm demands the same byte width
    /// rather than a smaller one: GR4 promotes the key's whole span, never a prefix of it. A prefix is SR6 b)'s
    /// generic key, which START admits and READ does not (see <see cref="GenericKeyIndex"/>).</summary>
    public static int? KeyIndexOfKeyItem(FileModel file, DataItem operand, IReadOnlyList<int> occurrence, RecordOffsets offsets)
    {
        if (file.PrimeKey is { } prime && prime.Names(operand, occurrence)) return -1;
        for (int i = 0; i < file.AlternateKeys.Count; i++)
            if (file.AlternateKeys[i].Key.Names(operand, occurrence)) return i;
        // §2023:12.4.5.12.4 GR4's implicit keys, the same byte window in another record description of the file
        // (a same-position item in a secondary 01, not a REDEFINES inside the key's own record). The operand shall live in a
        // record description entry of this file: GR4 speaks of the file's own record description entries, and
        // without that test offset 0 in any 01 anywhere (WORKING-STORAGE included) collides with offset 0 in
        // the record.
        if (!IsInRecordOfFile(file, operand) || OffsetOf(operand, occurrence, offsets) is not { } off) return null;
        // The implicit key is "specified as a record key" only if it can be one: the item shares the key's class,
        // category and usage (§1985:IX.2.7.3 SR2 makes every key alphanumeric; §2023:14.9.41.3 SR6b), so a numeric
        // item of the same width at the key's positions is no key.
        // GR4 reaches "all other record description entries" only (§1985:IX.2.7.4 GR3, §2023:12.4.5.12.4 GR4): an item
        // in the key's own record description entry that is not the key itself (a REDEFINES of it) is not specified as a
        // record key, so it is no implicit key. Names() above already answered the key itself.
        DataItem operandRecord = operand.Root;
        return KeyIndexAtOffset(file, off, offsets,
            key => !ReferenceEquals(key.Root, operandRecord) && key.ByteWidth == operand.ByteWidth && SameClassCategoryUsage(operand, key));
    }

    /// <summary>ISO §2023:14.9.41.3 SR6b: START's GENERIC key: a data item that is not itself a record key but
    /// <b>b) 1.</b> whose leftmost character position <i>within a record of the file</i> corresponds to a record
    /// key's leftmost character position, <b>b) 2.</b> which has the same class, category and usage as that
    /// record key, and <b>b) 3.</b> whose length is not greater than that key's. All three conditions are
    /// conjunctive; omitting b) 2. would let a
    /// <c>PIC 9(4) COMP-3</c> item stand in for an <c>X(6)</c> key and be compared on an incommensurable basis.
    /// <para>b) 1. also requires the key to be <i>"defined without the SOURCE phrase"</i>: a SOURCE-form key
    /// has no data item of its own to coincide with, and <see cref="KeyIndexAtOffset"/> passes
    /// over it, the same exclusion START's §2023:14.9.41.3 SR6a and READ's §2023:14.9.30.3 SR11 get, since a SOURCE-form
    /// key is named only by its record-key-name (§2023:14.9.41.3 SR7).</para></summary>
    public static int? GenericKeyIndex(FileModel file, DataItem operand, IReadOnlyList<int> occurrence, RecordOffsets offsets)
    {
        if (!IsInRecordOfFile(file, operand) || OffsetOf(operand, occurrence, offsets) is not { } off) return null;   // b) 1.
        return KeyIndexAtOffset(file, off, offsets,
            key => SameClassCategoryUsage(operand, key)                                        // b) 2.
                && operand.ByteWidth <= key.ByteWidth);                                        // b) 3.
    }

    /// <summary>The data-name-1 keys of <paramref name="file"/>, the prime (-1) and each ALTERNATE RECORD KEY clause as written (its ordinal), by the position they begin at, in that order: what §2023:12.4.5.6.3 SR4
    /// asks of each alternate key, that its leftmost byte position is no other key's.</summary>
    public static ILookup<(int Offset, bool FollowsVariable), int> KeysByPosition(FileModel file, RecordOffsets offsets) =>
        file.AlternateKeyNames.Select((a, i) => (Ordinal: i, a.Item, a.Subscripts)).Prepend((Ordinal: -1, file.PrimeKey?.Item, Subscripts: file.PrimeKey?.Subscripts ?? []))
            .Select(k => (k.Ordinal, Window: KeyWindowInFile(file, k.Item, k.Subscripts, offsets)))
            .Where(k => k.Window is not null).ToLookup(k => (k.Window!.Value.Offset, k.Window.Value.FollowsVariable), k => k.Ordinal);

    /// <summary>The item's 01 record description entry is one of <paramref name="file"/>'s records, ISO
    /// §2023:14.9.41.3 SR6b 1.'s <i>"within a record of the file"</i>, and the same predicate the file control
    /// entry's own key rules are stated on: §2023:12.4.5.12.3 SR2 and §2023:12.4.5.6.3 SR2 require it of a record key,
    /// §2023:12.4.5.13.3 SR3 forbids it of the relative key. One predicate for all four (<c>FileControlKeyRules</c>).
    /// <para>A null item is not in a record of the file: a data-name-1 that referenced nothing describable is a
    /// violation of the two SR2s, and answering "false" is what lets one row state that rule.</para></summary>
    public static bool IsInRecordOfFile(FileModel file, DataItem? item)
    {
        return item is not null && ReferenceEquals(item.Root.RecordOfFile, file);
    }

    /// <summary>The index of the record key whose leftmost byte position is <paramref name="off"/> and which
    /// satisfies the caller's rule (−1 = prime, i = the i-th alternate, null = none). Positions are the physical
    /// codec layout via <see cref="RecordLayout.OffsetOf(DataItem, IReadOnlyList{int}, RecordOffsets)"/>: the basis §2023:12.4.5.12.4 GR4 states the correspondence on.</summary>
    private static int? KeyIndexAtOffset(FileModel file, int off, RecordOffsets offsets, Func<DataItem, bool> admits)
    {
        // Only data-name-1 keys: a SOURCE-form key (Item null) is no data item, so no operand's byte positions are
        // it (§2023:14.9.41.3 SR6b.1 "defined without the SOURCE phrase").
        if (file.PrimeKey is { Item: { } prime } primeKey && OffsetOf(prime, primeKey.Subscripts, offsets) == off && admits(prime)) return -1;
        for (int i = 0; i < file.AlternateKeys.Count; i++)
            if (file.AlternateKeys[i].Key is { Item: { } alt } altKey && OffsetOf(alt, altKey.Subscripts, offsets) == off && admits(alt)) return i;
        return null;
    }

    /// <summary>ISO §2023:14.9.41.3 SR6b.2: <i>"It has the same class, category, and usage as that record key."</i>
    /// Class comes from the one §2023:8.5.2.1 Table-2 classifier (<see cref="ItemClass.ClassOfItem"/>),
    /// never a second copy of that table, and category from the one spelling of a Table 2 category
    /// (<see cref="ItemCategory.CategoryName(PicInfo)"/>), which tells alphanumeric-edited and national-edited from
    /// the plain categories the model folds them into (compared as a bare <see cref="PicCategory"/>,
    /// an alphanumeric-edited operand would pass as the same category as an alphanumeric key).</summary>
    private static bool SameClassCategoryUsage(DataItem operand, DataItem key) =>
        ItemClass.ClassOfItem(operand) == ItemClass.ClassOfItem(key)
        && CategoryOfItem(operand) == CategoryOfItem(key)
        && UsageOfItem(operand) == UsageOfItem(key);

    /// <summary>The item's §2023:8.5.2.1 Table 2 category name: its PICTURE's (or a bit/national group's as-if
    /// PICTURE's), else (for an ordinary group, which has no PICTURE at all) category alphanumeric (§2023:13.18.29.4
    /// GR3, "an alphanumeric group item"). A group key with an elementary operand at its leftmost position is
    /// exactly the generic-key shape SR6 b) is written for, so the group arm may not answer "no category".
    /// <para>This is not <c>Place.CategoryOf</c>, which looks similar and answers a different question: that is
    /// §2023:8.4.3.3.4 GR6's rule for the category a reference-modified view takes (numeric becomes alphanumeric, and
    /// so on). SR6 b) 2. compares the items' own categories, so folding the two would import a rule about
    /// reference modification into a rule about record keys.</para></summary>
    private static string CategoryOfItem(DataItem item) =>
        item.OperandPic is { } pic ? ItemCategory.CategoryName(pic) : ActivationCategory.Alphanumeric;

    /// <summary>The item's USAGE (ISO §2023:13.18.60), through the one §2023:8.5.2.1 usage reader
    /// (<see cref="ItemCategory.UsageOf"/>): the PICTURE's resolved usage for an elementary item, the as-if
    /// PICTURE's for a bit / national group, and DISPLAY for an alphanumeric group, "An alphanumeric group item
    /// is treated as though it had a usage of display" (falling back to <c>item.OwnUsage</c>
    /// would give <c>01 G USAGE COMP.</c> the answer BINARY, which §2023:13.18.60.4 GR1 settles
    /// outright, "Unless the GROUP-USAGE clause is also specified or implied, the USAGE clause applies only to
    /// each elementary item in the group and not to the group itself"). The tail
    /// survives for the group kinds §2023:3.11 excludes from "alphanumeric group item", where the standard states no
    /// usage and SR6 b) 2. still has to compare something: the entry's own keyword, else DISPLAY, GR2's
    /// standard data format, the usage an entry with no clause has.</summary>
    private static Usage UsageOfItem(DataItem item) =>
        ItemCategory.UsageOf(item) ?? item.OwnUsage ?? Usage.Display;
}
