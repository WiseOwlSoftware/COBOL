// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ EVERY EXAMPLE THE LANGUAGE AND DIAGNOSTICS REFERENCES PRINT DOES WHAT THE PAGE SAYS IT DOES.
/// A reference page (<c>docs/manual/reference/</c>) prints two kinds of example (docs/manual/reference/CONTRIBUTING.md):
/// <list type="bullet">
/// <item>a program that runs, a <c>```cobol edition=85 format=fixed</c> block followed by the <c>```text</c> block of what
/// it displays, its writer deriving that output from the standard. On a diagnostics page it is the corrected form of the
/// program that draws the diagnostic, and it must also compile with no diagnostic at all (<c>clean</c>);</item>
/// <item>a program that draws diagnostics, the same block with <c>expect=CODE[,CODE...]</c>: its compilation reports
/// exactly those codes, each at the severity its descriptors state (the page's generated summary), fails when one of them
/// is an error, and succeeds when all are warnings.</item>
/// </list>
/// <c>scripts/docchecks/reference.py</c> extracts both to <c>tests/doc-facts/reference-examples.json</c>, holds the file
/// to the pages, and holds each diagnostics page's examples to its own code; this test compiles each at the edition and in
/// the reference format the page states. No compiler test opens the Markdown.
/// </summary>
public sealed class ReferenceExamplesTests
{
    private static JsonElement Extract => DocFacts.Load("reference-examples.json");

    public static IEnumerable<object[]> Examples() => Names("examples");

    public static IEnumerable<object[]> DiagnosticExamples() => Names("diagnostic_examples");

    private static IEnumerable<object[]> Names(string kind) =>
        Extract.GetProperty(kind).EnumerateArray().Select(e => new object[] { e.GetProperty("name").GetString()! });

    private static JsonElement Example(string kind, string name) =>
        Extract.GetProperty(kind).EnumerateArray().Single(e => e.GetProperty("name").GetString() == name);

    private static InitialReferenceFormat FormatOf(JsonElement example, string name) =>
        example.GetProperty("format").GetString() switch
        {
            "fixed" => InitialReferenceFormat.Fixed,
            "free" => InitialReferenceFormat.Free,
            var other => throw new InvalidOperationException($"{name}: format '{other}' is neither fixed nor free"),
        };

    /// <summary>The diagnostics a compilation reported that a reader sees as a finding: its errors and warnings (an
    /// <see cref="DiagnosticSeverity.Info"/> record is a compiler stage's note, not a finding).</summary>
    private static List<(string Code, DiagnosticSeverity Severity)> Findings(CompilerDriver.Result r) =>
        [.. r.Diagnostics.Where(d => d.Severity != DiagnosticSeverity.Info).Select(d => (d.Code, d.Severity))];

    private static string Describe(IEnumerable<(string Code, DiagnosticSeverity Severity)> findings) =>
        string.Join(", ", findings.Select(f => $"{f.Code} ({f.Severity})").Distinct()) is { Length: > 0 } s ? s : "none";

    [Theory]
    [MemberData(nameof(Examples))]
    public void AReferenceExample_CompilesAtItsEdition_AndDisplaysThePagesOutput(string name)
    {
        var example = Example("examples", name);
        string page = example.GetProperty("page").GetString()!;
        int edition = example.GetProperty("edition").GetInt32();
        bool clean = example.TryGetProperty("clean", out var c) && c.GetBoolean();
        var (compiled, findings, compileDetail, ran, stdout, runDetail) = EditionHarness.CompileStaged(
            example.GetProperty("source").GetString()!, edition, permissive: false, copybooks: null, flagExtensions: false,
            static (dir, r) =>
            {
                if (!r.Success)
                    return (false, Findings(r), $"{r.Status}: {string.Join("\n", r.Errors)}", false, "", "");
                var (ok, output, detail) = CutRunner.Run(Path.Combine(dir, "prog.dll"), dir);
                return (true, Findings(r), "", ok, output, detail);
            },
            FormatOf(example, name));
        Assert.True(compiled, $"{page}: {name} does not compile at --std {edition}: {compileDetail}");
        if (clean)
            Assert.True(findings.Count == 0,
                $"{page}: {name} is the corrected form of a diagnostics page's program and must compile with no diagnostic, "
                + $"but reports {Describe(findings)}");
        Assert.True(ran, $"{page}: {name} does not run to completion at --std {edition}: {runDetail}");
        Assert.Equal(CutRunner.Normalize(example.GetProperty("expected").GetString()!), stdout);
    }

    [Theory]
    [MemberData(nameof(DiagnosticExamples))]
    public void ADiagnosticExample_ReportsExactlyItsCodes_AtTheirSeverity(string name)
    {
        var example = Example("diagnostic_examples", name);
        string page = example.GetProperty("page").GetString()!;
        int edition = example.GetProperty("edition").GetInt32();
        var expected = example.GetProperty("diagnostics").EnumerateArray()
            .Select(d => (Code: d.GetProperty("code").GetString()!, Severity: d.GetProperty("severity").GetString() switch
            {
                "error" => DiagnosticSeverity.Error,
                "warning" => DiagnosticSeverity.Warning,
                var other => throw new InvalidOperationException($"{name}: severity '{other}' is neither error nor warning"),
            })).ToList();
        var (success, findings) = EditionHarness.CompileStaged(
            example.GetProperty("source").GetString()!, edition, permissive: false, copybooks: null, flagExtensions: false,
            static (_, r) => (r.Success, Findings(r)), FormatOf(example, name));
        string reported = Describe(findings);

        // Exactly its codes: each expected code is reported at its severity, and no other code is reported.
        foreach (var (code, severity) in expected)
            Assert.True(findings.Contains((code, severity)),
                $"{page}: {name} must draw {code} ({severity}) at --std {edition}; it reports {reported}");
        var strays = findings.Select(f => f.Code).Distinct().Except(expected.Select(e => e.Code)).ToList();
        Assert.True(strays.Count == 0,
            $"{page}: {name} draws {string.Join(", ", strays)} beyond its expect= list at --std {edition}; it reports {reported}");

        // An error fails the compilation; a program that draws only warnings still compiles.
        bool drawsAnError = expected.Any(e => e.Severity == DiagnosticSeverity.Error);
        Assert.True(success != drawsAnError,
            drawsAnError
                ? $"{page}: {name} draws an error, so it must fail to compile at --std {edition}, but it compiled"
                : $"{page}: {name} draws only warnings, so it must still compile at --std {edition}, but it failed: {reported}");
    }

    /// <summary>The extract holds at least the MOVE page's example: an empty file would make the theory above vacuous.</summary>
    [Fact]
    public void TheReferenceExamples_AreNotEmpty() =>
        Assert.NotEmpty(Examples());

    /// <summary>The diagnostics reference's worked templates draw their codes: an empty list would make the diagnostic
    /// theory vacuous.</summary>
    [Fact]
    public void TheDiagnosticExamples_AreNotEmpty() =>
        Assert.NotEmpty(DiagnosticExamples());
}
