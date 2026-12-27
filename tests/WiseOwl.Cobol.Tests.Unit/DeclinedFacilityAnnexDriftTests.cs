// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The drift guard for the DECLINED-FACILITY POSTURE — that every diagnostic which declines a language element
/// cites the clause of the annex the element is actually listed in, and that the annex it claims agrees with the
/// user documentation ISO §2023:4.2.6 and §2023:4.2.7 both oblige (<c>docs/CONFORMANCE.md</c>).
///
/// <para>⛔ WHY THIS EXISTS. §2023:4.2.6 governs Annex A.3, PROCESSOR-DEPENDENT elements, and carries
/// two sentences nothing else in the standard carries — a MANDATORY compile-time warning mechanism, and an express
/// licence not to "diagnose syntax errors within this unsupported syntax". §2023:4.2.7 governs Annex A.4, OPTIONAL
/// elements, and has NEITHER: it makes the element one an implementor "may, but need not, implement" and requires
/// only that the claim be identified in user documentation, after which A.4.1 admits the syntax "only when support
/// for that language element is claimed by the implementor". The two licences reach OPPOSITE postures — accept and
/// warn versus refuse by name — so which clause a decline cites is a normative fact about it, not a reference.
/// §2023:4.2.6 was nevertheless written at four Annex-A.4 sites, and NOTHING could see it: the clause exists, the quoted
/// text is genuinely in the standard, and <c>scripts/spec/audit_code_citations.py --check</c> therefore passes. A
/// real citation answering a different question is invisible to every mechanical check the repo had.</para>
///
/// <para>⛔ AND WHY IT IS A TEST AND NOT A CORRECTED COMMENT. Correcting the four sites fixes those four. The
/// annex is now DATA on the descriptor (<see cref="DiagnosticDescriptor.Annex"/>) and the licensing clause is
/// DERIVED from it (<see cref="DiagnosticDescriptor.PostureClause"/>), so the next declined facility cannot get it
/// wrong silently — these facts are what make "derived" true rather than aspirational (CLAUDE.md rule 5: prefer
/// the shape that makes the NEXT case automatic, and pair it with a drift test so it stays true).</para>
/// </summary>
public sealed class DeclinedFacilityAnnexDriftTests
{
    /// <summary>A citation of ISO §2023:4.2.6 or §2023:4.2.7 that is the WHOLE clause number: the trailing lookahead keeps
    /// <c>§2023:4.2.6</c> from matching inside a longer path, and keeps <c>§2023:4.2.16</c> (the conformance-claim clause,
    /// which several of these Titles legitimately mention) out of the §2023:4.2.1 family entirely.</summary>
    private static Regex Cites(string clause) =>
        new(Regex.Escape("§2023:" + clause) + @"(?![0-9.])", RegexOptions.CultureInvariant);

    /// <summary>Every declined-facility descriptor — the ones that carry an annex, i.e. the ones whose posture
    /// this class is about.</summary>
    private static IReadOnlyList<DiagnosticDescriptor> Declined() =>
        DiagnosticCatalog.All.Where(d => d.Annex != DeclinedAnnex.None).ToList();

    /// <summary>Every <c>COBOL####</c> code the Annex A.3 register (<c>docs/CONFORMANCE.md</c> §2, <c>"A3"</c>) or the
    /// Annex A.4 register (§5, <c>"A4"</c>) names, from the register extract
    /// (<c>tests/version-matrix/conformance-register.json</c>, written from the document by
    /// <c>scripts/doc_audits.py --write-register</c> and held fresh by the DOC AUDITS gate audit): no compiler test opens a
    /// Markdown file, and the document is still what §2023:4.2.6 and §2023:4.2.7 make the normative artifact.</summary>
    private static HashSet<string> CodesUnder(string annex) => ConformanceRegister.DeclinedCodes(annex);

    /// <summary>⛔ THE OBLIGATION, ARM 1. A descriptor's own text cites the clause of an annex it is not in.
    /// This is the shape this guard exists for: §2023:4.2.6 at an A.4-only site reads "we could not implement
    /// this", where §2023:4.2.7 reads "we chose not to, and documented it" — and only the second is the posture
    /// <c>docs/CONFORMANCE.md</c> §5 actually takes. A facility listed in BOTH annexes (commit and rollback is
    /// A.3 items 6-7 AND A.4.3) may cite either.</summary>
    [Fact]
    public void NoDeclinedDescriptor_CitesTheOtherAnnexesClause()
    {
        var wrong = new List<string>();
        foreach (var d in Declined())
        {
            string text = d.Title + " " + d.IsoSection;
            if (!d.Annex.HasFlag(DeclinedAnnex.A3) && Cites("4.2.6").IsMatch(text))
                wrong.Add($"{d.Code} ({d.Id}) is Annex {d.Annex} — an OPTIONAL element — but cites §2023:4.2.6, the "
                    + "PROCESSOR-DEPENDENT clause; §2023:4.2.7 is the one that governs it");
            if (!d.Annex.HasFlag(DeclinedAnnex.A4) && Cites("4.2.7").IsMatch(text))
                wrong.Add($"{d.Code} ({d.Id}) is Annex {d.Annex} — a PROCESSOR-DEPENDENT element — but cites "
                    + "§2023:4.2.7, the OPTIONAL-element clause; §2023:4.2.6 is the one that governs it");
        }
        Assert.True(wrong.Count == 0,
            "declined-facility descriptor(s) citing the wrong annex's clause (kb/Work PB709):\n"
            + string.Join("\n", wrong));
    }

