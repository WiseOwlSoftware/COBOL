// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The one bind-time cursor that extends an already-resolved group <see cref="Place"/> member by member
/// down to its subordinate items, so a qualified / subscripted group reference expands from the access path it
/// was resolved to, never by re-resolving each member (which would lose the group's own subscripts).
/// <see cref="Child"/> returns null for a storage form not wired here (the caller decides what that means for its
/// statement).
/// <para>Statements that walk a group this way include INITIALIZE (§2023:14.9.20.4 GR5, "a series of implicit MOVE or SET
/// statements, each of which has an elementary data item as its receiving operand") and the comparison of two
/// strongly-typed group items (§2023:8.8.4.2.12, "each elementary item of the first operand is compared with the
/// corresponding elementary item of the second operand"). VALIDATE, the group
/// MOVE of §2023:14.6.9.2 and a cell-backed group's leaf vector walk it too, and so does CORRESPONDING, from the group's
/// statement-start anchor (<c>CorrespondingBinder.CorrOperand</c>). All of them share it: a second copy of the three
/// storage-form arms would be two readings of one layout law, and the BIT unit could go missing from a window
/// builder.</para></summary>
internal closed record PlaceCursor(DataItem Item)
{
    /// <summary>Where the group the cursor was built over is written; every place reached from it stands there (<c>WrittenPositions</c>).</summary>
    public WrittenAt WrittenAt { get; init; }

    /// <summary>The cursor at <paramref name="child"/>, an immediate subordinate of <see cref="Item"/>, or null for
    /// a storage form this cursor cannot reach.</summary>
    public PlaceCursor? Child(DataItem child) => Step(child) is { } next ? next with { WrittenAt = WrittenAt } : null;

    /// <summary><see cref="Child"/> in the cursor's own storage form.</summary>
    protected abstract PlaceCursor? Step(DataItem child);

    /// <summary>The cursor at one occurrence of <see cref="Item"/> (an OCCURS table), <paramref name="oneBasedIndex"/>
    /// being the typed occurrence number: a loop variable or an integer literal.</summary>
    public abstract PlaceCursor Indexed(Position oneBasedIndex);

    /// <summary>The <see cref="Place"/> the cursor denotes.</summary>
    public Place ToPlace() => Reached() with { WrittenAt = WrittenAt };

    /// <summary><see cref="ToPlace"/> in the cursor's own storage form.</summary>
    protected abstract Place Reached();

    /// <summary>The cursor's structural access path, or null where it has none: the Tier-B window cursor, whose members are
    /// character windows over one character area, has one only at a cell-backed dynamic-capacity table. The path is what a
    /// dynamic-capacity child needs: its CAPACITY register and its per-occurrence element
    /// path are both built from the table's own path, and taking it from the cursor rather than from
    /// <c>PlaceBuilder.BuildTablePath</c> is what keeps a subscripted or qualified group's indices on the
    /// path.</summary>
    public virtual AccessPath? StoragePath => null;

    /// <summary>The cursor at one occurrence of the dynamic-capacity table at this cursor, entered through its
    /// direction-specific accessor (§2023:8.5.1.9.2 / §2023:8.5.1.9.3): a typed element of the table's
    /// <c>CobolDynTable</c> on its <see cref="StoragePath"/>, or, in a cell-backed area, the occurrence's element cell
    /// (<see cref="ViewCursor"/>). Null when the position has no table path.</summary>
    public virtual PlaceCursor? DynamicElement(Position oneBasedIndex) =>
        StoragePath is { } table ? new DynElementCursor(table.Add(new DynTableSegment(oneBasedIndex, Item)), Item) { WrittenAt = WrittenAt } : null;

    /// <summary>The one reader of the occurrence numbers a resolved place's own reference pins, outermost table first (ISO §2023:13.18.63.3 SR20: "one
    /// subscript … for each OCCURS clause for the subject of the entry or superordinate to that entry, specified in the same order as a subscripted
    /// reference to the subject of the entry would be specified", the order the access path lays its table segments down in). The switch asks the
    /// UNDECORATED place: a reference modifier, an ODO extent or a group-image view decorates where the members are read, never where they
    /// live. A Tier-B window answers the occurrence numbers it carries (<see cref="RedefViewPlace.Occurrences"/>); null for a window that does not
    /// know them and a storage form with no structural path, which the caller decides on. INITIALIZE keys a Format-2 VALUE
    /// plan by these and VALIDATE addresses a REDEFINES view by them (<c>PlaceBuilder.PlaceForItem</c>).</summary>
    public static IReadOnlyList<Position>? OccurrencePositions(Place place)
    {
        if (place.Undecorated is RedefViewPlace rv) return rv.Occurrences;
        AccessPath? path = place.Undecorated switch
        {
            MemberPlace mp => mp.Path,
            DynTablePlace dp => dp.Path,
            _ => null,
        };
        return path is null ? null : PathOccurrences(path);
    }

    /// <summary>The occurrence numbers the table segments of <paramref name="path"/> select, outermost first.</summary>
    internal static List<Position> PathOccurrences(AccessPath path)
    {
        var positions = new List<Position>();
        foreach (var segment in path.Segments)
            switch (segment)
            {
                case FixedTableSegment f: positions.Add(f.OneBasedIndex); break;
                case DynTableSegment d: positions.Add(d.OneBasedIndex); break;
            }
        return positions;
    }

    /// <summary>The cursor over a resolved group place, or null for a storage form no cursor is built over.
    /// The switch is over the storage form, so it asks <see cref="Place.Undecorated"/>: an
    /// <c>OdoGroupPlace</c> answers §2023:13.18.38.4 GR8 about the group's extent and a bit/national group's image
    /// view about how it is READ as one item, neither changes where its members live.</summary>
    public static PlaceCursor? Over(Place place) => place.Undecorated.PlacedAs(place) switch
    {
        MemberPlace mp => new MemberCursor(mp.Path, mp.MemberItem) { WrittenAt = mp.WrittenAt },
        // The scope's cell path rides along so a pointer-class member inside the class reaches the area's managed
        // slots and a variable-length component its slot.
        RedefViewPlace rv => ViewCursor.Over(rv),
        DynTablePlace dp => new DynElementCursor(dp.Path, dp.Item) { WrittenAt = dp.WrittenAt },
        CapacityRegisterPlace register => new CapacityRegisterCursor(register) { WrittenAt = register.WrittenAt },
        _ => null,
    };
}

