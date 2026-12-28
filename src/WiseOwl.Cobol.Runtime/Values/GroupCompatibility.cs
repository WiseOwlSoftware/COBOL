// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>The kind of one positional atom of a group's ISO §2023:8.5.1.12 layout.</summary>
[GeneratedCodeCallable]
public enum GroupAtomKind
{
    /// <summary>An elementary item that is neither a table nor dynamic-length: plain material.</summary>
    Fixed,
    /// <summary>A dynamic-length elementary item (§2023:8.5.1.10): zero bytes for position purposes (§2023:8.5.1.12.3).</summary>
    DynamicLength,
    /// <summary>A table with a fixed number of occurrences.</summary>
    Table,
    /// <summary>An OCCURS DEPENDING table, at its maximum length (§2023:14.8.2.2: "the maximum length is used").</summary>
    OdoTable,
    /// <summary>A dynamic-capacity table (§2023:8.5.1.9): one element long for position purposes (§2023:8.5.1.12.3).</summary>
    DynamicTable,
}

/// <summary>One positional atom of a group's §2023:8.5.1.12 layout: the group flattened left to right (REDEFINES subtrees
/// dropped, scalar subordinate groups flattened, a table kept whole), as the compiler's
/// <c>VariableLengthCompatibility</c> builds it from the data description and the generated code carries it across a
/// universal dispatch (<see cref="ActivationDescription.Atoms"/>).</summary>
/// <param name="Kind">Which of the §2023:8.5.1.12 roles the atom plays.</param>
/// <param name="Bytes">Its contribution to the relative byte position under §2023:8.5.1.12.3's conventions (a dynamic-length
/// item zero, a dynamic-capacity table one element), the quantity §2023:8.5.1.12.2's correspondence is stated in.</param>
/// <param name="Chars">Its contribution in character positions, the carrier's geometry (<see cref="CobolVarGroup"/>), where
/// a national character is two bytes.</param>
/// <param name="ElementBytes">A table's one-occurrence byte length under §2023:8.5.1.12.3's collapse conventions; zero
/// otherwise. §2023:8.5.1.12.3 sentence 2 compares it directly only for an elementary element: a group element's length for
/// the pair is measured by the walk over <paramref name="Element"/>.</param>
/// <param name="ElementChars">A table's one-occurrence character length; zero otherwise.</param>
/// <param name="Element">A table's element atoms when the element is a GROUP (§2023:8.5.1.12.3's "their elements are
/// compatible" recurses into them); null for an elementary element and for every non-table atom.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record GroupAtom(GroupAtomKind Kind, int Bytes, int Chars, int ElementBytes = 0, int ElementChars = 0,
    GroupAtom[]? Element = null)
{
    /// <summary>A table of any kind.</summary>
    public bool IsTable => Kind is GroupAtomKind.Table or GroupAtomKind.OdoTable or GroupAtomKind.DynamicTable;

    /// <summary>A variable-length data item (§2023:8.5.1.11.1): a component of the <see cref="CobolVarGroup"/> carrier;
    /// every other atom's characters lie in the carrier's fixed run.</summary>
    public bool IsComponent => Kind is GroupAtomKind.DynamicLength or GroupAtomKind.DynamicTable;

    /// <summary>The occurrence count of a table that <see cref="HoldsVariableElements"/> (an OCCURS DEPENDING one its
    /// maximum) or that is <see cref="Packed"/>; zero for every other atom. It is stated because the lengths cannot give it: an element of
    /// dynamic-length items alone is zero bytes long, and packed occurrences share bytes.</summary>
    [GeneratedCodeCallable]
    public int Occurs { get; init; }

    /// <summary>The bits of one occurrence of a table of bit items when they do not fill <see cref="ElementBytes"/> bytes; zero for every other
    /// atom.</summary>
    [GeneratedCodeCallable]
    public int ElementBits { get; init; }

    /// <summary>A table whose occurrences follow each other bit by bit (§2023:8.5.1.6.3), so that they share bytes. One element is still
    /// <see cref="ElementBytes"/> bytes long for §2023:8.5.1.12.3 (§2023:15.14.4 RV4 rounds a length in bits up to a whole byte), and a dynamic-capacity
    /// table holds each of its own in that many. The conversion and the comparison read the table as such occurrences
    /// (<see cref="VarGroupGeometry.Content"/>).</summary>
    public bool Packed => ElementBits != 0 && Occurs != 0;

    /// <summary>The atom is one national item, a table of national elements or a dynamic-length national item, so each of its positions is two
    /// storage characters and the space of a position is the national space (§2023:8.1.2: "a single national coded character value used … for
    /// space filling of national data items"), never the character 0x20 twice, which is U+2020 (<see cref="VarGroupGeometry.SpaceFill"/>).</summary>
    [GeneratedCodeCallable]
    public bool National { get; init; }

    /// <summary>A table with a fixed number of occurrences, or an OCCURS DEPENDING one, whose element is a variable-length
    /// group. It is a table where the other group has a dynamic-capacity table at its position (§2023:8.5.1.12.2 sentence
    /// 2, §2023:8.5.1.12.3 sentence 3: "treated as though it were a dynamic-capacity table"); opposite anything else its
    /// occurrences' items are the group's own items, each at its own relative byte position, and the walk takes them one by
    /// one (<see cref="GroupCompatibility.Pair"/>). Its fixed characters lie in the carrier's fixed run and its components
    /// among the carrier's, occurrence after occurrence.</summary>
    public bool HoldsVariableElements =>
        Kind is GroupAtomKind.Table or GroupAtomKind.OdoTable && Element is { } e && GroupCompatibility.HasComponent(e);
}

