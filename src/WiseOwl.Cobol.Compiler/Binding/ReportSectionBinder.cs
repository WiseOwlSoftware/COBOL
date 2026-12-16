// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;
using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportPageGeometry;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// The REPORT SECTION's binder (ISO/IEC 1989:2023 §2023:13.8 report section / §2023:13.14 report description / §2023:13.15 report group
/// description; docs/REPORT_WRITER_DESIGN.md §3): binds each RD
/// entry into a <see cref="ReportModel"/> (<see cref="BindReportSection"/>), resolves the names those entries use once the data
/// division is built (<see cref="ResolveReports"/>), makes a container's GLOBAL reports visible
/// (<see cref="InheritContainerReports"/>) and answers the report-item refusal every other section's name lookup asks
/// (<see cref="ReportEntryReferenceRefused"/>, §2023:13.8.6.2.3). It writes <paramref name="scope"/>, the facts later phases read, and
/// reaches the data binder's shared helpers (clause-operand resolution, picture screens, unique ids) through
/// <paramref name="host"/>, the <see cref="DataBinder"/> that owns it.
/// </summary>
internal sealed class ReportSectionBinder(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>The one capture of an operand that names a control (<see cref="ReportControlOperands"/>).</summary>
    private readonly ReportControlOperands _controls = new(host, scope);

    /// <summary>The walk of the report group entries (<see cref="ReportEntryBinder"/>), which shares the driver's parts.</summary>
    private ReportEntryBinder Entries => field ??= new(_d, _scope, _controls, Screens, Operands);

    /// <summary>The SOURCE, SUM and VALUE operands (<see cref="ReportOperandBinder"/>), which share <see cref="_controls"/> and <see cref="Screens"/>.</summary>
    private ReportOperandBinder Operands => field ??= new(_d, _scope, _controls, Screens);

    /// <summary>The screens over the bound groups that the resolve loop asks (<see cref="ReportLayoutScreens"/>).</summary>
    private readonly ReportLayoutScreens _layout = new(host, scope);

    /// <summary>The NEXT GROUP clause (<see cref="ReportNextGroupBinder"/>).</summary>
    private readonly ReportNextGroupBinder _nextGroup = new(host, scope);

    /// <summary>The rules over the written entries and the two per-item screens (<see cref="ReportEntryScreens"/>).</summary>
    internal ReportEntryScreens Screens { get; } = new(host, scope);

    /// <summary>The RD entry's own clauses (<see cref="ReportDescriptionBinder"/>), which share <see cref="_controls"/>.</summary>
    private ReportDescriptionBinder Description => field ??= new(_d, _scope, _controls);

    /// <summary>⛔ THE ONE POINT A CONTAINER'S GLOBAL REPORTS BECOME VISIBLE to this unit (ISO §2023:13.18.27.4 GR1/GR2):
    /// the end of <see cref="DataBinder.BindDeclarations"/> — after this unit's own report-name and data-names are declared, so
    /// a name it declares hides the container's (§2023:8.4.6.2), and BEFORE <see cref="DataBinder.BindResolve"/>, so every clause of
    /// this unit's own data division that names a report item (FILE STATUS, RELATIVE KEY, OCCURS … DEPENDING ON,
    /// ASSIGN … USING) finds the inherited report when it asks <see cref="ReportSectionBinder.ReportEntryReferenceRefused"/> (§2023:13.8.6.2.3).
    /// Inheriting after the whole <c>Bind</c> left those clauses telling a programmer that a name the container's
    /// report declares is "not defined".</summary>
    internal void InheritContainerReports()
    {
        foreach (var (report, depth) in _d.State.Inherited.Reports)
            _d.Symbols.Reports.InheritReport(report, depth);
    }

    /// <summary>Bind the REPORT SECTION's RD entries into <see cref="ReportScope.Declared"/> (ISO §2023:13.14/§2023:13.15). Runs after
    /// <c>BindFileControl</c>/<c>BindFileSection</c> (the FD REPORT clauses are captured there); SOURCE/CONTROL
    /// data references resolve post-build in <see cref="ResolveReports"/> (the FILE STATUS pattern — one
    /// canonical resolution point).</summary>
    internal void BindReportSection(Core.ProgramUnitContext program)
    {
        var rs = program.dataDivision()?.reportSection();
        if (rs is null) return;
        foreach (var rd in rs.reportDescriptionEntry())
        {
            using var _ = Edition.At(rd);
            if (rd.reportName()?.GetText() is not { } name) continue;
            _d.Words.DeclareUserWord(name, UserWordKind.ReportName);   // §2023:8.3.2.2 — the one declaration funnel
            var model = new ReportModel
            {
                Name = name,
                WrittenName = CobolWordRule.WrittenSpelling(rd.reportName(), name),
                At = Edition.Cursor,   // positioned at the RD by the `using var _ = Edition.At(rd)` above
                WrittenEntries = rd.reportGroupEntry(),
                CsIndex = _scope.Declared.Count,
                Uid = _d.TakeUid(),
                // §2023:13.18.39.4 GR5 — "If integer-2 is omitted, a value of 999 is assumed for the page width" (the PAGE clause
                // below replaces it with integer-2); ANSI X3.23-1985 gives a report no page width at all.
                PageWidth = DialectBehaviors.IsActive(DialectBehavior.ReportPageWidth, Edition.DialectLevel)
                    ? ReportModel.DefaultPageWidth : null,
                // §2023:8.4.3.15.4 GR1 — the counter exists per REPORT, so its register is built here, once, with the
                // RD. The SUM counter's Register is built the same way a few hundred lines below.
                PageCounterRegister = new DataItem
                {
                    Level = 49,
                    DeclaredAt = Edition.Cursor,
                    CobolName = "PAGE-COUNTER",
                    ClrName = $"__pagectr_{_scope.Declared.Count}",
                    Pic = PicInfo.ReportCounterItem(),
                    Uid = _d.TakeUid(),
                },
            };
            Description.BindReportDescriptionClauses(rd, model);
            BindReportGroups(rd, model);
            _d.Symbols.Reports.Declare(model);
        }
    }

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
        if (source.Ref is not Core.DataReferenceContext sourceRef) return;
        if (_d.Symbols.IdentifyDataName(DataBinder.KeyReference(sourceRef), Model.Scope.Program).Single is not { } item) return;
        if (ControlDataReferenceOf(model, group.Kind, item) is not { } hit) return;
        Edition.Error(DiagnosticCatalog.ReportSourceControlData, $"RD '{model.DisplayName}': the SOURCE operand '{source.Written}' of a "
            + $"{ReportGroupTypeWords(group.Kind).ToLowerInvariant()} report group {hit.Relation} '{hit.Control.Display}'; "
            + ControlDataRuleWords(group.Kind, "SOURCE clauses"));
    }

    /// <summary>The level of the RESET operand against the control footing that holds the SUM clause. A level is the operand's
    /// index in the CONTROL clause, so a LOWER level control has the GREATER index (§2023:13.18.16.4 GR1: major to minor).
    /// <list type="bullet">
    /// <item>§2023:13.18.54.3 SR8 (COBOL-2002 and later) — "If the current report group is a control footing, its level of
    /// control shall be a lower level than that of data-name-3": the footing's index is greater than the operand's.</item>
    /// <item>§1985:XIII.3.19.3 SR4 — "Data-name-2 must not be a lower level control than the associated control for the report
    /// group in which the RESET phrase appears": the operand's index is not greater than the footing's.</item>
    /// </list></summary>
    private void ScreenResetLevel(ReportModel model, ReportSumModel sum, ReportGroupModel footing)
    {
        bool legacy = !DialectBehaviors.IsActive(DialectBehavior.SumResetLevelOrder, Edition.DialectLevel);
        if (legacy ? sum.ResetLevel <= footing.ControlLevel : footing.ControlLevel > sum.ResetLevel) return;
        using var at = Edition.At(sum.ResetAt);
        string operand = sum.ResetFinal ? "FINAL" : sum.ResetOperand?.ToString() ?? "?";
        Edition.Error(DiagnosticCatalog.ReportResetLevel, $"RD '{model.DisplayName}': RESET ON {operand} is "
            + Edition.Edition.Cite(
                $"a lower level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control footing "
                    + "that holds the SUM clause; data-name-2 must not be a lower level control than the associated control "
                    + "for the report group in which the RESET phrase appears (§1985:XIII.3.19.3 SR4)",
                $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2023:13.18.54.3 SR8)",
                        y2002: $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2002:13.16.52.2 SR7)",
                        y2014: $"not a higher level control than '{model.Controls[footing.ControlLevel].Display}', the control of the control "
                    + "footing that holds the SUM clause; the control footing's level of control shall be a lower level than "
                    + "that of data-name-3 (ISO §2014:13.18.54.2 SR8)"));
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
        var codeOperand = DataBinder.KeyReference(code.Reference!);
        using var codeAt = Edition.At(code.Reference!);   // identifier-1 as written
        string where = $"RD '{model.DisplayName}': the CODE clause";
        code.Item = LookupQualified(codeOperand, where, out bool ambiguous);
        if (code.Item is not { } item)
        {
            // A report entry's data-name is declared, and §2023:13.15.3 SR7 bars this clause from naming it:
            // the one report-item refusal, under the report section's own rule, not "does not resolve".
            if (!ambiguous
                && !ReportEntryReferenceRefused(default, $"{where} '{code.Written}'", codeOperand.Name, codeOperand.Qualifiers, inReportSection: true))
                Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names '{code.Written}', which does not resolve "
                    + "to a data item (ISO §2023:8.4.2.1; identifier-1 of §2023:13.18.12.2)");
            return;
        }
        // A reference-modified identifier-1 references the §2023:8.4.3.3.4 GR5 unique data item, which GR6 c) makes alphanumeric
        // whatever the base's category — so the CLASS half of SR2 is asked of the base item only when no
        // reference-modification is written, and the length is the slice's, which the logical record size needs FIXED
        // (GR2) — an integer-literal position and length, as the CONTROL operand's ref-mod requires.
        var codeSfx = RefModBinder.ReadOperandSuffixes(code.Reference!);
        bool codeRefMod = codeSfx.RefMods > 0;
        // ⛔ "AN ALPHANUMERIC DATA ITEM" IS THE CATEGORY (§2023:8.5.2.1: a class or category named in the rules of COBOL
        // "refers to the category unless class is specifically indicated"), so it asks the ONE category reader every
        // rule so worded asks (ASSIGN USING, FILE STATUS, the record keys) — never the class lattice, whose
        // alphanumeric answer for a strongly-typed group is §2023:15.3 AR2's reading of a function ARGUMENT.
        string? why = !codeRefMod && !ItemCategory.IsAlphanumeric(item, Edition.Edition)
                ? $"is not an alphanumeric data item (it is {ItemCategory.Face(item)})"
            : codeRefMod && (codeSfx.RefMods > 1 || codeSfx.NonLiteral || codeSfx.BeyondHostLimit || codeSfx.Start is null)
                ? "is reference-modified with a leftmost-position or length that is not a single integer literal, so the "
                  + "characters it occupies in every logical record (§2023:13.18.12.4 GR2) are not a fixed number"
            : DataItem.OdoTableBeneath(item) is { } odo
                ? $"is a group with the occurs-depending-on table '{odo.DisplayNameOrMember}' subordinate to it"
            : item.IsGroup && DataItem.HasVariableLengthSubordinate(item)
                ? "is a variable-length group"
            : item.IsDynamicLength || item.IsDynamicTable
                ? "is a dynamic-length elementary item"
            : null;
        if (why is not null)
        {
            Edition.Error(DiagnosticCatalog.ReportCodeClauseRule, $"{where} names '{code.Written}', which {why}: identifier-1 "
                + "shall reference an alphanumeric data item that is not an occurs-depending-on group item, a "
                + "variable-length group, or a dynamic-length elementary item (ISO §2023:13.18.12.3 SR2)");
            return;
        }
        code.Length = codeRefMod
            ? Math.Max(0, codeSfx.Length ?? item.DisplayTextWidth - codeSfx.Start!.Value + 1)
            : item.DisplayTextWidth;
    }

    /// <summary>Build one RD's report groups from its (flat, level-numbered) group entries. The line-building
    /// rule (ISO §2023:13.15 / REPORT_WRITER_DESIGN §3.3): walking the entries in declaration order, a
    /// 01-level entry opens a new GROUP; an entry whose clauses include a LINE clause OPENS a new report line
    /// (LINE is legal at ANY level — RW101A puts <c>LINE PLUS 1</c> on an 03); an entry with a COLUMN clause
    /// appends a printable field to the CURRENT line. PRESENT WHEN conditions (§2023:13.18.41 Format 1) accumulate
    /// down a level-number stack — a line carries the chain 01→line-entry, a field the chain strictly below the
    /// line entry, a SUM entry the full chain (GR2b: an absent ancestor absents every subordinate,
    /// "irrespective of any PRESENT WHEN clauses they may also contain" — the AND of independent conditions).
    /// Legal-but-unimplemented clauses stage loud (§1.4).</summary>
    private void BindReportGroups(Core.ReportDescriptionEntryContext rd, ReportModel model)
    {
        var entries = rd.reportGroupEntry();
        var runs = ReportEntryScreens.ReportEntryRuns(rd);
        Screens.ScreenReportDescriptionHasGroup(entries, model);
        // The flat screens read the level hierarchy of the WRITTEN entries, so each runs over one run between constant
        // entries: a constant ends the report group before it (see ReportEntryRuns), and an entry
        // after it is subordinate to nothing before it.
        foreach (var (start, end, _) in runs)
        {
            var run = entries[start..end];
            Screens.ScreenReportLevelNumbers(run, model);
            Screens.ScreenReportLineNesting(run, model);
            Screens.ScreenReportLineClauses(run, model);
            Screens.ScreenReportColumnClauses(run, model);
            Screens.ScreenReportEntryClausePresence(run, model);
            _d.ScreenReportSignClauses(run, model);
            Screens.ScreenReportVaryingClauses(run, model);
        }
        Entries.BindReportSectionEntries(entries, runs, model);
        _nextGroup.BindNextGroupClauses(entries, model);
    }

    /// <summary>Resolve one repeating entry's <c>DEPENDING ON data-name-1</c> (ISO §2023:13.18.38 Format 3) and apply
    /// §2023:13.18.38.3 SR17 — "Data-name-1 shall describe an integer". Reported once per repeating entry.</summary>
    private void ResolveReportOccursDepending(ReportOccursSpec spec, ReportModel model, HashSet<ReportOccursSpec> seen)
    {
        if (spec.DependingOperand is not { } operand || !seen.Add(spec)) return;
        // The ONE clause-operand resolver (§2023:8.4.2.2 uniqueness; silent for an operand the capture refused).
        spec.DependingItem = _d.ResolveClauseOperand(operand, $"RD '{model.DisplayName}': OCCURS … DEPENDING ON", spec.DependingAt, out _,
            inReportSection: true);
        if (spec.DependingItem is null) return;
        // Where the row admits a subscript (COBOL-2002, §2002:13.16.36.2 SR2), the count is the occurrence the subscripts select;
        // a refusal leaves no count, so the rules below stay silent.
        if (!_d.ScreenClauseOperandOccurrence(spec.DependingItem, SubscriptedClauseOperand.OccursDependingOn, spec.DependingSubscripts,
                $"RD '{model.DisplayName}': OCCURS … DEPENDING ON", operand, spec.DependingAt))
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
    /// report-name-1": a name repeated inside one clause is the same violation). The RD named by NO clause is the
    /// third arm of §2023:13.14.3 SR1 and is reported where the file is resolved.</summary>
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
                if (_d.Symbols.IdentifyReport(_d.FileControl.WrittenReportName(clauseName), report: true, NameReach.Own)
                    is not { } named)
                    Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"file '{file.DisplayName}': the REPORT clause names "
                        + $"'{name}', which is not the subject of a report description entry in the report section: each "
                        + $"report-name-1 shall be ({Edition.Edition.CiteRuleByChain("§2023:13.18.46.3 SR1", y2002: "§2002:13.16.44.2 SR1", y2014: "§2014:13.18.46.2 SR1")})");
                else if (firstClause.TryGetValue(named, out var first))
                    Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"file '{file.DisplayName}': the REPORT clause names "
                        + $"'{name}', which is already named by the REPORT clause of file '{first.DisplayName}': each "
                        + $"report-name-1 may appear in only one REPORT clause ({Edition.Edition.CiteRule("§1985:XIII.3.3.3 SR2", "§2023:13.18.46.3 SR2; §2023:13.14.3 SR1", y2002: "§2002:13.16.44.2 SR2; §2002:13.12.2 SR1", y2014: "§2014:13.18.46.2 SR2; §2014:13.14.2 SR1")})");
                else
                    firstClause[named] = file;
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
            if (model.File is null)
                Edition.Error(DiagnosticCatalog.ReportClauseNameRule, $"RD '{model.DisplayName}' is not named in any file description "
                    + "entry's REPORT clause: there shall be one and only one REPORT clause specifying report-name-1 "
                    + $"({Edition.Edition.CiteRuleByChain("§2023:13.14.3 SR1", y2002: "§2002:13.12.2 SR1", y2014: "§2014:13.14.2 SR1")})");

            foreach (var ctl in model.Controls)
                if (!ctl.IsFinal && ctl.Operand is { } op)
                {
                    ctl.Item = LookupQualified(op.Operand, $"RD '{model.DisplayName}': CONTROL operand", out bool ctlAmbiguous);
                    if (ctl.Item is null && !ctlAmbiguous)
                    {
                        // §2023:13.18.16.3 SR2 — "Data-name-1 shall not be defined in the report section." The report
                        // section's own names never enter ByName, so such an operand FAILS RESOLUTION: the right
                        // verdict under the wrong rule, and it would change meaning the day those names join
                        // ByName. This arm gives SR2 its own rejection, asked only AFTER resolution failed —
                        // a name declared in ordinary storage TOO resolves there (§2023:8.4.2.1) and is not an SR2
                        // reference, which is the §2023:13.15.3 SR16 scan's own reasoning.
                        if (IsReportSectionOnlyName(op.Operand.Name))
                            Edition.Error(DiagnosticCatalog.ReportControlOperandShape, $"RD '{model.DisplayName}': CONTROL operand '{op}' names a "
                                + "report section data item: data-name-1 shall not be defined in the report "
                                + $"section ({Edition.Edition.CiteRuleByChain("§2023:13.18.16.3 SR2", y2002: "§2002:13.16.15.2 SR2", y2014: "§2014:13.18.16.2 SR2")})");
                        else
                            Edition.Error(DiagnosticCatalog.ReportControlOperandUnresolved, $"RD '{model.DisplayName}': CONTROL operand '{op}' does not "
                                + $"resolve to a data item ({EditionInfo.Designated(Edition.Edition.Citation())})");
                    }
                    // COBOL-2002 names an OCCURS item by its subscripted reference (§2002:8.4.1.2.2 SR5), so its SR3-equivalent
                    // is the written subscripts' own rules; the later editions' "subject to an OCCURS clause" is
                    // ControlOperandShapeViolation's first arm.
                    else if (ctl.Item is { } occItem && SubscriptedClauseOperand.Control.AdmitsAt(Edition.Edition) && !op.SubscriptRefused
                             && !DataBinder.ScreenOperandOccurrence(occItem, op.Subscripts, $"RD '{model.DisplayName}': CONTROL operand",
                                 op.ToString(), Edition))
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
                                case FieldReferenceSource rs when ReportSectionNameIn(rs.Ref, model) is { } badRef:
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
                                case FieldComputeSource cs when ReportSectionNameIn(cs.Ctx, model) is { } bad:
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
                    foreach (var addend in term.Addends) ResolveSumAddend(addend, term, sum, model);
                    foreach (var det in term.Upon) ResolveUponDetail(det, model);
                    RecordUponTriggers(term, model);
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
                    Edition.Error(DiagnosticCatalog.ReportResetNotControlOperand, $"RD '{model.DisplayName}': RESET ON '{sum.ResetOperand?.ToString() ?? "FINAL"}' is "
                        + "not an operand of the CONTROL clause ("
                        + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR4", "§2023:13.18.54.3 SR8", y2002: "§2002:13.16.52.2 SR7", y2014: "§2014:13.18.54.2 SR8") + ")");
                else if (sum.ResetLevel >= 0 && sum.PrintedIn is { Kind: ReportGroupKindModel.ControlFooting, ControlLevel: >= 0 } footing)
                    ScreenResetLevel(model, sum, footing);
            }

            // PRESENT WHEN SR16 (§2023:13.15.3): condition-1 shall not reference a sum counter, LINE-COUNTER,
            // PAGE-COUNTER, or another report section data item. Scanned over each DISTINCT captured condition
            // (an entry's condition appears in every subordinate chain) against this RD's report-section names.
            CheckConditionOperands(model);

            // §2023:8.4.2.3.3 SR8 — no sum counter, LINE-COUNTER or PAGE-COUNTER as a report section subscript, asked once
            // every report is described (a sum counter may belong to a later report description).
            ScreenReportSubscripts(model);

            // VARYING SR2 (§2023:13.18.64.3): data-name-1 shall not be defined elsewhere in the source element — the arm over
            // what ELSE defines the name (the two over other VARYING clauses are ScreenReportVaryingClauses'). A data
            // item or constant is in ByName; a report group entry, printable item or sum counter is a report section
            // name of some report of the source element, all of which are described by now.
            foreach (var name in model.VaryingNames)
                if (_d.Symbols.DataNames.DeclaresOwnDataName(name) || IsReportSectionOnlyName(name))
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}' VARYING '{name}': the counter "
                        + $"data-name shall not be defined elsewhere in the source element (ISO §2023:13.18.64.3 SR2{Since2002})");

            // Line width: the FD's fixed RECORD CONTAINS, else the widest NOMINAL field extent — absolute
            // operands at column + width − 1; relative (PLUS) operands walked against the line's horizontal
            // counter with every item present (§2023:13.18.14.4 GR7–GR9; presentation-time absence only SHRINKS the
            // occupied extent, so the all-present walk is the width bound).
            int widest = 1;
            var arrangementReported = new HashSet<(Core.ReportGroupEntryContext?, Core.ReportGroupEntryContext?, int)>();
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
            // §2023:13.18.12.4 GR2 — the CODE characters "are not included in the descriptions of the lines in the report,
            // but are included in the logical record size": the record is the code PLUS the line. The record's size is
            // the maximum the RECORD clause establishes (§2023:14.9.30.4 GR6) in ANY of its three formats (§2023:13.18.43.4 GR6
            // integer-1, GR7 integer-3, GR18 integer-5), the one reading FileModel.RecordClause gives
            // every consumer.
            // A column past it is cut from the record (the Annex A.1 159) latitude, docs/CONFORMANCE.md DOC-A.1-159) —
            // the occupancy GR4 reads is NOT cut with it (ReportLineImage).
            // The record holds the CODE characters first (§1985:XIII.3.6.4 GR1, §2023:13.18.12.4 GR1), so a record shorter than
            // the code cannot hold it: refused (COBOL7441), never written longer than the record. A record
            // exactly the code's size leaves the line no column: the record is the code alone.
            int codeLength = model.Code?.Length ?? 0;
            if (model.File?.RecordClause?.Upper is { } record)
            {
                if (record < codeLength && model.Code is { } code)
                {
                    Edition.Error(DiagnosticCatalog.ReportRecordShorterThanCode, $"RD '{model.DisplayName}': the CODE clause "
                        + $"{code.Written} places {codeLength} character{(codeLength == 1 ? "" : "s")} at the start of every logical record, "
                        + $"and the RECORD clause of file '{model.File.DisplayName}' gives a record of {record} "
                        + Edition.Edition.Cite("(§1985:XIII.3.6.4 GR1)", "(ISO §2023:13.18.12.4 GR1)", y2002: "(ISO §2002:13.16.12.3 GR1)", y2014: "(ISO §2014:13.18.12.3 GR1)"));
                }
                model.LineWidth = Math.Max(0, record - codeLength);
            }
            else model.LineWidth = widest;
        }
        // SR4 e) is asked of the references of EVERY report at once: a chain may leave one report description and
        // come back (SR4 g) lets data-name-1 name an entry of a different one). SR4 e) is COBOL-2002's
        // (§2002:13.16.52.2 SR3e), the companion of the dependency order (DialectBehavior.SumAdditionsInDependencyOrder):
        // at 1985 a counter-to-counter reference is a crossfoot within one group or a roll forward to a higher one
        // (§1985:XIII.3.19.3 SR1), crossfooting runs in the order the counters are defined (§1985:XIII.3.19.4 GR9a), so
        // every chain has an answer, and a counter that is its own addend adds "the initial value of that sum counter at
        // the time of summation".
        if (DialectBehaviors.IsActive(DialectBehavior.SumAdditionsInDependencyOrder, Edition.DialectLevel))
            ScreenRolledChains();
    }

    /// <summary>⛔ THE ONE ARM CHOICE FOR A SUM ADDEND. ISO §2023:13.18.54.3 SR1 admits three addend
    /// forms and the arms differ by WHERE the operand is defined, so the choice is made once, here, after the
    /// whole storage forest and every report description exist:
    /// <list type="number">
    /// <item>SR4's <c>data-name-1</c> — "the name of a numeric data item IN THE REPORT SECTION" (a rolled total,
    /// §2023:13.18.54.4 GR6), resolved by <see cref="ResolveRolledAddend"/>.</item>
    /// <item>SR4 g)'s cross-report form — the operand qualified by a REPORT-name: the same arm, the report-name being
    /// the outermost qualifier of the entry (§2023:8.4.2.2.2 Format 1).</item>
    /// <item>SR5's <c>identifier-1</c> — "it shall specify a numeric data item NOT defined in the report
    /// section". Both halves of that sentence are screened: resolution against ordinary storage (report-section
    /// names never enter the symbol table's data-names) and the CATEGORY, which nothing checked before —
    /// <c>SUM WS-TXT</c> over a <c>PIC X(6)</c> holding "123456" totalled 123456 per GENERATE, silently.</item>
    /// </list>
    /// The SUBSCRIPT is deliberately absent from this method: the arm choice is about the base name, and the
    /// subscript is evaluated by <c>ExpressionBinder</c> in the procedure phase off <see cref="ReportSumAddend.Ctx"/>.</summary>
    private void ResolveSumAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumModel sum, ReportModel model)
    {
        if (addend.Rejected) return;
        using var addendAt = Edition.At(addend.Ctx);   // every rule below is about this addend as written
        addend.Rejected = true;   // cleared only by the one success path at the end
        // ⛔ AN ARITHMETIC-EXPRESSION ADDEND TAKES SR6, NOT SR4/SR5 (ISO §2023:13.18.54.3 SR6 — "If the addend is
        // arithmetic-expression-1, any identifiers it contains may reference entries in any section of the data
        // division other than the report section"). There is no base name to look up: the whole
        // tree binds through the ONE expression binder in the procedure phase, and the only DATA-phase question
        // is SR6's — does any identifier in it name a report-section item?
        if (addend.IsExpression)
        {
            if (ReportSectionNameIn(addend.Ctx) is { } rsName)
            {
                Edition.Error(DiagnosticCatalog.ReportExpressionOperandSection, $"RD '{model.DisplayName}': SUM addend "
                    + $"'{addend.Written}' contains '{rsName}', which names a report section item. If the addend "
                    + "is arithmetic-expression-1, any identifiers it contains may reference entries in any "
                    + "section of the data division OTHER THAN the report section (ISO "
                    // COBOL-85's SUM addend is identifier-1 alone (§1985:XIII.3.19.2): an arithmetic-expression addend is a 2002 form
                    // (report-sum-forms-2002, gated at 85), so its rule says so the edition gate's way.
                    + "§2023:13.18.54.3 SR6" + NotInCobol85("an arithmetic-expression addend of the SUM clause") + ").");
                return;
            }
            addend.Rejected = false;
            return;
        }
        // §2023:8.4.3.14.3 SR1 — a bare LINAGE-COUNTER addend names no data item, so the lookup below would answer "does
        // not resolve" under SR5, a sentence about a different rule. The expression forms bind through
        // CounterResolver.LinageFileOf, which asks the same rule by binding context.
        if (addend.Reference?.LINAGE_COUNTER() is not null)
        {
            DataBinder.ReportLinageCounterOutsideProcedure(Edition, addend.Ctx, $"RD '{model.DisplayName}': SUM addend", addend.Written);
            return;
        }
        // SR4's data-name-1 — a report-section item: a name ALSO declared in ordinary storage resolves THERE
        // (§2023:8.4.2.1) and is an SR5 identifier-1 (`IsRolledAddendName`).
        // SR4 g) — "If data-name-1 specifies an entry in a different report description". The qualifier that
        // says so is a REPORT-name (§2023:8.4.2.2.2 Format 1), and `dataReference` swallows it as an ordinary IN/OF
        // qualification, so the spelling is recognised HERE rather than at `sumOperand`'s own `OF reportName`
        // alternative, which the qualification tail makes unreachable — it is the same arm, the report-name being
        // the outermost qualifier of the entry.
        if (IsRolledAddendName(addend))
        {
            ResolveRolledAddend(addend, term, sum, model);
            return;
        }
        if (LookupQualified(addend.Operand, $"RD '{model.DisplayName}': SUM addend", out bool sumAmbiguous) is not { } item)
        {
            if (sumAmbiguous) return;
            Edition.Error(DiagnosticCatalog.ReportSumAddendUnresolved, $"RD '{model.DisplayName}': SUM addend '{addend.Written}' does not resolve "
                // At 85 the rule is the SUM clause's SR1: "If identifier-1 is defined in the Report Section, identifier-1 must
                // reference a sum counter" (a PAGE-COUNTER or LINE-COUNTER addend is no sum counter).
                + $"to a data item outside the report section ({Edition.Edition.Cite("§1985:XIII.3.19.3 SR1", "ISO §2023:13.18.54.3 SR5", y2002: "ISO §2002:13.16.52.2 SR4", y2014: "ISO §2014:13.18.54.2 SR5")})");
            return;
        }
        // SR5's category half. A group item and every non-numeric category fail it — the addend is added into
        // the counter by §2023:13.18.54.4 GR3's ADD, which has no meaning for a non-numeric sending operand.
        // A USAGE INDEX item is class INDEX, never numeric (§2023:8.5.2.1 Table 2), but its storage PicInfo carries category
        // Numeric, so the usage is tested as well.
        if (item.Pic is not { Category: PicCategory.Numeric, Usage: not Usage.Index })
        {
            Edition.Error(DiagnosticCatalog.ReportSumAddendNotNumeric, $"RD '{model.DisplayName}': SUM addend '{addend.Written}' is "
                + $"{(item.IsGroup ? "a group item" : $"of category {(item.Pic is { } pic ? ItemCategory.CategoryName(pic) : "unknown")}")}; "
                + $"the addend shall specify a numeric data item ({Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR5", y2002: "§2002:13.16.52.2 SR4", y2014: "§2014:13.18.54.2 SR5")}) — its content is added "
                + $"into the sum counter by an implicit ADD ({Edition.Edition.Cite("§1985:XIII.3.19.4 GR2", "§2023:13.18.54.4 GR3", y2002: "§2002:13.16.52.3 GR3", y2014: "§2014:13.18.54.3 GR3")}).");
            return;
        }
        addend.Item = item;
        addend.Rejected = false;
    }

    /// <summary>Is this addend SR4's <c>data-name-1</c> (a report section item) rather than SR5's identifier-1? A name
    /// declared in the report section AND NOWHERE ELSE is (<see cref="IsReportSectionOnlyName"/> — the set §2023:13.18.16.3
    /// SR2 and §2023:13.15.3 SR16 use: a name ALSO declared in ordinary storage resolves THERE, §2023:8.4.2.1); so is one a
    /// REPORT-name qualifier points at an entry of (SR4 g) — the report-name says which report description's entry
    /// is meant, whatever else the word names).</summary>
    private bool IsRolledAddendName(ReportSumAddend addend) => _d.Symbols.Declared.IsRolledAddendName(addend.Operand.Name, addend.Operand.Qualifiers);

    /// <summary>Per WRITTEN addend (its parse node), the entry its data-name-1 names — null when it was refused. A
    /// repeating SUM entry binds its clause once per occurrence of the counter, and each occurrence meets the same
    /// written addend, so the rules over the WRITTEN clause are asked and reported once.</summary>
    private readonly Dictionary<Core.ReportValueOperandContext, ReportEntryFamily?> _rolledAddendEntries =
        new(ReferenceEqualityComparer.Instance);

    /// <summary>⛔ SR4's DATA-NAME-1 — A ROLLED TOTAL (ISO §2023:13.18.54.3 SR4). The addend names an entry
    /// of the report section whose VALUE §2023:13.18.54.4 GR6 adds: the sum counter of an entry that contains a SUM clause,
    /// else "the operand of the SOURCE or VALUE clause". Resolved once per written addend against every entry of every
    /// report description of the source element (a report-name qualifier picks the description, SR4 g)), then screened
    /// by the rules that govern it —
    /// <list type="bullet">
    /// <item>SR4: a NUMERIC data item with a value, "specified without the subscripting normally required";</item>
    /// <item>SR4 a): no UPON phrase in the SUM clause;</item>
    /// <item>SR4 b)/c)/d): the repetition levels — see <see cref="RolledRepetitionFault"/>;</item>
    /// <item>SR4 f): the combination of report group TYPEs, within one report description (g lifts it across two);</item>
    /// <item>SR4 e): the chain of references terminates — <see cref="ScreenRolledChains"/>, once every report is resolved.</item>
    /// </list>
    /// and finally mapped per COUNTER OCCURRENCE (§2023:13.18.54.4 GR8): this addend object belongs to ONE occurrence of the
    /// counter, and takes every occurrence of data-name-1 that corresponds to it. The additions themselves are
    /// registered with the engine whose group contains data-name-1 (GR7 a)/b)), which is why the addend carries
    /// OCCURRENCES and not a value.</summary>
    private void ResolveRolledAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumModel sum, ReportModel model)
    {
        var target = sum.Family;
        if (!_rolledAddendEntries.TryGetValue(addend.Ctx, out var data))
        {
            using var at = Edition.At(addend.Ctx);
            _rolledAddendEntries[addend.Ctx] = data = ScreenRolledAddend(addend, term, target, model);
        }
        if (data is null) return;   // refused, and said so once
        var targetCoordinates = target.CoordinatesOf(sum.Id - target.BaseId);
        int levels = data.Extents.Count, targetLevels = targetCoordinates.Length;
        foreach (var occurrence in data.Occurrences)
        {
            // GR8 a)/b): the levels correspond "in order beginning with the lowest level of nesting" (SR4 d) — the
            // INNERMOST levels of the two tables are the same levels — and the addend's remaining, outer levels are
            // the ones "the total of a complete table of occurrences" is formed over. A non-repeating addend (c)
            // is the one addend of every occurrence of the counter.
            bool corresponds = true;
            for (int k = 0; k < targetLevels && levels > 0; k++)
                corresponds &= occurrence.Coordinates[levels - 1 - k] == targetCoordinates[targetLevels - 1 - k];
            if (corresponds) addend.RolledFrom.Add(occurrence);
        }
        addend.Rolled = true;
        addend.Rejected = false;
    }

    /// <summary>The rules over a WRITTEN rolled addend (see <see cref="ResolveRolledAddend"/>) — null after reporting
    /// the first that fails, else the entry data-name-1 names. First-failure, like every other screen of this
    /// clause: one wrong word is one diagnostic.</summary>
    private ReportEntryFamily? ScreenRolledAddend(ReportSumAddend addend, ReportSumTerm term, ReportSumFamily target, ReportModel model)
    {
        string where = $"RD '{model.DisplayName}': SUM addend '{addend.Written}'";
        // The entry the word names — the qualifiers are consumed against each entry's own hierarchy, the REPORT-name
        // last (§2023:8.4.2.2.3 SR4, §2023:8.4.2.2.2 Format 1), exactly as a sum counter's reference is.
        IReadOnlyList<ReportEntryFamily> candidates = addend.Reference is { } written
            && _d.Symbols.Identify(written, NameClasses.ReportSumOperand, report: true)?.Symbol is { } named
            ? named.Hits : [];
        // §2023:8.4.2.2.3 SR1 — the ONE verdict counts the entries and owns the disposition and the edition's rule:
        // an error, or under --permissive a warning and the first-declared entry, screened by the rules below like a unique one.
        var entries = new NameCandidates<ReportEntryFamily>([.. candidates]);
        var data = _d.UniqueOrReportAmbiguous(entries, $"RD '{model.DisplayName}': SUM addend", addend.Written, out bool ambiguous,
            wording: entries.Count > 1
                ? new AmbiguityWording(DiagnosticCatalog.ReportSumDataNameRule, "an entry of the report section",
                    $"{entries.Count} entries of the report section carry that name", "qualify it by report group entry or report-name")
                : null);
        if (data is null && ambiguous) return null;
        if (data is null)
        {
            // (A report GROUP, an entry with no SUM, SOURCE or VALUE clause and a name no entry carries are one answer
            // here: none is an elementary entry with a value, and telling them apart would search the groups by name
            // outside the one funnel, `ReportGroupResolution`.)
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names no entry of the report section that carries "
                + "a value (a report group is not an elementary item, and an entry with no SUM, SOURCE or VALUE clause has "
                + "nothing to add): " + Edition.Edition.Cite(
                    "identifier-1 must reference a numeric data item and, defined in the Report Section, a sum counter (§1985:XIII.3.19.3 SR1), "
                    + "and no entry that is no sum counter has a value to add.",
                    "data-name-1 shall be the name of a numeric data item in the report section (ISO §2023:13.18.54.3 SR4), and "
                    + "§2023:13.18.54.4 GR6 adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add.",
                        y2002: "data-name-1 shall be the name of a numeric data item in the report section (ISO §2002:13.16.52.2 SR3), and "
                    + "§2002:13.16.52.3 GR6 adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add.",
                        y2014: "data-name-1 shall be the name of a numeric data item in the report section (ISO §2014:13.18.54.2 SR4), and "
                    + "§2014:13.18.54.3 GR6 adds the sum counter of an entry containing a SUM clause or the operand of its SOURCE or "
                    + "VALUE clause — an entry with none of them has no value to add."));
            return null;
        }
        // SR4 — "a numeric data item". A SUM entry's counter is one by definition (§2023:13.18.54.4 GR1: "a conceptual data
        // item that behaves as a data item of the category numeric"); a SOURCE / VALUE entry's PICTURE says.
        if (data is ReportSourceFamily { Category: not PicCategory.Numeric } source)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names the entry '{data.Name}', whose PICTURE is "
                + $"{(source.Category is { } cat ? $"of category {ItemCategory.CategoryName(cat)}" : "absent")}: "
                + "data-name-1 shall be the name of a numeric data item in the report section ("
                + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR4", y2002: "§2002:13.16.52.2 SR3", y2014: "§2014:13.18.54.2 SR4") + ").");
            return null;
        }
        // §1985:XIII.3.19.3 SR1 — "If identifier-1 is defined in the Report Section, identifier-1 must reference a sum
        // counter." The 2002 SUM clause adds the operand of a SOURCE or VALUE entry (§2023:13.18.54.4 GR6): the edition fact is
        // DialectBehavior.SumDataNameRules (VCR row 7.89), shared with the two arms below.
        if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel) && data is not ReportSumFamily)
        {
            Edition.Error(DiagnosticCatalog.ReportSumAddendNotSumCounter, $"{where} names the entry '{data.Name}', a SOURCE or "
                + "VALUE entry of the report section: \"If identifier-1 is defined in the Report Section, identifier-1 must "
                + "reference a sum counter\" (§1985:XIII.3.19.3 SR1)");
            return null;
        }
        // SR4 — "If it is associated with an OCCURS clause, it shall be specified without the subscripting normally
        // required": the reference names the WHOLE repeating item, and GR8 says how its occurrences are added.
        if (addend.Reference is { } reference && RefModBinder.ReadOperandSuffixes(reference).Subscripts > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} is subscripted: if data-name-1 is associated with an "
                + "OCCURS clause, it shall be specified without the subscripting normally required (ISO §2023:13.18.54.3 SR4) — "
                + "§2023:13.18.54.4 GR8 adds each occurrence of a repeating addend into the corresponding occurrence of the counter.");
            return null;
        }
        // SR4 a)
        if (term.Upon.Count > 0)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} is data-name-1, and the SUM clause also writes an UPON "
                + "phrase: when data-name-1 is specified the UPON phrase shall not be specified (ISO §2023:13.18.54.3 SR4 a)) — a "
                + "rolled total is added when the group that contains it is processed, not on a GENERATE.");
            return null;
        }
        if (RolledRepetitionFault(data, target) is { } fault)
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, $"{where} names '{data.Name}': {fault}");
            return null;
        }
        // §1985:XIII.3.19.3 SR1 — with no UPON phrase a sum counter addend "must be defined either in the same report
        // group that contains this SUM clause or in a report group which is at a lower level in the control hierarchy of
        // this report": a counter of ANOTHER report is in neither. SR4 g) ("there are no restrictions" for a different
        // report description) is COBOL-2002's (§2002:13.16.52.2 SR3g), so below 2002 it is refused (DialectBehavior.SumDataNameRules, VCR row 7.89).
        if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel) && !ReferenceEquals(data.Report, target.Report))
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameGroups, $"{where} names the sum counter '{data.Name}' of report "
                + $"'{data.Report.DisplayName}', another report than the SUM entry's '{model.DisplayName}': it must be defined either in the "
                + "same report group that contains this SUM clause or in a report group which is at a lower level in the "
                + "control hierarchy of this report (§1985:XIII.3.19.3 SR1)");
            return null;
        }
        // SR4 f)/g)
        if (ReferenceEquals(data.Report, target.Report) && !ReferenceEquals(data.Group, target.Group)
            && !GroupCombinationPermitted(target.Group, data.Group))
        {
            Edition.Error(DiagnosticCatalog.ReportSumDataNameGroups, $"{where} names the entry '{data.Name}' of a "
                + $"{ReportGroupTypeWords(data.Group.Kind)} report group, and the SUM entry is in a "
                + $"{ReportGroupTypeWords(target.Group.Kind)} report group: that combination of report types is not one SR4 f) permits "
                + "(a control footing: a detail or a control footing of a lower level of control; a detail: a different detail; "
                + "a report footing: any other group but the report heading; a page footing: any body group — "
                + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR1", "§2023:13.18.54.3 SR4 f)", y2002: "§2002:13.16.52.2 SR3f", y2014: "§2014:13.18.54.2 SR4f") + ").");
            return null;
        }
        return data;
    }

    /// <summary>SR4 b)/c)/d) — what a rolled addend's repetition may be against its counter's, or null when it fits.
    /// "Levels of repetition" are <see cref="ReportEntryFamily.Extents"/> (§2023:13.15.4 GR3's three vehicles, all OCCURS
    /// levels). b) data-name-1 in the SAME report group description as the subject "shall be a repeating item … and
    /// subject to at least one more level of repetition than the subject of the entry"; c) in a DIFFERENT one it
    /// "either shall not reference a repeating item or shall reference a repeating item that is subject to at least
    /// the same number of levels of repetition as the subject of the entry"; d) "The maximum number of repetitions of
    /// data-name-1 and the subject of the entry shall be equal at each corresponding level taken in order beginning
    /// with the lowest level of nesting. Levels superordinate to those corresponding levels may specify any number of
    /// repetitions." The rule is COBOL-2002's (§2002:13.16.52.2 SR3b); COBOL-85's SUM clause (§1985:XIII.3.19.3 SR1)
    /// has no repetition and admits a sum counter of the SUM entry's own group — the crossfoot of
    /// §1985:XIII.3.19.4 GR9a — so below 2002 the same-group arm asks nothing of repetition (<see cref="DialectBehavior.SumDataNameRules"/>, VCR row 7.89).</summary>
    private string? RolledRepetitionFault(ReportEntryFamily data, ReportSumFamily target)
    {
        int d = data.Extents.Count, t = target.Extents.Count;
        if (ReferenceEquals(data.Group, target.Group))
        {
            if (!DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, Edition.DialectLevel)) return null;
            if (d == 0)
                return "it is in the same report group description as the SUM entry, so it shall be a repeating item "
                    + "(ISO §2023:13.18.54.3 SR4b)";
            if (d < t + 1)
                return $"it is in the same report group description as the SUM entry, so it shall be subject to at least one more "
                    + $"level of repetition than the subject of the entry ({d} against {t}) (ISO §2023:13.18.54.3 SR4b)";
        }
        else if (d > 0 && d < t)
            return $"it is in a different report group description and is a repeating item, so it shall be subject to at least "
                + $"the same number of levels of repetition as the subject of the entry ({d} against {t}) (ISO §2023:13.18.54.3 SR4 c))";
        for (int k = 0; k < Math.Min(d, t); k++)
            if (data.Extents[d - 1 - k] != target.Extents[t - 1 - k])
                return $"its maximum number of repetitions at level {k + 1} counted from the innermost "
                    + $"({data.Extents[d - 1 - k]}) differs from the subject's ({target.Extents[t - 1 - k]}): the maximum number of "
                    + "repetitions shall be equal at each corresponding level taken in order beginning with the lowest level of "
                    + "nesting (ISO §2023:13.18.54.3 SR4d)";
        return null;
    }

    /// <summary>⛔ SR4 e) — "Any chain of reference shall terminate at an entry that does not contain a SUM clause
    /// referring to a data-name-1 defined in the report section." A SUM entry that rolls up a counter that rolls up
    /// the first is a cycle no addition order resolves (GR6 asks "the additions necessary to compute its value are
    /// completed before the adding of the operand"), so it is refused, once per cycle, naming the entries on it.
    /// Edges are only those of counter → counter: a SOURCE or VALUE entry contains no SUM clause, so it ends a chain.</summary>
    private void ScreenRolledChains()
    {
        var edges = new Dictionary<ReportSumFamily, List<ReportSumFamily>>(ReferenceEqualityComparer.Instance);
        // The first rolled addend each counter writes: where a cycle through the counter is reported.
        var firstAddend = new Dictionary<ReportSumFamily, ReportSumAddend>(ReferenceEqualityComparer.Instance);
        foreach (var r in _scope.Declared)
            foreach (var sum in r.Sums)
                foreach (var a in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var o in a.RolledFrom)
                        if (o.Sum is { } s)
                        {
                            if (!edges.TryGetValue(sum.Family, out var outgoing)) edges[sum.Family] = outgoing = [];
                            if (!outgoing.Contains(s.Family)) outgoing.Add(s.Family);
                            firstAddend.TryAdd(sum.Family, a);
                        }
        var done = new HashSet<ReportSumFamily>(ReferenceEqualityComparer.Instance);
        var path = new List<ReportSumFamily>();
        void Visit(ReportSumFamily f)
        {
            int at = path.IndexOf(f);
            if (at >= 0)
            {
                var cycle = path.Skip(at).Append(f).Select(x => $"'{x.Name ?? "FILLER"}' of report '{x.Report.DisplayName}'");
                using var cycleAt = Edition.At(firstAddend[f].Ctx);
                Edition.Error(DiagnosticCatalog.ReportSumDataNameRule, "a chain of SUM data-name-1 references never terminates: "
                    + $"{string.Join(" → ", cycle)} — any chain of reference shall terminate at an entry that does not contain a SUM "
                    + "clause referring to a data-name-1 defined in the report section (ISO §2023:13.18.54.3 SR4e)");
                return;
            }
            if (!done.Add(f)) return;
            path.Add(f);
            if (edges.TryGetValue(f, out var next)) foreach (var n in next) Visit(n);
            path.RemoveAt(path.Count - 1);
        }
        foreach (var f in edges.Keys.ToList()) Visit(f);
    }

    /// <summary>Resolve one <c>UPON data-name-2</c> operand (ISO §2023:13.18.54.3 SR7 — "Data-name-2 shall be the name
    /// of a detail. It may be qualified only by a report-name") through the ONE report-group funnel, which owns
    /// the §2023:8.4.2.2.3 SR1 ambiguity rule as well. The TYPE test is SR7's own sentence: a
    /// control footing or a report heading is not a detail, and §2023:13.18.54.4 GR7c.2 can only fire for a detail,
    /// because only a detail is GENERATE-able (§2023:14.9.16.3 SR1). Below 2002 the detail must be of the SUM's own report
    /// (§1985:XIII.3.19.3 SR2), asked first.</summary>
    private void ResolveUponDetail(ReportDetailRef det, ReportModel model)
    {
        string where = $"RD '{model.DisplayName}': the UPON operand '{det}'";
        using var uponAt = Edition.At(det.Ctx);   // the operand as written
        // ⛔ §1985:XIII.3.19.3 SR2 — "Data-name-1 must be the name of a detail report group described in the same report as
        // the control footing report group in which the SUM clause appears": SR2 restricts what the name may DENOTE; it does
        // not make a nonunique name unique, so the name resolves across the unit at every edition ("For each nonunique
        // user-defined name that is explicitly referenced, uniqueness must be established through a sequence of qualifiers
        // which precludes any ambiguity of reference", §1985:IV.4.3.8.1 SRL2.1) and below 2002 a detail of ANOTHER report is
        // then refused by name. COBOL-2002's SR7 lets the report-name qualifier name any report.
        var match = ReportGroupResolution.Resolve(_d, det.Ctx, where, out var owner, out var group, NameReach.Own, preferred: model);
        if (match == ReportGroupResolution.Match.Ambiguous) return;   // COBOL1920 is reported; binding its first candidate cascades
        if (match == ReportGroupResolution.Match.None)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} does not name a report group. Data-name-2 shall be "
                + $"the name of a detail ({Edition.Edition.CiteRuleByChain("§2023:13.18.54.3 SR7", y2002: "§2002:13.16.52.2 SR6", y2014: "§2014:13.18.54.2 SR7")}).");
            return;
        }
        if (group!.Kind is not ReportGroupKindModel.Detail)
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} names a report group of TYPE "
                + $"{ReportGroupTypeWords(group.Kind)}; data-name-2 shall be the name of a DETAIL ("
                + Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR2) — only a detail is the operand of a GENERATE statement (§1985:XIII.4.3.3 SR1), "
                    + "which is the event the UPON phrase selects subtotalling on (§1985:XIII.3.19.4 GR8).",
                    "§2023:13.18.54.3 SR7) — only a detail is the operand of a GENERATE statement (§2023:14.9.16.3 SR1), "
                    + "which is the event §2023:13.18.54.4 GR7c.2 accumulates on.",
                        y2002: "§2002:13.16.52.2 SR6) — only a detail is the operand of a GENERATE statement (§2002:14.8.15.2 SR1), "
                    + "which is the event §2002:13.16.52.3 GR7c.2 accumulates on.",
                        y2014: "§2014:13.18.54.2 SR7) — only a detail is the operand of a GENERATE statement (§2014:14.9.15.2 SR1), "
                    + "which is the event §2014:13.18.54.3 GR7c.2 accumulates on."));
            return;
        }
        if (!DialectBehaviors.IsActive(DialectBehavior.SumUponSameReport, Edition.DialectLevel) && !ReferenceEquals(owner, model))
        {
            Edition.Error(DiagnosticCatalog.ReportSumUponNotDetail, $"{where} names a detail report group of report "
                + $"'{owner?.DisplayName}', another report than the control footing's '{model.DisplayName}': data-name-1 must be the name of "
                + "a detail report group described in the same report as the control footing report group in which the "
                + "SUM clause appears (§1985:XIII.3.19.3 SR2)");
            return;
        }
        // A detail of ANOTHER report (SR7's report-name qualifier): GR7 c) 2) accumulates on a GENERATE of that detail,
        // which runs on THAT report's engine, so the emitter registers the addition with it (`AddGenerateTrigger`) —
        // the owner travels with the operand.
        det.Detail = group;
        det.Owner = owner;
    }

    /// <summary>A SUM term whose UPON phrase names a detail of ANOTHER report is evaluated by a GENERATE of that detail
    /// (§2023:13.18.54.4 GR7c.2), so the report that owns the detail records the term: its presentation evaluates the term's
    /// operands (<see cref="ReportModel.UponTriggeredTerms"/>). Asked once every UPON operand of the term has resolved.</summary>
    private static void RecordUponTriggers(ReportSumTerm term, ReportModel model)
    {
        foreach (var det in term.Upon)
            if (det.Owner is { } owner && !ReferenceEquals(owner, model) && !owner.UponTriggeredTerms.Contains(term))
                owner.UponTriggeredTerms.Add(term);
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
        foreach (var ge in model.WrittenEntries)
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
                _scope.RefusePresentWhen(cond);
            }
            foreach (var n in names)
                if (HasWord(cond, n))
                {
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}': a PRESENT WHEN condition shall not "
                        + $"reference the report section data item '{n}' (ISO §2023:13.15.3 SR16{Since2002})");
                    _scope.RefusePresentWhen(cond);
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
    private int ControlLevelOf(ReportModel model, ReportControlRef operand)
    {
        for (int i = 0; i < model.Controls.Count; i++)
            if (model.Controls[i].Operand is { } c && c.SameOperandAs(operand)) return i;
        if (_d.Symbols.IdentifyDataName(operand.Operand, Model.Scope.Program).Single is not { } named) return -1;
        for (int i = 0; i < model.Controls.Count; i++)
            if (model.Controls[i] is { Item: { } item, Operand: { } c } && ReferenceEquals(item, named)
                && c.RefModStart == operand.RefModStart && c.RefModLength == operand.RefModLength
                && c.Subscripts.SequenceEqual(operand.Subscripts))
                return i;
        return -1;
    }

    /// <summary>True when <paramref name="name"/> is defined in the report section AND NOWHERE ELSE — the test
    /// §2023:13.18.16.3 SR2 needs of a CONTROL operand and §2023:13.15.3 SR16 needs of a PRESENT WHEN condition. A name
    /// also declared in ordinary storage resolves THERE (§2023:8.4.2.1), so it is not a report-section reference; the
    /// set is therefore "report-section-exclusive", never "every report-section name".</summary>
    private bool IsReportSectionOnlyName(string name) => _d.Symbols.Declared.IsReportSectionOnlyName(name);

    /// <summary>⛔ THE ONE SECTION SCREEN OVER A REPORT VALUE CLAUSE'S ARITHMETIC-EXPRESSION OPERAND. Both clauses constrain which items the identifiers INSIDE the expression may name, and
    /// they draw the line in different places — so one walk, one caller-supplied policy:
    /// <list type="bullet">
    /// <item>SUM, ISO §2023:13.18.54.3 SR6: "If the addend is arithmetic-expression-1, any identifiers it contains may
    /// reference entries in any section of the data division other than the report section." Nothing of the
    /// report section is admitted — not a sum counter, and (by §2023:8.4.3.15.3 SR1, "In the report section,
    /// PAGE-COUNTER and LINE-COUNTER may be referenced only in a SOURCE clause") not a report counter either.
    /// Pass <paramref name="countersOf"/> = null.</item>
    /// <item>SOURCE, ISO §2023:13.18.53.3 SR4: "If identifier-1 specifies a report section item, it shall be a report
    /// counter identifier or a sum counter defined in the current report. This same Syntax rule applies to any
    /// identifier appearing in arithmetic-expression-1." Pass the CURRENT report.</item>
    /// </list>
    /// Returns the first offending identifier as written, or null when every identifier is admissible.</summary>
    private string? ReportSectionNameIn(Antlr4.Runtime.Tree.IParseTree node, ReportModel? countersOf = null)
    {
        // A subscript list's names are read by SubscriptWordsOfReference below, which leaves §2023:8.4.2.3.3 SR8's counters
        // to ScreenReportSubscripts; walking into the list as well would judge a counter subscript a second time.
        if (node is Core.SubscriptPartContext) return null;
        if (node is Core.DataReferenceContext dref)
        {
            if (dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null)
            {
                // A report counter is admissible only in a SOURCE clause (§2023:8.4.3.15.3 SR1), and — "report counter
                // identifier", SR4's first admitted item — of ANY report: §2023:8.4.2.2.3 SR9/SR10's third sentence says
                // how the counter of a DIFFERENT report is referenced ("shall be qualified explicitly by the
                // report-name associated with the different report"), so that spelling is legal. A qualifier that
                // names no report is the qualification rule's own error, reported where the counter is bound;
                // it is not a report section NAME and is not flagged here.
                if (countersOf is null) return WrittenSource.Of(dref);
                return null;
            }
            if (dref.cobolWord()?.GetText() is { } w && IsReportSectionOnlyName(w))
            {
                // A sum counter of the CURRENT report is SR4's other admitted report-section item.
                // A counter the written qualifiers reach in ANOTHER report only (SC OF R2) is no counter "defined in the current
                // report" though the current report also owns a counter of that base word (§1985:XIII.3.19.3 SR5: the
                // report-name is a sum counter's highest qualifier, so homonyms are legal).
                bool ownCounter = countersOf is not null && _d.Symbols.Declared.IsSumCounterOf(countersOf, w)
                    && !_d.Symbols.Reports.NamesOnlyCountersOfOtherReports(dref, countersOf);
                return ownCounter ? null : WrittenSource.Of(dref);
            }
            // identifier-1 is a qualified-data-name-with-subscripts (§2023:8.4.3.1.2): a name inside a SUBSCRIPT or a
            // reference-modification is an identifier of the clause too (SR4's "any identifier appearing in…"). A
            // subscript's words are read here: a report section item other than a sum counter or a
            // counter register — those are §2023:8.4.2.3.3 SR8's, said once by ScreenReportSubscripts — is a report section
            // name like any other.
            foreach (var subscripted in SubscriptWordsOfReference(dref))
                if (!IsReportSubscriptCounter(subscripted) && IsReportSectionOnlyName(subscripted)) return subscripted;
            for (int i = 0; i < dref.ChildCount; i++)
                if (ReportSectionNameIn(dref.GetChild(i), countersOf) is { } inner) return inner;
            return null;
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (ReportSectionNameIn(node.GetChild(i), countersOf) is { } bad) return bad;
        return null;
    }

    /// <summary>The words of the SUBSCRIPTS of one written reference: every name written in
    /// its subscript lists (<c>subscriptPart</c>). The reference counts only when its base word is a data item or a
    /// report section entry — a keyword-omitted function call has the same parenthesised shape, and its arguments
    /// are not subscripts (§2023:8.4.3.2.3 SR2) — and a reference modification (<c>refModPart</c>) has none.</summary>
    private IEnumerable<string> SubscriptWordsOfReference(Core.DataReferenceContext dref)
    {
        if (dref.cobolWord()?.GetText() is not { } baseWord || !(_d.Symbols.DataNames.DeclaresOwnDataName(baseWord) || IsReportSectionOnlyName(baseWord)))
            yield break;
        foreach (var suffix in dref.dataReferenceSuffix())
        {
            var parts = suffix.subscriptPart() is { } direct ? [direct]
                : suffix.qualification()?.subscriptPart() ?? [];
            foreach (var part in parts)
                foreach (var word in SubscriptIdentifiers(part)) yield return word;
        }
    }

    private static IEnumerable<string> SubscriptIdentifiers(Antlr4.Runtime.Tree.IParseTree node) =>
        ParseTreeWalk.SelfAndDescendants(node).OfType<Antlr4.Runtime.Tree.ITerminalNode>()
            .Where(t => WrittenListReader.IsNameToken(t.Symbol) || t.Symbol.Type is Core.LINE_COUNTER or Core.PAGE_COUNTER)
            .Select(t => t.GetText());

    /// <summary>Is <paramref name="word"/> one of the identifiers ISO §2023:8.4.2.3.3 SR8 bars as a report section subscript:
    /// the LINE-COUNTER or PAGE-COUNTER register, or a sum counter — the name of a report section entry (and of no
    /// ordinary-storage item, §2023:8.4.2.1) that contains a SUM clause.</summary>
    private bool IsReportSubscriptCounter(string word) => _d.Symbols.Declared.IsReportSubscriptCounter(word);

    /// <summary>⛔ ISO §2023:8.4.2.3.3 SR8 — "In the report section, neither a sum counter nor the LINE-COUNTER
    /// and PAGE-COUNTER identifiers may be used as a subscript." Asked ONCE per written entry, over every clause that
    /// can carry a subscripted reference — SOURCE, SUM, VARYING, OCCURS … DEPENDING ON — because the rule is about the
    /// SUBSCRIPT wherever it is written, not about one clause's operand: three arms each resolved the base name and
    /// evaluated the subscript in the procedure phase, and none asked it. A PRESENT WHEN condition is §2023:13.15.3 SR16's
    /// (it refuses every sum counter, register and report section item the condition references, subscript or not),
    /// so it is not asked twice. A report section item that is neither is the clause's own section rule
    /// (<see cref="ReportSectionNameIn"/>, §2023:13.18.53.3 SR4 / §2023:13.18.54.3 SR6).</summary>
    private void ScreenReportSubscripts(ReportModel model)
    {
        foreach (var ge in model.WrittenEntries)
            foreach (var clause in ge.reportGroupBody().reportGroupClause())
            {
                if (clause.reportPresentWhenClause() is not null) continue;
                foreach (var word in _d.Symbols.ReportSubscriptCountersIn(SubscriptWordsOf(clause)))
                    {
                        using var at = Edition.At(clause);
                        Edition.Error(DiagnosticCatalog.ReportSubscriptCounter, $"RD '{model.DisplayName}' entry "
                            + $"'{ge.dataName().NameOrNull() ?? "FILLER"}': '{word}' is used as a subscript. In the report "
                            + "section, neither a sum counter nor the LINE-COUNTER and PAGE-COUNTER identifiers may be used "
                            + $"as a subscript ({Edition.Edition.CiteRule("§1985:XIII.1.2.4", "§2023:8.4.2.3.3 SR8", y2002: "§2002:8.4.1.2.2 SR8", y2014: "§2014:8.4.1.2.2 SR8")})");
                    }
            }
    }

    private IEnumerable<string> SubscriptWordsOf(Antlr4.Runtime.Tree.IParseTree node) =>
        ParseTreeWalk.SelfAndDescendants(node).OfType<Core.DataReferenceContext>().SelectMany(SubscriptWordsOfReference);

    /// <summary>⛔ THE ONE ASK OF A DATA DIVISION CLAUSE'S OPERAND THAT NO DATA ITEM ANSWERS BUT A REPORT ENTRY MAY:
    /// the edition's two verdicts in one place, so a clause arm cannot take the 2002 section rule at COBOL-85 or forget the 85 reading.
    /// At COBOL-85 a sum counter is the clause's own data-name (<see cref="SumCounterOperand85"/>), returned in
    /// <paramref name="counter"/> for the clause's own rules to judge (a record key outside the file's records, a LINAGE operand
    /// that is signed); from COBOL-2002 on, and for a name that is no counter, <see cref="ReportEntryReferenceRefused"/> speaks and
    /// the method returns true. Every clause arm that resolves a data-name operand in a section other than the report section asks
    /// this — <c>DataBinder.ResolveClauseOperand</c> and the file-control key arms.</summary>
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

    /// <summary>Resolve a report clause's (possibly IN/OF-qualified) data-name — CONTROL, SOURCE, SUM — through the
    /// ONE §2023:8.4.2.2 resolver (<see cref="SymbolTable.IdentifyDataName(WrittenDataName, Model.Scope)"/>) and the ONE ambiguity verdict
    /// (<see cref="DataBinder.UniqueOrReportAmbiguous"/>). <paramref name="ambiguous"/> says the null was reported here as
    /// §2023:8.4.2.2.3 SR1's ambiguity; any other null names nothing, which the caller's own clause rule reports.
    /// <para>⛔ THIS WAS A PRIVATE FIRST-MATCH TWIN: an unqualified name took <c>ByName[n][0]</c>
    /// and a qualified one the first candidate whose chain matched, so <c>RD RPT CONTROL IS K OF G</c> with both
    /// <c>A.G.K</c> and <c>B.G.K</c> declared compiled clean and broke control on whichever K came first. Its
    /// qualifier walk also knew nothing of the file-name qualifier (§2023:8.4.2.2.2 Format 1).</para></summary>
    private DataItem? LookupQualified(WrittenDataName operand, string face, out bool ambiguous) =>
        _d.UniqueOrReportAmbiguous(_d.Symbols.IdentifyDataName(operand, Model.Scope.Program), face, operand.Written, out ambiguous);

}
