// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>A construct of a later edition whose words are user-defined words in the targeted one (ISO §2023:8.9 lists the word for the later
/// edition only). A program that does not declare the word wrote the construct, and the one message names the edition that introduced it. A
/// program that declares the word (§2023:8.3.2.1) has its name everywhere the text reads as one.</summary>
public class LaterEditionWordTests
{
    private const string Header = "identification division.\nprogram-id. later.\n";
    private const string Work = "data division.\nworking-storage section.\n01 w pic 9 value 1.\n01 v pic 9(4) value 1.\n01 x pic x(4).\nprocedure division.\np-main.\n";
    private const string Files = "environment division.\ninput-output section.\nfile-control.\n    select f assign to \"f\".\n    select g assign to \"g\".\n";
    private const string Records = "data division.\nfile section.\nfd f.\n01 r pic x.\nfd g.\n01 s pic x.\nprocedure division.\np-main.\n";

    /// <summary>The statements COMMIT and ROLLBACK (§2023:14.9.7, §2023:14.9.36), wherever the word cannot be a paragraph's header.</summary>
    [Theory]
    [InlineData("    add 1 to w\n    commit\n    display w.\n")]
    [InlineData("    display w rollback.\n")]
    [InlineData("    commit display w.\n")]
    [InlineData("    if w = 1 display \"x\" else rollback end-if.\n")]
    [InlineData("    move 1 to w commit.\n")]
    public void ACommitOrRollbackStatement_NamesItsEdition(string statements)
        => AssertIntroducedIn(2023, [85, 2002, 2014], Header + Work + statements + "    stop run.\n");

    /// <summary>The APPLY COMMIT clause (§2023:12.4.6.3), also beside a paragraph the program names COMMIT.</summary>
    [Theory]
    [InlineData("    display \"a\"\n    commit\n    stop run.\n", 2)]
    [InlineData("    display \"a\".\ncommit.\n    stop run.\n", 1)]
    public void AnApplyCommitClause_NamesItsEdition(string statements, int constructs)
        => AssertIntroducedIn(2023, [85, 2002, 2014], Header + Files + "i-o-control.\n    apply commit on f.\n" + Records + statements, constructs);

    /// <summary>The logical operators XOR and EXCLUSIVE-OR (§2023:8.8.4.11) before a parenthesized condition.</summary>
    [Theory]
    [InlineData("    if w = 1 xor (w = 2) display \"x\".\n")]
    [InlineData("    if (w = 1) exclusive-or (w = 2) display \"x\".\n")]
    public void AnExclusiveOrBeforeAParenthesis_NamesItsEdition(string statements)
        => AssertIntroducedIn(2023, [85, 2002, 2014], Header + Work + statements + "    stop run.\n");

    /// <summary>A boolean operator before a parenthesized expression (§2023:8.8.2), at the edition that has no boolean items either.</summary>
    [Fact]
    public void ABooleanOperatorBeforeAParenthesis_NamesItsEdition()
        => AssertIntroducedIn(2002, [85], Header + Work + "    compute x = b-not (x b-or x).\n    stop run.\n");

    /// <summary>The RETRY phrase of OPEN (§2023:14.7.9) with a count that is an item, or none.</summary>
    [Theory]
    [InlineData("    open output retry 3 times f g.\n")]
    [InlineData("    open output retry linage-counter times f g.\n")]
    [InlineData("    open output retry forever f.\n")]
    public void ARetryPhraseOfOpen_NamesItsEdition(string statements)
        => AssertIntroducedIn(2002, [85], Header + Files + Records.Replace("fd f.", "fd f linage is 10 lines.", StringComparison.Ordinal) + statements + "    stop run.\n");

    /// <summary>The CURSOR and CRT STATUS clauses of the SPECIAL-NAMES paragraph (§2023:12.3.7).</summary>
    [Theory]
    [InlineData("    cursor is v.\n")]
    [InlineData("    crt status is x.\n")]
    public void AScreenClauseOfSpecialNames_NamesItsEdition(string clause)
        => AssertIntroducedIn(2002, [85], Header + "environment division.\nconfiguration section.\nspecial-names.\n" + clause + Work + "    stop run.\n");

    /// <summary>The class conditions on the content of a numeric item (§2023:8.8.4.4.2), words of COBOL-2014.</summary>
    [Theory]
    [InlineData("farthest-from-zero")]
    [InlineData("nearest-to-zero")]
    [InlineData("in-arithmetic-range")]
    [InlineData("float-infinity")]
    [InlineData("float-not-a-number")]
    [InlineData("float-not-a-number-quiet")]
    [InlineData("float-not-a-number-signaling")]
    public void ANumericContentClassCondition_NamesItsEdition(string word)
        => AssertIntroducedIn(2014, [85, 2002], Header + Work + $"    if w is not {word} display \"x\".\n    evaluate true when w is {word} display \"y\" end-evaluate\n    stop run.\n", 2);