/// <summary>Why two groups are not compatible (§2023:8.5.1.12.1 rules 1-3): the facts a diagnostic names; the compiler
/// renders them with item names, the run time with positions.</summary>
public enum GroupMismatchKind
{
    /// <summary>A dynamic-length item with no dynamic-length item at its relative byte position in the other group
    /// (§2023:8.5.1.12.1 GR3 / §2023:8.5.1.12.2).</summary>
    DynamicLengthUnpaired,
    /// <summary>A dynamic-capacity table opposite an atom that starts at its position but is not a table (§2023:8.5.1.12.1
    /// rule 1 / §2023:8.5.1.12.2).</summary>
    DynamicTableOppositeNonTable,
    /// <summary>A dynamic-capacity table at a position the other group has no atom starting at (§2023:8.5.1.12.1 GR1 /
    /// §2023:8.5.1.12.2).</summary>
    DynamicTableUnpaired,
    /// <summary>Two corresponding tables whose element byte lengths, as the pair measures them, differ (§2023:8.5.1.12.3
    /// sentence 2; <see cref="GroupMismatch.FirstLength"/> and <see cref="GroupMismatch.SecondLength"/>).</summary>
    ElementBytesDiffer,
    /// <summary>Two corresponding tables whose elements are not compatible (§2023:8.5.1.12.3 sentence 2): the reason is
    /// <see cref="GroupMismatch.Inner"/>.</summary>
    ElementsIncompatible,
    /// <summary>The inner reason of <see cref="ElementsIncompatible"/> when one element is elementary and the other a
    /// group.</summary>
    ElementShapeDiffers,
    /// <summary>A dynamic-length item beyond the shorter group's last byte (§2023:8.5.1.12.2's last sentence grants the
    /// space-filled latitude to tables only).</summary>
    DynamicLengthBeyondEnd,
}

/// <summary>The reason two groups are not compatible.</summary>
/// <param name="Kind">The rule that failed.</param>
/// <param name="OnFirst">True when <paramref name="Atom"/> is one of the first group's atoms.</param>
/// <param name="Atom">The atom the reason is about (for a table pair, the first group's table); null for
/// <see cref="GroupMismatchKind.ElementShapeDiffers"/>, whose tables the outer reason names.</param>
/// <param name="OtherAtom">The other group's atom of a table pair; null otherwise.</param>
/// <param name="Position">The relative byte position the reason is stated at.</param>
/// <param name="Inner">For <see cref="GroupMismatchKind.ElementsIncompatible"/>, the elements' reason.</param>
/// <param name="FirstLength">For <see cref="GroupMismatchKind.ElementBytesDiffer"/>, the first table's element byte
/// length as the pair measures it (§2023:8.5.1.12.3, not its one-occurrence atom when the element holds a dynamic-capacity
/// table); zero otherwise.</param>
/// <param name="SecondLength">The other table's element byte length, likewise.</param>
public sealed record GroupMismatch(GroupMismatchKind Kind, bool OnFirst, GroupAtom? Atom, GroupAtom? OtherAtom, long Position,
    GroupMismatch? Inner = null, long FirstLength = 0, long SecondLength = 0);

/// <summary>Two compatible groups in the form the pair takes them, and their correspondence. Whether a fixed table of
/// variable-length elements is one table or its occurrences' items is a fact of the pair
/// (<see cref="GroupAtom.HoldsVariableElements"/>), so the atoms the correspondence is stated over are the pair's:
/// each group's own atoms with every such table that has no dynamic-capacity table opposite it replaced by its
/// occurrences' atoms.</summary>
/// <param name="First">The first group's atoms in the pair's form (its own array when nothing was replaced).</param>
/// <param name="Second">The second group's, likewise.</param>
/// <param name="Pairs">Every corresponding pair, dynamic-length items and tables, as indices of
/// <paramref name="First"/> and <paramref name="Second"/>, left to right.</param>
public sealed record GroupPair(GroupAtom[] First, GroupAtom[] Second, List<(int First, int Second)> Pairs);

