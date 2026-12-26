// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions.Diagnostics;

/// <summary>
/// Which of the standard's two "need not implement" annexes lists the language element a DECLINED-FACILITY
/// diagnostic refuses or warns about. This is the datum that DECIDES which clause licenses the posture, which free text inside <see cref="DiagnosticDescriptor.Title"/> and
/// <see cref="DiagnosticDescriptor.IsoSection"/> cannot: there a §2023:4.2.6 written at an Annex A.4 site is a REAL citation
/// quoting REAL text that answers a DIFFERENT question, so <c>audit_code_citations.py --check</c> passes and the
/// wrong clause propagates into the next comment, golden and DEVLOG paragraph that inherits it.
///
/// <para>⛔ THE TWO CLAUSES ARE NOT INTERCHANGEABLE, and the difference is normative rather than editorial.
/// ISO §2023:4.2.6 (Annex A.3, <i>processor-dependent</i> language elements) carries TWO sentences nothing else in the
/// standard carries: "An implementation shall provide a warning mechanism at compile time to indicate use of
/// syntactically-detectable processor-dependent language elements not supported by that implementation", and
/// "it is not required to diagnose syntax errors within this unsupported syntax". ISO §2023:4.2.7 (Annex A.4,
/// <i>optional</i> language elements) has NEITHER: it makes the element one an implementor "may, but need not,
/// implement", requires only that the claim be identified in user documentation, and Annex A.4.1 then admits the
/// syntax "only when support for that language element is claimed by the implementor". So an A.3 decline is
/// accept-and-WARN <i>because the standard mandates the warning</i>; an A.4 decline is refuse-by-name <i>because
/// accepting unclaimed syntax is itself the non-conformance</i> — and the permissive-inside/exact-at-the-edges
/// parse an A.3 decline gets for free is, at an A.4 site, a consequence of the element not being part of this
/// implementation at all rather than of any excusing sentence.</para>
///
/// <para>A facility CAN be listed in BOTH — commit and rollback is Annex A.3 items 6-7 <i>and</i> Annex A.4.3 —
/// so this is a flags enum and not a choice.</para>
/// </summary>
[Flags]
public enum DeclinedAnnex
{
    /// <summary>Not a declined-facility diagnostic — the overwhelming majority of the catalog.</summary>
    None = 0,
    /// <summary>Annex A.3, the processor-dependent language element list — licensed by ISO §2023:4.2.6.</summary>
    A3 = 1,
    /// <summary>Annex A.4, the optional language element list — licensed by ISO §2023:4.2.7 (with Annex A.4.1).</summary>
    A4 = 2,
}

