// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN EXTERNALIZED NAME IS FORMED AND MAPPED BY ONE FUNCTION, <see cref="ExternalizedNames"/>
/// (DOC-A.1-68). The defect this pins was two copies of one rule disagreeing: the AS literal was registered as
/// written while every CALL / CANCEL / program-address target was <c>Trim()</c>'d — in the emitted C# AND again in
/// <c>ProgramTable</c> — so <c>PROGRAM-ID. S AS "trail  "</c> could not be reached even by <c>CALL "trail  "</c>;
/// and the mapping (case ignored) was written three times (<c>ProgramTable.NameEquals</c>,
/// <c>CompilationGroupBinder.NameEq</c>, the pointer <c>SameTarget</c>s). The rule itself is pinned by value.
/// </summary>
public sealed class ExternalizedNameFormationDriftTests
{
    [Theory]
    [InlineData("  trail  ", "trail")]
    [InlineData(" Shared Two ", "Shared Two")]   // an inner space is part of the name
    [InlineData("\tTAB\t", "\tTAB\t")]            // only SPACES are padding; a tab is a character of the name
    [InlineData("   ", "")]
    [InlineData(null, "")]
    public void Form_RemovesLeadingAndTrailingSpacesOnly(string? written, string formed) =>
        Assert.Equal(formed, ExternalizedNames.Form(written));

    [Fact]
    public void Same_IgnoresCase_AndTwoNullAddressesAreTheSame()
    {
        Assert.True(ExternalizedNames.Same("sub-p", "SUB-P"));
        Assert.True(ExternalizedNames.Same(null, null));
        Assert.False(ExternalizedNames.Same(null, "SUB-P"));
        Assert.False(ExternalizedNames.Same("SUB-P", "SUB-Q"));
    }
}
