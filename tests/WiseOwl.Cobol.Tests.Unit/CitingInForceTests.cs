// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB7540 (docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a): a diagnostic cites the rule of the edition in force. A message that
/// cites a 2023 rule which COBOL-2002 or COBOL-2014 prints in the same words under the same subject cites that edition's number
/// for it there (<see cref="EditionInfo.CitingInForce"/>); a message any of whose 2023 numbers that edition does not have in the
/// same words is left whole, for its site to choose its words by edition.
/// </summary>
public sealed class CitingInForceTests
{
    // "A given class name shall not appear more than once in an INHERITS clause." is §2023:11.3.3 SR7, §2014:11.3.2 SR7 and
    // §2002:11.2.2 SR8 (2002's syntax rules of the INHERITS clause hold one more rule before it).
    private const string Inherits = "a given class name shall not appear more than once in an INHERITS clause";

    [Theory]
    [InlineData(2002, $"{Inherits} (ISO §2002:11.2.2 SR8)")]
    [InlineData(2014, $"{Inherits} (ISO §2014:11.3.2 SR7)")]
    [InlineData(2023, $"{Inherits} (ISO §2023:11.3.3 SR7)")]
    [InlineData(85, $"{Inherits} (ISO §2023:11.3.3 SR7)")]
    public void ARuleInTheSameWords_IsCitedByTheEditionInForce(int year, string expected) =>
        Assert.Equal(expected, EditionInfo.Of(year).CitingInForce($"{Inherits} (ISO §2023:11.3.3 SR7)"));

    /// <summary>The ADD statement's syntax rules 3 and 5 keep their numbers and words in both earlier editions
    /// (§2002:14.8.3.2, §2014:14.9.3.2), so a chain of them is one citation of that edition's clause.</summary>
    [Theory]
    [InlineData(2002, "(ISO §2002:14.8.3.2 SR3, SR5)")]
    [InlineData(2014, "(ISO §2014:14.9.3.2 SR3, SR5)")]
    public void AChainOfRules_IsCitedInTheOneClauseOfTheEditionInForce(int year, string expected) =>
        Assert.Equal(expected, EditionInfo.Of(year).CitingInForce("(ISO §2023:14.9.3.3 SR3, SR5)"));

    /// <summary>A clause cited without a rule is cited by its number under the same headings: the screen section is
    /// §2002:13.8 and §2014:13.9.</summary>
    [Theory]
    [InlineData(2002, "the screen section (§2002:13.8)")]
    [InlineData(2014, "the screen section (§2014:13.9)")]
    public void AClause_IsCitedUnderTheSameHeadings(int year, string expected) =>
        Assert.Equal(expected, EditionInfo.Of(year).CitingInForce("the screen section (§2023:13.9)"));

    /// <summary>The USAGE clause's SR14 (§2023:13.18.60.3) is not printed in the same words at 2002 or 2014; a message that
    /// cites it beside a rule that IS (11.3.3 SR7) is left whole, never half in one edition's numbers and half in another's.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void AMessageWithAnyUnderivableCitation_IsLeftWhole(int year)
    {
        const string message = "(ISO §2023:13.18.60.3 SR14; §2023:11.3.3 SR7)";
        Assert.Equal(message, EditionInfo.Of(year).CitingInForce(message));
    }

    /// <summary>A rule number written outside a citation is a number of 2023's clause; rewriting the citation beside it
    /// would point that number at another edition's rule, so the message is left whole.</summary>
    [Theory]
    [InlineData("the INHERITS clause (§2023:11.3.3) forbids it by SR7")]
    [InlineData("see Annex A.4.2 and §2023:13.9")]
    [InlineData("Format 3 of the SET statement (§2023:13.9)")]
    public void AMessageThatNumbersAnythingElseIn2023sTerms_IsLeftWhole(string message) =>
        Assert.Equal(message, EditionInfo.Of(2002).CitingInForce(message));

    /// <summary>A citation of another edition is the site's own choice, kept as written.</summary>
    [Fact]
    public void AnotherEditionsCitation_IsKept() =>
        Assert.Equal("(§2014:11.3.2 SR7; §2002:11.2.2 SR8)",
            EditionInfo.Of(2002).CitingInForce("(§2014:11.3.2 SR7; §2023:11.3.3 SR7)"));
}
