// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using FrontendDescriptor = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptor;
using FrontendDescriptors = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The diagnostic descriptors the compiler holds are their rows (<c>src/WiseOwl.Cobol.Editions/Diagnostics/Rows/</c>, one JSON file for
/// each; <c>python scripts/gen_diagnostics.py --write</c> generates the C#). The generator's own <c>--check</c>, an audit of
/// <c>scripts/doc_audits.py</c>, holds the generated text to the rows; this test asks the compiled classes: each field has its row's
/// columns, every descriptor's stable <see cref="DiagnosticDescriptor.Id"/> is unique, its code is unique outside the families that share
/// one, and every code the exception-checking PERFORM emits is a catalog descriptor.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DiagnosticRegistryDriftTests
{
    /// <summary>Codes DELIBERATELY shared by multiple descriptors: the split families. Any other shared code is a
    /// collision — COBOL1535 has one descriptor, like every other code outside the split families.</summary>
    private static readonly string[] SharedCodes = ["COBOL0899", "COBOL1533"];

    [Fact]
    public void EveryDescriptor_HasUniqueId()
    {
        var dupes = DiagnosticCatalog.All
            .GroupBy(d => d.Id, StringComparer.Ordinal)
            .Where(g => g.Count() > 1)
            .Select(g => g.Key)
            .ToList();
        Assert.True(dupes.Count == 0, $"duplicate descriptor Id(s): [{string.Join(", ", dupes)}]");
    }

    /// <summary>No two descriptors may share a COBOL#### Code — one user-visible code, one meaning — except the
    /// deliberate split-code families (<see cref="SharedCodes"/>: many staged-loud descriptors share 0899/1533 by
    /// design). Id-uniqueness alone cannot catch a code collision (two kebab names, one code) — the shipped
    /// COBOL1573 collision class.</summary>
    [Fact]
    public void EveryDescriptor_HasUniqueCode_OutsideSplitFamilies()
    {
        var dupes = DiagnosticCatalog.All
            .Where(d => !SharedCodes.Contains(d.Code))
            .GroupBy(d => d.Code, StringComparer.Ordinal)
            .Where(g => g.Count() > 1)
            .Select(g => $"{g.Key} [{string.Join(", ", g.Select(d => d.Id))}]")
            .ToList();
        Assert.True(dupes.Count == 0, $"descriptor code collision(s): {string.Join("; ", dupes)}");
    }

    /// <summary>⛔ THE EXCEPTION-CHECKING (FORMAT-3) PERFORM'S CODES ARE ALL CATALOG DESCRIPTORS. The
    /// family COBOL1597-1617 was written as bare string literals at <c>ctx.Edition.Error("COBOL16nn", …)</c>,
    /// so the whole family had no catalogue row, no DIAGNOSTICS.md entry and no suppress key. Every code the
    /// binder emits has a descriptor (1598, 1602, 1603 and 1609 are reserved numbers no rule emits).</summary>
    [Fact]
    public void ExceptionCheckingPerformCodes_AreCatalogDescriptors()
    {
        string[] emitted =
        [
            "COBOL1597", "COBOL1599", "COBOL1600", "COBOL1601", "COBOL1604", "COBOL1605", "COBOL1606",
            "COBOL1607", "COBOL1608", "COBOL1610", "COBOL1611", "COBOL1612", "COBOL1613", "COBOL1614",
            "COBOL1615", "COBOL1616", "COBOL1617",
        ];
        var known = DiagnosticCatalog.All.Where(d => d.Severity == WiseOwl.Cobol.Editions.Diagnostics.DiagnosticSeverity.Error)
            .Select(d => d.Code).ToHashSet(StringComparer.Ordinal);
        Assert.All(emitted, code => Assert.True(known.Contains(code), $"{code} has no error-severity descriptor"));
    }

    /// <summary>Every descriptor of the catalog, and every one of the front end, is what its row says; no row lacks its field and no
    /// field its row. A descriptor's citation names each clause its arms cite and each clause its row writes, and no other.</summary>
    [Fact]
    public void EveryDescriptor_IsItsRow()
    {
        var tables = Json(Path.Combine(RowsDirectory, "tables.json"));
        var catalog = RowsOf("DiagnosticCatalog");
        var codes = RowsOf("EditionCodes").ToDictionary(r => r.Key, r => Text(r.Value, "code")!, StringComparer.Ordinal);
        var fields = FieldsOf<DiagnosticDescriptor>(typeof(DiagnosticCatalog));
        Assert.Equal(catalog.Keys.Order(StringComparer.Ordinal), fields.Keys.Order(StringComparer.Ordinal));
        Assert.Equal(fields.Values.OrderBy(d => d.Code, StringComparer.Ordinal).ThenBy(d => d.Id, StringComparer.Ordinal), DiagnosticCatalog.All);
        foreach (var (name, row) in catalog)
        {
            var annex = Text(row, "annex") is { } a ? Enum.Parse<DeclinedAnnex>(a) : DeclinedAnnex.None;
            var expected = new DiagnosticDescriptor(
                CodeOf(row), Text(row, "id")!, Enum.Parse<DiagnosticSeverity>(Text(row, "severity")!, ignoreCase: true),
                Text(row, "title")!, fields[name].IsoSection, Shared("suppressKeys", Text(row, "suppressKey"), "key"), annex,
                Text(row, "no1985Rule") ?? Shared("no1985Reasons", Text(row, "no1985Reason"), "reason"),
                Text(row, "title1985"), Text(row, "rule1985"), Text(row, "title2002"), Text(row, "title2014"));
            Assert.Equal(expected, fields[name]);
            string written = Text(row, "citation") ?? "";
            string[] stated = row.TryGetProperty("arms", out var arms) ? [.. arms.EnumerateArray().SelectMany(CitationsOf).SelectMany(ClausesOf)] : [];
            Assert.True(ClausesOf(written).Concat(stated).ToHashSet(StringComparer.Ordinal).SetEquals(ClausesOf(expected.IsoSection))
                && expected.IsoSection.EndsWith(stated is [] || written is "" ? written : written.Replace("ISO §", "§", StringComparison.Ordinal), StringComparison.Ordinal),
                $"{name}: IsoSection '{expected.IsoSection}' is not what its arms cite [{string.Join(", ", stated)}] and then its row's '{written}'");
        }

        var front = RowsOf("DiagnosticDescriptors");
        var frontFields = FieldsOf<FrontendDescriptor>(typeof(FrontendDescriptors));
        Assert.Equal(front.Keys.Order(StringComparer.Ordinal), frontFields.Keys.Order(StringComparer.Ordinal));
        Assert.Equal(frontFields.OrderBy(f => f.Key, StringComparer.Ordinal).Select(f => f.Value), FrontendDescriptors.All);
        foreach (var (name, row) in front)
            Assert.Equal(new FrontendDescriptor(CodeOf(row), Text(row, "template")!), frontFields[name]);

        // What each citation of an arm prints at COBOL-2023, or at the last edition where it prints.
        static IEnumerable<string> CitationsOf(JsonElement arm) => arm.GetProperty("citations").EnumerateArray()
            .Select(c => new[] { "later", "y2014", "y2002", "y1985" }.Select(slot => c.GetProperty(slot).GetString()).First(text => text is not (null or ""))!);

        static IEnumerable<string> ClausesOf(string text) => Regex.Matches(text, @"§\d{4}:[A-Z0-9]+(\.[A-Z0-9]+)*(?![a-z])").Select(m => m.Value);

        string CodeOf(JsonElement row) => Text(row, "code") ?? Shared("families", Text(row, "family"), "code")
            ?? Text(row, "twinOf")!.Split('.') switch
            {
                ["EditionCodes", var name] => codes[name],
                ["DiagnosticCatalog", var name] => CodeOf(catalog[name]),
                var other => throw new InvalidDataException(string.Join('.', other)),
            };

        string? Shared(string table, string? name, string column) =>
            name is null ? null : Text(tables.GetProperty(table).EnumerateArray().Single(e => e.GetProperty("name").GetString() == name), column);

        // A text is a string, or strings joined with nothing between them; "${Name}" is a quotation of tables.json, or a constant of the assembly.
        string? Text(JsonElement row, string column) =>
            !row.TryGetProperty(column, out var value) ? null
            : value.ValueKind == JsonValueKind.String ? Piece(value.GetString()!)
            : string.Concat(value.EnumerateArray().Select(p => Piece(p.GetString()!)));

        string Piece(string piece)
        {
            if (!piece.StartsWith("${", StringComparison.Ordinal)) return piece;
            string name = piece[2..^1];
            return name.Split('.') is [var type, var constant]
                ? (string)typeof(EditionCodes).Assembly.GetType("WiseOwl.Cobol.Editions." + type, throwOnError: true)!.GetField(constant)!.GetRawConstantValue()!
                : Shared("quotations", name, "text")!;
        }
    }

    private static string RowsDirectory => TestRepo.Src("WiseOwl.Cobol.Editions", "Diagnostics", "Rows");

    private static JsonElement Json(string file)
    {
        using var document = JsonDocument.Parse(File.ReadAllText(file));
        return document.RootElement.Clone();
    }

    private static Dictionary<string, JsonElement> RowsOf(string @class) =>
        Directory.GetFiles(Path.Combine(RowsDirectory, @class), "*.json")
            .ToDictionary(f => Path.GetFileNameWithoutExtension(f), Json, StringComparer.Ordinal);

    private static Dictionary<string, T> FieldsOf<T>(Type @class) where T : class =>
        @class.GetFields(BindingFlags.Public | BindingFlags.Static).Where(f => f.FieldType == typeof(T))
            .ToDictionary(f => f.Name, f => (T)f.GetValue(null)!, StringComparer.Ordinal);
}