/// <summary>
/// A first-class descriptor for one diagnostic (rearch PHASE 02, P2.10 — fixes P8: the compiler emitted codes
/// as bare string literals, with the <c>COBOL0899</c> catch-all spread across ~44 sites and codes reused
/// across unrelated rules, so nothing was documentable, suppressible, or drift-bound). A descriptor gives each
/// diagnostic a STABLE identity (<see cref="Id"/>) independent of its emitted <see cref="Code"/> number, a
/// documented ISO citation and severity, and a <see cref="SuppressKey"/> family — the raw material for
/// <c>docs/DIAGNOSTICS.md</c>, <c>--suppress</c>, and the drift test.
/// </summary>
/// <param name="Code">The emitted <c>COBOLnnnn</c> code. NOT unique across descriptors: several descriptors
/// deliberately share a code (the <c>COBOL0899</c> recognized-not-implemented family; the reused
/// <c>COBOL1533</c> strong-type rules) — the code is what the user sees, <see cref="Id"/> is the identity.</param>
/// <param name="Id">The STABLE, unique kebab-case slug — survives code renumbering; the addressable identity used
/// by <c>--suppress</c>, the version matrix, and snapshot review.</param>
/// <param name="Severity">The ONE <see cref="DiagnosticSeverity"/> every stage's diagnostic record carries;
/// every catalogued diagnostic is <see cref="DiagnosticSeverity.Error"/> or <see cref="DiagnosticSeverity.Warning"/>.</param>
/// <param name="Title">A short human summary of what the diagnostic reports — the <c>docs/DIAGNOSTICS.md</c> row
/// text and the eventual <c>--explain</c> text. NOT the runtime message: that is an arm of the diagnostic (<see cref="DiagnosticArm"/>),
/// except for a decline, whose title is its message (<c>EditionContext.Declined</c>).</param>
/// <param name="IsoSection">The rules this diagnostic enforces, by the ISO/IEC 1989:2023 citation: those its arms cite, and after them what its
/// row cites beside the arms. The generator derives it (<c>scripts/gen_diagnostics.py</c>, <c>iso_section</c>).</param>
/// <param name="SuppressKey">The <c>--suppress</c> family key. <see langword="null"/> ⇒ falls back to
/// <see cref="Code"/> (so an edition-band code, unique per descriptor, is suppressed by its code; the shared
/// <c>COBOL0899</c> family sets this explicitly — e.g. <c>recognized-not-implemented</c> — so a developer can
/// mute all deferred-feature diagnostics as a group without also muting genuine validation errors on the same
/// code).</param>
/// <param name="Annex">For a DECLINED-FACILITY diagnostic, which annex lists the element. See
/// <see cref="DeclinedAnnex"/>: it is what <see cref="PostureClause"/> derives the licensing § from, so the clause
/// cannot be written by hand at one site and contradicted at the next. <see cref="DeclinedAnnex.None"/> for every
/// diagnostic that is not a decline.</param>
/// <param name="No1985Rule">Why the rule this diagnostic enforces has NO counterpart in the 1985 standard, so its message
/// may cite a later edition's rule at <c>--std 85</c> (kb/Work PB4950: a diagnostic cites the rule of the edition in
/// force, and where that edition has none, the edition where the rule begins). <see langword="null"/> for a diagnostic
/// whose rule 1985 has: at 85 its message cites the 1985 rule, which the conformance suite's
/// <c>EditionCitationNet</c> asks of every refusal it compiles at 85.</param>
/// <param name="Title1985">For a diagnostic whose <see cref="Title"/> IS its message (a decline composed by
/// <c>EditionContext.Declined</c>), the message at <c>--std 85</c>, citing the 1985 ground where <see cref="Title"/> cites
/// a later edition's (kb/Work PB4950). <see langword="null"/> when <see cref="Title"/> serves every edition.
/// <c>EditionInfo.Cite</c> chooses between them, the one choice of a citation by edition.</param>
/// <param name="Title2002">For a diagnostic whose <see cref="Title"/> IS its message, the message at <c>--std 2002</c> where that
/// edition's ground differs from 2023's in more than its numbers (a facility 2023 makes optional that 2002 requires or lists as processor-dependent: P2.3a(d), the
/// edition's own rule in its own words). <see langword="null"/> when <see cref="Title"/> serves COBOL-2002, its 2023 citations
/// read there through <c>EditionInfo.CitingInForce</c>.</param>
/// <param name="Title2014">The same, at <c>--std 2014</c>.</param>
/// <param name="Rule1985">The 1985 rule this diagnostic enforces at <c>--std 85</c>, in the edition form (<c>§1985:VI.5.3.4 GR1</c>),
/// where <see cref="IsoSection"/> names a later edition's. The message's site writes the same rule as the 1985
/// arm of <c>EditionInfo.Cite</c>, and the conformance suite's <c>EditionCitationNet</c> holds the message to it.
/// At most one of <see cref="Rule1985"/> and <see cref="No1985Rule"/> is set, and a descriptor whose <see cref="IsoSection"/> cites
/// only a later edition carries one of them (<c>EditionCitationCatalogDriftTests</c>).</param>
public sealed record DiagnosticDescriptor(
    string Code,
    string Id,
    DiagnosticSeverity Severity,
    string Title,
    string IsoSection,
    string? SuppressKey = null,
    DeclinedAnnex Annex = DeclinedAnnex.None,
    string? No1985Rule = null,
    string? Title1985 = null,
    string? Rule1985 = null,
    string? Title2002 = null,
    string? Title2014 = null)
{

    /// <summary>The effective <c>--suppress</c> family key: <see cref="SuppressKey"/> when set, else
    /// <see cref="Code"/>.</summary>
    public string ResolvedSuppressKey => SuppressKey ?? Code;

    /// <summary>The ISO clause that licenses this decline — DERIVED from <see cref="Annex"/> and never written by
    /// hand, which is the whole point of carrying the annex as data. §2023:4.2.6 for a processor-dependent
    /// element (Annex A.3), §2023:4.2.7 for an optional one (Annex A.4), both where the facility is listed in both.
    /// <see langword="null"/> for a diagnostic that is not a decline.</summary>
    public string? PostureClause => Annex switch
    {
        DeclinedAnnex.A3 => "§2023:4.2.6",
        DeclinedAnnex.A4 => "§2023:4.2.7",
        DeclinedAnnex.A3 | DeclinedAnnex.A4 => "§2023:4.2.6 / §2023:4.2.7",
        _ => null,
    };
}
