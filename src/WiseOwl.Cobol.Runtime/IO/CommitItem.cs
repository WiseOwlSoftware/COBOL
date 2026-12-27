// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// Where one data item of an apply COMMIT clause is (ISO §2023:12.4.6.3), as its element's emitted <c>__CommitItems</c> answers it: the storage the
/// item occupies at the moment of the question, never a copy of its content. <see cref="SavedDataItems{TClause}"/> saves and restores that storage.
/// <para>An item the clause names is described by the working-storage, local-storage or linkage section (§2023:12.4.6.3.3 SR3), and SR9's RECORD
/// item perhaps by the file section. The compiler puts every one on a <see cref="StorageCell"/> (<c>PtrBindBasedAndAddressablesPass</c>), which holds
/// every category SR7 and SR10 admit: characters, pointers and message-tags in its slots, dynamic-length items and dynamic-capacity tables in its
/// components. So an item is an AREA of a cell (<see cref="Area"/>). A linkage item is the area of the argument it stands for (§2023:14.2.3 GR8), which
/// changes from one activation to the next. A formal parameter whose argument is no area (passed BY VALUE or BY CONTENT, or by a .NET host) is known
/// only by its carrier, and so is a formal of usage bit, whose last character the neighboring item may share (<see cref="Formal"/>).</para>
/// </summary>
[GeneratedCodeCallable]
public readonly record struct CommitItem
{
    /// <summary>The cell the item occupies positions of; null for an item known by its carrier, and for one that occupies no storage now.</summary>
    internal StorageCell? Cell { get; private init; }

    /// <summary>The item's extent in <see cref="Cell"/>.</summary>
    internal CommitExtent Extent { get; private init; }

    /// <summary>The carrier of a formal that is no whole area, or null.</summary>
    internal ManagedPointer? Carrier { get; private init; }

    /// <summary>The item is a GLOBAL item of a containing program, so its storage outlives a CANCEL of the element whose clause names it.</summary>
    internal bool OfContainer { get; private init; }

    /// <summary>The item is described by the linkage section, so its address is its argument's (§2023:14.2.3 GR8): the one kind of subject item whose
    /// address a statement can change (§2023:12.4.6.3.4 GR6).</summary>
    internal bool OfArgument { get; private init; }

    /// <summary>The item at <paramref name="offset"/> positions, and <paramref name="component"/> components, into the area <paramref name="at"/>: a
    /// record of the element or of a containing program, an area formal, or an item subordinate to one. An omitted argument's formal, and an item whose
    /// storage has ended, occupies nothing.</summary>
    /// <param name="at">The area, or null for an omitted argument.</param>
    /// <param name="offset">The 0-based position of the item in the area.</param>
    /// <param name="width">The size of the item, in characters.</param>
    /// <param name="component">The 0-based ordinal of the item's first component in the area.</param>
    /// <param name="components">How many components the item has, 0 for an item of fixed length.</param>
    /// <param name="ofContainer">Whether the item belongs to a containing program.</param>
    /// <param name="ofArgument">Whether the item is described in the linkage section.</param>
    [GeneratedCodeCallable]
    public static CommitItem Area(CellPointer? at, int offset, int width, int component, int components, bool ofContainer, bool ofArgument)
    {
        if (at is null || at.IsNull || at.Generation != at.Cell.Generation) return default;
        int start = checked((int)at.Offset + offset);
        width = Math.Min(width, at.Cell.Length - start);
        return width < 0 ? default : new CommitItem
        {
            Cell = at.Cell,
            Extent = new CommitExtent(start, width, at.DynBase + component, components),
            OfContainer = ofContainer,
            OfArgument = ofArgument,
        };
    }

    /// <summary>A formal parameter reached through <paramref name="carrier"/>: the area <paramref name="at"/> of its argument when there is one and the
    /// formal is a whole number of its characters (<paramref name="width"/> or <paramref name="components"/> is not zero), else the carrier's value.</summary>
    /// <param name="carrier">The carrier of the formal.</param>
    /// <param name="at">The area of its argument, or null.</param>
    /// <param name="width">The size of the formal, in characters.</param>
    /// <param name="components">How many components the formal has.</param>
    [GeneratedCodeCallable]
    public static CommitItem Formal(ManagedPointer carrier, CellPointer? at, int width, int components)
    {
        if (carrier.IsNull) return default;
        return at is not null && width + components > 0
            ? Area(at, 0, width, 0, components, ofContainer: false, ofArgument: true)
            : new CommitItem { Carrier = carrier, OfArgument = true, Cell = at?.Cell, Extent = new CommitExtent((int)(at?.Offset ?? 0), 0, 0, 0) };
    }

    /// <summary>A formal parameter described with the ANY LENGTH clause (§2023:13.18.2): its length is its argument's.</summary>
    /// <param name="carrier">The carrier of the formal.</param>
    /// <param name="at">The area of its argument, or null.</param>
    /// <param name="bytesPerPosition">The characters of the area one position takes: 1, or 2 for a national item.</param>
    [GeneratedCodeCallable]
    public static CommitItem AnyLengthFormal(ManagedPointer<string> carrier, CellPointer? at, int bytesPerPosition) =>
        carrier.IsNull ? default : Formal(carrier, at, carrier.Value.Length * bytesPerPosition, 0);
}

/// <summary>The positions and the components of a cell an item occupies.</summary>
internal readonly record struct CommitExtent(int Offset, int Width, int FirstComponent, int Components);
