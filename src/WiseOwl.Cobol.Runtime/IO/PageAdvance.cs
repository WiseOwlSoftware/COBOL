// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The page model and the print device of one report: LINE-COUNTER and PAGE-COUNTER (ISO §2023:8.4.3.15), the page
/// regions the placement reads (§2023:13.18.39.4), where the current page stands (its first body group, its report
/// heading and page footing, the NEXT GROUP save location and the WITH RESET request of §2023:13.18.37.4), the page
/// feed of §2023:14.9.16.4 GR6b to GR6e, and the physical device: the lines held back while a later line of the
/// page can still be printed on or above them (§2023:13.18.35.4 GR3, GR7) and the travel to each printed line (GR6, GR7). It writes the report file through
/// <see cref="CobolFile.WriteAdvancing"/> (a print-control stream); <see cref="_physLine"/> tracks the physical
/// position independently of LINE-COUNTER, because a NEXT GROUP clause moves LINE-COUNTER without printing
/// (§2023:8.4.3.15.4 GR4, §2023:13.18.37.4). An owned collaborator of <see cref="CobolReport"/>; the group presentation
/// decides each line's number and this places it (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class PageAdvance(string fileName, bool paged, int pageLimit, int heading, int firstDetail, int footing)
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

    /// <summary>The page line number the device stands on (null = nothing printed on this page yet). ⛔ NOT 0 for "empty":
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

    /// <summary>The physical page feed and the page model's new page — §2023:14.9.16.4 GR6b, GR6d and GR6e.</summary>
    internal void Feed()
    {
        // ⛔ page: null. A REPORT file has NO LINAGE clause to supply one — ISO §2023:13.4.5.2 Format 3 (report) is
        // the file description entry format for a file with a REPORT clause and its clause list carries no
        // linage-clause at all (only Format 1, sequential, does). The Report Writer owns this file's page model
        // through the RD PAGE clause instead (§2023:13.16 / PAGE-COUNTER + LINE-COUNTER above), so there is nothing
        // for §2023:13.18.34.4 GR6 to evaluate here.
        ClaimDevice();
        FlushHeldLines();                         // the page is complete
        // ⛔ BEFORE, not AFTER: the feed carries no record, so the empty image is presented FIRST and
        // the feed ends its (empty) line. An AFTER write would leave the connector standing on an "open" line — a
        // record presented after the feed — and the device is then NOT at the start of the new page's empty line 1,
        // which is what a null `_physLine` tells Print (CobolFile.DeviceOnOpenLine) and what makes a zero
        // advance on it an overprint return (§2023:14.9.51.4 GR25c).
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
    /// when no later line of the page can be printed on or above it (<see cref="Settle"/>), at a page feed, at the end of a
    /// TERMINATE and at the close of the report file (whatever closes it: the drain is registered on the connector,
    /// <see cref="CobolFile.HoldLine"/>).</summary>
    private readonly SortedDictionary<long, string?> _lines = [];

    /// <summary>The cached drain handed to the report file's connector (one allocation per engine), and whether
    /// the connector currently holds it.</summary>
    private Action? _drain;
    private bool _drainRegistered;

    /// <summary>The number of the line printed most recently on this page, null on an empty page: "the preceding line" of
    /// a relative line with an integer-2 of zero (§2023:13.18.35.4 GR3).</summary>
    internal long? PrecedingLine { get; private set; }

    /// <summary>A line has been printed on line <paramref name="line"/> of this page. Two report lines overlap when they
    /// have one line number (§2023:13.18.35.4 GR3), whatever their order.</summary>
    internal bool IsPrinted(long line) => _lines.ContainsKey(line);

    /// <summary>Print the composed line <paramref name="image"/> on page line <paramref name="line"/>
    /// (<see cref="ReportGroupPresentation.PresentLine"/> decided the number and set LINE-COUNTER). On a line that is
    /// already there its non-space characters overwrite: §2023:13.18.35.4 GR3 says so for a relative line with an integer-2
    /// of zero, and leaves the result of an unchecked overlap undefined. When the device has gone past the place (another
    /// report of the file has printed since, or the file was closed), the line goes on the next physical line.</summary>
    internal void Print(long line, string image)
    {
        ClaimDevice();
        PrecedingLine = line;
        if (_lines.TryGetValue(line, out var under) && under is not null)
            _lines[line] = Overprint(under, image);
        else if (_physLine is { } device && line <= device)
        {
            _lines[line] = null;
            Write(line, image);
        }
        else
            _lines[line] = image;
    }

    /// <summary>Write the lines above <paramref name="bound"/>: no later line of the page is printed there.</summary>
    internal void Settle(long bound)
    {
        foreach (var (line, image) in _lines.TakeWhile(l => l.Key < bound).ToArray())
        {
            // A report not divided into pages is one page without an end, and all its later lines stand at or below the bound.
            if (Paged) _lines[line] = null; else _lines.Remove(line);
            if (image is not null) Write(line, image);
        }
    }

    /// <summary>Write every line still held back.</summary>
    internal void FlushHeldLines()
    {
        foreach (var (line, image) in _lines.Where(l => l.Value is not null).ToArray())
        {
            _lines[line] = null;
            Write(line, image!);
        }
    }

    /// <summary>Write <paramref name="image"/> to the device on page line <paramref name="line"/>, with the travel from the
    /// line the device stands on.</summary>
    private void Write(long line, string image)
    {
        // ⛔ A PAGE'S LINE 1 IS WHERE THE PRINT STREAM ALREADY RESTS, NOT ONE ADVANCE BELOW IT.
        // §2023:13.18.35.4 GR6: "the report's LINE-COUNTER is set equal to that line number and the line is now
        // printed on the page at that vertical location" — line number n IS page line n, and GR7's "Any
        // unoccupied lines on the page result in a blank line" fixes the count of blanks above it. The stream
        // starts each page (INITIATE §2023:14.9.21.4 GR1b, and the §2023:14.9.16.4 GR6b form feed) positioned AT line 1
        // with nothing written there, so a record emitted with NO advance occupies line 1 and the travel to
        // line n is n − 1 while the page is still empty — n − _physLine only once a line has
        // been printed. A null `_physLine` IS that empty page, not a line zero to advance off; reading it as one
        // would put every report line of every report one line too low. Line 0 (a report not divided into pages)
        // rests on the same first physical line as line 1 — the empty-page rest position of the ADVANCING
        // ZERO determination (docs/conformance/4/ADVANCING-ZERO.md) — and every later line travels by its difference
        // from it, so the page's physical shape is the one the relative spacing gives.
        // ⛔ …BUT ONLY WHILE THE DEVICE IS NOT ON A LINE ALREADY. The connector owns "the open
        // line" (CobolFile.DeviceOnOpenLine); a report file that stays open after a TERMINATE stands on that run's
        // last line, and INITIATE's null _physLine names an empty PAGE MODEL, not an empty device. The new page's
        // line 1 is then the line BELOW it, so the device stands at line 0 and the first line travels n
        // lines — one of which ends the open line. Reading it as "at line 1" gave a zero advance, which
        // §2023:14.9.51.4 GR25c makes an overprint: the new run's first line landed ON the old run's last one.
        long firstPhysical = Math.Min(line, 1);   // the line number the page's first physical line carries
        long from = _physLine ?? (CobolFile.DeviceOnOpenLine(_fileName) ? firstPhysical - 1 : firstPhysical);
        int advance = (int)(line - from);
        // The device has gone past the line's place (Print): the next physical line, recorded as where the device stands.
        if (advance < 1 && _physLine is not null) advance = 1;
        CobolFile.WriteAdvancing(_fileName, image, advance, before: false, page: null);   // no LINAGE on a report FD (§2023:13.4.5.2 Format 3)
        // _physLine is where the DEVICE stands, so it moves only when the write did. A refused write — a line
        // holding a character with no byte image in the file coded character set ('91', Annex A.1 item 159; owner
        // decision kb/Work R47), or a medium the host reports full ('34') — "does not take place" (§2023:14.9.51.4
        // GR15), advance included; leaving _physLine behind makes the NEXT line's travel cover the refused line's
        // slot, so every later line of the page still lands on its own LINE-COUNTER line.
        if (CobolFile.Status(_fileName) is [ '0', _ ]) _physLine = from + advance;
    }

    /// <summary>Take the report file's print device before writing to it: the connector has at most ONE holder of
    /// unwritten lines (<see cref="CobolFile.HoldLine"/>), so claiming it first writes out the lines some OTHER producer on
    /// the same file still holds — they precede every line this report is about to write — and registers this
    /// report's drain for the close. A close or a claim invokes (and forgets) the drain, so it is re-registered
    /// after one, not per line.</summary>
    internal void ClaimDevice()
    {
        if (_drainRegistered) return;
        CobolFile.HoldLine(_fileName, _drain ??= () => { _drainRegistered = false; FlushHeldLines(); });
        _drainRegistered = true;
    }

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
