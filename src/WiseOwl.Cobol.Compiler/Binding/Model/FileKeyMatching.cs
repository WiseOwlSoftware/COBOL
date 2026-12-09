// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

using static RecordLayout;

/// <summary>
/// ⛔ THE FILE-KEY MATCHING RULES (kb/Work PB6661; DESIGN-architecture-review.md §8.3): where a record key, an alternate record
/// key or a SORT/MERGE key lies in its record and how far it reaches (§2023:12.4.5.12.3 SR4, §2023:12.4.5.6.3 SR5, §2023:14.9.40.3
/// SR6g), which key of a file an operand IS (§2023:14.9.41.3 SR6a, §2023:14.9.30.3 SR11, the implicit keys of §2023:12.4.5.12.4 GR4)
/// or is a generic key of (§2023:14.9.41.3 SR6b), and whether an item is in a record of the file. These are rules about a FILE's
/// keys, stated over the record geometry <see cref="RecordLayout"/> computes (offsets, the fixed run, the extent law), which this
/// type reads and never the reverse. It stays in the model layer because <see cref="FileModel"/> and
/// <c>ResolveRecordFormatPass</c> ask <see cref="IsInRecordOfFile"/>.
/// </summary>
internal static class FileKeyMatching
{
    // ── A key's window in a VARIABLE-LENGTH record (kb/Work PB1025; docs/CONFORMANCE.md §3 D-KWV) ────────────────

    /// <summary>A key's byte window in its record (<see cref="KeyWindowOf"/>): <paramref name="Offset"/> — the
    /// record offset, or for a key a variable-length member precedes (<paramref name="FollowsVariable"/>) its
    /// FIXED-run offset; <paramref name="Bytes"/> — its byte extent; <paramref name="MaxEnd"/> — the furthest byte
    /// past its end in any record of the type, the quantity the minimum-record-size rules bound.</summary>
    public readonly record struct KeyWindow(int Offset, int Bytes, bool FollowsVariable, long MaxEnd);

    /// <summary>⛔ THE ONE ANSWER TO "WHERE IS THIS KEY IN THE RECORD, AND HOW FAR CAN IT REACH?" — for a SORT/MERGE
    /// key (§2023:14.9.40.3 SR6g / §2023:14.9.24.3 SR4g) and an indexed RECORD KEY / ALTERNATE RECORD KEY (§2023:12.4.5.12.3
    /// SR4 / §2023:12.4.5.6.3 SR5), whose rules are the same sentence: in a file of variable-length records every key
    /// "shall be contained within the first n bytes of the record, where n equals the minimum record size".
    /// <para>A variable-length record is sent and held as its CONTIGUOUS image (§2023:8.5.1.11.2 — "behaves in all
    /// respects as though it were in fact contiguous with its neighbors"; determination D-FRA), so a key that a
    /// dynamic-length item PRECEDES has no one position (a dynamic-capacity table cannot be in a record —
    /// §2023:8.5.1.9.1 SR3, COBOL1526; <see cref="RecordLayout.MaxDynamicExtent"/>): it starts at its offset in the
    /// record's FIXED run plus whatever those members hold in THIS record. Such a key is
    /// <see cref="KeyWindow.FollowsVariable"/>, its <see cref="KeyWindow.Offset"/> is the FIXED-run offset the
    /// record type's runtime layout (<c>CobolContiguousLayout.Position</c>) starts from, and its
    /// <see cref="KeyWindow.MaxEnd"/> charges every preceding member its MAXIMUM extent (§2023:13.18.43.4 GR8b) — the
    /// furthest byte the key can occupy in any record, which is what "contained within the first n bytes" has to
    /// hold for. Every other key keeps <see cref="RecordLayout.OffsetInRecord"/>'s fixed window, unchanged.</para>
    /// <para>Null when the key does not lie in <paramref name="root"/>'s area, or is subject to OCCURS.</para></summary>
    public static KeyWindow? KeyWindowOf(DataItem root, DataItem key, int bytes, IReadOnlyList<int> occurrence)
    {
        if (OffsetInRecord(root, key, occurrence) is not { } off) return null;
        if (IsVariableLengthRecord(root) && ContiguousPlaceOf(root, key) is { Preceding: > 0 } p)
        {
            int shift = OccurrenceDisplacement(key, occurrence);
            return new KeyWindow(p.FixedOffset + shift, bytes, true, p.FixedOffset + shift + p.PrecedingMaxBytes + bytes);
        }
        return new KeyWindow(off, bytes, false, off + bytes);
    }

