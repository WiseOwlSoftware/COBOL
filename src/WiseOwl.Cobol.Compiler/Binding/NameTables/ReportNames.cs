// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;
using ReportEntryLocation = DataBinder.ReportEntryLocation;

/// <summary>The REPORT SECTION's names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10)
/// step 10): its own and the visible report-names with their hiding, the sum counters, the report group description entries
/// and the VARYING counters (<see cref="VaryingCounterNames"/>). The element's table composes it
/// (<see cref="SymbolTable.Reports"/>); it enters each declaration through the element's <see cref="ElementEntries"/> and
/// writes the report scope it was made over (<see cref="ReportScope"/>), never the <c>DataBinder</c>. <paramref name="require"/>
/// is the binder's watermark gate and <paramref name="dialectLevel"/> the edition's dialect level, the two facts its
/// questions read.</summary>
internal sealed class ReportNames(ElementEntries entries, ClauseSyntax syntax, ReportScope reports, Action<PassPhase, string> require, int dialectLevel)
{
    // ── The report-names, the sum counters and the report group description entries (docs/rearchitecture/DESIGN-listing.md
    //    section 6.7.1, "Step 6b, slice 5"): the REPORT SECTION's names, private to the table; every reference is
    //    Identify(written, NameClass.Report / ReportGroup / SumCounter / ReportVarying / ReportEntry / ReportSumOperand, ...). ──

    /// <summary>This element's own report-names (its RD entries), the first of a spelling: a second RD of one report-name is
    /// refused at its declaration (§2023:8.3.2.2, <see cref="UserWordKinds.DeclaredUnqualifiable"/>).</summary>
    private readonly Dictionary<CobolName, ReportModel> _ownReports = [];

    /// <summary>⛔ THE REPORTS A PROCEDURE DIVISION REFERENCE CAN NAME, by report-name: this element's own, then the GLOBAL ones of
    /// its containers, nearest container first (ISO §2023:13.18.27.4 GR1/GR2), a name already here hiding a farther
    /// one (§2023:8.4.6.2). <see cref="ReportScope.Visible"/> keeps the same reports in order.</summary>
    private readonly Dictionary<CobolName, ReportModel> _visibleReports = [];

    /// <summary>The inherited report-names a declaration of the spelling in a NEARER source element hides, whatever its class
    /// (§1985:X.1.3.8: a reference is "to the object which that program describes" "even when it is a different type of user-defined
    /// word"; §1985:X.1.3.8.2 GR3a; §2023:8.4.6.2.1 GR3a): a reference to the report-name itself names the nearer
    /// declaration. The report stays in <see cref="_visibleReports"/>: its report-name still QUALIFIES (GR1 applies qualification
    /// over the whole set before GR3 ranks it), and its groups and sum counters are global names of their own.</summary>
    private readonly HashSet<CobolName> _hiddenReportNames = [];

    /// <summary>REPORT SECTION <b>sum counter</b> names → every SUM ENTRY that carries the name, with its owning report (ISO
    /// §2023:13.18.54.4 GR5 — "If a data-name immediately follows the level number in the entry containing the SUM clause, the
    /// data-name is the name of the sum counter, not the name of the associated printable item"). The counter is IMPLICITLY
    /// defined by its entry and is in no data-name table; GR12 ("It is permissible for procedure division statements to alter the
    /// content of sum counters") is exercised through <see cref="Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>.
    ///
    /// <para>⛔ A LIST PER NAME, NOT ONE ENTRY. GR1 gives every ENTRY its own counter and nothing makes two
    /// entries' data-names distinct: §2023:8.4.2.2.1's uniqueness requirement bites on a REFERENCE, not on a declaration nobody
    /// names. A duplicated name is legal to DECLARE and, unless a report-name qualifier resolves it, diagnosed where it is
    /// REFERENCED.</para></summary>
    private readonly Dictionary<CobolName, List<(ReportModel Report, ReportSumFamily Family)>> _sumCounters = [];

