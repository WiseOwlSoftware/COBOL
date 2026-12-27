// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Every function clause 15 defines has a row in <see cref="IntrinsicCatalog"/>, which binds it to a runtime body or a compile-time fold
/// (<see cref="IntrinsicBind"/>).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class IntrinsicBindDriftTests
{
    [Fact]
    public void EveryClause15Function_HasACatalogRow()
    {
        var names = SpecClauseText.FunctionSections(File.ReadAllText(TestRepo.Specs("ISO_COBOL_2023.md"))).Select(f => f.Name).ToList();
        Assert.True(names.Count >= 90,
            $"only {names.Count} clause 15 function headings found in specs/ISO_COBOL_2023.md - the heading shape changed; fix SpecClauseText.FunctionSections, do not lower the floor.");

        var problems = new List<string>();
        foreach (string name in names)
        {
            if (!IntrinsicCatalog.TryGet(name, out _))
                problems.Add($"{name} is defined by clause 15 but IntrinsicCatalog has no row for it");
        }
        Assert.True(problems.Count == 0, "functions with no IntrinsicCatalog row:\n  " + string.Join("\n  ", problems));
    }
}
