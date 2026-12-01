// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE ONE READER OF "WHICH PROCEDURES DOES THIS SORT OR MERGE STATEMENT NAME" (kb/Work PB6393): a file SORT's INPUT and
/// OUTPUT PROCEDURE (§2023:14.9.40.4 GR10, GR11) and a MERGE's OUTPUT PROCEDURE (§2023:14.9.24.4), for a bound statement and for one
/// the binder REFUSED whose phrases still named resolved procedures (<see cref="RefusedSortMerge"/>, kb/Work PB5496). The static
/// range model (<see cref="ProcedureReach.ReturningTransfersIn"/>) and the procedure-region rules
/// (<c>Validation.ProcedureRangeRules</c>) both enumerate through it, so a new procedure-bearing form, or a second refused-statement
/// form, is added once. It reads ONE statement; the caller walks the nesting.</summary>
internal static class SortMergeProcedureRanges
{
    /// <summary>The procedures <paramref name="s"/> itself names, each with its file and whether it is an INPUT procedure.</summary>
    public static IEnumerable<(PcRange Range, FileModel File, bool Input)> Of(BoundStatement s)
    {
        switch (s)
        {
            case BoundSort so:
                if (so.InputProcedure is { } ip) yield return (ip, so.File, true);
                if (so.OutputProcedure is { } op) yield return (op, so.File, false);
                break;
            case BoundMerge mg:
                if (mg.OutputProcedure is { } mop) yield return (mop, mg.File, false);
                break;
            case BoundRejected { RefusedSortMerge: { } rf }:
                if (rf.Input is { } rip) yield return (rip, rf.File, true);
                if (rf.Output is { } rop) yield return (rop, rf.File, false);
                break;
        }
    }
}