/// <summary>A dynamic-capacity table of one of two compatible groups that corresponds to no variable-length data item of the
/// other (<see cref="GroupCompatibility.UnpairedTable"/>).</summary>
/// <param name="OnFirst">True when the table is the first group's.</param>
/// <param name="Position">Its relative byte position in its group (in its element, for a table of a table's element).</param>
internal readonly record struct UnpairedDynamicTable(bool OnFirst, long Position);

/// <summary>The per-side character tally the walk accumulates: the pair-relative character lengths of two
/// groups (<c>ArgumentConformance.ReferenceGroupViolation</c>).</summary>
public sealed class GroupCharTally
{
    /// <summary>The first group's pair-relative character length.</summary>
    public long First;
    /// <summary>The second group's pair-relative character length.</summary>
    public long Second;
}

/// <summary>
/// The one ISO §2023:8.5.1.12 variable-length-group compatibility walk, over two groups' atom
/// layouts. The compiler asks it with the atoms it builds from two data descriptions (every bind-time §2023:14.8.2.2 /
/// §2023:14.8.3.2 / §2023:14.9.25.3 SR9 / relation-condition question, through <c>VariableLengthCompatibility</c>); the run
/// time asks it with the atoms two independently compiled descriptions carry across a universal dispatch
/// (<see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>, <see cref="ActivationSignature"/>) and to reshape one group's carrier into the other's
/// (<see cref="VarGroupConversion.Reshape"/>). One walk, so the two phases cannot disagree about which pair is compatible.
/// <para>The three rules are one positional walk because they are three statements about the same left-to-right byte
/// accounting:</para>
/// <list type="number">
/// <item>§2023:8.5.1.12.1 GR1 + §2023:8.5.1.12.2 sentence 2, for each dynamic-capacity table in either group there is a
/// corresponding table in the other: "Two tables correspond if at least one of them is a dynamic-capacity table and they
/// occupy the same relative byte positions within their groups".</item>
/// <item>§2023:8.5.1.12.1 GR2 + §2023:8.5.1.12.3 sentence 2, "Two corresponding tables match when the byte length of their
/// elements is equal and their elements are compatible" (the element compatibility recurses here).</item>
/// <item>§2023:8.5.1.12.1 GR3 + §2023:8.5.1.12.2 sentence 1, "Two dynamic-length elementary items correspond if they start at
/// the same relative byte positions within their groups"; §2023:8.5.1.12.3 sentence 1 then makes them match "regardless of
/// their definitions".</item>
/// </list>
/// <para>The atoms carry §2023:8.5.1.12.3's two collapse conventions already (<see cref="GroupAtom.Bytes"/>); the one the walk
/// applies itself is sentence 3, "If one of the corresponding tables is not a dynamic-capacity table, that table is
/// treated as though it were a dynamic-capacity table" and the dynamic one is "considered to be the same length as the
/// corresponding table", a fact about a pair, which no atom can hold. Fixed material between the variable-length items
/// may differ in shape and, after the last one, in length: the standard constrains the positions of the variable-length
/// items only.</para>
/// </summary>
public static class GroupCompatibility
{
    /// <summary>Null when <paramref name="a"/> and <paramref name="b"/> are compatible per §2023:8.5.1.12, else the reason.
    /// <paramref name="tally"/>, when not null, receives the pair-relative character lengths.</summary>
    /// <param name="a">The description of the first group's elements.</param>
    /// <param name="b">The description of the second group's elements.</param>
    /// <param name="tally">Receives the character lengths of the two groups as the pair is compared, or null when they are
    /// not wanted.</param>
    public static GroupMismatch? Walk(GroupAtom[] a, GroupAtom[] b, GroupCharTally? tally = null) =>
        Walk(new Side(a), new Side(b), null, tally, out _, out _);

    /// <summary>The correspondence of <paramref name="a"/> and <paramref name="b"/>, in the form the pair takes them; null,
    /// with <paramref name="why"/> the reason, when they are not compatible per §2023:8.5.1.12.</summary>
    /// <param name="a">The description of the first group's elements.</param>
    /// <param name="b">The description of the second group's elements.</param>
    /// <param name="why">The reason the groups are not compatible, or null when they are.</param>
    public static GroupPair? Pair(GroupAtom[] a, GroupAtom[] b, out GroupMismatch? why)
    {
        var (first, second) = (new Side(a), new Side(b));
        var pairs = new List<(int, int)>();
        why = Walk(first, second, pairs, null, out _, out _);
        return why is null ? new GroupPair(first.Taken(), second.Taken(), pairs) : null;
    }

    /// <summary><paramref name="atoms"/> with every fixed table of variable-length elements replaced by its occurrences'
    /// atoms, at every level: the group's items as they lie, with no other group to correspond with.</summary>
    private static GroupAtom[] Flat(GroupAtom[] atoms)
    {
        var side = new Side(atoms);
        while (!side.AtEnd)
            if (side.Current.HoldsVariableElements) side.Unroll();
            else side.Take();
        return side.Taken();
    }

