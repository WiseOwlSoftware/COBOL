// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── SET index assignment / arithmetic (ISO §2023:14.9.39 Formats 1-2) ──────────────────

/// <summary>A SET receiving operand, dispatched by kind.</summary>
[BoundNode]
public closed record BoundSetTarget;
/// <summary>An INDEXED BY index-name receiver: the occurrence number the cell of its declaration holds.</summary>
/// <param name="Index">The declaration the reference identifies; null for a reference whose resolution failed, which is reported.</param>
public sealed record SetIndexTarget(IndexDeclaration? Index) : BoundSetTarget
{
    /// <summary>The highest permissible occurrence number of the table the index-name is declared for: the OCCURS
    /// count, or the maximum of an OCCURS DEPENDING ON (§2002:8.4.1.2.3 GR2). The 2002 SET rules test an occurrence number against it
    /// (<see cref="WiseOwl.Cobol.Runtime.Control.DialectBehavior.SetIndexOutsideTableStored"/>).</summary>
    public int? Highest => Index?.Table.Occurs;
}
/// <summary>A data-item receiver: an index data item (USAGE INDEX, receives the value unchanged, §2023:14.9.39.4 GR2b)
/// or an integer data item (receives the occurrence number via its own PICTURE store, GR2c).</summary>
public sealed record SetPlaceTarget(Place Place) : BoundSetTarget;
