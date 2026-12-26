// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Listing.Text;

namespace WiseOwl.Cobol.Listing.Html;

/// <summary>
/// The link vocabulary of the HTML listing (DESIGN-listing.md section 7.2): the element id of every record the page anchors, one
/// letter and the record's number, and where the link of a name leads (<see cref="NameHref"/>). A test or a tool addresses the page
/// by these ids.
/// </summary>
public static class HtmlAnchors
{
    /// <summary>The letter of a listing line's id (<see cref="LineId"/>), for a writer that prints the number itself.</summary>
    internal const string LinePrefix = "L";

    /// <summary>The letter of an object-code stretch's id (<see cref="RangeId"/>), for a writer that prints the number itself.</summary>
    internal const string RangePrefix = "C";

    /// <summary>The letter of a cross-reference symbol's id (<see cref="SymbolId"/>), for a writer that prints the number itself.</summary>
    internal const string SymbolPrefix = "Y";

    /// <summary>The element id of a section's block: <c>S-</c> and its <c>--listing-sections</c> word.</summary>
    public static string SectionId(ListingSection section) => "S-" + ListingSections.Spelling(section);

    /// <summary>The element id of a listing line's row: <c>L</c> and its number.</summary>
    public static string LineId(int line) => LinePrefix + line.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of the block under a statement's line that holds one stretch of its object code (and its instructions):
    /// <c>C</c> and the stretch's 1-based place in <see cref="ListingObjectCodeMap.Ranges"/>.</summary>
    public static string RangeId(int range) => RangePrefix + range.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of a diagnostic under its line: <c>D</c> and its id.</summary>
    public static string DiagnosticId(int diagnostic) => "D" + diagnostic.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of an inclusion's block: <c>I</c> and its id.</summary>
    public static string InclusionId(int inclusion) => "I" + inclusion.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of a data map entry's row: <c>M</c> and its id.</summary>
    public static string DataItemId(int item) => "M" + item.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of a file map entry's row: <c>F</c> and its id.</summary>
    public static string FileEntryId(int file) => "F" + file.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of a program map row: <c>P</c> and the unit's id.</summary>
    public static string ProgramId(int program) => "P" + program.ToString(CultureInfo.InvariantCulture);

    /// <summary>The element id of a method of the object-code map: <c>X</c> and its id.</summary>
    public static string MethodId(int method) => "X" + method.ToString(CultureInfo.InvariantCulture);

    /// <summary>The id of a cross-reference symbol's row (<see cref="ListingSymbol.Id"/>).</summary>
    public static string SymbolId(int symbol) => SymbolPrefix + symbol.ToString(CultureInfo.InvariantCulture);

    /// <summary>⛔ WHERE A NAME ON A SOURCE LINE LINKS (DESIGN-listing.md section 7.2): a reference to the line its symbol is defined
    /// on when the page holds that line, else to the symbol's cross-reference row; the definition itself to that row, which lists the
    /// symbol's references as links. Null when the page holds neither (a link is written only to an element the page holds).</summary>
    internal static string? NameHref(ListingSymbol symbol, ListingUse use, IReadOnlySet<int> lines, bool rowsHeld) =>
        use != ListingUse.Defined && CrossReferenceText.DefinedLine(symbol) is { } line && lines.Contains(line)
            ? "#" + LineId(line)
            : rowsHeld ? "#" + SymbolId(symbol.Id) : null;
}
