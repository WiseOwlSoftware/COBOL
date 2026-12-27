// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The leaves of a group VALUE that a native field cannot hold. ISO §2023:13.18.63.4 GR5: "the group area is initialized
/// without consideration for the individual elementary or group items contained within this group" (the same sentence in
/// §2014:13.18.63.3 GR5, §2002:13.16.61.3 GR5 and §1985:VI.5.15.6), so a numeric item under the group starts at the characters the
/// literal puts in its positions, numeric or not: <c>01 G VALUE "A4". 05 N PIC 9(2).</c> starts N at <c>A4</c>. A native carrier holds
/// a VALUE, so such an item stores its character image (<c>StorageFormPass</c> arm 8), as one a character channel writes does. An item
/// whose positions hold what its native field would write back, digit for digit and sign for sign, keeps the field: <c>VALUE ZERO</c>
/// over unsigned counters costs nothing.
/// <para>Only a character-form numeric item is in question: every other item an entry with a VALUE may contain (§2023:13.18.63.3 SR14,
/// §2023:13.18.29.3 SR2 and SR3) is carried by its characters or its boolean positions already.</para></summary>
internal static class GroupValueLeaves
{
    /// <summary>The numeric items under <paramref name="root"/> with an occurrence whose initial characters its native field would not
    /// hold. The walk is the initializers' own (<c>GroupValueSlicer.SliceInit</c>): the same offsets, and one occurrence per run of
    /// occurrences that start alike, so a table costs its description and not its element count.</summary>
    public static IReadOnlySet<DataItem> HeldAsImage(DataItem root, AlphabetDef? collating, AlphabetDef? nationalCollating, SignEncoding signEncoding)
    {
        var found = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        Seek(root, default);
        return found;

        // Down to each entry that carries the VALUE, through the occurrences a table VALUE tells apart.
        void Seek(DataItem item, Subscripts subs)
        {
            if (!item.IsGroup) return;
            if (GroupArea.Of(item, collating, nationalCollating, subs) is { Bits: false } area)
            {
                Place(item, area);
                return;
            }
            foreach (var child in item.Children)
            {
                // A dynamic-capacity table starts at its initial capacity, and a later occurrence is composed by INITIALIZE's rules, which
                // read no group VALUE: the occurrences a table VALUE names are all there are to ask about.
                int n = child.IsDynamicTable ? Math.Max(1, TableValueRuns.Reach(child, subs.Count)) : child.Occurs ?? 0;
                if (n == 0)
                {
                    Seek(child, subs);
                    continue;
                }
                foreach (var run in TableValueRuns.Of(child, subs, n))
                    for (int o = run.First; o < run.First + run.Period; o++) Seek(child, subs.With(o));
            }
        }

        void Place(DataItem group, GroupArea area)
        {
            int at = 0;
            foreach (var child in group.Children)
            {
                // A redefining entry occupies its target's positions, and a level-66 or 88 entry none.
                if (child.RedefinesTargetName is not null || !(child.IsGroup || child.IsElementary)) continue;
                int width = child.ImageWidth, first = at;
                if (child.Occurs is not { } n)
                {
                    One(child, area.Window(at, width, ' '));
                    at = RecordLayout.Advance(at, width);
                    continue;
                }
                foreach (var run in TableValueRuns.OfRepeats(n, area.PeriodFor(width),
                             (a, b) => area.SameWindow(RecordLayout.OccurrenceAt(first, a - 1, width), RecordLayout.OccurrenceAt(first, b - 1, width), width)))
                    for (int o = run.First; o < run.First + run.Period; o++)
                        One(child, area.Window(RecordLayout.OccurrenceAt(first, o - 1, width), width, ' '));
                at = RecordLayout.OccurrenceAt(at, n, width);
            }
        }

        void One(DataItem item, GroupArea slice)
        {
            if (item.IsGroup)
            {
                Place(item, slice);
                return;
            }
            if (item.Pic is not { IsCharacterFormNumeric: true } pic || found.Contains(item)) return;
            var profile = pic.Profile(signEncoding);
            string characters = slice.Text;
            if (!string.Equals(ZonedImage.FormatDisplay(ZonedImage.ParseDisplay(characters, profile), profile), characters, StringComparison.Ordinal))
                found.Add(item);
        }
    }
}
