// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE ONE bind-time cursor that extends an ALREADY-RESOLVED group <see cref="Place"/> member by member
/// down to its subordinate items — so a qualified / subscripted group reference expands from the access path it
/// was resolved to, never by re-resolving each member (which would lose the group's own subscripts).
/// <see cref="Child"/> returns null for a storage form not wired here (the caller decides what that means for its
/// statement).
/// <para>Two statements walk a group this way: INITIALIZE (§2023:14.9.20.4 GR5 — "a series of implicit MOVE or SET
/// statements, each of which has an elementary data item as its receiving operand") and the comparison of two
/// strongly-typed group items (§2023:8.8.4.2.12 — "each elementary item of the first operand is compared with the
/// corresponding elementary item of the second operand"). It was INITIALIZE's private record until kb/Work PB1469
/// needed the same walk; a second copy of the three storage-form arms would have been two readings of one layout
/// law, which is how the BIT unit went missing from three window builders at once (kb/Work PB203). VALIDATE, the group
/// MOVE of §2023:14.6.9.2 and a cell-backed group's leaf vector walk it too, and so does CORRESPONDING, from the group's
/// statement-start anchor (<c>CorrespondingBinder.CorrOperand</c>, kb/Work PB6327: its private copy of the view re-anchor
/// law is gone).</para></summary>
internal closed record PlaceCursor(DataItem Item)
{
    /// <summary>The cursor at <paramref name="child"/>, an immediate subordinate of <see cref="Item"/>, or null for
    /// a storage form this cursor cannot reach.</summary>
    public abstract PlaceCursor? Child(DataItem child);

    /// <summary>The cursor at one occurrence of <see cref="Item"/> (an OCCURS table), <paramref name="oneBasedIndex"/>
    /// being the typed occurrence number — a loop variable or an integer literal.</summary>
    public abstract PlaceCursor Indexed(Position oneBasedIndex);

    /// <summary>The <see cref="Place"/> the cursor denotes.</summary>
    public abstract Place ToPlace();

    /// <summary>The cursor's STRUCTURAL access path, or null for a storage form that has none — the Tier-B
    /// window cursor, whose members are character windows over one string backing. It is what a
    /// dynamic-capacity child needs (kb/Work PB393): its CAPACITY register and its per-occurrence element
    /// path are both built from the table's own path, and taking it from the cursor rather than from
    /// <c>PlaceBuilder.BuildTablePath</c> is what keeps a SUBSCRIPTED or qualified group's indices on the
    /// path.</summary>
    public virtual AccessPath? StoragePath => null;

    /// <summary>The cursor at one occurrence of the dynamic-capacity table at this cursor, entered through its
    /// direction-specific accessor (§2023:8.5.1.9.2 / §2023:8.5.1.9.3) — a typed element of the table's
    /// <c>CobolDynTable</c> on its <see cref="StoragePath"/>, or, in a cell-backed area, the occurrence's element cell
    /// (<see cref="ViewCursor"/>; kb/Work PB1042). Null when the position has no table path.</summary>
    public virtual PlaceCursor? DynamicElement(Position oneBasedIndex) =>
        StoragePath is { } table ? new DynElementCursor(table.Add(new DynTableSegment(oneBasedIndex, StorageType.OfElement(Item))), Item) : null;

    /// <summary>⛔ THE ONE READER OF THE OCCURRENCE NUMBERS A RESOLVED PLACE'S OWN REFERENCE PINS, outermost table first (ISO §2023:13.18.63.3 SR20: "one
    /// subscript … for each OCCURS clause for the subject of the entry or superordinate to that entry, specified in the same order as a subscripted
    /// reference to the subject of the entry would be specified" — the order the access path lays its table segments down in). The switch asks the
    /// UNDECORATED place (kb/Work PB393): a reference modifier, an ODO extent or a group-image view decorates WHERE the members are read, never where they
    /// live. Null for a storage form with no structural path (the Tier-B window cursor), which the caller decides on. INITIALIZE keys a Format-2 VALUE
    /// plan by these and VALIDATE addresses a REDEFINES view by them (<c>PlaceBuilder.PlaceForItem</c>).</summary>
    public static IReadOnlyList<Position>? OccurrencePositions(Place place)
    {
        AccessPath? path = place.Undecorated switch
        {
            MemberPlace mp => mp.Path,
            DynTablePlace dp => dp.Path,
            _ => null,
        };
        if (path is null) return null;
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
    /// ⛔ THE SWITCH IS OVER THE STORAGE FORM, SO IT ASKS <see cref="Place.Undecorated"/> (kb/Work PB393): an
    /// <c>OdoGroupPlace</c> answers §2023:13.18.38.4 GR8 about the group's EXTENT and a bit/national group's image
    /// view about how it is READ as one item — neither changes where its members live.</summary>
    public static PlaceCursor? Over(Place place) => place.Undecorated switch
    {
        MemberPlace mp => new MemberCursor(mp.Path, mp.MemberItem),
        // The scope's cell path rides along so a pointer-class member inside the class reaches the area's managed
        // slots (kb/Work PB231) and a variable-length component its slot (kb/Work PB1042).
        RedefViewPlace rv => ViewCursor.Over(rv),
        DynTablePlace dp => new DynElementCursor(dp.Path, dp.Item),
        _ => null,
    };
}

/// <summary>A plain member-access cursor, mirroring <c>PlaceBuilder.BuildTablePath</c>: <c>ClrName</c> segments
/// chained with <c>.</c>, each OCCURS level routed through the ref-returning <c>CobolTable.At</c> (benign
/// subscripting, ISO §2023:8.4.2.3.4 GR2). Entering a Tier-B (string-canonical) REDEFINES class — whose ONE stored
/// string backing lives in the containing struct (DESIGN §4.2) — switches to a <see cref="ViewCursor"/>;
/// an unwired Tier-C / Rejected class yields null.</summary>
internal sealed record MemberCursor(AccessPath Path, DataItem Item) : PlaceCursor(Item)
{
    /// <inheritdoc/>
    public override PlaceCursor? Child(DataItem child)
    {
        if (child.Class is { Tier: RedefinesTier.StringCanonical } cls && child.IsCanonical)
            return new ViewCursor(new PositionConstant(child.ClassOffset), child.ClassOffset, child,
                new WindowScope(PlaceBuilder.BuildCellPath(cls), Path.Add(new MemberSegment(cls.BackingClrName, StorageType.Characters)), OrdinalBase: null, Entry: null, ScopeTable: null));
        if (!child.IsPlainMember) return null;
        return new MemberCursor(Path.Add(new MemberSegment(child.ClrName, StorageType.OfField(child))), child);
    }

    /// <inheritdoc/>
    public override PlaceCursor Indexed(Position oneBasedIndex) =>
        this with { Path = Path.Add(new FixedTableSegment(oneBasedIndex, StorageType.OfElement(Item))) };

    /// <inheritdoc/>
    public override Place ToPlace() => new MemberPlace(Path, Item);

    /// <inheritdoc/>
    public override AccessPath? StoragePath => Path;
}

/// <summary>A cursor at one occurrence of an OCCURS DYNAMIC table (data-model D9): entered at the element level
/// with the direction-specific accessor path already applied. Children append their <c>.ClrName</c>; a nested
/// FIXED OCCURS below the element wraps the path in <c>CobolTable.At</c>. Yields a <see cref="DynTablePlace"/>, so a
/// store writes through <c>RefReceiving</c> and a read through <c>RefSending</c>. A REDEFINES view under the
/// element is not wired here (null).</summary>
internal sealed record DynElementCursor(AccessPath Path, DataItem Item) : PlaceCursor(Item)
{
    /// <inheritdoc/>
    public override PlaceCursor? Child(DataItem child) =>
        child.Class is null
            ? new DynElementCursor(Path.Add(new MemberSegment(child.ClrName, StorageType.OfField(child))), child)
            : null;

    /// <inheritdoc/>
    public override PlaceCursor Indexed(Position oneBasedIndex) =>
        this with { Path = Path.Add(new FixedTableSegment(oneBasedIndex, StorageType.OfElement(Item))) };

    /// <inheritdoc/>
    public override Place ToPlace() => new DynTablePlace(Path, Item);

    /// <inheritdoc/>
    public override AccessPath? StoragePath => Path;
}

/// <summary>A cursor inside a Tier-B REDEFINES class: every member is a (offset, width) character window over
/// the class's ONE string backing. The window offset = the entry place's offset (<paramref name="Base"/>) + (this
/// item's in-class offset − the entry item's, <paramref name="BaseOffset"/>) + Σ (index − 1) × per-occurrence storage
/// width for each OCCURS level crossed (ISO §2023:13.18.44 — a redefined table lays its occurrences end-to-end in the one
/// backing). Where the window lives and the displacements of the levels crossed are its <paramref name="Scope"/>, stepped by
/// THE ONE per-level law a resolved reference takes too (<see cref="WindowScope.Cross"/>, kb/Work PB6314).</summary>
/// <param name="Scope">The cursor's scope: the class backing and, for the three cell-backed surfaces, its <c>StorageCell</c> —
/// what a pointer-class member's managed slot and a variable-length component's slot address (kb/Work PB231, PB1042;
/// <see cref="SlotWindow"/>, <see cref="CellComponents"/>) — or a dynamic-capacity table's element cell.</param>
internal sealed record ViewCursor(Position Base, int BaseOffset, DataItem Item, WindowScope Scope) : PlaceCursor(Item)
{
    /// <summary>The cursor over the window <paramref name="rv"/> denotes — re-anchored on its scope's cell, and
    /// positioned at the element when the window is one occurrence of a dynamic-capacity table.</summary>
    public static ViewCursor Over(RedefViewPlace rv)
    {
        var item = rv.ViewItem;
        var scope = new WindowScope(rv.Cell, rv.Backing, OrdinalBase: null, Entry: null, ScopeTable: item.IsDynamicTable ? item : null);
        if (rv.DynOrdinal is { } o) scope = scope with { Entry = new OrdinalEntry(o, scope.StaticOrdinalOf(item)) };
        return new ViewCursor(rv.Offset, scope.StaticOffsetOf(item), item, scope);
    }

    /// <inheritdoc/>
    public override PlaceCursor? Child(DataItem child) =>
        ReferenceEquals(child.Class, Item.Class) ? this with { Item = child } : null;

    /// <summary>The cursor at one occurrence of <see cref="PlaceCursor.Item"/>, through THE ONE per-level step
    /// (<see cref="WindowScope.Cross"/>): a fixed level's byte, BIT and ordinal terms, carrying no subscript check because a
    /// group walk's index is in range by construction (its loop runs over the level's occurrences); a dynamic-capacity level
    /// opens the occurrence's element cell, a scope of its own whose members' offsets start at zero (kb/Work PB1042).</summary>
    public override PlaceCursor Indexed(Position oneBasedIndex)
    {
        var next = Scope.Cross(Item, oneBasedIndex, bound: null)
            ?? throw new InvalidOperationException($"'{Item.CobolName}' is a dynamic-capacity table in a class with no storage cell "
                + "(§2023:13.18.44.3 SR17 keeps one out of a REDEFINES; only a cell surface puts it in a class, kb/Work PB1042)");
        return Item.IsDynamicTable
            ? this with { Scope = next, Base = new PositionConstant(0), BaseOffset = 0 }
            : this with { Scope = next };
    }

    /// <summary>The cell-backed dynamic-capacity table at the cursor (kb/Work PB1042) — what its CAPACITY register,
    /// its per-occurrence INITIALIZE loop and its element cursor are built from; null for any other position.</summary>
    public override AccessPath? StoragePath =>
        Item.IsDynamicTable && !ReferenceEquals(Item, Scope.ScopeTable) ? Scope.TableIn(Item) : null;

    /// <inheritdoc/>
    public override PlaceCursor? DynamicElement(Position oneBasedIndex) => StoragePath is null ? null : Indexed(oneBasedIndex);

    /// <summary>The cursor at the cell-backed dynamic-capacity table <paramref name="table"/> referenced whole (kb/Work
    /// PB1042) — a level the whole-table INITIALIZE enters only through <see cref="DynamicElement"/>, so the class
    /// backing it starts from is never read. Null outside a cell-backed class.</summary>
    public static ViewCursor? AtCellTable(DataItem table) =>
        PlaceBuilder.BuildCellPath(table.Class) is { } cell
            ? new ViewCursor(new PositionConstant(0), 0, table,
                new WindowScope(cell, cell, PlaceBuilder.CellOrdinalBase(table.Class!), Entry: null, ScopeTable: null))
            : null;

    /// <summary>The cursor at an occurrence of the cell-backed dynamic-capacity table <paramref name="table"/> whose
    /// ELEMENT CELL is the method local <paramref name="cellLocal"/> (kb/Work PB3139) — the element a recreation's store
    /// function is handed (<c>CobolDynTable.Recreate</c>), positioned exactly as <see cref="Indexed"/> positions one it
    /// reaches by subscript: a scope of its own, its members' offsets and ordinals starting at zero. The local is named
    /// by its identity, so its root is a <see cref="LocalRootSegment"/> (kb/Work PB4380).</summary>
    public static ViewCursor AtElementCell(DataItem table, MethodLocal cellLocal)
    {
        var cell = new AccessPath([new LocalRootSegment(cellLocal, new StorageType.Cell())]);
        return new ViewCursor(new PositionConstant(0), 0, table,
            new WindowScope(cell, cell.Add(CellBackingSegment.Instance), OrdinalBase: null, Entry: null, ScopeTable: table));
    }

    /// <inheritdoc/>
    public override Place ToPlace()
    {
        int delta = Scope.StaticOffsetOf(Item) - BaseOffset;
        // ⛔ THROUGH THE ONE WINDOW BUILDER (kb/Work PB203). `Base - BaseOffset` is the entry place's
        // RUNTIME displacement with its static in-class offset removed — exactly what the builder needs,
        // because a bit member's own position is already carried in BITS by DataItem.ClassBitOffset and
        // re-deriving it from a byte expression would round a sub-byte member down to its containing byte.
        // An entry at its own static offset (a self-evaluating base equal to it) has no runtime displacement.
        Position origin = delta != 0 ? new PositionBinary(Base, PositionOperator.Add, new PositionConstant(delta)) : Base;
        Position? displacement = Base.IsSelfEvaluating && Base.ConstantValue == BaseOffset
            ? null
            : new PositionBinary(Base, PositionOperator.Subtract, new PositionConstant(BaseOffset));
        return Scope.ViewOf(Item, new PositionOffset(origin, Scope.Terms), displacement);
    }
}
