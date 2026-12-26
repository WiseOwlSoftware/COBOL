// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Editions;

/// <summary>
/// ⛔ <b>THE REPORT SECTION'S COUNTERS AS REFERENCE OPERANDS</b> (DESIGN-architecture-review §8.3 (4)): the
/// resolver half that turns a written name into a <see cref="ReportSumCounterPlace"/> (ISO §2023:13.18.54.4 GR5 — "the data-name
/// is the name of the sum counter, not the name of the associated printable item"; GR12 lets procedure division statements
/// alter it). A SUM counter is an implicitly defined VIEW over the report engine's counter, in no name table, so it is
/// resolved BEFORE ordinary name lookup like the CAPACITY register and EXCEPTION-OBJECT are (<see cref="ReferenceResolver"/>'s
/// identification step asks <see cref="SumCounterFor"/> after them).
/// <para>The other counters of the report writer — the LINAGE-COUNTER of the I-O control system (§2023:8.4.3.14) and a report's
/// LINE-COUNTER and PAGE-COUNTER (§2023:8.4.3.15) — are runtime-sourced registers, never a Place: the identification step stops
/// at them (<c>SpecialRegister</c>, <see cref="DeferredShape.UnroutedSpecialRegister"/>) and the statement binder routes
/// them to <c>BoundLinageCounterRef</c> / <c>BoundReportCounterRef</c>, so this type holds no arm for them.</para>
/// </summary>
internal sealed class CounterResolver(ReferenceResolver refs, DataBinder data)
{
    /// <summary>The <see cref="ReportSumCounterPlace"/> for a reference to a REPORT SECTION sum counter (ISO
    /// §2023:13.18.54.4 GR5 — the data-name written after the level number of an entry containing a SUM clause "is the
    /// name of the sum counter, not the name of the associated printable item"; GR12 — "It is permissible for
    /// procedure division statements to alter the content of sum counters"), or null when the name is not a sum
    /// counter.
    /// <para>⛔ A SUM COUNTER HAS ITS REAL HIERARCHY. §2023:8.4.2.2.3 SR4 — "Each data-name-2 shall be the
    /// name associated with a level number to which the item being qualified is subordinate" — and a SUM entry is
    /// always subordinate to its 01 report group (and to any group entry between), so the covered spelling is
    /// <c>counter [ OF group-entry ]… [ OF report-name ]</c>: every named level above the entry, inner → outer
    /// with gaps allowed, the report-name last as §2023:8.4.2.2.2 Format 1's file-report-qualifier. The walk is the ONE
    /// <c>QualifierChains.QualifierWalk</c> a data item's own ancestors go through, over
    /// <see cref="ReportSumModel.Qualification"/>. (The model it replaced — "a level-01-free item whose only
    /// available qualifier is its report" — was false, so `TOT OF CF1` was refused and two same-named counters
    /// of one report could not be told apart.) A reference-modified counter is a counter reference like any other
    /// and takes the ordinary reference-modification tail after its subscripts.</para>
    /// <para>⛔ A REPEATING ENTRY'S COUNTER IS A TABLE. Its occurrences are a
    /// <see cref="ReportSumFamily"/> whose register carries one OCCURS level per repetition vehicle, so the written
    /// subscripts go through the ONE <see cref="ReadSubscripts"/> — §2023:8.4.2.3.3 SR3's count, SR5's "Each table
    /// element reference shall be subscripted" (an unsubscripted reference to a multiple COLUMN counter would
    /// alter all of its occurrences at once) and SR4's index-name association — and the place carries the rendered
    /// subscripts the engine turns into the occurrence's counter id at run time.</para>
    /// <para>⛔ TWO ENTRIES MAY LEGALLY CARRY ONE NAME (GR1): §2023:8.4.2.2.1's uniqueness requirement
    /// is about a REFERENCE, so the collision is diagnosed HERE, where a reference exists, and never by dropping
    /// a declaration.</para></summary>
    internal RefResolution? SumCounterFor(Core.DataReferenceContext dref, bool report)
    {
        if (SumCounterFamilyFor(dref, report) is not ({ } rep, { } family)) return null;
        var written = ReferenceResolver.ReadWritten(dref);
        string name = dref.cobolWord().GetText();
        // §2023:8.4.3.3.3 SR3 — the count screen every identifier entry runs (ScreenRefModCount), asked of the counter too.
        if (!refs.RefMods.ScreenRefModCount(written.RefModCount, dref, name)) return RefResolution.Refused(WrittenSource.Of(dref));
        if (refs.Subscripts.ReadSubscripts(dref, family.Register, written.SubscriptGroup, out var indexExprs) is { } refusal)
            return refusal;
        var counter = SumCounterPlace(rep, family, indexExprs);
        if (written.RefModCount == 0) return RefResolution.Resolved(counter, "");
        // ⛔ A REFERENCE-MODIFIED COUNTER TAKES THE ONE REFERENCE-MODIFICATION TAIL, after its
        // subscripts like every item: §2023:8.4.3.3.3 SR1 admits "a numeric data item of usage display or national", and the
        // counter's register IS one (PicInfo.SumCounterItem — GR1 states no usage, so DISPLAY is the implementor's
        // determination, docs/CONFORMANCE.md A.4.11). The same admission (ReadScreenedRefMod) and the same view
        // (RefModView: the counter's DISPLAY character image, GR1's digits) as every other numeric item. This used
        // to return null here, which sent the reference to ordinary resolution, where a sum counter is not in
        // ByName: COBOL1639 "'CF-T(1:2)' is not defined", naming a rule the program had not broken.
        if (refs.RefMods.ReadScreenedRefMod(dref, written, counter.Item, out var refModRefusal) is not { } spec) return refModRefusal;
        return refs.RefMods.RefModView(counter.Item, counter, spec) is { } view
            ? RefResolution.Resolved(view, "")
            : RefResolution.Deferred(DeferredShape.NumericRefModSubstrate, WrittenSource.Of(dref));
    }

