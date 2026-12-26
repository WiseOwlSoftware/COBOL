// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>A VARYING counter as one printable field sees it: the counter, and the occurrence number of its DECLARING
/// entry this field's placement lies in (§2023:13.18.64.4 GR3 — the first occurrence takes FROM, each later one adds BY).
/// <paramref name="PerPlacement"/> is set when the field's OWN entry declares the counter and repeats through a
/// multiple COLUMN clause: placement <c>j</c> of the field is then occurrence <c>Ordinal + j</c>. Every other use is
/// one fixed occurrence — the field lies inside ONE occurrence of the declaring entry.</summary>
public sealed record ReportVaryingUse(ReportVaryingModel Counter, int Ordinal, bool PerPlacement);
