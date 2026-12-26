// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>Builds the collators the tests compare: one that differs from another in the settings a test states.</summary>
internal static class CollatorSettings
{
    /// <summary>A collator over the table of <paramref name="collator"/>, with its settings except the ones given.</summary>
    internal static Collator With(this Collator collator, CollationStrength? strength = null, AlternateHandling? alternate = null,
        MaxVariable? maxVariable = null, CaseFirst? caseFirst = null, bool? backwardsSecondary = null, bool? caseLevel = null, bool? numericOrdering = null)
    {
        CollationOptions options = collator.Options;
        return new(collator.Table, options with
        {
            Strength = strength ?? options.Strength,
            Alternate = alternate ?? options.Alternate,
            MaxVariable = maxVariable ?? options.MaxVariable,
            CaseFirst = caseFirst ?? options.CaseFirst,
            BackwardsSecondary = backwardsSecondary ?? options.BackwardsSecondary,
            CaseLevel = caseLevel ?? options.CaseLevel,
            NumericOrdering = numericOrdering ?? options.NumericOrdering,
        });
    }
}
