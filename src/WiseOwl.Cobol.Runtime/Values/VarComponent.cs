// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// One variable-length component of a <see cref="CobolVarGroup"/> carrier (ISO §2023:8.5.1.12): every fact
/// the carrier states of one component, in one value, so the carrier is one list of them and a structural operation moves
/// a component whole.
/// </summary>
/// <param name="Content">The component's current content: a dynamic-length elementary item's characters, a
/// dynamic-capacity table's occurrences concatenated at its current capacity (§2023:8.5.1.12.2's positional correspondence
/// puts the two sides' components in the same order, one for one). A nested component (one with
/// <paramref name="Elements"/>) has no character content of its own and holds the empty string.</param>
/// <param name="Elements">For a dynamic-capacity table of variable-length group elements, its occurrences'
/// own carriers in occurrence order up to its current capacity; null for every other component.</param>
/// <param name="Created">For a dynamic-capacity table of storage with the INITIALIZED phrase, the element a statement
/// creates in it at a 1-based occurrence number (its <c>CobolDynTable</c>'s creation seed, §2023:8.5.1.9.5's INITIALIZED
/// default) as a carrier in the table's element shape; null for every other component: a table without
/// the phrase included, whose created content §2023:8.5.1.9.5 leaves undefined (<c>CobolDynTable.CreatedAs</c>). The
/// storage builders state it (the emitted <c>AsVarImage</c>, <c>StorageCell.VarGroupAt</c>) only for a BY REFERENCE
/// crossing (their <c>byReference</c> argument), never for a MOVE's sender or a BY CONTENT copy, so the carrier itself says
/// which it is: <see cref="VarGroupConversion.Reshape"/> shows a storage table's occurrences past its capacity as they would
/// be created, and <see cref="VarGroupConversion.Overlay"/> creates the ones the callee stored into from it; a conversion's
/// result is a value and states none.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct VarComponent(string Content, CobolVarGroup[]? Elements = null, Func<int, CobolVarGroup>? Created = null)
{
    /// <summary>A component carried empty: a zero-length item, or a table at capacity zero.</summary>
    internal static readonly VarComponent EmptyContent = new("");

    /// <summary>A component the sending side did not carry, where one it did carry follows (<see cref="CobolVarGroup.HasDyn"/>
    /// is false for it): a missing occurrence of a fixed table of variable-length elements, whose dynamic-capacity table
    /// §2023:14.6.9.4 space-fills at an unaffected capacity.</summary>
    internal static readonly VarComponent NotCarried = new("") { Absent = true };

    /// <summary>The space-filled element of a receiving table whose elements are groups that hold national items, as a carrier in the element's
    /// shape, else null. The conversion that builds a carrier in the receiver's shape states it (<see cref="VarGroupGeometry.Blanks"/>),
    /// because the receiving store knows an element's width and not where its national positions are.</summary>
    internal CobolVarGroup? Blank { get; init; }

    /// <summary>True for <see cref="NotCarried"/>.</summary>
    internal bool Absent { get; init; }

    /// <summary>A plain component (a dynamic-length item or a table of fixed-length elements) is its content.</summary>
    /// <param name="content">The characters of the component.</param>
    [GeneratedCodeCallable]
    public static implicit operator VarComponent(string content) => new(content);
}
