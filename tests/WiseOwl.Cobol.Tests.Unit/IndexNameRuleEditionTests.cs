// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>COBOL1637's citations name the clause of the edition compiled at, never the §2023 one at 2002 and 2014
/// (kb/Work PB6488). The clauses were each checked with <c>scripts/spec/cite.py --check</c> in their own edition.</summary>
public sealed class IndexNameRuleEditionTests
{
    [Theory]
    [InlineData(85, "§1985:VI.5.8.3 SR13", "the formats of the 1985 standard", "§1985:IV.4.3.8.4.3 SR2", "§1985:VI.5.8.3 SR13")]
    [InlineData(2002, "§2002:8.4.2.1.1", "§2002:13.16.36.2 SR7", "§2002:8.4.2.3.2 SR4", "§2002:8.8.1 names no index-names")]
    [InlineData(2014, "§2014:8.4.2.1.1", "§2014:13.18.38.2 SR7", "§2014:8.4.2.3.2 SR4", "§2014:8.8.1 names no index-names")]
    [InlineData(2023, "§2023:8.4.3.1.2", "§2023:13.18.38.3 SR7", "§2023:8.4.3.3.3 SR4", "§2023:8.8.1.1 names no index-names")]
    public void EachEdition_CitesItsOwnClause(int year, string notAnIdentifier, string contexts, string refMod, string notArithmetic)
    {
        var e = EditionInfo.Of(year);
        Assert.Equal(notAnIdentifier, e.NotAnIdentifier());
        Assert.Equal(contexts, e.Contexts());
        Assert.Equal(refMod, e.ReferenceModificationBounds());
        Assert.Equal(notArithmetic, e.NotArithmetic());
    }
}
