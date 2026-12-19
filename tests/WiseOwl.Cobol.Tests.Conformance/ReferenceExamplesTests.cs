// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ EVERY EXAMPLE THE LANGUAGE REFERENCE PRINTS COMPILES AND DISPLAYS WHAT THE PAGE SAYS IT DISPLAYS.
/// A reference page (<c>docs/manual/reference/</c>) prints an example as a <c>```cobol edition=85 format=fixed</c>
/// block and, right after it, the <c>```text</c> block of what the program displays, its writer deriving that output
/// from the standard (docs/manual/reference/CONTRIBUTING.md). <c>scripts/docchecks/reference.py</c> extracts them to
/// <c>tests/doc-facts/reference-examples.json</c> and holds the file to the pages; this test compiles each at the edition
/// and in the reference format the page states, runs it, and requires the page's output. No compiler test opens the
/// Markdown.
/// </summary>
public sealed class ReferenceExamplesTests
{
    public static IEnumerable<object[]> Examples() =>
        DocFacts.Load("reference-examples.json").GetProperty("examples").EnumerateArray()
            .Select(e => new object[] { e.GetProperty("name").GetString()! });

    private static System.Text.Json.JsonElement Example(string name) =>
        DocFacts.Load("reference-examples.json").GetProperty("examples").EnumerateArray()
            .Single(e => e.GetProperty("name").GetString() == name);

    [Theory]
    [MemberData(nameof(Examples))]
    public void AReferenceExample_CompilesAtItsEdition_AndDisplaysThePagesOutput(string name)
    {
        var example = Example(name);
        int edition = example.GetProperty("edition").GetInt32();
        var format = example.GetProperty("format").GetString() switch
        {
            "fixed" => InitialReferenceFormat.Fixed,
            "free" => InitialReferenceFormat.Free,
            var other => throw new InvalidOperationException($"{name}: format '{other}' is neither fixed nor free"),
        };
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition, format).CompileAndRun(example.GetProperty("source").GetString()!);
        Assert.True(ok, $"{example.GetProperty("page").GetString()}: {name} does not compile and run at --std {edition}: {detail}");
        Assert.Equal(CutRunner.Normalize(example.GetProperty("expected").GetString()!), stdout);
    }

    /// <summary>The extract holds at least the MOVE page's example: an empty file would make the theory above vacuous.</summary>
    [Fact]
    public void TheReferenceExamples_AreNotEmpty() =>
        Assert.NotEmpty(Examples());
}