    /// <summary>Every named report group description entry of this element, by name, as written in its RD entries:
    /// a constant entry's length phrase may name one before the report section is bound (§2023:13.10.3 SR11).</summary>
    private readonly Dictionary<CobolName, List<ReportEntryLocation>> _reportEntryLocations = [];

    /// <summary>This element's own report <paramref name="model"/>, declared by its RD entry: its report-name joins the table and
    /// the report the scope, in the order written.</summary>
    internal void Declare(ReportModel model)
    {
        entries.Enter(NameClass.Report, model.Name, NameKeys.PositionOf(model.At), model, model.WrittenName);
        EnterReportEntries(model.WrittenEntries.Select(e => syntax.ReportEntries[e]));
        foreach (var entry in model.WrittenEntries) entries.Answer(entry, entries.EntryOf(syntax.ReportEntries[entry]));
        reports.Declare(model);
        if (!_ownReports.TryAdd(NameKeys.Key(model.Name), model)) _ownReports[NameKeys.Key(model.Name)].DescribedTwice = true;
        _visibleReports.TryAdd(NameKeys.Key(model.Name), model);
    }

    /// <summary>Make a container's GLOBAL report visible here (ISO §2023:13.18.27.4 GR1/GR2): its report-name, its report groups
    /// (reached through the report) and its sum counters (GR1 — "All data-names subordinate to a global name are global names").
    /// Called nearest container first, so a report this element declares — or a nearer container already supplied — hides the
    /// farther one's report-NAME (§2023:8.4.6.2: <see cref="_visibleReports"/> keeps the nearer, which a reference to the report-name
    /// itself names, GR3a), and the report joins the scope all the same: its groups and sum counters are global names of their own
    /// that GR1 puts in the set. A nearer declaration of
    /// ANOTHER class hides the report-name once every tier is in place (<see cref="HideShadowedReports"/>).
    /// <para>⛔ EVERY SUM COUNTER JOINS, whatever this element declares. The set a reference is resolved over is
    /// "all names which are defined in program B and all global names" of its containers, and "the normal rules for qualification
    /// ... are applied until one or more objects is identified" (§1985:X.1.3.8.2 GR1) BEFORE the nearer one is chosen (GR3a). A
    /// counter is not left out when this element declares a data-name of its spelling, or `TOT OF CFG`, which only the
    /// container's counter answers (GR2), would be refused; the nearer data-name wins at the reference, where the qualifiers are
    /// known (<c>CounterResolver.SumCounterFamilyFor</c>).</para></summary>
    internal void InheritReport(ReportModel report, int depth)
    {
        _visibleReports.TryAdd(NameKeys.Key(report.Name), report);
        reports.Inherit(report, depth);
        foreach (var family in report.SumFamilies)
            if (family.Name is { } sn) DeclareSumCounter(sn, report, family);
    }

    /// <summary>Hides each inherited report-name that a declaration of its spelling in a NEARER source element hides, whatever that
    /// declaration's class (§1985:X.1.3.8.2 GR3a; §2023:8.4.6.2.1 GR3a): a contained program's own `01 R1` is what
    /// `INITIATE R1` names there, never its container's GLOBAL report R1. Run once every tier is in place
    /// (<c>InheritStep.DropShadowed</c>), as the inherited file-names are (<see cref="HideShadowedFiles"/>).</summary>
    internal void HideShadowedReports(Func<string, int, bool> declaredNearerThan)
    {
        foreach (var (name, report) in _visibleReports)
            if (reports.Depth(report) is > 0 and var depth && declaredNearerThan(name.Word, depth))
                _hiddenReportNames.Add(name);
    }

