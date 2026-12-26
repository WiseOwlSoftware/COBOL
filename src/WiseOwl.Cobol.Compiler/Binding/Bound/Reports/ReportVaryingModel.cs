// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One report VARYING counter (ISO §2023:13.18.64) — the temporary integer data item an ENTRY containing a
/// VARYING clause establishes (GR1). It is declared by its ENTRY, not by the printable leaf that happens to sit
/// under it, so a group entry's counter exists and a subordinate entry can name it (§2023:13.18.64.3 SR2: "This
/// definition of data-name-1 may be referenced only within the current entry or a subordinate entry"; SR3 lets a
/// subordinate entry's FROM and BY name it too). One instance is made per WRITTEN entry per enclosing repetition,
/// because GR3's "first occurrence" restarts with every occurrence of an enclosing repeating entry:
/// its occurrences are the repetitions of the declaring entry within ONE enclosing occurrence.
/// <para>The counter name, and the FROM/BY expressions (<see cref="ClauseSyntax.VaryingCounters"/>, bound to <see cref="From"/>/
/// <see cref="By"/> in the procedure phase through the ONE expression binder, with <see cref="Enclosing"/> and
/// <see cref="Group"/> in scope; null = the GR3 default 1).</para></summary>
public sealed class ReportVaryingModel : VaryingCounterModel
{
    public BoundExpr? From { get; set; }
    public BoundExpr? By { get; set; }

    /// <summary>The compose-local holding the counter, by its identity (<see cref="MethodLocal"/>): the
    /// local a reference to this counter reads (<see cref="BoundVaryingCounterRef.Counter"/>), named by the backend that
    /// declares it.</summary>
    public override MethodLocal Local => new StatementLocal(StatementLocalRole.ReportVaryingCounter, Uid);

    /// <summary>The report group description entry whose VARYING clause declares the counter.</summary>
    public required ReportEntry Entry { get; init; }

    /// <summary>Every counter of the declaring entry, in clause order (§2023:13.18.64.2 — one clause names several).</summary>
    public IReadOnlyList<ReportVaryingModel> Group { get; set; } = [];

    /// <summary>The counters of the entries ENCLOSING the declaring entry, outermost first — the names §2023:13.18.64.3 SR3
    /// lets this counter's FROM and BY reference ("arithmetic-expression-1 or arithmetic-expression-2 of a VARYING
    /// clause in a subordinate entry").</summary>
    public IReadOnlyList<ReportVaryingModel> Enclosing { get; init; } = [];

    /// <summary>The BY expression names a counter of the SAME entry (§2023:13.18.64.3 SR3: "may be referenced in
    /// arithmetic-expression-2 of the same VARYING clause"), so occurrence n is not FROM + n × BY: each step adds a
    /// BY evaluated against the counters as the previous step left them (GR3 b), a running recurrence.</summary>
    public bool Recurrent { get; init; }

    /// <summary>The FROM/BY expressions have been bound (they are shared by every field the counter reaches).</summary>
    public bool Bound { get; set; }

    /// <summary>The counters <paramref name="expression"/>, the words of this counter's FROM or BY, names: those §2023:13.18.64.3 SR3 lets it name
    /// (<see cref="Enclosing"/> and <see cref="Group"/>; SR2 gives no two of them one name). This counter has a value only where each of them has.</summary>
    internal IEnumerable<ReportVaryingModel> NamedBy(WrittenWords? expression) =>
        expression is null ? [] : Enclosing.Concat(Group).Where(c => expression.Contains(c.Name));
}
