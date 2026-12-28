// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
//  The bound REPORT SECTION (ISO/IEC 1989:2023 §2023:13.8 report section / §2023:13.14 report description / §2023:13.15 report
//  group description). Each RD becomes a ReportModel: page geometry with the
//  §2023:13.18.39.4 GR3 defaults applied, the CONTROL hierarchy, and the report groups as LINE-clause-built line
//  lists of printable fields. A printable item is carried as a synthetic DataItem (PicInfo + flags, never added
//  to the storage forest, report groups are not data storage): the emitter then renders each SOURCE/VALUE
//  through the one MOVE conversion path (ElementaryMoveConverter.Convert), which is §2023:13.18.53.4 GR1's implicit MOVE.
// ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════

/// <summary>One report description entry (ISO §2023:13.14): identity, owning file (resolved post-build from the FD's
/// REPORT clause, §2023:13.18.46), the §2023:13.18.39.4 page regions (GR3 defaults applied), the §2023:13.18.16 control
/// hierarchy (major→minor; FINAL first when present), the report groups, and the SUM counters.</summary>
public sealed class ReportModel
{
    public required string Name { get; init; }

    /// <summary><see cref="Name"/> as the declaring token wrote it, which a listing prints; null when the word is written as it is spelled.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints: <see cref="WrittenName"/> when the declaring token wrote the word otherwise than its
    /// comparison spelling <see cref="Name"/> (a 2002 stand-in), else <see cref="Name"/>.</summary>
    public string DisplayName => WrittenName ?? Name;

    /// <summary>The report description entry's own source position: the cursor every post-build rule about the report
    /// (<c>ReportResolver.ResolveReports</c>) is reported at when no finer position is known, so an RD diagnostic is never
    /// printed without a file and line.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor At { get; init; }

    /// <summary>Whether a second report description entry of this element writes this report-name and was refused (COBOL4250): the
    /// report-name identifies neither entry, so a statement that names the report is not judged by the clauses of this one.</summary>
    public bool DescribedTwice { get; set; }

    /// <summary>The report file whose FD names this report in a REPORT(S) clause (ISO §2023:13.18.46), resolved
    /// post-build; a report named by no file description entry is a bind error.</summary>
    public FileModel? File { get; set; }

    /// <summary>Some clause of this report carries operand-evaluation steps: a function activation or a §2023:15.4 subscript
    /// temporary store its emitter runs at each evaluation. Set when the clauses bind, before the
    /// first statement; a GENERATE or TERMINATE that can reach such a report is an activation site
    /// (<c>ReportWriterBinder.Presenting</c>).</summary>
    public bool EvaluatesOperandSteps { get; set; }

    /// <summary>True when the RD has a PAGE clause (§2023:13.18.39.4 GR2a, absent ⇒ one page of indefinite length;
    /// the page-fit/advance machinery is then inert).</summary>
    public bool Paged { get; set; }

    // The §2023:13.18.39.4 GR2 page regions (GR3 defaults applied by the binder; meaningful only when Paged).
    public int PageLimit { get; set; }

    /// <summary>Whether an integer of the PAGE clause was refused and reported: one that is not a value the clause admits, or integers that are not
    /// in the ascending order §2023:13.18.39.3 SR6 asks. The page regions are then not known, so no line of a report group is judged by
    /// them: a group told that it does not fit the page would be judged by the very integer that is refused.</summary>
    public bool PageRefused { get; set; }

    /// <summary>The one vertical operand limit: "the page limit, or 9999 if the report is not divided into
    /// pages". The standard writes that sentence for the LINE clause (§2023:13.18.35.3 SR3) and again for the NEXT
    /// GROUP clause (§2023:13.18.37.3 SR1); both screens read it here, with <see cref="VerticalLimitWords"/> naming it
    /// in their diagnostics.</summary>
    public int VerticalLimit => Paged && !PageRefused ? PageLimit : 9999;

    /// <summary>What <see cref="VerticalLimit"/> is, in a diagnostic's words.</summary>
    public string VerticalLimitWords => PageRefused ? "9999, the largest page limit" : Paged ? $"the page limit {PageLimit}"
        : "9999, the limit for a report that is not divided into pages";
    public int Heading { get; set; }
    public int FirstDetail { get; set; }
    public int LastControlHeading { get; set; }
    public int LastDetail { get; set; }
    public int Footing { get; set; }

