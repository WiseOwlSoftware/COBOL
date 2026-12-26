// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.ReportSection;

using static WiseOwl.Cobol.Compiler.Binding.ReportSection.ReportGroupRules;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE RULES OVER THE WRITTEN REPORT GROUP ENTRIES (DESIGN-architecture-review.md §8.3 (12), step 6): each is asked once per written entry over
/// one run between constant entries (<see cref="ReportEntryRuns"/>, the one cut), so the replay of a repeating entry (§2023:13.18.38.4 GR10) never
/// multiplies them; and the two per-item screens the entry walk asks, <see cref="ScreenReportUsage"/> (§2023:13.18.60.3 SR7) and
/// <see cref="ScreenReportEntryPicture"/>. The report section's binder holds it as <c>Screens</c>.
/// </summary>
internal sealed class ReportEntryScreens(DataBinder host, ReportScope scope) : ReportSectionPart(host, scope)
{
    /// <summary>⛔ THE REPORT SECTION'S ENTRIES FOR ONE RD, CUT INTO RUNS AT ITS CONSTANT ENTRIES — the one place the
    /// cut is made, for the flat screens and for <see cref="BindReportSectionEntries"/> alike. ISO §2023:13.8.2 prints the
    /// entries after a report description entry as <c>{ constant-entry | report-group-description-entry } …</c>, and a
    /// constant is a level-01 entry (§2023:13.10.2), so it ends the report group before it. Each run is the index range
    /// [Start, End) of <see cref="LevelNumberCst.ReportGroupEntries"/> and the constant entry that ends it (null for the last run).
    /// Before the cut the screens read across a constant: `03 LINE PLUS 1. 01 K CONSTANT AS 3. 05 LINE PLUS 1.` drew a
    /// spurious §2023:13.18.35.3 SR4 diagnostic, as if the second LINE entry were subordinate to the first.</summary>
    internal static List<(int Start, int End, Core.ConstantEntryContext? Constant)> ReportEntryRuns(
        Core.ReportDescriptionEntryContext rd)
    {
        var runs = new List<(int Start, int End, Core.ConstantEntryContext? Constant)>();
        int start = 0, seen = 0;
        foreach (var child in rd.children)
        {
            if (child is Core.ReportGroupEntryContext group) { if (group.IsReportGroupEntry()) seen++; continue; }
            if (child is not Core.ConstantEntryContext constant) continue;
            runs.Add((start, seen, constant));
            start = seen;
        }
        runs.Add((start, seen, null));
        return runs;
    }

    /// <summary>ISO §2023:8.5.1.3.2's equal-sibling rule for report group description entries: "All
    /// items that are immediately subordinate to a given group item shall be described using numerically equal
    /// level-numbers greater than the level-number used to describe that group item." §2023:13.18.33.1 gives level-numbers
    /// 1 through 49 one meaning in a data description entry and a report group description entry, so the rule the
    /// data arm asks in <see cref="DataEntryBinder.BindEntries"/> is asked here too, through the same
    /// <see cref="EntryLevelRules.ScreenImmediateMemberLevel"/>. Screened ONCE per WRITTEN entry over one run of the flat entry array
    /// (the <see cref="ScreenReportLineNesting"/> shape): a §2023:13.18.38 Format 3 subtree replay in
    /// <c>BindReportEntry</c> would report it once per repetition. A first entry that is not
    /// level 1 is <see cref="DiagnosticCatalog.ReportGroupBefore01"/>'s, reported by the walk. An entry whose
    /// level-number is outside 1 through 49 is not in the run (<see cref="LevelNumberCst.ReportGroupEntries"/>).</summary>
    internal void ScreenReportLevelNumbers(Core.ReportGroupEntryContext[] run, ReportModel model)
    {
        var open = new List<(int Level, string Name, int? MemberLevel)>();
        foreach (var ge in run)
        {
            if (ge.levelNumber().Value() is not { } level) continue;
            while (open.Count > 0 && open[^1].Level >= level) open.RemoveAt(open.Count - 1);
            string name = ge.dataName().NameOrNull() ?? "FILLER";
            if (open.Count > 0)
            {
                var group = open[^1];
                if (group.MemberLevel is null) open[^1] = group with { MemberLevel = level };
                using var _ = Edition.At(ge);
                _d.EntryLevels.ScreenImmediateMemberLevel(group.MemberLevel, level, $"RD '{model.DisplayName}' entry '{name}'",
                    $"the report group entry '{group.Name}'");
            }
            open.Add((level, name, null));
        }
    }

