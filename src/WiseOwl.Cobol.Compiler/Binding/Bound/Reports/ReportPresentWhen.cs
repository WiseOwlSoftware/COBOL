// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One PRESENT WHEN clause as written (ISO §2023:13.18.41 Format 1): one object, shared by the chain of every occurrence its
/// condition gates (<see cref="IReportPresence.PresentWhenClauses"/>). The condition itself is bound from
/// <see cref="ClauseSyntax.PresentWhenConditions"/>, once per occurrence of a VARYING counter it names.</summary>
/// <param name="words">The words condition-1 writes.</param>
public sealed class ReportPresentWhen(WrittenWords words)
{
    /// <summary>The words condition-1 writes: whether it names a counter.</summary>
    public WrittenWords Words { get; } = words;

    /// <summary>The §2023:13.15.3 SR16 scan (<c>ReportResolver.CheckConditionOperands</c>) refused the condition and named its rule; the
    /// procedure phase does not bind it (one verdict per refusal).</summary>
    public bool Refused { get; private set; }

    /// <summary>Record the refusal (<see cref="Refused"/>).</summary>
    internal void Refuse() => Refused = true;
}