    /// <summary><see cref="KeyWindowOf"/> for a key of <paramref name="file"/>'s own file control entry — the form
    /// every rule that reads a RECORD KEY or ALTERNATE RECORD KEY asks (§2023:12.4.5.12.3 SR4, §2023:12.4.5.6.3 SR4 and SR5):
    /// the key's window in the record that holds it, null when <paramref name="key"/> is null, is not in a record of
    /// the file (its SR2 reports that), or is subject to OCCURS (its SR1 reports that).</summary>
    public static KeyWindow? KeyWindowInFile(FileModel file, DataItem? key, IReadOnlyList<int> occurrence)
    {
        if (key is null || !IsInRecordOfFile(file, key)) return null;
        var root = key;
        while (root.Parent is { } p) root = p;
        return KeyWindowOf(root, key, key.ByteWidth, occurrence);
    }

    /// <summary>The walk behind <see cref="KeyWindowOf"/>: <paramref name="key"/>'s offset in
    /// <paramref name="root"/>'s FIXED run (every variable-length member contributing ZERO — the §2023:8.5.1.12.3
    /// accounting the emitted layout's <c>FixedAt</c> uses, flattened through nested variable-length groups the
    /// same way), how many variable-length members precede it, and their summed MAXIMUM byte extents. The fixed
    /// members advance by <see cref="RecordLayout.ExactPhysicalAdvance"/>, as <see cref="RecordLayout.OffsetOf"/> does (the codec basis), so the offset is the one the
    /// layout's take step starts from.</summary>
    private static (int FixedOffset, int Preceding, long PrecedingMaxBytes)? ContiguousPlaceOf(DataItem root, DataItem key)
    {
        // A level-66 alias is no child of the walk; its storage begins where data-name-2's does (§2023:13.18.45.4).
        if (key.Renames is { From: { } renamed }) key = renamed;
        int preceding = 0;
        long maxBytes = 0;
        long? found = null;
        var offsets = new Dictionary<DataItem, long>(ReferenceEqualityComparer.Instance);
        Walk(root, 0);
        return found is { } f ? (ItemSize(f), preceding, maxBytes) : null;

        // Returns the FIXED-run offset just past node.
        long Walk(DataItem node, long start)
        {
            offsets[node] = start;
            if (ReferenceEquals(node, key)) { found = start; return start; }
            long running = start;
            foreach (var c in node.Children)
            {
                if (found is not null) return running;
                long cStart = c.RedefinesTarget is { } t && offsets.TryGetValue(t, out long tOff) ? tOff : running;
                if (c.IsDynamicLength)
                {
                    if (ReferenceEquals(c, key)) { found = cStart; return running; }
                    if (c.RedefinesTargetName is null) { preceding++; maxBytes += MaxDynamicExtent(c); }
                    continue;   // §2023:8.5.1.12.3 — contributes nothing to the fixed run
                }
                if (c.IsGroup && DataItem.HasVariableLengthSubordinate(c) && c.RedefinesTargetName is null)
                {
                    running = Walk(c, cStart);   // a nested variable-length group flattens in place
                    continue;
                }
                Walk(c, cStart);
                if (found is not null) return running;
                running = Plus(running, ExactPhysicalAdvance(c));
            }
            return running;
        }
    }

    // ── Key-of-reference operand screens (ISO §2023:14.9.41.3 SR6 · §2023:14.9.30.3 SR11 · §2023:12.4.5.12.4 GR4) ─────────────
    //
    // ⛔ TWO RULES, TWO ENTRY POINTS (kb/Work PB354). One method used to answer both, with the SR6 b) test —
    // "leftmost position coincides AND no longer than the key" — standing in for BOTH the "this IS a record key"
    // question READ asks and the "this is a legal GENERIC key" question START asks. That conflation is what let
    // §2023:14.9.41.3 SR6b) 2.'s class/category/usage condition sit unimplemented behind a doc comment (it has no
    // meaning for READ, so it could not be added to the shared body), and it made READ's §2023:14.9.30.3 SR11 — which
    // carries NO generic-key arm at all — accept a short item where the rule names the key itself. The two rules
    // now have one method each, and each names the clause it enforces.

