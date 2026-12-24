// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text.Json;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DESCRIPTION OF AN ITEM DOES NOT DEPEND ON THE EDITION THAT COMPILES IT (kb/Work PB9238), because it is compared with a description that
/// another compilation wrote for another edition; the edition of the statement that asks decides which facts are compared. COBOL-2023 compares the
/// STRONG phrase and the ALIGNED clause of two type declarations (§2023:8.5.3.1: "both have the same presence or absence of the EXTERNAL clause and
/// the STRONG phrase", "the same ALIGNED, ..."); COBOL-2002 and COBOL-2014 do not (§2002:8.5.3, §2014:8.5.3).
/// </summary>
public sealed class EditionFreeDescriptionTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OUTERP.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T-REC IS TYPEDEF STRONG.
                  05 N PIC 9(4).
                  05 B1 PIC 1(3) USAGE BIT ALIGNED.
                  05 B2 PIC 1(3) USAGE BIT.
               01 T-PTR IS TYPEDEF USAGE POINTER TO T-REC.
               01 REC TYPE T-REC.
               01 PTR TYPE T-PTR.
               01 EDITED PIC ZZ9.99.
               01 BITS PIC 1(8) USAGE BIT ALIGNED.
               01 OREF USAGE OBJECT REFERENCE.
               01 GRP.
                  05 G1 PIC X(3).
               PROCEDURE DIVISION.
                   GOBACK.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. INNERP.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T-REC IS TYPEDEF.
                  05 N PIC 9(4).
                  05 B1 PIC 1(3) USAGE BIT.
                  05 B2 PIC 1(3) USAGE BIT.
               01 REC TYPE T-REC.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM INNERP.
               END PROGRAM OUTERP.
        """;

    private static ActivationDescription Description(int edition, string unit, string name) => ActivationDescriptions.Of(
        RepositoryCodecTests.Bind(Source, edition).Units.Single(u => u.Name == unit).Data.Forest.WorkingStorageRoots.Single(r => r.CobolName == name),
        classes: null)!;

    [Theory]
    [InlineData("REC")]
    [InlineData("PTR")]
    [InlineData("EDITED")]
    [InlineData("BITS")]
    [InlineData("OREF")]
    [InlineData("GRP")]
    public void OneItem_HasOneDescription_AtEveryEdition(string name)
    {
        string of2023 = JsonSerializer.Serialize(Description(2023, "OUTERP", name));
        Assert.Equal(of2023, JsonSerializer.Serialize(Description(2014, "OUTERP", name)));
        Assert.Equal(of2023, JsonSerializer.Serialize(Description(2002, "OUTERP", name)));
    }

    [Fact]
    public void AStrongAndAWeakDeclaration_AreOneType_ByTheRuleOfTheEditionThatAsks()
    {
        // Whichever editions compile the two, the relation answers by the one that asks.
        foreach (int first in new[] { 2002, 2014, 2023 })
            foreach (int second in new[] { 2002, 2014, 2023 })
            {
                string? strong = Description(first, "OUTERP", "REC").StrongType, weak = Description(second, "INNERP", "REC").StrongType;
                Assert.True(TypeIdentityText.Same(strong, weak, ConformanceClauses.Iso2002));
                Assert.True(TypeIdentityText.Same(strong, weak, ConformanceClauses.Iso2014));
                Assert.False(TypeIdentityText.Same(strong, weak, ConformanceClauses.Iso2023));
            }
    }

    /// <summary>The run time's one fact and the compiler's two agree, so the typed statement and the universal one answer alike.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheRunTimeAndTheCompiler_CompareTheSameFacts(int year)
    {
        var edition = WiseOwl.Cobol.Editions.EditionInfo.Of(year);
        bool compares = ConformanceChapter.Of(edition).ComparesStrongAndAligned;
        Assert.Equal(edition.TypeEquivalenceComparesStrongAndExternal, compares);
        Assert.Equal(edition.ClauseIdentityComparesAligned, compares);
    }

    [Theory]
    [InlineData("T|0:8{complete ", "T|0:8{complete ")]                       // a currency string's own characters are no mark
    [InlineData("T|0:8{complete 0123}", "T|0:8{complete 0123}")]
    public void TextThatIsNoMark_StaysInTheIdentity(string text, string common) => Assert.Equal(common, TypeIdentityText.Common(text));
}
