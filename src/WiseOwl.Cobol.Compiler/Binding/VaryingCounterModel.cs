// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>A counter of a VARYING clause written in a data description entry (§2023:13.18.64.1: "to enable a VALIDATE statement to store different
/// occurrences of a data item in different occurrences of a destination data item, or to compare different occurrences of a data item during content
/// or relation validation"). The entry is <see cref="Item"/>, which contains an OCCURS clause (SR1); <see cref="Enclosing"/> are the counters of the
/// entries <see cref="Item"/> is subordinate to, outermost first, and <see cref="Group"/> the counters of its own clause, in the order written: a FROM
/// may name the first (SR3: "in arithmetic-expression-1 or arithmetic-expression-2 of a VARYING clause in a subordinate entry"), a BY both.
/// "If the VARYING clause is not specified in a report description entry, it is ignored during the execution of any statement other than a VALIDATE
/// statement" (GR2), so only a VALIDATE statement declares its local, once per table loop of each stage that walks the entry.</summary>
public sealed class ValidateVaryingModel : VaryingCounterModel
{
    /// <summary>The data description entry whose VARYING clause declares the counter.</summary>
    public required DataItem Item { get; init; }

    /// <summary>The counters of the entries <see cref="Item"/> is subordinate to, outermost first.</summary>
    public required IReadOnlyList<ValidateVaryingModel> Enclosing { get; init; }

    /// <summary>Every counter of <see cref="Item"/>'s clause, in the order written (this one included).</summary>
    public IReadOnlyList<ValidateVaryingModel> Group { get; set; } = [];

    /// <summary>Arithmetic-expression-1 as the declaring element bound it, in the scope of <see cref="Item"/>'s entry: null when the FROM phrase is
    /// absent or its binding was refused (reported).</summary>
    public BoundExpr? From { get; set; }

    /// <summary>Arithmetic-expression-2 as the declaring element bound it, as <see cref="From"/>.</summary>
    public BoundExpr? By { get; set; }

    /// <inheritdoc/>
    public override MethodLocal Local => new StatementLocal(StatementLocalRole.ValidateVaryingCounter, Uid);
}
