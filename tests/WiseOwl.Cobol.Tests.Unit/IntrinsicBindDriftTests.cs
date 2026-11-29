// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY FUNCTION CLAUSE 15 DEFINES IS CATALOGUED <see cref="IntrinsicBind.Runtime"/> OR <see cref="IntrinsicBind.Fold"/>,
/// NEVER <see cref="IntrinsicBind.Deferred"/> (kb/Work PB6344): the renderer keeps Deferred only as a never-hit backstop, and
/// <c>IntrinsicCatalog.Build</c>'s block headings state that no row binds it. A block heading that said "Deferred otherwise"
/// over rows that were all live stood unchecked; this test is what holds the heading true.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class IntrinsicBindDriftTests
{
    [Fact]
    public void EveryClause15Function_BindsRuntimeOrFold()
    {
        var names = SpecClauseText.FunctionSections(File.ReadAllText(TestRepo.Specs("ISO_COBOL_2023.md"))).Select(f => f.Name).ToList();
        Assert.True(names.Count >= 90,
            $"only {names.Count} clause 15 function headings found in specs/ISO_COBOL_2023.md - the heading shape changed; fix SpecClauseText.FunctionSections, do not lower the floor.");

        var problems = new List<string>();
        foreach (string name in names)
        {
            if (!IntrinsicCatalog.TryGet(name, out var sig))
                problems.Add($"{name} is defined by clause 15 but IntrinsicCatalog has no row for it");
            else if (sig.Bind is not (IntrinsicBind.Runtime or IntrinsicBind.Fold))
                problems.Add($"{name} binds {sig.Bind}: a catalogued function binds Runtime (a runtime body) or Fold (a compile-time fold)");
        }
        Assert.True(problems.Count == 0, "IntrinsicCatalog rows that are not live:\n  " + string.Join("\n  ", problems));
    }
}