    /// <summary>One group's atoms as the walk reads them, left to right, and the atoms it has taken: a fixed table of
    /// variable-length elements is taken whole (<see cref="Take"/>) or opened into its occurrences' atoms
    /// (<see cref="Unroll"/>).</summary>
    private sealed class Side
    {
        private readonly GroupAtom[] _own;

        public Side(GroupAtom[] atoms) => _own = _atoms = atoms;

        /// <summary>The opened tables around the position, innermost last: the atoms read next, the index of the next one,
        /// and how many more times they are read.</summary>
        private readonly Stack<(GroupAtom[] Atoms, int Next, int Left)> _outer = new();
        private GroupAtom[] _atoms;
        private int _next;
        private int _left = 1;

        /// <summary>The atoms taken, or null while they are the group's own first ones.</summary>
        private List<GroupAtom>? _taken;
        private int _count;

        /// <summary>The index the current atom takes in <see cref="Taken"/>.</summary>
        public int Index => _count;

        public bool AtEnd => _next >= _atoms.Length;

        public GroupAtom Current => _atoms[_next];

        public void Take()
        {
            _taken?.Add(Current);
            _count++;
            _next++;
            Settle();
        }

        /// <summary>Replace the current atom, a table, by its occurrences' atoms.</summary>
        public void Unroll()
        {
            var table = Current;
            _taken ??= [.. _own.AsSpan(0, _count)];
            _next++;
            _outer.Push((_atoms, _next, _left));
            (_atoms, _next, _left) = (table.Element!, 0, table.Occurs);
            Settle();
        }

        /// <summary>Move on from the end of an opened table's element: to its next occurrence, or past the table.</summary>
        private void Settle()
        {
            while (_next >= _atoms.Length)
                if (--_left > 0) _next = 0;
                else if (_outer.Count == 0) return;
                else (_atoms, _next, _left) = _outer.Pop();
        }

        /// <summary>The atoms taken, once the walk has reached the end: the group's own array when no table was opened.</summary>
        public GroupAtom[] Taken() => _taken is null ? _own : [.. _taken];
    }

