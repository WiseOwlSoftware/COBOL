// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Collation.Cldr;

/// <summary>The weight lines of the CLDR tailoring builder (kb/Work PB6424): each level's ordered distinct weights, the
/// slots rules insert after them, the numbering that turns slots into weights, and the base table's roots the lines
/// are built on.</summary>
public static partial class CldrTailoringBuilder
{
    // =========================================================================================================
    // The weight lines and slots
    // =========================================================================================================

    /// <summary>One inserted or root position on a weight line.</summary>
    private sealed class Slot
    {
        public required Line Line { get; init; }
        /// <summary>The root-scale weight this slot IS (a root slot) or is anchored after (an inserted slot).</summary>
        public required int Root { get; init; }
        public bool IsInserted { get; init; }
        /// <summary>True when the value just below this slot must stay free of any other slot: this is the primary slot
        /// of the digit zero, and <see cref="CollationTable.NumericLead"/> stands one below the zero's primary (set by the
        /// builder before numbering, kb/Work PB4264).</summary>
        public bool ReservesValueBelow { get; set; }
        public LinkedListNode<Slot>? Node { get; set; }
        /// <summary>Assigned by <see cref="Line.Number"/> (this table's scale, before any reordering).</summary>
        public int Value { get; set; } = -1;
        public bool IsZero => !IsInserted && Root == 0;
    }

    /// <summary>The ordered weights of one level: the root's distinct weights plus the slots inserted after them.</summary>
    /// <param name="level">The collation level the line orders (1 primary through 4 quaternary).</param>
    /// <param name="roots">The level's root weights, ascending, 0 included; shared (BaseRoots), never written.</param>
    /// <param name="fixedRoom">The room after an anchor that is not a root (an implicit BBBB weight).</param>
    /// <param name="reservedTop">How many values just below each root stay free of inserted slots. The primary line
    /// reserves one: <c>root − 1</c> is where <see cref="CollationTable.NumericLead"/> stands under the digit zero,
    /// a primary no character may carry.</param>
    private sealed class Line(int level, int[] roots, int fixedRoom, int reservedTop = 0)
    {
        private readonly int[] _roots = roots;
        private readonly Dictionary<int, Slot> _rootSlots = new();
        private readonly Dictionary<int, LinkedList<Slot>> _after = new();      // anchor root value → inserted slots after it, in order
        private readonly int _fixedRoom = fixedRoom;
        private readonly int _reservedTop = reservedTop;

        public int Level { get; } = level;
        public int InsertedCount { get; private set; }
        public bool Overflowed { get; private set; }

        /// <summary>The root weights of the line, ascending (the shared array: read, never written).</summary>
        public int[] Roots => _roots;

        public Slot RootSlot(int value)
        {
            if (!_rootSlots.TryGetValue(value, out var s))
                _rootSlots[value] = s = new Slot { Line = this, Root = value };
            return s;
        }

        /// <summary>A NEW slot immediately after <paramref name="anchor"/>.</summary>
        public Slot InsertAfter(Slot anchor)
        {
            var slot = new Slot { Line = this, Root = anchor.Root, IsInserted = true };
            if (!_after.TryGetValue(anchor.Root, out var list)) _after[anchor.Root] = list = new LinkedList<Slot>();
            slot.Node = anchor.IsInserted ? list.AddAfter(anchor.Node!, slot) : list.AddFirst(slot);
            InsertedCount++;
            return slot;
        }

        /// <summary>The slot just BEFORE <paramref name="s"/> on this line (for <c>[before N]</c>).</summary>
        public Slot Predecessor(Slot s)
        {
            if (s.IsInserted)
                return s.Node!.Previous is { } prev ? prev.Value : RootSlot(s.Root);
            int i = Array.BinarySearch(_roots, s.Root);
            if (i < 0) i = ~i;   // an anchor that is not a root: the previous root
            // A rule-level problem (the reset names the first weight of its level): Run's per-rule catch skips the rule
            // and lists it, like every other rule the builder cannot apply (kb/Work PB2773).
            if (i <= 0) throw new NotSupportedException($"[before {Level}] has no position before weight {s.Root:X}");
            int prevRoot = _roots[i - 1];
            return _after.TryGetValue(prevRoot, out var list) && list.Last is { } last ? last.Value : RootSlot(prevRoot);
        }

