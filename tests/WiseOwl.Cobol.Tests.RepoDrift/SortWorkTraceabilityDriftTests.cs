// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ EVERY SORT/MERGE GENERAL RULE THAT SortWork.cs CITES IS TRACED TO SortWork.cs.
/// The ordering obligations live in the external merge sort, not in
/// <c>CobolSort.Sort</c> / <c>CobolSort.Merge</c>, which are one-line calls into <c>SortWork.Sequence</c>. A traceability
/// inventory row for such a rule that names the delegator (or a member that does not exist) and not SortWork.cs is
/// refused. A verdict is re-verified by reading the code its
/// row names, so a row that names only the delegator leaves the rule's real code unchecked. The rules are the ones
/// SortWork.cs cites itself (<c>§2023:14.9.24.4 GRn</c>, <c>§2023:14.9.40.4 GRn</c>), so a rule the file takes on later is
/// covered without editing this test.
/// </summary>
public sealed class SortWorkTraceabilityDriftTests
{
    private const string SortWorkPath = "src/WiseOwl.Cobol.Runtime/IO/SortWork.cs";

    [Fact]
    public void EveryStatementRuleSortWorkCites_IsARowThatNamesSortWork()
    {
        string src = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "SortWork.cs"));
        var cited = Regex.Matches(src, @"§2023:(14\.9\.(?:24|40)\.4) GR(\d+)")
            .Select(m => $"GR-{m.Groups[1].Value}-{m.Groups[2].Value}")
            .ToHashSet(StringComparer.Ordinal);
        // Non-vacuity: the two tie-break rules the store exists to keep (MERGE GR4, SORT GR3).
        Assert.Contains("GR-14.9.24.4-4", cited);
        Assert.Contains("GR-14.9.40.4-3", cited);

        var locations = TraceabilityInventory.Rows.ToDictionary(
            r => r.RuleId,
            r => r.CodeLocation,
            StringComparer.Ordinal);

        var untraced = cited.Order(StringComparer.Ordinal)
            .Where(id => !locations.TryGetValue(id, out var loc)
                || !loc.Split(';').Any(w => w.Trim().StartsWith(SortWorkPath + "#", StringComparison.Ordinal)))
            .ToList();
        Assert.True(untraced.Count == 0,
            $"SortWork.cs cites {string.Join(", ", untraced)}, but the inventory row of each names no {SortWorkPath}#<member> "
            + "in its code-location: record the member that carries the rule (scripts/spec/record_verdicts.py) and "
            + "restate the row's notes for the code it now names (kb/Work PB3339)");
    }
}
