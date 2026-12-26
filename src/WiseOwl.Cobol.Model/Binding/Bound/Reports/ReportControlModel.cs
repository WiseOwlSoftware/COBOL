// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One CONTROL clause operand (ISO §2023:13.18.16): FINAL or a (possibly qualified) data-name resolved
/// post-build to its item.</summary>
public sealed class ReportControlModel
{
    public bool IsFinal { get; init; }
    public ReportControlRef? Operand { get; init; }
    public DataItem? Item { get; set; }

    /// <summary>The place the report engine saves and compares as this operand's prior control value (ISO §2023:13.18.16.4 GR3:
    /// "the same data description as the corresponding data item"): the item's place, or - for a reference-modified operand -
    /// the §2023:8.4.3.3.4 GR5 slice of it. Filled once binding is done (<c>PlaceTablePass</c>); null for FINAL and
    /// for an operand that resolves to no place.</summary>
    public Place? Place { get; set; }

    /// <summary>The occurrence the operand's subscripts name: COBOL-2002 admits a subscript of any form on data-name-1 ("Data-name-1 may be
    /// qualified", §2002:13.16.15.2 SR3; a data-name-n is a user-defined word
    /// "including qualification and subscription if needed", §2002:5.1.3), resolved with the item (<c>ReportResolver</c>); <see cref="ClauseOccurrence.None"/> when none is written.</summary>
    public ClauseOccurrence Occurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>The subscripts of <see cref="Occurrence"/> that are read at run time, each with the variable <see cref="Place"/> reads it from
    /// (<see cref="HeldControlPosition"/>): a GENERATE or TERMINATE identifies them once, as its first act, so its save, test, swap and restore
    /// address one control data item (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3a/GR3d). Empty when every subscript is a literal.
    /// Filled with <see cref="Place"/> (<c>PlaceTablePass</c>).</summary>
    public IReadOnlyList<(HeldControlPosition Local, Position Value)> Held { get; set; } = [];

    /// <summary>The operand as written, for diagnostics and emitted comments (FINAL has no data reference).</summary>
    public string Display => IsFinal ? "FINAL" : Operand?.ToString() ?? "?";
}
