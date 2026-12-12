// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

/// <summary>
/// ⛔ THE REPORTER OF A REFERENCE TO A REPORT SECTION ENTRY WHERE NONE IS ADMITTED (DESIGN-architecture-review.md §8.3 (12),
/// step 2): §2023:13.8.6.2.3's section rule and §2023:13.15.3 SR7, with the COBOL-85 sum-counter operand and the COBOL-85 rule of
/// each entry format. Every section's name lookup asks it through <c>DataBinder.ReportReferences</c> (the procedure division's
/// unidentified reference, a condition operand, a data division clause operand, OCCURS DEPENDING ON, APPLY COMMIT and the RD's
/// CODE clause), so no asker names the report section's binder. It reports, so it is not a member of the name tables (they report
/// nothing); the report entries it finds are theirs (<c>SymbolTable.Declared</c>, <c>SymbolTable.Reports</c>).
/// </summary>
internal sealed class ReportItemReferences(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>⛔ THE ONE ASK OF A DATA DIVISION CLAUSE'S OPERAND THAT NO DATA ITEM ANSWERS BUT A REPORT ENTRY MAY:
    /// the edition's two verdicts in one place, so a clause arm cannot take the 2002 section rule at COBOL-85 or forget the 85 reading.
    /// At COBOL-85 a sum counter is the clause's own data-name (<see cref="SumCounterOperand85"/>), returned in
    /// <paramref name="counter"/> for the clause's own rules to judge (a record key outside the file's records, a LINAGE operand
    /// that is signed); from COBOL-2002 on, and for a name that is no counter, <see cref="ReportEntryReferenceRefused"/> speaks and
    /// the method returns true. Every clause arm that resolves a data-name operand in a section other than the report section asks
    /// this — <c>DataBinder.ResolveClauseOperand</c> and the file-control key arms — and
    /// <c>ReportItemOperandDriftTests</c> pins the callers of the raw refusal.</summary>
    /// <returns>True when the reference was refused (reported); otherwise <paramref name="counter"/> is the COBOL-85 sum counter
    /// or null, and the caller's own verdict stands.</returns>
    internal bool ReportItemOperandRefused(NameCandidates<DataItem> survivors, string subject, WrittenDataName operand,
                                           out DataItem? counter, bool inReportSection = false)
    {
        counter = null;
        if (survivors.Count == 0 && !inReportSection)
        {
            counter = SumCounterOperand85(operand, subject, out bool ambiguityReported);
            if (ambiguityReported) return true;
        }
        return counter is null && ReportEntryReferenceRefused(survivors, subject, operand.Name, operand.Qualifiers, inReportSection);
    }

    /// <summary>⛔ THE ONE REPORTER OF THE COBOL-85 SUM-COUNTER OPERAND: the register of the one counter
    /// the table answers (<see cref="ReportNames.SumCounterOperand85"/>, §1985:XIII.3.9.3 SR10d), or null. The counters are the candidate
    /// set of the ONE §2023:8.4.2.2.3 SR1 verdict (<see cref="DataBinder.UniqueOrReportAmbiguous{T}"/>; §1985:IV.4.3.8.1 SR3 at the
    /// edition this asks): when the operand names several its qualifiers do not tell apart, the verdict reports the ambiguity and
    /// <paramref name="ambiguityReported"/> is set, and the caller returns without asking the section rule, which would name the same
    /// operand a second time under a 2023 clause; under <c>--permissive</c> it warns and takes the first-declared counter. Asked by
    /// <see cref="ReportItemOperandRefused"/> and <c>OdoResolvePass</c>.</summary>
    internal DataItem? SumCounterOperand85(WrittenDataName operand, string subject, out bool ambiguityReported)
    {
        var families = _d.Symbols.Reports.SumCounterOperand85(operand);
        var counters = new NameCandidates<ReportSumFamily>(families);
        var family = _d.UniqueOrReportAmbiguous(counters, $"{subject}:", operand.Written, out ambiguityReported,
            wording: counters.Count > 1 ? AmbiguityWording.SumCounters(_d.Edition.Edition, families) : null);
        // A COBOL-85 report entry has no OCCURS clause, so a counter is never a table there; the guard keeps the 2002 shapes out.
        return family is { Register.SubscriptArity: 0 } ? family.Register : null;
    }

    /// <summary>⛔ THE ONE REFUSAL OF A REFERENCE TO A REPORT SECTION ENTRY WHERE NONE IS ADMITTED — a
    /// procedure division statement, a clause of any section of the data division other than the report section, or a
    /// report section clause whose operand §2023:13.15.3 SR7 does not list (<paramref name="inReportSection"/>). ISO §2023:13.8.6.2.3: "Report items shall not be accessed or referred to by any clauses in any other section of the
    /// data division or by any other procedure division statements, except in the following cases: 1) Sum counters may
    /// be inspected or altered in the procedure division. 2) Report groups of type DETAIL are accessed by the GENERATE
    /// statement", and §2023:13.15.3 SR7: "The data-name shall not be referenced in any other way" than in a GENERATE
    /// statement, a USE BEFORE REPORTING statement, as a qualifier for a SUM counter, in the UPON phrase of the SUM
    /// clause, or as an operand in a SUM clause. A reference of those admitted shapes never reaches here (the
    /// statements name a report group through <see cref="ReportGroupResolution"/>, and a procedure division sum
    /// counter resolves before name lookup fails), so a word that reaches an unidentified-reference report AND names a
    /// report entry is a reference the standard forbids — and saying "not defined" about a name the report section
    /// declares is false and sends the reader hunting a declaration that is right there. Returns true having
    /// reported; false when the written reference names no report entry, or when it reaches several
    /// <paramref name="dataItems"/> (§2023:8.4.2.2.3 SR1's ambiguity is then the verdict), leaving the caller's
    /// own verdict. ⛔ THE ORDER IS THE LOOKUP'S, NOT THIS METHOD'S: <c>SymbolTable.IdentifyDataName</c> leaves
    /// no data item that a NEARER report entry hides (<c>NameSet.NearestInNameSet</c>, ISO §2023:8.4.6.2.1 GR3a), so the data
    /// items an arm passes are already the ones that rank with the report entries, and several of them are the ambiguity
    /// whichever report entries spell the same.</summary>
    /// <param name="dataItems">The data items the written reference reaches (<c>SymbolTable.IdentifyDataName</c>, the
    /// nearest tier): none, or several when the caller found no unique one.</param>
    /// <param name="subject">The reference as the caller words it: <c>'PV OF DL'</c>, or <c>FILE STATUS 'PN'</c>.</param>
    /// <param name="inReportSection">The reference is an operand of a clause of the REPORT SECTION itself (an RD's
    /// <c>OCCURS … DEPENDING ON</c>). §2023:13.8.6.2.3 bars only the OTHER sections and the procedure
    /// division, so it is not the rule broken there; §2023:13.15.3 SR7 is, and a sum counter is admitted in the report section
    /// only where a rule names it (a SOURCE clause, §2023:13.18.53.3 SR4; a SUM clause, SR7 itself).</param>
    internal bool ReportEntryReferenceRefused(NameCandidates<DataItem> dataItems, string subject, string name,
                                              IReadOnlyList<string> qualifiers, bool inReportSection = false)
    {
        if (dataItems.Count > 1) return false;
        if (_d.Symbols.Declared.ReportEntriesNamed(name, qualifiers) is not [var entry, ..]) return false;
        bool isSumCounter = entry.Kind == DeclarationKind.ReportSumCounter;
        string SectionRule(string sr7Rule, string sourceRule, string reportItemsRule)
        {
            string sr7 = $"{EditionInfo.Designated(sr7Rule)}: \"The data-name shall not be referenced in any other way\" than in a GENERATE "
                + "statement, a USE BEFORE REPORTING statement, as a qualifier for a SUM counter, in the UPON phrase of the SUM "
                + "clause, or as an operand in a SUM clause.";
            return inReportSection
                ? sr7 + (isSumCounter
                    ? $" A sum counter is admitted in the report section only by a SOURCE clause ({EditionInfo.Designated(sourceRule)}) or a "
                      + "SUM clause."
                    : "")
                : $"{EditionInfo.Designated(reportItemsRule)}: \"Report items shall not be accessed or referred to by any clauses in any other section "
                  + "of the data division or by any other procedure division statements, except in the following cases: "
                  + "1) Sum counters may be inspected or altered in the procedure division. 2) Report groups of type DETAIL "
                  + "are accessed by the GENERATE statement\"; and " + sr7
                  + (isSumCounter ? " A sum counter is admitted in the procedure division only." : "");
        }
        string section2023 = SectionRule("§2023:13.15.3 SR7", "§2023:13.18.53.3 SR4", "§2023:13.8.6.2.3");
        string section2002 = SectionRule("§2002:13.13.2 SR7", "§2002:13.16.51.2 SR4", "§2002:13.7.5.1.3");
        string section2014 = SectionRule("§2014:13.15.2 SR7", "§2014:13.18.53.2 SR4", "§2014:13.8.5.1.3");
        string sectionRule = Edition.Edition.Choose(section2023, section2023, section2002, section2014);
        Edition.Error(DiagnosticCatalog.ReportItemReference,
            $"{subject} names the report group description entry '{entry.Spelling}' of report '{entry.Report}', which a reference "
            + "here may not name. "
            + (isSumCounter
                ? sectionRule
                // COBOL-85 has no section rule (SumCounterOperand85); its rule is the entry's, one per format, and this entry defines no sum counter.
                : Edition.Edition.Cite(EntryDataNameRule1985(entry.ReportFormat), section2023, y2002: section2002, y2014: section2014)));
        return true;
    }

    /// <summary>The COBOL-85 rule a report group description entry's data-name is held to, by the entry's format (§1985:XIII.3.9.2): §1985:XIII.3.9.3 SR5 for the level 1 entry, SR7 for a group entry below it, SR10d for an elementary entry.</summary>
    private static string EntryDataNameRule1985(ReportEntryFormat? format) => format switch
    {
        ReportEntryFormat.ReportGroup =>
            "§1985:XIII.3.9.3 SR5: \"In a format 1 entry, data-name-1 is required only when\" a detail report group is referenced "
            + "by a GENERATE statement or by the UPON phrase of a SUM clause, a report group is referenced in a USE BEFORE "
            + "REPORTING sentence, or the name of a control footing report group qualifies a reference to a sum counter, and this "
            + "reference is none of those.",
        ReportEntryFormat.Group =>
            "§1985:XIII.3.9.3 SR7: \"In a format 2 entry, data-name-1 is optional. If present it may be used only to qualify a sum "
            + "counter reference.\"",
        ReportEntryFormat.Elementary =>
            "§1985:XIII.3.9.3 SR10d: \"Data-name-1 may be referenced only if the entry defines a sum counter\", and the entry "
            + "defines none.",
        _ => throw new System.Diagnostics.UnreachableException("a report entry's declaration fact carries its format"),
    };
}
