// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The RD CODE clause (ISO §2023:13.18.12.2 — <c>CODE IS {literal-1 | identifier-1}</c>): the characters "automatically
/// placed in the first characters of each logical record written to the report file for this report" (GR1), which are
/// "not included in the descriptions of the lines in the report, but are included in the logical record size" (GR2).
/// The operand is an alphanumeric literal's characters (<see cref="Literal"/>) or an identifier, evaluated by the engine at each body
/// group (GR3): the BASE item a data-name names is <see cref="Item"/> (the data-phase SR2 screen's subject) and the value the engine
/// reads is <see cref="Value"/> (procedure phase, the ONE sending-operand resolution, from <see cref="ClauseSyntax.CodeIdentifiers"/>).</summary>
public sealed class ReportCodeModel
{
    /// <summary>literal-1's characters, decoded (concatenation folded, hexadecimal format decoded), or those of a function-identifier
    /// the binder folded; null for every other identifier-1.</summary>
    public string? Literal { get; set; }

    /// <summary>The clause's operand as written, for diagnostics.</summary>
    public required string Written { get; init; }

    /// <summary>How many character positions the code occupies at the start of every logical record — literal-1's
    /// length, or identifier-1's (fixed: SR2 excludes every variable-length shape). 0 until resolved.</summary>
    public int Length { get; set; }

    /// <summary>The resolved base item of identifier-1 (data bind); null for literal-1, an identifier that names no data item of the
    /// element (a function, an object property, a temporary item of any format) and a refused operand.</summary>
    public DataItem? Item { get; set; }

    /// <summary>True once identifier-1 was refused (reported): it is neither bound nor sized.</summary>
    public bool Refused { get; set; }

    /// <summary>identifier-1 as the place the engine reads at each evaluation (§2023:13.18.12.4 GR3), resolved in the
    /// procedure phase; null for literal-1 or a refused operand.</summary>
    public Place? Value { get; set; }

    /// <summary>The operand-evaluation steps <see cref="Value"/> needs before each read — the store of a subscript a
    /// function computes — or null.</summary>
    public IReadOnlyList<BoundStatement>? Steps { get; set; }
}
