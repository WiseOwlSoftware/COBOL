// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Listing.Text;
using static WiseOwl.Cobol.Listing.Html.HtmlAnchors;
using static WiseOwl.Cobol.Listing.Html.HtmlMarkup;

namespace WiseOwl.Cobol.Listing.Html;

/// <summary>
/// The hyperlinked HTML listing: one self-contained page, its style and its small script inline and
/// no external resource. It reads only the model, as the text listing does, and prints every word the text listing prints through
/// the text listing's own helpers (the markers, the banners, the margin, the diagnostic and DISPLAY rows, the severity, kind and
/// origin words, the section titles and notes, each table's headings, the data map's facts, the file map's organization, access
/// and flags, the object code's token, range and stretch, the statistics' counts and notes), so the two cannot disagree; the Unit
/// assembly's <c>HtmlListingRendererTests.EveryWordThePageSharesWithTheText_IsTheTextListings</c> reads both renderings of one
/// document and holds it so. What differs is the form:
/// <list type="bullet">
/// <item>the page has no pages: a line the visibility pass starts a page before (<see cref="ListingLine.PageBreakBefore"/>) carries
/// a rule on screen and a page break when printed;</item>
/// <item>every line is present: a line the text listing does not print (<see cref="ListingLine.Printing"/>: not listed, or a
/// comment-entry line replaced with DATE-COMPILED) or a line omitted by a false conditional-compilation branch stands greyed in a collapsed block that
/// says why, and an inclusion is a collapsible block opened by its banner, collapsed when COPY SUPPRESS wrote it;</item>
/// <item>each diagnostic is anchored under its line, its column marked in the line's text, and listed in the diagnostic summary,
/// which links to it; each statement's object code (its method, IL range and, when asked for, its instructions) opens under its
/// line;</item>
/// <item>a reference between the listing's own records is a link: a data description line's margin to its data map entry, an
/// entry's facts to the entries they name, the program map, the object-code map and the verbs to their lines.</item>
/// </list>
/// The markup is well-formed XML as well as HTML (every element closed, the five XML characters escaped, the script in a CDATA
/// section), so a test or a tool can read the page with an XML reader.
/// </summary>
public static class HtmlListingRenderer
{
    /// <summary>Render <paramref name="document"/> as the HTML listing: the identification, a bar of links to each section the
    /// document holds with the filter, then each section in <see cref="ListingSections.Order"/>, a section that could not be
    /// produced saying why. <paramref name="request"/>'s page length and width shape only the text listing. Written to
    /// <paramref name="page"/> as it is rendered: the page is never held whole.</summary>
    public static void Write(ListingDocument document, ListingRequest request, TextWriter page)
    {
        ArgumentNullException.ThrowIfNull(request);
        var header = document.Header;
        page.Write("<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\"/>\n");
        page.Write("<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"/>\n<title>");
        Escape(page, header.MainSource + " - WiseOwl COBOL listing");
        page.Write("</title>\n<style>");
        page.Write(Style);
        page.Write("</style>\n</head>\n<body>\n");
        Identification(page, document);
        var statuses = ListingSections.Order.Select(s => document.Sections.FirstOrDefault(status => status.Section == s))
            .OfType<ListingSectionStatus>().ToList();
        Navigation(page, statuses);
        page.Write("<main>\n");
        var sections = new Sections(document, page);
        foreach (var status in statuses)
        {
            page.Write("<section class=\"section\" id=\"");
            page.Write(SectionId(status.Section));
            page.Write("\">\n<h2>");
            Escape(page, ListingSections.Title(status.Section));
            page.Write("</h2>\n");
            if (status.Produced) sections.Visit(status.Section);
            else Note(page, ListingSections.NotProduced(status.Reason));
            page.Write("</section>\n");
        }
        page.Write("</main>\n<script>//<![CDATA[\n");
        page.Write(Script);
        page.Write("\n//]]></script>\n</body>\n</html>\n");
    }

    private static void Identification(TextWriter page, ListingDocument document)
    {
        var header = document.Header;
        page.Write("<header>\n<h1>");
        Escape(page, TextListingRenderer.CompilerText(header));
        page.Write("</h1>\n<dl class=\"id\">");
        Term(page, "Source", header.MainSource);
        Term(page, "Edition", TextListingRenderer.EditionText(header));
        Term(page, "Compiled", ListingTimestamp.Format(header.CompiledAt));
        Term(page, "Outcome", header.Outcome.ToString());
        Term(page, "Parse", header.Parse.ToString());
        if (header.Backend is { } backend) Term(page, "Back end", header.BackendReason is { } reason ? backend + " (" + reason + ")" : backend);
        page.Write("</dl>\n<table class=\"files\">\n<thead><tr><th>FILE</th><th>ROLE</th><th>PATH</th><th>SHA-256</th></tr></thead>\n<tbody>\n");
        foreach (var file in document.Files)
        {
            page.Write("<tr>");
            Cell(page, file.Id.ToString(CultureInfo.InvariantCulture), "n");
            Cell(page, file.Role.ToString());
            Cell(page, file.Path);
            Cell(page, file.Sha256, "h");
            page.Write("</tr>\n");
        }
        page.Write("</tbody>\n</table>\n</header>\n");
    }

    private static void Navigation(TextWriter page, IReadOnlyList<ListingSectionStatus> statuses)
    {
        page.Write("<nav>\n");
        foreach (var status in statuses)
        {
            page.Write("<a href=\"#");
            page.Write(SectionId(status.Section));
            page.Write("\">");
            Escape(page, ListingSections.Title(status.Section));
            page.Write("</a>\n");
        }
        page.Write("<label>Filter <input type=\"search\" id=\"filter\" placeholder=\"text on a source line\"/></label>\n");
        page.Write("<label><input type=\"checkbox\" id=\"dgonly\"/> lines with diagnostics</label>\n");
        page.Write("<button type=\"button\" id=\"expand\">Expand all</button>\n");
        page.Write("<button type=\"button\" id=\"collapse\">Collapse all</button>\n</nav>\n");
    }

    /// <summary>Each produced section's markup, appended to the page: each method returns the page.</summary>
    private sealed class Sections(ListingDocument document, TextWriter page) : IListingSectionVisitor<TextWriter>
    {
        private readonly HashSet<int> _lines = [.. document.Lines.Select(l => l.Number)];
        private readonly HashSet<int> _items = [.. document.DataMap?.Items.Select(i => i.Id) ?? []];
        private readonly IReadOnlyDictionary<int, ListingMethod> _methods =
            document.ObjectCode?.Methods.ToDictionary(m => m.Id) ?? new Dictionary<int, ListingMethod>();

        /// <summary>A line's number, a link to it when the page holds the line (<see cref="HtmlMarkup.LineLink"/>).</summary>
        private void LineLink(int line) => HtmlMarkup.LineLink(page, line, _lines);

        public TextWriter Source()
        {
            new HtmlSourceSection(document, page, _items, _methods, _lines).Write();
            return page;
        }

        public TextWriter Programs()
        {
            Head(page, [.. ProgramMapText.Headings, "ATTRIBUTES"]);
            foreach (var program in document.Programs)
            {
                page.Write("<tr id=\"");
                page.Write(ProgramId(program.Id));
                page.Write("\">");
                Cell(page, program.Id.ToString(CultureInfo.InvariantCulture), "n");
                Cell(page, ProgramMapText.KindWord(program.Kind));
                page.Write("<td class=\"n\">");
                LineLink(program.FirstLine);
                page.Write("</td><td class=\"n\">");
                LineLink(program.LastLine);
                page.Write("</td>");
                Indented(page, program.Name, program.Depth);
                Cell(page, program.Attributes is { } attributes ? ProgramMapText.AttributesText(attributes) : "");
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            if (document.Header.Parse is ListingParse.Recovered) Note(page, ProgramMapText.RecoveredNote);
            return page;
        }

        public TextWriter Diagnostics()
        {
            page.Write("<p class=\"counts\">");
            Escape(page, TextListingRenderer.CountsText(document.Diagnostics));
            page.Write("</p>\n");
            Head(page, ["LINE", "SEVERITY", "CODE", "PLACE", "MESSAGE"]);
            var files = document.Files.ToDictionary(f => f.Id, f => f.Path);
            foreach (var diagnostic in document.Diagnostics)
            {
                page.Write("<tr class=\"");
                page.Write(SeverityClass(diagnostic.Severity));
                page.Write("\"><td class=\"n\">");
                if (diagnostic.Line is { } line && _lines.Contains(line))
                    Link(page, "#" + DiagnosticId(diagnostic.Id), line.ToString(CultureInfo.InvariantCulture));
                else page.Write(diagnostic.Line?.ToString(CultureInfo.InvariantCulture) ?? "-");
                page.Write("</td>");
                Cell(page, TextListingRenderer.SeverityWord(diagnostic.Severity));
                Cell(page, diagnostic.Code);
                Cell(page, TextListingRenderer.PlaceText(diagnostic, files) ?? "");
                Cell(page, diagnostic.Message, "msg");
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            FlaggedConstructs();
            return page;
        }

        /// <summary>The table of flagged constructs by edition in the text listing's words
        /// (<see cref="FlaggedConstructText"/>), each listing line a link to its diagnostic under its line where the page holds that
        /// line; nothing when no diagnostic is an edition flag.</summary>
        private void FlaggedConstructs()
        {
            if (document.FlaggedConstructs.Count == 0) return;
            page.Write("<h3>");
            Escape(page, FlaggedConstructText.Title);
            page.Write("</h3>\n");
            Head(page, FlaggedConstructText.Headings);
            var diagnostics = document.Diagnostics.ToDictionary(d => d.Id);
            foreach (var construct in document.FlaggedConstructs)
            {
                page.Write("<tr>");
                Cell(page, FlaggedConstructText.EditionText(construct.Edition), "n");
                Cell(page, FlaggedConstructText.KindWord(construct.Kind));
                Cell(page, FlaggedConstructText.CountText(construct), "n");
                Cell(page, FlaggedConstructText.ConstructText(construct));
                page.Write("<td>");
                bool first = true;
                foreach (int id in construct.Diagnostics)
                {
                    if (!first) page.Write(' ');
                    first = false;
                    if (diagnostics[id].Line is { } line && _lines.Contains(line))
                        Link(page, "#" + DiagnosticId(id), line.ToString(CultureInfo.InvariantCulture));
                    else page.Write(diagnostics[id].Line?.ToString(CultureInfo.InvariantCulture) ?? "-");
                }
                page.Write("</td></tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
        }

        public TextWriter Options()
        {
            Head(page, OptionsText.Headings);
            foreach (var option in document.Options)
            {
                page.Write("<tr>");
                Cell(page, option.Name);
                Cell(page, OptionsText.OriginWord(option.Origin));
                Cell(page, option.Value);
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            return page;
        }

        public TextWriter Statistics()
        {
            var statistics = document.Statistics
                ?? throw new InvalidOperationException("the statistics section is produced but the document holds no statistics");
            page.Write("<table>\n<tbody>\n");
            Count(StatisticsText.LinesLabel, statistics.Lines.Lines);
            foreach (var (name, count) in StatisticsText.CountsOf(statistics.Lines)) Count(name, count, "sub");
            page.Write("</tbody>\n</table>\n<h3>");
            Escape(page, StatisticsText.FilesTitle);
            page.Write("</h3>\n<table>\n<tbody>\n");
            var paths = document.Files.ToDictionary(f => f.Id, f => f.Path);
            foreach (var file in statistics.Files)
            {
                page.Write("<tr>");
                Cell(page, file.File.ToString(CultureInfo.InvariantCulture), "n");
                Cell(page, file.Lines.Lines.ToString(CultureInfo.InvariantCulture), "n");
                Cell(page, paths[file.File]);
                Cell(page, StatisticsText.CountsText(file.Lines));
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            if (statistics.Parse is { } parse)
            {
                page.Write("<table>\n<tbody>\n");
                Count(StatisticsText.ProgramsLabel, parse.Programs);
                Count(StatisticsText.StatementsLabel, parse.Statements);
                page.Write("</tbody>\n</table>\n");
                if (document.Header.Parse is ListingParse.Recovered) Note(page, StatisticsText.RecoveredNote);
            }
            else Note(page, StatisticsText.NotParsedNote);
            page.Write("<table>\n<tbody>\n<tr>");
            Cell(page, StatisticsText.DiagnosticsLabel);
            Cell(page, StatisticsText.DiagnosticCountsText(statistics));
            page.Write("</tr>\n</tbody>\n</table>\n");
            if (statistics.Names is { } names)
            {
                page.Write("<table>\n<tbody>\n");
                Count(StatisticsText.NamesLabel, names.Names);
                foreach (var (name, count) in StatisticsText.NameCountsOf(names)) Count(name, count, "sub");
                Count(StatisticsText.ReferencesLabel, names.References);
                foreach (var (name, count) in StatisticsText.UseCountsOf(names)) Count(name, count, "sub");
                page.Write("</tbody>\n</table>\n");
            }
            if (statistics.Parse is not { } verbs) return page;
            Head(page, StatisticsText.VerbHeadings);
            foreach (var verb in verbs.Verbs)
            {
                page.Write("<tr>");
                Cell(page, verb.Verb);
                Cell(page, verb.Count.ToString(CultureInfo.InvariantCulture), "n");
                page.Write("<td>");
                bool first = true;
                foreach (int line in verb.Lines)
                {
                    if (!first) page.Write(' ');
                    LineLink(line);
                    first = false;
                }
                page.Write("</td></tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            return page;
        }

        /// <summary>A row of the statistics: a count's label and the count.</summary>
        private void Count(string label, int count, string? cssClass = null)
        {
            page.Write(cssClass is null ? "<tr>" : "<tr class=\"" + cssClass + "\">");
            Cell(page, label);
            Cell(page, count.ToString(CultureInfo.InvariantCulture), "n");
            page.Write("</tr>\n");
        }

        public TextWriter DataMap()
        {
            var map = document.DataMap ?? throw new InvalidOperationException("the data map section is produced but the document holds no data map");
            Head(page, [.. DataMapText.ItemHeadings, "DETAILS"], "map");
            var nesting = DataMapText.NestingOf(map.Items);
            foreach (var item in map.Items)
            {
                page.Write("<tr id=\"");
                page.Write(DataItemId(item.Id));
                page.Write("\">");
                Cell(page, item.Id.ToString(CultureInfo.InvariantCulture), "n");
                page.Write("<td class=\"n\">");
                if (item.Line is { } line) LineLink(line); else Escape(page, DataMapText.NumberText(null));
                page.Write("</td>");
                Cell(page, DataMapText.LevelText(item.Level));
                Cell(page, DataMapText.KindWord(item.Kind));
                Indented(page, item.Name, nesting[item.Id]);
                Cell(page, DataMapText.NumberText(item.Offset), "n");
                Cell(page, DataMapText.NumberText(item.Length), "n");
                Cell(page, DataMapText.NumberText(item.Bytes), "n");
                Cell(page, item.Usage ?? "");
                Cell(page, item.Picture ?? "");
                Parts(DataMapText.DetailParts(item));
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n<h3>");
            Escape(page, DataMapText.FilesTitle);
            page.Write("</h3>\n");
            Head(page, [.. DataMapText.FileHeadings, "DETAILS"], "map");
            foreach (var file in map.Files)
            {
                page.Write("<tr id=\"");
                page.Write(FileEntryId(file.Id));
                page.Write("\">");
                Cell(page, file.Id.ToString(CultureInfo.InvariantCulture), "n");
                page.Write("<td class=\"n\">");
                if (file.Line is { } line) LineLink(line); else Escape(page, DataMapText.NumberText(null));
                page.Write("</td>");
                Cell(page, file.Name);
                Cell(page, DataMapText.OrganizationText(file));
                Cell(page, DataMapText.AccessText(file));
                page.Write("<td>");
                bool first = true;
                foreach (int record in file.Records)
                {
                    if (!first) page.Write(',');
                    ItemLink(record, record.ToString(CultureInfo.InvariantCulture));
                    first = false;
                }
                // The text listing prints the EXTERNAL and GLOBAL words after the records.
                foreach (string flag in DataMapText.FlagWords(file)) Escape(page, "  " + flag);
                page.Write("</td>");
                Parts(DataMapText.FileDetailParts(file));
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            return page;
        }

        private void Parts(IReadOnlyList<DataMapPart> parts)
        {
            page.Write("<td>");
            foreach (var part in parts)
                if (part.Item is { } item) ItemLink(item, part.Text);
                else Escape(page, part.Text);
            page.Write("</td>");
        }

        private void ItemLink(int item, string text)
        {
            if (_items.Contains(item)) Link(page, "#" + DataItemId(item), text);
            else Escape(page, text);
        }

        public TextWriter CrossReference()
        {
            var xref = document.CrossReference ?? throw new InvalidOperationException("the cross-reference section is produced but the document holds no cross-reference");
            Head(page, CrossReferenceText.SymbolHeadings, "map");
            foreach (var symbol in xref.Symbols)
            {
                page.Write("<tr id=\"");
                page.Write(SymbolPrefix);
                Number(page, symbol.Id);
                page.Write("\"><td class=\"n\">");
                Number(page, symbol.Id);
                page.Write("</td>");
                Cell(page, CrossReferenceText.KindWord(symbol.Kind));
                page.Write("<td>");
                if (symbol.DataItem is { } item) ItemLink(item, symbol.Name); else Escape(page, symbol.Name);
                page.Write("</td><td class=\"n\">");
                if (CrossReferenceText.DefinedLine(symbol) is { } defined) LineLink(defined);
                else Escape(page, CrossReferenceText.DefinedText(symbol));
                page.Write("</td><td>");
                bool first = true;
                for (int r = 0; r < symbol.References.Count; r++)
                {
                    var reference = symbol.References[r];
                    if (reference.Use == ListingUse.Defined) continue;
                    if (!first) page.Write(' ');
                    first = false;
                    if (reference.Line is { } line) LineLink(line); else Escape(page, DataMapText.NumberText(null));
                    Escape(page, CrossReferenceText.UseMark(reference.Use));
                }
                if (symbol.Unreferenced)
                {
                    if (!first) page.Write("  ");
                    Escape(page, CrossReferenceText.UnreferencedFlag);
                }
                page.Write("</td></tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            Graph(CrossReferenceText.PerformsTitle, xref.Performs, xref);
            Graph(CrossReferenceText.CallsTitle, xref.Calls, xref);
            return page;
        }

        /// <summary>A graph's table: each edge's ends linked to their symbols' rows, its line to the line.</summary>
        private void Graph(string title, IReadOnlyList<ListingEdge> edges, ListingCrossReference xref)
        {
            page.Write("<h3>");
            Escape(page, title);
            page.Write("</h3>\n");
            Head(page, CrossReferenceText.EdgeHeadings);
            foreach (var edge in edges)
            {
                page.Write("<tr><td>");
                SymbolLink(edge.From, xref, edge.FromUnit);
                page.Write("</td><td class=\"n\">");
                if (edge.Line is { } line) LineLink(line); else Escape(page, DataMapText.NumberText(null));
                page.Write("</td>");
                Cell(page, edge.Verb);
                page.Write("<td>");
                SymbolLink(edge.To, xref, null);
                page.Write("</td></tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
        }

        /// <summary>A link to a symbol's cross-reference row, or <c>-</c> for none.</summary>
        private void SymbolLink(int? symbol, ListingCrossReference xref, string? unit)
        {
            string text = CrossReferenceText.EndText(symbol, xref, unit);
            if (symbol is { } id && id >= 1 && id <= xref.Symbols.Count) Link(page, "#" + SymbolId(id), text);
            else Escape(page, text);
        }

        public TextWriter ObjectMap()
        {
            var map = document.ObjectCode ?? throw new InvalidOperationException("the object-code map section is produced but the document holds no object-code map");
            page.Write("<p>");
            Escape(page, ObjectCodeText.AssemblyLabel + "  " + map.Assembly);
            page.Write("</p>\n");
            Head(page, ObjectCodeText.MethodHeadings);
            foreach (var method in map.Methods)
            {
                page.Write("<tr id=\"");
                page.Write(MethodId(method.Id));
                page.Write("\">");
                Cell(page, method.Id.ToString(CultureInfo.InvariantCulture), "n");
                Cell(page, ObjectCodeText.Token(method.Token));
                Cell(page, method.CodeSize.ToString(CultureInfo.InvariantCulture), "n");
                Cell(page, ObjectCodeText.MethodName(method));
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            Head(page, ObjectCodeText.RangeHeadings);
            foreach (var range in map.Ranges)
            {
                page.Write("<tr><td class=\"n\">");
                LineLink(range.Line);
                page.Write("</td>");
                Cell(page, range.Column.ToString(CultureInfo.InvariantCulture), "n");
                page.Write("<td class=\"n\">");
                Link(page, "#" + MethodId(range.Method), range.Method.ToString(CultureInfo.InvariantCulture));
                page.Write("</td>");
                Cell(page, ObjectCodeText.RangeText(range));
                page.Write("</tr>\n");
            }
            page.Write("</tbody>\n</table>\n");
            return page;
        }

        public TextWriter ObjectCode()
        {
            var map = document.ObjectCode ?? throw new InvalidOperationException("the object-code section is produced but the document holds no object-code map");
            if (map.Ranges.Count == 0) Note(page, ObjectCodeText.NoCodeNote);
            var text = document.Lines.ToDictionary(l => l.Number, l => l.Text);
            for (int index = 1; index <= map.Ranges.Count; index++)
            {
                var range = map.Ranges[index - 1];
                page.Write("<div class=\"code\"><p>");
                LineLink(range.Line);
                page.Write(' ');
                // One copy of the instructions: a stretch whose statement's line the page
                // holds shows its instructions under that line, and this entry links to them; one whose line it does not hold shows them here.
                bool underItsLine = text.TryGetValue(range.Line, out string? source);
                if (underItsLine) Link(page, "#" + RangeId(index), HtmlObjectCodeBlock.StretchHeading(range, _methods));
                else Escape(page, HtmlObjectCodeBlock.StretchHeading(range, _methods));
                page.Write("</p>\n");
                if (source is not null)
                {
                    page.Write("<pre>");
                    Escape(page, source.TrimEnd());
                    page.Write("</pre>\n");
                }
                if (!underItsLine) HtmlObjectCodeBlock.Instructions(page, range, _methods[range.Method]);
                page.Write("</div>\n");
            }
            return page;
        }
    }

    private const string Style = """

        :root { --bg: #ffffff; --fg: #1d1d1f; --muted: #6e6e73; --rule: #d2d2d7; --err: #b3261e; --warn: #8a5a00; --info: #1f5fa8;
                --mark: #ffe08a; --link: #0b57d0; --head: #f5f5f7;
                --syn-reserved: #0033b3; --syn-context: #6f42c1; --syn-function: #795e26; --syn-name: #1a1a6e; --syn-level: #0b7a75;
                --syn-string: #a31515; --syn-number: #116644; --syn-figurative: #0070c1; --syn-picture: #a626a4; --syn-punct: #5f5f66;
                --syn-comment: #3b7a28; --syn-directive: #9a4f00; --syn-area: #8e8e93; --syn-indicator: #b3261e; }
        @media (prefers-color-scheme: dark) {
          :root { --bg: #161618; --fg: #e8e8ed; --muted: #98989d; --rule: #3a3a3c; --err: #ff6b5e; --warn: #f0b429; --info: #7ab4ff;
                  --mark: #6b5310; --link: #8ab4f8; --head: #1f1f22;
                  --syn-reserved: #6cb6ff; --syn-context: #c4a7ff; --syn-function: #dcdcaa; --syn-name: #9cdcfe; --syn-level: #4ec9b0;
                  --syn-string: #ce9178; --syn-number: #b5cea8; --syn-figurative: #4fc1ff; --syn-picture: #e2a0e8; --syn-punct: #b0b0b8;
                  --syn-comment: #7fb069; --syn-directive: #e0a458; --syn-area: #76767c; --syn-indicator: #ff8a80; } }
        html { scroll-padding-top: var(--navh, 5em); }
        body { margin: 0; background: var(--bg); color: var(--fg); font: 14px/1.4 system-ui, sans-serif; }
        header, main { padding: 0 16px; }
        h1 { font-size: 1.3em; } h2 { font-size: 1.1em; border-bottom: 1px solid var(--rule); padding-top: 1em; }
        a { color: var(--link); text-decoration: none; } a:hover { text-decoration: underline; }
        dl.id { display: grid; grid-template-columns: max-content 1fr; gap: 0 1em; } dt { color: var(--muted); } dd { margin: 0; }
        nav { position: sticky; top: 0; z-index: 1; display: flex; flex-wrap: wrap; gap: 0.4em 1em; align-items: center;
              padding: 6px 16px; background: var(--head); border-bottom: 1px solid var(--rule); }
        table { border-collapse: collapse; margin: 0.5em 0; } th, td { text-align: left; padding: 1px 8px; vertical-align: top; }
        th { color: var(--muted); font-weight: 600; border-bottom: 1px solid var(--rule); } td.n { text-align: right; }
        td.h, .src, pre, table.il, table.map, td.nm { font-family: ui-monospace, Consolas, monospace; }
        .src { font-size: 13px; overflow-x: auto; }
        .ln, .rp, .dg, .dsp { white-space: pre; }
        .ln .no { display: inline-block; width: 6ch; text-align: right; color: var(--muted); }
        .ln .dp, .ln .mk, .rp .mk { display: inline-block; width: 1ch; margin-left: 1ch; }
        .ln .fl { display: inline-block; width: 6ch; text-align: right; color: var(--muted); margin-right: 1ch; }
        .rp { padding-left: 9ch; color: var(--muted); } .rp .mk { width: 9ch; margin-left: 0; }
        .ln .mg { margin-left: 2ch; color: var(--muted); }
        tr.sub td:first-child { padding-left: 2em; }
        .k-comment .tx, .k-pageejectcomment .tx, .k-commententry .tx { color: var(--muted); font-style: italic; }
        .k-directive .tx { color: var(--info); }
        .s-reservedword { color: var(--syn-reserved); font-weight: 600; } .s-contextword { color: var(--syn-context); }
        .s-functionname { color: var(--syn-function); } .s-userword { color: var(--syn-name); } .s-levelnumber { color: var(--syn-level); }
        .s-alphanumericliteral, .s-nationalliteral, .s-booleanliteral { color: var(--syn-string); }
        .s-numericliteral { color: var(--syn-number); } .s-figurativeconstant { color: var(--syn-figurative); }
        .s-picture { color: var(--syn-picture); } .s-separator, .s-operator { color: var(--syn-punct); }
        .s-comment, .s-commententry { color: var(--syn-comment); font-style: italic; } .s-directive { color: var(--syn-directive); }
        .s-sequencearea, .s-identificationarea { color: var(--syn-area); } .s-indicator { color: var(--syn-indicator); font-weight: 600; }
        .s-pseudotext { color: var(--syn-string); font-style: italic; }
        .s-embeddedtext { color: var(--syn-area); font-style: italic; }
        .s-unrecognized { color: var(--err); text-decoration: underline wavy; }
        .pb { border-top: 1px dashed var(--rule); }
        .off { opacity: 0.55; }
        mark { background: var(--mark); color: inherit; }
        .dg { padding-left: 17ch; } .sev-error { color: var(--err); } .sev-warning { color: var(--warn); } .sev-info { color: var(--info); }
        .dsp { padding-left: 17ch; font-weight: 600; }
        details.inc { border-left: 2px solid var(--rule); margin-left: 8ch; } details.inc > summary { color: var(--muted); }
        details.hid > summary, details.obj > summary { color: var(--muted); padding-left: 17ch; font-size: 12px; }
        details.obj table { margin-left: 19ch; }
        table.il tr.rg td { font-weight: 600; }
        .np { color: var(--muted); }
        .code { border-top: 1px solid var(--rule); } .code p { margin: 0.3em 0; }
        .filtered { display: none; }
        @media print { nav { display: none; } .pb { break-before: page; border: 0; } details > * { display: revert; } }

        """;

    private const string Script = """
        (function () {
          var filter = document.getElementById('filter'), only = document.getElementById('dgonly');
          function apply() {
            var text = filter.value.toLowerCase(), diagnostics = only.checked;
            document.querySelectorAll('.ln').forEach(function (line) {
              var shown = (text === '' || line.textContent.toLowerCase().indexOf(text) !== -1)
                && (!diagnostics || line.classList.contains('hasdg'));
              line.classList.toggle('filtered', !shown);
            });
          }
          filter.addEventListener('input', apply);
          only.addEventListener('change', apply);
          function every(open) { document.querySelectorAll('details').forEach(function (block) { block.open = open; }); }
          document.getElementById('expand').addEventListener('click', function () { every(true); });
          document.getElementById('collapse').addEventListener('click', function () { every(false); });
          // The one reading of the fragment's target, for the reveal and the first scroll: none for no fragment or one that is
          // not a well-formed escape (decodeURIComponent throws URIError on '#%E0').
          function target() {
            if (!location.hash) return null;
            try { return document.getElementById(decodeURIComponent(location.hash.slice(1))); } catch (e) { return null; }
          }
          function reveal() {
            for (var at = target(); at; at = at.parentElement) if (at.tagName === 'DETAILS') at.open = true;
          }
          window.addEventListener('hashchange', reveal);
          // The sticky nav covers the top of the viewport, and it wraps to more lines as the window narrows: every link
          // target (a section heading, a line, a data item) scrolls to just below the nav's height as rendered now.
          var nav = document.querySelector('nav');
          function clear() { document.documentElement.style.setProperty('--navh', (nav.offsetHeight + 8) + 'px'); }
          if (window.ResizeObserver) new ResizeObserver(clear).observe(nav);
          clear();
          reveal();
          var first = target();
          if (first) first.scrollIntoView();
        })();
        """;
}