    /// <summary>The depth of the containing program's GLOBAL report <paramref name="name"/> names when a nearer declaration of the spelling
    /// hides its report-name here (<see cref="HideShadowedReports"/>), or null when no such report is hidden: the question
    /// <see cref="Declarations.ReportNameHiddenBy"/> asks before it names the hiding declaration.</summary>
    internal int? HiddenReportDepth(string name) =>
        _hiddenReportNames.Contains(NameKeys.Key(name)) && _visibleReports.TryGetValue(NameKeys.Key(name), out var report) ? reports.Depth(report) : null;

    /// <summary>The sum counters declared under <paramref name="key"/>, each with its report, or null (the name set's sum-counter
    /// row).</summary>
    internal IReadOnlyList<(ReportModel Report, ReportSumFamily Family)>? SumCountersOf(CobolName key) => _sumCounters.GetValueOrDefault(key);

    /// <summary>Record <paramref name="family"/>'s sum counter under <paramref name="name"/>: a list per name, a duplicated name
    /// being legal to declare.</summary>
    internal void DeclareSumCounter(string name, ReportModel report, ReportSumFamily family)
    {
        if (!_sumCounters.TryGetValue(NameKeys.Key(name), out var homonyms)) _sumCounters[NameKeys.Key(name)] = homonyms = [];
        homonyms.Add((report, family));
    }

    private readonly Dictionary<CobolName, List<Core.ReportGroupEntryContext>> _refusedEntries = [];

    /// <summary>The report group description entries named <paramref name="name"/> whose level-number the report section does not admit
    /// (<see cref="LevelNumberCst.IsReportGroupEntry"/>). They take no place in the report, so a reference to one resolves to nothing, and
    /// COBOL1746 at the entry is the one report of it (kb/Work PB9120).</summary>
    internal IReadOnlyList<object> RefusedEntriesOf(string name) => _refusedEntries.TryGetValue(NameKeys.Key(name), out var refused) ? refused : [];

    /// <summary>Every named report group description entry of one RD entry joins the table, before any entry of
    /// the data division binds, so a constant's length phrase can name one.</summary>
    internal void DeclareReportEntries(Core.ReportDescriptionEntryContext rd)
    {
        foreach (var refused in rd.reportGroupEntry())
            if (!refused.IsReportGroupEntry() && refused.dataName().NameOrNull() is { } refusedName)
                (_refusedEntries.TryGetValue(NameKeys.Key(refusedName), out var same) ? same : _refusedEntries[NameKeys.Key(refusedName)] = []).Add(refused);
        EnterReportEntries(rd.ReportGroupEntries());
        if (rd.reportName()?.GetText() is not { } report) return;
        var groups = rd.ReportGroupEntries();
        for (int i = 0; i < groups.Length; i++)
        {
            if (groups[i].dataName().NameOrNull() is not { } name) continue;
            if (!_reportEntryLocations.TryGetValue(NameKeys.Key(name), out var list)) _reportEntryLocations[NameKeys.Key(name)] = list = [];
            if (!list.Any(l => ReferenceEquals(l.Entry, groups[i])))
                list.Add(new ReportEntryLocation(groups, i, report, Frontend.Common.CobolWordRule.WrittenSpelling(rd.reportName(), report)));
        }
    }

    /// <summary>Enter each report group description entry of one RD entry, named or FILLER, once (both the pre-bind walk of the data
    /// division and the report's declaration reach them): its entry stands at the entry's level-number, where the data map places it.
    /// A reference to a report group description entry's data-name competes with the ordinary data-names for uniqueness
    /// (§2023:8.4.2.2.3 SR1), so its class is <see cref="NameClass.Data"/>; the entry's symbol is the written entry, of which the report
    /// group, a sum counter's family, a report entry's location and a SUM operand's family are each a view; the report's own
    /// <see cref="ReportEntry"/> answers it (<see cref="Declare"/>).</summary>
    private void EnterReportEntries(IEnumerable<Core.ReportGroupEntryContext> groups)
    {
        foreach (var entry in groups)
            if (!entries.EntryOf(entry).IsSet)
            {
                string? name = entry.dataName().NameOrNull();
                entries.Enter(NameClass.Data, name ?? "FILLER", NameKeys.PositionOf(entry.Start), entry,
                    name is null ? null : CobolWordRule.WrittenSpelling(entry.dataName(), name));
            }
    }