    /// <summary>The place of one counter occurrence of <paramref name="family"/>: its rendered one-based subscripts
    /// (outermost first; empty for a non-repeating entry, whose one counter is <see cref="ReportSumFamily.BaseId"/>).
    /// The ONE construction of a procedure-division sum counter place — the ordinary reference and the table(ALL)
    /// intrinsic argument (§2023:15.3) both build through it.</summary>
    internal ReportSumCounterPlace SumCounterPlace(ReportModel report, ReportSumFamily family, IReadOnlyList<Position> indexExprs) =>
        new(report.CsIndex, family.BaseId, family.Register, data.State.Reports.Depth(report), indexExprs);

    /// <summary>The CURRENT range of level <paramref name="level"/> (outermost first) of a repeating sum counter, for
    /// a table(ALL) argument (ISO §2023:15.3): an enclosing repetition with the DEPENDING phrase ranges over
    /// §2023:13.18.38.4 GR13's count ("the range of values is determined by the object of the OCCURS DEPENDING ON
    /// clause"); every other level over its extent. The twin of <see cref="CurrentOccurrenceCount"/>, whose data
    /// division OCCURS DEPENDING has GR7's clamp and EC-BOUND-ODO instead. Null when data-name-1
    /// cannot be addressed.</summary>
    internal AllCount? SumCounterOccurrenceCount(ReportSumFamily family, int level) =>
        level < family.Repetitions.Count && family.Repetitions[level] is { DependingItem: { } dn } spec
            ? (refs.Places.ResolveOccurrence(dn, spec.DependingOccurrence) is { } depending ? new AllCount.ReportDepending(depending, spec.Min, spec.Max) : null)
            : new AllCount.Fixed(family.Extents[level]);

