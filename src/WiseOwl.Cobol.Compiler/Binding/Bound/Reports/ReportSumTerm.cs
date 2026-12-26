// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>ONE <c>SUM OF addend… [UPON data-name-2…]</c> group of a SUM clause (ISO §2023:13.18.54.2 — the general
/// format's outer brace repeats, and §2023:13.18.54.3 SR1 says so: "The whole clause is referred to as a SUM clause
/// even though the SUM keyword may appear more than once"). The UPON phrase belongs to ITS group: §2023:13.18.54.4
/// GR7c2 adds an addend "whenever any GENERATE statement is executed for a detail referenced by the UPON
/// phrase", so two groups with different UPON lists accumulate on different GENERATEs into the ONE counter
/// §2023:13.18.54.4 GR1 gives the entry.</summary>
public sealed class ReportSumTerm
{
    public List<ReportSumAddend> Addends { get; } = [];
    /// <summary>The group's UPON operands (GR7c2); empty = no UPON phrase (GR7c1 — every GENERATE).</summary>
    public List<ReportDetailRef> Upon { get; } = [];
}
