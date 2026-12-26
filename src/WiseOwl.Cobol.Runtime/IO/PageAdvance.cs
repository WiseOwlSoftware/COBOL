// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The page model and the print device of one report: LINE-COUNTER and PAGE-COUNTER (ISO §2023:8.4.3.15), the page
/// regions the placement reads (§2023:13.18.39.4), where the current page stands (its first body group, its report
/// heading and page footing, the NEXT GROUP save location and the WITH RESET request of §2023:13.18.37.4), the page
/// feed of §2023:14.9.16.4 GR6b to GR6e, and the physical device: the lines held back while a later line of the
/// page can still be printed on or above them (§2023:13.18.35.4 GR3, GR7) and the records of the page. It writes the report file through
/// <see cref="CobolFile.WriteAdvancing"/> (a print-control stream), one record for each line of the page, an unoccupied line
/// included, so the records of a report are its pages whatever other report of the file prints between them.
/// <see cref="_physLine"/> is the line of the last record, independently of LINE-COUNTER, because a NEXT GROUP clause moves
/// LINE-COUNTER without printing (§2023:8.4.3.15.4 GR4, §2023:13.18.37.4). An owned collaborator of <see cref="CobolReport"/>; the group presentation
/// decides each line's number and this places it (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class PageAdvance(string fileName, bool paged, int pageLimit, int heading, int firstDetail, int footing)
    : IPrintLineHolder
{
    private readonly string _fileName = fileName;   // the emit-qualified connector name ("PROG::FILE")

    /// <summary>PAGE clause present (§2023:13.18.39.4 GR2a — absent ⇒ one page of indefinite length).</summary>
    internal bool Paged { get; } = paged;

    /// <summary>The PAGE LIMIT integer: the last line of a page (§2023:13.18.39.4 GR2a: integer-1 "defines the last line position on each page").</summary>
    internal int PageLimit { get; } = pageLimit;

    /// <summary>The FOOTING integer (§2023:13.18.39.4 GR2, binder-supplied GR3 default).</summary>
    internal int Footing { get; } = footing;

    /// <summary>The regions the one line placement reads (<see cref="ReportLinePlacement"/>).</summary>
    internal ReportPageRegions Regions { get; } = new(paged, heading, firstDetail, footing);

    /// <summary>The report's LINE-COUNTER (ISO §2023:8.4.3.15): an unsigned integer; 0 after INITIATE (GR3), set to
    /// each line's number as it is printed (§2023:13.18.35.4 GR6), reset to 0 at every page advance (GR3).</summary>
    internal long LineCounter { get => _lineCounter; set => _lineCounter = value & CounterMask; }
    private long _lineCounter;

    /// <summary>The report's PAGE-COUNTER (ISO §2023:8.4.3.15): 1 after INITIATE (GR2), +1 at each page advance.
    /// ⛔ SET BY THE PROCEDURE DIVISION TOO — see <see cref="CobolReport.SetPageCounter"/>.</summary>
    internal long PageCounter { get => _pageCounter; set => _pageCounter = value & CounterMask; }
    private long _pageCounter;

    /// <summary>⛔ THE REGISTERS' CAPACITY, THE RUNTIME'S TWIN OF <c>PicInfo.ReportCounterItem</c>:
    /// PAGE-COUNTER and LINE-COUNTER are "temporary unsigned integer data items" (§2023:8.4.3.15.4 GR1) of no size or usage
    /// the standard names, so the latitude order (CLAUDE.md rule 1) takes GnuCOBOL's — an unsigned 32-bit binary
    /// integer (<c>CB_USAGE_UNSIGNED_INT</c>, cobc/tree.c <c>build_report</c>), which a page advance past 4,294,967,295
    /// wraps to 0 in, exactly as cobc's <c>ADD 1 TO PAGE-COUNTER</c> does. Every assignment of either counter reduces
    /// modulo this, so the carrier cannot hold a value its description does not;
    /// <c>ReportCounterDescriptionDriftTests</c> pins it against the compiler's description.</summary>
    internal const long CounterModulus = 1L << 32;
    private const long CounterMask = CounterModulus - 1;

    /// <summary>No body group has been presented since the INITIATE: the §2023:13.18.35.4 GR4 page-fit exemption.</summary>
    internal bool FirstBodySinceInitiate { get; set; }

    /// <summary>⛔ THE ONE PER-PAGE FACT: which kinds of report group have been presented on the current page. INITIATE and
    /// every page feed empty it; <see cref="Presented"/> adds a group's kind once its lines have been placed (a dummy group and
    /// a SUPPRESSed one present nothing and add nothing, §2023:8.4.3.15.4 GR5, §2023:14.9.45.4 GR3). Every placement and
    /// page rule that asks what the page already holds reads it here: there is no second flag per
    /// question.</summary>
    private PageGroups _onThisPage;

    /// <summary>The kinds of report group a page can hold, as <see cref="_onThisPage"/> records them.</summary>
    [Flags]
    private enum PageGroups
    {
        None = 0,
        ReportHeading = 1,
        PageHeading = 2,
        Body = 4,
        PageFooting = 8,
        ReportFooting = 16,
    }

    /// <summary>Record that a group of <paramref name="kind"/> has been presented on the current page.</summary>
    internal void Presented(ReportGroupKind kind) => _onThisPage |= kind switch
    {
        ReportGroupKind.ReportHeading => PageGroups.ReportHeading,
        ReportGroupKind.PageHeading => PageGroups.PageHeading,
        ReportGroupKind.PageFooting => PageGroups.PageFooting,
        ReportGroupKind.ReportFooting => PageGroups.ReportFooting,
        _ => PageGroups.Body,   // detail, control heading, control footing (§2023:13.18.57.3 SR15)
    };

    /// <summary>No body group has been presented on this page: the §2023:13.18.35.4 GR5b.3 FIRST DETAIL placement.</summary>
    internal bool FirstBodyOnPage => (_onThisPage & PageGroups.Body) == 0;

    /// <summary>A report heading printed on the current page (§2023:13.18.35.4 GR5b.2).</summary>
    internal bool ReportHeadingOnThisPage => (_onThisPage & PageGroups.ReportHeading) != 0;

    /// <summary>A page footing printed on the current page (§2023:13.18.35.4 GR5b.5).</summary>
    internal bool PageFootingOnThisPage => (_onThisPage & PageGroups.PageFooting) != 0;

    /// <summary>Some report group has been presented on the current page: §1985:XIII.3.10.10 GR3c's "a page on which no
    /// other report group has been presented" is its negation (<see cref="DialectBehavior.ReportFootingNextPageAlwaysAdvances"/>).</summary>
    internal bool AnyGroupOnThisPage => _onThisPage != PageGroups.None;

    /// <summary>The page line number of the last record this report has written on its current page (null = none yet). It is the
    /// report's own position: a record of another report of the file is a line of that report's page. ⛔ NOT 0 for "empty":
    /// line 0 is a real line of a report not divided into pages — INITIATE leaves LINE-COUNTER 0
    /// (§1985:XIII.3.5.6 GR4) and a first LINE PLUS 0 adds zero to it (§1985:XIII.3.10.8 GR4d) — so the empty page
    /// cannot share the value of a line.</summary>
    private long? _physLine;

    /// <summary>The NEXT GROUP SAVE LOCATION (ISO §2023:13.18.37.4 GR4a): integer-1 of a body group's absolute NEXT
    /// GROUP clause that LINE-COUNTER had already reached; 0 = empty (an absolute integer-1 is ≥ FIRST DETAIL ≥ 1,
    /// SR6b). While it is set, LINE-COUNTER holds the FOOTING integer and the next non-dummy body group is placed
    /// by GR4a 1–3 instead of the ordinary §2023:13.18.35.4 GR4/GR5 rules. It lasts until that group is presented, also when the group
    /// fits on the current page and does not read it, which only --std 85 allows (§1985:XIII.3.10.8 GR3).</summary>
    internal int NextGroupSave { get; set; }

    /// <summary>LINE-COUNTER as the group that filled <see cref="NextGroupSave"/> left it — restored when a
    /// TERMINATE is the next statement for the report, because GR4a says the clause then has "no effect at
    /// all".</summary>
    internal long LineCounterBeforeSave { get; set; }

    /// <summary>ISO §2023:13.18.37.4 GR6 — a NEXT GROUP NEXT PAGE WITH RESET was processed: the next page advance sets
    /// PAGE-COUNTER to 1 instead of incrementing it (§2023:14.9.16.4 GR6d, GR4a).</summary>
    internal bool ResetPageCounterAtAdvance { get; set; }

    /// <summary>INITIATE's page model (§2023:14.9.21.4 GR1b/GR1c): LINE-COUNTER 0, PAGE-COUNTER 1, nothing on the page,
    /// no NEXT GROUP carried across (§2023:13.18.37.4).</summary>
    internal void Initiate()
    {
        LineCounter = 0;                               // GR1b
        PageCounter = 1;                               // GR1c
        FirstBodySinceInitiate = true;
        EmptyPage();
        NextGroupSave = 0;                             // §2023:13.18.37.4 — no NEXT GROUP carries across an INITIATE
        ResetPageCounterAtAdvance = false;
    }

    /// <summary>The physical page feed and the page model's new page — §2023:14.9.16.4 GR6b, GR6d and GR6e. The form feed ends a line
    /// of the report whose page it ends: its last line, or, when that line is ended already because another report of the file
    /// has printed since, or the page holds no line, a record of its own that holds only <paramref name="code"/>, the CODE
    /// characters in force (docs/conformance/7/DOC-A.1-159.md).</summary>
    internal void Feed(string code)
    {
        FlushHeldLines();                         // the page is complete
        if (_physLine is null || !CobolFile.OpenLineIsOf(_fileName, this)) WriteRecord((_physLine ?? 0) + 1, code);
        // ⛔ page: null. A REPORT file has NO LINAGE clause to supply one — ISO §2023:13.4.5.2 Format 3 (report) is
        // the file description entry format for a file with a REPORT clause and its clause list carries no
        // linage-clause at all (only Format 1, sequential, does). The Report Writer owns this file's page model
        // through the RD PAGE clause instead (§2023:13.16 / PAGE-COUNTER + LINE-COUNTER above), so there is nothing
        // for §2023:13.18.34.4 GR6 to evaluate here.
        // ⛔ BEFORE, not AFTER: the feed carries no record, so the empty image is presented FIRST and
        // the feed ends the open line. An AFTER write would leave the connector standing on an "open" line — a
        // record presented after the feed — and the new page's line 1 would then be one line too low.
        CobolFile.WriteAdvancing(_fileName, "", -1, before: true, page: null);   // GR6b — form feed
        EmptyPage();
        // GR6d — "If the page advance was preceded by the printing of a group whose description has a NEXT GROUP
        // clause with the NEXT PAGE and WITH RESET phrases, PAGE-COUNTER is set to 1; otherwise PAGE-COUNTER is
        // incremented by 1" (§2023:13.18.37.4 GR6 — "immediately after the page feed caused by the next page advance").
        PageCounter = ResetPageCounterAtAdvance ? 1 : PageCounter + 1;
        ResetPageCounterAtAdvance = false;
        LineCounter = 0;                                                     // GR6e
    }

    /// <summary>A page with nothing on it: no report group, no line, the device at its line 1.</summary>
    private void EmptyPage()
    {
        _onThisPage = PageGroups.None;
        _physLine = null;
        _lines.Clear();
        PrecedingLine = null;
    }

    /// <summary>The lines printed on the current page, by line number: the image of a line composed but NOT YET WRITTEN,
    /// null for one the device has written. ISO §2023:13.18.35.4 GR6 and GR7 print each line "on the page at that vertical location",
    /// so its number alone fixes its place: an absolute line may stand above the line before it (§2023:13.18.35.3 SR6 a)
    /// allows line numbers "not in increasing numerical order" under different PRESENT WHEN clauses), and "the non-space
    /// characters of a relative line specified with an integer-2 of zero will overwrite the corresponding characters of
    /// the preceding line" (§2023:13.18.35.4 GR3). A print stream neither goes back nor rewrites, so a line is written only
    /// when no later line of the page can be printed on or above it (<see cref="Settle"/>, <see cref="Yield"/>), at a page feed, at
    /// the end of a TERMINATE and at the close of the report file (whatever closes it: <see cref="Drain"/>).</summary>
    private readonly SortedDictionary<long, PrintLine?> _lines = [];

    /// <summary>A composed line and the CODE characters in force when it was printed ("" without a CODE clause). They stand
    /// before the line in its record (§2023:13.18.12.4 GR1) and are no part of the line (GR2).</summary>
    private readonly record struct PrintLine(string Code, string Image);

    /// <summary>The lowest line of a page that a group of the report can print above a line already printed
    /// (<see cref="ReportGroup.LowestReturn"/>).</summary>
    private long _lowestReturn = long.MaxValue;

    /// <summary>A group of the report can begin with a relative line whose integer-2 is zero, which overwrites the last line of
    /// the group before it (<see cref="ReportGroup.OverwritesPrecedingGroup"/>).</summary>
    private bool _overwritesPrecedingGroup;

    /// <summary>A group is defined in the report: what its lines can still change decides which printed lines are held back.</summary>
    internal void Add(ReportGroup group)
    {
        _lowestReturn = Math.Min(_lowestReturn, group.LowestReturn);
        _overwritesPrecedingGroup |= group.OverwritesPrecedingGroup;
    }

    /// <summary>The number of the line printed most recently on this page, null on an empty page: "the preceding line" of
    /// a relative line with an integer-2 of zero (§2023:13.18.35.4 GR3).</summary>
    internal long? PrecedingLine { get; private set; }

    /// <summary>A line has been printed on line <paramref name="line"/> of this page. Two report lines overlap when they
    /// have one line number (§2023:13.18.35.4 GR3), whatever their order.</summary>
    internal bool IsPrinted(long line) => _lines.ContainsKey(line);

    /// <summary>Print the composed line <paramref name="image"/> on page line <paramref name="line"/>
    /// (<see cref="ReportGroupPresentation.PresentLine"/> decided the number and set LINE-COUNTER), its record to begin with the CODE
    /// characters in force, <paramref name="code"/>. On a line that is already there its non-space characters overwrite:
    /// §2023:13.18.35.4 GR3 says so for a relative line with an integer-2 of zero, and leaves the result of an unchecked overlap
    /// undefined. The line is one record, so it has one code, the one in force at the last printing. When the line's record is
    /// written already (the file was closed, or an unchecked overlap), the line goes on the next one.</summary>
    internal void Print(long line, string code, string image)
    {
        ClaimDevice();
        PrecedingLine = line;
        if (_lines.TryGetValue(line, out var printed) && printed is { } under)
            _lines[line] = new PrintLine(code, Overprint(under.Image, image));
        else if (_physLine is { } last && line <= last)
        {
            _lines[line] = null;
            Write(line, new PrintLine(code, image));
        }
        else
            _lines[line] = new PrintLine(code, image);
    }

    /// <summary>A report group has been printed. The next one starts at or below LINE-COUNTER (§2023:13.18.35.4 GR4 b), GR5), and
    /// only a line that a description puts out of order goes above it, so the lines above both are written.</summary>
    internal void Settle()
    {
        if (_lines.Count == 0) return;
        ClaimDevice();
        WriteAbove(Math.Min(LineCounter, _lowestReturn));
    }

    /// <summary>Another report of the file is about to print: this report's lines that no later line of its own can change are
    /// written now, because they were printed first. The last line is one of them unless a group of the report can begin with
    /// a relative line whose integer-2 is zero. That line "will overwrite the corresponding characters of the preceding
    /// line" (§2023:13.18.35.4 GR3), the one before it in its report, so the line stays held until it is complete.</summary>
    public void Yield() => WriteAbove(Math.Min(_overwritesPrecedingGroup ? LineCounter : LineCounter + 1, _lowestReturn));

    /// <summary>The report file is about to close: every line still held back is written.</summary>
    public void Drain() => WriteAbove(long.MaxValue);

    /// <summary>The page or the report is complete: write every line still held back.</summary>
    internal void FlushHeldLines()
    {
        ClaimDevice();
        Drain();
    }

    /// <summary>Write the lines above <paramref name="bound"/>: no later line of the page is printed there.</summary>
    private void WriteAbove(long bound)
    {
        foreach (var (line, held) in _lines.TakeWhile(l => l.Key < bound).ToArray())
        {
            // A report not divided into pages is one page without an end, and all its later lines stand at or below the bound.
            if (Paged) _lines[line] = null; else _lines.Remove(line);
            if (held is { } print) Write(line, print);
        }
    }

    /// <summary>Write <paramref name="print"/> as the record of page line <paramref name="line"/>, after a record for each line between
    /// it and the last one written: "Any unoccupied lines on the page result in a blank line" (§2023:13.18.35.4 GR7), a blank
    /// line is a print line, and each print line is one record (docs/conformance/7/DOC-A.1-159.md), which begins with the CODE
    /// characters like every record written for the report (§2023:13.18.12.4 GR1). The value is the one in force when the line the
    /// blank ones position is printed (GR3): a page footing and the blank lines above it have the ended page's, the next body
    /// group and the blank lines above it its own.
    /// <para>The first record of a page is its line 1, or its line 0 in a report not divided into pages, whose first line can
    /// stand there (the empty-page position of docs/conformance/4/ADVANCING-ZERO.md). When the line's own record is written
    /// already (<see cref="Print"/>), the line takes the next one.</para></summary>
    private void Write(long line, PrintLine print)
    {
        long next = _physLine is { } last ? last + 1 : Math.Min(line, 1);
        for (; next < line; next++)
            if (!WriteRecord(next, print.Code)) return;
        WriteRecord(next, print.Code + print.Image);
    }

    /// <summary>Write one record, page line <paramref name="line"/> of this report, on a line of its own in the file: the advance
    /// ends the line the device stands on, whichever report printed it, and a device at the start of a line needs none.
    /// <para>The position moves only when the write did. A refused write — a line holding a character with no byte image in the
    /// file coded character set ('91', Annex A.1 item 159), or a medium the host reports full ('34') — "does not take place"
    /// (§2023:14.9.51.4 GR15), advance included, and the next line's blank records then cover the refused line's place, so
    /// every later line of the page still stands on its own LINE-COUNTER line.</para></summary>
    private bool WriteRecord(long line, string record)
    {
        CobolFile.WriteAdvancing(_fileName, record, CobolFile.DeviceOnOpenLine(_fileName) ? 1 : 0, before: false, page: null);   // no LINAGE on a report FD (§2023:13.4.5.2 Format 3)
        if (CobolFile.Status(_fileName) is not [ '0', _ ]) return false;
        CobolFile.SetOpenLineHolder(_fileName, this);
        _physLine = line;
        return true;
    }

    /// <summary>Take the report file's print device before printing to it: the other reports of the file write the lines they
    /// have printed (<see cref="Yield"/>), which precede every line this report is about to print, and the file's close
    /// drains this report's.</summary>
    private void ClaimDevice() => CobolFile.ClaimPrintDevice(_fileName, this);

    /// <summary>ISO §2023:13.18.35.4 GR3 — "the non-space characters of a relative line specified with an integer-2 of
    /// zero will overwrite the corresponding characters of the preceding line".</summary>
    private static string Overprint(string under, string over)
    {
        var merged = new char[Math.Max(under.Length, over.Length)];
        for (int i = 0; i < merged.Length; i++)
            merged[i] = i < over.Length && over[i] != ' ' ? over[i] : i < under.Length ? under[i] : ' ';
        return new string(merged);
    }
}
