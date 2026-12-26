// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── SET index assignment / arithmetic (ISO §2023:14.9.39 Formats 1–2; DESIGN §3.5/§12.3) ──────────────────

/// <summary>A SET receiving operand, dispatched by kind (the design's §12.3 rule).</summary>
[BoundNode]
public closed record BoundSetTarget;
/// <summary>An INDEXED BY index-name receiver — its C# <c>long</c> occurrence-number field.</summary>
/// <param name="IndexField">The C# <c>long</c> cell holding the occurrence number.</param>
/// <param name="Highest">The highest permissible occurrence number of the table the index-name is declared for — the OCCURS
/// count, or the maximum of an OCCURS DEPENDING ON (§2002:8.4.1.2.3 GR2) — null for an inert reference whose
/// resolution already failed. The 2002 SET rules test an occurrence number against it
/// (<see cref="WiseOwl.Cobol.Runtime.DialectBehavior.SetIndexOutsideTableStored"/>).</param>
public sealed record SetIndexTarget(string IndexField, int? Highest = null) : BoundSetTarget;
/// <summary>A data-item receiver: an index data item (USAGE INDEX — receives the value unchanged, §2023:14.9.39.4 GR2b)
/// or an integer data item (receives the occurrence number via its own PICTURE store, GR2c).</summary>
public sealed record SetPlaceTarget(Place Place) : BoundSetTarget;
