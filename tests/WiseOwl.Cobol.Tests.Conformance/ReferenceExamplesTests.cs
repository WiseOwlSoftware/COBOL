// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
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
/// <para>The family is partitioned (<see cref="TestPartitioning"/>): xUnit runs one class serially, and a serial class that compiles
/// and runs every example outlasts the rest of the leg.</para>
/// </summary>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class ReferenceExamplesTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count: each holds a 16th of the examples, whatever their number.</summary>
    public const int Partitions = 16;

    /// <summary>Every example that runs.</summary>
    [PartitionedRowSource(nameof(Examples))]
    public static IEnumerable<object[]> AllExamples() => ReferenceExamples.Names(ReferenceExamples.Running);

    /// <summary>This partition's share of the examples that run.</summary>
    public static IEnumerable<object[]> Examples() => TestPartitioning.SliceRows<TSlot>(AllExamples(), Partitions);

    /// <summary>Every example that draws a diagnostic.</summary>
    [PartitionedRowSource(nameof(DiagnosticExamples))]
    public static IEnumerable<object[]> AllDiagnosticExamples() => ReferenceExamples.Names(ReferenceExamples.Drawing);

    /// <summary>This partition's share of the examples that draw a diagnostic.</summary>
    public static IEnumerable<object[]> DiagnosticExamples() => TestPartitioning.SliceRows<TSlot>(AllDiagnosticExamples(), Partitions);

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
        var example = ReferenceExamples.Example(ReferenceExamples.Running, name);
        string page = example.GetProperty("page").GetString()!;
        int edition = example.GetProperty("edition").GetInt32();
        bool clean = example.TryGetProperty("clean", out var c) && c.GetBoolean();
        var (compiled, findings, compileDetail, ran, stdout, runDetail) = ReferenceExamples.Compile(example, name,
            static (dir, r) =>
            {
                if (!r.Success)
                    return (false, Findings(r), $"{r.Status}: {string.Join("\n", r.Diagnostics.Errors())}", false, "", "");
                var (ok, output, detail) = CutRunner.Run(Path.Combine(dir, "prog.dll"), dir);
                return (true, Findings(r), "", ok, output, detail);
            });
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
        var example = ReferenceExamples.Example(ReferenceExamples.Drawing, name);
        string page = example.GetProperty("page").GetString()!;
        int edition = example.GetProperty("edition").GetInt32();
        var expected = example.GetProperty("diagnostics").EnumerateArray()
            .Select(d => (Code: d.GetProperty("code").GetString()!, Severity: d.GetProperty("severity").GetString() switch
            {
                "error" => DiagnosticSeverity.Error,
                "warning" => DiagnosticSeverity.Warning,
                var other => throw new InvalidOperationException($"{name}: severity '{other}' is neither error nor warning"),
            })).ToList();
        var (success, findings) = ReferenceExamples.Compile(example, name, static (_, r) => (r.Success, Findings(r)));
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

}

/// <summary>The partitions run every example: both kinds have examples, and each slot has its class.</summary>
public sealed class ReferenceExamplesTestsCoverage
{
    [Fact]
    public void ThePartitions_HoldEveryExampleOnce()
    {
        var slots = typeof(ReferenceExamplesTestsCoverage).Assembly.GetTypes()
            .Where(t => t.BaseType is { IsGenericType: true } b && b.GetGenericTypeDefinition() == typeof(ReferenceExamplesTestsBase<>))
            .Select(t => t.BaseType!).ToList();
        foreach (var (sliced, all) in new[]
        {
            (nameof(ReferenceExamplesTestsBase<Slot0>.Examples), ReferenceExamplesTestsBase<Slot0>.AllExamples()),
            (nameof(ReferenceExamplesTestsBase<Slot0>.DiagnosticExamples), ReferenceExamplesTestsBase<Slot0>.AllDiagnosticExamples()),
        })
        {
            var expected = all.Select(row => (string)row[0]).Order(StringComparer.Ordinal).ToList();
            Assert.NotEmpty(expected);
            Assert.Equal(expected, slots.SelectMany(t => (IEnumerable<object[]>)t.GetMethod(sliced)!.Invoke(null, null)!)
                .Select(row => (string)row[0]).Order(StringComparer.Ordinal));
        }
    }
}

// The partitions, each its own xUnit collection.

/// <summary>Reference-examples partition 0 of <see cref="ReferenceExamplesTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class ReferenceExamplesTests_P0 : ReferenceExamplesTestsBase<Slot0>;

/// <summary>Reference-examples partition 1.</summary>
public sealed class ReferenceExamplesTests_P1 : ReferenceExamplesTestsBase<Slot1>;

/// <summary>Reference-examples partition 2.</summary>
public sealed class ReferenceExamplesTests_P2 : ReferenceExamplesTestsBase<Slot2>;

/// <summary>Reference-examples partition 3.</summary>
public sealed class ReferenceExamplesTests_P3 : ReferenceExamplesTestsBase<Slot3>;

/// <summary>Reference-examples partition 4.</summary>
public sealed class ReferenceExamplesTests_P4 : ReferenceExamplesTestsBase<Slot4>;

/// <summary>Reference-examples partition 5.</summary>
public sealed class ReferenceExamplesTests_P5 : ReferenceExamplesTestsBase<Slot5>;

/// <summary>Reference-examples partition 6.</summary>
public sealed class ReferenceExamplesTests_P6 : ReferenceExamplesTestsBase<Slot6>;

/// <summary>Reference-examples partition 7.</summary>
public sealed class ReferenceExamplesTests_P7 : ReferenceExamplesTestsBase<Slot7>;

/// <summary>Reference-examples partition 8.</summary>
public sealed class ReferenceExamplesTests_P8 : ReferenceExamplesTestsBase<Slot8>;

/// <summary>Reference-examples partition 9.</summary>
public sealed class ReferenceExamplesTests_P9 : ReferenceExamplesTestsBase<Slot9>;

/// <summary>Reference-examples partition 10.</summary>
public sealed class ReferenceExamplesTests_P10 : ReferenceExamplesTestsBase<Slot10>;

/// <summary>Reference-examples partition 11.</summary>
public sealed class ReferenceExamplesTests_P11 : ReferenceExamplesTestsBase<Slot11>;

/// <summary>Reference-examples partition 12.</summary>
public sealed class ReferenceExamplesTests_P12 : ReferenceExamplesTestsBase<Slot12>;

/// <summary>Reference-examples partition 13.</summary>
public sealed class ReferenceExamplesTests_P13 : ReferenceExamplesTestsBase<Slot13>;

/// <summary>Reference-examples partition 14.</summary>
public sealed class ReferenceExamplesTests_P14 : ReferenceExamplesTestsBase<Slot14>;

/// <summary>Reference-examples partition 15.</summary>
public sealed class ReferenceExamplesTests_P15 : ReferenceExamplesTestsBase<Slot15>;
