// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// Which storage of an argument each position and each component of a formal is, for two compatible groups (ISO §2023:8.5.1.12) whose
/// storage is arranged differently, such as a fixed table opposite a dynamic-capacity one: the correspondence
/// <see cref="VarGroupGeometry.Correspondence"/> states, in positions of the two storage areas. Positions are bits, because the occurrences of
/// a table of bit items follow each other bit by bit (§2023:8.5.1.6.3). A position or component that no part of the plan names has no
/// counterpart: it is one past the argument's end. A plan is worked out once for a pair of descriptions; <see cref="StorageView"/> is a formal's
/// use of it.
/// </summary>
internal sealed class StorageViewPlan
{
    public const int BitsPerByte = 8;

    /// <summary>Consecutive bits of the formal, [<paramref name="At"/>, <paramref name="At"/> + <paramref name="Length"/>). With no
    /// <paramref name="Element"/> they are the bits of the argument from <paramref name="Source"/> on. With one they are the occurrences, each
    /// <paramref name="Stride"/> bits long, of a fixed table, and each is an occurrence of the argument's dynamic-capacity table
    /// <paramref name="Source"/> (a component ordinal).</summary>
    public readonly record struct Run(long At, long Length, long Source, long Stride = 0, StorageViewPlan? Element = null);

    /// <summary>What the components of a <see cref="Part"/> are in the argument.</summary>
    public enum PartKind
    {
        /// <summary>One component of the argument, of the same storage.</summary>
        Same,
        /// <summary>One dynamic-capacity table of the argument, whose elements are arranged differently.</summary>
        Rearranged,
        /// <summary>A fixed table of the argument, opposite a dynamic-capacity table of the formal.</summary>
        Counted,
        /// <summary>The components of a fixed table's occurrences, which are occurrences of a dynamic-capacity table of the argument.</summary>
        Occurrences,
    }

    /// <summary>Components of the formal, <paramref name="Count"/> of them from ordinal <paramref name="First"/> on.</summary>
    /// <param name="First">The first ordinal.</param>
    /// <param name="Count">How many: one, but for <see cref="PartKind.Occurrences"/>.</param>
    /// <param name="Kind">What they are in the argument.</param>
    /// <param name="Source">The argument's component ordinal; for <see cref="PartKind.Counted"/> that of the first component of its table.</param>
    /// <param name="Elements">The two tables' element descriptions, the formal's first; null for a dynamic-length item.</param>
    /// <param name="Each">How many components one occurrence of the fixed table holds.</param>
    /// <param name="At">For <see cref="PartKind.Counted"/>, the bit the argument's table begins at.</param>
    /// <param name="Stride">For <see cref="PartKind.Counted"/>, the bits of one of its occurrences.</param>
    /// <param name="Occurs">For <see cref="PartKind.Counted"/>, how many occurrences it has.</param>
    public readonly record struct Part(int First, int Count, PartKind Kind, int Source, (GroupAtom[] Formal, GroupAtom[] Argument)? Elements,
        int Each = 0, long At = 0, long Stride = 0, int Occurs = 0)
    {
        /// <summary>How one element lies over the other.</summary>
        public StorageViewPlan Element => Elements is { } e ? OfElement(Stride, e.Formal, e.Argument)
            : throw new InvalidOperationException("a dynamic-length item has no elements");
    }

    /// <summary>The parts of the formal's positions that have a counterpart, in the order of their positions.</summary>
    public Run[] Runs { get; }

    /// <summary>The components of the formal that have a counterpart, in the order of their ordinals.</summary>
    public Part[] Parts { get; }

    /// <summary>The formal's positions space filled: what an occurrence the argument's table does not have, and a position past the argument's
    /// end, show (§2023:8.5.1.12.2: "treated as if it corresponds to a space-filled fixed-length table").</summary>
    public string Blank { get; }

    /// <summary>How many components the formal has.</summary>
    public int ComponentCount { get; }

    private StorageViewPlan(Run[] runs, Part[] parts, string blank, int componentCount) =>
        (Runs, Parts, Blank, ComponentCount) = (runs, parts, blank, componentCount);

    private static readonly ConditionalWeakTable<GroupAtom[], ConditionalWeakTable<GroupAtom[], StorageViewPlan>> s_plans = new();

    private static readonly ConcurrentDictionary<long, StorageViewPlan> s_ofBits = new();

    /// <summary>The plan of a formal described by <paramref name="formal"/> over an argument described by <paramref name="argument"/>, which are
    /// compatible.</summary>
    public static StorageViewPlan Of(GroupAtom[] formal, GroupAtom[] argument) =>
        s_plans.GetValue(formal, static _ => new()).GetValue(argument, a => Build(formal, a));

    /// <summary>The plan of one occurrence over the corresponding one. When the fixed table of the two holds <paramref name="stride"/> bits for each,
    /// and that is no whole number of bytes, the occurrence is those bits.</summary>
    private static StorageViewPlan OfElement(long stride, GroupAtom[] formal, GroupAtom[] argument) =>
        stride % BitsPerByte == 0 ? Of(formal, argument)
        : s_ofBits.GetOrAdd(stride, static n => new([new Run(0, n, 0)], [], new string(' ', (int)((n + BitsPerByte - 1) / BitsPerByte)), 0));

