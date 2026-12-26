// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>
/// A report group description entry's OCCURS clause — ISO §2023:13.18.38 FORMAT 3 (report-writer):
/// <c>OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON data-name-1 ] [ STEP integer-3 ]</c>.
/// <para>The entry is a REPEATING ENTRY: §2023:13.18.38.4 GR10 makes it "define integer-2 distinct report items",
/// GR11 gives every repetition the same PICTURE/VALUE/JUSTIFIED/BLANK WHEN ZERO/GROUP INDICATE effect, and GR12
/// makes the STEP phrase the interval between successive occurrences. The binder REPLAYS the entry's subtree
/// once per repetition (REPORT_WRITER_DESIGN §3.4), which is what §2023:13.18.63.4 GR21's import of GR9
/// ("causes every occurrence of the associated data item to be assigned the specified value") asks for.</para>
/// </summary>
/// <param name="Min">integer-1 (the DEPENDING minimum); 0 when the TO phrase is absent.</param>
/// <param name="Max">integer-2 — the number of repetitions the entry defines.</param>
/// <param name="DependingOperand">data-name-1 of the DEPENDING phrase as written, with its IN/OF qualifier words
/// (§2023:8.4.2.2), else null.</param>
/// <param name="Step">integer-3 of the STEP phrase, else null.</param>
public sealed record ReportOccursSpec(
    int Min, int Max, WrittenDataName? DependingOperand, int? Step)
{
    /// <summary>data-name-1, resolved post-build (the SOURCE-operand pattern) — the §2023:13.18.38.4 GR13 count, read from the
    /// occurrence <see cref="DependingOccurrence"/> selects.</summary>
    public DataItem? DependingItem { get; set; }

    /// <summary>The occurrence of data-name-1 its subscripts name, outermost table level first: COBOL-2002 admits a subscript of any form
    /// (<see cref="SubscriptedClauseOperand.OccursDependingOn"/>), read where the count is (§2002:13.16.36.3 GR13);
    /// <see cref="ClauseOccurrence.None"/> when none is written. Literals are captured with the clause, any other form bound at resolution
    /// from <see cref="ClauseSyntax.OccursDependingOperands"/>.</summary>
    public ClauseOccurrence DependingOccurrence { get; set; } = ClauseOccurrence.None;

    /// <summary>⛔ THE AXIS DECIDES WHICH HALF OF GR10 AND GR12 APPLIES, AND A STEP DISPLACES ON THAT AXIS ONLY.
    /// §2023:13.18.38.4 GR10a/GR10b and GR12a/GR12b are the COLUMN (horizontal) arms; GR10c/GR10d and GR12c/GR12d are
    /// the LINE (vertical) arms. An entry that contains, or has subordinate to it, a LINE clause repeats
    /// VERTICALLY; every other repeating entry repeats horizontally. Writing it down once is what keeps a
    /// vertical entry's integer-3 out of the horizontal displacement and vice versa.</summary>
    public ReportRepetitionAxis Axis { get; init; } = ReportRepetitionAxis.Horizontal;

    /// <summary>True for the repetitions a MULTIPLE LINE clause stands for (§2023:13.18.35.4 GR9: "functionally equivalent to" a
    /// simple OCCURS clause), false for those an OCCURS clause writes. A rule about "an OCCURS clause" (§2023:13.18.38.3
    /// SR10; §2002:13.16.36.2 SR9) reads only the written ones, because a repeating entry is "either" an OCCURS clause "or" a
    /// LINE or COLUMN clause with more than one operand (§2002:13.13.3 GR3).</summary>
    public bool FromMultipleLine { get; init; }

    /// <summary>Where data-name-1 was written — its post-build resolution reports there.</summary>
    public Editions.DiagnosticCursor DependingAt { get; init; }
}