/// <summary>A cursor over the CAPACITY data item of a dynamic-capacity table: "Data-name-3 defines a numeric data item that contains the current capacity of
/// the associated table" (ISO §2023:13.18.38.4 GR15). It is one elementary item, so there is nothing beneath it and no table level at it.</summary>
internal sealed record CapacityRegisterCursor(CapacityRegisterPlace Register) : PlaceCursor(Register.Item)
{
    /// <inheritdoc/>
    protected override PlaceCursor? Step(DataItem child) => null;

    /// <inheritdoc/>
    public override PlaceCursor Indexed(Position oneBasedIndex) =>
        throw new System.InvalidOperationException($"'{Item.DisplayName}' is the capacity of a table, which is no table itself (§2023:13.18.38.3 SR31)");

    /// <inheritdoc/>
    protected override Place Reached() => Register;
}

/// <summary>A plain member-access cursor, mirroring <c>PlaceBuilder.BuildTablePath</c>: <c>ClrName</c> segments
/// chained with <c>.</c>, each OCCURS level routed through the ref-returning <c>CobolTable.At</c> (benign
/// subscripting, ISO §2023:8.4.2.3.4 GR2). Entering a Tier-B (string-canonical) REDEFINES class (whose one stored
/// character area lives in the containing struct) switches to a <see cref="ViewCursor"/>;
/// an unwired Tier-C / Rejected class yields null.</summary>
internal sealed record MemberCursor(AccessPath Path, DataItem Item) : PlaceCursor(Item)
{
    /// <inheritdoc/>
    protected override PlaceCursor? Step(DataItem child) => ViewCursor.Entering(Path, child)
        ?? (child.IsPlainMember ? new MemberCursor(Path.Add(new MemberSegment(child)), child) : (PlaceCursor?)null);

    /// <inheritdoc/>
    public override PlaceCursor Indexed(Position oneBasedIndex) =>
        this with { Path = Path.Add(new FixedTableSegment(oneBasedIndex, Item)) };

    /// <inheritdoc/>
    protected override Place Reached() => new MemberPlace(Path, Item);

    /// <inheritdoc/>
    public override AccessPath? StoragePath => Path;
}

