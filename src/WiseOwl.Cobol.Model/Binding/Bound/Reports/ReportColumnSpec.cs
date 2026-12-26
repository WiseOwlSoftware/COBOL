// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>One placement of a printable item: a COLUMN clause operand (ISO §2023:13.18.14 Format 1) or, for a
/// repetition of a STEP'd repeating entry, its step-anchor placement (§2023:13.18.38.4 GR12).</summary>
/// <param name="Kind">Which datum fixes the leftmost column.</param>
/// <param name="Value">integer-1 / integer-2 / integer-3, per <paramref name="Kind"/>.</param>
/// <param name="AnchorId">The step anchor's compose-local register id; 0 for the two COLUMN-clause kinds.</param>
/// <param name="Alignment">Which edge of the item <paramref name="Value"/> names (§2023:13.18.14.4 GR6 b)–d)); only an
/// <see cref="ReportColumnKindModel.Absolute"/> operand can carry anything but the default (§2023:13.18.14.3 SR9).</param>
public readonly record struct ReportColumnSpec(
    ReportColumnKindModel Kind, int Value, int AnchorId = 0, ReportColumnAlignment Alignment = ReportColumnAlignment.Left)
{
    /// <summary>A COLUMN clause operand as written: absolute, or relative (PLUS), with the clause's alignment word
    /// (<see cref="ReportColumnAlignment.Left"/> when none is written — §2023:13.18.14.3 SR9).</summary>
    public ReportColumnSpec(bool relative, int value, ReportColumnAlignment alignment = ReportColumnAlignment.Left)
        : this(relative ? ReportColumnKindModel.Relative : ReportColumnKindModel.Absolute, value, 0, alignment) { }

    /// <summary>⛔ THE ONE LEFTMOST-COLUMN COMPUTATION of an ABSOLUTE operand (ISO §2023:13.18.14.4 GR6 b)–d)), read by
    /// the compose emitter's placement and by the bind-time line-width walk, so the two cannot place an item in
    /// different columns. LEFT: integer-1. RIGHT: integer-1 − printable-size + 1. CENTER, odd
    /// printable-size: integer-1 − ((printable-size − 1) / 2); even: (integer-1 − (printable-size / 2)) + 1 — both
    /// are integer-1 − (printable-size − 1) / 2 in truncating integer arithmetic.</summary>
    public int AbsoluteLeftmost(int printableSize) => Alignment switch
    {
        ReportColumnAlignment.Right => Value - printableSize + 1,
        ReportColumnAlignment.Center => Value - (printableSize - 1) / 2,
        _ => Value,
    };

    /// <summary>The rightmost column of an ABSOLUTE operand — GR6 b) integer-1 + printable-size − 1 for LEFT,
    /// integer-1 for RIGHT, integer-1 + (printable-size / 2) for CENTER — which GR9 makes the horizontal counter.
    /// It is the leftmost column plus the item's extent in every case (checked against GR6 d) 1. and 2.).</summary>
    public int AbsoluteRightmost(int printableSize) => AbsoluteLeftmost(printableSize) + printableSize - 1;

    /// <summary>True when the placement is NOT a fixed column number — i.e. the line needs the §2023:13.18.14.4 GR7
    /// horizontal counter. <see cref="ReportColumnKindModel.AnchorSeed"/> reads the counter; its
    /// <see cref="ReportColumnKindModel.AnchorStep"/> siblings read the anchor the seed wrote, and a step can
    /// never appear on a line without its seed, so grouping all three here is exact.</summary>
    public bool Relative => Kind is not ReportColumnKindModel.Absolute;
}
