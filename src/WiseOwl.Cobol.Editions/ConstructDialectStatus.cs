// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Editions;

/// <summary>A construct's availability at a targeted edition (the registry's verdict shape).</summary>
public enum ConstructAvailability
{
    /// <summary>Valid at the edition, no flag.</summary>
    Available,
    /// <summary>Newer than the edition: introduction gating (COBOL0900 band; error on both axes).</summary>
    NotYetIntroduced,
    /// <summary>Removed by the edition: an error, or a warning where the compilation accepts it
    /// (<see cref="EditionSeverityPolicy.For(ConstructAvailability, EditionInfo, bool)"/>).</summary>
    Removed,
    /// <summary>Obsolete at the edition (ISO §2023:4.2.13 over Annex F.2; at 1985 §1985:C.1), in force, and a warning always (0903).</summary>
    Obsolete,
    /// <summary>Archaic at the edition (§2002:3.1.10 over Annex G.1; §2014:F.1; ISO §2023:4.2.12 over Annex F.1), in force, kept
    /// with no schedule for its removal, and a warning always (0903, worded "archaic"). COBOL-85 has no archaic category.</summary>
    Archaic,
}

/// <summary>
/// One construct's per-edition dialect status:
/// the in-code rendering of a <c>tests/version-matrix/constructs/</c> row, the canonical catalogue; the
/// drift test (<c>ConstructRegistryDriftTests</c>) asserts registry↔json equality both directions, so a gate
/// cannot land without its matrix row nor a row without its registry entry.
/// </summary>
/// <param name="Id">The construct catalogue row id.</param>
/// <param name="Display">Human name used in diagnostics.</param>
/// <param name="IntroducedIn">First edition that has the construct (85/2002/2014/2023).</param>
/// <param name="RemovedIn">First edition that removed it (null = never).</param>
/// <param name="ObsoleteIn">First edition whose obsolete list names it (null = never; drives 0903). An element an edition lists
/// as archaic is <see cref="ArchaicIn"/>'s, and one that moves from the archaic list to the obsolete one carries both.</param>
/// <param name="DiagnosticCode">The code its gate emits (where a refusal still surfaces as a raw parse error, the code the
/// gate is meant to carry).</param>
/// <param name="Citation">The ISO rule the row rests on, said for the user, and nothing else: the text is copied into the
/// user-visible edition-gate diagnostic, so it names no code member, grammar rule, wave, implementation status, diagnostic
/// code, VCR row or register remark (the row's <c>vcr</c> and <c>description</c> fields keep those). <c>scripts/spec/audit_code_citations.py</c> (CONSTRUCT-CODE) refuses one that does.</param>
public sealed record ConstructDialectStatus(
    string Id, string Display, int IntroducedIn, int? RemovedIn, int? ObsoleteIn,
    string DiagnosticCode, string Citation)
{
    /// <summary>
    /// The ISO §2023:7.3 compiler-directive WORDS this row gates: empty for every non-directive row, and the
    /// reason the preprocessor needs no hand-kept directive list. One row per §2023:7.3.x clause;
    /// a clause whose construct spans several words (§2023:7.3.16's IF/ELSE/END-IF, §2023:7.3.13's
    /// EVALUATE/WHEN/END-EVALUATE) carries them all, because a bare <c>&gt;&gt;ELSE</c> is not a directive of
    /// its own. <see cref="WiseOwl.Cobol.Editions.CompilerDirectiveCatalog"/> inverts this into the word → row map
    /// the text-manipulation stage gates on, so adding a directive is one the construct catalogue row plus a regen,
    /// never an edit to a set of strings that carries no edition.
    /// </summary>
    public IReadOnlyList<string> DirectiveWords { get; init; } = [];

    /// <summary>For a row that relaxes a COBOL-85 restriction (a form the 1985 text has and forbids, freed from 2002 on: the areas
    /// of the reference format, the GLOBAL clause in the linkage section, the Annex F.2 relaxations), the 1985 rule an 85 program
    /// writing the construct breaks, in the edition form (<c>§1985:X.4.6.3 SR1</c>). <see cref="ConstructRegistry.Check"/> cites it
    /// at <c>--std 85</c> in place of <see cref="Citation"/>, so the refusal names the rule of the edition in force.
    /// Null on a row whose construct the 1985 text does not have at all (an introduction), whose refusal cites
    /// the edition where it begins. <c>ConstructRegistryDriftTests.EveryRelaxationRow_CitesIts1985RuleAt85</c> refuses a
    /// relaxation row whose 85 message cites no 1985 rule.</summary>
    public string? Rule1985 { get; init; }

    /// <summary><see cref="Rule1985"/>'s COBOL-2002 twin, for a row introduced after 2002 that relaxes a rule the 2002 text has (the
    /// zero-length literal, §2002:8.3.1.2.1.2 SR1): <see cref="ConstructRegistry.Check"/> cites it at <c>--std 2002</c>. Null where the
    /// 2002 text has no such rule.</summary>
    public string? Rule2002 { get; init; }

    /// <summary><see cref="Rule2002"/>'s COBOL-2014 twin, for a row introduced in 2023.</summary>
    public string? Rule2014 { get; init; }

    /// <summary><see cref="Citation"/> in the text of COBOL-2002, on a row that COBOL-2002 introduces or flags and whose
    /// <see cref="Citation"/> names another edition's rule: a refusal cites the text of the edition it names,
    /// and one that says "requires COBOL-2002" names that one. Null where
    /// <see cref="Citation"/> serves.</summary>
    public string? Citation2002 { get; init; }

    /// <summary><see cref="Citation2002"/>'s COBOL-2014 twin.</summary>
    public string? Citation2014 { get; init; }

    /// <summary>The row's citation in the text of <paramref name="edition"/>.</summary>
    [EditionDerived]
    public string CitationAt(EditionInfo edition) =>
        edition.Cite(Citation, Citation, y2002: Citation2002 ?? Citation, y2014: Citation2014 ?? Citation);

    /// <summary>The first edition whose archaic list names the construct (§2002:G.1, §2014:F.1, §2023:F.1; null = never): from it the
    /// gate flags each use COBOL0903 worded "archaic", until <see cref="ObsoleteIn"/> (the obsolete wording) or
    /// <see cref="RemovedIn"/>. The two lists are kept apart because each edition's text keeps them apart (§2002:3.1.10 and
    /// §2023:4.2.12 against §2023:4.2.13): an archaic element has no removal schedule, an obsolete one is to be removed.</summary>
    public int? ArchaicIn { get; init; }

    /// <summary>What a construct that an edition removed and that has no effect on the program is to the compiled program (a comment, a clause
    /// about labels no file has), worded to follow "Accepted:"; null on every other row. Nothing the program does is lost by accepting
    /// such a construct, so every compilation but a strict one accepts it with a warning
    /// (<see cref="EditionSeverityPolicy.For(ConstructAvailability, EditionInfo, bool)"/>). A removed construct that has an effect
    /// (ALTER, STOP with a literal, a debugging line, OPEN REVERSED, the RERUN form that writes a file) has none.</summary>
    public string? WithoutEffect { get; init; }

    /// <summary>
    /// The operand syntax of the §2023:7.3 directive this row gates: the column beside <see cref="DirectiveWords"/>
    /// that says which words may follow the directive word, rendered from the row's
    /// <c>directiveOperand</c> object. Null on every non-directive row, and on no directive row:
    /// <c>CompilerDirectiveCatalogDriftTests</c> asserts that every directive row has one, so no directive's operand is
    /// left unchecked without the row saying so.
    /// </summary>
    public DirectiveOperandSyntax? DirectiveOperand { get; init; }

    /// <summary>The §2023:7.3 directive's placement rule, when its syntax rules say where it may not (or may only) be
    /// written: rendered from the row's <c>directivePlacement</c> object. Null on
    /// every row whose directive may be written anywhere §2023:7.3.3 SR8 allows. A <c>&gt;&gt;PUSH</c> or
    /// <c>&gt;&gt;POP</c> naming the directive inherits the rule (§2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2).</summary>
    public DirectivePlacement? Placement { get; init; }

    /// <summary>The row's edition window (<see cref="IntroducedIn"/>, <see cref="RemovedIn"/>, <see cref="ObsoleteIn"/>, <see cref="ArchaicIn"/>): its
    /// availability at an edition and the verdict its gate reports are the window's, the same for every catalog that carries
    /// one.</summary>
    public EditionWindow Window => new(IntroducedIn, RemovedIn, ObsoleteIn, ArchaicIn);
}