/// <summary>A cursor at one occurrence of an OCCURS DYNAMIC table: entered at the element level
/// with the direction-specific accessor path already applied. Children append their <c>.ClrName</c>; a nested
/// fixed OCCURS below the element wraps the path in <c>CobolTable.At</c>. Yields a <see cref="DynTablePlace"/>, so a
/// store writes through <c>RefReceiving</c> and a read through <c>RefSending</c>. Entering a REDEFINES class under the element switches to a
/// <see cref="ViewCursor"/>, whose backing path keeps the table's step, so its reads and stores take the same two accessors.</summary>
internal sealed record DynElementCursor(AccessPath Path, DataItem Item) : PlaceCursor(Item)
{
    /// <inheritdoc/>
    protected override PlaceCursor? Step(DataItem child) => ViewCursor.Entering(Path, child)
        ?? (child.Class is null ? new DynElementCursor(Path.Add(new MemberSegment(child)), child) : (PlaceCursor?)null);

    /// <inheritdoc/>
    public override PlaceCursor Indexed(Position oneBasedIndex) =>
        this with { Path = Path.Add(new FixedTableSegment(oneBasedIndex, Item)) };

    /// <inheritdoc/>
    protected override Place Reached() => new DynTablePlace(Path, Item);

    /// <inheritdoc/>
    public override AccessPath? StoragePath => Path;
}

/// <summary>A cursor inside a Tier-B REDEFINES class: every member is a (offset, width) character window over
/// the class's one character area. The window offset = the entry place's offset (<paramref name="Base"/>) + (this
/// item's in-class offset − the entry item's, <paramref name="BaseOffset"/>) + Σ (index − 1) × per-occurrence storage
/// width for each OCCURS level crossed (ISO §2023:13.18.44, a redefined table lays its occurrences end-to-end in the one
/// backing). Where the window lives and the displacements of the levels crossed are its <paramref name="Scope"/>, stepped by
/// the one per-level law a resolved reference takes too (<see cref="WindowScope.Cross"/>).</summary>
/// <param name="Base">The offset of the entry place's window in the scope's area, subscripts included.</param>
/// <param name="BaseOffset">The entry item's static offset in the scope, which the offset of each member reached is measured
/// from.</param>
/// <param name="Item">The item the cursor stands on.</param>
/// <param name="Scope">The cursor's scope: the class backing and, for the three cell-backed surfaces, its <c>StorageCell</c>,
/// what a pointer-class member's managed slot and a variable-length component's slot address
/// (<see cref="SlotWindow"/>, <see cref="CellComponents"/>), or a dynamic-capacity table's element cell.</param>
internal sealed record ViewCursor(Position Base, int BaseOffset, DataItem Item, WindowScope Scope) : PlaceCursor(Item)
{
    /// <summary>The bit the cursor entered the scope at and the entry item's static one there, when the entry window is a bit window: a member's
    /// bit position is displaced by their difference, which <see cref="Base"/> cannot give (<see cref="RedefViewPlace.FirstBit"/>). Null for
    /// any other entry, which starts at a byte.</summary>
    private BitEntry? EntryBit { get; init; }

    /// <param name="RunTime">The entry window's first bit.</param>
    /// <param name="Static">The entry item's static bit offset in the scope.</param>
    private readonly record struct BitEntry(Position RunTime, int Static);

    /// <summary>The cursor over the window <paramref name="rv"/> denotes: re-anchored on its scope's cell, and
    /// positioned at the element when the window is one occurrence of a dynamic-capacity table.</summary>
    public static ViewCursor Over(RedefViewPlace rv)
    {
        var item = rv.ViewItem;
        var scope = new WindowScope(rv.Cell, rv.Backing, OrdinalBase: null, Entry: null, ScopeTable: item.IsDynamicTable ? item : null)
            { Occurrences = rv.Occurrences };
        if (rv.DynOrdinal is { } o) scope = scope with { Entry = new OrdinalEntry(o, scope.StaticOrdinalOf(item)) };
        return new ViewCursor(rv.Offset, scope.StaticOffsetOf(item), item, scope)
            { WrittenAt = rv.WrittenAt, EntryBit = rv.Bit is null ? null : new BitEntry(rv.FirstBit, scope.StaticBitOffsetOf(item)) };
    }

