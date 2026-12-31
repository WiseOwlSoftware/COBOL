// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Every diagnostic code the compiler can report has a conformance-suite test that expects it: a refusal of
/// <c>conformance-suite/wiseowl/diagnostics/</c> whose <c>expect</c> or <c>beside</c> names the code, or a test whose recorded
/// warning (<c>warn-at</c>) does. A code no source program can draw, or none that the suite can hold, is in <see cref="NoSuiteTest"/>
/// with the reason and the test class that draws it another way. The codes are those of the diagnostics reference
/// (<see cref="DiagnosticReferenceFactsTests.Expected"/>): the catalog's, the parser's and the construct registry's.
/// </summary>
[Trait("Sweep", "tree")]
public sealed partial class DiagnosticCoverageDriftTests
{
    /// <summary>Why a code has no suite test, and the class of this tree's tests that draws it.</summary>
    /// <param name="Reason">What keeps a suite program from drawing the code.</param>
    /// <param name="TestClass">The test class that asserts the code.</param>
    private sealed record Exemption(string Reason, string TestClass);

    private const string Guard = "an internal guard: ";
    private const string Host = "a repository file, not the source, is at fault: ";

    /// <summary>The one list of codes without a suite test.</summary>
    private static readonly SortedDictionary<string, Exemption> NoSuiteTest = new(StringComparer.Ordinal)
    {
        ["COBOL0899"] = new(Guard + "a usage keyword without a mapping, a reference form the resolver defers or a record item without a byte image; every form the grammar accepts has one",
            nameof(UnreachedGuardTests)),
        ["COBOL1695"] = new(Guard + "a BASED record holding an item the shared byte cell cannot carry; every item that a data description entry can describe has a byte image",
            nameof(UnreachedGuardTests)),
        ["COBOL1756"] = new(Guard + "a statement or operand form the compiler has not built; no legal source is known to reach one",
            nameof(UnreachedGuardTests)),
        ["COBOL2319"] = new(Guard + "a condition refused with no rule reported, a compiler defect by definition", nameof(RefusalNodeDriftTests)),
        ["COBOL2362"] = new(Guard + "a statement refused with no rule reported, a compiler defect by definition", nameof(RefusalNodeDriftTests)),
        ["COBOL5704"] = new(Guard + "a character the lexer has no rule for; its last rule takes any character", "LexerTotalityDriftTests"),
        ["COBOL7363"] = new(Guard + "a VALIDATE operand in a storage form no place or cursor of the statement reaches; no data description is known to give one",
            nameof(UnreachedGuardTests)),

        ["COBOL5964"] = new(Host + "it is not a readable .NET assembly", "ExternalRepositoryResolutionTests"),
        ["COBOL5965"] = new(Host + "its record is malformed or exceeds the reader's limits", "ExternalRepositoryResolutionTests"),
        ["COBOL5966"] = new(Host + "its record describes an item that cannot be rebuilt", "ExternalRepositoryResolutionTests"),
        ["COBOL5967"] = new(Host + "another repository schema, runtime interface or call ABI wrote it", "ExternalRepositoryResolutionTests"),
        ["COBOL5970"] = new("the repository or reference path of the command line names no directory or file; a suite test names no path of the host",
            "ExternalRepositoryResolutionTests"),
        ["COBOL5972"] = new(Host + "the previous build of the output was written by another repository schema, runtime interface or call ABI", "ExternalRepositoryResolutionTests"),
        ["COBOL5976"] = new("two assemblies of one simple name, which the command line's repository directories publish; a suite test has one repository directory",
            "ExternalRepositoryClassImportTests"),

        ["COBOL9740"] = new("a program with more literal text than one .NET assembly holds (16 MB); too large for a suite file", "LongTextTests"),
        ["COBOL9741"] = new("a program that needs more members than one .NET class holds (over 65,000); too large for a suite file", "ClassMemberLimitsTests"),
        ["COBOL9850"] = new("the source format of the compile is `auto`, an option of the command line; a suite test states its format, fixed or free, and never leaves it to a guess",
            nameof(ReferenceFormatDetectorTests)),
    };

    [Fact]
    public void EveryCode_HasASuiteTest_OrAReason()
    {
        Assert.True(Directory.Exists(TestRepo.Suite("wiseowl", "diagnostics")),
            $"the conformance suite is missing: {TestRepo.Suite()} holds no tests, so no diagnostic's coverage can be read — run `git submodule update --init conformance-suite`");

        var codes = DiagnosticReferenceFactsTests.Expected().Keys.ToHashSet(StringComparer.Ordinal);
        var manifest = SuiteManifest.Manifest;
        var expected = manifest.Refusals.Values.SelectMany(r => new[] { r.Expect, r.Beside })
            .Concat(manifest.Editions.Values.SelectMany(tests => tests.Values).Select(t => t.Warns))
            .OfType<string>()
            .SelectMany(text => Code().Matches(text).Select(m => m.Value))
            .ToHashSet(StringComparer.Ordinal);

        var failures = codes.Where(c => !expected.Contains(c) && !NoSuiteTest.ContainsKey(c)).Order(StringComparer.Ordinal)
            .Select(c => $"{c}: no conformance-suite test expects it. Add a program that draws it with wiseowl/diagnostics/<id>.json naming "
                + "the code (conformance-suite/README.md, \"Adding a test\"), or, when no program can, an entry in NoSuiteTest with the reason.")
            .Concat(expected.Where(c => !codes.Contains(c)).Order(StringComparer.Ordinal)
                .Select(c => $"{c}: a conformance-suite test expects it and no descriptor has it."))
            .Concat(NoSuiteTest.Keys.Where(c => !codes.Contains(c)).Select(c => $"{c}: in NoSuiteTest, and no descriptor has it. Remove the entry."))
            .Concat(NoSuiteTest.Keys.Where(expected.Contains).Select(c => $"{c}: in NoSuiteTest, and a conformance-suite test expects it. Remove the entry."))
            .ToList();
        Assert.True(failures.Count == 0, string.Join("\n", failures));
    }

    /// <summary>A code without a suite test is still drawn by a test: the class its entry names is in this tree and names the code.</summary>
    [Fact]
    public void EveryCodeWithoutASuiteTest_IsDrawnByTheClassItNames()
    {
        var classes = Directory.EnumerateFiles(TestRepo.Tests(), "*.cs", SearchOption.AllDirectories)
            .ToLookup(f => Path.GetFileNameWithoutExtension(f), StringComparer.Ordinal);
        Assert.All(NoSuiteTest, entry => Assert.True(
            classes[entry.Value.TestClass].Any(f => File.ReadAllText(f).Contains(entry.Key, StringComparison.Ordinal)),
            $"{entry.Key}: the test class {entry.Value.TestClass} does not exist or does not name the code"));
    }

    [GeneratedRegex(@"\bCOBOL\d{4}\b")]
    private static partial Regex Code();
}