    /// <summary>The page width: integer-2 of the PAGE clause (ISO §2023:13.18.39.4 GR2b, "the maximum number of print
    /// columns that may be accommodated in any line of the report"), or 999 when it is omitted (GR5, "a value of
    /// 999 is assumed for the page width"). It is the bound of the COLUMN clause's own operands (§2023:13.18.14.3 SR6,
    /// COBOL2710) and of the line the engine places printable items in (§2023:13.18.14.4 GR5, EC-REPORT-PAGE-WIDTH).
    /// Independent of <see cref="Paged"/>: a PAGE clause may give the width alone. Null when the edition gives a report no page
    /// width (<see cref="WiseOwl.Cobol.Runtime.Control.DialectBehavior.ReportPageWidth"/>: ANSI X3.23-1985, whose line is bounded only by the
    /// report file's record, §1985:XIII.3.2.4 GR2): no column rule measures against it then.</summary>
    public int? PageWidth { get; set; }

    /// <summary>The page width the run-time engine is constructed with: <see cref="PageWidth"/>, or
    /// <see cref="WiseOwl.Cobol.Runtime.IO.CobolReport.NoPageWidth"/> for a report that has none.</summary>
    public int EnginePageWidth => PageWidth ?? WiseOwl.Cobol.Runtime.IO.CobolReport.NoPageWidth;

    /// <summary>The PAGE clause wrote integer-2 (so <see cref="PageWidth"/> is the program's, not GR5's default).</summary>
    public bool PageWidthWritten { get; set; }

    /// <summary>§2023:13.18.39.4 GR5's assumed page width (§2002:13.16.37.3 GR5 the same).</summary>
    public const int DefaultPageWidth = 999;

    /// <summary>The report line width: the record size the FD's RECORD clause establishes in any of its three formats
    /// (<see cref="FileModel.RecordClause"/>, upper operand) less the CODE characters, else the widest field extent
    /// (column + image width − 1) over the report (the §2023:13.18.39.4 GR5 page-width default 999 is a maximum, not
    /// a record length). A line wider than this is cut when recorded. Computed post-build.</summary>
    public int LineWidth { get; set; } = 1;

    /// <summary>The RD's CODE clause (ISO §2023:13.18.12), or null: the characters every logical record this report
    /// writes begins with (GR1).</summary>
    public ReportCodeModel? Code { get; set; }

    /// <summary>The RD wrote a CODE clause: true even when its operand was refused, so §2023:13.18.12.3 SR3's "specified
    /// for each report" is asked of what was written and never double-reports a refused operand.</summary>
    public bool CodeWritten { get; set; }

    /// <summary>The CONTROL hierarchy in major→minor order (ISO §2023:13.18.16.4 GR1; FINAL, if present, first, GR2).</summary>
    public List<ReportControlModel> Controls { get; } = [];

    /// <summary>The report group description entries as written, in source order (§2023:13.15): every entry the RD
    /// is followed by, whether or not it produced a line, a printable field or a counter. The screens whose rule
    /// is about what was written (§2023:13.15.3 SR16's PRESENT WHEN operands, the report-section name set) read this
    /// and never the bound products, which exist only for the entries that make one.</summary>
    public IReadOnlyList<ReportEntry> WrittenEntries { get; init; } = [];

    /// <summary>The one list of the data-names this REPORT declares: every written entry that has a
    /// data-name, with the names of the levels above it (<see cref="ReportEntry.Qualification"/>) and whether it
    /// establishes a sum counter. Read off <see cref="WrittenEntries"/> once, because the questions asked of "the report
    /// section's names", which names no ordinary item also carries (§2023:13.18.16.3 SR2, §2023:13.15.3 SR16), which entry a
    /// procedure division or other-section reference reaches (§2023:13.8.6.2.3), whether a word is a sum counter (§2023:8.4.2.3.3
    /// SR8), are about names the programmer declared, never about the bound products (lines, fields, counters), which
    /// exist only for the entries that make one.</summary>
    public IReadOnlyList<ReportEntry> NamedEntries => _namedEntries ??= [.. WrittenEntries.Where(static e => e.Name is not null)];
    private IReadOnlyList<ReportEntry>? _namedEntries;

    /// <summary>The <see cref="NamedEntries"/> by data-name.</summary>
    public NameIndex<ReportEntry> EntriesByName => field ??= new(NamedEntries, static e => e.Name);

    /// <summary>The report groups in declaration order.</summary>
    public List<ReportGroupModel> Groups { get; } = [];

    /// <summary>The <see cref="Groups"/> by data-name.</summary>
    public NameIndex<ReportGroupModel> GroupsByName => field ??= new(Groups, static g => g.Name);

