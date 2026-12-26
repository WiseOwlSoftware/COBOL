// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Listing.Text;

namespace WiseOwl.Cobol.Listing.Html;

/// <summary>
/// The markup every part of the HTML listing is written with (DESIGN-listing.md section 7.2): the one escape, the table, definition,
/// cell, note and link writers, the number and line-number writers, and the class names a span, a line's kind and a severity have in the page's
/// style. Each writer appends to the page it is given and holds nothing.
/// </summary>
public static class HtmlMarkup
{
    /// <summary>⛔ THE ONE ESCAPE: <paramref name="text"/> with the five characters markup gives a meaning replaced by their
    /// predefined entities, so every text of the model is printed as text, in an element or an attribute.</summary>
    internal static void Escape(TextWriter page, ReadOnlySpan<char> text)
    {
        while (!text.IsEmpty)
        {
            int special = text.IndexOfAny(Markup);
            if (special < 0)
            {
                page.Write(text);
                return;
            }
            page.Write(text[..special]);
            page.Write(text[special] switch
            {
                '&' => "&amp;",
                '<' => "&lt;",
                '>' => "&gt;",
                '"' => "&quot;",
                _ => "&#39;",
            });
            text = text[(special + 1)..];
        }
    }

    /// <summary>The five characters markup gives a meaning (<see cref="Escape"/>).</summary>
    private static readonly System.Buffers.SearchValues<char> Markup = System.Buffers.SearchValues.Create("&<>\"'");

    /// <summary>Open a table whose head row is <paramref name="headings"/>, and its body.</summary>
    internal static void Head(TextWriter page, IEnumerable<string> headings, string? cssClass = null)
    {
        page.Write(cssClass is null ? "<table>\n<thead><tr>" : "<table class=\"" + cssClass + "\">\n<thead><tr>");
        foreach (string heading in headings)
        {
            page.Write("<th>");
            Escape(page, heading);
            page.Write("</th>");
        }
        page.Write("</tr></thead>\n<tbody>\n");
    }

    /// <summary>A term of a definition list and its value.</summary>
    internal static void Term(TextWriter page, string term, string value)
    {
        page.Write("<dt>");
        Escape(page, term);
        page.Write("</dt><dd>");
        Escape(page, value);
        page.Write("</dd>");
    }

    /// <summary>A table cell holding <paramref name="text"/>, of class <paramref name="cssClass"/> when one is given.</summary>
    internal static void Cell(TextWriter page, string text, string? cssClass = null)
    {
        page.Write(cssClass is null ? "<td>" : "<td class=\"" + cssClass + "\">");
        Escape(page, text);
        page.Write("</td>");
    }

    /// <summary>A name's cell, indented by its nesting <paramref name="depth"/>.</summary>
    internal static void Indented(TextWriter page, string name, int depth)
    {
        page.Write("<td class=\"nm\" style=\"padding-left:");
        page.Write((0.3 + 1.5 * depth).ToString("0.0", CultureInfo.InvariantCulture));
        page.Write("em\">");
        Escape(page, name);
        page.Write("</td>");
    }

    /// <summary>A paragraph that says something about its section.</summary>
    internal static void Note(TextWriter page, string text)
    {
        page.Write("<p class=\"np\">");
        Escape(page, text);
        page.Write("</p>\n");
    }

    /// <summary>A link to <paramref name="href"/> whose text is <paramref name="text"/>.</summary>
    internal static void Link(TextWriter page, string href, string text, string? cssClass = null)
    {
        page.Write("<a href=\"");
        page.Write(href);
        page.Write('"');
        if (cssClass is not null)
        {
            page.Write(" class=\"");
            page.Write(cssClass);
            page.Write('"');
        }
        page.Write('>');
        Escape(page, text);
        page.Write("</a>");
    }

    /// <summary>A number as the page prints it, written without a string of its own (a number per line and per
    /// instruction).</summary>
    internal static void Number(TextWriter page, int value) => Formatted(page, value);

    /// <summary>The number of a listing line, a link to that line when <paramref name="lines"/>, the lines the page holds, has it; written
    /// without a string of its own.</summary>
    internal static void LineLink(TextWriter page, int line, IReadOnlySet<int> lines)
    {
        if (!lines.Contains(line))
        {
            Number(page, line);
            return;
        }
        page.Write("<a href=\"#");
        page.Write(HtmlAnchors.LinePrefix);
        Number(page, line);
        page.Write("\">");
        Number(page, line);
        page.Write("</a>");
    }

    /// <summary><paramref name="value"/> formatted in the invariant culture straight to <paramref name="page"/>: for a value whose text
    /// holds no markup character (a number, an IL offset).</summary>
    internal static void Formatted<T>(TextWriter page, T value) where T : ISpanFormattable
    {
        Span<char> text = stackalloc char[32];
        if (!value.TryFormat(text, out int length, default, CultureInfo.InvariantCulture))
            throw new InvalidOperationException($"'{value}' is longer than a number");
        page.Write(text[..length]);
    }

    /// <summary>The CSS class of a span of <paramref name="cls"/> (DESIGN-listing.md section 7.2): <c>s-</c> and the member's name in
    /// lower case, so a class added to the model has its markup by construction; <c>HtmlListingRendererTests</c> holds that the style
    /// colours every one, for a light and a dark page.</summary>
    public static string SpanClass(ListingSpanClass cls) => s_spanClasses[cls];

    private static readonly IReadOnlyDictionary<ListingSpanClass, string> s_spanClasses =
        Enum.GetValues<ListingSpanClass>().ToDictionary(c => c, c => "s-" + c.ToString().ToLowerInvariant());

    /// <summary>The kind's name in lower case, which follows <c>k-</c> in a line's class on the page; made once per kind.</summary>
    internal static string KindClass(ListingLineKind kind) => s_kindClasses[kind];

    private static readonly IReadOnlyDictionary<ListingLineKind, string> s_kindClasses =
        Enum.GetValues<ListingLineKind>().ToDictionary(k => k, k => k.ToString().ToLowerInvariant());

    /// <summary>The CSS class of a diagnostic of <paramref name="severity"/>.</summary>
    internal static string SeverityClass(ListingSeverity severity) => "sev-" + TextListingRenderer.SeverityWord(severity);
}