    /// <summary>ISO §2023:14.9.41.3 SR6a / §2023:14.9.30.3 SR11 — the operand IS a prime or alternate record key of
    /// <paramref name="file"/> (−1 = prime, i = the i-th alternate, null = it is not a key of this file): the
    /// declared key item itself, or the item occupying the IDENTICAL byte positions in another record
    /// description entry of the same file. §2023:12.4.5.12.4 GR4 — <i>"the identical byte positions … in any one
    /// record description entry are implicitly referenced as keys for all other record description entries"</i>
    /// — is what makes the second form a key, and it is why the positional arm demands the SAME byte width
    /// rather than a smaller one: GR4 promotes the key's whole span, never a prefix of it. A prefix is SR6 b)'s
    /// generic key, which START admits and READ does not (see <see cref="GenericKeyIndex"/>).</summary>
    public static int? KeyIndexOfKeyItem(FileModel file, DataItem operand, IReadOnlyList<int> occurrence)
    {
        if (file.PrimeKey is { } prime && prime.Names(operand, occurrence)) return -1;
        for (int i = 0; i < file.AlternateKeys.Count; i++)
            if (file.AlternateKeys[i].Key.Names(operand, occurrence)) return i;
        // §2023:12.4.5.12.4 GR4's implicit keys — the same byte window in ANOTHER record description of the file
        // (a same-position item in a secondary 01 — NOT a REDEFINES inside the key's own record, kb/Work PB5877). The operand shall live in a
        // record description entry OF THIS FILE: GR4 speaks of the file's own record description entries, and
        // without that test offset 0 in ANY 01 anywhere — WORKING-STORAGE included — collided with offset 0 in
        // the record (kb/Work PB354 part 1).
        if (!IsInRecordOfFile(file, operand) || OffsetOf(operand, occurrence) is not { } off) return null;
        // The implicit key is "specified as a record key" only if it can be one: the item shares the key's class,
        // category and usage (§1985:IX.2.7.3 SR2 makes every key alphanumeric; §2023:14.9.41.3 SR6b), so a numeric
        // item of the same width at the key's positions is no key (kb/Work PB5794).
        // ⛔ GR4 reaches "all OTHER record description entries" only (§1985:IX.2.7.4 GR3, §2023:12.4.5.12.4 GR4): an item
        // in the key's OWN record description entry that is not the key itself (a REDEFINES of it) is not specified as a
        // record key, so it is no implicit key (kb/Work PB5877). Names() above already answered the key itself.
        DataItem operandRecord = RootOf(operand);
        return KeyIndexAtOffset(file, off,
            key => !ReferenceEquals(RootOf(key), operandRecord) && key.ByteWidth == operand.ByteWidth && SameClassCategoryUsage(operand, key));
    }

    private static DataItem RootOf(DataItem item)
    {
        while (item.Parent is { } p) item = p;
        return item;
    }

    /// <summary>ISO §2023:14.9.41.3 SR6b — START's GENERIC key: a data item that is not itself a record key but
    /// <b>b) 1.</b> whose leftmost character position <i>within a record of the file</i> corresponds to a record
    /// key's leftmost character position, <b>b) 2.</b> which has the same class, category and usage as that
    /// record key, and <b>b) 3.</b> whose length is not greater than that key's. All three conditions are
    /// conjunctive; b) 2. used to be omitted by an explicit doc-comment note, which let a
    /// <c>PIC 9(4) COMP-3</c> item stand in for an <c>X(6)</c> key and be compared on an incommensurable basis
    /// (kb/Work PB354 part 4; b) 2. and b) 3. are addressed by their printed path on <c>SR-14.9.41.3-6</c> since the
    /// PB698 transcription repair returned them to their printed level).
    /// <para>b) 1. also requires the key to be <i>"defined without the SOURCE phrase"</i>: a SOURCE-form key
    /// (kb/Work PB1099) has no data item of its own to coincide with, and <see cref="KeyIndexAtOffset"/> passes
    /// over it — the same exclusion START's §2023:14.9.41.3 SR6a and READ's §2023:14.9.30.3 SR11 get, since a SOURCE-form
    /// key is named only by its record-key-name (§2023:14.9.41.3 SR7).</para></summary>
    public static int? GenericKeyIndex(FileModel file, DataItem operand, IReadOnlyList<int> occurrence)
    {
        if (!IsInRecordOfFile(file, operand) || OffsetOf(operand, occurrence) is not { } off) return null;   // b) 1.
        return KeyIndexAtOffset(file, off,
            key => SameClassCategoryUsage(operand, key)                                        // b) 2.
                && operand.ByteWidth <= key.ByteWidth);                                        // b) 3.
    }

    /// <summary>The item's 01 record description entry is one of <paramref name="file"/>'s records — ISO
    /// §2023:14.9.41.3 SR6b 1.'s <i>"within a record of the file"</i>, and the same predicate the file control
    /// entry's own key rules are stated on: §2023:12.4.5.12.3 SR2 and §2023:12.4.5.6.3 SR2 REQUIRE it of a record key,
    /// §2023:12.4.5.13.3 SR3 FORBIDS it of the relative key. ONE predicate for all four (<c>FileControlKeyRules</c>).
    /// <para>A null item is NOT in a record of the file — a data-name-1 that referenced nothing describable is a
    /// violation of the two SR2s, and answering "false" is what lets one row state that rule.</para></summary>
    public static bool IsInRecordOfFile(FileModel file, DataItem? item)
    {
        return item is not null && ReferenceEquals(RootOf(item).RecordOfFile, file);
    }