    /// <summary>The cursor over <paramref name="child"/> of the structure at <paramref name="path"/> when it is an entry of a Tier-B REDEFINES class, whose one stored string
    /// backing lives in that structure; null for any other item.</summary>
    public static ViewCursor? Entering(AccessPath path, DataItem child) =>
        child.Class is { Tier: RedefinesTier.StringCanonical } cls && child.IsCanonical
            ? new ViewCursor(new PositionConstant(child.ClassOffset), child.ClassOffset, child,
                new WindowScope(PlaceBuilder.BuildCellPath(cls), path.Add(MemberSegment.Backing(cls)), OrdinalBase: null, Entry: null, ScopeTable: null)
                    { Occurrences = PathOccurrences(path) })
            : null;

    /// <inheritdoc/>
    protected override PlaceCursor? Step(DataItem child) =>
        ReferenceEquals(child.Class, Item.Class) ? this with { Item = child } : null;

    /// <summary>The cursor at one occurrence of <see cref="PlaceCursor.Item"/>, through the one per-level step
    /// (<see cref="WindowScope.Cross"/>): a fixed level's byte, bit and ordinal terms, carrying no subscript check because a
    /// group walk's index is in range by construction (its loop runs over the level's occurrences); a dynamic-capacity level
    /// opens the occurrence's element cell, a scope of its own whose members' offsets start at zero.</summary>
    public override PlaceCursor Indexed(Position oneBasedIndex)
    {
        var next = Scope.Cross(Item, oneBasedIndex, bound: null)
            ?? throw new InvalidOperationException($"'{Item.DisplayName}' is a dynamic-capacity table in a class with no storage cell "
                + "(§2023:13.18.44.3 SR17 keeps one out of a REDEFINES; only a cell surface puts it in a class)");
        return Item.IsDynamicTable
            ? this with { Scope = next, Base = new PositionConstant(0), BaseOffset = 0, EntryBit = null }
            : this with { Scope = next };
    }

    /// <summary>The cell-backed dynamic-capacity table at the cursor: what its CAPACITY register,
    /// its per-occurrence INITIALIZE loop and its element cursor are built from; null for any other position.</summary>
    public override AccessPath? StoragePath =>
        Item.IsDynamicTable && !ReferenceEquals(Item, Scope.ScopeTable) ? Scope.TableIn(Item) : null;

    /// <inheritdoc/>
    public override PlaceCursor? DynamicElement(Position oneBasedIndex) => StoragePath is null ? null : Indexed(oneBasedIndex);

    /// <summary>The cursor at an occurrence of the cell-backed dynamic-capacity table <paramref name="table"/> whose
    /// element cell is the method local <paramref name="cellLocal"/>, the element a recreation's store
    /// function is handed (<c>CobolDynTable.Recreate</c>), positioned exactly as <see cref="Indexed"/> positions one it
    /// reaches by subscript: a scope of its own, its members' offsets and ordinals starting at zero. The local is named
    /// by its identity, so its root is a <see cref="LocalRootSegment"/>.</summary>
    public static ViewCursor AtElementCell(DataItem table, MethodLocal cellLocal)
    {
        var cell = new AccessPath([LocalRootSegment.ForCell(cellLocal)]);
        return new ViewCursor(new PositionConstant(0), 0, table,
            new WindowScope(cell, cell.Add(CellBackingSegment.Instance), OrdinalBase: null, Entry: null, ScopeTable: table) { Occurrences = null });
    }

    /// <inheritdoc/>
    protected override Place Reached()
    {
        int delta = Scope.StaticOffsetOf(Item) - BaseOffset;
        // Through the one window builder, which adds a bit member's static position (DataItem.ClassBitOffset) itself.
        Position origin = delta != 0 ? new PositionBinary(Base, PositionOperator.Add, new PositionConstant(delta)) : Base;
        return Scope.ViewOf(Item, new PositionOffset(origin, Scope.Terms), BitDisplacement());
    }

    /// <summary>How many bits the entry window lies past its item's static position: the entry's runtime displacement, null for an entry at its
    /// own static offset (a self-evaluating position equal to it).</summary>
    private Position? BitDisplacement()
    {
        if (EntryBit is { } entry) return Displacement(entry.RunTime, entry.Static);
        return Displacement(Base, BaseOffset) is { } bytes ? RedefViewPlace.BitsOfBytes(bytes) : null;

        static Position? Displacement(Position at, int fromStatic) => at.IsSelfEvaluating && at.ConstantValue == fromStatic
            ? null
            : new PositionBinary(at, PositionOperator.Subtract, new PositionConstant(fromStatic));
    }
}
