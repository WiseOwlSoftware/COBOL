// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Listing.Text;
using static WiseOwl.Cobol.Listing.Html.HtmlMarkup;

namespace WiseOwl.Cobol.Listing.Html;

/// <summary>
/// One stretch of a statement's object code on the HTML listing (DESIGN-listing.md sections 6.9 and 7.2): its heading and its
/// instructions. The source section prints them under the statement's line and the object-code section where the page does not hold that line.
/// </summary>
internal static class HtmlObjectCodeBlock
{
    /// <summary>The heading of a stretch of a statement's code: its column and the text listing's <see cref="ObjectCodeText.StretchText"/>.</summary>
    internal static string StretchHeading(ListingObjectRange range, IReadOnlyDictionary<int, ListingMethod> methods) =>
        string.Create(CultureInfo.InvariantCulture, $"col {range.Column}  ") + ObjectCodeText.StretchText(range, methods[range.Method]);

    /// <summary>A stretch's instructions and the lines of its method's exception-handling structure among them, in the
    /// one order the text listing prints them (<see cref="ObjectCodeText.CodeLines"/>), each indented by its nesting depth.</summary>
    internal static void Instructions(TextWriter page, ListingObjectRange range, ListingMethod method)
    {
        if (range.Instructions is null) return;
        page.Write("<table class=\"il\">\n<tbody>\n");
        foreach (var line in ObjectCodeText.CodeLines(range))
        {
            if (line.Instruction is { } instruction)
            {
                page.Write("<tr><td");
                Indent(page, line.Depth);
                page.Write('>');
                Formatted(page, new IlOffset(instruction.Offset));   // no markup character in an offset
                page.Write("</td>");
                Cell(page, instruction.OpCode);
                Cell(page, instruction.Operand ?? "");
            }
            else
            {
                page.Write("<tr class=\"rg\"><td colspan=\"3\"");
                Indent(page, line.Depth);
                page.Write('>');
                Escape(page, ObjectCodeText.RegionText(line.Mark!, method.Regions));
                page.Write("</td>");
            }
            page.Write("</tr>\n");
        }
        page.Write("</tbody>\n</table>\n");
    }

    /// <summary>A cell's indentation for a line of object code <paramref name="depth"/> levels deep: none at depth 0 (most rows), so the
    /// page carries the attribute only where a region nests the row.</summary>
    private static void Indent(TextWriter page, int depth)
    {
        if (depth == 0) return;
        page.Write(" style=\"padding-left:");
        Number(page, depth * ObjectCodeText.RegionIndent);
        page.Write("ch\"");
    }
}
