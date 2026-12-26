// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE ONE PER-OCCURS-LEVEL LAW OF A TIER-B WINDOW: where a window into a Tier-B (string-canonical)
/// class lives — its SCOPE, the class backing or a dynamic-capacity table's element cell — and its displacements there. A
/// reference's subscript levels are folded through <see cref="Cross"/> (<c>PlaceBuilder.WindowScopeOf</c>) and the bind-time
/// group cursor applies it once per occurrence it enters (<c>ViewCursor.Indexed</c>: INITIALIZE, VALIDATE, the group MOVE of
/// §2023:14.6.9.2, the strong-group comparison and a cell-backed group's leaf vector), so a resolved reference and a group walk
/// cannot read the layout two ways — which is how the BIT unit once went missing from three window builders at once.
/// <see cref="ViewOf"/> is the step from a scope to the window of one item in it, for both.</summary>
/// <param name="Cell">The scope's <c>StorageCell</c> path: the class's cell for a cell-backed class, an element
/// cell once a dynamic-capacity level opened one; null for a plain REDEFINES class, which has none.</param>
/// <param name="Backing">The scope's character backing — the class backing, or an element cell's <c>Ref</c>.</param>
/// <param name="OrdinalBase">The run-time component-ordinal base of the class scope
/// (<c>PlaceBuilder.CellOrdinalBase</c>); null otherwise, and once an element cell opened a scope of its own.</param>
/// <param name="Entry">The run-time component ordinal a group cursor entered the scope through a resolved window at, and that
/// window item's static one; null for a scope entered whole, and once an element cell opened.</param>
/// <param name="ScopeTable">The dynamic-capacity table whose ELEMENT CELL is the scope, or null for the class cell's. The
/// table item itself, positioned at one occurrence, is its element at offset zero of that cell.</param>
internal readonly record struct WindowScope(AccessPath? Cell, AccessPath Backing, Position? OrdinalBase,
                                            OrdinalEntry? Entry, DataItem? ScopeTable)
{
    /// <summary>The byte displacement terms of the fixed levels crossed in the scope.</summary>
    public IReadOnlyList<OffsetTerm> Terms { get; init; } = [];

    /// <summary>The same displacement in bits (§2023:13.18.1.4 GR2's stride), for a USAGE BIT member.</summary>
    public IReadOnlyList<OffsetTerm> BitTerms { get; init; } = [];

    /// <summary>The component-ordinal displacement of the same levels (cell only): <c>(index − 1) ×</c> the level's
    /// components per occurrence — the ordinal twin of <see cref="Terms"/>.</summary>
    public IReadOnlyList<OffsetTerm> OrdinalTerms { get; init; } = [];

    /// <summary>The occurrence number of every table the scope's items lie in, outermost first: the levels above the class
    /// (the enclosing element a reference's leading subscripts select) and each level <see cref="Cross"/> crossed, fixed or
    /// dynamic. A window carries them (<see cref="RedefViewPlace.Occurrences"/>), so a statement that keeps a value per
    /// occurrence of an element (a VALIDATE default, <c>PlaceCursor.OccurrencePositions</c>) knows which occurrence a view is.
    /// Null when the scope was entered through a window that does not know them.</summary>
    public IReadOnlyList<Position>? Occurrences { get; init; } = [];

    /// <summary>⛔ THE ONE STEP ACROSS AN OCCURS LEVEL, the scope at occurrence <paramref name="index"/> of
    /// <paramref name="level"/>. A fixed level displaces the window by <see cref="FixedLevelTerm"/>, its BIT twin by the
    /// level's bit stride (`PIC 1(4) USAGE BIT OCCURS 6` strides 4 bits; ALIGNED strides whole bytes,
    /// §2023:13.18.1.4 GR2), and, in a cell, the component ordinal by the level's components per occurrence
    /// (<see cref="CellComponents.PerOccurrence"/>), each term carrying <paramref name="bound"/> — the checks a reference's
    /// subscript is tested against, null where the index is in range by construction (a group walk's loop
    /// variable). A dynamic-capacity table level — ISO §2023:8.5.1.9.1 SR3: it "may be defined in any place, other than the
    /// file section, in which a fixed-capacity table may be defined" — opens the SCOPE of its element: the occurrence's
    /// element cell (<see cref="CellTableSegment"/> then <see cref="DynTableSegment"/>, whose accessor is the reference's
    /// direction, §2023:8.5.1.9.2 / §2023:8.5.1.9.3), whose <c>Ref</c> is the backing and whose own offsets and ordinals start
    /// again at zero. Null when such a level lies in a scope with no cell (§2023:13.18.44.3 SR17 keeps a variable-length group
    /// out of a REDEFINES, so only a cell surface puts one in a class).</summary>
    public WindowScope? Cross(DataItem level, Position index, OccurrenceBound? bound)
    {
        IReadOnlyList<Position>? occurrences = Occurrences is null ? null : [.. Occurrences, index];
        if (level.IsDynamicTable)
            return TableIn(level)?.Add(DynTableSegment.OfCell(index)) is { } element
                ? new WindowScope(element, element.Add(CellBackingSegment.Instance), OrdinalBase: null, Entry: null, ScopeTable: level)
                    { Occurrences = occurrences }
                : null;
        return this with
        {
            Occurrences = occurrences,
            Terms = [.. Terms, FixedLevelTerm(level, index, bound)],
            BitTerms = [.. BitTerms, FixedLevelBitTerm(level, index, bound)],
            OrdinalTerms = Cell is null ? OrdinalTerms : [.. OrdinalTerms, new OffsetTerm(index, CellComponents.PerOccurrence(level), bound)],
        };
    }

    /// <summary>The dynamic-capacity table <paramref name="table"/> as a component of the scope's cell — the
    /// path its CAPACITY register, its element cells and its whole-table operations are built from; null in a scope with no
    /// cell.</summary>
    public AccessPath? TableIn(DataItem table) => Cell?.Add(CellTableSegment.Of(table, OrdinalOf(table)));

    /// <summary>The in-scope static byte offset of <paramref name="item"/>: zero for the scope's own table (its element at
    /// offset zero of the element cell), else the item's <see cref="DataItem.ClassOffset"/>.</summary>
    public int StaticOffsetOf(DataItem item) => ReferenceEquals(item, ScopeTable) ? 0 : item.ClassOffset;

    /// <summary>The in-scope static bit offset of <paramref name="item"/>: the bit twin of <see cref="StaticOffsetOf"/>.</summary>
    public int StaticBitOffsetOf(DataItem item) => ReferenceEquals(item, ScopeTable) ? 0 : item.ClassBitOffset;

    /// <summary>The in-scope static component ordinal of <paramref name="item"/>: zero for the scope's own table, else the
    /// item's <see cref="DataItem.ClassDynOrdinal"/> — the ordinal twin of <see cref="StaticOffsetOf"/>.</summary>
    public int StaticOrdinalOf(DataItem item) => ReferenceEquals(item, ScopeTable) ? 0 : item.ClassDynOrdinal;

    /// <summary>The component ordinal of <paramref name="item"/> in the scope: its static ordinal there, displaced by the
    /// scope's run-time ordinal base, by the entry window's run-time ordinal less its static one, and by the levels crossed.</summary>
    public PositionOffset OrdinalOf(DataItem item)
    {
        int staticOrdinal = StaticOrdinalOf(item);
        Position origin = OrdinalBase is null
            ? new PositionConstant(staticOrdinal)
            : new PositionBinary(new PositionConstant(staticOrdinal), PositionOperator.Add, OrdinalBase);
        if (Entry is { } entry)   // origin + (the entry's run-time ordinal) − its static one
            origin = new PositionBinary(new PositionBinary(origin, PositionOperator.Add, new PositionGroup(entry.RunTime)),
                                        PositionOperator.Subtract, new PositionConstant(entry.Static));
        return new PositionOffset(origin, OrdinalTerms);
    }

    /// <summary>The window of <paramref name="item"/> in the scope at <paramref name="byteOffset"/> (its offset displaced by
    /// <see cref="Terms"/>), <paramref name="runtimeBitDisplacement"/> being the run-time part a BIT member's window needs
    /// (<see cref="RedefViewPlace.For"/>).</summary>
    public RedefViewPlace ViewOf(DataItem item, Position byteOffset, Position? runtimeBitDisplacement) =>
        RedefViewPlace.For(Backing, item, byteOffset, runtimeBitDisplacement, BitTerms, Cell, Cell is null ? null : OrdinalOf(item))
            with { Occurrences = Occurrences };

    /// <summary>⛔ THE ONE DISPLACEMENT TERM OF A FIXED OCCURS LEVEL: <c>(index − 1) ×</c> the
    /// level's per-occurrence STORAGE extent, <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> — never its character-position count,
    /// because the class backing is byte-addressed and a NATIONAL element strides two bytes per position (§2023:13.18.60.4
    /// GR8 / D-N1). A Tier-B view window (<see cref="Cross"/>) and the address of an occurrence
    /// (<c>ReferenceResolver.ResolveForAddressOf</c>) lay a table's occurrences end-to-end in the one cell image and take
    /// their displacement from here, so a stride fix cannot be made in one of them only.</summary>
    public static OffsetTerm FixedLevelTerm(DataItem level, Position index, OccurrenceBound? bound) =>
        new(index, level.ByteWidth, bound);

    /// <summary><see cref="FixedLevelTerm"/> in bits, the term of a level on the path of a BIT item: its occurrences follow one another at
    /// the next bit position (§2023:8.5.1.6.3), so <c>PIC 1(4) USAGE BIT OCCURS 4</c> strides 4 bits, where the byte term would give each
    /// occurrence a byte (<see cref="BitLayout.StrideBits"/>). A Tier-B bit window and the address of a bit item take it.</summary>
    public static OffsetTerm FixedLevelBitTerm(DataItem level, Position index, OccurrenceBound? bound) =>
        new(index, BitLayout.StrideBits(level), bound);
}

/// <summary>The component ordinal a group cursor entered a cell-backed window at: the window's run-time
/// ordinal and its item's static one in the scope, whose difference displaces every member's ordinal the cursor reaches.</summary>
internal readonly record struct OrdinalEntry(Position RunTime, int Static);