    /// <summary>The SUM ENTRY a reference names — <see cref="SumCounterFor"/>'s name-and-qualifier half, shared with
    /// the table(ALL) intrinsic argument so both ask it in the same order relative to ordinary lookup (a counter
    /// first, unless the qualifiers reach no counter and an ordinary item answers them). Null when the name is no
    /// counter's, when an ordinary item answers the qualifiers, or when the reference was diagnosed (no counter
    /// is subordinate to the qualifiers; two counters are; a counter and an ordinary data item of the same source
    /// element are, the counters and the ordinary items being ONE §2023:8.4.2.2.3 SR1 candidate set).</summary>
    internal (ReportModel Report, ReportSumFamily Family)? SumCounterFamilyFor(Core.DataReferenceContext dref, bool report)
    {
        // §2023:13.18.53.3 SR4 — inside a report's own clauses the only sum counters a SOURCE operand may name are those "defined in
        // the current report", so a homonym of another report is no candidate: the reference is unambiguous by the rule
        // and never needs a qualifier to say so. §2023:8.4.6.2.1 GR3 — a counter of a report this source
        // element declares hides a same-named counter of a container's GLOBAL report; only candidates of the NEAREST
        // declaring element can be ambiguous. Both are the ONE lookup's (SymbolTable.Identify, NameClass.SumCounter), which reads
        // the written name and its qualifiers from the reference and the enclosing report from its site.
        if (data.Symbols.Identify(dref, NameClasses.SumCounter, report, reportSite: refs.ReportSite)?.Symbol
            is not { Hits: var matches }) return null;
        List<string> qualifiers = ReferenceResolver.ReadWritten(dref).Qualifiers;
        var written = WrittenQualifiedName.OfRead(dref, qualifiers);
        string name = written.Name;
        if (matches.Count == 0)
        {
            // The qualifiers reach no counter of this name. When an ORDINARY item of the name does answer them
            // (`TOT OF WS-GROUP`, the counter's name reused as a data item), the reference is that item's and
            // resolution carries on; otherwise the name IS a sum counter and the ordinary resolver would only say
            // "not defined", so name the real rule (§2023:8.4.2.2.2 / §2023:8.4.2.2.3 SR4).
            if (data.Symbols.IdentifyDataName(written, report: false).Single is not null) return null;
            if (report && refs.ReportOnce(dref))
                data.Edition.Error(DiagnosticCatalog.ReportSumCounterReference, $"'{WrittenSource.Of(dref)}': '{name}' is a sum counter "
                    + $"({data.Edition.Edition.CiteRule("§1985:XIII.3.19.4 GR5", "§2023:13.18.54.4 GR5",
                        y2002: "§2002:13.16.52.3 GR5",
                        y2014: "§2014:13.18.54.3 GR5")}), "
                    + "but none is subordinate to the qualifiers written — a sum counter is "
                    + "qualified by the data-names of the report group description entries above it, innermost "
                    + "first, and by the report-name last ("
                    + data.Edition.Edition.CiteRule("§1985:XIII.3.19.3 SR5", "§2023:8.4.2.2.3 SR4, §2023:8.4.2.2.2 Format 1",
                        y2002: "§2002:8.4.1.1.2 SR4, §2002:8.4.1.1.1 Format 1", y2014: "§2014:8.4.1.1.2 SR4, §2014:8.4.1.1.1 Format 1") + ").");
            return null;
        }
        // §2023:8.4.6.2.1 GR3b ACROSS NAME CLASSES: a counter of a container's GLOBAL report
        // is a global name of THAT container (§2023:13.18.27.4 GR1), so a same-spelled name a NEARER source element
        // declares — this element's own or a nearer container's GLOBAL data item, condition-name, index-name, file-name or
        // report-name — is the referenced item, and ordinary resolution takes it. A qualified reference is hidden only by a
        // nearer data item its qualifiers reach: qualification is applied over the whole set first (§1985:X.1.3.8.2 GR1, GR2),
        // so `TOT OF CFG` in a program that declares its own TOT names the container's counter (ReportNames.InheritReport keeps every counter and this is
        // the one place a nearer declaration hides one). Every candidate
        // left shares one report depth.
        int counterDepth = data.State.Reports.Depth(matches[0].Report);
        if (counterDepth > 0
            && (qualifiers.Count == 0
                ? data.Symbols.Declared.DeclaredNearerThan(name, counterDepth)
                : data.Symbols.IdentifyDataName(written, report: false).Single is { } nearer
                  && data.State.Forest.DeclaringDepth(nearer) < counterDepth))
            return null;
        // ⛔ THE COUNTER IS ONE CANDIDATE AMONG ALL THE DATA-NAMES OF ITS SPELLING. §2023:13.18.54.4 GR5 makes a
        // SUM entry's data-name the name of its sum counter, so the counter is a data-name like the ordinary data items
        // of the same source element, and §2023:8.4.2.2.3 SR1 — "For each non unique user-defined name that is explicitly
        // referenced, uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity of
        // reference" — counts them TOGETHER. The ordinary items asked about are the ones the SAME written qualifiers
        // reach in the SAME source element as the counters (§2023:8.4.6.2.1 GR3): the one candidate set
        // the table's SymbolTable.IdentifyDataName, which the ordinary lookup reads too.
        // Asking only the counters, as this method did, let the counter win every collision with a WORKING-STORAGE item
        // that had no qualifier to tell them apart: a MOVE to the name altered the report total, silently.
        var ordinary = data.Symbols.IdentifyDataName(written, report: false)
            .Where(item => data.State.Forest.DeclaringDepth(item) == counterDepth);
        // ⛔ THE COUNT AND ITS DISPOSITION ARE THE ONE VERDICT'S (ReferenceUniqueness.UniqueOrReportAmbiguous): this method
        // builds the candidate set and supplies the words, built only for a report. An ambiguity is reported once per written
        // reference (ReportOnce).
        if (ordinary.Count == 0)
        {
            // Counters only: §2023:13.18.54.4 GR1 gives each entry its own counter, so two entries of the name are two candidates.
            // Under --permissive the verdict warns and takes the first-declared counter.
            var families = matches.Select(m => m.Family).ToList();
            var counters = new NameCandidates<ReportSumFamily>(families);
            bool reportIt = report && counters.Count > 1 && refs.ReportOnce(dref);
            return data.Uniqueness.UniqueOrReportAmbiguous(counters, "", WrittenSource.Of(dref), out _, reportIt,
                    reportIt ? AmbiguityWording.SumCounters(data.Edition.Edition, families) : null)
                is { } family ? matches.First(m => ReferenceEquals(m.Family, family)) : null;
        }
        // Counters AND ordinary items of the tier: the set is the ordinary items with the counters counted beside them as REPORT
        // SECTION entries, in the order of declaration (the report section follows every section that declares an ordinary item),
        // so the first-declared candidate --permissive takes is a data item and the reference is that item's. Null either way:
        // refused here, or handed to ordinary resolution, whose own --permissive warning (NameResolution.DataItemNamed) is the one
        // this reference gets.
        bool reportBoth = report && !data.Edition.Permissive && refs.ReportOnce(dref);
        data.Uniqueness.UniqueOrReportAmbiguous(ordinary.WithReportEntries(matches.Count), "", WrittenSource.Of(dref), out _, reportBoth,
            reportBoth
                ? new AmbiguityWording(DiagnosticCatalog.ReportSumCounterReference, "a sum counter or data item",
                    $"'{name}' is the name of {(matches.Count == 1 ? "a sum counter" : $"{matches.Count} sum counters")} "
                    + $"({data.Edition.Edition.CiteRule("§1985:XIII.3.19.4 GR5", "§2023:13.18.54.4 GR5",
                        y2002: "§2002:13.16.52.3 GR5",
                        y2014: "§2014:13.18.54.3 GR5")}) "
                    + $"and of {(ordinary.Count == 1 ? "a data item" : $"{ordinary.Count} data items")} the written qualifiers also reach",
                    AmbiguityWording.SumCounterRemedy)
                : null);
        return null;
    }

    /// <summary>Resolve a LINAGE-COUNTER reference to its file (ISO §2023:8.4.3.14): in the grammar alternative
    /// <c>LINAGE_COUNTER counterQualifier?</c> the qualifier's word is the file-name. Unqualified, the
    /// register resolves only when exactly ONE file has a LINAGE clause — with several, qualification is
    /// required (§2023:8.4.2.2.3 SR8). Null (the caller binds a loud error) for no/an ambiguous match,
    /// with a bind-time diagnostic naming the rule.</summary>
    internal FileModel? LinageFileOf(Core.DataReferenceContext dref)
    {
        // ⛔ §2023:8.4.3.14.3 SR1 — "LINAGE-COUNTER may be referenced only in procedure division statements". The report
        // section's clause expressions (SOURCE, PRESENT WHEN, SUM, VARYING) bind through THIS binder with the report in
        // scope, and this is the ONE producer of the LINAGE-COUNTER operand, so one test here refuses every such position
        // — present and future — by BINDING CONTEXT; before it, `SOURCE LINAGE-COUNTER + 1` and `PRESENT WHEN
        // LINAGE-COUNTER > 1` bound and read the live counter.
        if (refs.EnclosingReport is { } report)
        {
            DataNameOperands.ReportLinageCounterOutsideProcedure(data.Edition, dref, $"RD '{report.DisplayName}': clause operand", WrittenSource.Of(dref));
            return null;
        }
        if (dref.counterQualifier()?.cobolWord() is { } q)   // qualified: LINAGE-COUNTER OF/IN file-name
        {
            using var atQualifier = data.Edition.At(q);
            // Two causes, two messages: a qualifier this program cannot see is a question of the name's
            // scope, never of a LINAGE clause the file may well have.
            // The file-name is a QUALIFIER here: a nearer declaration of its spelling does not hide it (§1985:X.1.3.8.2 GR1, NameReach.Qualifier).
            var identified = data.Symbols.IdentifyFile(q, report: true, NameReach.Qualifier);
            if (data.Symbols.Files.LinageCounterFileNamed(q.GetText()) is { } counted) return counted;
            if (identified is not { } named)
            {
                // A visible name of the WRONG KIND is a fault of the kind, never of the scope.
                string? declaredAs = DeclaredAsOtherThan(q, DeclarationKind.FileName);
                if (declaredAs is not null)
                    data.Edition.Error(DiagnosticCatalog.FileKeyClauseRule, $"LINAGE-COUNTER OF '{q.GetText()}': '{q.GetText()}' "
                        + $"is declared as {declaredAs}, and only the file-name of a file whose file description "
                        + $"entry contains a LINAGE clause can qualify LINAGE-COUNTER ({EditionInfo.Designated(LinageCounterRule)})");
                else
                    data.Edition.Error(DiagnosticCatalog.FileKeyClauseRule, $"LINAGE-COUNTER OF '{q.GetText()}': '{q.GetText()}' "
                        + "names no file this program can reference — a file-name declared in another program is referenced here "
                        + "only when it is global, its file description entry specifying the GLOBAL clause ("
                        + data.Edition.Edition.CiteRule("§1985:II.6.2.1", "§2023:8.4.6.2.1", y2002: "§2002:8.4.5.1", y2014: "§2014:8.4.5.1") + ")");
            }
            // A LINAGE clause of the file that was refused where the file is described is the one report of it.
            else if (!(named.LinageWritten && data.Edition.NoteCauseReportedAtEntry(named)))
                data.Edition.Error(DiagnosticCatalog.FileKeyClauseRule, $"LINAGE-COUNTER OF '{q.GetText()}': the qualifier shall name a "
                    + $"file whose file description entry contains a LINAGE clause, and the entry of '{named.DisplayName}' has none "
                    + $"({EditionInfo.Designated(LinageCounterRule)})");
            return null;
        }
        // The counters of the set of names, not of the program's own FD list: it carries the
        // containers' GLOBAL FDs too (§2023:13.18.27.4 GR1), so a contained program whose only LINAGE file is the
        // container's GLOBAL one resolves the unqualified register instead of drawing COBOL0864; two
        // visible LINAGE files — own plus inherited — still require qualification (§2023:8.4.2.2.3 SR8).
        var linageFiles = data.Symbols.Files.LinageCounterFiles.ToList();
        // ⛔ Before 2014 the count is the source element's OWN entries: §1985:IV.4.3.8.1 SRL2.8 and §2002:8.4.1.1.2 SR6 qualify
        // LINAGE-COUNTER only "if more than one file description entry containing a LINAGE clause has been specified in the
        // source" program/element (§2002:4, definition 4.172: a source element excludes its contained source units), and a program's
        // reference is "to the object which that program describes" (§1985:X.1.3.8). The visible-set count ("may be referenced
        // within the source element", §2014:8.4.1.1.2 SR8 / §2023:8.4.2.2.3 SR8) begins in 2014, so below it a program with LINAGE
        // files of its own counts those, and one with none takes the NEAREST containing program that declares a GLOBAL LINAGE file
        // (§1985:X.1.3.8.2 GR3b.1: "The object in program A if the name is declared in program A"; the GLOBAL file's counter is a
        // global name, §1985:X.4.2.4 GR1, so the nearer program's object is the one referenced), as ReportOf does through
        // Reports.NearestInScope. That nearest program's own count then decides the qualification.
        if (!data.Edition.Edition.LinageCounterCountsEveryVisibleFile)
        {
            var own = data.Symbols.Files.OwnFiles.Where(f => f.Linage is not null).Distinct().ToList();
            linageFiles = own.Count > 0 ? own : NearestContainerLevel(linageFiles);
        }
        if (linageFiles.Count == 1) return linageFiles[0];
        if (linageFiles.Count == 0
            && data.Edition.NoteCauseReportedAtEntry(data.Symbols.Files.FilesOfContainingChain.Where(f => f.LinageWritten && f.Linage is null))) return null;
        data.Edition.Error(DiagnosticCatalog.LinageCounterWithoutLinage, linageFiles.Count == 0
            ? data.State.Inherited.ContainerLocalFiles.FirstOrDefault(f => f.Linage is not null) is { } local
                ? $"LINAGE-COUNTER referenced, but no file described in this program has a LINAGE clause, and the file '{local.DisplayName}' of a "
                  + "containing program, which has one, is not GLOBAL: its LINAGE-COUNTER is a name of the containing program alone ("
                  + data.Edition.Edition.CiteRule("§1985:X.4.2.4 GR1", "§2023:8.4.6.2.6", y2002: "§2002:8.4.5.1.5", y2014: "§2014:8.4.5.1.5")
                  + "). Specify the GLOBAL clause in the file description entry of that file to reference it here"
                : $"LINAGE-COUNTER referenced, but no file description entry contains a LINAGE clause ({EditionInfo.Designated(LinageCounterRule)}: "
                  + "the register is generated by the presence of a LINAGE clause)"
            : "unqualified LINAGE-COUNTER with more than one LINAGE file: qualify by file-name ("
              + UnqualifiedLinageCounterRule(data.Edition.Edition));
        return null;
    }

    /// <summary>What the counter qualifier <paramref name="q"/> IS declared as when it is a visible name of a kind other than
    /// <paramref name="qualifyingKind"/>, the one kind that may qualify the counter, or null when no such name is visible (the fault is then
    /// the name's scope, the GLOBAL explanation). ⛔ ONE QUESTION, whichever kind the caller wants: the name set's ranking of every class
    /// (<see cref="Declarations.NearestDeclaration"/>, as declared, so a class added to the set is covered with no arm here) and then
    /// the procedure-names, which are a disjoint set of their own (§1985:IV.4.2.2.1.1).</summary>
    private string? DeclaredAsOtherThan(Core.CobolWordContext q, DeclarationKind qualifyingKind) =>
        data.Symbols.Declared.NearestDeclaration(q.GetText(), []) is { } fact
            ? fact.Kind == qualifyingKind ? null : fact.ClassPhrase(data.Edition.Edition)
            : data.Symbols.DeclaresProcedureName(q.GetText()) ? "a procedure-name (a paragraph-name or section-name)" : null;

    /// <summary>"A LINAGE-COUNTER is generated by the presence of a LINAGE clause", in the edition in force (kb/Work PB4950).</summary>
    private string LinageCounterRule => data.Edition.Edition.Cite(
        "§1985:VII.3.7.4 GR9", "§2023:13.18.34.4 GR7", y2002: "§2002:13.16.32.3 GR7", y2014: "§2014:13.18.34.3 GR7");

    /// <summary>Of the inherited GLOBAL files <paramref name="candidates"/>, those declared by the nearest containing program
    /// (smallest <see cref="InheritedGlobals.FileDepth"/>): the file-name twin of <see cref="ReportScope.NearestInScope{T}"/>.</summary>
    private List<FileModel> NearestContainerLevel(List<FileModel> candidates)
    {
        var inherited = data.State.Inherited;
        int nearest = candidates.Count == 0 ? 0 : candidates.Min(inherited.FileDepth);
        return candidates.Where(f => inherited.FileDepth(f) == nearest).ToList();
    }

    /// <summary>⛔ THE ONE RESOLUTION OF A COUNTER REFERENCE TO ITS REPORT, read by the SENDING
    /// (<c>ReportWriterBinder.CounterExpr</c>) and RECEIVING (<c>ReportWriterBinder.CounterPlace</c>) directions alike: the OF/IN
    /// <c>cobolWord</c> is the report-name qualifier (ISO §2023:8.4.3.15.3 SR2 / §2023:8.4.2.2), and an unqualified counter
    /// resolves only when the program has exactly one report. Null — with the diagnostic already raised — when
    /// the qualifier names no report, when no report description entry exists, or when an unqualified reference
    /// is ambiguous. Written once so a program cannot be told the qualification rule on one side of a statement
    /// and a different one on the other.</summary>
    internal ReportModel? ReportOf(Core.DataReferenceContext dref)
    {
        string reg = dref.PAGE_COUNTER() is not null ? "PAGE-COUNTER" : "LINE-COUNTER";
        if (dref.counterQualifier()?.cobolWord() is { } q)   // qualified: COUNTER OF/IN report-name
        {
            using var atQualifier = data.Edition.At(q);
            // The report-name is a QUALIFIER here: a nearer declaration of its spelling does not hide it (§1985:X.1.3.8.2 GR1, NameReach.Qualifier).
            if (data.Symbols.IdentifyReport(q, report: true, NameReach.Qualifier) is { } named) return named;
            // A visible name of ANOTHER KIND (a file-name, a data-name, a condition-name, an index-name, a paragraph-name) cannot qualify a
            // counter: the fault is the kind of name, never its scope (asked without recording an occurrence,
            // the name is not a reference to it).
            if (DeclaredAsOtherThan(q, DeclarationKind.ReportName) is { } declaredAs)
            {
                data.Edition.Error(DiagnosticCatalog.ReportCounterQualification, $"{reg} OF '{q.GetText()}': '{q.GetText()}' "
                    + $"is declared as {declaredAs}, and only a report-name can qualify " + reg + " ("
                    + $"{EditionInfo.Designated(CounterQualificationRule(reg))}"
                    + data.Edition.Edition.Cite("; §1985:XIII.3.5.3 SR3 — \"Report-name-1 is the highest permissible qualifier\"", "", y2002: "", y2014: "") + ")");
                return null;
            }
            // The qualifier names no report this program can see: a report-name declared in another program is referenced here
            // only when it is global, its report description entry specifying the GLOBAL clause, so the fault is the name's
            // scope and not a qualifier that fails to name a report description entry (LinageFileOf makes the same check for a file).
            data.Edition.Error(DiagnosticCatalog.ReportCounterQualification, $"{reg} OF '{q.GetText()}': '{q.GetText()}' "
                + "names no report this program can reference — a report-name declared in another program is referenced here "
                + "only when it is global, its report description entry specifying the GLOBAL clause ("
                + data.Edition.Edition.CiteRule("§1985:II.6.2.1", "§2023:8.4.6.2.2", y2002: "§2002:8.4.5.1.1", y2014: "§2014:8.4.5.1.1")
                + "); a counter of a DIFFERENT report is referenced \"qualified explicitly by the report-name associated with the "
                + $"different report\" ({EditionInfo.Designated(CounterQualificationRule(reg))}"
                + data.Edition.Edition.Cite("", "; the qualification requirements for the counters are those of §2023:8.4.2.2, §2023:8.4.3.15.3 SR2",
                    y2002: "; the qualification requirements for the counters are those of §2002:8.4.1.1, §2002:8.4.2.14.2 SR2",
                    y2014: "; the qualification requirements for the counters are those of §2014:8.4.1.1, §2014:8.4.2.15.2 SR2")
                + ")");
            return null;
        }
        // §2023:8.4.2.2.3 SR9/SR10 — "In the report section, an unqualified reference to the [LINE-COUNTER | PAGE-COUNTER] is
        // qualified implicitly by the name of the report in whose report description entry the reference is made": the
        // enclosing RD answers, whatever number of reports the program has.
        if (refs.EnclosingReport is { } enclosing) return enclosing;
        // §2023:8.4.6.2.5 — the counters of a GLOBAL report are global; §2023:8.4.6.2.1 GR3 — the nearest declaring
        // source element's reports hide a container's, so "exactly one report" is asked of the nearest ones.
        var nearest = data.State.Reports.NearestInScope(data.State.Reports.Visible, r => r);
        if (nearest.Count == 1) return nearest[0];
        data.Edition.Error(DiagnosticCatalog.ReportCounterQualification, nearest.Count == 0
            ? data.State.Inherited.ContainerLocalReport is { } local
                ? $"{reg} referenced, but no report is described in this program, and the report '{local.DisplayName}' of a containing program "
                  + $"is not GLOBAL: its {reg} is a name of the containing program alone ("
                  + data.Edition.Edition.CiteRule("§1985:X.4.4.4 GR1", "§2023:8.4.6.2.5", y2002: "§2002:8.4.5.1.4", y2014: "§2014:8.4.5.1.4")
                  + "). Specify the GLOBAL clause in the report description entry of that report to reference it here"
            : $"{reg} referenced, but the program has no report description entry ("
              + data.Edition.Edition.Cite(reg == "PAGE-COUNTER" ? "§1985:XIII.1.2.2" : "§1985:XIII.1.2.3", "ISO §2023:8.4.3.15.1",
                  y2002: "ISO §2002:8.4.2.14",
                  y2014: "ISO §2014:8.4.2.15")
              + " — the counters are generated per report)"
            : $"unqualified {reg} with more than one report description entry: {reg} shall be qualified each time it is "
              + $"referenced in the procedure division if more than one report description entry is specified in the "
              + $"source element ({EditionInfo.Designated(CounterQualificationRule(reg))})");
        return null;
    }

    /// <summary>The syntax rule that qualifies the register <paramref name="reg"/> — one rule per counter, written as
    /// the standard writes it (§2023:8.4.2.2.3 SR9 for LINE-COUNTER, SR10 for PAGE-COUNTER; §1985:IV.4.3.8.1 SRL2.9 and SRL2.10).</summary>
    private string CounterQualificationRule(string reg) => reg == "PAGE-COUNTER"
        ? data.Edition.Edition.Cite("§1985:IV.4.3.8.1 SRL2.10", "§2023:8.4.2.2.3 SR10", y2002: "§2002:8.4.1.1.2 SR8", y2014: "§2014:8.4.1.1.2 SR10")
        : data.Edition.Edition.Cite("§1985:IV.4.3.8.1 SRL2.9", "§2023:8.4.2.2.3 SR9", y2002: "§2002:8.4.1.1.2 SR7", y2014: "§2014:8.4.1.1.2 SR9");

    /// <summary>The unqualified LINAGE-COUNTER rule by edition: 2014 and 2023 number it §2023:8.4.2.2.3 SR8, 2002 its SR6, 1985
    /// its SRL2.8 (kb/Work PB4950).</summary>
    private static string UnqualifiedLinageCounterRule(EditionInfo edition)
    {
        const string from2014 = "ISO §2023:8.4.2.2.3 SR8)";
        return edition.Cite("§1985:IV.4.3.8.1 SRL2.8)", from2014, y2002: "ISO §2002:8.4.1.1.2 SR6)", y2014: from2014);
    }
}
