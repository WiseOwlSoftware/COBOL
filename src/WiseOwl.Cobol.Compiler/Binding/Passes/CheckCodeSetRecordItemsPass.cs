// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckCodeSetRecordItems pass: row 12 of the per-unit resolve pipeline (SignResolved to SignResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.18.13.3 SR3 a)/b) CODE-SET record screen — §2023:13.18.52.3 SR3's twin. Placed HERE, immediately after InheritSignClauses, and the placement IS the fix: SR3 asks whether a record item is "described with the SIGN IS SEPARATE clause" and "described as usage display", and BOTH facts can arrive by GROUP INHERITANCE — §2023:13.18.52.4 GR1 for the sign, §2023:13.18.60.4 GR1 for the usage — so the screen must run no earlier than the last pass that can supply one. Run from BindFileSection it would read the entry-bind default trailing over-punch and REFUSE a legal record whose group carried SIGN IS SEPARATE. Nothing later is needed: it reads declared shape only, and ExpandTypes (the first pass) has already composed the leaves of a record described with TYPE or SAME AS.
/// </para>
/// <para>
/// The CODE-SET clause's record-description screen — <b>ISO §2023:13.18.13.3 SR3 a) and b)</b>: <i>"if alphabet-name-1
/// is specified, all elementary data items of all record description entries associated with the file shall be
/// described as usage display, and any signed numeric data items shall be described with the SIGN IS SEPARATE
/// clause"</i> (b) says the same of alphabet-name-2 over usage national). <b>§2023:13.18.52.3 SR3</b> is the same rule
/// written from the SIGN clause's side — <i>"If the CODE-SET clause is specified in a file description entry, any
/// signed numeric data description entries associated with that file description entry shall be described with
/// the SIGN IS SEPARATE clause"</i> — so ONE screen answers both, and it is this one.
///
/// <para><b>Why a declared PASS and not <c>BindCodeSetClause</c>.</b> The screen asks what a
/// record item IS DESCRIBED WITH, and two of the three facts it reads are settled by LATER passes than the
/// file-section entry walk, so that walk cannot run it:</para>
/// <list type="bullet">
/// <item>the SIGN, because <b>§2023:13.18.52.4 GR1</b> — <i>"The SIGN clause specifies the position and the mode of
/// representation of the operational sign for the numeric item to which it applies, or for each numeric item
/// subordinate to the group to which it applies"</i> — makes a GROUP-level clause describe every subordinate
/// signed numeric item, and that propagation is <see cref="InheritSignClausesPass.Run"/>;</item>
/// <item>the USAGE, because <b>§2023:13.18.60.4 GR1</b> gives a group's usage to its elementary items, and that
/// propagation is <c>UsageInheritancePass</c>;</item>
/// <item>and the record's LEAVES themselves, because a record described with TYPE or SAME AS has none until
/// <c>ExpandTypes</c> has composed them (§2023:13.18.57.4 GR1 / §2023:13.18.49.4 GR1).</item>
/// </list>
/// <para>Run from inside <c>BindFileSection</c>, the screen read the entry-bind default <c>SignKind</c> — trailing
/// over-punch — for every leaf, and so REFUSED the legal <c>01 R. 05 G SIGN IS LEADING SEPARATE. 10 N PIC S9(4).</c>
/// under a CODE-SET FD with COBOL1672, while the compiler's OWN storage model gave N a separate sign character.
/// A screen that reads an EFFECTIVE description fact must run no earlier than the pass that settles it; placing it
/// at <see cref="PassPhase.SignResolved"/> is what makes that true by construction rather than by care, and the
/// pipeline's phase contract (<c>BindPipeline.ValidateDag</c>) asserts it at startup.</para>
///
/// <para><b>What stayed behind.</b> Everything in <c>BindCodeSetClause</c> that reads the CLAUSE rather than the
/// records — SR1/SR2 alphabet resolution and class and the GR2/GR6 medium decision — still runs at the FD, because those
/// facts are complete the moment the clause is read. Only the selected CLASS travels, on <see cref="FileModel.CodeSetRecordClass"/>, and
/// <see cref="FileModel.CodeSetBothAlphabets"/> carries SR3's "not both alphabets" fact here: that sentence is lifted for a file whose records
/// have SELECT WHEN clauses, which the FD does not know until its records are read, so <c>Run</c> refuses it.</para>
///
/// <para><b>Edition axis.</b> Plain syntax rules at every edition the CODE-SET clause exists in (85 through 2023);
/// the binder is edition-agnostic and the clause's own gates are <c>VersionConformancePass</c>'s.</para>
/// </para>
/// </remarks>
internal sealed class CheckCodeSetRecordItemsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckCodeSetRecordItems";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.CodeSet;

    /// <summary>§2023:13.18.13.3 SR3 a)/b) over every FD that carried a CODE-SET clause — one verdict per offending
    /// elementary record item, reported AT THAT ITEM (the FD line named the file but never the item the
    /// programmer has to change).</summary>
    public void Run(DataBinder binder)
    {
        foreach (var file in binder.State.Files.Declared)
        {
            if (file.CodeSetRecordClass is not { } wantNational) continue;
            // SR3's antecedent — "If there are record description entries associated with the file" — is about the
            // entries the program WROTE: the implied record an FD without any receives (§2023:14.9.30.4 GR6) is not one,
            // so a file with none has nothing to screen and CODE-SET naming either alphabet (or both, which
            // §2023:13.18.13.4 GR4's second sentence expressly contemplates) is legal.
            // §2023:13.18.13.3 SR3 reads "If there are record description entries associated with the file and no SELECT WHEN clauses are
            // specified": with them the alphabets convert the items of the SELECTED record description entry, each by its own usage
            // (GR4), so no entry need be all one usage.
            if (!file.HasSelectWhen)
            {
                if (file.CodeSetBothAlphabets && file.WrittenRecords.Any())
                {
                    using var at = binder.Edition.At(file.FdClauses[FdClause.CodeSet].At);
                    binder.Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, "CODE-SET: if any record description entries are "
                        + "associated with the file and no SELECT WHEN clauses are specified, either alphabet-name-1 or "
                        + "alphabet-name-2 may be specified, but not both (ISO §2023:13.18.13.3 SR3)");
                }
                foreach (var rec in file.WrittenRecords) CheckCodeSetRecordItem(binder, rec, wantNational);
            }
            // The SIGN clause's rule has no such antecedent: it binds "any signed numeric data description entries associated with that
            // file description entry" (§2023:13.18.52.3 SR3), SELECT WHEN clauses or none.
            else foreach (var rec in file.WrittenRecords) CheckSelectedRecordSigns(binder, rec);
            if (binder.Edition.Edition.CodeSetReachesReportItems) CheckCodeSetReportItems(binder, file, wantNational);
            if (file.CodeSetNationalMedium is { } code) CheckNationalMedium(binder, file, code);
        }
    }

    /// <summary>⛔ WHERE A UCS-4 OR UTF-8 MEDIUM IS PROVIDED (docs/conformance/2/DOC-A.3-27.md; §2023:A.3 item 27 leaves it to the implementor).
    /// A national item has another size on such a medium than in the record area, so the conversion takes a record whose items are all national and
    /// converts it whole. A record that also holds items of other usages (SELECT WHEN clauses, a file with no record description entry, a report file)
    /// would have its other items at places on the medium that depend on the entry, the one that is to be found by reading one of them, so it is refused. A
    /// line sequential file's lines are UTF-8 text already, and a UCS-4 character may contain the byte that ends a line.</summary>
    private static void CheckNationalMedium(DataBinder binder, FileModel file, WiseOwl.Cobol.Runtime.IO.NationalMediumCode code)
    {
        bool ucs4 = code is WiseOwl.Cobol.Runtime.IO.NationalMediumCode.Ucs4;
        string? reason =
            !file.WrittenRecords.Any() ? "the file has no record description entry"
            : file.HasSelectWhen && !file.WrittenRecords.All(HoldsNationalItemsOnly) ? "a record of the file has an item that is not of usage national"
            : file.Organization is FileOrganization.LineSequential && ucs4 ? "the file is line sequential, and the byte that ends a line can be part of a UCS-4 character"
            : null;
        if (reason is not null)
        {
            using var at = binder.Edition.At(file.FdClauses[FdClause.CodeSet].At);
            binder.Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET: WiseOwl COBOL provides the {(ucs4 ? "UCS-4" : "UTF-8")} coded character set "
                + "for a file whose records hold national items only" + (ucs4 ? " and that is not line sequential" : "") + $"; {reason} ("
                + binder.Edition.Edition.CiteRuleFrom2002("Annex B §2002:B.3 item 11", "Annex A §2023:A.3 item 27", y2014: "Annex A §2014:A.3 item 21")
                + ": the clause \"is dependent upon a device capable of supporting the specified code\"; the conformance statement, DOC-A.3-27)");
        }
        if (reason is not null || file.Organization is FileOrganization.LineSequential) file.CodeSetNationalMedium = null;
    }

    /// <summary>Whether every elementary item of the entry is of usage national.</summary>
    private static bool HoldsNationalItemsOnly(DataItem it) =>
        it.Children.Count > 0 ? it.Children.All(HoldsNationalItemsOnly) : it.Pic is { Usage: Usage.National };

    /// <summary>⛔ A REPORT FILE'S DATA IS THE FILE'S DATA AT COBOL-85. §1985:VII.3.4.3 SR1 — "If the CODE-SET clause
    /// is specified for a file, all data in that file must be described as USAGE IS DISPLAY and any signed numeric data must be
    /// described with the SIGN IS SEPARATE clause" — is not limited to record description entries, and the Report Writer file
    /// description entry takes every clause but REPORT from the Sequential I-O module (§1985:XIII.3.2.4 GR3). A report file has no
    /// record description entries (§1985:XIII.3.2.3 SR4), so the data it holds is the printable items of the reports its REPORT
    /// clause names; each is screened by the same predicate as a record item. From COBOL-2002 the rule is written over "data
    /// description entries" and "record description entries" (§2023:13.18.13.3 SR3, §2023:13.18.52.3 SR3), which a report group description entry is not, so the arm is the 1985 text's alone. A repeating
    /// entry's replays share one item: it is screened once.</summary>
    private static void CheckCodeSetReportItems(DataBinder binder, FileModel file, bool wantNational)
    {
        var seen = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var name in file.ReportNames)
        {
            // The clause's report-name was referenced where the REPORT clauses are screened (ReportResolver.ScreenReportClauseNames),
            // so this reading is a probe; an unresolved REPORT name is that screen's to refuse.
            if (binder.Symbols.IdentifyReport(binder.FileControl.WrittenReportName(name), report: false)
                is not { } report) continue;
            foreach (var group in report.Groups)
                foreach (var line in group.Lines)
                    foreach (var field in line.Fields)
                        if (seen.Add(field.PrintItem)) CheckCodeSetItem(binder, field.PrintItem, wantNational, report: true);
        }
    }

    /// <summary>The SR3 a)/b) walk of one record description entry: every elementary item beneath it goes through
    /// <see cref="CheckCodeSetItem"/>.</summary>
    private static void CheckCodeSetRecordItem(DataBinder binder, DataItem it, bool wantNational)
    {
        foreach (var child in it.Children) CheckCodeSetRecordItem(binder, child, wantNational);
        CheckCodeSetItem(binder, it, wantNational, report: false);
    }

    /// <summary>§2023:13.18.52.3 SR3 alone, over one record description entry of a file whose entries have SELECT WHEN clauses: every signed item
    /// "shall be described with the SIGN IS SEPARATE clause". A signed item is one "whose picture character-string contains the symbol 'S'"
    /// (§2023:13.18.52.4 GR7). The rule says "any", so a signed item of another usage breaks it too: SR2 permits a SIGN clause for usage display
    /// and national only, so no such item can be described as SR3 asks.</summary>
    private static void CheckSelectedRecordSigns(DataBinder binder, DataItem it)
    {
        foreach (var child in it.Children) CheckSelectedRecordSigns(binder, child);
        if (!CheckSignClausesPass.IsSignedNumericEntry(it) || it.Pic is not { HasSeparateSign: false } pic) return;
        using var _ = binder.Edition.At(it);
        var edition = binder.Edition.Edition;
        string usage = pic.Usage is Usage.Display or Usage.National ? ""
            : $"; its usage is {UsageFamilies.UsageWord(pic.Usage)}, and the SIGN clause is for usage display and national only "
                + $"({edition.CiteRuleFrom2002("§2002:13.16.50.2 SR2", "§2023:13.18.52.3 SR2", y2014: "§2014:13.18.52.2 SR2")})";
        binder.Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET: the signed numeric record item '{it.DisplayName}' shall be described with the "
            + $"SIGN IS SEPARATE clause ({edition.CiteRuleFrom2002("§2002:13.16.50.2 SR3", "§2023:13.18.52.3 SR3", y2014: "§2014:13.18.52.2 SR3")}){usage}");
    }

    /// <summary>The screen of ONE item. Elementary items only — both sentences say "all elementary data items" — and the sign
    /// sentence is asked only of the items the usage sentence admitted, exactly as the rule's "and" joins them. The two
    /// arms differ in the rule they cite and nothing else: a record item answers §2023:13.18.13.3 SR3 (and §2023:13.18.52.3
    /// SR3), a printable item of a COBOL-85 report file §1985:VII.3.4.3 SR1.</summary>
    private static void CheckCodeSetItem(DataBinder binder, DataItem it, bool wantNational, bool report)
    {
        if (it.Pic is not { } pic || it.Children.Count > 0) return;   // elementary items only (SR3 a/b)
        using var _ = binder.Edition.At(it);
        string subject = report ? "report item" : "record item";
        string name = it.DisplayName;
        string usage = wantNational ? "national" : "display";
        // SR3 a (alphabet-name-1, display) and b (alphabet-name-2, national), lettered alike at 2002, 2014 and 2023.
        string item = wantNational ? "b" : "a";
        string usageRule = report
            ? "all data in that file must be described as USAGE IS DISPLAY (§1985:VII.3.4.3 SR1)"
            : $"all elementary data items of all record description entries shall be described as usage {usage} "
                + $"({binder.Edition.Edition.CiteRule("§1985:VII.3.4.3 SR1", $"§2023:13.18.13.3 SR3 {item}", $"§2002:13.16.13.2 SR3 {item}", $"§2014:13.18.13.2 SR3 {item}")})";
        string signRule = report
            ? "must be described with the SIGN IS SEPARATE clause (§1985:VII.3.4.3 SR1)"
            : $"shall be described with the SIGN IS SEPARATE clause ({binder.Edition.Edition.CiteRule("§1985:VII.3.4.3 SR1", $"§2023:13.18.13.3 SR3 {item}; §2023:13.18.52.3 SR3",
                $"§2002:13.16.13.2 SR3 {item}; §2002:13.16.50.2 SR3", $"§2014:13.18.13.2 SR3 {item}; §2014:13.18.52.2 SR3")})";
        bool right = !wantNational && pic.Usage is Usage.Display || wantNational && pic.Usage is Usage.National;
        if (!right)
            binder.Edition.Error(DiagnosticCatalog.CodeSetClauseViolation,
                $"CODE-SET: the {subject} '{name}' is not usage {usage.ToUpperInvariant()} — {usageRule}");
        // §2023:13.18.13.3 SR3 a/b sentence 2 = §2023:13.18.52.3 SR3. "Described with the SIGN IS SEPARATE clause" includes
        // a clause INHERITED from a containing group — §2023:13.18.52.4 GR1 applies the group's clause "for each
        // numeric item subordinate to the group to which it applies" — which is why this pass runs after
        // InheritSignClauses rather than at the FD.
        else if (pic is { Signed: true, HasSeparateSign: false })
            binder.Edition.Error(DiagnosticCatalog.CodeSetClauseViolation, $"CODE-SET: the signed numeric {subject} '{name}' {signRule}");
    }
}