    /// <summary>The report a report-name denotes here: this element's own (<see cref="NameReach.Own"/>), else every visible one
    /// unless a nearer declaration of the spelling hides it, which a qualifier position (<see cref="NameReach.Qualifier"/>, the
    /// report-name of LINE-COUNTER OF and PAGE-COUNTER OF) reaches all the same (§1985:X.1.3.8.2 GR1).</summary>
    internal ReportModel? ReportNamed(CobolName key, NameReach reach) => reach switch
    {
        NameReach.Own => _ownReports.GetValueOrDefault(key),
        NameReach.Visible when _hiddenReportNames.Contains(key) => null,
        _ => _visibleReports.GetValueOrDefault(key),
    };

    /// <summary>The candidates <paramref name="hits"/>, each with the entry of the written entry it is a view of: the parse tree before the
    /// report section binds, the report's own <see cref="ReportEntry"/> after.</summary>
    private ReportCandidates<T>? CandidatesOf<T>(IReadOnlyList<T> hits, Func<T, object> written) =>
        hits.Count == 0 ? null : new(hits, [.. hits.Select(h => entries.EntryOf(written(h)))]);

    /// <summary>The entry of a VARYING counter: its declaring word, data-name-1 of the VARYING clause of the entry that declares it
    /// (<see cref="VaryingCounterNames.Declare"/>). A report counter is made per enclosing occurrence, so the declaration is its word.</summary>
    internal SymbolId VaryingCounterEntry(VaryingCounterModel counter) => entries.EntryOf(syntax.VaryingCounters[counter].Word);

    /// <summary>⛔ THE ONE LOOKUP OF A WRITTEN REPORT-GROUP REFERENCE: every report group the written head names
    /// (a qualified reference restricts the candidate reports to the one its report-name qualifier names, §2023:8.4.2.2.2 Format 1's
    /// file-report-qualifier). <see cref="NameReach.Visible"/> (a procedure division reference) reads every report this element can
    /// name and keeps the nearest declaring source element's candidates (§2023:8.4.6.2.1 GR3, <see cref="ReportScope.NearestInScope{T}"/>);
    /// <see cref="NameReach.Own"/> (the SUM clause's UPON operand, a data division site) reads this element's own reports. The
    /// head and the qualifier are read by the one decomposition of a written report-group reference,
    /// <see cref="ReportGroupResolution.Words"/>, which the funnel's diagnostic reads too: a <c>reportGroupReference</c> (GENERATE,
    /// USE BEFORE REPORTING) or the <c>dataReference</c> of an UPON operand. Null when no group answers; <c>ReportGroupResolution.Resolve</c> decides what several mean.</summary>
    internal ReportCandidates<(ReportModel Report, ReportGroupModel Group)>? ReportGroupsNamed(ParserRuleContext written, NameReach reach)
    {
        if (ReportGroupResolution.Words(written) is not (var head, var qualifier)) return null;
        var named = reach == NameReach.Own ? reports.Declared : reports.Visible;
        var found = new List<(ReportModel Report, ReportGroupModel Group)>();
        foreach (var r in named)
        {
            if (qualifier is not null && !CobolNames.Same(r.Name, qualifier)) continue;
            foreach (var g in r.Groups)
                if (g.Name is not null && CobolNames.Same(head, g.Name))
                    found.Add((r, g));
        }
        if (reach == NameReach.Visible) found = reports.NearestInScope(found, f => f.Report);
        return CandidatesOf(found, static f => f.Group.Entry);
    }