        /// <summary>Assign final values: root weights keep their value unless an overflowed gap below them forced a
        /// shift; inserted slots take the values after their anchor. Returns the root → new mapping (null when identity).
        /// SPARSE: only the anchors that have slots inserted after them, and the root slots the rules created, are
        /// visited — the line itself (tens of thousands of weights) is walked only when a gap overflowed and the whole
        /// map must be written.</summary>
        public WeightMap? Number()
        {
            // The anchors that are roots, ascending; each overflow shifts every root above its anchor.
            var anchors = new List<(int Index, int Root, LinkedList<Slot> Slots)>();
            foreach (var (anchor, list) in _after)
            {
                if (list.Count == 0) continue;
                int at = Array.BinarySearch(_roots, anchor);
                if (at >= 0) anchors.Add((at, anchor, list));
            }
            anchors.Sort((x, y) => x.Index.CompareTo(y.Index));
            var shifts = new List<(int FromIndex, long Shift)>();       // the shift in force from this root index on
            long shift = 0;
            foreach (var (index, root, list) in anchors)
            {
                int value = (int)(root + shift);
                long gap = (index + 1 < _roots.Length ? _roots[index + 1] - root : long.MaxValue / 4) - _reservedTop;
                int v = value;
                int used = Assign(list, ref v);
                if (used >= gap)
                {
                    Overflowed = true;
                    shift += used - gap + 1;
                    shifts.Add((index + 1, shift));
                }
            }
            // Anchors that are not roots (implicit BBBB weights): fixed room, never shift anything.
            foreach (var (anchor, list) in _after)
            {
                if (Array.BinarySearch(_roots, anchor) >= 0) continue;
                int v = anchor;
                if (Assign(list, ref v) > _fixedRoom)
                    throw new NotSupportedException($"more than {_fixedRoom} relations after an implicit-weight position (level {Level}) are not supported");
            }
            // The root slots the rules created: a root keeps its value plus the shift in force at it; a weight that is not
            // on the line (the implicit BBBB weights, read from a reset) keeps its value.
            foreach (var slot in _rootSlots.Values)
            {
                int at = shifts.Count == 0 ? -1 : Array.BinarySearch(_roots, slot.Root);
                slot.Value = at < 0 ? slot.Root : (int)(slot.Root + ShiftAt(shifts, at));
            }
            if (shifts.Count == 0) return null;
            var to = new int[_roots.Length];
            int s = 0;
            long current = 0;
            for (int i = 0; i < _roots.Length; i++)
            {
                while (s < shifts.Count && shifts[s].FromIndex <= i) current = shifts[s++].Shift;
                to[i] = (int)(_roots[i] + current);
            }
            return new WeightMap((int[])_roots.Clone(), to);
        }

        /// <summary>Gives the slots inserted after one anchor their values from <paramref name="v"/> on, one each, leaving
        /// the value below a <see cref="Slot.ReservesValueBelow"/> slot unused; returns how many values the list took.</summary>
        private static int Assign(LinkedList<Slot> list, ref int v)
        {
            int used = 0;
            foreach (var slot in list)
            {
                if (slot.ReservesValueBelow) { v++; used++; }
                slot.Value = ++v;
                used++;
            }
            return used;
        }

        private static long ShiftAt(List<(int FromIndex, long Shift)> shifts, int rootIndex)
        {
            long shift = 0;
            foreach (var (from, amount) in shifts)
            {
                if (from > rootIndex) break;
                shift = amount;
            }
            return shift;
        }
    }

    /// <summary>The distinct weights of each level of one base table's pool (and the implicit AAAA primaries), ascending
    /// with 0 included — the "roots" the lines are built on. They are a property of the BASE table, which every
    /// build of every locale shares, so they are computed once per table instead of by a scan of its 41,724 elements
    /// on every build (kb/Work PB107: that scan was a third of a locale's build).</summary>
    private sealed record BaseRoots(int[] Primaries, int[] Secondaries, int[] Tertiaries, int[] Quaternaries);

    private static readonly System.Runtime.CompilerServices.ConditionalWeakTable<CollationTable, BaseRoots> s_baseRoots = new();

    private static BaseRoots RootsOf(CollationTable table) => s_baseRoots.GetValue(table, static t =>
    {
        int shift = t.PrimaryShift;
        var primaries = new HashSet<int>();
        var secondaries = new HashSet<int>();
        var tertiaries = new HashSet<int>();
        var quaternaries = new HashSet<int>();
        foreach (var e in t.Pool)
        {
            if (e.Primary != 0 && !CollationTable.IsImplicitSecond(e, shift)) primaries.Add(e.Primary);
            if (e.Secondary != 0) secondaries.Add(e.Secondary);
            if (e.Tertiary != 0) tertiaries.Add(e.Tertiary);
            if (e.Quaternary != 0) quaternaries.Add(e.Quaternary);
        }
        // The implicit AAAA primaries are computed, not pooled: make them roots so a reset on a Han/Tangut character,
        // [last regular], [first implicit] … can anchor an insertion, and so the map covers them (GetImplicit maps AAAA).
        for (int aaaa = ImplicitFirst; aaaa <= ImplicitLastAaaa; aaaa++)
            primaries.Add(t.PrimaryMap is { } m ? m.Map(aaaa << shift) : aaaa << shift);
        return new BaseRoots(Sorted(primaries), Sorted(secondaries), Sorted(tertiaries), Sorted(quaternaries));

        static int[] Sorted(HashSet<int> weights)
        {
            weights.Add(0);
            var array = new int[weights.Count];
            weights.CopyTo(array);
            Array.Sort(array);
            return array;
        }
    });

    private const int ImplicitFirst = 0xFB00, ImplicitLastAaaa = 0xFBC0 + (0x10FFFF >> 15);   // FBE1

    /// <summary>A collation element while the rules are being processed: three slots plus the flags.</summary>
    private readonly record struct BuildElement(Slot P, Slot S, Slot T, Slot Q, bool Variable, ElementCase Case)
    {
        public Slot At(int level) => level switch { 1 => P, 2 => S, 3 => T, _ => Q };
        public bool IgnorableAt(int level) => At(level).IsZero;
        public BuildElement With(int level, Slot slot) => level switch
        {
            1 => this with { P = slot },
            2 => this with { S = slot },
            3 => this with { T = slot },
            _ => this with { Q = slot },
        };
    }
}