    /// <summary>The walk itself. <paramref name="lengthA"/> / <paramref name="lengthB"/> receive the two groups'
    /// pair-relative byte lengths, each group's length under §2023:8.5.1.12.3's conventions as they apply to this pair
    /// (sentences 3 and 4 decide a corresponding table's length from the pair, not from either table alone), and are
    /// meaningful only when the walk returns null. They are what §2023:8.5.1.12.3 sentence 2's "the byte length of their
    /// elements" means for two group elements (<see cref="Elements"/>).</summary>
    private static GroupMismatch? Walk(Side a, Side b, List<(int First, int Second)>? pairs,
        GroupCharTally? tally, out long lengthA, out long lengthB)
    {
        long pa = 0, pb = 0;
        lengthA = lengthB = 0;
        // The reason a fixed table of variable-length elements did not match the dynamic-capacity table at its position. Its
        // occurrences' items may still correspond one by one (a dynamic-capacity table that starts its element is a table
        // at that position too), so the walk goes on over them; when that fails as well, the tables are what differs.
        GroupMismatch? tables = null;
        while (!a.AtEnd || !b.AtEnd)
        {
            if (a.AtEnd)
            {
                lengthA = pa;
                var beyond = Tail(b, pb, pa, tally, first: false, out lengthB);
                return beyond is null ? null : tables ?? beyond;
            }
            if (b.AtEnd)
            {
                lengthB = pb;
                var beyond = Tail(a, pa, pb, tally, first: true, out lengthA);
                return beyond is null ? null : tables ?? beyond;
            }
            var x = a.Current;
            var y = b.Current;
            // The two sides are walked to the same relative byte position before any correspondence is decided:
            // §2023:8.5.1.12.2 states both correspondences as "the same relative byte positions within their groups".
            if (pa < pb)
            {
                if (x.HoldsVariableElements) { a.Unroll(); continue; }
                if (tally is not null) tally.First += x.Chars;
                if (Skip(a, ref pa, first: true) is { } e) return tables ?? e;
                continue;
            }
            if (pb < pa)
            {
                if (y.HoldsVariableElements) { b.Unroll(); continue; }
                if (tally is not null) tally.Second += y.Chars;
                if (Skip(b, ref pb, first: false) is { } e) return tables ?? e;
                continue;
            }

            // A fixed table of variable-length elements corresponds, as a table, to a dynamic-capacity table only.
            bool xDyn = x.Kind is GroupAtomKind.DynamicTable, yDyn = y.Kind is GroupAtomKind.DynamicTable;
            if (x.HoldsVariableElements && !yDyn)
            {
                // Two such tables: the one whose element starts with a dynamic-capacity table is opened first, because that
                // table and the other one start at the same position and may be the pair.
                (y.HoldsVariableElements && StartsWithDynamicTable(y) && !StartsWithDynamicTable(x) ? b : a).Unroll();
                continue;
            }
            if (y.HoldsVariableElements && !xDyn) { b.Unroll(); continue; }
            // Rule 3: dynamic-length items correspond by position and then always match.
            if (x.Kind is GroupAtomKind.DynamicLength || y.Kind is GroupAtomKind.DynamicLength)
            {
                if (x.Kind != y.Kind)
                {
                    bool loneFirst = x.Kind is GroupAtomKind.DynamicLength;
                    return tables ?? new GroupMismatch(GroupMismatchKind.DynamicLengthUnpaired, loneFirst,
                        loneFirst ? x : y, null, pa);
                }
                pairs?.Add((a.Index, b.Index));
                a.Take(); b.Take();
                continue;
            }
            // Rules 1 and 2 (§2023:8.5.1.12.2 sentence 2 + §2023:8.5.1.12.3 sentences 2-4).
            if (xDyn || yDyn)
            {
                if (!x.IsTable || !y.IsTable)
                    return tables ?? new GroupMismatch(GroupMismatchKind.DynamicTableOppositeNonTable, xDyn, xDyn ? x : y, null, pa);
                // §2023:8.5.1.12.3 sentence 2: "Two corresponding tables match when the byte length of their elements is
                // equal and their elements are compatible". The element lengths compared are the ones the element walk
                // measures for the pair: an element holding a dynamic-capacity table has no static
                // length for this purpose, because sentence 3 makes that table "the same length as the corresponding
                // table", so a dynamic table's element holding `OCCURS DYNAMIC` matches one holding `OCCURS 2` when
                // the rest agrees, although their one-element atoms are 1 and 2 bytes.
                var elementChars = tally is null ? null : new GroupCharTally();
                var inner = Elements(x, y, elementChars, out long ex, out long ey);
                var differ = inner is null or { Kind: GroupMismatchKind.ElementShapeDiffers } && ex != ey
                        ? new GroupMismatch(GroupMismatchKind.ElementBytesDiffer, true, x, y, pa, FirstLength: ex, SecondLength: ey)
                    : inner is not null ? new GroupMismatch(GroupMismatchKind.ElementsIncompatible, true, x, y, pa, inner)
                    : null;
                if (differ is not null)
                {
                    if (!x.HoldsVariableElements && !y.HoldsVariableElements) return tables ?? differ;
                    tables ??= differ;
                    (x.HoldsVariableElements ? a : b).Unroll();
                    continue;
                }
                // §2023:8.5.1.12.3 sentence 3: when only one of the pair is a dynamic-capacity table, the dynamic one "is
                // considered to be the same length as the corresponding table"; when both are, sentence 4 makes each
                // "the length of a single element of that table", the element length the pair just measured.
                bool both = xDyn && yDyn;
                pa += both ? ex : xDyn ? FixedTable(y, y.Bytes, ey) : FixedTable(x, x.Bytes, ex);
                pb = pa;
                if (tally is not null)
                {
                    // The same two sentences in character positions.
                    long chars = both ? 0 : xDyn ? FixedTable(y, y.Chars, elementChars!.Second) : FixedTable(x, x.Chars, elementChars!.First);
                    tally.First += both ? elementChars!.First : chars;
                    tally.Second += both ? elementChars!.Second : chars;
                }
                pairs?.Add((a.Index, b.Index));
                a.Take(); b.Take();
                continue;
            }
            // Plain material on both sides: consume one atom and let the position compare above re-align.
            if (tally is not null) tally.First += x.Chars;
            pa += x.Bytes; a.Take();
        }
        (lengthA, lengthB) = (pa, pb);
        return null;

        // A fixed table's length for the pair: its own, or, when its elements are variable-length groups, its occurrences at
        // the element length the pair measured (a dynamic-capacity table in the element is as long as the one opposite it).
        static long FixedTable(GroupAtom table, long own, long element) =>
            table.HoldsVariableElements ? table.Occurs * element : own;

        static bool StartsWithDynamicTable(GroupAtom table)
        {
            var at = table.Element![0];
            while (at.HoldsVariableElements) at = at.Element![0];
            return at.Kind is GroupAtomKind.DynamicTable;
        }
    }