    /// <summary>The index of the record key whose leftmost byte position is <paramref name="off"/> and which
    /// satisfies the caller's rule (−1 = prime, i = the i-th alternate, null = none). Positions are the PHYSICAL
    /// codec layout via <see cref="RecordLayout.OffsetOf"/> — the basis §2023:12.4.5.12.4 GR4 states the correspondence on.</summary>
    private static int? KeyIndexAtOffset(FileModel file, int off, Func<DataItem, bool> admits)
    {
        // Only data-name-1 keys: a SOURCE-form key (Item null) is no data item, so no operand's byte positions are
        // it (§2023:14.9.41.3 SR6b.1 "defined without the SOURCE phrase"; kb/Work PB1099).
        if (file.PrimeKey is { Item: { } prime } primeKey && OffsetOf(prime, primeKey.Subscripts) == off && admits(prime)) return -1;
        for (int i = 0; i < file.AlternateKeys.Count; i++)
            if (file.AlternateKeys[i].Key is { Item: { } alt } altKey && OffsetOf(alt, altKey.Subscripts) == off && admits(alt)) return i;
        return null;
    }

    /// <summary>ISO §2023:14.9.41.3 SR6b.2 — <i>"It has the same class, category, and usage as that record key."</i>
    /// Class comes from the ONE §2023:8.5.2.1 Table-2 classifier (<see cref="IntrinsicArgumentRules.ClassOfItem"/>),
    /// never a second copy of that table, and category from the ONE spelling of a Table 2 category
    /// (<see cref="ItemCategory.CategoryName(PicInfo)"/>), which tells alphanumeric-edited and national-edited from
    /// the plain categories the model folds them into (kb/Work PB850: compared as a bare <see cref="PicCategory"/>,
    /// an alphanumeric-edited operand passed as the same category as an alphanumeric key).</summary>
    private static bool SameClassCategoryUsage(DataItem operand, DataItem key) =>
        IntrinsicArgumentRules.ClassOfItem(operand) == IntrinsicArgumentRules.ClassOfItem(key)
        && CategoryOfItem(operand) == CategoryOfItem(key)
        && UsageOfItem(operand) == UsageOfItem(key);

    /// <summary>The item's §2023:8.5.2.1 Table 2 category name: its PICTURE's (or a bit/national group's as-if
    /// PICTURE's), else — for an ordinary group, which has no PICTURE at all — category alphanumeric (§2023:13.18.29.4
    /// GR3, "an alphanumeric group item"). A group key with an elementary operand at its leftmost position is
    /// exactly the generic-key shape SR6 b) is written for, so the group arm may not answer "no category".
    /// <para>⚠ NOT <see cref="Place.CategoryOf"/>, which looks similar and answers a DIFFERENT question: that is
    /// §2023:8.4.3.3.4 GR6's rule for the category a REFERENCE-MODIFIED view takes (numeric becomes alphanumeric, and
    /// so on). SR6 b) 2. compares the items' OWN categories, so folding the two would import a rule about
    /// reference modification into a rule about record keys.</para></summary>
    private static string CategoryOfItem(DataItem item) =>
        item.OperandPic is { } pic ? ItemCategory.CategoryName(pic) : ActivationCategory.Alphanumeric;

    /// <summary>The item's USAGE (ISO §2023:13.18.60), through THE ONE §2023:8.5.2.1 usage reader
    /// (<see cref="ItemCategory.UsageOf"/>): the PICTURE's resolved usage for an elementary item, the as-if
    /// PICTURE's for a bit / national group, and DISPLAY for an alphanumeric group — "An alphanumeric group item
    /// is treated as though it had a usage of display" (kb/Work PB411's sibling sweep; the former
    /// <c>?? item.OwnUsage</c> gave <c>01 G USAGE COMP.</c> the answer BINARY, which §2023:13.18.60.4 GR1 settles
    /// outright — "Unless the GROUP-USAGE clause is also specified or implied, the USAGE clause applies only to
    /// each elementary item in the group and not to the group itself"). The tail
    /// survives for the group kinds §2023:3.11 excludes from "alphanumeric group item", where the standard states no
    /// usage and SR6 b) 2. still has to compare something: the entry's own keyword, else DISPLAY — GR2's
    /// standard data format, the usage an entry with no clause has.</summary>
    private static Usage UsageOfItem(DataItem item) =>
        ItemCategory.UsageOf(item) ?? item.OwnUsage ?? Usage.Display;
}
