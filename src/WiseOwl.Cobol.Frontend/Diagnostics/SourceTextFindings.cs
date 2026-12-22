// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>⛔ THE ONE FUNNEL that reads a source or library text file and reports what its reading found (docs/CONFORMANCE.md
/// §7, Annex A.1 items 25 and 26): the main source (<c>FrontendDriver.Parse</c>) and every library text
/// (<c>CopyTextLocator.ReadLibraryText</c>) are read here, so the two can never report a reading differently. The read
/// itself, and its record, is the compilation's ambient-input gateway's (<see cref="CompilationInputs.ReadSourceText"/>);
/// the report is this layer's, because the gateway is a common type below the diagnostics layer.</summary>
public static class SourceTextFindings
{
    /// <summary>Read <paramref name="path"/> through <paramref name="inputs"/> and report its reading into
    /// <paramref name="diagnostics"/>: a file read as ISO/IEC 8859-1 draws the warning COBOL5435 and a marked file that is not
    /// well-formed in its encoding draws the error COBOL5434, each naming the file and the byte offset, at the start of that
    /// file. Returns null for the malformed file (its error is reported) and the text otherwise. The rule a finding cites is
    /// <paramref name="edition"/>'s; the bag's own is used when none is given.</summary>
    public static string? Read(CompilationInputs inputs, string path, DiagnosticBag? diagnostics, Editions.EditionInfo? edition = null)
    {
        var decoded = inputs.ReadSourceText(path);
        // The location names the file; the finding is once per file per bag, so a library text copied many times is one
        // finding and not one per COPY.
        var at = new SourceLocation(path, 0, 0, 0);
        // A text stage's bag carries no edition of its own, so its caller names it.
        var cited = edition ?? diagnostics?.Edition ?? Editions.EditionInfo.Latest;
        string rule = cited.CiteRuleFrom2002("§2002:8.1.2.1 GR1", "§2023:8.1.3.2 GR1", y2014: "§2014:8.1.2.1 GR1")
            // The item of the implementor-defined list, under each edition's own number.
            + $" ({cited.Choose("Annex B.1 item 23", "Annex A.1 item 25", y2002: "Annex B.1 item 23", y2014: "Annex A.1 item 25")})";
        switch (decoded.Reading)
        {
            case SourceTextReading.Malformed:
                ReportOnce(diagnostics, DiagnosticCatalog.SourceTextMalformedForItsMark.Code, DiagnosticSeverity.Error,
                    $"the file begins with a {decoded.EncodingName} byte-order mark but is not well-formed {decoded.EncodingName}: the "
                    + $"first byte it does not define is at offset {decoded.FaultOffset} — {rule}: a file "
                    + "with a byte-order mark is read in exactly the encoding the mark names, and this implementation does not substitute a "
                    + "character for a byte sequence that encoding does not define",
                    at);
                break;
            case SourceTextReading.Latin1:
                ReportOnce(diagnostics, DiagnosticCatalog.SourceTextReadAsLatin1.Code, DiagnosticSeverity.Warning,
                    "the file has no byte-order mark and is not well-formed UTF-8 (the first byte that is not UTF-8 is at offset "
                    + $"{decoded.FaultOffset}), so it is read as ISO/IEC 8859-1: each byte is the character with that code point — {rule}",
                    at);
                break;
        }

        return decoded.Text;
    }

    private static void ReportOnce(DiagnosticBag? diagnostics, string code, DiagnosticSeverity severity, string message,
        SourceLocation at)
    {
        if (diagnostics is not null && !diagnostics.Diagnostics.Any(d => d.Code == code && d.Location?.FileName == at.FileName))
            diagnostics.Report(code, severity, message, at, default);
    }
}