    /// <summary>The second conjunct of the interface rule (ISO §2023:9.3.8.2.3, §2014:9.3.8.1.2): "Variable-length groups conform if they
    /// are compatible groups, and all variable-length data items correspond to variable-length data items". Compatibility alone
    /// lets a dynamic-capacity table correspond to a table that is none (§2023:8.5.1.12.3 sentence 3) or, beyond the shorter group's
    /// last character, to "a space-filled fixed-length table" (§2023:8.5.1.12.2); neither of those is a variable-length data item
    /// (§2023:8.5.1.11.1), whatever its elements are: a fixed or OCCURS DEPENDING table of variable-length elements holds
    /// variable-length items and is none. A dynamic-length item corresponds to nothing but another one, so only a dynamic-capacity table can fail
    /// here. It is asked of two groups the walk found compatible, a corresponding table's elements included. Null when every
    /// variable-length item has its counterpart, else the first table that has none.</summary>
    internal static UnpairedDynamicTable? UnpairedTable(GroupAtom[] a, GroupAtom[] b)
    {
        if (Pair(a, b, out var why) is not { } pair)
            throw new InvalidOperationException($"internal error: groups that are not compatible ({why!.Kind}) were asked for an unpaired table");
        var (first, second, pairs) = pair;
        foreach (var (i, j) in pairs)
        {
            var (x, y) = (first[i], second[j]);
            if (x.IsComponent != y.IsComponent)
                return new UnpairedDynamicTable(x.IsComponent, x.IsComponent ? Position(first, i) : Position(second, j));
            if (x.Element is { } ex && y.Element is { } ey && UnpairedTable(ex, ey) is { } inner) return inner;
        }
        return Beyond(first, pairs.Select(p => p.First), onFirst: true) ?? Beyond(second, pairs.Select(p => p.Second), onFirst: false);

        // every pair before the unpaired table is of two variable-length items, so its own atoms give the table's position
        static long Position(GroupAtom[] atoms, int at) => atoms.Take(at).Sum(x => (long)x.Bytes);
        static UnpairedDynamicTable? Beyond(GroupAtom[] atoms, IEnumerable<int> paired, bool onFirst)
        {
            var seen = paired.ToHashSet();
            for (int i = 0; i < atoms.Length; i++)
                if (atoms[i].IsComponent && !seen.Contains(i)) return new UnpairedDynamicTable(onFirst, Position(atoms, i));
            return null;
        }
    }

    /// <summary>Walk the lagging side forward over material the other side has already passed. A variable-length item
    /// found here sits at a byte position the other group has no counterpart at, so it fails rules 1/3.</summary>
    private static GroupMismatch? Skip(Side side, ref long p, bool first)
    {
        var at = side.Current;
        if (at.Kind is GroupAtomKind.DynamicLength)
            return new GroupMismatch(GroupMismatchKind.DynamicLengthUnpaired, first, at, null, p);
        if (at.Kind is GroupAtomKind.DynamicTable)
            return new GroupMismatch(GroupMismatchKind.DynamicTableUnpaired, first, at, null, p);
        p += at.Bytes;
        side.Take();
        return null;
    }

    /// <summary>The remaining atoms of the longer group, from relative byte position <paramref name="p"/>, once the
    /// other group's atoms are spent at <paramref name="shorter"/> bytes. An atom that still starts inside the shorter
    /// group (<c>p &lt; shorter</c>: the shorter group's last atom covers it) is opposite material that started
    /// earlier, exactly as in <see cref="Skip"/>, so a variable-length item there fails rule 1 or 3. Past the shorter
    /// group's last byte §2023:8.5.1.12.2's last sentence grants exactly one latitude (a dynamic-capacity table there "is
    /// treated as if it corresponds to a space-filled fixed-length table") and grants it to tables only: a trailing
    /// dynamic-length item still needs a real counterpart (rule 3), so it fails. <paramref name="length"/> receives
    /// the longer group's byte length.</summary>
    private static GroupMismatch? Tail(Side side, long p, long shorter, GroupCharTally? tally,
        bool first, out long length)
    {
        length = 0;
        while (!side.AtEnd)
        {
            var at = side.Current;
            if (at.HoldsVariableElements) { side.Unroll(); continue; }
            if (tally is not null)
            {
                if (first) tally.First += at.Chars;
                else tally.Second += at.Chars;
            }
            if (p < shorter && at.IsComponent)
                return new GroupMismatch(at.Kind is GroupAtomKind.DynamicLength ? GroupMismatchKind.DynamicLengthUnpaired
                    : GroupMismatchKind.DynamicTableUnpaired, first, at, null, p);
            if (at.Kind is GroupAtomKind.DynamicLength)
                return new GroupMismatch(GroupMismatchKind.DynamicLengthBeyondEnd, first, at, null, p);
            p += at.Bytes;
            side.Take();
        }
        length = p;
        return null;
    }

