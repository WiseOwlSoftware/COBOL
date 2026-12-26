// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The APPLY COMMIT antecedent family: the syntax rules of the clauses and statements whose
/// antecedent is "a file subject to an APPLY COMMIT clause" are enforced in their own right (COBOL2974,
/// <c>ApplyCommitBinder.ScreenApplyCommitSubject</c>) in BOTH lanes.
/// </summary>
/// <remarks>
/// <para>⛔ WHY THIS EXISTS. If the APPLY COMMIT clause were declined (Annex A.4.3 item 2),
/// the family would be CONFORMS as vacuously satisfied and only <c>--permissive</c>, where the
/// declined clause is a warning, would reach the rules. The clause is accepted for a RELATIVE or
/// INDEXED file, so every forbidden shape is a program a user can write in the strict lane. The corpus negatives pin the
/// strict lane's refusal by code; this class pins, for both lanes, that the refusal is the rule's own (its citation in
/// the message) and that it is the only refusal: every diagnostic is the rule's.</para>
/// <para>The sources ARE the corpus fixtures, read from disk, so the forbidden shape is written once. §2023:12.4.6.4.4 GR3
/// (two files of one SAME clause both subject to commit and rollback) is a general rule, not one of these syntax
/// rules, and has no fixture here.</para>
/// </remarks>
public sealed class ApplyCommitSubjectRuleTests
{
    /// <summary>A negative fixture's program text without its <c>*&gt;</c> header comment lines.</summary>
    private static string Fixture(string name) =>
        string.Join('\n', SuiteSource.Text(name).Split('\n')
            .Where(line => !line.TrimStart().StartsWith("*>", StringComparison.Ordinal)));

    /// <summary>Each fixture's forbidden shape, over a RELATIVE file, draws its rule in the strict lane and under
    /// <c>--permissive</c> alike, and nothing else of the program is refused (the APPLY COMMIT clause itself is accepted).</summary>
    [Theory]
    [InlineData("apply-commit-open-sharing", "§2023:14.9.27.3 SR7", false)]
    [InlineData("apply-commit-open-sharing", "§2023:14.9.27.3 SR7", true)]
    [InlineData("apply-commit-lock-mode", "§2023:12.4.5.9.3 SR1", false)]
    [InlineData("apply-commit-lock-mode", "§2023:12.4.5.9.3 SR1", true)]
    [InlineData("apply-commit-same-area", "§2023:12.4.6.4.3 SR11", false)]
    [InlineData("apply-commit-same-area", "§2023:12.4.6.4.3 SR11", true)]
    [InlineData("apply-commit-read-lock", "§2023:14.9.30.3 SR5", false)]
    [InlineData("apply-commit-read-lock", "§2023:14.9.30.3 SR5", true)]
    [InlineData("apply-commit-rewrite-lock", "§2023:14.9.35.3 SR5", false)]
    [InlineData("apply-commit-rewrite-lock", "§2023:14.9.35.3 SR5", true)]
    [InlineData("write-apply-commit-with-lock", "§2023:14.9.51.3 SR22", false)]
    [InlineData("write-apply-commit-with-lock", "§2023:14.9.51.3 SR22", true)]
    [InlineData("write-apply-commit-with-no-lock", "§2023:14.9.51.3 SR22", false)]
    [InlineData("write-apply-commit-with-no-lock", "§2023:14.9.51.3 SR22", true)]
    [InlineData("apply-commit-unlock", "§2023:14.9.47.3 SR2", false)]
    [InlineData("apply-commit-unlock", "§2023:14.9.47.3 SR2", true)]
    public void ForbiddenShape_IsRefusedByItsOwnRule(string fixture, string rule, bool permissive)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Fixture(fixture), 2023, permissive, format: SuiteSource.FormatOf(fixture));
        Assert.False(ok, $"{fixture}: {rule} forbids this shape for a file subject to an APPLY COMMIT clause");
        Assert.Contains(errors, e => e.Code == "COBOL2974"
                                     && e.ToString().Contains(rule, StringComparison.Ordinal));
        Assert.All(errors.Where(e => e.Code.StartsWith("COBOL", StringComparison.Ordinal)),
            e => Assert.Equal("COBOL2974", e.Code));   // the clause is accepted: the rule is the only refusal
        Assert.DoesNotContain(warnings, w => w.Code.StartsWith("COBOL17", StringComparison.Ordinal));   // and no declined-facility warning
    }

    /// <summary>THE ARM THAT PROVES THE PROBE CAN FAIL: the SR7 fixture with its I-O-CONTROL paragraph removed — the
    /// same OPEN … SHARING on a file no APPLY COMMIT clause names — compiles in both lanes, so the refusal above is the
    /// antecedent's and not the statement's. Without the clause §2023:14.9.27.3 SR8 applies ("When file-name-1 is not subject
    /// to an APPLY COMMIT clause, … if the ALL phrase is specified on the OPEN statement, the LOCK MODE clause shall be
    /// specified"), so the arm writes the LOCK MODE clause the clause's file may not have (§2023:12.4.5.9.3 SR1).</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void WithoutTheApplyCommitClause_TheSharingPhraseIsLegal(bool permissive)
    {
        string source = string.Join('\n', Fixture("apply-commit-open-sharing").Split('\n')
            .Where(line => !line.Contains("I-O-CONTROL", StringComparison.Ordinal)
                           && !line.Contains("APPLY COMMIT", StringComparison.Ordinal))
            .Select(line => line.Replace("ORGANIZATION IS RELATIVE.", "ORGANIZATION IS RELATIVE LOCK MODE IS AUTOMATIC.",
                StringComparison.Ordinal)));
        Assert.Contains("LOCK MODE IS AUTOMATIC", source, StringComparison.Ordinal);
        var (ok, errors, _) = EditionHarness.CompileFull(source, 2023, permissive, format: SuiteSource.FormatOf("apply-commit-open-sharing"));
        EditionHarness.AssertNoDiagnostic(errors, "COBOL2974");
        Assert.True(ok, string.Join("\n", errors));
    }
}
