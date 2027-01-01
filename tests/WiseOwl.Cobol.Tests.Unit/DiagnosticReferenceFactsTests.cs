// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection;
using System.Text.Encodings.Web;
using System.Text.Json;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using FrontendDescriptor = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptor;
using FrontendDescriptors = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE DIAGNOSTICS REFERENCE IS WRITTEN FROM THE COMPILER'S OWN DESCRIPTORS. Every code the compiler can report has one file
/// <c>tests/doc-facts/diagnostics/&lt;CODE&gt;.json</c> holding what its descriptors say: the <see cref="DiagnosticCatalog"/>
/// descriptors that carry it, else the parser's (<see cref="FrontendDescriptors"/>), else the construct rows of the version
/// matrix that report it (<see cref="ConstructRegistry"/>). <c>scripts/docs/ref_diagnostics.py</c> writes the manual's page of each
/// code from that file, and the <c>cobol --explain</c> text and the link on every printed diagnostic are that page. This test
/// holds the files equal to the descriptors, so a new code, a changed title or a removed descriptor reaches the page. One file per
/// code, so two changes that each add a diagnostic never edit the same file.
/// <para>Regenerate with <c>WISEOWL_COBOL_WRITE_DOC_FACTS=1 dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter
/// "FullyQualifiedName~DiagnosticReferenceFactsTests"</c>, then <c>python scripts/docs/ref_diagnostics.py --write</c>.</para>
/// </summary>
public sealed class DiagnosticReferenceFactsTests
{
    /// <summary>The variable that makes the test write the files instead of comparing them.</summary>
    internal const string WriteVariable = "WISEOWL_COBOL_WRITE_DOC_FACTS";

    private static string Directory_ => TestRepo.At("tests", "doc-facts", "diagnostics");

    private static readonly JsonSerializerOptions Json = new()
    {
        WriteIndented = true,
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        NewLine = "\n",
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
        DefaultIgnoreCondition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull,
    };

    private sealed record Entry(
        string Source, string Id, string Severity, string Title, string? Rule = null, string? Rule1985 = null,
        string? Title1985 = null, string? No1985Rule = null, string? SuppressKey = null, int? IntroducedIn = null,
        int? RemovedIn = null, int? ObsoleteIn = null, string? WithoutEffect = null);

    /// <summary>A relaxed rule (<see cref="RelaxedRules"/>) that accepts a form the code refuses, with <paramref name="Option"/> the option it needs.</summary>
    private sealed record RelaxedEntry(string Id, string? Option, string Accepted, string Effect);

    private sealed record CodeFacts(string Code, IReadOnlyList<Entry> Entries, IReadOnlyList<RelaxedEntry>? Relaxed);

    private static IReadOnlyList<RelaxedEntry>? RelaxedOf(string code)
    {
        RelaxedEntry[] rows = [.. RelaxedRules.All.Where(r => r.Refusals.Contains(code)).OrderBy(r => r.Id, StringComparer.Ordinal)
            .Select(r => new RelaxedEntry(r.Id, r.Class == RelaxedRuleClass.MayHideMistake ? "--permissive" : null, r.Accepted, r.Effect))];
        return rows.Length == 0 ? null : rows;
    }

    /// <summary>Every code's file text, by code.</summary>
    internal static SortedDictionary<string, string> Expected()
    {
        var byCode = new SortedDictionary<string, List<Entry>>(StringComparer.Ordinal);
        foreach (var d in DiagnosticCatalog.All)
        {
            Add(byCode, d.Code, new Entry("catalog", d.Id, d.Severity.ToString().ToLowerInvariant(), d.Title, d.IsoSection, d.Rule1985,
                d.Title1985, d.No1985Rule, d.SuppressKey));
        }
        var catalogued = byCode.Keys.ToHashSet(StringComparer.Ordinal);
        foreach (var field in typeof(FrontendDescriptors).GetFields(BindingFlags.Public | BindingFlags.Static)
                     .Where(f => f.FieldType == typeof(FrontendDescriptor)))
        {
            var d = (FrontendDescriptor)field.GetValue(null)!;
            if (!catalogued.Contains(d.Code))
                Add(byCode, d.Code, new Entry("parser", field.Name, "error", d.MessageTemplate));
        }
        foreach (var row in ConstructRegistry.Entries.Where(r => !catalogued.Contains(r.DiagnosticCode)))
        {
            Add(byCode, row.DiagnosticCode, new Entry("construct", row.Id, row.ObsoleteIn is not null && row.RemovedIn is null ? "warning" : "error",
                row.Display, row.Citation, row.Rule1985, IntroducedIn: row.IntroducedIn, RemovedIn: row.RemovedIn, ObsoleteIn: row.ObsoleteIn, WithoutEffect: row.WithoutEffect));
        }
        return new SortedDictionary<string, string>(
            byCode.ToDictionary(kv => kv.Key, kv => JsonSerializer.Serialize(
                new CodeFacts(kv.Key, kv.Value.OrderBy(e => e.Source, StringComparer.Ordinal).ThenBy(e => e.Id, StringComparer.Ordinal).ToList(), RelaxedOf(kv.Key)),
                Json) + "\n"),
            StringComparer.Ordinal);
    }

    private static void Add(SortedDictionary<string, List<Entry>> byCode, string code, Entry entry)
    {
        if (!byCode.TryGetValue(code, out var list)) byCode[code] = list = [];
        list.Add(entry);
    }

    /// <summary>Each code's file holds what its descriptors say, and no file names a code the compiler no longer reports.</summary>
    [Fact]
    public void EveryDiagnosticCode_HasItsFactsFile()
    {
        var expected = Expected();
        Assert.True(expected.Count > 700, $"only {expected.Count} diagnostic codes were found: the descriptor sources are not being read");
        string dir = Directory_;
        if (Environment.GetEnvironmentVariable(WriteVariable) == "1")
        {
            Directory.CreateDirectory(dir);
            foreach (string stray in Directory.GetFiles(dir, "*.json").Where(f => !expected.ContainsKey(Path.GetFileNameWithoutExtension(f))))
                File.Delete(stray);
            foreach (var (code, text) in expected)
                File.WriteAllText(Path.Combine(dir, code + ".json"), text);
        }
        var actual = Directory.Exists(dir)
            ? Directory.GetFiles(dir, "*.json").ToDictionary(f => Path.GetFileNameWithoutExtension(f), f => File.ReadAllText(f).Replace("\r\n", "\n"),
                StringComparer.Ordinal)
            : [];
        var missing = expected.Keys.Where(c => !actual.ContainsKey(c)).ToList();
        var stale = expected.Where(kv => actual.TryGetValue(kv.Key, out var text) && text != kv.Value).Select(kv => kv.Key).ToList();
        var strays = actual.Keys.Where(c => !expected.ContainsKey(c)).ToList();
        Assert.True(missing.Count + stale.Count + strays.Count == 0,
            $"tests/doc-facts/diagnostics/ disagrees with the compiler's descriptors: missing [{string.Join(", ", missing.Take(20))}], "
            + $"stale [{string.Join(", ", stale.Take(20))}], no longer reported [{string.Join(", ", strays.Take(20))}]. Regenerate with "
            + $"{WriteVariable}=1 dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter \"FullyQualifiedName~DiagnosticReferenceFactsTests\", "
            + "then python scripts/docs/ref_diagnostics.py --write.");
    }
}
