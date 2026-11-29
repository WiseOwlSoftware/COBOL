// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using WiseOwl.Cobol.Analyzers;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="InterpolatedMethodGroupAnalyzer"/> (WOCA0005; kb/Work PB6389) reports a method group spliced into a string, in an
/// interpolation hole or as an operand of a string concatenation, and nothing else. The analyzer runs over the real compilation of every
/// <c>src/</c> project at build time, so a clean build is the sweep; these tests plant each shape.</summary>
public sealed class InterpolatedMethodGroupAnalyzerTests
{
    /// <summary>The WOCA0005 diagnostics over a planted class body, each as "line: message".</summary>
    private static IReadOnlyList<string> Analyze(string members)
    {
        string source = "class C\n{\n" + members + "\n}\n";
        var compilation = CSharpCompilation.Create("planted",
            [CSharpSyntaxTree.ParseText(source, EditionCiteAnalyzerTests.Parse, path: "planted.cs")],
            EditionCiteAnalyzerTests.Framework,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
        Assert.True(errors.Count == 0, "the planted source does not bind:\n" + string.Join("\n", errors.Take(20)));
        return [.. compilation.WithAnalyzers([new InterpolatedMethodGroupAnalyzer()]).GetAnalyzerDiagnosticsAsync().GetAwaiter().GetResult()
            .OrderBy(d => d.Location.GetLineSpan().StartLinePosition)
            .Select(d => $"{d.Location.GetLineSpan().StartLinePosition.Line + 1}: {d.GetMessage(System.Globalization.CultureInfo.InvariantCulture)}")];
    }

    private static string Message(int line, string method) =>
        $"{line}: This interpolation hole or string concatenation splices the method group '{method}', so it prints a delegate's "
        + "type name; call the method (kb/Work PB6389)";

    /// <summary>PB6389's shape (an instance method of one parameter, its call's argument forgotten), a static one, and the same
    /// splice through a string concatenation, on either side.</summary>
    [Fact]
    public void AMethodGroupSplicedIntoAString_IsRefused() =>
        Assert.Equal([Message(5, "Face"), Message(6, "Name"), Message(7, "Face"), Message(8, "Name")], Analyze("""
                string Face(int edition) => edition.ToString();
                static string Name() => "N";
                string A(C member) => $"organization is {member.Face}; each";
                string B() => $"{Name,10}";
                string D(C member) => "organization is " + member.Face;
                string E() => Name + " is the name";
            """));

    /// <summary>A call in the hole, a delegate VALUE (a local holding a lambda's result), and a lambda's invocation are values.</summary>
    [Fact]
    public void ACallOrADelegateValue_IsAccepted() =>
        Assert.Empty(Analyze("""
                string Face(int edition) => edition.ToString();
                string A(C member) => $"organization is {member.Face(85)}" + member.Face(2023);
                string B(System.Func<int, string> f) => $"{f}" + f(1);
            """));

    /// <summary>The rule is an error that no configuration lowers.</summary>
    [Fact]
    public void TheRule_IsAnUnconfigurableError() =>
        Assert.All(new InterpolatedMethodGroupAnalyzer().SupportedDiagnostics, d =>
        {
            Assert.Equal(DiagnosticSeverity.Error, d.DefaultSeverity);
            Assert.Contains(WellKnownDiagnosticTags.NotConfigurable, d.CustomTags);
        });
}
