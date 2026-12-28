// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The compile-time storage extent of an operand (which storage area it lies in, where it starts and how
/// many bytes it spans) and the one answer to "do these two operands STATICALLY overlap?" (
/// docs/conformance/3 D-OVL1).
/// <para>ISO §2023:14.6.10 GR1: "if the operands … are not described by the same data description entry … and the
/// storage areas overlap, the result of the statement is undefined" (Annex A.2 item 36). The standard leaves the
/// result open, so Wise Owl COBOL documents what it does, and a rule that depends on overlap needs the overlap
/// to be a fact the binder can read, not a guess the emitter makes. This is that fact. It is known only where the
/// compiler can prove it: both operands live in one storage area (a REDEFINES class, §2023:13.18.44, or one record) and
/// every offset and length is a constant. A dynamic or variable-length item, a USAGE NATIONAL or BIT operand, or a
/// reference modification with a run-time bound answers <see langword="null"/>, and a null is "not provably overlapping",
/// never "disjoint". An operand under OCCURS has no one extent (<see cref="OfItem"/> answers null); the storage of all its
/// occurrences is <see cref="OfEveryOccurrence"/>.</para>
/// <para>The geometry is <see cref="RecordLayout.OffsetInRecord(DataItem, DataItem, RecordOffsets)"/>'s (the one offset walk the SORT/MERGE key
/// windows already ride) so the answer cannot disagree with the emitted record layout.</para></summary>
/// <param name="Area">The storage area's identity: the REDEFINES class's canonical item when the record belongs to
/// one (a secondary 01 that redefines the first shares its area), otherwise the 01 record itself.</param>
/// <param name="Start">The 0-based byte offset of the operand in the area.</param>
/// <param name="Length">The operand's extent in bytes.</param>
public readonly record struct StorageExtent(DataItem Area, int Start, int Length)
{
    /// <summary>Does a store through <paramref name="stored"/> alter the value of <paramref name="b"/>: does the storage the
    /// store can reach share a byte with it? The layout's extent answers, the same overlap
    /// <c>ReportGroupRules.ControlDataReferenceOf</c> asks (§1985:XIII.4.9.3 SR4), the report writer's USE restriction and the VALIDATE statement's GR9/GR10 ask, and it covers the item, a group holding it,
    /// an item beneath it, a REDEFINES and a RENAMES. The storage is the occurrence and window the store names when both are
    /// literals (<see cref="StorageExtent.OfStore"/>), so a store into a part of a record or REDEFINES that touches no byte of
    /// the control data item alters nothing. Where the store's extent is a run-time quantity the whole item stands: the Parent
    /// chain and every occurrence, since the store may reach any of it. An unprovable control extent (a variable-length item)
    /// is asked by the Parent chain alone. <paramref name="offsets"/> keeps the layout of each record between the questions of one asker.</summary>
    internal static bool SameStorageLine(Place stored, DataItem b, RecordOffsets? offsets = null)
    {
        var bExtent = StorageExtent.OfItem(b, offsets);
        if (bExtent is { } control && StorageExtent.OfStore(stored, offsets) is { } exact) return exact.Overlaps(control);
        var a = stored.Item;
        for (var x = b; x is not null; x = x.Parent) if (ReferenceEquals(x, a)) return true;
        for (var x = a.Parent; x is not null; x = x.Parent) if (ReferenceEquals(x, b)) return true;
        return bExtent is { } whole && StorageExtent.OfEveryOccurrence(a, offsets) is { } every && every.Overlaps(whole);
    }

    /// <summary>The exact answer for a rule that refuses: do the storage areas two references name certainly share a byte, whatever
    /// value a run-time subscript or bound takes? <see cref="SameStorageLine"/> answers "may a store alter it", so it calls a store
    /// through a variable subscript or into an unprovable extent overlapping; a rule that refuses legal source on that answer refuses
    /// what the standard admits (<c>VALIDATE ENT(2)</c> with <c>DESTINATION B OF ENT(1)</c>). Each reference
    /// is the occurrence and window it names when both are literals (<see cref="OfStore"/>), so two occurrences of one table are
    /// disjoint; where either is a run-time quantity, the overlap is certain only when one reference names the whole of an item no
    /// OCCURS clause governs and the other's item is that item or lies below it (every occurrence it can name is inside it).</summary>
    public static bool CertainlyOverlap(Place a, Place b)
    {
        if (OfStore(a) is { } ea && OfStore(b) is { } eb) return ea.Overlaps(eb);
        return Covers(a, b) || Covers(b, a);

        static bool Covers(Place outer, Place inner)
        {
            if (outer.Undecorated is not MemberPlace { MemberItem: { IsTableElement: false } whole }) return false;
            for (DataItem? x = inner.Item; x is not null; x = x.Parent) if (ReferenceEquals(x, whole)) return true;
            return false;
        }
    }

    /// <summary>The run-time answer to "does this reference lie in that operand": the tests that are all true exactly when
    /// <paramref name="reference"/>, an item declared within the item <paramref name="operand"/> names, names storage inside the occurrence
    /// <paramref name="operand"/> names, whatever value a run-time subscript takes. <see cref="CertainlyOverlap"/> and <see cref="OfStore"/>
    /// answer at compile time where every subscript is a literal; this answers for the rest, from what each storage form keeps:
    /// <list type="bullet">
    /// <item>A place reached by an access path (a fixed table, a dynamic table, a cell table's components): each table step keeps the position
    /// that selects its occurrence (<see cref="FixedTableSegment.OneBasedIndex"/>, <see cref="DynTableSegment.OneBasedIndex"/>,
    /// <see cref="CellTableSegment.Ordinal"/>), outermost first, so the reference lies in the operand when each of the operand's steps selects
    /// the same occurrence as the reference's step at the same level.</item>
    /// <item>A REDEFINES-class or cell window (<see cref="RedefViewPlace"/>): the backing's and the cell's table steps as above, and the window's
    /// byte offset within the operand's window (<see cref="RedefViewPlace.Offset"/>, <see cref="RedefViewPlace.Width"/>), or for a bit item its
    /// first bit within the operand's bits (<see cref="RedefViewPlace.FirstBit"/>): several bit items lie in one byte.</item>
    /// </list>
    /// Null when the two places are not of one storage form (a reference and its operand in one record always are).</summary>
    public static IReadOnlyList<PositionTest>? WithinAtRunTime(Place reference, Place operand) =>
        (reference.Undecorated, operand.Undecorated) switch
        {
            (RedefViewPlace r, RedefViewPlace o) =>
                SameOccurrences(r.Backing, o.Backing) is { } outer && SameOccurrences(r.Cell, o.Cell) is { } cell
                    ? [.. outer, .. cell, r.Bit is null
                        ? new PositionTest.Within(r.Offset, o.Offset, o.Width)
                        : new PositionTest.Within(r.FirstBit, o.FirstBit, o.BitExtent)]
                    : null,
            (var r, var o) when PathOf(r) is { } rp && PathOf(o) is { } op => SameOccurrences(rp, op),
            _ => null,
        };

    private static AccessPath? PathOf(Place p) => p switch
    {
        MemberPlace m => m.Path,
        DynTablePlace d => d.Path,
        _ => null,
    };

    /// <summary>The operand path's occurrence steps paired with the reference path's at the same levels; null when the reference has fewer.</summary>
    private static IReadOnlyList<PositionTest>? SameOccurrences(AccessPath? reference, AccessPath? operand)
    {
        if (reference is null || operand is null) return reference is null && operand is null ? [] : null;
        var pinned = Occurrences(operand);
        var named = Occurrences(reference);
        if (named.Count < pinned.Count) return null;
        return [.. pinned.Select((o, i) => (PositionTest)new PositionTest.Equal(named[i], o))];
    }

    private static List<Position> Occurrences(AccessPath path) =>
        [.. path.Segments.Select(s => s switch
        {
            FixedTableSegment f => f.OneBasedIndex,
            DynTableSegment d => d.OneBasedIndex,
            CellTableSegment c => c.Ordinal,
            _ => null,
        }).OfType<Position>()];

    /// <summary>True when the two extents lie in one area and share at least one byte.</summary>
    public bool Overlaps(StorageExtent other) =>
        ReferenceEquals(Area, other.Area) && Start < other.Start + other.Length && other.Start < Start + Length;

    /// <summary>Whether two references certainly share no byte, by the data description alone. An item stands in its own storage, or in the area of its REDEFINES class, whose place the class's
    /// canonical item has (<see cref="RecordLayout.ExactPhysicalAdvance"/>). Where neither of the two entries so found is the other or a group above it, they follow one another in their record or are of
    /// two records. False says nothing: a RENAMES, or a redefinition of another tier or above the area, is left to the extents. An extent (<see cref="Of(Place)"/>) is found by a walk of the whole record, so a rule asked once for each statement asks this first.</summary>
    public static bool AreApart(Place a, Place b)
    {
        return OwnerOf(a.Item) is { } x && OwnerOf(b.Item) is { } y && !LiesIn(x, y) && !LiesIn(y, x);

        static bool LiesIn(DataItem item, DataItem group)
        {
            for (DataItem? x = item; x is not null; x = x.Parent) if (ReferenceEquals(x, group)) return true;
            return false;
        }

        static bool IsOverlaid(DataItem item) => item.Class is not null || item.RedefinesTargetName is not null;

        static DataItem? OwnerOf(DataItem item)
        {
            var area = item.Class is { Tier: RedefinesTier.StringCanonical } cls ? cls.Canonical : null;
            if (area is null && (IsOverlaid(item) || item.Renames is not null)) return null;
            for (DataItem? x = (area ?? item).Parent; x is not null; x = x.Parent) if (IsOverlaid(x)) return null;
            return area ?? item;
        }
    }

    /// <summary>The static extent of <paramref name="place"/>, or null when it is not provable (see the type's
    /// summary). A reference modification narrows its inner extent by its literal bounds (§2023:8.4.3.3.4 GR5);
    /// the image decorators keep their inner item's extent.</summary>
    public static StorageExtent? Of(Place place) => Of(place, static item => OfItem(item));

    /// <summary>The storage a reference names, for a rule that forbids two references to "the same storage area" whatever
    /// form either is written in (§1985:VII.4.7.3 SR1: "Record-name-1 and identifier-1 must not reference the
    /// same storage area"): <see cref="Of(Place)"/>, and also the two forms whose storage is fixed though <see cref="Of(Place)"/> does not
    /// place them, a table element whose every OCCURS level has one occurrence (any subscript a valid reference can write
    /// names that occurrence, <see cref="OfOnlyOccurrence"/>) and a level-66 THROUGH alias (the span it renames,
    /// §2023:13.18.45.4 GR2). Null when not provable: a reference whose extent is a run-time quantity (a variable reference
    /// modifier, a subscript into a table of several occurrences) is outside a syntax rule.</summary>
    internal static StorageExtent? OfReference(Place place, RecordOffsets? offsets = null) =>
        place is RenamesPlace alias ? OfItem(alias.AliasItem, offsets) : Of(place, item => OfOnlyOccurrence(item, offsets));

    /// <summary>The storage of <paramref name="item"/> when it has exactly one occurrence: <see cref="OfItem"/> for an item no
    /// OCCURS clause governs, and the one occurrence of a table element whose every OCCURS level (its own and its ancestors')
    /// has a maximum of one; null otherwise.</summary>
    internal static StorageExtent? OfOnlyOccurrence(DataItem item, RecordOffsets? offsets = null) =>
        !item.IsTableElement ? OfItem(item, offsets)
        : OfEveryOccurrence(item, offsets) is { } every && every.Levels.All(level => level.Count == 1) ? every.First : null;

    private static StorageExtent? Of(Place place, Func<DataItem, StorageExtent?> ofItem) => place switch
    {
        MemberPlace m => ofItem(m.MemberItem),
        RedefViewPlace { Coding: null } v => ofItem(v.ViewItem),
        NumericImagePlace n => Of(n.Inner, ofItem),
        GroupImagePlace g => Of(g.Inner, ofItem),
        RefModPlace r => OfRefMod(r, ofItem),
        _ => null,
    };

    private static StorageExtent? OfRefMod(RefModPlace r, Func<DataItem, StorageExtent?> ofItem) =>
        Of(r.Inner, ofItem) is { } inner ? Narrow(inner, r) : null;

    /// <summary>The window <paramref name="r"/> cuts from <paramref name="inner"/>: positions are CHARACTER positions
    /// (§2023:8.4.3.3.4 GR5a); they are bytes only for a DISPLAY-usage operand, which is the only kind whose extent this
    /// answers (USAGE NATIONAL / BIT operands answer null).</summary>
    private static StorageExtent? Narrow(StorageExtent inner, RefModPlace r)
    {
        if (r.Start.Int32Literal is not { } start || start < 1) return null;
        if (r.StaticLength(inner.Length) is not { } len || len < 1 || start - 1 + len > inner.Length) return null;
        return new StorageExtent(inner.Area, inner.Start + start - 1, len);
    }

    /// <summary>The bytes a store through <paramref name="place"/> can alter, for a rule about what a statement writes
    /// (§2023:14.9.49.3 SR11): <see cref="OfReference"/>, and also the occurrence a table element names when
    /// every subscript is a literal inside its OCCURS bound, and a reference modification narrows that by its literal bounds.
    /// Null when the extent is a run-time quantity (a variable subscript or bound) or not provable: the caller then asks
    /// the whole item, every occurrence, since the store may reach any of it.</summary>
    internal static StorageExtent? OfStore(Place place, RecordOffsets? offsets = null) => place switch
    {
        MemberPlace { MemberItem.IsTableElement: true } m => OfLiteralOccurrence(m, offsets),
        // A Tier-B view is a (class offset, width) window, and the offset counts from the CLASS's first byte, not the 01 record's:
        // place it by the view item's record position plus how far the window lies past the item's first occurrence in its class.
        RedefViewPlace { Coding: null, Offset.ConstantValue: { } offset } v => OfViewWindow(v, offset, offsets),
        NumericImagePlace n => OfStore(n.Inner, offsets),
        GroupImagePlace g => OfStore(g.Inner, offsets),
        RefModPlace r => OfStore(r.Inner, offsets) is { } inner ? Narrow(inner, r) : null,
        _ => OfReference(place, offsets),
    };

    private static StorageExtent? OfViewWindow(RedefViewPlace v, long offset, RecordOffsets? offsets)
    {
        if (v.ViewItem.Class is null || v.Width <= 0 || OfEveryOccurrence(v.ViewItem, offsets) is not { } every) return null;
        long shift = offset - v.ViewItem.ClassOffset;   // the occurrence displacement: 0 for the item's first occurrence
        long start = every.First.Start + shift;
        return shift >= 0 && start <= int.MaxValue ? new StorageExtent(every.First.Area, (int)start, v.Width) : null;
    }

    private static StorageExtent? OfLiteralOccurrence(MemberPlace m, RecordOffsets? offsets)
    {
        if (OfEveryOccurrence(m.MemberItem, offsets) is not { } every) return null;
        // Each subscript the path evaluates, outermost first, is one OCCURS level of the item; a dynamic or cell table is not.
        var segments = m.Path.Segments;
        if (segments.Any(s => s is DynTableSegment or CellTableSegment)) return null;
        var subscripts = segments.OfType<FixedTableSegment>().ToList();
        if (subscripts.Count != every.Levels.Count) return null;
        long start = every.First.Start;
        for (int k = 0; k < subscripts.Count; k++)
        {
            if (subscripts[k].OneBasedIndex.Int32Literal is not { } index || index < 1 || index > every.Levels[k].Count) return null;
            start += (long)(index - 1) * every.Levels[k].Stride;
        }
        return start <= int.MaxValue ? every.First with { Start = (int)start } : null;
    }

    /// <summary>The static extent of one data item (its whole occurrence), or null when not provable (see the type's
    /// summary). A level-66 alias is the storage of its data-name-2 (§2023:13.18.45.4 GR1) or, with THROUGH, the span its
    /// synthesized alphanumeric picture covers from data-name-2's first byte (GR2): <see cref="RecordLayout.OffsetInRecord(DataItem, DataItem, RecordOffsets)"/>
    /// places it at data-name-2 and its width is the span's.</summary>
    internal static StorageExtent? OfItem(DataItem item, RecordOffsets? offsets = null)
    {
        if (!IsProvable(item)) return null;
        DataItem area = AreaOf(item);
        return RecordLayout.OffsetInRecord(area, item, offsets) is { } off
            ? new StorageExtent(area, off, RecordLayout.PhysicalOccurrenceWidth(item))
            : null;
    }

    /// <summary>The storage of every occurrence of <paramref name="item"/>: <see cref="OfItem"/> for an item no OCCURS clause
    /// governs, and for a table element (the item or an ancestor carries OCCURS) its occurrence with every subscript 1 and
    /// the stride and count of each OCCURS level, so a rule that asks whether any occurrence shares storage with another
    /// extent (a redefinition "of any part" of an item, §1985:XIII.3.20.3 SR5c) has an exact answer. Null when not
    /// provable (see the type's summary).</summary>
    internal static OccurrenceExtents? OfEveryOccurrence(DataItem item, RecordOffsets? offsets = null)
    {
        if (!item.IsTableElement) return OfItem(item, offsets) is { } single ? new OccurrenceExtents(single, []) : null;
        if (!IsProvable(item)) return null;
        // The occurrence strides, outermost first, and the outermost table's parent, which has one position.
        var levels = new List<OccurrenceLevel>();
        DataItem? outerParent = null;
        for (DataItem? x = item; x is not null; x = x.Parent)
        {
            if (x.Occurs is not { } count) continue;
            levels.Insert(0, new OccurrenceLevel(RecordLayout.PhysicalOccurrenceWidth(x), count));
            outerParent = x.Parent;
        }
        if (outerParent is null) return null;
        DataItem area = AreaOf(item);
        if (RecordLayout.OffsetInRecord(area, outerParent, offsets) is not { } parentOff
            || RecordLayout.OffsetInRootWithEveryIndexOne(outerParent, offsets) is not { } parentInRoot
            || RecordLayout.OffsetInRootWithEveryIndexOne(item, offsets) is not { } itemInRoot) return null;
        return new OccurrenceExtents(
            new StorageExtent(area, parentOff + itemInRoot - parentInRoot, RecordLayout.PhysicalOccurrenceWidth(item)), levels);
    }

    private static bool IsProvable(DataItem item) =>
        !(item.IsDynamicLength || item.IsAnyLength || VariableLengthCompatibility.IsVariableLength(item))
        && item.Pic is not { Usage: Usage.National or Usage.Bit } && !item.HasBitDescendant;

    /// <summary>The storage area <paramref name="item"/> lies in (<see cref="Area"/>), whether or not its place in it is provable.</summary>
    internal static DataItem AreaOf(DataItem item)
    {
        DataItem root = item.Root;
        return root.Class?.Canonical ?? root;
    }
}