    private static StorageViewPlan Build(GroupAtom[] formal, GroupAtom[] argument)
    {
        var (first, second, pairs) = VarGroupGeometry.Correspondence(formal, argument);
        var (f, s) = (VarGroupGeometry.Of(first), VarGroupGeometry.Of(second));
        long[] atF = Starts(first), atS = Starts(second);
        var runs = new List<Run>();
        var parts = new List<Part>();
        char[] blank = f.StorageSpaces().ToCharArray();
        int nextF = 0, nextS = 0;
        foreach (var (i, j) in pairs)
        {
            Between(i, j);
            (nextF, nextS) = (i + 1, j + 1);
            var (x, y) = (first[i], second[j]);
            if (x.Kind is GroupAtomKind.DynamicLength)
            {
                parts.Add(new Part(f.Ordinal[i], 1, PartKind.Same, s.Ordinal[j], null));
                continue;
            }
            var elements = (Formal: VarGroupGeometry.ElementShape(x), Argument: VarGroupGeometry.ElementShape(y));
            if (x.Kind is not GroupAtomKind.DynamicTable)
            {
                long stride = Stride(x);
                if (stride != 0) runs.Add(new Run(atF[i], LengthOf(x), s.Ordinal[j], stride, OfElement(stride, elements.Formal, elements.Argument)));
                if (x.HoldsVariableElements)
                    parts.Add(new Part(f.Ordinal[i], x.Occurs * ComponentsOf(x), PartKind.Occurrences, s.Ordinal[j], elements, ComponentsOf(x)));
                if (x.Packed) VarGroupGeometry.Fitted(x, "").CopyTo(0, blank, (int)(atF[i] / BitsPerByte), x.Chars);
            }
            else if (y.Kind is not GroupAtomKind.DynamicTable)
            {
                long stride = Stride(y);
                parts.Add(new Part(f.Ordinal[i], 1, PartKind.Counted, s.Ordinal[j], elements, y.HoldsVariableElements ? ComponentsOf(y) : 0, atS[j], stride,
                    y.Occurs != 0 ? y.Occurs : (int)(LengthOf(y) / stride)));
            }
            else
            {
                bool same = GroupCompatibility.SameStorage(elements.Formal, elements.Argument);
                parts.Add(new Part(f.Ordinal[i], 1, same ? PartKind.Same : PartKind.Rearranged, s.Ordinal[j], elements));
            }
        }
        Between(first.Length, second.Length);
        return new([.. runs], [.. parts], new string(blank), f.ComponentCount);

        // the fixed items between two corresponding items, and those after the last pair as far as the shorter group goes
        void Between(int endF, int endS)
        {
            long length = Math.Min(atF[endF] - atF[nextF], atS[endS] - atS[nextS]);
            if (length > 0) runs.Add(new Run(atF[nextF], length, atS[nextS]));
        }

        static int ComponentsOf(GroupAtom table) => VarGroupGeometry.Of(VarGroupGeometry.ElementShape(table)).ComponentCount;
        static long LengthOf(GroupAtom table) => table.Packed ? (long)table.Occurs * table.ElementBits : (long)table.Chars * BitsPerByte;
        static long Stride(GroupAtom table) => table.Packed ? table.ElementBits : (long)table.ElementChars * BitsPerByte;
    }

    /// <summary>The bit each atom begins at in the group's storage, and the bit after the last one.</summary>
    private static long[] Starts(GroupAtom[] atoms)
    {
        var at = new long[atoms.Length + 1];
        for (int i = 0; i < atoms.Length; i++) at[i + 1] = at[i] + (long)atoms[i].Chars * BitsPerByte;
        return at;
    }

    /// <summary>The index of the last run that begins at or before <paramref name="bit"/>, or 0.</summary>
    public int RunAt(long bit)
    {
        int low = 0, high = Runs.Length - 1;
        while (low < high)
        {
            int middle = (low + high + 1) >>> 1;
            if (Runs[middle].At <= bit) low = middle;
            else high = middle - 1;
        }
        return low;
    }

    /// <summary>The plan of an element of table <paramref name="ordinal"/>; null when the table has no counterpart.</summary>
    public StorageViewPlan? ElementOf(int ordinal)
    {
        var at = this;
        while (at.TryPart(ordinal, out var part))
        {
            at = part.Element;
            if (part.Kind is not PartKind.Occurrences) return at;
            ordinal = (ordinal - part.First) % part.Each;
        }
        return null;
    }

    /// <summary>The part component <paramref name="ordinal"/> belongs to; false when it has no counterpart.</summary>
    public bool TryPart(int ordinal, out Part part)
    {
        int low = 0, high = Parts.Length - 1;
        while (low <= high)
        {
            int middle = (low + high) >>> 1;
            part = Parts[middle];
            if (ordinal < part.First) high = middle - 1;
            else if (ordinal >= part.First + part.Count) low = middle + 1;
            else return true;
        }
        part = default;
        return false;
    }
}
