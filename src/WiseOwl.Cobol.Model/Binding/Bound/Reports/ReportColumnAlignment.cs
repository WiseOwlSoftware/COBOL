// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The COLUMN clause's alignment word (ISO §2023:13.18.14.2 Format 1, §2023:13.18.14.4 GR6 b)–d)): which edge of the
/// printable item integer-1 names. LEFT is assumed when none is written and an operand is absolute (§2023:13.18.14.3 SR9).</summary>
public enum ReportColumnAlignment { Left, Center, Right }