/// <summary>One OCCURS level of a table element's position: the bytes one occurrence of the table entry spans
/// (<paramref name="Stride"/>) and how many occurrences it has (<paramref name="Count"/>, the maximum of a variable table).</summary>
public readonly record struct OccurrenceLevel(int Stride, int Count);

/// <summary>The storage of every occurrence of a data item (<see cref="StorageExtent.OfEveryOccurrence"/>): the occurrence
/// whose every subscript is 1 (<paramref name="First"/>), and each OCCURS level on its path outermost first; occurrence
/// (i1, …, ik) starts at <c>First.Start + Σ (ij − 1) × Stride_j</c> and is <c>First.Length</c> bytes long.</summary>
public sealed record OccurrenceExtents(StorageExtent First, IReadOnlyList<OccurrenceLevel> Levels)
{
    /// <summary>Does any occurrence share at least one byte with <paramref name="other"/>? Exact: occurrences whose
    /// enclosing span lies wholly before or after <paramref name="other"/> are skipped a level at a time, so the walk visits
    /// only the occurrences near it.</summary>
    public bool Overlaps(StorageExtent other)
    {
        if (!ReferenceEquals(First.Area, other.Area)) return false;
        // reach[k]: how far past an occurrence's start of levels k.. the item's last byte can lie.
        var reach = new long[Levels.Count + 1];
        reach[Levels.Count] = First.Length;
        for (int k = Levels.Count - 1; k >= 0; k--)
            reach[k] = reach[k + 1] + (long)(Levels[k].Count - 1) * Levels[k].Stride;
        long otherEnd = (long)other.Start + other.Length;
        return Any(0, First.Start);

        bool Any(int level, long start)
        {
            if (start + reach[level] <= other.Start || start >= otherEnd) return false;
            if (level == Levels.Count) return true;   // one occurrence, and it overlaps
            var (stride, count) = Levels[level];
            for (int i = 0; i < count; i++)
            {
                long s = RecordLayout.Plus(start, RecordLayout.Product(i, stride));
                if (s >= otherEnd) break;
                if (Any(level + 1, s)) return true;
            }
            return false;
        }
    }
}

/// <summary>One run-time test of <see cref="StorageExtent.WithinAtRunTime"/>: two positions select the same occurrence
/// (<see cref="Equal"/>), or a window's offset, in bytes or in bits, lies in another window (<see cref="Within"/>).</summary>
public closed record PositionTest
{
    /// <summary>The reference's position at one occurrence level equals the operand's.</summary>
    public sealed record Equal(Position Reference, Position Operand) : PositionTest;

    /// <summary>The reference window's <paramref name="Offset"/> lies in the operand's window: at or after <paramref name="Start"/> and
    /// before <paramref name="Start"/> plus <paramref name="Width"/>.</summary>
    public sealed record Within(Position Offset, Position Start, int Width) : PositionTest;
}