    /// <summary>The SUM terms of OTHER reports that name a detail group of this report in their UPON phrase (§2023:13.18.54.3 SR7;
    /// from 2002, where the detail's report-name qualifier may name any report): a GENERATE of that detail adds each such term's
    /// addends into the other report's counter (§2023:13.18.54.4 GR7c.2), so this report's presentation evaluates their operands.
    /// Recorded when the other report's UPON operands resolve (<c>ReportSumResolver.RecordUponTriggers</c>); read by
    /// <c>ReportValueWalk</c>.</summary>
    public List<ReportSumTerm> UponTriggeredTerms { get; } = [];

    /// <summary>The SUM counters of this report (ISO §2023:13.18.54), one per occurrence, in counter-id order (the
    /// index of a counter in this list is its <see cref="ReportSumModel.Id"/> once the description is bound,
    /// <c>ReportEntryBinder.SealSumCounters</c>).</summary>
    public List<ReportSumModel> Sums { get; } = [];

    /// <summary>The SUM entries of this report, one <see cref="ReportSumFamily"/> per entry containing a SUM clause
    /// (ISO §2023:13.18.54.4 GR1), in the order their counter-id blocks were reserved.</summary>
    public List<ReportSumFamily> SumFamilies { get; } = [];

    /// <summary>The <see cref="SumFamilies"/> by data-name.</summary>
    public NameIndex<ReportSumFamily> SumFamiliesByName => field ??= new(SumFamilies, static f => f.Name);

    /// <summary>Every entry of this report that carries a value a rolled total can add (ISO §2023:13.18.54.4 GR6): the
    /// SUM entries (<see cref="SumFamilies"/>' families, the same objects) and the entries with a SOURCE or VALUE
    /// clause, printable or not. The one list SUM data-name-1 (§2023:13.18.54.3 SR4) is resolved against.</summary>
    public List<ReportEntryFamily> EntryFamilies { get; } = [];

    /// <summary>The <see cref="EntryFamilies"/> by data-name.</summary>
    public NameIndex<ReportEntryFamily> EntryFamiliesByName => field ??= new(EntryFamilies, static f => f.Name);

    /// <summary>The occurrences of those entries, report-wide in binding order: the rows the procedure-phase binder
    /// gives a value and the emitter a presence slot (<see cref="ReportItemOccurrence"/>).</summary>
    public List<ReportItemOccurrence> ItemOccurrences { get; } = [];

    /// <summary>The data-names the report's VARYING clauses define (§2023:13.18.64.3 SR2), once per written entry (a
    /// repeating entry's replays share one declaration) each with where its declaring word stands, the site of a diagnostic
    /// about it. Filled by <c>ScreenReportVaryingClauses</c>, which asks SR2's
    /// "not defined elsewhere in the source element" of each name once the whole source element is described;
    /// <see cref="HasVarying"/> is what the FLAG-02 pass asks.</summary>
    public OrderedDictionary<string, DiagnosticCursor> VaryingNames { get; } = new(CobolNames.Comparer);

    /// <summary>The report writes a VARYING clause somewhere (§2023:13.18.64), including a group entry's, which no
    /// printable field of its own carries.</summary>
    public bool HasVarying => VaryingNames.Count > 0;

    /// <summary>This report's index within its program unit: backs the emitted engine field name
    /// (<c>__RPT_{CsIndex}</c>).</summary>
    public int CsIndex { get; set; }

    /// <summary>A compilation-unique identity (drawn from the declaring unit's disjoint uid band). It names the
    /// members every program that can see this report emits for it: the §2023:14.9.49.4 GR4 USE BEFORE REPORTING
    /// selector in particular, whose name must agree between a contained program and its containers.</summary>
    public required int Uid { get; init; }

    /// <summary>The RD entry specifies the GLOBAL clause (ISO §2023:13.18.27.3 SR1e): the report-name is a global
    /// name, and so is every data-name subordinate to it (§2023:13.18.27.4 GR1) (its report groups and its sum
    /// counters) visible to every program the declaring program contains, directly or indirectly (GR2).</summary>
    public bool IsGlobal { get; set; }

    /// <summary>This report's PAGE-COUNTER as a data item (ISO §2023:8.4.3.15.4 GR1, "temporary unsigned integer
    /// data items of class and category numeric, which are maintained for each report"): the implicitly-defined
    /// register a procedure division receiving reference resolves to (§2023:8.4.3.15.3 SR1). Off
    /// ByName/Roots like the SUM counter's register and the OCCURS DYNAMIC CAPACITY register: its value is the
    /// engine's, so it allocates no storage. LINE-COUNTER has no such register: SR3 bars it from the receiving
    /// side, and the sending side of both counters is <c>BoundReportCounterRef</c>.</summary>
    public required DataItem PageCounterRegister { get; init; }
}
