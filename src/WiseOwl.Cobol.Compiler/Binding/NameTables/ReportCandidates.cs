// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What a report-section name identified when the name, as written, may reach several entries (docs/rearchitecture/
/// DESIGN-listing.md section 6.7.1, "Step 6b, slice 5"): every candidate the written qualifiers reach, in declaration order, narrowed
/// to the nearest declaring source element where the class is ranked so (§2023:8.4.6.2.1 GR3). The class's own funnel decides what
/// two or more candidates mean (§2023:8.4.2.2.3 SR1's ambiguity, worded at the reference), so it is no identification until the funnel
/// has one, and listing step 7b records an occurrence only for a single candidate (as for <see cref="ProcedureCandidates"/>).</summary>
internal sealed record ReportCandidates<T>(IReadOnlyList<T> Hits, IReadOnlyList<SymbolId> Ids) : ICandidateEntries;