    /// <summary>⛔ THE ONE NAME-AND-QUALIFIER LOOKUP OF A SUM COUNTER REFERENCE, behind the P6 Step-6
    /// watermark gate (the counters exist once <see cref="PassPhase.FilesResolved"/> has run): the SUM entries carrying the written
    /// name — only those of <paramref name="within"/> when a report's own clause writes the reference (§2023:13.18.53.3 SR4,
    /// "defined in the current report") — that the written qualifiers reach through the ONE §2023:8.4.2.2.3 SR4 walk
    /// (<see cref="QualifierChains.QualifierWalk"/>, the report-name last), narrowed to the nearest declaring source element
    /// (§2023:8.4.6.2.1 GR3; §1985:X.1.3.8.2 GR3a at COBOL-85), so a counter of this element's own report hides a same-named counter
    /// of a container's GLOBAL report. Null when the name is no eligible counter's at all; empty when it is, but the qualifiers reach
    /// none (<c>CounterResolver.SumCounterFamilyFor</c> words each). The register alternatives (LINAGE-COUNTER, LINE-COUNTER,
    /// PAGE-COUNTER) write no word and name no counter.
    /// <para>Every data-name reference asks it first (a sum counter resolves before the ordinary lookup), so a word no counter carries
    /// costs no allocation here (DESIGN-listing.md section 9's `None` row, measured by step 6b slice 5).</para></summary>
    internal ReportCandidates<(ReportModel Report, ReportSumFamily Family)>? SumCountersReached(WrittenReference written, ReportModel? within)
    {
        require(PassPhase.FilesResolved, "SumCounters");
        if (_sumCounters.Count == 0 || written.Head?.GetText() is not { } name || !_sumCounters.ContainsKey(NameKeys.Key(name))) return null;
        return SumCountersNamed(name, written.Qualifiers, within) is { } hits
            ? CandidatesOf(hits, static h => h.Family.Entry) ?? new([], [])
            : null;
    }

    /// <summary>Does the written reference name only sum counters of reports OTHER than <paramref name="report"/>
    /// (<c>SC OF R2</c> written in a clause of R1, §1985:XIII.3.18.3 SR1, §2023:13.18.53.3 SR4)? True when the qualifier walk over
    /// every report's counters reaches at least one counter and none belongs to <paramref name="report"/>; false when the name reaches
    /// a counter of <paramref name="report"/> or none at all (the qualification rule's own error, <c>CounterResolver.SumCounterFamilyFor</c>).</summary>
    internal bool NamesOnlyCountersOfOtherReports(Core.DataReferenceContext dref, ReportModel report) =>
        ReferenceResolver.WrittenWordOf(dref) is { } name
        && SumCountersNamed(name, ReferenceResolver.ReadWritten(dref).Qualifiers, null) is { Count: > 0 } hits
        && !hits.Any(h => ReferenceEquals(h.Report, report));

    /// <summary>The walk of <see cref="SumCountersReached"/> over a name and its qualifiers as read.</summary>
    private List<(ReportModel Report, ReportSumFamily Family)>? SumCountersNamed(string name, IReadOnlyList<string> qualifiers, ReportModel? within)
    {
        if (!_sumCounters.TryGetValue(NameKeys.Key(name), out var homonyms)) return null;
        IEnumerable<(ReportModel Report, ReportSumFamily Family)> eligible =
            within is null ? homonyms : homonyms.Where(h => ReferenceEquals(h.Report, within));
        if (!eligible.Any()) return null;
        return reports.NearestInScope(eligible.Where(h => QualifierChains.QualifierWalk(h.Family.Qualification, qualifiers,
            q => CobolNames.Same(q, h.Report.Name))), h => h.Report);
    }

