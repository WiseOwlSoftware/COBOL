// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The REPORT SECTION's bind phase (ISO/IEC 1989:2023 §2023:13.8 report section / §2023:13.14 report description / §2023:13.15
/// report group description; docs/REPORT_WRITER_DESIGN.md §3): binds each RD entry into a <see cref="ReportModel"/>
/// (<see cref="BindReportSection"/>) through the parts it composes, and makes a container's GLOBAL reports visible
/// (<see cref="InheritContainerReports"/>). It writes <paramref name="scope"/>, the facts later phases read, and reaches the data
/// binder's shared helpers (clause-operand resolution, picture screens, unique ids) through <paramref name="host"/>, the
/// <see cref="DataBinder"/> that owns it. The resolve phase is <see cref="ReportResolver"/>; the report-item refusal other sections
/// ask is <see cref="ReportItemReferences"/>.
/// </summary>
internal sealed class ReportSectionBinder(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>The one capture of an operand that names a control (<see cref="ReportControlOperands"/>).</summary>
    private readonly ReportControlOperands _controls = new(host, scope);

    /// <summary>The walk of the report group entries (<see cref="ReportEntryBinder"/>), which shares the driver's parts.</summary>
    private ReportEntryBinder Entries => field ??= new(_d, _scope, _controls, Screens, Operands);

    /// <summary>The SOURCE, SUM and VALUE operands (<see cref="ReportOperandBinder"/>), which share <see cref="_controls"/> and <see cref="Screens"/>.</summary>
    private ReportOperandBinder Operands => field ??= new(_d, _scope, _controls, Screens);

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
    /// ASSIGN … USING) finds the inherited report when it asks <see cref="ReportItemReferences.ReportEntryReferenceRefused"/> (§2023:13.8.6.2.3).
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
                WrittenEntries = WrittenEntriesOf(rd),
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

    /// <summary>The report group description entries of <paramref name="rd"/> in source order, each with the names of the levels above it (a
    /// level-number stack) and its format.</summary>
    private ReportEntry[] WrittenEntriesOf(Core.ReportDescriptionEntryContext rd)
    {
        var written = rd.ReportGroupEntries();
        var entries = new ReportEntry[written.Length];
        var above = new List<(int Level, string? Name)>();
        for (int i = 0; i < written.Length; i++)
        {
            var ge = written[i];
            int level = LevelOf(ge);
            while (above.Count > 0 && above[^1].Level >= level) above.RemoveAt(above.Count - 1);
            string? name = ge.dataName().NameOrNull();
            entries[i] = new ReportEntry
            {
                Name = name,
                Level = level,
                At = ExpansionToken.CursorOf(ge.Start),
                Qualification = [.. Enumerable.Reverse(above).Select(a => a.Name)],
                IsSumCounter = ge.reportGroupBody().reportGroupClause().Any(c => c.reportSumClause() is not null),
                Format = level == 1 ? ReportEntryFormat.ReportGroup
                    : i + 1 < written.Length && LevelOf(written[i + 1]) > level ? ReportEntryFormat.Group
                    : ReportEntryFormat.Elementary,
            };
            _d.ClauseSyntax.Record(entries[i], ge);
            above.Add((level, name));
        }
        return entries;

        static int LevelOf(Core.ReportGroupEntryContext ge) => ge.levelNumber().Value() ?? 0;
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
        var entries = rd.ReportGroupEntries();
        var runs = ReportEntryScreens.ReportEntryRuns(rd);
        foreach (var refused in rd.reportGroupEntry())
            if (!refused.IsReportGroupEntry()) Edition.NoteEntryRefusalReported(refused);   // COBOL1746, of the pass over the level-numbers
        Screens.ScreenReportDescriptionHasGroup(rd.reportGroupEntry(), model);
        // Data-name-1 of a report group description entry, whatever its level, is a data-name of the source element (§2023:8.3.2.2).
        foreach (var entry in entries)
            if (entry.dataName() is { } written && written.NameOrNull() is { } name)
                using (Edition.At(written)) _d.Words.DeclareUserWord(name, UserWordKind.DataName);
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
}