    /// <summary>§2023:8.5.1.12.3 sentence 2 for a pair of corresponding tables: whether "their elements are compatible", and
    /// (<paramref name="xBytes"/> / <paramref name="yBytes"/>) "the byte length of their elements" the caller compares.
    /// A group element recurses into the same relation, which measures the two elements' lengths for the pair; an
    /// elementary element has no atoms of its own and is its one-occurrence length. <paramref name="chars"/>, when not
    /// null, receives the elements' pair-relative character lengths.</summary>
    private static GroupMismatch? Elements(GroupAtom x, GroupAtom y, GroupCharTally? chars, out long xBytes,
        out long yBytes)
    {
        if (x.Element is { } ex && y.Element is { } ey) return Walk(new Side(ex), new Side(ey), null, chars, out xBytes, out yBytes);
        (xBytes, yBytes) = (x.ElementBytes, y.ElementBytes);
        if (chars is not null)
        {
            chars.First += x.ElementChars;
            chars.Second += y.ElementChars;
        }
        return (x.Element is null) != (y.Element is null)
            ? new GroupMismatch(GroupMismatchKind.ElementShapeDiffers, x.Element is null, null, null, 0)
            : null;
    }

    /// <summary>The group's §2023:8.5.1.12 layout as the carrier reads it, flat <c>(kind, chars, elementChars)</c>
    /// triples in character positions, the kinds being <see cref="GroupLayoutKind"/>'s:
    /// consecutive fixed material merged into one run, a fixed table its whole width, an OCCURS DEPENDING table
    /// its maximum, a dynamic-capacity table one element, a dynamic-length item nothing, and a fixed table of variable-length
    /// elements its occurrences' items. Derived from the atoms, so the layout and the compatibility walk read one
    /// description of the group.</summary>
    /// <param name="atoms">The description of the group's elements.</param>
    public static int[] Layout(GroupAtom[] atoms)
    {
        var outp = new List<int>(atoms.Length * 3);
        int run = 0;
        foreach (var a in Flat(atoms))
        {
            if (a.Kind is GroupAtomKind.Fixed)
            {
                run += a.Chars;
                continue;
            }
            if (run != 0) outp.AddRange([(int)GroupLayoutKind.Fixed, run, 0]);
            run = 0;
            outp.AddRange(a.Kind switch
            {
                GroupAtomKind.DynamicLength => [(int)GroupLayoutKind.DynamicLength, 0, 0],
                GroupAtomKind.DynamicTable => [(int)GroupLayoutKind.DynamicTable, a.Chars, a.ElementChars],
                GroupAtomKind.OdoTable => [(int)GroupLayoutKind.OdoTable, a.Chars, a.ElementChars],
                _ => [(int)GroupLayoutKind.Table, a.Chars, a.ElementChars],
            });
        }
        if (run != 0) outp.AddRange([(int)GroupLayoutKind.Fixed, run, 0]);
        return [.. outp];
    }

    /// <summary>How a layout reads in a message: each <see cref="Layout"/> triple as its character count, with
    /// <c>D</c> for a dynamic-length item, <c>T</c> plus the element's characters for a dynamic-capacity table, and an
    /// <c>OCCURS</c> / <c>ODO</c> suffix on a fixed / occurs-depending table.</summary>
    /// <param name="atoms">The description of the group's elements.</param>
    public static string Describe(GroupAtom[] atoms)
    {
        int[] l = Layout(atoms);
        var parts = new List<string>(l.Length / 3);
        for (int k = 0; k < l.Length; k += 3)
            parts.Add((GroupLayoutKind)l[k] switch
            {
                GroupLayoutKind.DynamicLength => "D",
                GroupLayoutKind.DynamicTable => $"T{l[k + 2]}",
                GroupLayoutKind.Table => $"{l[k + 1]} OCCURS",
                GroupLayoutKind.OdoTable => $"{l[k + 1]} ODO",
                _ => $"{l[k + 1]}",
            });
        return string.Join(",", parts);
    }

    /// <summary>The atoms of a group that states no layout of its own, one run of plain material of
    /// <paramref name="positions"/> character positions (a group whose description carries no atoms: one with a USAGE
    /// BIT leaf, whose shared-byte runs make a character position non-positional, §2023:8.5.1.6.3).</summary>
    /// <param name="positions">The size of the group in character positions.</param>
    public static GroupAtom[] FixedRun(int positions) =>
        s_fixedRuns.GetOrAdd(positions, static n => [new GroupAtom(GroupAtomKind.Fixed, n, n)]);

    /// <summary>One array per width, for performance: the memoized pair plans and geometries
    /// (<c>VarGroupGeometry.Correspondence</c>, <c>VarGroupGeometry.Of</c>) are keyed by the atom array's reference, so a fresh
    /// <see cref="FixedRun"/> array on every call would miss both caches and add an entry each time. The keys here
    /// are the distinct widths of the fixed groups a program describes (a group's image length is a property of its
    /// description), so the set is as small as the program text; the arrays are never mutated.</summary>
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, GroupAtom[]> s_fixedRuns = new();

