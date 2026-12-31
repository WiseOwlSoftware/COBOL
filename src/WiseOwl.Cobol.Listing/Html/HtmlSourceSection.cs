// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Listing.Text;
using static WiseOwl.Cobol.Listing.Html.HtmlAnchors;
using static WiseOwl.Cobol.Listing.Html.HtmlMarkup;

namespace WiseOwl.Cobol.Listing.Html;

/// <summary>The source section's markup: every line in listing order, each inclusion a
/// collapsible block, each run of lines the text listing does not print a collapsed block, and under a line its compiled text
/// when a replacing action changed it, its diagnostics, its DISPLAY transfers and its object code.</summary>
/// <param name="document">The listing.</param>
/// <param name="page">The page, which the section is appended to.</param>
/// <param name="items">The data map entries the page holds: a margin links to one of them alone.</param>
/// <param name="methods">The methods of the object-code map, by id.</param>
/// <param name="lines">The lines the page holds.</param>
internal sealed class HtmlSourceSection(ListingDocument document, TextWriter page, HashSet<int> items,
    IReadOnlyDictionary<int, ListingMethod> methods, HashSet<int> lines)
{
    /// <summary>The diagnostic columns of a line that marks none: read only.</summary>
    private static readonly HashSet<int> s_noColumns = [];

    private readonly IReadOnlyList<ListingSymbol> _symbols = document.CrossReference?.Symbols ?? [];
    private readonly bool _rowsHeld = document.Sections.Any(static s => s is { Section: ListingSection.CrossReference, Produced: true })
        && document.CrossReference is not null;
    private readonly Dictionary<int, ListingInclusion> _inclusions = document.Inclusions.ToDictionary(i => i.Id);
    private readonly Dictionary<int, string> _files = document.Files.ToDictionary(f => f.Id, f => f.Path);
    private readonly Dictionary<int, ListingDiagnostic> _diagnostics = document.Diagnostics.ToDictionary(d => d.Id);
    private readonly ILookup<int, ListingDisplay> _displays = document.Displays.ToLookup(d => d.Line);
    private readonly ILookup<int, (ListingObjectRange Range, int Index)> _ranges =
        (document.ObjectCode?.Ranges ?? []).Select((r, index) => (r, index + 1)).ToLookup(r => r.r.Line);
    private readonly List<int> _open = [];   // the inclusions whose blocks are open, outermost first
    private readonly HashSet<int> _opened = [];   // the inclusions whose blocks have been opened once

    /// <summary>Append the section to the page.</summary>
    public void Write()
    {
        page.Write("<div class=\"src\">\n");
        var lines = document.Lines;
        for (int at = 0; at < lines.Count; at++)
        {
            var line = lines[at];
            Enter(line.Inclusion);
            if (TextListingRenderer.SourceHeading(document, line, _files) is { } heading)
            {
                page.Write("<h3>");
                Escape(page, heading);
                page.Write("</h3>\n");
            }
            if (line.Title is { } title)
            {
                page.Write("<h3>");
                Escape(page, title);
                page.Write("</h3>\n");
            }
            if (HiddenReason(line) is { } reason && !_open.Any(i => _inclusions[i].Suppress))
            {
                int last = at;
                while (last + 1 < lines.Count && !_displays.Contains(lines[last].Number)
                       && lines[last + 1].Inclusion == line.Inclusion && lines[last + 1].File == line.File && HiddenReason(lines[last + 1]) == reason)
                    last++;
                page.Write("<details class=\"hid\"><summary>");
                int count = last - at + 1;
                Escape(page, string.Create(CultureInfo.InvariantCulture,
                    $"{count} {(count == 1 ? "line" : "lines")} {reason} ({lines[at].Number}{(count > 1 ? "-" + lines[last].Number.ToString(CultureInfo.InvariantCulture) : "")})"));
                page.Write("</summary>\n");
                for (int each = at; each <= last; each++) Line(lines[each]);
                page.Write("</details>\n");
                Displays(lines[last]);
                at = last;
                continue;
            }
            Line(line);
            Displays(line);
        }
        Enter(null);
        page.Write("</div>\n");
    }

    /// <summary>Close the open inclusion blocks <paramref name="inclusion"/> is not inside, then open each of its own not open yet,
    /// outermost first, each under its banner.</summary>
    private void Enter(int? inclusion)
    {
        var chain = new List<int>();
        for (int? at = inclusion; at is { } id; at = _inclusions[id].Parent) chain.Insert(0, id);
        int keep = 0;
        while (keep < _open.Count && keep < chain.Count && _open[keep] == chain[keep]) keep++;
        for (int close = _open.Count - 1; close >= keep; close--) page.Write("</details>\n");
        _open.RemoveRange(keep, _open.Count - keep);
        foreach (int id in chain.Skip(keep))
        {
            Open(id);
            _open.Add(id);
        }
    }

    /// <summary>Open inclusion <paramref name="id"/>'s block under its banner: collapsed when its COPY statement wrote SUPPRESS,
    /// open otherwise. The block's first opening carries its id; a later one (the block reopened for the lines after a DISPLAY
    /// transfer closed it, <see cref="Displays"/>) says it is continued and carries none.</summary>
    private void Open(int id)
    {
        var inclusion = _inclusions[id];
        bool continued = !_opened.Add(id);
        page.Write("<details class=\"inc");
        page.Write(inclusion.Suppress ? " sup\"" : "\" open=\"\"");
        if (!continued)
        {
            page.Write(" id=\"");
            page.Write(InclusionId(id));
            page.Write('"');
        }
        page.Write("><summary>");
        Escape(page, TextListingRenderer.Banner(inclusion, _files) + (inclusion.Suppress ? " SUPPRESS" : "") + (continued ? " (continued)" : ""));
        page.Write("</summary>\n");
    }

    /// <summary>Why a line stands in a collapsed block, or null for a line the text listing prints: not listed (a LISTING
    /// directive or COPY SUPPRESS), replaced with the DATE-COMPILED paragraph, or omitted by conditional compilation.</summary>
    private static string? HiddenReason(ListingLine line) => line.Printing switch
    {
        ListingLinePrinting.NotListed => "not listed",
        ListingLinePrinting.ActedOn => "of listing control",
        ListingLinePrinting.ReplacedWithDateCompiled => "replaced with the DATE-COMPILED paragraph",
        ListingLinePrinting.Printed => line.Omitted ? "omitted by conditional compilation" : null,
        _ => throw new InvalidOperationException($"no hidden reason for {line.Printing}"),
    };

    private void Line(ListingLine line)
    {
        page.Write("<div class=\"ln k-");
        page.Write(KindClass(line.Kind));
        if (line.PageBreakBefore) page.Write(" pb");
        if (HiddenReason(line) is not null) page.Write(" off");
        if (line.Diagnostics.Count > 0) page.Write(" hasdg");
        page.Write("\" id=\"");
        page.Write(LinePrefix);
        Number(page, line.Number);
        page.Write("\"><a class=\"no\" href=\"#");
        page.Write(LinePrefix);
        Number(page, line.Number);
        page.Write("\">");
        Number(page, line.Number);
        page.Write("</a><span class=\"dp\">");
        page.Write(TextListingRenderer.DepthMark(line.Depth));
        page.Write("</span><span class=\"mk\">");
        char marker = TextListingRenderer.MarkerOf(line);
        Escape(page, new ReadOnlySpan<char>(in marker));
        page.Write("</span><span class=\"fl\">");
        page.Write(TextListingRenderer.FileLineColumn(line));
        page.Write("</span><span class=\"tx\">");
        bool asWritten = line.Replacement is ListingReplacement.None or ListingReplacement.Replacing;
        if (line.Replacement == ListingReplacement.DateCompiled) Escape(page, line.Replaced ?? line.Text);
        else Marked(line.Text, line.Spans,
            asWritten && line.Diagnostics.Count > 0
                ? line.Diagnostics.Select(id => _diagnostics[id].Column).OfType<int>().ToHashSet()
                : s_noColumns,
            asWritten ? NameLinks(line) : null);
        page.Write("</span>");
        if (line.Margin is { } margin)
        {
            if (margin.Item is { } item && items.Contains(item)) Link(page, "#" + DataItemId(item), TextListingRenderer.MarginText(margin), "mg");
            else if (margin.Item is null)
            {
                // A line of references: each defining line a link to the line, in the words the text listing's margin prints.
                page.Write("<span class=\"mg\">");
                Escape(page, TextListingRenderer.DefinitionsMark);
                for (int i = 0; i < margin.Definitions.Count; i++)
                {
                    if (i > 0) page.Write(' ');
                    LineLink(page, margin.Definitions[i], lines);
                }
                page.Write("</span>");
            }
            else
            {
                page.Write("<span class=\"mg\">");
                Escape(page, TextListingRenderer.MarginText(margin));
                page.Write("</span>");
            }
        }
        page.Write("</div>\n");
        if (line.Replacement == ListingReplacement.Replacing)
            foreach (string resultant in (line.Replaced ?? "").Split('\n'))
            {
                page.Write("<div class=\"rp\"><span class=\"mk\">");
                page.Write(TextListingRenderer.ReplacedMarker);
                page.Write("</span><span class=\"tx\">");
                Escape(page, resultant);
                page.Write("</span></div>\n");
            }
        foreach (int id in line.Diagnostics)
        {
            var diagnostic = _diagnostics[id];
            page.Write("<div class=\"dg ");
            page.Write(SeverityClass(diagnostic.Severity));
            page.Write("\" id=\"");
            page.Write(DiagnosticId(id));
            page.Write("\">");
            Escape(page, TextListingRenderer.DiagnosticText(diagnostic));
            page.Write("</div>\n");
        }
        foreach (var (range, index) in _ranges[line.Number])
        {
            page.Write("<details class=\"obj\" id=\"");
            page.Write(RangePrefix);
            Number(page, index);
            page.Write("\"><summary>");
            Escape(page, HtmlObjectCodeBlock.StretchHeading(range, methods));
            page.Write("</summary>\n");
            if (range.Instructions is null) page.Write("<p class=\"np\">The object code section was not asked for.</p>\n");
            else HtmlObjectCodeBlock.Instructions(page, range, methods[range.Method]);
            page.Write("</details>\n");
        }
    }

    /// <summary>The DISPLAY directive's transfers at <paramref name="line"/> (§2023:7.3.12.4 GR2: "irrespective of whether it is
    /// suppressed by the LISTING directive"), outside any collapsed block, as the text listing prints them whether or not it prints
    /// their line. A run of hidden lines ends at a line with a transfer (<see cref="Write"/>); a SUPPRESS block cannot end there, so
    /// the open blocks from the outermost SUPPRESS one in are closed before the transfers, and the next line of those inclusions
    /// reopens them (<see cref="Enter"/>), each as its continuation.</summary>
    private void Displays(ListingLine line)
    {
        if (!_displays.Contains(line.Number)) return;
        int collapsed = _open.FindIndex(id => _inclusions[id].Suppress);
        if (collapsed >= 0)
        {
            for (int close = _open.Count - 1; close >= collapsed; close--) page.Write("</details>\n");
            _open.RemoveRange(collapsed, _open.Count - collapsed);
        }
        foreach (var display in _displays[line.Number])
        {
            page.Write("<div class=\"dsp\">");
            Escape(page, TextListingRenderer.DisplayText(display));
            page.Write("</div>\n");
        }
    }

    /// <summary>The link of each name the line writes (<see cref="ListingLine.Names"/>), by the column its word starts at; null
    /// when it writes none or the page holds no cross-reference.</summary>
    private Dictionary<int, string>? NameLinks(ListingLine line)
    {
        if (line.Names.Count == 0 || _symbols.Count == 0) return null;
        _links.Clear();
        foreach (var name in line.Names)
            if (name.Symbol >= 1 && name.Symbol <= _symbols.Count && HrefOf(name.Symbol, name.Use) is { } href)
                _links.TryAdd(name.Column, href);
        return _links;
    }

    // The link of a symbol's references and of its definition, each made once (a name is written many times, so a link made per
    // written name would allocate heavily).
    private readonly Dictionary<int, string?> _hrefs = [];
    private readonly Dictionary<int, string> _links = [];

    private string? HrefOf(int symbol, ListingUse use)
    {
        int key = symbol * 2 + (use == ListingUse.Defined ? 1 : 0);
        if (!_hrefs.TryGetValue(key, out var href))
            _hrefs[key] = href = NameHref(_symbols[symbol - 1], use, lines, _rowsHeld);
        return href;
    }

    /// <summary><paramref name="text"/>, each of its <paramref name="spans"/> in an element of its class (<see cref="SpanClass"/>,
    /// coloured by the style for a light and a dark page), and each 1-based character position in <paramref name="columns"/>
    /// marked (a character outside the Basic Multilingual Plane is one position, as every listing record's column counts). The
    /// spans are the builder's: in column order and never overlapping, so the markup nests. Each
    /// name's word (the span that starts at a column of <paramref name="names"/>) is a link to its definition (<see cref="NameHref"/>):
    /// a link holds one span whole, so links never nest and the markup stays well-formed when one reference is written inside
    /// another (<c>WS-X (WS-X)</c>).</summary>
    private void Marked(string text, IReadOnlyList<ListingSpan> spans, HashSet<int> columns, Dictionary<int, string>? names = null)
    {
        if (columns.Count == 0 && spans.Count == 0)
        {
            Escape(page, text);
            return;
        }
        // The text between two boundaries (a span's start or end, a marked position) is escaped as one run.
        int position = 1, next = 0, closeAt = 0, run = 0;
        bool linked = false;
        for (int at = 0; at < text.Length; position++)
        {
            bool close = closeAt == position;
            bool open = next < spans.Count && spans[next].Column == position;
            bool mark = columns.Contains(position);
            if (close || open || mark)
            {
                Escape(page, text.AsSpan(run, at - run));
                run = at;
            }
            if (close)
            {
                page.Write(linked ? "</span></a>" : "</span>");
                closeAt = 0;
                linked = false;
            }
            if (open)
            {
                if (names is not null && names.TryGetValue(position, out var href))
                {
                    page.Write("<a class=\"nm\" href=\"");
                    Escape(page, href);
                    page.Write("\">");
                    linked = true;
                }
                page.Write("<span class=\"");
                page.Write(SpanClass(spans[next].Class));
                page.Write("\">");
                closeAt = position + spans[next].Length;
                next++;
            }
            int width = ListingPositions.UnitsAt(text, at);
            if (mark)
            {
                page.Write("<mark>");
                Escape(page, text.AsSpan(at, width));
                page.Write("</mark>");
                run = at + width;
            }
            at += width;
        }
        Escape(page, text.AsSpan(run));
        if (closeAt != 0) page.Write(linked ? "</span></a>" : "</span>");
        // A column one past the text's end (a diagnostic about a missing word) is marked as a space.
        if (columns.Contains(position)) page.Write("<mark> </mark>");
    }
}
