// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportPageGeometry;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

/// <summary>
/// THE REPORT SECTION'S RESOLVE PHASE (DESIGN-architecture-review.md §8.3 (12)): once the data division is built,
/// <see cref="ResolveReports"/> resolves the names each report's entries wrote and asks the rules that need them, report by
/// report in declaration order: the FD REPORT clause and CODE agreement screens, the CODE identifier, the CONTROL operands with the
/// COBOL-85 distinctness and SOURCE control-data rules, the OCCURS DEPENDING operands of the repetition guards, the SUM clauses,
/// the PRESENT WHEN operands and the control levels. <see cref="DataBinder"/> holds it as <see cref="DataBinder.ReportResolution"/>,
/// which <c>ResolveReportsPass</c> runs at <c>FilesResolved</c>.
/// </summary>
internal sealed class ReportResolver(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>The SUM clause's post-build half (<see cref="ReportSumResolver"/>), which shares <see cref="_names"/>.</summary>
    private ReportSumResolver Sums => field ??= new(_d, _scope, _names);

    /// <summary>The post-build reading of the names a clause operand writes (<see cref="ReportOperandNames"/>).</summary>
    private readonly ReportOperandNames _names = new(host, scope);

    /// <summary>The screens over the bound groups that the resolve loop asks (<see cref="ReportLayoutScreens"/>).</summary>
    private readonly ReportLayoutScreens _layout = new(host, scope);

    /// <summary>⛔ §1985:XIII.3.20.3 SR5 over one SOURCE operand: "In control footing, page heading, page
    /// footing, and report footing report groups, SOURCE clauses and associated USE statements must not reference any of the
    /// following: a. Group data items containing a control data item. b. Data items subordinate to a control data item.
    /// c. A redefinition or renaming of any part of a control data item. In page heading and page footing report groups,
    /// SOURCE clauses and USE statements must not reference control data-names." Asked of the operand's one data item (an
    /// ambiguous or unresolved name is the procedure phase's), against each CONTROL operand's item. COBOL-2002 and later
    /// carry no such rule. The USE half is <c>ReportWriterBinder.CheckControlDataReferences</c>, asked of each statement of a
    /// USE BEFORE REPORTING procedure through the same <see cref="ControlDataReferenceOf"/>.</summary>
    private void ScreenSourceControlData(ReportModel model, ReportGroupModel group, FieldReferenceSource source)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.ReportControlDataReferences, Edition.DialectLevel)) return;
        // A function-identifier or method invocation references a temporary, never control data.
        if (_d.ClauseSyntax.SourceIdentifiers[source] is not Core.DataReferenceContext sourceRef) return;
        if (_d.Symbols.IdentifyDataName(DataNameOperands.KeyReference(sourceRef), Model.Scope.Program).Single is not { } item) return;
        if (ControlDataReferenceOf(model, group.Kind, item) is not { } hit) return;
        Edition.Error(DiagnosticCatalog.ReportSourceControlData, $"RD '{model.DisplayName}': the SOURCE operand '{source.Written}' of a "
            + $"{ReportGroupTypeWords(group.Kind).ToLowerInvariant()} report group {hit.Relation} '{hit.Control.Display}'; "
            + ControlDataRuleWords(group.Kind, "SOURCE clauses"));
    }

    /// <summary>§1985:XIII.3.7.3 SR2 — "Each recurrence of data-name-1 must identify a different data item." The rule is about
    /// the item a recurrence identifies, never how it is spelled (SR1 lets a name be qualified), so it is asked of the RESOLVED
    /// items: <c>CONTROLS WS-A WS-A OF WS-G</c> names one item twice. COBOL-2002 and later ask the written reference instead
    /// (§2023:13.18.16.3 SR6, <see cref="BindReportDescriptionClauses"/>), whose second sentence lets two operands refer to the
    /// same item. An operand whose lookup failed has no item and was reported by its own rule.
    /// <para>The data item a name identifies is its <see cref="DataItem.AttributeItem"/>: a level-66 entry
    /// without THROUGH is another name of the item it renames, whose data attributes it takes (§1985:VI.5.11.4 GR2), so
    /// <c>CONTROLS B R66</c> with <c>66 R66 RENAMES B</c> names one item twice. A level-66 entry WITH THROUGH is a group of its
    /// own, and an item that REDEFINES another has a description of its own: neither is the item it overlays.</para></summary>
    private void ScreenControlItemsDistinct(ReportModel model)
    {
        if (DialectBehaviors.IsActive(DialectBehavior.ReportControlOperandUniqueness, Edition.DialectLevel)) return;
        for (int i = 1; i < model.Controls.Count; i++)
        {
            // A reference-modified operand identifies a part of its item, not the item (§2023:8.4.3.3.4 GR5), so only
            // whole-item operands are compared.
            if (model.Controls[i] is not { Item: { } later, Operand: { RefModStart: null } laterOp }) continue;
            var identified = later.AttributeItem;
            for (int j = 0; j < i; j++)
                if (model.Controls[j] is { Item: { } earlier, Operand: { RefModStart: null } earlierOp }
                    && ReferenceEquals(earlier.AttributeItem, identified))
                {
                    Edition.Error(DiagnosticCatalog.ReportControlOperandShape, $"RD '{model.DisplayName}': CONTROL operand '{laterOp}' "
                        + $"identifies the data item '{identified.DisplayName}' that '{earlierOp}' already identifies; each "
                        + "recurrence of data-name-1 must identify a different data item (§1985:XIII.3.7.3 SR2)");
                    break;
                }
        }
    }

    /// <summary>Resolve the CODE clause's identifier-1 to its item and screen §2023:13.18.12.3 SR2 over it — "Identifier-1 shall
    /// reference an alphanumeric data item that shall not be an occurs-depending-on group item, a variable-length group,
    /// or a dynamic-length elementary item" — then fix the code's length (the item's character positions, which SR2's
    /// exclusions make FIXED). literal-1's length is its characters'. Either way the length is what GR2 charges to the
    /// logical record size, so the report's line width gives it up (<c>RECORD CONTAINS</c>, in <see cref="ResolveReports"/>).</summary>
    private void ResolveReportCode(ReportModel model)
    {
        if (model.Code is not { } code) return;
        if (code.Literal is { } literal)
        {
            code.Length = literal.Length;
            return;
        }
        // ⛔ THE BASE ITEM is looked up here (the SR2 screen is over the item's DESCRIPTION), and nothing else of the written
        // reference is dropped: a subscript and a reference modification are part of identifier-1 (§2023:8.4.3.1.2) and bind
        // in the procedure phase through the ONE sending-operand resolution (`ReportCodeModel.Value`), where the
        // resolver also asks §2023:8.4.2.3.3 SR3's subscript count — so an unsubscripted reference to a table element is
        // refused THERE (SR5), and a subscripted one is legal source.
        if (_d.ClauseSyntax.CodeIdentifiers[code].dataReference() is not { } reference) return;   // the procedure phase sizes a temporary item
        var codeOperand = DataNameOperands.KeyReference(reference);
        using var codeAt = Edition.At(reference);   // identifier-1 as written
        string where = $"RD '{model.DisplayName}': the CODE clause";
        code.Item = _names.LookupQualified(codeOperand, where, out bool ambiguous);
        if (code.Item is not { } item)
        {
            // A report entry's data-name is declared, and §2023:13.15.3 SR7 bars this clause from naming it:
            // the one report-item refusal, under the report section's own rule, not "does not resolve".
            // A word that names no data item may be a function written without FUNCTION, or a property of an object: the
            // procedure phase's one identifier resolution answers, and reports a word that is none of them.
            code.Refused = ambiguous
                || _d.ReportReferences.ReportEntryReferenceRefused(default, $"{where} '{code.Written}'", codeOperand.Name, codeOperand.Qualifiers, inReportSection: true);
            return;
        }
        // A reference-modified identifier-1 references the §2023:8.4.3.3.4 GR5 unique data item, which GR6 c) makes alphanumeric
        // whatever the base's category — so the CLASS half of SR2 is asked of the base item only when no
        // reference-modification is written, and the length is the slice's, which the logical record size needs FIXED
        // (GR2) — an integer-literal position and length, as the CONTROL operand's ref-mod requires.
        var codeSfx = _d.DataNameOperands.ReadOperandSuffixes(reference);
        bool codeRefMod = codeSfx.RefMods > 0;
        // ⛔ "AN ALPHANUMERIC DATA ITEM" IS THE CATEGORY (§2023:8.5.2.1: a class or category named in the rules of COBOL
        // "refers to the category unless class is specifically indicated"), so it asks the ONE category reader every
        // rule so worded asks (ASSIGN USING, FILE STATUS, the record keys) — never the class lattice, whose
        // alphanumeric answer for a strongly-typed group is §2023:15.3 AR2's reading of a function ARGUMENT.
        string? why = !codeRefMod && !ItemCategory.IsAlphanumeric(item, Edition.Edition)
                ? $"is not an alphanumeric data item (it is {ItemCategory.Face(item, Edition.Edition)})"
            : codeRefMod && (codeSfx.RefMods > 1 || codeSfx.NonLiteral || codeSfx.BeyondHostLimit || codeSfx.Start is null)
                ? "is reference-modified with a leftmost-position or length that is not a single integer literal, so the "
                  + $"characters it occupies in every logical record ({Edition.Edition.CiteFrom2002("§2002:13.16.12.3 GR2", "§2023:13.18.12.4 GR2", y2014: "§2014:13.18.12.3 GR2")}) are not a fixed number"
            : RecordTree.OdoTableBeneath(item) is { } odo
                ? $"is a group with the occurs-depending-on table '{odo.DisplayName}' subordinate to it"
            : item.IsGroup && RecordTree.HasVariableLengthSubordinate(item)
                ? "is a variable-length group"
            : item.IsDynamicLength || item.IsDynamicTable
                ? "is a dynamic-length elementary item"
            : null;
        if (why is not null)
        {
            RefuseCodeIdentifier(Edition, model, code, why);
            return;
        }
        code.Length = codeRefMod
            ? Math.Max(0, codeSfx.Length ?? item.DisplayTextWidth - codeSfx.Start!.Value + 1)
            : item.DisplayTextWidth;
    }

    /// <summary>Report the CODE clause's identifier-1 refused by SR2 for the reason <paramref name="why"/>, whichever phase asked the rule.</summary>
    internal static void RefuseCodeIdentifier(EditionContext edition, ReportModel model, ReportCodeModel code, string why)
    {
        const string from2014 = "shall reference an alphanumeric data item that is not an occurs-depending-on group item, a "
            + "variable-length group, or a dynamic-length elementary item";
        code.Refused = true;
        edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"RD '{model.DisplayName}': the CODE clause names '{code.Written}', which {why}: identifier-1 "
            // COBOL-2002 words the rule otherwise.
            + edition.Edition.Choose("shall represent an alphanumeric data item and shall not be a variable-length data item",
                from2014, y2002: "shall represent an alphanumeric data item and shall not be a variable-length data item", y2014: from2014)
            + $" ({edition.Edition.CiteRuleFrom2002("§2002:13.16.12.2 SR2", "§2023:13.18.12.3 SR2", y2014: "§2014:13.18.12.2 SR2")})");
    }

    /// <summary>Size the line of a report whose file's RECORD clause gives the logical record size. §2023:13.18.12.4 GR2 — the CODE characters
    /// "are not included in the descriptions of the lines in the report,
    /// but are included in the logical record size": the record is the code PLUS the line. The record's size is
    /// the maximum the RECORD clause establishes (§2023:14.9.30.4 GR6) in ANY of its three formats (§2023:13.18.43.4 GR6
    /// integer-1, GR7 integer-3, GR18 integer-5), the one reading FileModel.RecordClause gives
    /// every consumer.
    /// A column past it is cut from the record (the Annex A.1 159) latitude, docs/CONFORMANCE.md DOC-A.1-159) —
    /// the occupancy GR4 reads is NOT cut with it (ReportLineImage).
    /// <para>The record holds the CODE characters first (§1985:XIII.3.6.4 GR1, §2023:13.18.12.4 GR1), so a record shorter than
    /// the code cannot hold it: refused (COBOL7441), never written longer than the record. A record
    /// exactly the code's size leaves the line no column: the record is the code alone.</para>
    /// <para>Asked again by the procedure phase for a code whose length only the binding of identifier-1 gives.</para></summary>
    internal static void SizeLineOfRecord(EditionContext edition, ReportModel model)
    {
        if (model.File?.RecordClause?.Upper is not { } record) return;
        int codeLength = model.Code?.Length ?? 0;
        if (record < codeLength && model.Code is { } code)
        {
            edition.Error(DiagnosticCatalog.ReportRecordShorterThanCode, $"RD '{model.DisplayName}': the CODE clause "
                + $"{code.Written} places {codeLength} character{(codeLength == 1 ? "" : "s")} at the start of every logical record, "
                + $"and the RECORD clause of file '{model.File.DisplayName}' gives a record of {record} "
                + edition.Edition.Cite("(§1985:XIII.3.6.4 GR1)", "(ISO §2023:13.18.12.4 GR1)", y2002: "(ISO §2002:13.16.12.3 GR1)", y2014: "(ISO §2014:13.18.12.3 GR1)"));
        }
        model.LineWidth = Math.Max(0, record - codeLength);
    }

    /// <summary>The occurrence of a report OCCURS DEPENDING ON object its subscripts name (COBOL-2002, §2002:13.16.36.2 SR2): literals
    /// screened, any other form bound (<see cref="DataNameOccurrences.ResolveClauseOccurrence"/>) into <see cref="ReportOccursSpec.DependingOccurrence"/>.
    /// False having reported.</summary>
    private bool ResolveReportDependingOccurrence(ReportOccursSpec spec, DataItem item, ReportModel model, WrittenDataName operand)
    {
        string face = $"RD '{model.DisplayName}': OCCURS … DEPENDING ON";
        if (_d.ClauseSyntax.OccursDependingOperands.TryGetValue(spec, out var runTime))
        {
            // A subscript of any other form (§2002:8.4.1.2.1) is bound by the one clause-operand reader, read where the count is.
            if (_d.DataNameOccurrences.ResolveClauseOccurrence(item, SubscriptedClauseOperand.OccursDependingOn, runTime, face, operand, spec.DependingAt, report: model) is not { } occurrence)
                return false;
            spec.DependingOccurrence = occurrence;
            return true;
        }
        return spec.DependingOccurrence.Constants is not { } literal
            || _d.DataNameOccurrences.ScreenClauseOperandOccurrence(item, SubscriptedClauseOperand.OccursDependingOn, literal, face, operand, spec.DependingAt);
    }

    /// <summary>Resolve one repeating entry's <c>DEPENDING ON data-name-1</c> (ISO §2023:13.18.38 Format 3) and apply
    /// §2023:13.18.38.3 SR17 — "Data-name-1 shall describe an integer". Reported once per repeating entry.</summary>
    private void ResolveReportOccursDepending(ReportOccursSpec spec, ReportModel model, HashSet<ReportOccursSpec> seen)
    {
        if (spec.DependingOperand is not { } operand || !seen.Add(spec)) return;
        // The ONE clause-operand resolver (§2023:8.4.2.2 uniqueness; silent for an operand the capture refused).
        spec.DependingItem = _d.DataNameOperands.ResolveClauseOperand(operand, $"RD '{model.DisplayName}': OCCURS … DEPENDING ON", spec.DependingAt, out _,
            inReportSection: true);
        if (spec.DependingItem is null) return;
        // Where the row admits a subscript (COBOL-2002, §2002:13.16.36.2 SR2), the count is the occurrence the subscripts select;
        // a refusal leaves no count, so the rules below stay silent.
        if (!ResolveReportDependingOccurrence(spec, spec.DependingItem, model, operand))
        {
            spec.DependingItem = null;
            return;
        }
        // SR17 read exactly as the data-division OCCURS reads it (an index item is NOT an integer data item).
        if (spec.DependingItem.Pic is not { IsIntegerDescription: true })
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"RD '{model.DisplayName}': OCCURS … DEPENDING ON "
                + $"'{spec.DependingOperand?.Name}' — data-name-1 shall describe an integer (ISO §2023:13.18.38.3 SR17)");
        // SR18 is a FORMATS 2 AND 3 rule: a report group entry is subordinate to its report
        // description entry, which §2023:13.18.27.3 SR1e lets carry the GLOBAL clause — the data-division twin is
        // Passes/OdoResolvePass.cs#DependingAttributeFault, over the same global-name answer (DataItem.IsGlobalName).
        if (model.IsGlobal && _d.IsDescribedInContainer(spec.DependingItem))
        {
            using var _ = Editions.DiagnosticCursorExtensions.At(Edition, spec.DependingAt);
            Edition.Error(DiagnosticCatalog.OccursDependingAttributeMismatch, $"RD '{model.DisplayName}': OCCURS … DEPENDING ON "
                + $"'{spec.DependingOperand?.Name}' — the report is global and data-name-1 is described in the data division of a "
                + "containing program: \"shall reference a data item that is described in the same data division\" "
                + "(ISO §2023:13.18.38.3 SR18)");
        }
        else if (model.IsGlobal && !spec.DependingItem.IsGlobalName)
        {
            using var _ = Editions.DiagnosticCursorExtensions.At(Edition, spec.DependingAt);
            Edition.Error(DiagnosticCatalog.OccursDependingAttributeMismatch, $"RD '{model.DisplayName}': OCCURS … DEPENDING ON "
                + $"'{spec.DependingOperand?.Name}' — the report is global and data-name-1 is not a global name: \"If the OCCURS "
                + "clause is specified in an entry subordinate to one containing the GLOBAL clause, data-name-1, if "
                + "specified, shall be a global name\" (ISO §2023:13.18.38.3 SR18)");
        }
    }

    /// <summary>⛔ THE FD SIDE OF THE report-name ↔ REPORT-clause CORRESPONDENCE. The binding below walks
    /// the RDs and takes the first FD that names each, so the rules about the FDs' own REPORT clauses were never asked:
    /// §2023:13.18.46.3 SR1 — "Each report-name-1 shall be the subject of a report description entry in the report
    /// section of the same source element" (a REPORT clause naming no RD), and §2023:13.18.46.3 SR2 — "Each report-name-1
    /// may appear in only one REPORT clause" (with §2023:13.14.3 SR1, "one and only one REPORT clause specifying
    /// report-name-1"). SR2 counts clauses, so a name repeated inside one clause keeps it and associates the one report with the
    /// file. The RD named by NO clause is the third arm of §2023:13.14.3 SR1 and is reported where the file is resolved.</summary>
    private void ScreenReportClauseNames()
    {
        var firstClause = new Dictionary<ReportModel, FileModel>(ReferenceEqualityComparer.Instance);
        foreach (var file in _d.State.Files.Declared)
            foreach (var clauseName in file.ReportNames)
            {
                var (name, at) = clauseName;
                using var _ = Edition.At(at);   // each rule is about the report-name as written
                // The REPORT clause's report-name-1 is a reference to a report description entry of the same source element
                // (§2023:13.18.46.3 SR1), so it identifies an RD of this element's own (NameReach.Own).
                if (_d.Symbols.IdentifyReport(_d.FileSection.WrittenReportName(clauseName), report: true, NameReach.Own)
                    is not { } named)
                    Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"file '{file.DisplayName}': the REPORT clause names "
                        + $"'{name}', which is not the subject of a report description entry in the report section: each "
                        + $"report-name-1 shall be ({Edition.Edition.CiteRuleByChain("§2023:13.18.46.3 SR1", y2002: "§2002:13.16.44.2 SR1", y2014: "§2014:13.18.46.2 SR1")})");
                else if (!firstClause.TryAdd(named, file) && firstClause[named] is var first && !ReferenceEquals(first, file))
                    Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"file '{file.DisplayName}': the REPORT clause names "
                        + $"'{name}', which is already named by the REPORT clause of file '{first.DisplayName}': each "
                        + $"report-name-1 may appear in only one REPORT clause ({Edition.Edition.CiteRule("§1985:XIII.3.3.3 SR2", "§2023:13.18.46.3 SR2; §2023:13.14.3 SR1", y2002: "§2002:13.16.44.2 SR2; §2002:13.12.2 SR1", y2014: "§2014:13.18.46.2 SR2; §2014:13.14.2 SR1")})");
            }
    }

    /// <summary>ISO §2023:13.18.12.3 SR3 — "If the CODE clause is specified for any report, it shall be specified for each
    /// report associated with the same report file." The code is what tells one report's records from another's on a
    /// shared file (§2023:13.18.12.1), so a file whose reports disagree about having one has records that cannot be told
    /// apart. Asked of the reports each FD's REPORT clause names (§2023:13.18.46), over what was WRITTEN.</summary>
    private void ScreenReportCodeAgreement()
    {
        foreach (var file in _d.State.Files.Declared)
        {
            if (file.ReportNames.Count < 2) continue;
            var members = _scope.Declared.Where(r => file.ReportNames.Any(n => _d.Symbols.Declared.NamesReport(n, r))).ToList();
            if (members.Any(r => r.CodeWritten) && members.Any(r => !r.CodeWritten))
            {
                // At the first report that omits the clause, the one the rule is violated by.
                using var _ = Edition.At(members.First(r => !r.CodeWritten).At);
                Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"file '{file.DisplayName}': the CODE clause is specified for "
                    + $"{string.Join(", ", members.Where(r => r.CodeWritten).Select(r => $"'{r.DisplayName}'"))} but not for "
                    + $"{string.Join(", ", members.Where(r => !r.CodeWritten).Select(r => $"'{r.DisplayName}'"))}: if the CODE clause is "
                    + "specified for any report, it shall be specified for each report associated with the same report file "
                    + $"({Edition.Edition.CiteRuleByChain("§2023:13.18.12.3 SR3", y2002: "§2002:13.16.12.2 SR3", y2014: "§2014:13.18.12.2 SR3")})");
            }
        }
    }

    /// <summary>Post-build resolution for every report (the <c>ResolveFiles</c> pattern — runs after the storage
    /// forest is complete): the owning FILE (§2023:13.18.46), SOURCE / CONTROL / SUM-addend data items, CH/CF control
    /// levels (§2023:13.18.57.3 SR10/SR11), RESET levels, and the report's line width.</summary>
    internal void ResolveReports()
    {
        ScreenReportClauseNames();
        ScreenReportCodeAgreement();
        foreach (var model in _scope.Declared)
        {
            // ⛔ EVERY POST-BUILD RULE OF THE REPORT IS POSITIONED: the walkers that position the cursor
            // (BindReportSection, BindReportEntry) have finished by now, so without this scope each rule below printed
            // with no file and line. The report's own position is the floor; the loops below narrow it to the entry,
            // the printable item, the CODE clause or the SUM addend the rule is about.
            using var reportAt = Edition.At(model.At);
            // The owning file: the FD whose REPORT(S) clause names this report (§2023:13.14.3 SR1 — one and only one such
            // clause; a name in none is reported here, a name in several by ScreenReportClauseNames). A report may
            // share its file with others (§2023:13.18.46.4 GR1 — each has its own engine over the one connector).
            model.File = _d.State.Files.Declared.FirstOrDefault(f =>
                f.ReportNames.Any(rn => _d.Symbols.Declared.NamesReport(rn, model)));
            // A clause that names it and was refused with its entry is a clause all the same: that refusal is the report.
            if (model.File is null
                && !_d.State.Files.Declared.Any(f => f.RefusedReportNames.Any(rn => _d.Symbols.Declared.NamesReport(rn, model))))
                Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"RD '{model.DisplayName}' is not named in any file description "
                    + "entry's REPORT clause: there shall be one and only one REPORT clause specifying report-name-1 "
                    + $"({Edition.Edition.CiteRuleByChain("§2023:13.14.3 SR1", y2002: "§2002:13.12.2 SR1", y2014: "§2014:13.14.2 SR1")})");

            foreach (var ctl in model.Controls)
                if (!ctl.IsFinal && ctl.Operand is { } op)
                {
                    ctl.Item = _names.LookupQualified(op.Operand, $"RD '{model.DisplayName}': CONTROL operand", out bool ctlAmbiguous);
                    if (ctl.Item is null && !ctlAmbiguous)
                    {
                        // §2023:13.18.16.3 SR2 — "Data-name-1 shall not be defined in the report section." The report
                        // section's own names never enter ByName, so such an operand FAILS RESOLUTION: the right
                        // verdict under the wrong rule, and it would change meaning the day those names join
                        // ByName. This arm gives SR2 its own rejection, asked only AFTER resolution failed —
                        // a name declared in ordinary storage TOO resolves there (§2023:8.4.2.1) and is not an SR2
                        // reference, which is the §2023:13.15.3 SR16 scan's own reasoning.
                        if (_names.IsReportSectionOnlyName(op.Operand.Name))
                            Edition.Error(DiagnosticCatalog.ReportControlOperandShape, $"RD '{model.DisplayName}': CONTROL operand '{op}' names a "
                                + "report section data item: data-name-1 shall not be defined in the report "
                                + $"section ({Edition.Edition.CiteRuleByChain("§2023:13.18.16.3 SR2", y2002: "§2002:13.16.15.2 SR2", y2014: "§2014:13.18.16.2 SR2")})");
                        else
                            Edition.Error(DiagnosticCatalog.ReportControlOperandUnresolved, $"RD '{model.DisplayName}': CONTROL operand '{op}' does not "
                                + $"resolve to a data item ({EditionInfo.Designated(Edition.Edition.Citation())})");
                    }
                    // The prior control is stored in the control data item before a control footing is printed, so a CAPACITY
                    // register, which only a SET statement may store into, is no control data item.
                    else if (ctl.Item is { } stored && _d.DataNameOperands.StoredCapacityRegisterRefused(stored, $"RD '{model.DisplayName}': CONTROL operand '{op}'",
                                 "a control break stores the prior value in the control data item ("
                                 + Edition.Edition.CiteRule("§2014:13.18.16.3 GR4a", "§2023:13.18.16.4 GR4a", y2002: "§2002:13.16.15.3 GR4a", y2014: "§2014:13.18.16.3 GR4a") + ")"))
                        ctl.Item = null;
                    // COBOL-2002 names an OCCURS item by its subscripted reference (§2002:8.4.1.2.2 SR5), so its SR3-equivalent
                    // is the written subscripts' own rules, asked by the one clause-operand reader, which binds a subscript of any
                    // form into the positions each GENERATE and TERMINATE identifies (ReportControlModel.Held); the later editions'
                    // "subject to an OCCURS clause" is ControlOperandShapeViolation's first arm.
                    else if (ctl.Item is { } occItem && !ResolveControlOccurrence(model, ctl, op, occItem))
                    { /* reported by the screen */ }
                    else if (ctl.Item is { } ctlItem
                             && ControlOperandShapeViolation(ctlItem, Edition.Edition, occursAdmitted: SubscriptedClauseOperand.Control.AdmitsAt(Edition.Edition),
                                 indexAdmitted: Edition.Edition.ControlOperandMayBeIndexDataItem) is { } shape)
                        Edition.Error(shape.Code, $"RD '{model.DisplayName}': CONTROL operand '{op}' {shape.Clause}");
                    // §2023:8.4.3.3.3 SR1 governs a ref-modded operand here exactly as in the procedure division, and
                    // it is read through the ONE exclusion test so the two paths cannot drift.
                    else if (op.RefModStart is not null && ctl.Item is not null
                             && RefModBinder.RefModExclusion(ctl.Item, Edition.Edition) is { } why)
                        Edition.Error(DiagnosticCatalog.RefModIdentifierNotPermitted, $"RD '{model.DisplayName}': CONTROL operand '{op}': reference "
                            + $"modification of {why} is not permitted ({EditionInfo.Designated(RefModBinder.RefModIdentifierRule(Edition.Edition))})");
                    // The literal BOUNDS are screened by the same one screen the procedure division uses:
                    // a CONTROL operand's positions are integer literals by SR4 and no statement
                    // exists here for an EC-BOUND-REF-MOD checking directive to govern, so a violation is the
                    // error. A zero length is not judged (REF-MOD-ZERO-LENGTH is a per-line directive this data
                    // clause cannot be folded against); the run-time test still owns it.
                    else if (op.RefModStart is { } ctlStart && ctl.Item is { } ctlRmItem
                             && RefModBinder.FixedPositionCount(ctlRmItem) is { } ctlSize
                             && RefModBinder.LiteralRefModRangeViolation(ctlSize, ctlStart, op.RefModLength,
                                 omittedLength: op.RefModLength is null, allowZeroLength: true, Edition.Edition) is { } outOfRange)
                        Edition.Error(DiagnosticCatalog.RefModLiteralOutOfRange,
                            $"RD '{model.DisplayName}': CONTROL operand '{op}': {outOfRange}");
                }

            ScreenControlItemsDistinct(model);   // §1985:XIII.3.7.3 SR2 — COBOL-85 only
            ResolveReportCode(model);   // §2023:13.18.12.3 SR2 / GR2 — the CODE clause's identifier and length

            var seenOccurs = new HashSet<ReportOccursSpec>(ReferenceEqualityComparer.Instance);
            foreach (var group in model.Groups)
            {
                // CH/CF control level (§2023:13.18.57.3 SR10/SR11): match the operand against the CONTROL hierarchy;
                // an omitted operand selects the sole control.
                if (group.Kind is ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting)
                {
                    group.ControlLevel = group.ControlFinal
                        ? model.Controls.FindIndex(c => c.IsFinal)
                        : group.ControlOperand is { } gcn
                            ? ControlLevelOf(model, gcn)
                            : model.Controls.Count == 1 ? 0 : -1;
                    if (group.ControlLevel < 0)
                        Edition.Error(DiagnosticCatalog.ReportControlTypeOperand, $"RD '{model.DisplayName}': the TYPE C{(group.Kind == ReportGroupKindModel.ControlHeading ? "H" : "F")} operand "
                            + $"{(group.ControlOperand is { } d ? $"'{d}' " : "")}shall be the same as one of the "
                            + "operands of the CONTROL clause ("
                            + Edition.Edition.CiteRule("§1985:XIII.3.20.3 SR4", "§2023:13.18.57.3 SR10/SR11", y2002: "§2002:13.16.55.2 SR10/SR11", y2014: "§2014:13.18.57.2 SR10/SR11") + ")");
                }
                foreach (var ln in group.Lines)
                    foreach (var f in ln.Fields)
                    {
                        using var fieldAt = Edition.At(f.Entry);   // the printable item's entry
                        foreach (var fs in f.Sources)   // EVERY operand of a multi-operand SOURCE clause (§2023:13.18.53.2)
                        {
                            if (fs is FieldReferenceSource legacySource) ScreenSourceControlData(model, group, legacySource);
                            switch (fs)
                            {
                                // §2023:13.18.53.3 SR4 — "If identifier-1 specifies a report section item, it shall be a report
                                // counter identifier or a sum counter defined in the current report." identifier-1 is
                                // screened by the SAME walk the expression arm is (below), and resolved by the same
                                // host binder in the procedure phase.
                                case FieldReferenceSource rs when _names.ReportSectionNameIn(_d.ClauseSyntax.SourceIdentifiers[rs], model) is { } badRef:
                                    Edition.Error(DiagnosticCatalog.ReportExpressionOperandSection, $"RD '{model.DisplayName}': SOURCE "
                                        + $"'{rs.Written}' names the report section item '{badRef}', which is neither a "
                                        + "report counter nor a sum counter of this report. If identifier-1 specifies a "
                                        + "report section item, it shall be a report counter identifier or a sum counter "
                                        + "defined in the current report ("
                                        + Edition.Edition.CiteRule("§1985:XIII.3.18.3 SR1", "§2023:13.18.53.3 SR4", y2002: "§2002:13.16.51.2 SR4", y2014: "§2014:13.18.53.2 SR4") + ").");
                                    rs.Rejected = true;
                                    break;
                                // §2023:13.18.53.3 SR4, last sentence — "This same Syntax rule applies to any
                                // identifier appearing in arithmetic-expression-1": a report-section identifier
                                // inside the expression shall be a report counter or a sum counter OF THIS
                                // REPORT. The identifiers themselves are resolved by the ONE expression binder
                                // in the procedure phase.
                                case FieldComputeSource cs when _names.ReportSectionNameIn(_d.ClauseSyntax.SourceExpressions[cs].Operand, model) is { } bad:
                                    Edition.Error(DiagnosticCatalog.ReportExpressionOperandSection, $"RD '{model.DisplayName}': SOURCE "
                                        + $"'{cs.Written}' contains '{bad}', which names a report section item that "
                                        + "is neither a report counter nor a sum counter of this report. An "
                                        + "identifier of a SOURCE clause — including any identifier inside "
                                        + "arithmetic-expression-1 — may name a report section item only in those "
                                        + "two shapes ("
                                        + Edition.Edition.CiteRule("§1985:XIII.3.18.3 SR1", "§2023:13.18.53.3 SR4", y2002: "§2002:13.16.51.2 SR4", y2014: "§2014:13.18.53.2 SR4") + ").");
                                    cs.Rejected = true;
                                    break;
                            }
                        }
                        // OCCURS … DEPENDING ON data-name-1 (§2023:13.18.38 Format 3): resolved on the SOURCE operand's
                        // pattern, ONCE per repeating entry (every repetition's guard shares its one spec).
                        foreach (var g in f.RepetitionGuards)
                            ResolveReportOccursDepending(g.Spec, model, seenOccurs);
                    }
            }

            // §2023:13.18.35.3 SR6 — the line set of each group, asked once every group's control level is resolved (the
            // §2023:13.18.57.4 GR7d limits of a body group read the OR PAGE control headings by level).
            _layout.ScreenReportGroupCensus(model);   // §2023:13.18.57.3 SR13–SR15, over the resolved control levels
            _layout.ScreenReportGroupLines(model);

            foreach (var sum in model.Sums)
            {
                foreach (var term in sum.Terms)
                {
                    foreach (var addend in term.Addends) Sums.ResolveSumAddend(addend, term, sum, model);
                    foreach (var det in term.Upon) Sums.ResolveUponDetail(det, model);
                    ReportSumResolver.RecordUponTriggers(term, model);
                }
                // A SUM entry with no printable item still carries its occurrence's DEPENDING tests (§2023:13.18.54.4
                // GR10 — the reset of an absent occurrence is suppressed), so its specs resolve here too; the
                // seen-set keeps it once per repeating entry.
                foreach (var g in sum.RepetitionGuards)
                    ResolveReportOccursDepending(g.Spec, model, seenOccurs);
                if (sum.ResetFinal)
                    sum.ResetLevel = model.Controls.FindIndex(c => c.IsFinal);
                else if (sum.ResetOperand is { } rn)
                    sum.ResetLevel = ControlLevelOf(model, rn);
                if ((sum.ResetFinal || sum.ResetOperand is not null) && sum.ResetLevel < 0)
                {
                    using var at = Edition.At(sum.ResetAt);   // the RESET phrase that names the operand
                    Edition.Error(DiagnosticCatalog.ReportResetNotControlOperand, $"RD '{model.DisplayName}': RESET ON '{sum.ResetOperand?.ToString() ?? "FINAL"}' is "
                        + "not an operand of the CONTROL clause ("
                        + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR4", "§2023:13.18.54.3 SR8", y2002: "§2002:13.16.52.2 SR7", y2014: "§2014:13.18.54.2 SR8") + ")");
                }
                else if (sum.ResetLevel >= 0 && sum.PrintedIn is { Kind: ReportGroupKindModel.ControlFooting, ControlLevel: >= 0 } footing)
                    Sums.ScreenResetLevel(model, sum, footing);
            }

            // PRESENT WHEN SR16 (§2023:13.15.3): condition-1 shall not reference a sum counter, LINE-COUNTER,
            // PAGE-COUNTER, or another report section data item. Scanned over each DISTINCT captured condition
            // (an entry's condition appears in every subordinate chain) against this RD's report-section names.
            CheckConditionOperands(model);

            // §2023:8.4.2.3.3 SR8 — no sum counter, LINE-COUNTER or PAGE-COUNTER as a report section subscript, asked once
            // every report is described (a sum counter may belong to a later report description).
            _names.ScreenReportSubscripts(model);
            _names.ScreenReportVaryingCounters(model);

            // VARYING SR2 (§2023:13.18.64.3): data-name-1 shall not be defined elsewhere in the source element — the arm over
            // what ELSE defines the name (the two over other VARYING clauses are ScreenReportVaryingClauses', and a name of
            // another type is the declaration funnel's). Every entry, constant and report of the source element is described
            // by now, and every CAPACITY register is declared.
            foreach (var (name, declaration) in model.VaryingNames)
                if ((_d.Symbols.DefinedElsewhere(null, name) ?? _d.Symbols.CapacityRegisters.Defines(null, name)) is { } elsewhere)
                {
                    using var declarationAt = Edition.At(declaration);
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}' VARYING '{name}': '{name}' is also {elsewhere}; "
                        + $"data-name-1 shall not be defined elsewhere in the source element ({VaryingRule(2)})");
                }

            // Line width: the FD's fixed RECORD CONTAINS, else the widest NOMINAL field extent — absolute
            // operands at column + width − 1; relative (PLUS) operands walked against the line's horizontal
            // counter with every item present (§2023:13.18.14.4 GR7–GR9; presentation-time absence only SHRINKS the
            // occupied extent, so the all-present walk is the width bound).
            int widest = 1;
            var arrangementReported = new HashSet<(ReportEntry?, ReportEntry?, int)>();
            foreach (var g in model.Groups)
                foreach (var ln in g.Lines)
                {
                    foreach (var p in NominalPlacements(ln))
                    {
                        // GR6 c)/d): integer-1 and the printable-size fix the leftmost column, and a line has no
                        // column before 1 — the standard states no outcome for it, so it is refused here (COBOL2712).
                        if (p.Left < 1 && p.Spec.Kind == ReportColumnKindModel.Absolute && p.Spec.Alignment != ReportColumnAlignment.Left)
                        {
                            using var placementAt = Edition.At(p.Field.Entry);   // the entry whose COLUMN clause it is
                            Edition.Error(DiagnosticCatalog.ReportColumnLeftOfLine, $"RD '{model.DisplayName}' entry "
                                + $"'{p.Field.PrintItem.DisplayName}': COLUMN {p.Spec.Alignment.ToString().ToUpperInvariant()} "
                                + $"{p.Spec.Value} with a printable-size of {p.Size} puts the item's leftmost column at {p.Left}, "
                                + "before column 1 (ISO §2023:13.18.14.4 GR6 c)/d))");
                        }
                        widest = Math.Max(widest, p.Right);
                    }
                    _layout.ScreenReportColumnArrangement(model, ln, arrangementReported);
                }
            model.LineWidth = widest;
            SizeLineOfRecord(Edition, model);
        }
        // SR4 e) is asked of the references of EVERY report at once: a chain may leave one report description and
        // come back (SR4 g) lets data-name-1 name an entry of a different one). SR4 e) is COBOL-2002's
        // (§2002:13.16.52.2 SR3e), the companion of the dependency order (DialectBehavior.SumAdditionsInDependencyOrder):
        // at 1985 a counter-to-counter reference is a crossfoot within one group or a roll forward to a higher one
        // (§1985:XIII.3.19.3 SR1), crossfooting runs in the order the counters are defined (§1985:XIII.3.19.4 GR9a), so
        // every chain has an answer, and a counter that is its own addend adds "the initial value of that sum counter at
        // the time of summation".
        if (DialectBehaviors.IsActive(DialectBehavior.SumAdditionsInDependencyOrder, Edition.DialectLevel))
            Sums.ScreenRolledChains();
    }

    /// <summary>The §2023:13.15.3 SR16 scan: no PRESENT WHEN condition of <paramref name="model"/> may reference
    /// LINE-COUNTER, PAGE-COUNTER, a sum counter, or another report section data item (group / printable-entry
    /// names). Token-level scan over each PRESENT WHEN condition the report WRITES — read off the written entries
    /// (<see cref="ReportModel.WrittenEntries"/>), the <see cref="ReportEntryScreens.ScreenReportEntryClausePresence"/> shape, because
    /// the rule is about the clause as written: a condition on an entry that produces no line, no printable field
    /// and no counter (a body group with no LINE clause, say) is a PRESENT WHEN clause all the same. The names it may not reference are those of EVERY report description of the source element
    /// ("other report section data item"), not this RD's alone.</summary>
    private void CheckConditionOperands(ReportModel model)
    {
        // Each condition refused here is recorded, so the procedure phase does not bind it a second time and word the
        // same reference again under §2023:13.8.6.2.3, the other sections' rule (one verdict).
        var conds = new List<Core.ConditionContext>();
        foreach (var ge in model.WrittenEntries.Select(e => _d.ClauseSyntax.ReportEntries[e]))
            foreach (var clause in ge.reportGroupBody().reportGroupClause())
                if (clause.reportPresentWhenClause()?.condition() is { } cond) conds.Add(cond);
        if (conds.Count == 0) return;

        // A name also declared in ordinary storage resolves THERE (never to the report item), so it is not an
        // SR16 reference — only report-section-exclusive names are scanned (no textual false positives). The SAME
        // set answers §2023:13.18.16.3 SR2 for a CONTROL operand, so it is built in ONE place.
        var names = _d.Symbols.ReportSectionOnlyNames();

        foreach (var cond in conds)
        {
            using var _ = Edition.At(cond);
            // The register is a LINE_COUNTER / PAGE_COUNTER token as an operand but a SUBSCRIPT-mode word inside the
            // parentheses of a subscript (`TE(PAGE-COUNTER)`), which a token-type test never saw —
            // so the word is asked, which both spellings share.
            if (HasWord(cond, "LINE-COUNTER") || HasWord(cond, "PAGE-COUNTER"))
            {
                Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}': a PRESENT WHEN condition shall not "
                    + $"reference LINE-COUNTER or PAGE-COUNTER (ISO §2023:13.15.3 SR16{Since2002})");
                _d.ClauseSyntax.PresentWhenOf(cond).Refuse();
            }
            foreach (var n in names)
                if (ReferenceWriting(cond, n) is { } reference)
                {
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}': a PRESENT WHEN condition shall not "
                        + $"reference the report section data item '{reference}' (ISO §2023:13.15.3 SR16{Since2002})");
                    _d.ClauseSyntax.PresentWhenOf(cond).Refuse();
                    break;
                }
        }
    }

    /// <summary>⛔ THE ONE "is this one of the CONTROL clause's operands" TEST — the level of the
    /// CONTROL operand <paramref name="operand"/> names, or −1. Both clauses that name a control level ask this
    /// question in the same words: §2023:13.18.57.3 SR10 ("shall be the same as one of the operands of the CONTROL
    /// clause of the corresponding report description entry") and §2023:13.18.54.3 SR8 ("shall be an operand of the
    /// CONTROL clause of the current report description"); COBOL-85 says it of the data-name
    /// (§1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the data-names specified in the CONTROL clause for this
    /// report"). One comparison serves both clauses, in two steps:
    /// <list type="number">
    /// <item>the WRITTEN reference, ref-mod included, which is what §2023:13.18.16.3 SR6 makes unique — so two
    /// operands that SR6 lets "refer to the same physical data item" stay two levels;</item>
    /// <item>failing that, the data item the reference NAMES with the same ref-mod: "A name may be qualified even
    /// though it does not need qualification; if there is more than one combination of qualifiers that ensures
    /// uniqueness, then any such set may be used" (§2023:8.4.2.2.3 SR2), so <c>WS-A</c> and <c>WS-A OF G1</c> name
    /// one item, and a RESET ON or TYPE operand written with other qualifiers than the CONTROL operand names that
    /// level. A reference that names no single item matches nothing here; the lookup reports
    /// nothing, because the clause's own refusal follows.</item>
    /// </list></summary>
    /// <summary>The CONTROL operand's occurrence, its subscripts screened and bound by the one clause-operand reader
    /// (<see cref="DataNameOccurrences.ResolveClauseOccurrence"/>) into <see cref="ReportControlModel.Occurrence"/>. False having reported.</summary>
    private bool ResolveControlOccurrence(ReportModel model, ReportControlModel ctl, ReportControlRef op, DataItem item)
    {
        if (!_d.ClauseSyntax.ControlOperands.TryGetValue(op, out var written)) return true;
        if (_d.DataNameOccurrences.ResolveClauseOccurrence(item, SubscriptedClauseOperand.Control, written, $"RD '{model.DisplayName}': CONTROL operand",
                op.Operand, WiseOwl.Cobol.Frontend.Common.ExpansionToken.CursorOf(written.Start), report: model) is not { } occurrence)
            return false;
        ctl.Occurrence = occurrence;
        return true;
    }

    private int ControlLevelOf(ReportModel model, ReportControlRef operand)
    {
        for (int i = 0; i < model.Controls.Count; i++)
            if (model.Controls[i].Operand is { } c && c.SameOperandAs(operand)) return i;
        if (_d.Symbols.IdentifyDataName(operand.Operand, Model.Scope.Program).Single is not { } named) return -1;
        for (int i = 0; i < model.Controls.Count; i++)
            if (model.Controls[i] is { Item: { } item, Operand: { } c } && ReferenceEquals(item, named)
                && c.RefModStart == operand.RefModStart && c.RefModLength == operand.RefModLength
                && c.Subscript == operand.Subscript)
                return i;
        return -1;
    }
}
