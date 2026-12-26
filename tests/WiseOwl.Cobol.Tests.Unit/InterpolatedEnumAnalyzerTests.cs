// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using WiseOwl.Cobol.Analyzers;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="InterpolatedEnumAnalyzer"/> (WOCA0006) reports an enum value spliced into the message of a diagnostic, and
/// nothing else (kb/Work PB7470). The analyzer runs over the real compilation of every <c>src/</c> project at build time, so a clean
/// build is the sweep; these tests plant each shape beside stand-ins for the reporters it recognizes.</summary>
public sealed class InterpolatedEnumAnalyzerTests
{
    private const string Reporters = """
        enum Kind { PageHeading, Detail }
        sealed class DiagnosticDescriptor { }
        sealed class DiagnosticArm { public string With(params System.ReadOnlySpan<object?> values) => ""; }
        sealed class EditionContext { public void Error(string code, string message) { } public void Error(DiagnosticArm arm, params System.ReadOnlySpan<object?> values) { } }
        static class Words { public static string Of(Kind k) => k == Kind.PageHeading ? "PAGE HEADING" : "DETAIL"; }
        """;

    /// <summary>The WOCA0006 diagnostics over a planted class body, each as "line: enum".</summary>
    private static IReadOnlyList<string> Analyze(string members)
    {
        string source = Reporters + "\nclass C\n{\n    static void Report(DiagnosticDescriptor d, string message) { }\n" + members + "\n}\n";
        var compilation = CSharpCompilation.Create("planted",
            [CSharpSyntaxTree.ParseText(source, EditionCiteAnalyzerTests.Parse, path: "planted.cs")],
            EditionCiteAnalyzerTests.Framework,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
        Assert.True(errors.Count == 0, "the planted source does not bind:\n" + string.Join("\n", errors.Take(20)));
        return [.. compilation.WithAnalyzers([new InterpolatedEnumAnalyzer()]).GetAnalyzerDiagnosticsAsync().GetAwaiter().GetResult()
            .OrderBy(d => d.Location.GetLineSpan().StartLinePosition)
            .Select(d => $"{d.Location.GetLineSpan().StartLinePosition.Line + 1}: {d.GetMessage(System.Globalization.CultureInfo.InvariantCulture)}")];
    }

    private static string Message(int line) =>
        $"{line}: This diagnostic message splices a value of the enum 'Kind', which prints the member's C# name; splice its COBOL words (kb/Work PB7470)";

    /// <summary>A hole, a concatenation operand, the enum's own ToString(), a nullable enum, a conditional arm, and a local built
    /// by its initializer and a compound assignment: each in the message of a descriptor-coded report or of a reporter that
    /// takes a code.</summary>
    [Fact]
    public void AnEnumSplicedIntoADiagnosticMessage_IsRefused() =>
        Assert.Equal([Message(9), Message(10), Message(11), Message(12), Message(13), Message(16), Message(17)], Analyze("""
                void A(DiagnosticDescriptor d, Kind k) => Report(d, $"TYPE {k} requires a PAGE clause");
                void B(DiagnosticDescriptor d, Kind k) => Report(d, "TYPE " + k);
                void D(EditionContext e, Kind k) => e.Error("COBOL9501", "TYPE " + k.ToString());
                void E(DiagnosticDescriptor d, Kind? k) => Report(d, $"TYPE {k}");
                void F(DiagnosticDescriptor d, Kind k, bool b) => Report(d, b ? "none" : $"TYPE {k}");
                void G(DiagnosticDescriptor d, Kind k)
                {
                    string message = $"TYPE {k}";
                    message += $" and {k}";
                    Report(d, message);
                }
            """));

    /// <summary>An enum that is a value of an arm, or is spliced into one: where the arm is reported, where it takes its values, and where
    /// a method takes an arm and its values in an array.</summary>
    [Fact]
    public void AnEnumAmongTheValuesOfAnArm_IsRefused() =>
        Assert.Equal([Message(9), Message(10), Message(11), Message(12), Message(13)], Analyze("""
                void A(EditionContext e, DiagnosticArm a, Kind k) => e.Error(a, "RD-1", k);
                void B(EditionContext e, DiagnosticArm a, Kind k) => e.Error(a, $"TYPE {k}");
                string D(DiagnosticArm a, Kind? k) => a.With(k);
                void E(DiagnosticArm a, Kind k) => Declined(a, 1, k.ToString());
                void F(DiagnosticArm a, Kind k, bool b) => Declined(a, b ? "none" : "TYPE " + k);
                static void Declined(DiagnosticArm a, params object?[] values) { }
            """));

    /// <summary>The enum's COBOL words, a number, a string, and an enum in a string that is no diagnostic's message.</summary>
    [Fact]
    public void WordsANumberOrANonMessageString_AreAccepted() =>
        Assert.Empty(Analyze("""
                void A(DiagnosticDescriptor d, Kind k, int n, string s) => Report(d, $"TYPE {Words.Of(k)} line {n} of {s}");
                void E(EditionContext e, DiagnosticArm a, Kind k, int n) => e.Error(a, Words.Of(k), n, k == Kind.Detail ? "one" : "two");
                string B(Kind k) => $"internal: {k}";
                void D(Kind k) => throw new System.InvalidOperationException($"no arm for {k}");
            """));

    /// <summary>The rule is an error that no configuration lowers.</summary>
    [Fact]
    public void TheRule_IsAnUnconfigurableError() =>
        Assert.All(new InterpolatedEnumAnalyzer().SupportedDiagnostics, d =>
        {
            Assert.Equal(DiagnosticSeverity.Error, d.DefaultSeverity);
            Assert.Contains(WellKnownDiagnosticTags.NotConfigurable, d.CustomTags);
        });
}

/// <summary>The words a repository message names a unit's kind by (kb/Work PB7470): every member has words, and none is a
/// C# identifier (no member's name, no capital inside a word but the abbreviation CLR).</summary>
public sealed class RepositoryUnitKindWordsTests
{
    [Fact]
    public void EveryKind_HasWordsThatAreNotItsMemberName() =>
        Assert.All(Enum.GetValues<WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind>(), kind =>
        {
            string words = WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKindWords.Words(kind);
            Assert.NotEqual(kind.ToString(), words);
            Assert.Matches("^(CLR|[a-z]+)( (CLR|[a-z]+))*$", words);
        });
}