    /// <summary>⛔ THE OBLIGATION, ARM 2 — the datum and the text cannot drift apart in the other direction
    /// either. Every § in the DERIVED <see cref="DiagnosticDescriptor.PostureClause"/> appears in the
    /// descriptor's own <c>IsoSection</c>, so a reader who is handed the code can reach the licence.</summary>
    [Fact]
    public void EveryDeclinedDescriptor_CitesItsDerivedPostureClause()
    {
        var missing = new List<string>();
        foreach (var d in Declined())
        {
            Assert.NotNull(d.PostureClause);
            foreach (string clause in d.PostureClause!.Split(" / "))
                if (!Cites(clause["§2023:".Length..]).IsMatch(d.IsoSection))
                    missing.Add($"{d.Code} ({d.Id}) is Annex {d.Annex}, whose licence is {clause}, but its "
                        + $"IsoSection '{d.IsoSection}' does not cite it");
        }
        Assert.True(missing.Count == 0,
            "declined-facility descriptor(s) whose IsoSection omits the clause their annex derives:\n"
            + string.Join("\n", missing));
    }

    /// <summary>⛔ THE OBLIGATION, ARM 3 — the datum agrees with the USER DOCUMENTATION, which is what the
    /// standard actually obliges. §2023:4.2.6 requires the absence of a processor-dependent element to be "specified
    /// in the implementor's user documentation" (<c>docs/CONFORMANCE.md</c> §2) and §2023:4.2.7 requires the optional
    /// elements claimed to be identified there (§5). So a code named in §2 declines an A.3 element and a code
    /// named in §5 declines an A.4 one — and the descriptor has to say the same thing.</summary>
    [Fact]
    public void EveryDeclinedDescriptor_AgreesWithTheConformanceRegisters()
    {
        var a3 = CodesUnder("A3");
        var a4 = CodesUnder("A4");
        var disagree = new List<string>();
        foreach (var d in Declined())
        {
            if (a3.Contains(d.Code) && !d.Annex.HasFlag(DeclinedAnnex.A3))
                disagree.Add($"{d.Code} ({d.Id}) is named in docs/CONFORMANCE.md §2, the Annex A.3 register, "
                    + $"but its descriptor claims Annex {d.Annex}");
            if (a4.Contains(d.Code) && !d.Annex.HasFlag(DeclinedAnnex.A4))
                disagree.Add($"{d.Code} ({d.Id}) is named in docs/CONFORMANCE.md §5, the Annex A.4 register, "
                    + $"but its descriptor claims Annex {d.Annex}");
        }
        Assert.True(disagree.Count == 0,
            "declined-facility descriptor(s) whose annex contradicts the conformance registers:\n"
            + string.Join("\n", disagree));
    }

    /// <summary>A diagnostic that says an element of Annex A.3 or A.4 is not provided is a decline, and says so as data: its message
    /// names the annex, so its descriptor carries it.</summary>
    [Fact]
    public void EveryDescriptorThatNamesItsAnnexItem_CarriesTheAnnex()
    {
        var missing = DiagnosticCatalog.All
            .Where(d => d.Severity == DiagnosticSeverity.Error || d.Annex != DeclinedAnnex.None)
            .Where(d => Names(d, "A.3") && !d.Annex.HasFlag(DeclinedAnnex.A3) || Names(d, "A.4") && !d.Annex.HasFlag(DeclinedAnnex.A4))
            .Select(d => $"{d.Code} ({d.Id}) names an item of the annex and carries Annex {d.Annex}: {d.Title}")
            .ToList();
        Assert.True(missing.Count == 0, string.Join("\n", missing));

        static bool Names(DiagnosticDescriptor d, string annex) =>
            Regex.IsMatch(d.Title, "Annex " + Regex.Escape(annex) + @"(\.\d+)? items? \d", RegexOptions.CultureInvariant);
    }
}