    /// <summary>The class condition BOOLEAN (§2002:8.8.4.1.3).</summary>
    [Fact]
    public void ABooleanClassCondition_NamesItsEdition()
        => AssertIntroducedIn(2002, [85], Header + Work + "    if x is boolean display \"x\".\n    stop run.\n");

    /// <summary>A class the program declares by one of these words is the class tested.</summary>
    [Theory]
    [InlineData("boolean", 85)]
    [InlineData("float-infinity", 85)]
    [InlineData("in-arithmetic-range", 2002)]
    public void AClassOfTheProgramNamedByALaterWord_IsTested(string word, int edition)
    {
        var result = EditionHarness.CompileFull(Header + $"environment division.\nconfiguration section.\nspecial-names.\n    class {word} is \"A\" thru \"C\".\n" + Work
            + $"    if x is {word} display \"x\".\n    stop run.\n", edition);
        Assert.True(result.Ok, string.Join('\n', result.Errors));
    }

    /// <summary>The PHYSICAL argument of LENGTH and of BYTE-LENGTH: the message cites the general format of each (§2014:15.46.1, §2014:15.13.1).</summary>
    [Theory]
    [InlineData("length")]
    [InlineData("byte-length")]
    public void ThePhysicalArgument_CitesBothFunctions(string function)
    {
        string source = Header + Work + $"    display function {function}(x physical)\n    stop run.\n";
        AssertIntroducedIn(2014, [2002], source);
        string error = Assert.Single(EditionHarness.CompileFull(source, 2002).Errors).ToString();
        Assert.Contains("§2014:15.46.1", error, StringComparison.Ordinal);
        Assert.Contains("§2014:15.13.1", error, StringComparison.Ordinal);
    }

    /// <summary>The LOCATION phrase of the exception-checking PERFORM (§2023:14.9.28.2 format 3), with and without its optional word.</summary>
    [Theory]
    [InlineData("    perform location display w when other exception display \"x\" end-perform.\n")]
    [InlineData("    perform with location display w when other exception display \"x\" end-perform.\n")]
    public void ALocationPhraseOfPerform_NamesItsEdition(string statements)
        => AssertIntroducedIn(2023, [2002, 2014], Header + Work + statements + "    stop run.\n");

    /// <summary>A paragraph or section named LOCATION is performed at the editions without that format, also inside an in-line PERFORM.</summary>
    [Theory]
    [InlineData("p-main.\n", "location.\n")]
    [InlineData("m section.\np-main.\n", "location section.\nl-1.\n")]
    public void AProcedureNamedLocation_IsPerformed(string first, string header)
    {
        foreach (int edition in new[] { 85, 2002, 2014 })
        {
            var result = EditionHarness.CompileFull(Header + Work.Replace("p-main.\n", first, StringComparison.Ordinal) + "    perform until w = 3 perform location display w end-perform\n    stop run.\n" + header + "    add 1 to w.\n", edition);
            Assert.True(result.Ok, $"at {edition}: {string.Join('\n', result.Errors)}");
        }
    }

    /// <summary>Every one of these words as a name of the program's own, where the edition reserves none of them.</summary>
    [Fact]
    public void AProgramThatDeclaresTheWords_KeepsItsNames()
    {
        const string source = Header + "environment division.\ninput-output section.\nfile-control.\n    select retry assign to \"f\".\n    select forever assign to \"g\".\n"
            + "data division.\nfile section.\nfd retry.\n01 r pic x.\nfd forever.\n01 s pic x.\nworking-storage section.\n"
            + "01 t.\n   05 col pic 9 occurs 3 value 1.\n   05 b-or pic 9 occurs 3 value 2.\n   05 xor pic 9 occurs 3 value 2.\n01 rollback pic 9 value 4.\n01 cursor pic 9.\n01 crt pic 9.\n"
            + "procedure division.\np-main.\n    open output retry forever\n    close retry forever\n    add col (2) to b-or (1) xor (3)\n    move rollback to cursor crt\n"
            + "    perform commit\n    go to commit.\ncommit.\n    display col (1) b-or (1) xor (3) rollback cursor\n    stop run.\n";
        var result = EditionHarness.CompileFull(source, 85);
        Assert.True(result.Ok, string.Join('\n', result.Errors));
    }

    private static void AssertIntroducedIn(int introduction, int[] below, string source, int constructs = 1)
    {
        foreach (int edition in below)
        {
            var errors = EditionHarness.CompileFull(source, edition).Errors.Select(d => d.ToString()).ToArray();
            Assert.True(errors.Length == constructs && errors.All(e => e.Contains("COBOL0900", StringComparison.Ordinal) && e.Contains($"requires COBOL-{introduction}", StringComparison.Ordinal)),
                $"at {edition}: {string.Join('\n', errors)}");
        }
    }
}
