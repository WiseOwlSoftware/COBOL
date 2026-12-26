// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The three formats of the report group description entry, numbered as ANSI X3.23-1985 numbers them (§1985:XIII.3.9.2),
/// each with its own rule for the entry's data-name (§1985:XIII.3.9.3): format 1, the level 1 entry of a report group, whose
/// data-name serves the uses SR5 lists; format 2, a group entry subordinate to it, whose data-name "may be used only to qualify a
/// sum counter reference" (SR7); format 3, an elementary entry, whose data-name "may be referenced only if the entry defines a sum
/// counter" (SR10d). The 2023 text states one rule for all three (§2023:13.15.3 SR7), so only a COBOL-85 message asks it
///.</summary>
public enum ReportEntryFormat
{
    /// <summary>Format 1: the level 1 entry that begins a report group.</summary>
    ReportGroup = 1,

    /// <summary>Format 2: a group entry below level 1.</summary>
    Group = 2,

    /// <summary>Format 3: an elementary entry.</summary>
    Elementary = 3,
}
