// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The most subscripts a reference may write: "an OCCURS clause may be subordinate to a data description entry that contains another
/// OCCURS clause as long as the number of subscripts required does not exceed seven" (ISO §2023:13.18.38.3 SR10, headed FORMATS 1 AND 3, so it
/// governs a table of the data division and a repeating entry of a report group alike). <see cref="Passes.OdoResolvePass"/> asks it of the
/// first and <see cref="ReportEntryBinder"/> of the second, each at the entry that needs the eighth subscript.</summary>
internal static class SubscriptLimit
{
    /// <summary>The maximum number of subscripts (§2023:8.4.2.3.3 SR3: "This allows a maximum of seven subscripts to be specified").</summary>
    private const int Maximum = 7;

    /// <summary>Is an entry whose items need <paramref name="subscripts"/> subscripts the first that exceeds the limit? What is beneath it exceeds it
    /// too and is not reported again.</summary>
    public static bool FirstBeyond(int subscripts) => subscripts == Maximum + 1;

    /// <summary>The rule in the words and the numbering of the edition in force.</summary>
    public static string Rule(EditionInfo edition) => edition.Cite(
        "\"One through seven subscripts are permitted in level 2\" (§1985:VI.1.3.4)",
        "\"as long as the number of subscripts required does not exceed seven\" (ISO §2023:13.18.38.3 SR10) — at most seven subscripts may be specified (§2023:8.4.2.3.3 SR3)",
        y2002: "\"as long as the number of subscripts required does not exceed seven\" (ISO §2002:13.16.36.2 SR9) — at most seven subscripts may be specified (§2002:8.4.1.2.2 SR3)",
        y2014: "\"as long as the number of subscripts required does not exceed seven\" (ISO §2014:13.18.38.2 SR10) — at most seven subscripts may be specified (§2014:8.4.1.2.2 SR3)");
}
