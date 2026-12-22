// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;

using Core = CobolParserCore;
using ReportEntryLocation = WiseOwl.Cobol.Compiler.Binding.DataBinder.ReportEntryLocation;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE WALK OF ONE RD'S REPORT GROUP ENTRIES (DESIGN-architecture-review.md §8.3 (12), step 10): the entries in source order, the constant
/// entries bound where they stand (§2023:13.8.2), and the ONE replay of a repeating entry (§2023:13.18.38.4 GR10, "it causes the entry to define
/// integer-2 distinct report items"; GR11), with the repetition readers, the lines and printable fields it opens, the group's TYPE and the
/// unprintable item; the SUM counters are sealed after the last run. It shares the driver's <see cref="ReportControlOperands"/>,
/// <see cref="ReportEntryScreens"/> and <see cref="ReportOperandBinder"/>; the report section's binder holds it as <c>Entries</c>.
/// </summary>
internal sealed class ReportEntryBinder(DataBinder host, ReportScope scope, ReportControlOperands controls, ReportEntryScreens screens,
    ReportOperandBinder operands) : ReportSectionPart(host, scope)
{
    /// <summary>The one capture of an operand that names a control, which the driver shares.</summary>
    private readonly ReportControlOperands _controls = controls;

    /// <summary>The rules over the written entries and the per-item screens, which the driver shares.</summary>
    private ReportEntryScreens Screens { get; } = screens;

    /// <summary>The SOURCE, SUM and VALUE operands, which the driver shares.</summary>
    private ReportOperandBinder Operands { get; } = operands;

    /// <summary>⛔ THE REPORT SECTION'S ENTRIES IN SOURCE ORDER (ISO §2023:13.8.2: <c>{ constant-entry |
    /// report-group-description-entry } …</c>). A constant entry binds into the compile-time
    /// constant table at the point it stands, unless a reference bound it earlier on demand (a reference may precede
    /// the entry it names, <c>SymbolTable.Identify</c>); the report group entries between two constants bind as
    /// one run (<see cref="ReportEntryScreens.ReportEntryRuns"/>) through <see cref="BindReportEntries"/>, which takes an index range for
    /// exactly this. A constant is a level-01 entry (§2023:13.10.2), so it ends the group before it: the entries after it
    /// have no 01 entry to belong to, and the builder's group is dropped so
    /// <see cref="DiagnosticCatalog.ReportGroupBefore01"/> says so instead of attaching them to the group the constant
    /// interrupted.</summary>
    internal void BindReportSectionEntries(Core.ReportGroupEntryContext[] entries,
        List<(int Start, int End, Core.ConstantEntryContext? Constant)> runs, ReportModel model)
    {
        var st = new ReportGroupBuild();
        foreach (var (start, end, constant) in runs)
        {
            BindReportEntries(entries, start, end, model, st);
            if (constant is null) continue;
            using var _ = Edition.At(constant);
            _d.Constants.BindConstantEntry(constant, constant.levelNumber(), constant.dataName(), constant.constantEntryBody());
            st.Group = null;
        }
        SealSumCounters(model);
    }

    /// <summary>Put the report's counters in COUNTER-ID order once every entry is bound. Each SUM
    /// entry reserved its block of ids when it was first seen (<see cref="ReportOperandBinder.SumFamilyOf"/>), but the replay binds its
    /// occurrences interleaved with the sibling entries' (A0 B0 A1 B1), so binding order is not id order; the engine
    /// registers the counters in list order and requires the list index to BE the id (<c>CobolReport.AddSum</c>).
    /// Every repetition of every entry is bound (§2023:13.18.38.4 GR10 — "integer-2 distinct report items"; the
    /// repetitions §2023:13.18.63.4 GR23 lets a DEPENDING phrase suppress are bound too), so the reserved blocks are
    /// exactly filled; a gap is a binder defect,
    /// never a property of the source.</summary>
    private static void SealSumCounters(ReportModel model)
    {
        model.Sums.Sort((a, b) => a.Id.CompareTo(b.Id));
        int reserved = model.SumFamilies.Sum(f => f.Count);
        for (int i = 0; i < reserved; i++)
            if (i >= model.Sums.Count || model.Sums[i].Id != i)
                throw new InvalidOperationException($"RD '{model.DisplayName}': reserved sum counter id {i} has no counter "
                    + "— a counter block was not filled by its entry's occurrences (kb/Work PB1271)");
    }

    /// <summary>
    /// Bind the report group entries in <c>[start, end)</c>. A REPEATING ENTRY (ISO §2023:13.18.38 Format 3) binds its
    /// own subtree once per repetition — "it causes the entry to define integer-2 distinct report items"
    /// (§2023:13.18.38.4 GR10) — which is the ONE place repetition is expressed, so every clause of every repeated
    /// entry gets GR11's "same effect on each repetition as they would on a single data item without the OCCURS
    /// clause" for free, §2023:13.18.63.4 GR21's import of GR9 included.
    /// </summary>
    private void BindReportEntries(
        Core.ReportGroupEntryContext[] entries, int start, int end, ReportModel model, ReportGroupBuild st)
    {
        for (int i = start; i < end; i++)
        {
            var ge = entries[i];
            int entryLevel = ge.levelNumber().Value() ?? 0;
            // ⛔ §2023:13.18.63.3 SR30 — "Condition-name and content-validation formats shall not be specified in
            // the report section" — NEEDS NO SCREEN OF ITS OWN HERE, and this comment is why.
            // Both formats it names are level-88 formats: §2023:13.18.63.3 SR33, "Formats 3 and 5 may be specified
            // only when the level-number of the subject of the entry is 88." And §2023:13.18.33.3 SR4 already bounds
            // this section's level-numbers — "Report group description entries that are subordinate to an RD
            // entry shall have level-numbers with the values 1 through 49" — enforced over the whole parse tree
            // by LevelNumberPass, COBOL1746. The conjunction is exact: a format-3 or format-5 VALUE clause in
            // the report section requires a level-number this section does not admit, so SR30 is a consequence
            // of two rules each screened at the one place it belongs, not a third rule to write down here.
            // Pinned by conformance-suite/cases/13.18.63-VALUE/pb558-condition-name-in-report-section, all four editions.
            //
            // Without that domain the walk would drop an 88 entry in silence, and a later
            // `IF condition-name` would compile and then abort at RUN time.
            // The entry's SUBTREE: itself plus every following entry of a higher level number (§2023:13.15 — the
            // level-number hierarchy). It is what a repeating entry replays.
            int subtreeEnd = i + 1;
            while (subtreeEnd < end && entries[subtreeEnd].levelNumber().Value() is { } lv
                   && lv > entryLevel) subtreeEnd++;

            // The entry's VARYING counters (§2023:13.18.64.1): made ONCE for this entry within the enclosing occurrence being
            // bound, and in scope for the entry and its subtree — which a repeating entry's replay encloses, so
            // every repetition shares the counter and GR3's occurrence number is the repetition's ordinal.
            var counters = VaryingCountersOf(ge, st);
            if (ReportRepetitionOf(ge, entries, i, subtreeEnd, model, st) is { } occurs)
            {
                var frame = new ReportRepetitionFrame(occurs);
                st.Repetitions.Add(frame);
                if (counters.Count > 0) st.Varying.Add((ge, counters, frame));
                for (int rep = 0; rep < occurs.Max; rep++)
                {
                    frame.Ordinal = rep;
                    BindReportEntry(new ReportEntryLocation(entries, i, model.Name, model.DisplayName), entries[i], model, st, occurs, rep);
                    BindReportEntries(entries, i + 1, subtreeEnd, model, st);
                }
                if (counters.Count > 0) st.Varying.RemoveAt(st.Varying.Count - 1);
                st.Repetitions.RemoveAt(st.Repetitions.Count - 1);
                i = subtreeEnd - 1;
                continue;
            }
            if (counters.Count > 0) st.Varying.Add((ge, counters, null));
            BindReportEntry(new ReportEntryLocation(entries, i, model.Name, model.DisplayName), ge, model, st);
            if (counters.Count > 0) st.Varying.RemoveAt(st.Varying.Count - 1);
        }
    }

    /// <summary>Bind ONE report group description entry into the build state (see <see cref="BindReportEntries"/>
    /// for the walk and <see cref="BindReportGroups"/> for the line-building rule).</summary>
    /// <param name="ge">The entry.</param>
    /// <param name="anchorKey">The entry whose identity keys this placement's step anchors — the same context,
    /// except that a repeating entry's own replayed copies must share one anchor per placement.</param>
    /// <param name="ownOccurs">This entry's OWN §2023:13.15.4 GR3 repetition vehicle when it is a live repeating
    /// entry — the report-writer OCCURS clause (§2023:13.18.38 Format 3) or the multiple LINE clause's §2023:13.18.35.4
    /// GR9 equivalent — carrying its repetition count and the evidence that the vehicle was not refused, which
    /// is what the §2023:13.18.63.3 SR35 / §2023:13.18.53.3 SR6 operand-count screen needs.</param>
    /// <param name="ordinal">This repetition's zero-based ordinal within <paramref name="ownOccurs"/> — what
    /// selects the LINE operand of a multiple LINE clause (§2023:13.18.35.4 GR9).</param>
    private void BindReportEntry(
        ReportEntryLocation at, Core.ReportGroupEntryContext anchorKey, ReportModel model,
        ReportGroupBuild st, ReportOccursSpec? ownOccurs = null, int ordinal = 0)
    {
        {
            var ge = at.Entry;
            using var _ = Edition.At(ge);
            int level = ge.levelNumber().Value() ?? 0;
            string? entryName = ge.dataName().NameOrNull();
            // ⛔ A level-01 entry that repeats (the multiple LINE clause, the only vehicle a level-01 entry may carry:
            // §2023:13.18.38.3 SR1a refuses its OCCURS) is still ONE report group — one name, one TYPE, one set of lines
            // — whose report lines the replay multiplies (§2023:13.18.35.4 GR9). Only the FIRST repetition
            // opens the group, so a GENERATE names exactly one group (a replay that added one per operand would make
            // ReportGroupResolution find the name twice in one RD: a false COBOL1920).
            bool opensGroup = level == 1 && ordinal == 0;
            if (opensGroup)
            {
                st.Group = new ReportGroupModel { Name = entryName, Entry = ge };
                model.Groups.Add(st.Group);
                st.Line = null;
                st.VerticalCursor = 0;   // the §2023:13.18.35.4 GR4c trial sum is measured per report group
            }
            var group = st.Group;
            if (group is null)
            {
                Edition.Error(DiagnosticCatalog.ReportGroupBefore01, $"RD '{model.DisplayName}': report group entry before any 01-level entry"
                    + Edition.Edition.Cite(" (§1985:XIII.3.9.3 SR4a: \"The first entry that describes a report group must be a format 1 entry\")", "", y2002: "", y2014: ""));
                return;
            }
            var chain = st.Chain;
            while (chain.Count > 0 && chain[^1].Level >= level) chain.RemoveAt(chain.Count - 1);

            // The clauses that DESCRIBE the entry's item — PICTURE, USAGE (its own, and the one §2023:13.18.60.4 GR1 hands
            // down from an enclosing entry), SIGN, JUSTIFIED, BLANK WHEN ZERO and the VALUE literals — decoded once per
            // entry by the reader a constant's length phrase also asks (DataBinder.ReportItemDescription.cs). The rest of the entry's clauses are the walk's, captured below (clauses may appear in any order
            // within the entry — RW104A).
            var described = _d.DescribeReportItem(at);
            string? picText = described.PicText, usageText = described.UsageText;
            string? inheritedUsage = described.InheritedUsage;
            // The VALUE clause's operand list (§2023:13.18.63.2 format 4) and the count WRITTEN — the SR35 check
            // reads the written count so a rejected operand cannot make an illegal clause look legal.
            var valueRaws = new List<string>(described.ValueRaws);
            int valueOpsWritten = 0;
            List<EditingPhraseSpec>? reportEditing = described.Editing;   // PICTURE EDITING phrases (§2023:13.18.40.2)
            LocaleEditSpec? reportLocale = described.Locale;   // PICTURE format 2 — the LOCALE phrase
            SignSpec? ownSign = described.OwnSign;
            bool justified = described.Justified, blankWhenZero = described.BlankWhenZero, groupIndicate = false;
            // A repetition VEHICLE that was REFUSED (an OCCURS clause a §2023:13.18.38.3 syntax rule rejected):
            // the entry's §2023:13.15.4 GR3 repetition count is then not knowable, so the operand-count screen
            // below stands down rather than emitting a second diagnostic about it.
            bool staysLoud = false;
            var columns = new List<ReportColumnSpec>();
            // The SOURCE clause's operand list (§2023:13.18.53.2 — one entry per written identifier-1); empty when
            // the entry carries no SOURCE clause.
            var sourceOps = new List<ReportFieldSource>();
            int sourceOpsWritten = 0;   // operands WRITTEN (a staged/unresolvable one adds none to sourceOps)
            // §2023:13.18.53.3 SR3 — set when the clause writes an arithmetic-expression operand or a ROUNDED phrase.
            bool sourceNeedsNumericEntry = false;
            ReportLineModel? opened = null;
            // The LINE clause operand this repetition places by, and its index within the clause (§2023:13.18.35.3
            // SR10 / §2023:13.18.35.4 GR9) — resolved after the clause loop, where the enclosing repetitions' STEP
            // displacement is known.
            Core.ReportLineOperandContext? lineOperand = null;
            int lineOperandIndex = 0;
            // ⛔ ONE CLAUSE, MANY GROUPS: ISO §2023:13.18.54.3 SR1 — "The whole clause is referred to as
            // a SUM clause even though the SUM keyword may appear more than once", and §2023:13.18.54.4 GR1 gives the
            // ENTRY one counter. The grammar's reportSumClause holds every `SUM … [UPON …]` group of the clause
            // (reportSumGroup) and its one RESET and one rounded-phrase, so each group becomes a term of the counter;
            // keeping a single group silently DISCARDED the rest: `SUM WS-A UPON DET SUM WS-B UPON DET2` totalled
            // WS-B alone.
            Core.ReportSumClauseContext? sumClause = null;
            Core.ConditionContext? ownCond = null;

            foreach (var clause in ge.reportGroupBody().reportGroupClause())
            {
                if (clause.reportTypeClause()?.reportGroupType() is { } t)
                {
                    // §2023:13.15.3 SR5 — the TYPE clause belongs to the level 1 entry alone (ScreenReportEntryClausePresence
                    // refuses it anywhere else), so a stray one never retypes the group it is written inside.
                    if (opensGroup) BindGroupType(t, group, model);
                }
                else if (clause.reportLineClause() is { } lc)
                {
                    // The multiple LINE clause (§2023:13.18.35.3 SR10) is a §2023:13.15.4 GR3 repetition VEHICLE, read by
                    // ReportRepetitionOf before this entry is bound: §2023:13.18.35.4 GR9 makes it "functionally
                    // equivalent to a LINE clause with a single operand, together with a simple OCCURS clause
                    // whose integer is equal to the number of operands", so this replay takes the operand its
                    // own ORDINAL names and the entry opens one report line per repetition. The modulo is the
                    // SR10d recovery path only (an entry carrying BOTH vehicles is diagnosed, not guessed at).
                    var ops = lc.reportLineOperand();
                    lineOperand = ops.Length > 1 ? ops[ordinal % ops.Length] : ops[0];
                    lineOperandIndex = ops.Length > 1 ? ordinal % ops.Length : 0;
                }
                else if (clause.reportNextGroupClause() is { } ngc)
                {
                    // Captured on the level 1 entry's group; its syntax rules (and §2023:13.15.3 SR6 for any other
                    // level) are screened once the group is complete — BindNextGroupClauses.
                    if (opensGroup) group.NextGroupClause = ngc;
                }
                else if (clause.reportColumnClause() is { } cc)
                {
                    // §2023:13.18.14.3 SR9 — the alignment word (LEFT assumed when none is written) and its absolute-only
                    // rule: "If LEFT, CENTER, or RIGHT is specified, all the operands shall be absolute." The word
                    // belongs to the clause, so every operand of a multiple COLUMN clause carries it.
                    var written = cc.reportColumnAlignment();
                    var alignment = written?.CENTER() is not null ? ReportColumnAlignment.Center
                        : written?.RIGHT() is not null ? ReportColumnAlignment.Right : ReportColumnAlignment.Left;
                    if (written is not null && cc.reportColumnOperand().Any(o => o.reportRelativeSign() is not null))
                        Edition.Error(DiagnosticCatalog.ReportColumnAlignmentNotAbsolute, $"RD '{model.DisplayName}' entry "
                            + $"'{entryName ?? "FILLER"}': the COLUMN clause writes "
                            + $"{written.GetText().ToUpperInvariant()} and a relative (PLUS) operand; "
                            + "if LEFT, CENTER, or RIGHT is specified, all the operands shall be absolute (ISO §2023:13.18.14.3 SR9)");
                    foreach (var op in cc.reportColumnOperand())
                    {
                        bool relative = op.reportRelativeSign() is not null;
                        int column = _d.IntegerOperands.IntegerOperandValue(op.integerOperand(), $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'")
                            ?? IntegerOperandConstants.RecoveredIntegerOperand;
                        // §2023:13.18.14.3 SR6 — "Neither integer-1 nor integer-2 shall exceed the page width": the
                        // absolute column and the relative offset are both written integers, so the rule is
                        // decidable here against ReportModel.PageWidth (the PAGE clause's integer-2, else GR5's 999). A
                        // COBOL-85 report has no page width, and its COLUMN NUMBER clause no bound (§1985:XIII.3.11.3).
                        if (model.PageWidth is { } pageWidth && column > pageWidth)
                            Edition.Error(DiagnosticCatalog.ReportColumnBeyondPageWidth, $"RD '{model.DisplayName}' entry "
                                + $"'{entryName ?? "FILLER"}': the COLUMN clause's {(relative ? "relative offset" : "column")} "
                                + $"{column} exceeds the page width {pageWidth}"
                                + (model.PageWidthWritten ? "" : $" (assumed 999, {Edition.Edition.CiteFrom2002("§2002:13.16.37.3 GR5", "§2023:13.18.39.4 GR5", y2014: "§2014:13.18.39.3 GR5")})")
                                + $" ({Edition.Edition.CiteRuleFrom2002("§2002:13.16.14.2 SR6", "§2023:13.18.14.3 SR6", y2014: "§2014:13.18.14.2 SR6")})");
                        columns.Add(new ReportColumnSpec(relative, column, alignment));
                    }
                }
                else if (clause.reportSourceClause() is { } sc)
                {
                    // Every written operand of the clause (§2023:13.18.53.2's ellipsis) — the SR6 count below reads
                    // the WRITTEN count, so a staged operand (a subscripted reference, another report's
                    // counter) cannot make an illegal clause look legal.
                    var sops = sc.reportValueOperand();
                    sourceOpsWritten += sops.Length;
                    Operands.ScreenSourceOperandParens(sops, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'");   // SR7
                    // §2023:13.18.53.3 SR3 — an arithmetic-expression operand, or the ROUNDED phrase, requires the
                    // ENTRY to define a numeric or numeric-edited item. The entry's PICTURE is analyzed below
                    // (it needs the COLUMN block's usage/editing context), so the obligation is recorded here
                    // and discharged there, where `pic` exists.
                    if (sc.roundedPhrase() is not null || sops.Any(o => Operands.SourceIdentifierOf(o) is null))
                        sourceNeedsNumericEntry = true;
                    foreach (var op in sops) sourceOps.Add(Operands.BindSourceOperand(op, sc.roundedPhrase()));
                }
                else if (clause.reportSumClause() is { } sm)
                    sumClause ??= sm;   // a second one is refused once per written entry (ScreenReportEntryClausePresence)
                else if (clause.reportGroupIndicateClause() is not null)
                    groupIndicate = true;
                else if (clause.reportPresentWhenClause() is { } pw)
                    // condition-1 is any condition (§2023:13.18.41.2 Format 1), a function-identifier included: its
                    // activation runs at each evaluation (ReportWriterBinder.BindReportGroupClauses).
                    ownCond = pw.condition();
                else if (clause.reportVaryingClause() is not null)
                {
                    // The counters are made by the walk (VaryingCountersOf), once per entry per enclosing occurrence,
                    // and reach this entry's printable item through ReportGroupBuild.Varying (§2023:13.18.64.3 SR2).
                }
                else if (clause.pictureClause() is not null || clause.usageClause() is not null
                         || clause.signClause() is not null || clause.justifiedClause() is not null
                         || clause.blankWhenZeroClause() is not null)
                {
                    // The item's description — decoded once per entry by DescribeReportItem, above.
                }
                else if (clause.occursClause() is not null)
                {
                    // The repeating entry itself (ISO §2023:13.18.38 Format 3) is read by ReportOccursOf BEFORE this
                    // entry is bound — it drives the REPLAY, so there is nothing to capture per repetition.
                    // A clause ReportOccursOf REFUSED (a syntax rule) leaves ownOccurs null and the entry's
                    // repetition count unknowable.
                    if (ownOccurs is null) staysLoud = true;
                }
                else if (clause.valueClause() is { } value)
                {
                    // Format 4 (report-section), ISO §2023:13.18.63.2 — `{literal-1}…`: its literals are the description's
                    // (DescribeReportItem); the connective and the WRITTEN count are the walk's.
                    _d.CheckValueConnective(value, pairedConnective: true,
                        $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'");
                    valueOpsWritten += value.valueItem().FirstOrDefault()?.valueClauseOperand().Length ?? 0;
                }
            }

            ScreenSubscriptsRequired(ownOccurs, columns.Count, model, entryName, st);

            // GROUP INDICATE shall not share an entry with PRESENT WHEN (ISO §2023:13.15.3 SR17 — GROUP INDICATE IS
            // a fixed-condition PRESENT WHEN, §2023:13.18.28.4 GR1).
            if (groupIndicate && ownCond is not null)
                Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}': the GROUP "
                    + "INDICATE clause shall not be specified in an entry in which the PRESENT WHEN clause is "
                    + $"specified (ISO §2023:13.15.3 SR17{Since2002})");

            // ⛔ THE MULTI-OPERAND REPETITION RULE, ONE READER FOR BOTH CLAUSES. ISO
            // §2023:13.18.63.3 SR35 (VALUE) and §2023:13.18.53.3 SR6 (SOURCE) are the SAME rule written twice, and their
            // general rules (§2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4) are likewise twins — so the screen is written
            // once and each clause supplies its own operand count, diagnostic and citation. Skipped when a
            // repetition vehicle was REFUSED (staysLoud): the entry's §2023:13.15.4 GR3 count is then not knowable
            // here and a second diagnostic would be noise.
            if (!staysLoud)
            {
                var repChain = ReportOperandBinder.RepetitionChain(columns, ownOccurs, chain);
                Operands.ScreenRepeatingOperandCount(valueOpsWritten, repChain, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'",
                    "VALUE", DiagnosticCatalog.ReportValueOperandCount, "ISO §2023:13.18.63.3 SR35");
                Operands.ScreenRepeatingOperandCount(sourceOpsWritten, repChain, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'",
                    "SOURCE", DiagnosticCatalog.ReportSourceOperandCount, "ISO §2023:13.18.53.3 SR6");
            }

            // ISO §2023:13.18.60.3 SR2 — "If the USAGE clause is written in the data description entry for a group
            // item, it may also be written in the data description entry for any subordinate elementary item or
            // group item, but the same usage shall be specified in both entries." §2023:13.15.4 GR2 imports the data
            // description entry's clause rules into the report group description entry, so the pair is a rule
            // here too, and it is the only thing that makes GR1's inheritance unambiguous.
            if (usageText is not null && inheritedUsage is not null
                && !CobolNames.Same(usageText, inheritedUsage))
                Edition.Error(DiagnosticCatalog.ReportUsageNotDisplayOrNational, $"RD '{model.DisplayName}' entry "
                    + $"'{entryName ?? "FILLER"}': USAGE {usageText} contradicts the USAGE {inheritedUsage} "
                    + "written on the group entry above it — when a USAGE clause is written on a group item and "
                    + "on an entry subordinate to it, the same usage shall be specified in both ("
                    + Edition.Edition.CiteRule("§1985:XIII.3.21.3 SR3",
                        "§2023:13.18.60.3 SR2, imported into the report group description entry by §2023:13.15.4 GR2",
                        y2002: "§2002:13.16.58.2 SR2, imported into the report group description entry by §2002:13.13.3 GR2",
                        y2014: "§2014:13.18.60.2 SR2, imported into the report group description entry by §2014:13.15.3 GR2") + ")");

            if (lineOperand is { } lop)
                opened = RepeatedLine(lop, lineOperandIndex, group.Lines.Count == 0, anchorKey, st);
            if (opened is not null)
            {
                opened.Entry = ge;
                st.Line = opened;
                group.Lines.Add(opened);
                // The line's PRESENT WHEN chain: every ancestor condition + this entry's own (§2023:13.18.41.4 GR2b).
                // §2023:13.18.38.4 GR13 on the VERTICAL axis: a repetition the DEPENDING count excludes has no line.
                st.Present(opened, ownCond, ReportGroupBuild.VaryingUsesOf(ge, 0, st));
                st.LineChainDepth = chain.Count + 1;   // this entry's frame is pushed below
            }
            var line = st.Line;

            // A SUM entry establishes a counter whether or not it is printable (§2023:13.18.54.4 GR1/GR3) — ONE PER
            // OCCURRENCE of a repeating entry: this replay's counters are the occurrences its
            // ordinals select, one per COLUMN operand of a multiple COLUMN clause (§2023:13.18.14.4 GR12 makes those
            // operands a simple OCCURS level, so its printable items are occurrences too). Each counter's FULL
            // chain and this replay's OCCURS … DEPENDING tests govern the GR10 print/reset suppression
            // (§2023:13.18.41.4 GR3g).
            var sums = new List<ReportSumModel>();
            if (sumClause is not null)
            {
                var family = Operands.SumFamilyOf(ge, entryName, picText, columns.Count, chain, model, st);
                int perReplay = columns.Count > 1 ? columns.Count : 1;
                var coordinates = new List<int>(st.Repetitions.Count + 1);
                foreach (var frame in st.Repetitions) coordinates.Add(frame.Ordinal);
                if (perReplay > 1) coordinates.Add(0);
                for (int c = 0; c < perReplay; c++)
                {
                    if (perReplay > 1) coordinates[^1] = c;
                    var sum = Operands.BindSumClause(sumClause, family, family.IdAt(coordinates), entryName, group, model,
                        columns.Count > 0);
                    // This counter's occurrence of a multiple COLUMN entry: its own entry's VARYING counter stands at
                    // occurrence c (§2023:13.18.64.4 GR3), fixed here rather than per placement.
                    st.Present(sum, ownCond,
                        [.. ReportGroupBuild.VaryingUsesOf(ge, columns.Count, st).Select(u => u.PerPlacement ? u with { Ordinal = u.Ordinal + c, PerPlacement = false } : u)]);
                    sums.Add(sum);
                    // §2023:13.18.54.4 GR6 — the counter occurrence is what a SUM clause's data-name-1 adds when it names
                    // this entry; its presence chain IS the counter's.
                    var counterOccurrence = new ReportItemOccurrence
                    {
                        Family = family, Coordinates = family.CoordinatesOf(sum.Id - family.BaseId), Sum = sum,
                    };
                    family.Occurrences.Add(counterOccurrence);
                    model.ItemOccurrences.Add(counterOccurrence);
                }
            }

            // ⛔ AN UNPRINTABLE SOURCE ENTRY IS STILL AN ENTRY. §2023:13.18.53.4 GR3: "If the entry
            // containing the SOURCE clause contains no COLUMN clause and therefore defines an unprintable item, the
            // SOURCE clause causes no action, except where the entry is referred to by means of a SUM clause" — so
            // it prints nothing and has no printable field, but §2023:13.18.54.4 GR6 gives a SUM clause's data-name-1 "the
            // operand of the SOURCE … clause" of it to add. (A printable entry's occurrences are recorded where its
            // field is made, below, beside the operands that field cycles through.)
            // The item an elementary entry with a PICTURE and no COLUMN clause describes (ReportModel.ItemOf): what its data-name
            // names, and the category §2023:13.18.54.3 SR4 asks of it. Analysed once per written entry.
            if (columns.Count == 0 && sums.Count == 0 && picText is not null && model.ItemOf(ge) is null)
                model.Describe(ge, UnprintableItem(ge, level, entryName, picText, usageText ?? inheritedUsage, ownSign,
                    reportEditing, reportLocale, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'"));
            if (columns.Count == 0 && sums.Count == 0 && sourceOps.Count > 0)
            {
                var sourceFamily = Operands.SourceFamilyOf(ge, entryName, 0, chain, model, st);
                Operands.RecordSourceOccurrences(sourceFamily, sourceOps, 1, ownCond, st, ReportGroupBuild.VaryingUsesOf(ge, 0, st), model);
            }

            if (columns.Count > 0)
            {
                int col = columns[0].Value;
                if (line is null)
                {
                    // No report line has been opened in this group, so no entry above this one has a LINE clause
                    // and ScreenReportEntryClausePresence has refused the COLUMN entry (§2023:13.15.3 SR9) — said once,
                    // at the written entry, never here per replay. (The converse is not what this test means: a
                    // line opened by an EARLIER entry says nothing about this entry's ancestry.)
                    chain.Add((level, ownCond, ReportOperandBinder.EntryRepetitions(columns, ownOccurs), entryName));
                    return;
                }
                // ⛔ NO OPERAND, NO PRINTABLE ITEM. An entry with a COLUMN clause and no SOURCE,
                // VALUE or SUM operand is either an ISO §2023:13.15.3 SR10 violation ScreenReportEntryClausePresence
                // already refused, or one whose written operands were each refused at their own clause. No
                // figurative SPACE sender is FABRICATED here in place of the missing operand: that would be the
                // compiler inventing source the programmer did not write, and it would print `000` under PIC 999.
                if (sumClause is null && sourceOps.Count == 0 && valueRaws.Count == 0)
                {
                    chain.Add((level, ownCond, ReportOperandBinder.EntryRepetitions(columns, ownOccurs), entryName));
                    return;
                }
                // The printable item (§2023:13.18.14): a SYNTHETIC DataItem carrying the PICTURE so the emitter's ONE
                // MOVE conversion path renders the §2023:13.18.53.4 GR1 implicit MOVE. A printable item is a
                // USAGE-DISPLAY elementary item; its numeric face stores its character IMAGE (StoreAsImage).
                string itemWhere = $"RD '{model.DisplayName}' printable item '{entryName ?? "FILLER"}'";
                // The one analysis a constant's length phrase measures the item by, too.
                var pic = _d.ReportPrintablePicture(described, model.DisplayName, entryName);
                Screens.ScreenReportEntryPicture(ge, pic, picText, itemWhere, summed: sumClause is not null);   // once per written entry
                if (pic is null)
                {
                    // A SOURCE or SUM entry with no PICTURE is SR12's, refused once per written entry by
                    // ScreenReportEntryClausePresence; what is left here is the VALUE-only entry, whose PICTURE SR14
                    // implies only from an alphanumeric, boolean or national literal that is not zero-length.
                    if (sourceOpsWritten == 0 && sumClause is null)
                        Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"RD '{model.DisplayName}': printable item at COLUMN {col} "
                            + "has a VALUE clause but no PICTURE clause, and none is implied: the PICTURE clause may be "
                            + "omitted only when an alphanumeric, boolean or national literal that is not a zero-length "
                            + $"literal is specified in the VALUE clause ({Edition.Edition.CiteRule("§1985:XIII.3.9.3 SR11", "§2023:13.15.3 SR14", y2002: "§2002:13.13.2 SR14", y2014: "§2014:13.15.2 SR14")})");
                    chain.Add((level, ownCond, ReportOperandBinder.EntryRepetitions(columns, ownOccurs), entryName));
                    return;
                }
                // §2023:13.18.60.3 SR7 over a usage NO clause ever stated — one IMPLIED by the picture
                // character-string (§2023:13.18.60.4 GR7/GR8: "The implicit or explicit USAGE DISPLAY clause…", "The
                // implicit or explicit USAGE NATIONAL clause…"). A usage this entry or an enclosing group entry
                // WROTE was already screened at its clause, which is the rule's own subject, so re-asking here
                // would report one violation twice. Same rule, same message, one text: ScreenReportUsage. The
                // gate this replaced admitted DISPLAY alone and refused the NATIONAL half of the rule under a
                // §2023:13.15 citation that does not say it.
                if (usageText is null && inheritedUsage is null)
                    Screens.ScreenReportUsage(pic.Usage, model.DisplayName, entryName, picText is null ? null : $"PICTURE {picText}");
                // §2023:13.18.52.3 SR1's report bullet — "a numeric report group description entry whose picture
                // character-string contains the symbol 'S'" — and SR2, through the ONE elementary-subject test the
                // data description entry reads.
                if (ownSign is not null
                    && ClauseSubjectRules.SignClauseElementaryDefect(pic, picText, "report group description entry", Edition.Edition,
                        reportGroup: true) is { } signDefect)
                {
                    Edition.Error(DiagnosticCatalog.SignClauseSubject,
                        $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}': {signDefect}");
                    ownSign = null;
                }
                // ⛔ §2023:13.15.4 GR2 — "the USAGE, PICTURE, BLANK WHEN ZERO and JUSTIFIED clauses are the same clauses as
                // those that are described under the general format for a data description entry and shall obey the
                // syntax rules and general rules defined for each clause." The SUBJECT rules of the last two (what the
                // elementary item they are written on may BE: §2023:13.18.8.3 SR1/SR2, §2023:13.18.32.3 SR3) are the data
                // division's CheckClauseSubjects, and these are its predicates, not a second copy of them. The clause is cleared on a violation, as the data division clears it, so nothing
                // downstream applies it to an item it may not describe.
                if (blankWhenZero && ClauseSubjectRules.BlankWhenZeroViolation(pic, Edition.Edition) is { } bwzFault)
                {
                    // A recovery profile (the PICTURE refused by its own rule) has no category to judge.
                    if (!pic.IsRecovery)
                        Edition.Error(DiagnosticCatalog.ClauseSubjectCategory,
                            $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}': {bwzFault}");
                    blankWhenZero = false;
                }
                if (justified && ClauseSubjectRules.JustifiedViolation(pic, Edition.Edition) is { } justifiedFault)
                {
                    Edition.Error(DiagnosticCatalog.ClauseSubjectCategory,
                        $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}': {justifiedFault}");
                    justified = false;
                }
                // ⛔ §2023:13.18.63.3 SR6 NAMES FORMAT 4 — "literals in formats 1, 2, and 4 of the VALUE clause may be
                // numeric" — so a report-section printable item's numeric literal rides the SAME COBOL-2023
                // introduction (Annex E.3.3 item 43) as its format-1 and format-2 siblings. It did not: the
                // report entry's VALUE operands never pass through the data-division literal funnel (they are
                // collected by ExtractValueOperandList and stored as FieldValueSource), so
                // `10 COLUMN 1 PIC ZZ9.99 VALUE 10.` compiled clean at --std 85 and PRINTED the 2023 edited image
                // ` 10.00`, while `01 X PIC ZZ9.99 VALUE 10.` was refused there.
                // ⛔ AND IT IS NOT THE ONLY ALL-FORMATS RULE THE REPORT ARM SKIPPED:
                // §2023:13.18.63.3 SRs 1-9 open "ALL FORMATS", so SR2's range ("all literals in the VALUE clause shall
                // be numeric and shall be permissible values within the range indicated by the PICTURE clause"),
                // SR3's sign and SR4/SR5's class bind a format-4 literal exactly as a format-1 one. MEASURED
                // before: `03 COLUMN 1 PIC 9(2) VALUE 12345.` printed `45` and `PIC 9(2) VALUE -3` printed `03` —
                // silent truncation at every edition — and `PIC 9(2) VALUE "AB"` leaked Roslyn CS0103 against the
                // generated C#. So each operand now takes THE funnel every other format's literal takes (SR6's
                // edition gate included, which is why the narrower call that stood here is gone), and the text it
                // returns — the --permissive rewrite, or a fixed-point subject's expansion of a floating-point
                // literal — is what the printable item stores. The subject is an ELEMENTARY item: a printable item
                // is one (§2023:13.18.14), and its size is its PICTURE's, written or §2023:13.15.3 SR14-implied.
                // Per operand, once the picture is settled — a multi-operand format-4 clause (§2023:13.18.63.3 SR35)
                // screens each of its literals.
                for (int vr = 0; vr < valueRaws.Count; vr++)
                    valueRaws[vr] = _d.ValueLiterals.ScreenValueLiteral(pic, valueRaws[vr],
                        $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}'",
                        ValueSubject.ForElementary(pic, isDynamicLength: false, isAnyLength: false,
                            implicitPicture: picText is null));
                // §2023:13.18.53.3 SR3 — "If arithmetic-expression-1 or the ROUNDED phrase is specified, the entry
                // shall define either a numeric data item or a numeric-edited data item." The receiving operand
                // of GR2's implicit COMPUTE is this printable item.
                if (sourceNeedsNumericEntry && pic.Category is not (PicCategory.Numeric or PicCategory.NumericEdited))
                    Edition.Error(DiagnosticCatalog.ReportSourceExpressionNotNumeric, $"RD '{model.DisplayName}' entry "
                        + $"'{entryName ?? "FILLER"}': the SOURCE clause specifies an arithmetic-expression or the "
                        + $"ROUNDED phrase, so the entry shall define a numeric or numeric-edited data item (ISO "
                        + $"§2023:13.18.53.3 SR3); its PICTURE '{picText}' describes a category {ItemCategory.CategoryName(pic)} item.");
                int uid = _d.TakeUid();
                var item = new DataItem
                {
                    Level = level,
                    DeclaredAt = Edition.Cursor,
                    CobolName = entryName,
                    ClrName = "_rptItem" + uid,
                    Pic = pic,
                    PictureText = picText,   // the PICTURE character-string as written, which the symbol table lists
                    OwnSign = ownSign,
                    Justified = justified,
                    BlankWhenZero = blankWhenZero,
                };
                item.Uid = uid;
                model.Describe(ge, item);   // what the entry's data-name names, unless a SUM clause made it its counter's
                // The collected image fact — compose wants the printable CHARACTER image. ⛔ THE IMAGE-FORM QUESTION,
                // so the ONE predicate that asks it (PicInfo.IsCharacterFormNumeric): §2023:13.18.60.3 SR7 admits USAGE
                // NATIONAL for a report group item and SR12 a numeric picture with it, and a printable item is
                // composed into the line and stored nowhere else, so the carriage concern that keeps the data
                // division's whole-group promotion DISPLAY-only does not arise here. The DISPLAY-only shape that
                // stood here sent `05 COLUMN 1 PIC 9(3) USAGE NATIONAL SOURCE N` to the line as a long, and the
                // backend refused the generated C# (CS1503) at every edition.
                if (pic.IsCharacterFormNumeric)
                    _d.State.ImageForcedItems.Add(item);
                // THE OPERAND LIST (§2023:13.18.63.2 format 4 / §2023:13.18.53.2 — both clauses write `{ operand } …`).
                // The entry has exactly ONE of the three: they are the alternatives of one brace (§2023:13.15.2;
                // §1985:XIII.3.9.2), and ScreenReportEntryClausePresence refuses an entry that writes two — so no arm
                // below chooses between clauses.
                // There is no fourth arm: §2023:13.15.3 SR10 forbids the
                // operand-less entry, and the guard above returns before one reaches here.
                // A multiple COLUMN SUM entry supplies one counter PER printable item, paired with
                // its repetition by the same SourceAt reader a multi-operand SOURCE uses.
                List<ReportFieldSource> srcs =
                    sums.Count > 0 ? [.. sums.Select(s => (ReportFieldSource)new FieldSumSource(s.Id))]
                    : sourceOps.Count > 0 ? sourceOps
                    : [.. valueRaws.Select(r => (ReportFieldSource)new FieldValueSource(r))];
                var field = new ReportFieldModel
                {
                    Columns = RepeatedPlacements(columns, anchorKey, st),
                    PrintItem = item,
                    Entry = ge,
                    Sources = srcs,
                    GroupIndicate = groupIndicate,
                    RepetitionOrdinal = st.Placements.GetValueOrDefault(anchorKey),
                };
                st.Placements[anchorKey] = field.RepetitionOrdinal + field.Columns.Count;
                // The VARYING counters in scope (§2023:13.18.64.3 SR2): this entry's own and every enclosing entry's, each with the
                // occurrence of its declaring entry this placement lies in (GR3). An enclosing entry's occurrence is its
                // replay's ordinal; this entry's own, when it repeats through a multiple COLUMN clause as well, is
                // counted per placement (the emitter adds the placement index), after the replay ordinal's columns.
                field.Varyings.AddRange(ReportGroupBuild.VaryingUsesOf(ge, columns.Count, st));
                // The field-local chain: conditions strictly BELOW the line entry (its own chain gates the line), and its own
                // condition only when it opened no line of its own.
                st.Present(field, opened is null ? ownCond : null, field.Varyings, fromDepth: st.LineChainDepth);
                line.Fields.Add(field);
                // The entry's occurrences as a rolled total's addends (§2023:13.18.54.4 GR6 — the operand of its SOURCE or
                // VALUE clause), one per placement, each taking the operand the field's own cycling gives it. A SUM
                // entry's occurrences were recorded with its counters above.
                if (sums.Count == 0)
                {
                    var sourceFamily = Operands.SourceFamilyOf(ge, entryName, columns.Count, chain, model, st);
                    Operands.RecordSourceOccurrences(sourceFamily, srcs, columns.Count, ownCond, st, field.Varyings, model,
                        field.RepetitionOrdinal);
                }
            }

            chain.Add((level, ownCond, ReportOperandBinder.EntryRepetitions(columns, ownOccurs), entryName));
        }
    }

    /// <summary>The VARYING counters the entry <paramref name="ge"/> declares (ISO §2023:13.18.64.2 — <c>VARYING { data-name-1
    /// [FROM arithmetic-expression-1] [BY arithmetic-expression-2] } …</c>), empty for an entry with no VARYING
    /// clause. The rules over the WRITTEN clause (SR1–SR3) are asked once per written entry by
    /// <see cref="ReportEntryScreens.ScreenReportVaryingClauses"/>, not here, so a replay cannot multiply them.</summary>
    private List<ReportVaryingModel> VaryingCountersOf(Core.ReportGroupEntryContext ge, ReportGroupBuild st)
    {
        var specs = ge.reportGroupBody().reportGroupClause().Select(c => c.reportVaryingClause()).OfType<Core.ReportVaryingClauseContext>()
            .SelectMany(vc => vc.reportVaryingSpec()).ToList();
        if (specs.Count == 0) return [];
        var enclosing = st.Varying.SelectMany(v => v.Counters).ToList();
        var names = specs.Select(s => s.cobolWord().GetText()).ToList();
        var group = new List<ReportVaryingModel>(specs.Count);
        foreach (var spec in specs)
        {
            var byCtx = spec.BY() is not null ? spec.arithmeticExpression(spec.FROM() is not null ? 1 : 0) : null;
            group.Add(new ReportVaryingModel
            {
                Name = spec.cobolWord().GetText(),
                Word = spec.cobolWord(),
                FromCtx = spec.FROM() is not null ? spec.arithmeticExpression(0) : null,
                ByCtx = byCtx,
                Uid = _d.TakeUid(),
                Entry = ge,
                Enclosing = enclosing,
                Recurrent = byCtx is not null && names.Any(n => HasWord(byCtx, n)),
            });
        }
        foreach (var v in group) v.Group = group;
        return group;
    }

    /// <summary>
    /// ⛔ THE ONE REPETITION VEHICLE OF A REPORT GROUP DESCRIPTION ENTRY. ISO §2023:13.15.4 GR3 names three — "An
    /// entry that contains either an OCCURS clause or a LINE or COLUMN clause with more than one operand is said
    /// to be a repeating entry" — and two of them drive the SUBTREE REPLAY: the OCCURS clause (§2023:13.18.38 Format
    /// 3) and the multiple LINE clause. §2023:13.18.35.4 GR9 is what makes the second one the first: "A multiple LINE
    /// clause is functionally equivalent to a LINE clause with a single operand, together with a simple OCCURS
    /// clause whose integer is equal to the number of operands of the LINE clause, except that the multiple LINE
    /// clause allows the report lines to be defined at unequal vertical intervals" — so it IS a simple,
    /// STEP-less, vertical OCCURS whose per-repetition operand the LINE clause supplies, and modelling it as one
    /// is the standard's own reduction rather than a second copy of repetition.
    /// <para>The third vehicle, the multiple COLUMN clause, is an operand LIST on ONE printable item rather than
    /// a replay (§2023:13.18.14.3 SR10), and <see cref="ReportFieldModel.Columns"/> carries it.</para>
    /// </summary>
    private ReportOccursSpec? ReportRepetitionOf(
        Core.ReportGroupEntryContext ge, Core.ReportGroupEntryContext[] entries, int self, int subtreeEnd,
        ReportModel model, ReportGroupBuild st)
    {
        var occurs = ReportOccursOf(ge, entries, self, subtreeEnd, model, st);
        using var _ = Edition.At(ge);   // every rule below is the ENTRY's, so it is reported at the entry
        var multi = MultipleLineOperands(ge, model);
        if (multi is not { } ops) return occurs;
        // SR10 d) "An OCCURS clause shall not also be present in the same entry."
        if (ge.reportGroupBody().reportGroupClause().Any(c => c.occursClause() is not null))
        {
            Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': a multiple LINE clause and an "
                + "OCCURS clause may not both be present in the same report group description entry (ISO "
                + "§2023:13.18.35.3 SR10d)");
            return occurs;
        }
        // §2023:13.18.35.4 GR9's equivalence, written as the spec writes it: a simple OCCURS of `ops` repetitions on
        // the VERTICAL axis. No STEP — GR9's "unequal vertical intervals" ARE the several LINE operands.
        return new ReportOccursSpec(0, ops, null, null) { Axis = ReportRepetitionAxis.Vertical, FromMultipleLine = true };
    }

    /// <summary>§2023:13.18.38.3 SR10 (FORMATS 1 AND 3): an OCCURS clause may be subordinate to an entry with another "as long as the number of
    /// subscripts required does not exceed seven". Asked of the entry being bound, by the count its sum counters are subscripted with
    /// (<see cref="ReportEntryFamily.LevelsOf"/>), and reported at the entry whose own OCCURS, multiple LINE or multiple COLUMN clause makes the eighth level.
    /// COBOL-85's report group description entries have no such clause, which the edition gate reports.</summary>
    private void ScreenSubscriptsRequired(ReportOccursSpec? ownOccurs, int columns, ReportModel model, string? entryName, ReportGroupBuild st)
    {
        if (Edition.DialectLevel < 2002 || (ownOccurs is null && columns <= 1)) return;
        if (!SubscriptLimit.FirstBeyond(ReportEntryFamily.LevelsOf(st.Repetitions.Select(f => f.Spec), columns).Count)) return;
        Edition.Error(DiagnosticCatalog.TableNestingTooDeep, $"RD '{model.DisplayName}' entry '{entryName ?? "FILLER"}': the entry repeats within "
            + "seven other levels of repetition (OCCURS, multiple LINE and multiple COLUMN clauses), so a reference to an item it describes needs eight subscripts, and "
            + SubscriptLimit.Rule(Edition.Edition));
    }

    /// <summary>The operand count of this entry's MULTIPLE LINE clause (ISO §2023:13.18.35.3 SR10) with SR10 a/b/c
    /// enforced, or null when the entry has no LINE clause or a single-operand one.</summary>
    private int? MultipleLineOperands(Core.ReportGroupEntryContext ge, ReportModel model)
    {
        Core.ReportLineClauseContext? lc = null;
        foreach (var clause in ge.reportGroupBody().reportGroupClause())
            if (clause.reportLineClause() is { } found) lc = found;
        if (lc is null) return null;
        var ops = lc.reportLineOperand();
        if (ops.Length <= 1) return null;
        int lastAbsolute = int.MinValue;
        bool relativeSeen = false;
        for (int k = 0; k < ops.Length; k++)
        {
            // a) "The NEXT PAGE phrase, if specified, shall appear only with the first operand."
            if (k > 0 && ops[k].NEXT() is not null)
                Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': in a multiple LINE clause the "
                    + $"NEXT PAGE phrase shall appear only with the first operand ({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR6", "§2023:13.18.35.3 SR10a", y2002: "§2002:13.16.33.2 SR10a", y2014: "§2014:13.18.35.2 SR10a")})");
            if (ops[k].integerOperand() is not { } lit) continue;   // a bare `ON NEXT PAGE` operand
            if (ops[k].reportRelativeSign() is not null) { relativeSeen = true; continue; }
            // b) "All absolute operands, if present, shall precede all relative operands, if present."
            if (relativeSeen)
            {
                Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': in a multiple LINE clause all "
                    + "absolute operands shall precede all relative operands (ISO §2023:13.18.35.3 SR10b)");
                continue;
            }
            // c) "The occurrences of integer-1, if present, shall be in ascending numerical order."
            int v = _d.IntegerOperands.IntegerOperandValue(lit, $"RD '{model.DisplayName}' entry") ?? IntegerOperandConstants.RecoveredIntegerOperand;
            if (lastAbsolute > int.MinValue && v <= lastAbsolute)
                Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': in a multiple LINE clause the "
                    + $"occurrences of integer-1 shall be in ascending numerical order — {v} follows "
                    + $"{lastAbsolute} (ISO §2023:13.18.35.3 SR10c)");
            lastAbsolute = v;
        }
        return ops.Length;
    }

    /// <summary>
    /// The OCCURS clause of one report group description entry, as ISO §2023:13.18.38 FORMAT 3 — the report-writer
    /// format, <c>OCCURS [ integer-1 TO ] integer-2 TIMES [ DEPENDING ON data-name-1 ] [ STEP integer-3 ]</c> —
    /// with its syntax rules enforced; null when the entry is not a repeating entry or a syntax rule rejected it.
    /// </summary>
    private ReportOccursSpec? ReportOccursOf(
        Core.ReportGroupEntryContext ge, Core.ReportGroupEntryContext[] entries, int self, int subtreeEnd,
        ReportModel model, ReportGroupBuild st)
    {
        Core.OccursClauseContext? oc = null;
        foreach (var clause in ge.reportGroupBody().reportGroupClause())
            if (clause.occursClause() is { } found) oc = found;
        if (oc is null) return null;

        using var _ = Edition.At(ge);
        string name = ge.dataName().NameOrNull() ?? "FILLER";
        string where = $"RD '{model.DisplayName}' entry '{name}'";
        int level = ge.levelNumber().Value() ?? 0;

        // The report-writer format has NO DYNAMIC, KEY or INDEXED BY phrase (§2023:13.18.38.2 Format 3, verified
        // against the printed general-format diagram); §2023:13.18.38.3 SR3/SR7/SR8 place those in Formats 1, 2 and 4.
        if (oc.DYNAMIC() is not null || oc.occursKeyClause().Length > 0 || oc.INDEXED() is not null)
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: an OCCURS clause in a report group description "
                + "entry is the report-writer format — OCCURS [integer-1 TO] integer-2 TIMES [DEPENDING ON "
                + "data-name-1] [STEP integer-3]; the DYNAMIC, ASCENDING/DESCENDING KEY and INDEXED BY phrases "
                + "belong to formats 1, 2 and 4 (ISO §2023:13.18.38.2)");
            return null;
        }
        // SR1a — "The OCCURS clause shall not be specified in a data description entry that … has a level-number
        // of 01, 66, 77, or 88". A report group description entry's level-number is 1 through 49 (§2023:13.15.3 SR3).
        if (level == 1)
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: the OCCURS clause shall not be specified in an "
                + "entry that has a level-number of 01 (ISO §2023:13.18.38.3 SR1a)");
            return null;
        }

        var bounds = oc.integerOperand();
        bool hasTo = oc.TO() is not null;
        var depending = oc.dataReference();
        int? step = oc.occursStepPhrase() is { } sp ? _d.IntegerOperands.IntegerOperandValue(sp.integerOperand(), where) ?? IntegerOperandConstants.RecoveredIntegerOperand : null;
        int max = _d.IntegerOperands.IntegerOperandValue(bounds[^1], where) ?? 0;
        int min = hasTo ? _d.IntegerOperands.IntegerOperandValue(bounds[0], where) ?? 0 : 0;

        // SR24 — "The TO and DEPENDING phrases shall either be both absent or both present."
        if (hasTo != (depending is not null))
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: the TO and DEPENDING phrases shall either be "
                + "both absent or both present (ISO §2023:13.18.38.3 SR24)");
            return null;
        }
        // SR16 (formats 2 and 3) — "Integer-1 shall be greater than or equal to zero and integer-2 shall be
        // greater than integer-1."
        if (hasTo && (min < 0 || max <= min))
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: OCCURS {min} TO {max} — integer-1 shall be greater "
                + "than or equal to zero and integer-2 shall be greater than integer-1 (ISO §2023:13.18.38.3 SR16)");
            return null;
        }
        if (max <= 0)
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: OCCURS {max} TIMES — integer-2 is the number of "
                + "repetitions the entry defines and shall be positive (ISO §2023:13.18.38.4 GR10)");
            return null;
        }
        // SR27 — "A report group description entry that contains an OCCURS clause with a DEPENDING phrase may be
        // followed within that report group only by report group description entries that are subordinate to it."
        if (depending is not null && subtreeEnd < entries.Length
            && entries[subtreeEnd].levelNumber().Value() is { } nextLevel && nextLevel > 1)
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: an entry with an OCCURS … DEPENDING clause may be "
                + "followed within that report group only by entries subordinate to it (ISO §2023:13.18.38.3 SR27)");
            return null;
        }
        // SR10 (formats 1 and 3) — an OCCURS may nest only when the DEPENDING phrase is absent. The rule is about an OCCURS
        // clause under "another OCCURS clause": a multiple LINE clause is not one (it is only "functionally equivalent" to a simple
        // one, §2023:13.18.35.4 GR9), so its repetitions do not count.
        if (depending is not null && st.Repetitions.Exists(f => !f.Spec.FromMultipleLine))
        {
            Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: an OCCURS clause may be subordinate to an entry "
                + "containing another OCCURS clause only if the DEPENDING ON phrase is not specified ("
                + EditionInfo.Designated(ReportOccursDependingRule) + ")");
            return null;
        }

        // ⛔ THE REPETITION AXIS (§2023:13.18.38.4 GR10/GR12). GR10c/GR10d and GR12c/GR12d are the LINE arms and
        // GR10a/GR10b and GR12a/GR12b the COLUMN arms, so the SAME integer-3 is a vertical interval on one
        // entry and a horizontal one on another — which arm applies is fixed HERE, once, by the clause the
        // entry (or its subtree) carries: "If the entry contains a LINE clause, each successive occurrence is
        // positioned integer-3 lines vertically beneath the preceding occurrence" (GR12c) and "If the entry is
        // a group entry having subordinate entries with LINE clauses, report lines in successive occurrences
        // are positioned integer-3 lines vertically beneath the line they occupy in the preceding occurrence"
        // (GR12d). Anything else repeats horizontally.
        var axis = ReportRepetitionAxis.Horizontal;
        for (int k = self; k < subtreeEnd; k++)
            if (entries[k].reportGroupBody().reportGroupClause().Any(c => c.reportLineClause() is not null))
            {
                axis = ReportRepetitionAxis.Vertical;
                break;
            }
        // ⛔ SR25's FOUR LEGS ARE THE FOUR GR12 LEGS, AND TWO OF THEM ARE ABOUT THE ENTRY ITSELF — NOT ITS
        // SUBTREE. "The STEP phrase shall be specified if the entry: a) contains an absolute LINE clause, or
        // b) has an entry with an absolute LINE clause subordinate to it, or c) contains an absolute COLUMN
        // clause, or d) is subordinate to an entry with a LINE clause and has an entry with an absolute COLUMN
        // clause subordinate to it." a) ∪ b) IS "an absolute LINE clause anywhere in the subtree", so those two
        // collapse; c) and d) do NOT — c) asks about the entry's OWN clause and d) adds the GR12b qualifier
        // "being itself subordinate to an entry with a LINE clause". Reading c/d as one subtree scan REFUSED
        // `03 LINE PLUS 1 OCCURS 3 TIMES.` over a subordinate `05 COLUMN 1` — a vertically repeating entry
        // whose repetitions are spread by the LINE clause and whose column is the same in each, which is
        // exactly GR10c, and conforming source.
        if (step is null)
        {
            if (AbsoluteLineClauseIn(entries, self, subtreeEnd))
            {
                Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: the STEP phrase shall be specified when a "
                    + "repeating entry contains, or has subordinate to it, an absolute LINE clause "
                    + $"({StepRule} a), b)) — without it every repetition would print on the "
                    + "same line");
                return null;
            }
            if (AbsoluteColumnClauseIn(entries, self, self + 1)
                || (SubordinateToLineClause(entries, self) && AbsoluteColumnClauseIn(entries, self, subtreeEnd)))
            {
                Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: the STEP phrase shall be specified when a "
                    + "repeating entry contains an absolute COLUMN clause, or is subordinate to an entry with a "
                    + $"LINE clause and has one subordinate to it ({StepRule} c), d)) — without it "
                    + "every repetition would print in the same column");
                return null;
            }
        }
        // SR26 — "The value of integer-3 shall be sufficient to prevent the overlapping of any line (in the case
        // of vertical repetition) or column (in the case of horizontal repetition) of any two consecutive
        // repetitions of the associated report item." The rule names BOTH axes, so it is measured on the axis
        // this entry repeats on: horizontally the repeated item's printed width, vertically the number of lines
        // one occurrence occupies.
        if (step is { } sv)
        {
            int span = 0;
            string unit = axis == ReportRepetitionAxis.Vertical ? "lines" : "columns";
            if (axis == ReportRepetitionAxis.Vertical)
                span = ReportEntryLineSpan(entries, self, subtreeEnd);
            else
                for (int k = self; k < subtreeEnd; k++)
                    if (ReportEntryPictureWidth(entries[k], model) is { } w) span += w;
            if (span > 0 && sv < span)
                Edition.Error(DiagnosticCatalog.ReportOccursFormat3Rule, $"{where}: STEP {sv} is not sufficient to prevent the "
                    + $"overlapping of two consecutive repetitions — the repeated report item occupies {span} "
                    + unit + " (ISO §2023:13.18.38.3 SR26)");
        }

        // ⛔ data-name-1 IS A QUALIFIED-DATA-NAME, SCREENED. ISO §2023:13.18.38.3 SR2 (all formats):
        // "Data-name-1 and data-name-2 shall not be subscripted." The grammar's shared dataReference admits a
        // subscript, and the bare KeyReference capture used here DROPPED it in silence — `DEPENDING ON WS-TE (2)`
        // bound to the unsubscripted name and printed the wrong number of repetitions. ClauseDataName is the ONE
        // data-name-n capture the data-division OCCURS clause, the FD clauses and the file-control keys share.
        WrittenDataName? dn = null;
        IReadOnlyList<int> dSubscripts = [];
        Core.DataReferenceContext? dWritten = null;
        Editions.DiagnosticCursor dAt = default;
        if (depending is not null)
        {
            (dn, dSubscripts) = _d.ClauseDataNameSubscripted(depending, $"{where}: OCCURS DEPENDING ON", SubscriptedClauseOperand.OccursDependingOn,
                _d.OperandSubscriptRule("", "", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2014:13.18.38.2 SR2)", "\"Data-name-1 and data-name-2 shall not be subscripted\" (ISO §2023:13.18.38.3 SR2)"));
            dWritten = _d.RunTimeSubscripted(depending, SubscriptedClauseOperand.OccursDependingOn);
            using var _at = Edition.At(depending);
            dAt = Edition.Cursor;
        }
        return new ReportOccursSpec(min, max, dn, step)
        {
            Axis = axis, DependingAt = dAt, DependingWritten = dWritten,
            DependingOccurrence = dWritten is null ? ClauseOccurrence.Of(dSubscripts) : ClauseOccurrence.None,
        };
    }

    /// <summary>The STEP phrase's "shall be specified" rule at the edition in force.</summary>
    private string StepRule => Edition.Edition.CiteRuleFrom2002("§2002:13.16.36.2 SR22", "§2023:13.18.38.3 SR25", y2014: "§2014:13.18.38.2 SR25");

    /// <summary>The rule that a report OCCURS clause subordinate to another has no DEPENDING ON phrase, by edition: 2002's SR9 (and
    /// at COBOL-85, which has no report OCCURS, the edition gate reads 2002), 2014's §2014:13.18.38.2 SR10 and 2023's §2023:13.18.38.3 SR10 (kb/Work PB4950).</summary>
    private string ReportOccursDependingRule
    {
        get
        {
            const string y2002 = "§2002:13.16.36.2 SR9", y2014 = "§2014:13.18.38.2 SR10", from2023 = "§2023:13.18.38.3 SR10";
            return Edition.Edition.Cite(y2002, from2023, y2002, y2014);
        }
    }

    /// <summary>The display width of one report group entry's PICTURE, or null when it has none (a group entry).
    /// The §2023:13.18.38.3 SR26 overlap test measures the repeated item against integer-3.</summary>
    private int? ReportEntryPictureWidth(Core.ReportGroupEntryContext ge, ReportModel model)
    {
        foreach (var clause in ge.reportGroupBody().reportGroupClause())
            if (clause.pictureClause()?.PIC_STRING() is { } pic)
                // The SAME character-position count the print columns use (§2023:13.18.14.4 GR9), through the ONE rule.
                return PictureAnalyzer.Analyze(
                    _d.Symbols.Constants.UnitHasConstants ? _d.IntegerOperands.ExpandPicConstants(pic.Symbol, "", diagnose: false) : pic.GetText(),
                    Usage.Display, Edition,
                    $"RD '{model.DisplayName}' repeating entry", null, currencies: _d.State.Configuration.CurrencySigns,
                    decimalPointIsComma: _d.State.Configuration.DecimalPointIsComma) is { } p ? DataItem.DisplayTextWidthOf(p) : null;
        return null;
    }

    /// <summary>The number of report LINES one occurrence of a vertically repeating entry occupies — the span
    /// ISO §2023:13.18.38.3 SR26 measures ("sufficient to prevent the overlapping of any line (in the case of
    /// vertical repetition) … of any two consecutive repetitions"). All-relative lines span
    /// 1 + Σ integer-2 over every line but the first; all-absolute lines span max − min + 1. A MIXED entry
    /// returns 0 (not measurable at bind): §2023:13.18.35.3 SR6e already confines that shape to lines under
    /// different PRESENT WHEN clauses, whose overlap the standard leaves to GR3's EC-REPORT-LINE-OVERLAP.</summary>
    private int ReportEntryLineSpan(Core.ReportGroupEntryContext[] entries, int self, int subtreeEnd)
    {
        int relativeSpan = 1, absoluteLow = int.MaxValue, absoluteHigh = int.MinValue, lines = 0;
        bool anyRelative = false, anyAbsolute = false;
        for (int k = self; k < subtreeEnd; k++)
            foreach (var clause in entries[k].reportGroupBody().reportGroupClause())
            {
                if (clause.reportLineClause() is not { } lc) continue;
                foreach (var op in lc.reportLineOperand())
                {
                    if (op.integerOperand() is not { } lit) continue;
                    int v = _d.IntegerOperands.IntegerOperandValue(lit, "a report group description entry") ?? IntegerOperandConstants.RecoveredIntegerOperand;
                    if (op.reportRelativeSign() is not null)
                    {
                        anyRelative = true;
                        if (lines > 0) relativeSpan += v;
                    }
                    else
                    {
                        anyAbsolute = true;
                        absoluteLow = Math.Min(absoluteLow, v);
                        absoluteHigh = Math.Max(absoluteHigh, v);
                    }
                    lines++;
                }
            }
        if (anyRelative && anyAbsolute) return 0;
        if (anyAbsolute) return absoluteHigh - absoluteLow + 1;
        return anyRelative ? relativeSpan : 0;
    }

    /// <summary>
    /// This repetition's placements for one entry's COLUMN operands (ISO §2023:13.18.38.4 GR12 — "The STEP phrase, if
    /// specified, defines the vertical or horizontal interval between successive occurrences of the associated
    /// report item after the first occurrence … each successive occurrence is printed at a horizontal distance
    /// integer-3 columns to the right of the preceding occurrence").
    /// <para>The displacement Σ ordinal × integer-3 is ADDITIVE over the enclosing repeating entries, so an
    /// ABSOLUTE operand simply moves by it. A RELATIVE (PLUS) operand has no compile-time column at all, so its
    /// FIRST repetition seeds a compose-local anchor with the column it lands on and every later repetition
    /// places at anchor + displacement — the anchor is the item's base column, never mutated.</para>
    /// <para>With NO step phrase there is nothing to displace: GR12's closing sentence — "If no STEP phrase is
    /// specified, the vertical or horizontal interval between successive occurrences is defined by the relative
    /// LINE or COLUMN numbers, respectively, specified in the corresponding report section entries" — and the
    /// replayed relative operand reproduces exactly that against the horizontal counter.</para>
    /// </summary>
    private static IReadOnlyList<ReportColumnSpec> RepeatedPlacements(
        List<ReportColumnSpec> columns, Core.ReportGroupEntryContext anchorKey, ReportGroupBuild st)
    {
        int shift = st.Shift(ReportRepetitionAxis.Horizontal);
        // Nothing displaces horizontally — neither a STEP-less repetition (GR12's closing sentence) nor a
        // repetition whose integer-3 is a VERTICAL interval (GR12c/GR12d).
        if (shift == 0 && st.Repetitions.TrueForAll(
                r => r.Spec.Axis != ReportRepetitionAxis.Horizontal || r.Spec.Step is null))
            return columns;
        // A step anchor identifies ONE printable placement across the repetitions that displace it, so its key
        // holds the operand AND the ordinals of the enclosing repeating entries that do NOT displace (those
        // produce genuinely distinct items whose base columns the horizontal counter fixes independently).
        string undisplaced = st.Undisplaced(ReportRepetitionAxis.Horizontal);
        var placed = new List<ReportColumnSpec>(columns.Count);
        for (int op = 0; op < columns.Count; op++)
        {
            var spec = columns[op];
            if (spec.Kind == ReportColumnKindModel.Absolute) { placed.Add(spec with { Value = spec.Value + shift }); continue; }
            var key = (anchorKey, op, undisplaced);
            if (!st.Anchors.TryGetValue(key, out int anchor)) st.Anchors[key] = anchor = st.Anchors.Count + 1;
            placed.Add(shift == 0
                ? new ReportColumnSpec(ReportColumnKindModel.AnchorSeed, spec.Value, anchor)
                : new ReportColumnSpec(ReportColumnKindModel.AnchorStep, shift, anchor));
        }
        return placed;
    }

    /// <summary>
    /// ⛔ THE VERTICAL TWIN OF <see cref="RepeatedPlacements"/> — this repetition's placement for one LINE
    /// clause operand (ISO §2023:13.18.38.4 GR12c/GR12d: "If the entry contains a LINE clause, each successive
    /// occurrence is positioned integer-3 lines vertically beneath the preceding occurrence" / "If the entry is
    /// a group entry having subordinate entries with LINE clauses, report lines in successive occurrences are
    /// positioned integer-3 lines vertically beneath the line they occupy in the preceding occurrence").
    /// <para>The displacement Σ ordinal × integer-3 is additive over the enclosing VERTICALLY repeating entries,
    /// so an ABSOLUTE line simply moves by it and stays a compile-time constant. A RELATIVE line has no
    /// compile-time page line at all, so its FIRST occurrence seeds an engine-held anchor with the line it lands
    /// on and every later occurrence places at anchor + displacement — the anchor is that line's base position,
    /// never mutated, because GR12d measures from the PRECEDING OCCURRENCE'S line while LINE-COUNTER holds the
    /// last line PRINTED (§2023:13.18.35.4 GR1), and the lines between them belong to other occurrences.</para>
    /// <para>With NO step phrase there is nothing to displace: GR12's closing sentence — "If no STEP phrase is
    /// specified, the vertical or horizontal interval between successive occurrences is defined by the relative
    /// LINE or COLUMN numbers … specified in the corresponding report section entries" — and the replayed
    /// relative line reproduces exactly that against LINE-COUNTER. That is also the whole of a multiple LINE
    /// clause's §2023:13.18.35.4 GR9 equivalence, whose "unequal vertical intervals" are its several operands.</para>
    /// </summary>
    /// <para>THE NEXT PAGE PHRASE (ISO §2023:13.18.35.2 Format 1) is a FLAG on the group's first line,
    /// never a kind: <c>integer-1 ON NEXT PAGE</c> is an absolute line and the bare <c>ON NEXT PAGE</c> operand a
    /// relative one, so every placement rule below and in the engine stays the phrase-less rule, and the phrase
    /// adds exactly what §2023:13.18.35.4 GR4a ("no page fit test takes place and the page fit is declared
    /// unsuccessful") and GR5a ("the first line is printed beginning on a new page" — a report footing) say.
    /// <paramref name="groupFirstLine"/> is true only for the group's first report line — the only one SR7 lets
    /// carry the phrase — so a later occurrence of a repeated clause places as its phrase-less twin.</para>
    /// <para>⚠ DETERMINATION (docs/CONFORMANCE.md, the LINE NEXT PAGE block): the bare operand writes no
    /// integer. §2023:13.18.35.4 GR4c's "relative … without the NEXT PAGE phrase" names it a relative clause, and its
    /// integer-2 is never read where the phrase applies — GR5b3 places the first body group on a page at the
    /// FIRST DETAIL integer whatever integer-2 says, and a report footing on a page by itself starts at its
    /// §2023:13.18.57.4 GR7f upper limit, the HEADING integer. The only place an integer-2 IS read is a LATER
    /// occurrence of a repeated bare clause, which advances one line (<see cref="BareNextPageInterval"/>).</para>
    private ReportLineModel RepeatedLine(
        Core.ReportLineOperandContext op, int operand, bool groupFirstLine, Core.ReportGroupEntryContext anchorKey,
        ReportGroupBuild st)
    {
        bool nextPage = groupFirstLine && op.NEXT() is not null;
        bool relative = op.reportRelativeSign() is not null || op.integerOperand() is null;
        int value = op.integerOperand() is { } lit ? _d.IntegerOperands.IntegerOperandValue(lit, "a report group description entry") ?? IntegerOperandConstants.RecoveredIntegerOperand : BareNextPageInterval;
        int shift = st.Shift(ReportRepetitionAxis.Vertical);
        bool anchored = st.Repetitions.Exists(
            r => r.Spec.Axis == ReportRepetitionAxis.Vertical && r.Spec.Step is not null);
        if (!relative)
            return new ReportLineModel(ReportLineKindModel.Absolute, value + shift) { NextPage = nextPage };
        if (!anchored)
        {
            st.VerticalCursor += value;      // GR4c: "incremented by integer-2 for each subsequent LINE clause"
            return new ReportLineModel(ReportLineKindModel.Relative, value) { NextPage = nextPage };
        }
        var key = (anchorKey, operand, st.Undisplaced(ReportRepetitionAxis.Vertical));
        if (!st.LineAnchors.TryGetValue(key, out int anchor)) st.LineAnchors[key] = anchor = st.LineAnchors.Count + 1;
        if (shift == 0)
        {
            st.AnchorOffset[anchor] = st.VerticalCursor += value;
            return new ReportLineModel(ReportLineKindModel.Relative, value) { Anchor = anchor, NextPage = nextPage };
        }
        // The GR4c contribution is this line's expected offset minus the cursor, so Σ over the group is exactly
        // "the expected position of the last line of the report group" however the repetitions interleave.
        int expected = st.AnchorOffset.GetValueOrDefault(anchor) + shift;
        int interval = Math.Max(0, expected - st.VerticalCursor);
        st.VerticalCursor = Math.Max(st.VerticalCursor, expected);
        return new ReportLineModel(ReportLineKindModel.Step, shift)
        {
            Anchor = anchor,
            RelativeBase = value,
            TrialInterval = interval,
        };
    }

    /// <summary>The integer-2 a LATER occurrence of a repeated bare <c>ON NEXT PAGE</c> operand places by — the
    /// next line (see the determination on <see cref="RepeatedLine"/>). The first occurrence never reads it.</summary>
    private const int BareNextPageInterval = 1;

    /// <summary>Map a TYPE clause (ISO §2023:13.18.57 Format 2 + the SR9 abbreviations) onto the group model,
    /// capturing the CH/CF control operand.</summary>
    private void BindGroupType(Core.ReportGroupTypeContext t, ReportGroupModel group, ReportModel model)
    {
        group.Kind = GroupKindOf(t);

        if (group.Kind is ReportGroupKindModel.ControlHeading or ReportGroupKindModel.ControlFooting)
        {
            if (t.reportControlName() is { } name)
            {
                if (name.FINAL() is not null) group.ControlFinal = true;
                else if (name.dataReference() is { } dref)
                    group.ControlOperand = _controls.ControlOperandRef(dref, DiagnosticCatalog.ReportControlTypeOperand,
                        $"RD '{model.DisplayName}': TYPE {(group.Kind == ReportGroupKindModel.ControlHeading ? "CH" : "CF")} operand",
                        new("§1985:XIII.3.20.3 SR4", "§2023:13.18.57.3 SR10", "§2002:13.16.55.2 SR10", "§2014:13.18.57.2 SR10"));
            }
            // Omitted operand: legal only with a one-operand CONTROL clause (§2023:13.18.57.3 SR11) — resolved later.
            // §2023:13.18.57.2: the OR PAGE phrase belongs to the control HEADING (the grammar writes it nowhere else).
            group.OrPage = t.OR() is not null;
        }
        // PH/PF and the OR PAGE phrase require a PAGE clause that defines the page limit (§2023:13.18.57.3 SR12).
        if ((group.Kind is ReportGroupKindModel.PageHeading or ReportGroupKindModel.PageFooting || group.OrPage)
            && !model.Paged)
            Edition.Error(DiagnosticCatalog.ReportPageTypeRequiresPage, $"RD '{model.DisplayName}': "
                + (group.OrPage ? "the OR PAGE phrase of TYPE CONTROL HEADING" : $"TYPE {ReportGroupRules.ReportGroupTypeWords(group.Kind)}")
                + " requires a PAGE clause that defines the page limit (" + Edition.Edition.CiteRule(
                    group.OrPage
                        ? "§1985:XIII.3.20.3 SR3 asks a PAGE clause for a page heading or page footing, and COBOL-85 has no OR PAGE phrase"
                        : "§1985:XIII.3.20.3 SR3",
                    "§2023:13.18.57.3 SR12",
                            y2002: "§2002:13.16.55.2 SR12",
                            y2014: "§2014:13.18.57.2 SR12") + ")");
    }

    /// <summary>The UNPRINTABLE item an elementary entry with a PICTURE and no COLUMN clause describes (ISO §2023:13.18.53.4 GR3,
    /// "defines an unprintable item"): what its data-name names (<see cref="ReportModel.ItemOf"/>) and the category
    /// §2023:13.18.54.3 SR4's "numeric data item" asks of data-name-1 when no printable item was analysed for it. The analysis is the printable item's own, so an entry's PICTURE is judged by one analyzer; it is run ONLY for
    /// the unprintable entry, whose printable twin does not exist, so no diagnostic is raised twice. The item is composed into
    /// no line and emitted nowhere: it is a description, with no uid and no native name.</summary>
    private DataItem UnprintableItem(Core.ReportGroupEntryContext ge, int level, string? entryName, string picText, string? usageText,
        SignSpec? ownSign, List<EditingPhraseSpec>? editing, LocaleEditSpec? locale, string where)
    {
        var usage = PictureAnalyzer.ParseUsage(usageText, Edition, where);
        var pic = PictureAnalyzer.Analyze(picText, usage, Edition, where, ownSign, currencies: _d.State.Configuration.CurrencySigns,
            editing: editing, localeFormat2: locale, decimalPointIsComma: _d.State.Configuration.DecimalPointIsComma);
        Screens.ScreenReportEntryPicture(ge, pic, picText, where, summed: false);
        return new DataItem
        {
            Level = level, DeclaredAt = Edition.Cursor, CobolName = entryName, ClrName = "", Pic = pic, PictureText = picText,
            OwnSign = ownSign,
        };
    }
}
