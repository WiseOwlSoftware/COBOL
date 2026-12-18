// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering;

/// <summary>How long a <see cref="NameAllocator"/>'s numbering lasts: the run unit's (one module, so a name a construct numbers never repeats across its units) or one unit's
/// tree (<c>TreeEmission</c>, so it starts again in each).</summary>
internal enum NameLifetime
{
    /// <summary>One allocator for the run unit, threaded onto every unit's <c>EmitContext.Names</c>.</summary>
    RunUnit,

    /// <summary>One allocator for each unit's tree, <c>TreeEmission.Names</c>.</summary>
    Unit,
}

/// <summary>
/// ⛔ THE ONE ALLOCATOR OF THE NAMES THE LOWERING NUMBERS (DESIGN-emit-tree.md §4, "Generated names"): every local, lambda parameter and label a construct may repeat or nest
/// gets its name from <see cref="Next"/>, or from <see cref="Ordinal"/> and the stems of <see cref="NameStems"/> when one number names a construct's several variables. A stem
/// draws from its <see cref="NameSequence"/>; the sequences keep the numbering the names have always had, so a name, the PDB's local and a display-class field do not move.
/// A name the lowering spells with no number is legal only where its construct cannot repeat or nest in one function (a member it generates whole, a frame a method declares
/// once); checker rule B22 proves every name of every body on every lowering, so a collision of either kind is refused under every back end.
/// </summary>
internal sealed class NameAllocator(NameLifetime lifetime)
{
    private readonly int[] _next = new int[Enum.GetValues<NameSequence>().Length];

    /// <summary>The numbering this allocator keeps.</summary>
    public NameLifetime Lifetime { get; } = lifetime;

    /// <summary>The name of <paramref name="stem"/> with the next number of its sequence.</summary>
    public string Next(NameStem stem) => stem.At(Ordinal(stem.Sequence));

    /// <summary>The next number of <paramref name="sequence"/>: the number every name of one construct carries (<see cref="NameStem.At(int)"/>).</summary>
    /// <exception cref="InvalidOperationException">The sequence is numbered by the bound tree, or lasts another lifetime than this allocator's.</exception>
    public int Ordinal(NameSequence sequence)
    {
        var lifetime = NameStems.LifetimeOf(sequence)
            ?? throw new InvalidOperationException($"the {sequence} names are numbered by the bound tree, not by the allocator");
        if (lifetime != Lifetime) throw new InvalidOperationException($"the {sequence} names are numbered for a {lifetime}, and this allocator numbers a {Lifetime}");
        return _next[(int)sequence]++;
    }
}