    /// <summary>⛔ THE COBOL-85 READING OF A SUM COUNTER NAMED BY A CLAUSE OF ANOTHER SECTION OF THE DATA DIVISION:
    /// §1985:XIII.3.9.3 SR10d — "Data-name-1 may be referenced only if the entry defines a sum counter" — restricts which report entries
    /// a reference may name and says nothing of where it may be written, so at COBOL-85 a sum counter is a data-name of the program
    /// wherever a clause prints one (an OCCURS DEPENDING ON object that "must describe an integer", §1985:VI.5.8.3 SR6, may be one).
    /// Returns the sum counters (<see cref="ReportSumFamily"/>, whose register the place builder answers with the counter's place)
    /// the written reference names when the edition is COBOL-85, by the one walk a procedure division reference takes
    /// (<see cref="SumCountersNamed"/>: the qualifier walk, then the nearest declaring program, §1985:X.1.3.8.2 GR3a); none otherwise,
    /// leaving the caller's own verdict. The set is the candidate set of the ONE §2023:8.4.2.2.3 SR1 verdict, which the one reporter,
    /// <c>ReportItemReferences.SumCounterOperand85</c>, hands it to (<c>ReferenceUniqueness.UniqueOrReportAmbiguous</c>): the
    /// table counts and reports nothing (DESIGN-architecture-review section 8.3 (10) step 7). Asked only where the ordinary lookup
    /// found no data item.
    /// <para>The operand is the clause's written name as the model keeps it (<see cref="WrittenDataName"/>; DESIGN-listing.md section
    /// 6.7.1, "Step 6b, remainder slice 2").</para></summary>
    internal List<ReportSumFamily> SumCounterOperand85(WrittenDataName operand)
    {
        var (name, qualifiers) = operand;
        return !DialectBehaviors.IsActive(DialectBehavior.SumDataNameRules, dialectLevel) && SumCountersNamed(name, qualifiers, null) is { } matches ? matches.ConvertAll(m => m.Family) : [];
    }

    /// <summary>The VARYING counter in scope the word names (ISO §2023:13.18.64.4 GR3/GR4 — "this allows data-name-1 to be used as a
    /// source data item, as a subscript to a source data item …"), or null. The scope is the entry's and its enclosing entries'
    /// counters (§2023:13.18.64.3 SR2); a later counter of a spelling hides an earlier one, as the entry nearest the reference
    /// declares it last.</summary>
    internal static VaryingCounterModel? VaryingCounterNamed(CobolName key, IReadOnlyList<VaryingCounterModel> varyings)
    {
        for (int i = varyings.Count - 1; i >= 0; i--)
            if (NameKeys.Key(varyings[i].Name) == key) return varyings[i];
        return null;
    }

    /// <summary>The report group description entries a written reference names, as the RD entries write them: each
    /// qualifier, in the order written, is a name the entry is subordinate to (§2023:8.4.2.2.3 SR4), the report-name last. A
    /// constant entry's length phrase names a report item so (§2023:13.10.3 SR11) before the report section is bound. Null when none.</summary>
    internal ReportCandidates<ReportEntryLocation>? ReportEntriesWritten(Core.DataReferenceContext dref)
    {
        if (dref.cobolWord()?.GetText() is not { } name || !_reportEntryLocations.TryGetValue(NameKeys.Key(name), out var locs)) return null;
        var qualifiers = ReferenceResolver.ReadWritten(dref).Qualifiers;
        List<ReportEntryLocation> located = [.. locs.Where(l =>
        {
            int q = 0;
            foreach (var outer in l.Qualification)
                if (q < qualifiers.Count && CobolNames.Same(outer, qualifiers[q])) q++;
            return q == qualifiers.Count;
        })];
        return CandidatesOf(located, static l => l.Entry);
    }

