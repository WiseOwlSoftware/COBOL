// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>WHERE a compiler directive may be written — the placement rules ISO §2023:7.3 states per directive.
/// One value per RULE SHAPE; a directive row names the shape and quotes its clause,
/// so the stage that judges the shape is written once and a new directive with the same restriction is one
/// <c>constructs/</c> field plus a regen, never another hand-written check.</summary>
public enum DirectivePlacementRule
{
    /// <summary>"shall not be specified within a compilation unit" — §2023:7.3.17.3 SR1 (LEAP-SECOND), §2023:7.3.21.3 SR1
    /// (PROPAGATE). A directive BETWEEN two sibling units, or before the first, is outside every unit and legal;
    /// judged on the parse tree's unit spans by <c>DirectivePlacementPass</c>.</summary>
    OutsideCompilationUnits,

    /// <summary>"may be specified only before the first IDENTIFICATION DIVISION within a compilation group" —
    /// §2023:7.3.10.3 SR1 (COBOL-WORDS). Judged on the text, where the directive's own state boundary is, by
    /// <c>DirectiveSiteProcessor</c> (<c>CompilationUnitStart</c> is the one line-level unit-start test).</summary>
    BeforeFirstCompilationUnit,

    /// <summary>"shall be specified only between clauses … and between statements" — §2023:7.3.14.3 SR1 (FLAG-02),
    /// §2023:7.3.15.3 SR1 (FLAG-14), and the ALL form of PUSH/POP (§2023:7.3.22.3 SR3, §2023:7.3.20.3 SR3). Judged on the parse
    /// tree's clause and statement spans by <c>DirectivePlacementPass</c>.</summary>
    BetweenClauses,
}

/// <summary>
/// One directive row's placement rule, rendered from the row's <c>directivePlacement</c> object in
/// <c>tests/version-matrix/constructs/</c>.
/// </summary>
/// <param name="Rule">Which rule shape.</param>
/// <param name="Citation">The ISO clause and syntax rule it comes from, e.g. <c>§2023:7.3.17.3 SR1</c>.</param>
/// <param name="Text">The rule's own words, quoted in the diagnostic — a PUSH or POP that NAMES the directive
/// (§2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2) quotes the named directive's rule here, not a paraphrase.</param>
/// <param name="Citation2014">COBOL-2014's citation of the rule, where <paramref name="Citation"/> is COBOL-2002's: a directive
/// COBOL-2023 removed.</param>
public sealed record DirectivePlacement(DirectivePlacementRule Rule, string Citation, string Text, string? Citation2014 = null)
{
    /// <summary>The rule at <paramref name="edition"/>. A COBOL-2023 citation is restated in the edition in force where the message
    /// is recorded (<see cref="EditionInfo.CitingInForce"/>).</summary>
    public string CitationAt(EditionInfo edition) =>
        edition.Cite(Citation, Citation, y2002: Citation, y2014: Citation2014 ?? Citation);
}
