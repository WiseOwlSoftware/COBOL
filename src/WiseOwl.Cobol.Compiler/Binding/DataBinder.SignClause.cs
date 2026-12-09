// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The SIGN clause's two placement rules — <b>ISO §2023:13.18.52.3 SR1</b> ("The SIGN clause may be specified only
/// for: — a numeric data or screen description entry whose picture character-string contains the symbol 'S' —
/// a numeric report group description entry whose picture character-string contains the symbol 'S' — an
/// alphanumeric group item, national group item, or strongly-typed group item.") and <b>SR2</b> ("The usage of
/// an elementary item for which the SIGN clause is specified shall be display or national.") — screened in ONE
/// predicate that both entry kinds read (kb/Work PB537).
///
/// <para><b>What this replaced.</b> The clause was captured with no screen at all. The only SR1 shape anyone had
/// implemented was a special case beside it — a floating-point numeric-edited picture, reported under the
/// PICTURE clause's own code — so <c>PIC 9(3)</c>, <c>PIC X(3)</c>, <c>PIC N(3)</c>, <c>PIC ZZ9</c>, a
/// <c>GROUP-USAGE BIT</c> group, and <c>PIC S9(4) COMP</c> / <c>COMP-3</c> / <c>COMP-5</c> / <c>USAGE INDEX</c>
/// each compiled clean at every edition, and the report arm had no screen either. That special case is now the
/// general rule's numeric-edited arm and was deleted.</para>
///
/// <para><b>Why a POST-FOREST pass for the data description arm.</b> Both halves ask facts entry bind does not
/// yet have: SR1's third bullet asks whether the entry is a GROUP and of which kind (a group is known once its
/// subordinates are, and a group becomes a bit group by §2023:13.16.4 GR1 inheritance), and SR2 asks the elementary
/// item's USAGE, which a group-level USAGE clause supplies by §2023:13.18.60.4 GR1 — both settled by
/// <c>UsageInheritancePass</c>. So the pass sits right after it, beside the §2023:13.18.1.3 SR1 ALIGNED screen for the
/// same reason.</para>
///
/// <para><b>Why the subject is the entry that WROTE the clause.</b> <see cref="DataItem.OwnSign"/> is also written
/// by the description copies — a TYPE subject assumes its template's clause (§2023:13.18.57.4 GR1) and a SAME AS
/// subject a group-level clause of data-name-1's ancestor (§2023:13.18.49.4 GR5) — and neither is a SIGN clause the
/// subject's entry specifies. The template is screened once where it is declared; re-screening its copy would
/// report one source entry once per reference site, and screening a GR5-assumed ancestor clause on an
/// alphanumeric subject would refuse legal source. So the capture site records its own entry
/// (<see cref="_signClauseWritten"/>) and only those entries are screened.</para>
/// </summary>
public sealed partial class DataBinder
{
    /// <summary>⛔ THE COBOL-85 REPORT GROUP DESCRIPTION ENTRY'S SIGN CLAUSE IS NARROWER (kb/Work PB3683) — the report twin
    /// of <see cref="CheckSignClausesPass.GateGroupSignSubordinates"/>. The 2023 text lets a report group description entry carry the clause
    /// with SEPARATE CHARACTER optional (§2023:13.18.52.3 SR1 admits "a numeric report group description entry whose picture
    /// character-string contains the symbol 'S'" and §2023:13.18.52.4 GR5 gives the clause without SEPARATE an
    /// implementor-defined representation) and on a group entry ("an alphanumeric group item, national group item, or
    /// strongly-typed group item"). ISO/IEC 1989:2002 Annex F.2 item 123 QUOTES both as COBOL-2002 introductions: "SIGN
    /// clause in a report description entry. The SEPARATE phrase is no longer required in a report description entry
    /// and the SIGN clause may be specified at the group level." (post-ballot text v200112.txt; item 115's bullet:
    /// "SIGN clause does not require SEPARATE phrase in report section"). So at --std 85 an entry that writes a SIGN
    /// clause without SEPARATE, and a report group entry that is a GROUP and writes one, are each refused through its
    /// construct row. Asked ONCE per WRITTEN entry over the flat entry array (the <see cref="ReportSectionBinder.ScreenReportEntryClausePresence"/>
    /// shape), never per §2023:13.18.38 replay; the 2023 subject rules (SR1/SR2 for an elementary entry) are
    /// <see cref="ClauseSubjectRules.SignClauseElementaryDefect"/>'s, asked by the walk where the printable item's picture is known.</summary>
    internal void ScreenReportSignClauses(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        if (Edition.DialectLevel >= 2002) return;
        for (int i = 0; i < entries.Length; i++)
        {
            var ge = entries[i];
            var sign = ge.reportGroupBody().reportGroupClause().Select(c => c.signClause()).FirstOrDefault(s => s is not null);
            if (sign is null) continue;
            string where = $"RD '{model.Name}' entry '{ge.dataName().NameOrNull() ?? "FILLER"}'";
            using var _ = Edition.At(ge);
            if (sign.SEPARATE() is null)
                ConstructRegistry.Check(Edition.Edition, Edition.Sink, Constructs.ReportSignWithoutSeparate2002, where);
            if (ReportGroupRules.IsReportGroupEntry(entries, i))
                ConstructRegistry.Check(Edition.Edition, Edition.Sink, Constructs.ReportGroupSign2002, where);
        }
    }
}