    /// <summary>⛔ A SUM CLAUSE'S DATA-NAME-1 — A ROLLED TOTAL (ISO §2023:13.18.54.3 SR4): the entries of this element's
    /// own report sections that carry a value (a SUM, SOURCE or VALUE clause, <see cref="ReportModel.EntryFamilies"/>) the written
    /// reference names, the qualifiers consumed against each entry's own hierarchy and the REPORT-name last (§2023:8.4.2.2.3 SR4,
    /// §2023:8.4.2.2.2 Format 1), exactly as a sum counter's reference is. Null when none; the SUM clause's binder
    /// words several (<c>ReportSumResolver.ScreenRolledAddend</c>).</summary>
    internal ReportCandidates<ReportEntryFamily>? RolledEntriesNamed(Core.DataReferenceContext dref)
    {
        if (dref.cobolWord()?.GetText() is not { } name) return null;
        var qualifiers = ReferenceResolver.ReadWritten(dref).Qualifiers;
        List<ReportEntryFamily> hits = [.. reports.Declared.SelectMany(r => r.EntryFamilies)
            .Where(f => CobolNames.Same(f.Name, name)
                && QualifierChains.QualifierWalk(f.Qualification, qualifiers, q => CobolNames.Same(q, f.Report.Name)))];
        return CandidatesOf(hits, static f => f.Entry);
    }

    /// <summary>The report entries a written reference reaches (<see cref="EntriesNamed"/>), each as a fact: its kind, its depth, its
    /// data-name, its report-name and its format (<see cref="Declarations.ReportEntriesNamed"/>).</summary>
    internal List<DeclarationFact> EntryDeclarations(string name, IReadOnlyList<string> qualifiers) =>
        [.. EntriesNamed(name, qualifiers).Select(h => new DeclarationFact(
            h.Entry.IsSumCounter ? DeclarationKind.ReportSumCounter : DeclarationKind.ReportEntry,
            Depth: reports.Depth(h.Report), Spelling: h.Entry.Name, Report: h.Report.Name,
            ReportFormat: h.Entry.Format))];

    /// <summary>The name set's report-entry row (<see cref="NameSet.NearestInNameSet"/>): of the first report entry a written
    /// reference reaches, whether it is a sum counter's and the depth of its report; null when it reaches none.</summary>
    internal (bool SumCounter, int Depth)? NearestEntryDeclaration(string name, IReadOnlyList<string> qualifiers) =>
        EntriesNamed(name, qualifiers) is [var (entryReport, entry), ..] ? (entry.IsSumCounter, reports.Depth(entryReport)) : null;

    /// <summary>⛔ THE ONE LOOKUP OF A WRITTEN NAME AMONG THE REPORT SECTION'S ENTRIES, for the references §2023:13.8.6.2.3 bars:
    /// every named entry of every report this source element can name — its own and the GLOBAL ones of its
    /// containers (<see cref="ReportScope.Visible"/>, ISO §2023:13.18.27.4 GR1/GR2) — that the written <paramref name="qualifiers"/>
    /// reach through the ONE §2023:8.4.2.2.3 SR4 qualifier walk (<see cref="QualifierChains.QualifierWalk"/>, the report-name last,
    /// §2023:8.4.2.2.2 Format 1's file-report-qualifier), narrowed to the nearest declaring source element (§2023:8.4.6.2.1 GR3).
    /// The data division's lookups ask it with the written text they hold; its answers leave the table as facts
    /// (<see cref="EntryDeclarations"/>, <see cref="NearestEntryDeclaration"/>), never as entries.</summary>
    private List<(ReportModel Report, ReportEntry Entry)> EntriesNamed(string name, IReadOnlyList<string> qualifiers)
    {
        var hits = new List<(ReportModel Report, ReportEntry Entry)>();
        foreach (var report in reports.Visible)
            foreach (var entry in report.NamedEntries)
                if (CobolNames.Same(entry.Name, name)
                    && QualifierChains.QualifierWalk(entry.Qualification, qualifiers, q => CobolNames.Same(q, report.Name)))
                    hits.Add((report, entry));
        return reports.NearestInScope(hits, h => h.Report);
    }

    /// <summary>The VARYING counters one report's entries declare, walked in entry order (ISO §2023:13.18.64.3 SR2): each counter's
    /// data-name-1 "shall not be defined elsewhere in the source element, except as data-name-1 in another VARYING clause of an entry
    /// not subordinate to the subject of the current entry".</summary>
    internal VaryingCounterNames VaryingCountersOf(ReportModel model) => new(entries, model);
}