    /// <summary>⛔ THE VARYING CLAUSE'S SYNTAX RULES, asked ONCE per WRITTEN entry over the flat entry array — the <see cref="ScreenReportLineNesting"/> shape, so a §2023:13.18.38 subtree replay cannot multiply them.
    /// <list type="bullet">
    /// <item>§2023:13.18.64.3 SR1 — "The entry containing the VARYING clause shall also contain an OCCURS clause or, if the
    /// VARYING clause appears in a report group description entry, a multiple LINE or multiple COLUMN clause."</item>
    /// <item>SR2 — "Data-name-1 shall not be defined elsewhere in the source element, except as data-name-1 in another
    /// VARYING clause of an entry not subordinate to the subject of the current entry." Three arms: a name given twice
    /// in ONE entry; a name an ENCLOSING entry's VARYING clause already defines (that entry is not "not subordinate": the
    /// current entry is subordinate to it); and a name defined by anything else — a data item, or a report section
    /// entry or sum counter (the latter arm asked once the source element is complete, in <c>ResolveReports</c>, from
    /// <see cref="ReportModel.VaryingNames"/>). A reuse in a sibling or unrelated entry is legal and "refers to a
    /// completely independent data item".</item>
    /// <item>SR3 — "Data-name-1 shall not be referenced in arithmetic-expression-1 of the same VARYING clause, but may
    /// be referenced in arithmetic-expression-2 of the same VARYING clause or in arithmetic-expression-1 or
    /// arithmetic-expression-2 of a VARYING clause in a subordinate entry." Only the first half is a prohibition: a
    /// FROM naming a counter the same entry defines.</item>
    /// </list></summary>
    internal void ScreenReportVaryingClauses(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        var counters = _d.Symbols.Reports.VaryingCountersOf(model);
        foreach (var ge in entries)
        {
            int level = ge.levelNumber().Value() ?? 0;
            counters.BeginEntry(level);
            var specs = ge.reportGroupBody().reportGroupClause().Select(c => c.reportVaryingClause()).OfType<Core.ReportVaryingClauseContext>()
                .SelectMany(vc => vc.reportVaryingSpec()).ToList();
            if (specs.Count == 0) continue;
            using var _ = Edition.At(ge);
            string where = $"RD '{model.DisplayName}' entry '{ge.dataName().NameOrNull() ?? "FILLER"}'";
            bool repeating = ge.reportGroupBody().reportGroupClause().Any(c => c.occursClause() is not null
                || (c.reportLineClause()?.reportLineOperand().Length ?? 0) > 1
                || (c.reportColumnClause()?.reportColumnOperand().Length ?? 0) > 1);
            if (!repeating)
                Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"{where}: a VARYING clause requires the entry to also "
                    + $"contain an OCCURS clause or a multiple LINE or multiple COLUMN clause ({VaryingRule(1)})");
            foreach (var spec in specs)
            {
                string name = spec.cobolWord().GetText();
                using (Edition.At(spec.cobolWord())) _d.Words.DeclareUserWord(name, UserWordKind.DataName);   // §2023:8.3.2.2
                var declared = counters.Declare(spec.cobolWord());
                if (declared == VaryingCounterDeclaration.TwiceInEntry)
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"{where} VARYING '{name}': the counter is defined twice in "
                        + "this entry; data-name-1 shall not be defined elsewhere in the source element, except as "
                        + "data-name-1 in another VARYING clause of an entry not subordinate to the subject of the "
                        + $"current entry ({VaryingRule(2)})");
                else if (declared == VaryingCounterDeclaration.DeclaredAbove)
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"{where} VARYING '{name}': an entry above this one already "
                        + "defines the counter in its VARYING clause; a reuse of the name is permitted only in an entry "
                        + $"not subordinate to the subject of the current entry ({VaryingRule(2)})");
            }
            foreach (var spec in specs)
                if (spec.FROM() is not null && counters.OwnCounterWhere(n => HasWord(spec.arithmeticExpression(0), n)) is { } hit)
                    Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"{where} VARYING '{spec.cobolWord().GetText()}': the "
                        + $"counter '{hit}' shall not be referenced in arithmetic-expression-1 of the same VARYING clause "
                        + $"({VaryingRule(3)})");
            counters.EndEntry(level);
        }
    }

    /// <summary>⛔ ISO §2023:13.8.4 — "An RD entry shall be followed by one or more report group description entries".
    /// §2023:13.8.2 prints the entries after a report description entry as the brace group
    /// <c>{ constant-entry | report-group-description-entry } …</c>, and §2023:13.8.4 narrows the one-or-more to the
    /// report group kind: constant entries alone describe no report. The grammar admits the list empty (a
    /// bind-time rule, like the sort-merge twin's COBOL1837, so the diagnostic names the rule rather than a
    /// parse position).</summary>
    internal void ScreenReportDescriptionHasGroup(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        if (entries.Length > 0) return;
        Edition.Error(DiagnosticCatalog.ReportDescriptionWithoutGroup, $"RD '{model.DisplayName}' is followed by no report "
            + "group description entry ("
            + Edition.Edition.CiteRule("§1985:XIII.3.4: the description of each report \"must begin with a report description entry (RD entry) and be followed by one or more report group description entries\")",
                "§2023:13.8.4: an RD entry shall be followed by one or more report group description entries)",
                y2002: "§2002:13.7.3: an RD entry shall be followed by one or more report group description entries)",
                y2014: "§2014:13.8.3: an RD entry shall be followed by one or more report group description entries)"));
    }

    /// <summary>⛔ THE LINE CLAUSE'S OPERAND RULES (ISO §2023:13.18.35.3 SR3, SR5, SR7, SR8),
    /// screened ONCE per WRITTEN clause over the flat entry array — the <see cref="ScreenReportLineNesting"/>
    /// shape, so a §2023:13.18.38 Format 3 subtree replay cannot report one clause once per repetition. They read the
    /// RD's page model (bound before the groups — <c>BindReportDescriptionClauses</c>) and the group's TYPE, which
    /// the level 1 entry carries (<see cref="GroupKindOf"/>, the one TYPE reader).
    /// <list type="bullet">
    /// <item>SR3 — "Neither integer-1 nor integer-2 shall exceed the page limit, or 9999 if the report is not
    /// divided into pages." The NEXT GROUP clause's SR1 is the same sentence and reads the same two limits.</item>
    /// <item>SR5 — "If the report is not divided into pages, all its LINE clauses shall be relative." ⚠ The bare
    /// <c>ON NEXT PAGE</c> operand is not the relative FORM (<c>{PLUS|+} integer-2</c>, SR3's "Integer-2 specifies
    /// a relative line number"), exactly as §2023:13.18.37.3 SR3 — "only the relative form of the clause may be
    /// specified" — excludes NEXT GROUP NEXT PAGE from an unpaged report; a report of one page of indefinite
    /// length (§2023:13.18.39.4 GR2a) has no next page to begin (docs/CONFORMANCE.md, the LINE NEXT PAGE block).</item>
    /// <item>SR7 — "Within a given report group description, a NEXT PAGE phrase, if present, shall be specified
    /// only in the first LINE clause." (A multiple LINE clause's later operands are SR10a's, in
    /// <see cref="MultipleLineOperands"/>, and are not reported twice.)</item>
    /// <item>SR8 — "The NEXT PAGE phrase may appear only in the description of a body group or a report
    /// footing."</item>
    /// </list></summary>
    internal void ScreenReportLineClauses(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        var kind = ReportGroupKindModel.Detail;
        bool firstLineClause = true, orPageHeading = false;
        foreach (var ge in entries)
        {
            if (ge.levelNumber().Value() is { } level && level == 1)
            {
                kind = WrittenGroupKind(ge);
                orPageHeading = kind == ReportGroupKindModel.ControlHeading && WrittenGroupType(ge)?.OR() is not null;
                firstLineClause = true;
            }
            foreach (var clause in ge.reportGroupBody().reportGroupClause())
            {
                if (clause.reportLineClause() is not { } lc) continue;
                using var _ = Edition.At(lc);
                void Violation(string rule) =>
                    Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': {rule}");
                var ops = lc.reportLineOperand();
                for (int k = 0; k < ops.Length; k++)
                {
                    var op = ops[k];
                    bool absolute = op.integerOperand() is not null && op.reportRelativeSign() is null;
                    if (op.integerOperand() is { } lit)
                    {
                        int value = _d.IntegerOperands.IntegerOperandValue(lit, $"RD '{model.DisplayName}' entry") ?? IntegerOperandConstants.RecoveredIntegerOperand;
                        if (value > model.VerticalLimit)
                            Violation($"{(absolute ? "integer-1" : "integer-2")} {WrittenSource.Of(lit)} exceeds {model.VerticalLimitWords}"
                                + "; neither integer-1 nor integer-2 shall exceed the page limit, or 9999 if the report "
                                + $"is not divided into pages ({Edition.Edition.CiteRule("§1985:XIII.3.15.3 SR1", "§2023:13.18.35.3 SR3", y2002: "§2002:13.16.33.2 SR3", y2014: "§2014:13.18.35.2 SR3")})");
                        else if (ExceedsThreeSignificantDigits85(value))
                            Violation($"{(absolute ? "integer-1" : "integer-2")} {WrittenSource.Of(lit)} has more than three significant "
                                + "digits; integer-1 and integer-2 must not exceed three significant digits in length "
                                + "(§1985:XIII.3.15.3 SR1)");
                    }
                    if (!model.Paged && (absolute || op.NEXT() is not null))
                        Violation($"the report is not divided into pages, so all its LINE clauses shall be relative — "
                            + (absolute ? $"LINE {WrittenSource.Of(op.integerOperand()!)}{(op.NEXT() is not null ? " ON NEXT PAGE" : "")} is absolute"
                                        : "the ON NEXT PAGE operand is not the relative form {PLUS|+} integer-2")
                            + $" ({Edition.Edition.CiteRuleByChain("§2023:13.18.35.3 SR5", y2002: "§2002:13.16.33.2 SR5", y2014: "§2014:13.18.35.2 SR5")})");
                    // SR9 — "If the current report group is a control heading with the OR PAGE phrase, all the LINE
                    // clauses in the report group description shall be relative." A bare NEXT PAGE operand is no
                    // relative form either, exactly as SR5 reads it.
                    if (orPageHeading && (absolute || op.NEXT() is not null))
                        Violation("a control heading with the OR PAGE phrase shall have only relative LINE clauses — "
                            + (absolute ? $"LINE {WrittenSource.Of(op.integerOperand()!)}{(op.NEXT() is not null ? " ON NEXT PAGE" : "")} is absolute"
                                        : "the ON NEXT PAGE operand is not the relative form {PLUS|+} integer-2")
                            + " (ISO §2023:13.18.35.3 SR9" + NotInCobol85("the OR PAGE phrase") + ")");
                    // §1985:XIII.3.15.3 SR9 — "The first LINE NUMBER clause specified within a PAGE FOOTING report group must be
                    // an absolute LINE NUMBER clause." COBOL-2002 and later place a relative first line of a page footing from
                    // the FOOTING integer instead (§2023:13.18.35.4 GR5b.4).
                    if (k == 0 && firstLineClause && !absolute && kind == ReportGroupKindModel.PageFooting && !DialectBehaviors.IsActive(DialectBehavior.PageFootingFirstLineAbsolute, Edition.DialectLevel))
                        Violation("the first LINE clause of a page footing report group is relative"
                            + (op.NEXT() is not null ? " (ON NEXT PAGE without an integer-1)" : $" (LINE PLUS {WrittenSource.Of(op.integerOperand(), "")})")
                            + "; the first LINE NUMBER clause specified within a PAGE FOOTING report group must be an absolute "
                            + "LINE NUMBER clause (§1985:XIII.3.15.3 SR9)");
                    if (op.NEXT() is null) continue;
                    if (k == 0 && !firstLineClause)
                        Violation("a NEXT PAGE phrase, if present, shall be specified only in the first LINE clause of "
                            + $"the report group description ({Edition.Edition.CiteRuleByChain("§2023:13.18.35.3 SR7", y2002: "§2002:13.16.33.2 SR7", y2014: "§2014:13.18.35.2 SR7")})");
                    if (kind is not (ReportGroupKindModel.ControlHeading or ReportGroupKindModel.Detail
                        or ReportGroupKindModel.ControlFooting or ReportGroupKindModel.ReportFooting))
                        Violation($"the NEXT PAGE phrase may appear only in the description of a body group or a report "
                            + $"footing, not a {ReportGroupTypeWords(kind)} ({Edition.Edition.CiteRuleByChain("§2023:13.18.35.3 SR8", y2002: "§2002:13.16.33.2 SR8", y2014: "§2014:13.18.35.2 SR8")})");
                }
                firstLineClause = false;
            }
        }
    }

    /// <summary>⛔ THE MULTIPLE COLUMN CLAUSE'S RULES (ISO §2023:13.18.14.3 SR10), screened ONCE per WRITTEN
    /// clause over the flat entry array — the <see cref="ScreenReportLineClauses"/> shape, and the COLUMN arm of the
    /// two-arm rule whose LINE arm (§2023:13.18.35.3 SR10 c)/d)) <see cref="MultipleLineOperands"/> already screens. "If more
    /// than one integer-1 or integer-2 operand is specified the clause is referred to as a multiple COLUMN clause and
    /// the following additional rules apply: a) No OCCURS clause shall be specified in the same entry. b) All the
    /// occurrences of integer-1 shall be in increasing order of magnitude." Neither has a PRESENT WHEN excuse.</summary>
    internal void ScreenReportColumnClauses(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        foreach (var ge in entries)
            foreach (var clause in ge.reportGroupBody().reportGroupClause())
            {
                if (clause.reportColumnClause() is not { } cc || cc.reportColumnOperand().Length <= 1) continue;
                using var _ = Edition.At(cc);
                string where = $"RD '{model.DisplayName}' entry '{ge.dataName().NameOrNull() ?? "FILLER"}'";
                if (ge.reportGroupBody().reportGroupClause().Any(c => c.occursClause() is not null))
                    Edition.Error(DiagnosticCatalog.ReportColumnClauseRule, $"{where}: a multiple COLUMN clause and an OCCURS "
                        + "clause may not both be present in the same report group description entry (ISO §2023:13.18.14.3 SR10 a)"
                        + NotInCobol85("a multiple COLUMN clause") + ")");
                int? last = null;
                foreach (var op in cc.reportColumnOperand())
                {
                    if (op.reportRelativeSign() is not null || op.integerOperand() is not { } lit) continue;
                    if (_d.IntegerOperands.IntegerOperandValue(lit, where) is not { } v) continue;
                    if (last is { } previous && v <= previous)
                        Edition.Error(DiagnosticCatalog.ReportColumnClauseRule, $"{where}: in a multiple COLUMN clause all the "
                            + $"occurrences of integer-1 shall be in increasing order of magnitude — {v} follows {previous} "
                            + "(ISO §2023:13.18.14.3 SR10 b)" + NotInCobol85("a multiple COLUMN clause") + ")");
                    last = v;
                }
            }
    }

    /// <summary>ISO §2023:13.18.35.3 SR4 — "Within a given report group description entry, an entry that contains a
    /// LINE clause shall not have a subordinate entry that also contains a LINE clause." Screened over the FLAT
    /// entry array once per RD, before the walk, so a subtree REPLAY (§2023:13.18.38.4 GR10) cannot report the same
    /// violation once per repetition. The rule is what makes the §2023:13.18.38.4 GR10c/GR10d split exhaustive: a
    /// vertically repeating entry either carries the LINE clause itself or has them below it, never both.</summary>
    internal void ScreenReportLineNesting(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        for (int i = 0; i < entries.Length; i++)
        {
            if (!entries[i].reportGroupBody().reportGroupClause().Any(c => c.reportLineClause() is not null)) continue;
            if (entries[i].levelNumber().Value() is not { } level) continue;
            for (int k = i + 1; k < entries.Length; k++)
            {
                if (entries[k].levelNumber().Value() is not { } sub || sub <= level) break;
                if (!entries[k].reportGroupBody().reportGroupClause().Any(c => c.reportLineClause() is not null)) continue;
                using var _ = Edition.At(entries[k]);
                Edition.Error(DiagnosticCatalog.ReportLineClauseRule, $"RD '{model.DisplayName}': an entry that contains a LINE "
                    + $"clause shall not have a subordinate entry that also contains a LINE clause ({Edition.Edition.CiteRuleByChain("§2023:13.18.35.3 SR4", y2002: "§2002:13.16.33.2 SR4", y2014: "§2014:13.18.35.2 SR4")})");
                break;
            }
        }
    }

    /// <summary>⛔ THE §2023:13.15.3 CLAUSE-PRESENCE RULES, screened ONCE per WRITTEN entry over the flat entry array
    /// — the <see cref="ScreenReportLineNesting"/> shape, and for the same reason: they are
    /// properties of the entry as written, and the §2023:13.18.38 Format 3 subtree replay binds OCCURRENCES of it, so a
    /// screen inside <c>BindReportEntry</c> would report once per repetition.
    /// <list type="bullet">
    /// <item>SR10 — "Every elementary entry with a COLUMN clause shall also contain either a SOURCE, VALUE or SUM
    /// clause." It had NO site, and the binder FABRICATED the missing operand: a figurative SPACE sender stood in
    /// for the clause the programmer never wrote, so <c>03 COLUMN 1 PIC 999.</c> printed <c>000</c> (and at one
    /// point aborted the run unit), while the PICTURE-less <c>03 COLUMN 1.</c> was refused only by accident, under
    /// the SR12 PICTURE rule. The fabrication is deleted; this screen is what makes that sound.</item>
    /// <item>SR11 — "The PICTURE, COLUMN, SOURCE, VALUE, SUM, and GROUP INDICATE clauses may be written only in
    /// an elementary entry." A group entry's PICTURE and VALUE were silently discarded.</item>
    /// <item>SR13 — "A COLUMN clause shall be specified in each elementary entry that has a VALUE clause." A
    /// column-less VALUE entry printed nothing, in silence.</item>
    /// <item>SR15 — "If BLANK WHEN ZERO or JUSTIFIED is specified, a COLUMN clause shall also be specified."</item>
    /// <item>§2023:13.18.28.3 SR1 — "The GROUP INDICATE clause may be specified only within a detail report group
    /// description, in an elementary entry that also contains a COLUMN clause and a SOURCE or VALUE clause." Its
    /// elementary half is SR11 above; the detail-group, COLUMN and SOURCE-or-VALUE halves had NO site, so the
    /// clause in a control heading, or on an entry that prints nothing, compiled in silence.
    /// The group's TYPE is read from its level-01 entry, which precedes every subordinate entry.</item>
    /// <item>SR5 — "The TYPE clause may be specified only in a level 1 entry and shall be specified in every level 1
    /// entry."</item>
    /// <item>SR9 — "Every elementary entry with a COLUMN clause but no LINE clause shall be subordinate to an entry
    /// with a LINE clause", read off the level hierarchy (<see cref="SubordinateToLineClause"/>), not off the line the
    /// build has open.</item>
    /// <item>SR12 — a PICTURE clause in every elementary entry that has a SOURCE or SUM clause, printable or not.</item>
    /// </list>
    /// SR8 is <see cref="ScreenReportLineNesting"/> (its §2023:13.18.35.3 SR4 twin); the VALUE-implied picture of §2023:13.15.3
    /// SR14 is the binder's PICTURE arm, which needs the analysed picture.
    /// An entry is ELEMENTARY when the entry after it is not subordinate to it (§2023:13.15.4 GR1: "The report group is
    /// defined by this entry and all its subordinate entries").</summary>
    internal void ScreenReportEntryClausePresence(Core.ReportGroupEntryContext[] entries, ReportModel model)
    {
        var groupKind = ReportGroupKindModel.Detail;
        for (int i = 0; i < entries.Length; i++)
        {
            var ge = entries[i];
            int level = ge.levelNumber().Value() ?? 0;
            if (level == 1) groupKind = WrittenGroupKind(ge);
            bool elementary = !IsReportGroupEntry(entries, i);
            bool column = false, source = false, value = false, sum = false, picture = false, groupIndicate = false,
                justifiedOrBwz = false, type = false, line = false, usage = false, sign = false;
            foreach (var c in ge.reportGroupBody().reportGroupClause())
            {
                usage |= c.usageClause() is not null;
                sign |= c.signClause() is not null;
                type |= c.reportTypeClause() is not null;
                line |= c.reportLineClause() is not null;
                column |= c.reportColumnClause() is not null;
                source |= c.reportSourceClause() is not null;
                value |= c.valueClause() is not null;
                sum |= c.reportSumClause() is not null;
                picture |= c.pictureClause() is not null;
                groupIndicate |= c.reportGroupIndicateClause() is not null;
                justifiedOrBwz |= c.justifiedClause() is not null || c.blankWhenZeroClause() is not null;
            }
            string where = $"RD '{model.DisplayName}' entry '{ge.dataName().NameOrNull() ?? "FILLER"}'";
            using var _ = Edition.At(ge);
            // The clauses §1985:XIII.3.9.3 SR11 Table 1 tabulates, as the entry writes them.
            var written = ReportEntryClause.None;
            if (picture) written |= ReportEntryClause.Picture;
            if (column) written |= ReportEntryClause.Column;
            if (source) written |= ReportEntryClause.Source;
            if (sum) written |= ReportEntryClause.Sum;
            if (value) written |= ReportEntryClause.Value;
            if (groupIndicate) written |= ReportEntryClause.GroupIndicate;
            if (usage) written |= ReportEntryClause.Usage;
            if (sign) written |= ReportEntryClause.Sign;
            if (line) written |= ReportEntryClause.Line;
            foreach (var c in ge.reportGroupBody().reportGroupClause())
            {
                if (c.justifiedClause() is not null) written |= ReportEntryClause.Justified;
                if (c.blankWhenZeroClause() is not null) written |= ReportEntryClause.BlankWhenZero;
            }
            // SR5 — "The TYPE clause may be specified only in a level 1 entry and shall be specified in every level 1
            // entry." Both halves are properties of the WRITTEN entry. A TYPE clause below level 1 and a TYPE-less level 1
            // entry are each refused below.
            if (level == 1 && !type)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a level 1 entry with no TYPE clause; "
                    + $"the TYPE clause shall be specified in every level 1 entry ({Edition.Edition.CiteRule("§1985:XIII.3.9.2 Format 1", "§2023:13.15.3 SR5", y2002: "§2002:13.13.2 SR5", y2014: "§2014:13.15.2 SR5")})");
            else if (level != 1 && type)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} writes a TYPE clause at level {level}; "
                    + $"the TYPE clause may be specified only in a level 1 entry ({Edition.Edition.CiteRule("§1985:XIII.3.9.2", "§2023:13.15.3 SR5", y2002: "§2002:13.13.2 SR5", y2014: "§2014:13.15.2 SR5")})");
            // SR9 — "Every elementary entry with a COLUMN clause but no LINE clause shall be subordinate to an entry
            // with a LINE clause" (and §2023:13.18.14.3 SR3, the same rule from the COLUMN clause's side). It is a rule
            // about the entry's ANCESTRY, so it reads the level hierarchy — never the line the build happens to have
            // opened last, which a COLUMN entry that follows a LINE entry's subtree without being subordinate to it
            // would wrongly inherit.
            if (elementary && column && !line && !SubordinateToLineClause(entries, i))
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} has a COLUMN clause but neither a LINE "
                    + "clause of its own nor an entry above it that has one; every elementary entry with a COLUMN clause "
                    + "but no LINE clause shall be subordinate to an entry with a LINE clause ("
                    + Edition.Edition.CiteRule("§1985:XIII.3.9.3 SR10c", "§2023:13.15.3 SR9, §2023:13.18.14.3 SR3", y2002: "§2002:13.13.2 SR9, §2002:13.16.14.2 SR3", y2014: "§2014:13.15.2 SR9, §2014:13.18.14.2 SR3") + ")");
            // SR12 — "A PICTURE clause shall be specified in every elementary entry that has a SOURCE or SUM clause."
            // The rule has no COLUMN condition: an unprintable SOURCE entry and a SUM entry that prints nothing need
            // one too (§2023:13.18.54.4 GR1 sizes the counter from it). SR14's VALUE-implied picture is the VALUE
            // clause's alone.
            if (elementary && (source || sum) && !picture)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} has a {(sum ? "SUM" : "SOURCE")} clause "
                    + "but no PICTURE clause; a PICTURE clause shall be specified in every elementary entry that has a "
                    + $"SOURCE or SUM clause ({Edition.Edition.CiteRule("§1985:XIII.3.9.3 SR11", "§2023:13.15.3 SR12", y2002: "§2002:13.13.2 SR12", y2014: "§2014:13.15.2 SR12")})");
            // §2023:13.18.54.2 — the SUM clause is the repeated `SUM OF … [UPON …]` group followed by ONE RESET phrase and ONE
            // rounded-phrase; the grammar's reportSumClause takes the groups together, so a SECOND clause in an entry
            // means a RESET or ROUNDED phrase (or another clause) was written BETWEEN two SUM groups.
            if (ge.reportGroupBody().reportGroupClause().Count(c => c.reportSumClause() is not null) > 1)
                Edition.Error(DiagnosticCatalog.ReportGroupClauseRule, $"{where} writes its SUM clause in more than one "
                    + "piece: the RESET phrase and the rounded-phrase come once, after the whole repeated SUM … UPON "
                    + "group, so neither of them, nor any other clause, may be written between two SUM groups ("
                    + Edition.Edition.CiteRule("§1985:XIII.3.19.2", "§2023:13.18.54.2", y2002: "§2002:13.16.52.1", y2014: "§2014:13.18.54.1") + ")");
            // §1985:XIII.3.19.3 SR3 — "A SUM clause can appear only in the description of a control footing report group."
            // COBOL-2002 lifts it (§2023:13.18.54.3 SR4f names a detail, report footing and page footing as SUM groups).
            if (sum && !DialectBehaviors.IsActive(DialectBehavior.SumOnlyInControlFooting, Edition.DialectLevel) && groupKind != ReportGroupKindModel.ControlFooting)
                Edition.Error(DiagnosticCatalog.ReportSumNotInControlFooting, $"{where} writes a SUM clause in a "
                    + $"{ReportGroupTypeWords(groupKind)} report group; a SUM clause can appear only in the description of a "
                    + "control footing report group (§1985:XIII.3.19.3 SR3)");
            if (!elementary)
            {
                var notElementary = new List<string>();
                if (picture) notElementary.Add("PICTURE");
                if (column) notElementary.Add("COLUMN");
                if (source) notElementary.Add("SOURCE");
                if (value) notElementary.Add("VALUE");
                if (sum) notElementary.Add("SUM");
                if (groupIndicate) notElementary.Add("GROUP INDICATE");
                if (notElementary.Count > 0)
                    Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a group entry and writes "
                        + $"{string.Join(", ", notElementary)}; the PICTURE, COLUMN, SOURCE, VALUE, SUM, and GROUP INDICATE "
                        + $"clauses may be written only in an elementary entry ({Edition.Edition.CiteRule("§1985:XIII.3.9.3 SR4d", "§2023:13.15.3 SR11", y2002: "§2002:13.13.2 SR11", y2014: "§2014:13.15.2 SR11")})");
            }
            else
            {
                // SOURCE, SUM and VALUE are the ONE brace of the entry format, at every edition (§2023:13.15.2; §1985:XIII.3.9.2),
                // and "The VALUE clause must not conflict with other clauses in the data description of the item"
                // (§1985:XIII.3.22.4 GR1): the entry takes one operand list, and a second clause was dropped in silence.
                if (ReportEntryClauseTable.AlternativesWritten(written) is var several and not ReportEntryClause.None)
                    Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} writes {ReportEntryClauseTable.Words(several)}; "
                        + "the SOURCE, SUM and VALUE clauses are alternatives of one another, and an entry takes one of them "
                        + "(ISO §2023:13.15.2; §1985:XIII.3.9.2; §1985:XIII.3.22.4 GR1)");
                if (!DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel)) ScreenReportEntryClauseTable(where, written, picture || column || source || value || sum
                    || groupIndicate || justifiedOrBwz || sign);
                // COBOL-2002 and later: the entry's own syntax rules. At COBOL-85 Table 1 above holds all of them (its M cells
                // are SR10 and SR13, its blank JUSTIFIED and BLANK WHEN ZERO cells SR15's, with a COLUMN clause required only of
                // the rows that print by VALUE or SUM).
                if (DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel) && column && !source && !value && !sum)
                    Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} has a COLUMN clause but no "
                        + "SOURCE, VALUE or SUM clause; every elementary entry with a COLUMN clause shall also "
                        + "contain either a SOURCE, VALUE or SUM clause (ISO §2023:13.15.3 SR10)");
                if (DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel) && value && !column)
                    Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} has a VALUE clause but no "
                        + "COLUMN clause; a COLUMN clause shall be specified in each elementary entry that has a "
                        + "VALUE clause (ISO §2023:13.15.3 SR13)");
            }
            if (DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel) && justifiedOrBwz && !column)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} specifies BLANK WHEN ZERO or "
                    + "JUSTIFIED without a COLUMN clause; if BLANK WHEN ZERO or JUSTIFIED is specified, a COLUMN "
                    + "clause shall also be specified (ISO §2023:13.15.3 SR15)");
            if (!DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel))
                ScreenReportEntryFormats(entries, i, level, where, usage, line, column,
                    picture, elementary, formatThreeOnly: source || value || sum || groupIndicate || justifiedOrBwz || sign, hasName: ge.dataName().NameOrNull() is not null,
                    written);
            if (groupIndicate)
            {
                // §2023:13.18.28.3 SR1 — the three placement conditions the elementary rule (§2023:13.15.3 SR11, above)
                // leaves open. The COLUMN and SOURCE-or-VALUE halves are asked of an elementary entry only: a group
                // entry writing the clause is already the §2023:13.15.3 error, and naming its missing COLUMN too would
                // report one fault twice.
                var faults = new List<string>();
                if (groupKind != ReportGroupKindModel.Detail)
                    faults.Add($"is in a {ReportGroupTypeWords(groupKind)} report group");
                // §1985:XIII.3.9.3 SR11 Table 1 lists the COLUMN cells of its GROUP INDICATE rows (3 to 5) as permitted, not required,
                // and permits a combination only; §1985:XIII.3.13.3 SR1 then asks the entry to "define a printable item", which §1985:III.2
                // defines as an elementary report entry that contains a COLUMN NUMBER clause, a PICTURE clause and a SOURCE, SUM or VALUE
                // clause: a program meets every syntax rule, so COBOL-85 refuses the entry with no COLUMN clause as 2002 and later do. The SOURCE-or-VALUE half is Table 1's,
                // asked above, so it is the 2002 and later rule's alone here.
                if (elementary && !column) faults.Add("has no COLUMN clause");
                if (elementary && DialectBehaviors.IsActive(DialectBehavior.ReportEntryClauseRules, Edition.DialectLevel) && !source && !value) faults.Add("has neither a SOURCE nor a VALUE clause");
                if (faults.Count > 0)
                    Edition.Error(DiagnosticCatalog.ReportGroupIndicatePlacement, $"{where} specifies GROUP INDICATE "
                        + $"but {string.Join(" and ", faults)}; the GROUP INDICATE clause may be specified only within "
                        + (Edition.Edition.Cite(
                            "a detail report group entry that defines a printable item, one with a COLUMN NUMBER clause (§1985:XIII.3.13.3 SR1; §1985:III.2)",
                            "a detail report group description, in an elementary entry that also contains a COLUMN "
                                + "clause and a SOURCE or VALUE clause (ISO §2023:13.18.28.3 SR1)",
                                y2002: "a detail report group description, in an elementary entry that also contains a COLUMN "
                                + "clause and a SOURCE or VALUE clause (ISO §2002:13.16.26.2 SR1)",
                                y2014: "a detail report group description, in an elementary entry that also contains a COLUMN "
                                + "clause and a SOURCE or VALUE clause (ISO §2014:13.18.28.2 SR1)")));
            }
        }
    }

    /// <summary>⛔ §1985:XIII.3.9.3 SR11 Table 1, asked of one ELEMENTARY entry of format 3 at COBOL-85 (<see cref="ReportEntryClauseTable"/>): the entry's clauses must be the cells of one row. An entry that writes none of the format 3 clauses is
    /// format 2, whose rules <see cref="ScreenReportEntryFormats"/> asks; an entry that writes more than one of SOURCE, SUM and VALUE
    /// is refused once as that, not again as a table row it cannot match.</summary>
    internal void ScreenReportEntryClauseTable(string where, ReportEntryClause written, bool formatThree)
    {
        if (!formatThree || ReportEntryClauseTable.AlternativesWritten(written) != ReportEntryClause.None) return;
        // A USAGE clause on an entry with no COLUMN clause is §1985:XIII.3.9.3 SR8a's refusal (ScreenReportEntryFormats), which is
        // stricter than the table's USAGE cells of rows 3 and 4 and names the same fault as row 1's blank one: ask it once, there.
        if ((written & ReportEntryClause.Column) == 0) written &= ~ReportEntryClause.Usage;
        if (!ReportEntryClauseTable.Permits(written, out string problem))
            Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} writes {ReportEntryClauseTable.Words(written)}, a "
                + $"combination that no row of Table 1 permits ({problem}); a blank in Table 1 means the clause is not permitted "
                + "(§1985:XIII.3.9.3 SR11)");
    }

    /// <summary>⛔ THE 1985 REPORT GROUP ENTRY FORMATS (§1985:XIII.3.9.2, §1985:XIII.3.9.3 SR4, SR6, SR8),
    /// asked of one entry below level 01 at COBOL-85, where the entry is of format 2 (<c>level-number [data-name-1] [LINE NUMBER
    /// …] [USAGE …]</c>) or format 3 (<c>PICTURE</c> in every row of its Table 1, SR11). An entry with no PICTURE clause and none of
    /// the clauses only format 3 prints is format 2.
    /// <list type="bullet">
    /// <item>SR4 b — "Both format 2 and format 3 entries may be immediately subordinate to a format 1 entry", under SR4's "one,
    /// two, or three hierarchic levels": a format 2 entry's parent is the format 1 entry.</item>
    /// <item>SR4 c — "At least one format 3 entry must be immediately subordinate to a format 2 entry."</item>
    /// <item>SR6 — "A format 2 entry must contain at least one optional clause": its data-name (SR2 calls the data-name a
    /// clause, SR7 says it is optional in format 2), a LINE NUMBER clause or a USAGE clause.</item>
    /// <item>SR8 — "the USAGE clause is used only to declare the usage of printable items": a. in a format 3 entry the entry
    /// must define a printable item (one with a COLUMN NUMBER clause, §1985:XIII.3.11.4 GR1); b. in a format 1 or format 2
    /// entry at least one subordinate entry must define one.</item>
    /// <item>SR3 — "In format 2 the level-number may be any integer from 02 to 48 inclusive. In format 3 the level-number may
    /// be any integer from 02 to 49 inclusive.", with SR4a — "The first entry that describes a report group must be a format 1
    /// entry": a level 01 entry is format 1, which prints none of the clauses only format 3 has (PICTURE, SIGN, JUSTIFIED,
    /// BLANK WHEN ZERO, COLUMN, SOURCE, VALUE, SUM, GROUP INDICATE), and a level 49 entry is format 3, so it has a PICTURE.</item>
    /// </list>
    /// COBOL-2002 and later have one entry format, whose rules the screens above already ask.</summary>
    internal void ScreenReportEntryFormats(Core.ReportGroupEntryContext[] entries, int self, int level, string where,
        bool usage, bool line, bool column, bool picture, bool elementary, bool formatThreeOnly, bool hasName, ReportEntryClause written)
    {
        const ReportEntryClause FormatThreeClauses = ReportEntryClause.Picture | ReportEntryClause.Sign | ReportEntryClause.Justified
            | ReportEntryClause.BlankWhenZero | ReportEntryClause.Column | ReportEntryClause.Source | ReportEntryClause.Value
            | ReportEntryClause.Sum | ReportEntryClause.GroupIndicate;
        if (level == 1 && (written & FormatThreeClauses) is var levelOneFormatThree and not ReportEntryClause.None)
            Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a level 01 entry and writes "
                + $"{ReportEntryClauseTable.Words(levelOneFormatThree)}; the first entry of a report group is a format 1 entry, which "
                + "has none of them, and a format 3 entry's level-number is an integer from 02 to 49 (§1985:XIII.3.9.3 SR3, "
                + "SR4a)");
        // JUSTIFIED and BLANK WHEN ZERO are clauses of the Nucleus (§1985:XIII.3.9.4 GR2 makes the Report Writer's the same), each
        // "only at the elementary item level" (§1985:VI.5.6.3 SR1) and "only for an elementary item" (§1985:VI.5.4.3 SR1), and
        // the group formats (format 1 and format 2, §1985:XIII.3.9.2) do not print them: a group entry below level 01 that writes
        // one is refused here (the 2002 and later screen refuses it as §2023:13.15.3 SR15's missing COLUMN clause).
        if (level > 1 && !elementary
            && (written & (ReportEntryClause.Justified | ReportEntryClause.BlankWhenZero)) is var groupClauses and not ReportEntryClause.None)
            Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a group entry and writes "
                + $"{ReportEntryClauseTable.Words(groupClauses)}; the JUSTIFIED clause can be specified only at the elementary item "
                + "level and the BLANK WHEN ZERO clause only for an elementary item, and a Report Writer entry takes both as the "
                + "Nucleus does (§1985:VI.5.6.3 SR1; §1985:VI.5.4.3 SR1; §1985:XIII.3.9.4 GR2)");
        bool formatTwo = level > 1 && !picture && !formatThreeOnly && !column;
        // A level 49 entry can have no subordinate entry, so SR4 c and SR8 b would refuse it too: SR3 is the rule it breaks,
        // and it is reported alone.
        if (formatTwo && level == 49)
        {
            Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a level 49 entry with no PICTURE clause and "
                + "none of the clauses of a format 3 entry, so it is a format 2 entry, whose level-number is an integer from 02 "
                + "to 48 (§1985:XIII.3.9.3 SR3)");
            return;
        }
        if (formatTwo)
        {
            if (!hasName && !line && !usage)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a format 2 entry with no clause after its "
                    + "level-number; a format 2 entry must contain at least one optional clause (§1985:XIII.3.9.3 SR6)");
            // SR4 b — the levels: the entry a format 2 entry is immediately subordinate to is the group's format 1 entry, so a
            // report group has at most three hierarchic levels. The nearest earlier entry of a lower level is
            // that parent; a format 3 entry is elementary (SR4 d), so a parent below level 01 is a format 2 entry.
            for (int j = self - 1; j >= 0; j--)
            {
                if (entries[j].levelNumber().Value() is not { } parentLevel) break;
                if (parentLevel >= level) continue;
                if (parentLevel != 1)
                    Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a format 2 entry immediately "
                        + $"subordinate to the level {parentLevel:00} entry, which is not the group's format 1 entry; a description of "
                        + "a report group may consist of one, two, or three hierarchic levels, and both format 2 and format 3 "
                        + "entries may be immediately subordinate to a format 1 entry (§1985:XIII.3.9.3 SR4b)");
                break;
            }
            bool formatThreeChild = false;
            int childBound = int.MaxValue;
            for (int j = self + 1; j < entries.Length && !formatThreeChild; j++)
            {
                if (entries[j].levelNumber().Value() is not { } childLevel || childLevel <= level) break;
                if (childLevel > childBound) continue;   // subordinate to an earlier child, so not an immediate one
                childBound = childLevel;
                formatThreeChild = entries[j].reportGroupBody().reportGroupClause().Any(c => c.pictureClause() is not null);
            }
            if (!formatThreeChild && !entries[self].HasRefusedEntryBelow())
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} is a format 2 entry with no format 3 entry "
                    + "immediately subordinate to it; at least one format 3 entry must be immediately subordinate to a format 2 "
                    + "entry (§1985:XIII.3.9.3 SR4 c)");
        }
        if (!usage) return;
        if (level > 1 && picture)
        {
            if (!column)
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} writes a USAGE clause but no COLUMN clause: "
                    + "it defines a sum counter or a SOURCE item that is not presented, and if the USAGE clause appears in a "
                    + "format 3 entry, that entry must define a printable item (§1985:XIII.3.9.3 SR8 a; "
                    + "§1985:XIII.3.11.4 GR1)");
        }
        else if (level == 1 || formatTwo)
        {
            bool printableBelow = false;
            for (int j = self + 1; j < entries.Length && !printableBelow; j++)
            {
                if (entries[j].levelNumber().Value() is not { } below || below <= level) break;
                printableBelow = entries[j].reportGroupBody().reportGroupClause().Any(c => c.reportColumnClause() is not null);
            }
            if (!printableBelow && !entries[self].HasRefusedEntryBelow())
                Edition.Error(DiagnosticCatalog.ReportEntryClausePresence, $"{where} writes a USAGE clause in a format "
                    + $"{(level == 1 ? "1" : "2")} entry with no subordinate entry that defines a printable item; if the USAGE "
                    + "clause appears in a format 1 or format 2 entry, at least one subordinate entry must define a printable "
                    + "item (§1985:XIII.3.9.3 SR8b)");
        }
    }

    /// <summary>⛔ THE ONE SCREEN OF ISO §2023:13.18.60.3 SR7 — "Only the DISPLAY or NATIONAL phrase may be
    /// specified in any USAGE clause associated with a report group item". It is asked at the
    /// two points a usage becomes known and nowhere else: of the USAGE CLAUSE as it is captured (which is the
    /// rule's own subject, and the only place a GROUP entry's clause is visible), and of the usage a printable
    /// item SETTLES on, which may have been implied by its picture character-string (§2023:13.18.60.4 GR7/GR8) and so
    /// never passed a clause. One rule, one message, two positions — never two spellings of the rule.
    /// <para>The gate this replaced tested <c>Usage is not Display</c>, one alternative narrower than the rule,
    /// and refused every legal NATIONAL report item at every edition under a §2023:13.15 citation that says nothing
    /// of the kind; the nearest real text, §2023:13.18.14.4 GR3, is about the column/character correspondence.</para>
    /// </summary>
    internal void ScreenReportUsage(Usage usage, string reportName, string? entryName, string? written)
    {
        if (usage is Usage.Display or Usage.National) return;
        Edition.Error(DiagnosticCatalog.ReportUsageNotDisplayOrNational, $"RD '{reportName}' entry "
            + $"'{entryName ?? "FILLER"}'{(written is null ? "" : $" ({written})")}: usage {UsageFamilies.UsageWord(usage)} is not "
            + "admitted here — only the " + Edition.Edition.Cite("DISPLAY", "DISPLAY or NATIONAL", y2002: "DISPLAY or NATIONAL", y2014: "DISPLAY or NATIONAL") + " phrase may be specified in any USAGE clause "
            + $"associated with a report group item ({Edition.Edition.CiteRule("§1985:XIII.3.21.3 SR3", "§2023:13.18.60.3 SR7", y2002: "§2002:13.16.58.2 SR6", y2014: "§2014:13.18.60.2 SR7")})");
    }

    /// <summary>The report entries whose analysed PICTURE has been screened by <see cref="ScreenReportEntryPicture"/>: a
    /// repeating entry's replayed copies, and the entry's printable item and SUM counter (two analyses of one
    /// PICTURE), report a fault once, at the written entry.</summary>
    private readonly HashSet<Core.ReportGroupEntryContext> _reportPicturesScreened = [];

    /// <summary>⛔ THE RULES THAT NEED A REPORT ENTRY'S ANALYSED PICTURE, asked once per written entry from every site
    /// that analyses one (the printable item, the SUM counter, the unprintable SOURCE entry):
    /// <list type="bullet">
    /// <item>ISO §2023:13.18.40.3 SR14: §2023:13.15.4 GR2 makes the PICTURE of a report group description entry
    /// "the same clause" as a data description entry's, "obeying the syntax rules and general rules defined for" it,
    /// so the digit-position limit — 31, and COBOL-85's 18 — is asked through the data division's own
    /// <see cref="ValueLiteralScreen.ScreenPictureDigitCapacity"/>.</item>
    /// <item>ISO §2023:13.18.54.3 SR2, for an entry with a SUM clause (<paramref name="summed"/>): "The
    /// category of the subject of the entry shall be valid as the category of a receiving operand in a MOVE
    /// statement for a sending operand of the category numeric" — asked of the one MOVE validity chain
    /// (<see cref="MoveTable16.NumericSenderRefusal"/>).</item>
    /// </list></summary>
    internal void ScreenReportEntryPicture(Core.ReportGroupEntryContext ge, PicInfo? pic, string? picText, string where, bool summed)
    {
        if (picText is null || pic is null || !_reportPicturesScreened.Add(ge)) return;
        _d.ValueLiterals.ScreenPictureDigitCapacity(pic, $"{where} (PICTURE {picText})");
        if (summed && MoveTable16.NumericSenderRefusal(Table16Operand.Of(pic), Edition.Edition) is { } why)
            Edition.Error(DiagnosticCatalog.ReportSumEntryCategory, $"{where}: its PICTURE {picText} is of a category that cannot "
                + $"receive a numeric sum, and the entry contains a SUM clause: {why}. The category of the subject of the entry "
                + "shall be valid as the category of a receiving operand in a MOVE statement for a sending operand of the "
                + $"category numeric ({Edition.Edition.CiteRuleByChain("§2023:13.18.54.3 SR2", y2002: "§2002:13.16.52.2 SR2", y2014: "§2014:13.18.54.2 SR2")})");
    }
}