    /// <summary>True when a description with atoms <paramref name="formal"/> can be laid over storage described by
    /// <paramref name="area"/>: the formal's <see cref="Layout"/> is the area's, or a prefix of it whose
    /// last fixed run may be shorter (every component, every table and every fixed run before it at the same character
    /// position and of the same kind and extent) and every pair of tables has elements of the same storage, recursively
    /// (an elementary element is the one fixed run of its characters). That is the condition under which each component
    /// of the formal is the area's component at the same ordinal, so §2023:14.2.3 GR8's "the formal parameter occupies the same
    /// storage area as the argument" holds per component; a shorter formal simply describes fewer of the positions. Unlike
    /// <see cref="SameShape"/> it ignores how fixed material is divided into elementary items: storage, not description.</summary>
    /// <param name="formal">The description of the elements of the group to be laid over the storage.</param>
    /// <param name="area">The description of the elements the storage holds.</param>
    public static bool LaysOver(GroupAtom[] formal, GroupAtom[] area) => Overlays(formal, area, prefix: true);

    /// <summary>True when the two descriptions divide a storage area into the same positions and components: one can be laid over the other, whole.</summary>
    internal static bool SameStorage(GroupAtom[] a, GroupAtom[] b) => ReferenceEquals(a, b) || Overlays(a, b, prefix: false);

    private static bool Overlays(GroupAtom[] formal, GroupAtom[] area, bool prefix)
    {
        var (f, a) = (Storage(formal), Storage(area));
        if (prefix ? f.Count > a.Count : f.Count != a.Count) return false;
        for (int k = 0; k < f.Count; k++)
        {
            var (x, y) = (f[k], a[k]);
            bool shorterTail = prefix && k == f.Count - 1 && x.Kind is GroupAtomKind.Fixed && x.Chars <= y.Chars;
            if (x.Kind != y.Kind || x.Chars != y.Chars && !shorterTail) return false;
            if (x.Kind is GroupAtomKind.DynamicTable
                && !Overlays(VarGroupGeometry.ElementShape(x), VarGroupGeometry.ElementShape(y), prefix: false)) return false;
        }
        return true;
    }

    /// <summary>What a group's storage is made of: runs of character positions, and the components between them. A table with no component in its
    /// elements is so many positions, whatever its elements are (§2023:14.2.3 GR8 speaks of the storage area, not of its division into items).</summary>
    private static List<GroupAtom> Storage(GroupAtom[] atoms)
    {
        var parts = new List<GroupAtom>();
        foreach (var at in Flat(atoms))
            if (at.IsComponent) parts.Add(at);
            else if (parts.Count > 0 && parts[^1].Kind is GroupAtomKind.Fixed) parts[^1] = new GroupAtom(GroupAtomKind.Fixed, 0, parts[^1].Chars + at.Chars);
            else if (at.Chars > 0) parts.Add(new GroupAtom(GroupAtomKind.Fixed, 0, at.Chars));
        return parts;
    }

    /// <summary>True when <paramref name="atoms"/> hold a variable-length component: a dynamic-length item or a
    /// dynamic-capacity table, at any depth (§2023:8.5.1.12.1's definition of a variable-length group).</summary>
    /// <param name="atoms">The description of the group's elements.</param>
    public static bool HasComponent(GroupAtom[] atoms) =>
        atoms.Any(x => x.IsComponent || x.Element is { } e && HasComponent(e));

    /// <summary>A carrier of shape <paramref name="from"/> is the carrier of shape <paramref name="to"/> as it stands: one shape, and a receiver whose
    /// every created or space-filled element takes the space its receiving store knows of (<see cref="VarGroupGeometry.Blanks"/>).</summary>
    /// <param name="from">The description of the group the carrier was made for.</param>
    /// <param name="to">The description of the group that receives it.</param>
    [GeneratedCodeCallable]
    public static bool CarriedAlike(GroupAtom[] from, GroupAtom[] to) => SameShape(from, to) && VarGroupGeometry.Of(to).Blanks is null;

    /// <summary>True when the two layouts are the same atom for atom (element atoms included): a pair whose carriers
    /// need no reshaping (<see cref="VarGroupConversion.Reshape"/>).</summary>
    /// <param name="a">The description of the first group's elements.</param>
    /// <param name="b">The description of the second group's elements.</param>
    public static bool SameShape(GroupAtom[] a, GroupAtom[] b)
    {
        if (ReferenceEquals(a, b)) return true;   // the compiler states each distinct array once
        if (a.Length != b.Length) return false;
        for (int i = 0; i < a.Length; i++)
        {
            var (x, y) = (a[i], b[i]);
            if (x.Kind != y.Kind || x.Bytes != y.Bytes || x.Chars != y.Chars || x.ElementBytes != y.ElementBytes
                || x.ElementChars != y.ElementChars || x.Occurs != y.Occurs || x.ElementBits != y.ElementBits || (x.Element is null) != (y.Element is null)
                || (x.Element is { } ex && !SameShape(ex, y.Element!)))
                return false;
        }
        return true;
    }
}
