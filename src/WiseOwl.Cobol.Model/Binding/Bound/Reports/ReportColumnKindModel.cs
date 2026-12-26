// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>How one placement of a printable item fixes its leftmost column.</summary>
public enum ReportColumnKindModel
{
    /// <summary>COLUMN NUMBER integer-1: the leftmost character stands in that column (ISO §2023:13.18.14.4 GR1/GR2).</summary>
    Absolute,
    /// <summary>COLUMN PLUS integer-2: integer-2 columns right of the line's horizontal counter (GR8).</summary>
    Relative,
    /// <summary>The first repetition of a STEP'd repeating entry (ISO §2023:13.18.38.4 GR12): placed like
    /// <see cref="Relative"/>, and its leftmost column is remembered in the entry's step anchor.</summary>
    AnchorSeed,
    /// <summary>A later repetition of a STEP'd repeating entry: "integer-3 columns to the right of the column
    /// they occupy in the preceding occurrence" (ISO §2023:13.18.38.4 GR12b), the anchor advanced by integer-3. The
    /// anchor, not the horizontal counter, is the datum, because GR12 measures from the preceding occurrence's
    /// leftmost column while the counter holds the last placed item's rightmost (§2023:13.18.14.4 GR9).</summary>
    AnchorStep,
}
