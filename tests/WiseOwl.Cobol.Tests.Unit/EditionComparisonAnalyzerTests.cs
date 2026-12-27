// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using WiseOwl.Cobol.Analyzers;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="EditionComparisonAnalyzer"/> (WOCA0010) refuses a comparison of an edition's year outside the edition registers
/// (docs/rearchitecture/DESIGN-edition-rules.md section 6.5): the question is asked by name instead.</summary>
public sealed class EditionComparisonAnalyzerTests
{
    private const string Registers = """
        namespace WiseOwl.Cobol.Editions
        {
            public readonly record struct EditionInfo(int Year) { public bool HasClassNational => Year >= 2002; }
            public sealed class EditionContext { public EditionInfo Edition => new(85); public int DialectLevel => Edition.Year; }
        }
        """;

    /// <summary>The findings over a member of a class of <paramref name="assembly"/>, as "line kind"; line 1 is <paramref name="members"/>'s first.</summary>
    private static IReadOnlyList<string> Analyze(string members, string assembly = "WiseOwl.Cobol.Compiler", string container = "class Site", string? ns = null,
        string path = "/repo/Site.cs")
    {
        string source = $"{(ns is null ? "" : $"namespace {ns};")} using System; using WiseOwl.Cobol.Editions; {container} {{ {members}\n}}";
        if (ns is null) source = source.TrimStart();
        var compilation = CSharpCompilation.Create(assembly,
            [CSharpSyntaxTree.ParseText(Registers, EditionCiteAnalyzerTests.Parse, path: "/repo/obj/Registers.g.cs"), CSharpSyntaxTree.ParseText(source, EditionCiteAnalyzerTests.Parse, path: path)],
            EditionCiteAnalyzerTests.Framework, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
        Assert.True(errors.Count == 0, "the planted source does not bind:\n" + string.Join("\n", errors.Take(20)));
        return [.. compilation.WithAnalyzers([new EditionComparisonAnalyzer()]).GetAnalyzerDiagnosticsAsync().GetAwaiter().GetResult()
            .OrderBy(d => d.Location.SourceSpan.Start)
            .Select(d =>
            {
                Assert.Equal(EditionComparisonAnalyzer.Id, d.Id);
                string message = d.GetMessage(System.Globalization.CultureInfo.InvariantCulture);
                return $"{d.Location.GetLineSpan().StartLinePosition.Line + 1} {message["This ".Length..message.IndexOf(" compares", StringComparison.Ordinal)]}";
            })];
    }

    /// <summary>Every form of comparison of a year read from the edition, whichever side the year is on.</summary>
    [Theory]
    [InlineData("bool M(EditionInfo e) => e.Year < 2002;", "operator")]
    [InlineData("bool M(EditionInfo e) => 2014 <= e.Year;", "operator")]
    [InlineData("bool M(EditionContext c) => c.DialectLevel == 85;", "operator")]
    [InlineData("bool M(EditionContext? c) => c?.DialectLevel >= 2023;", "operator")]
    [InlineData("bool M(EditionInfo e, int since) => e.Year >= since;", "operator")]
    [InlineData("bool M(EditionInfo e) => e.Year is 2002 or 2014;", "pattern")]
    [InlineData("bool M(EditionInfo e) => e is { Year: < 2002 };", "pattern")]
    [InlineData("bool M(EditionContext c) => c is not { DialectLevel: >= 2014 };", "pattern")]
    [InlineData("int M(EditionInfo e) => e.Year switch { 85 => 30, _ => 31 };", "switch expression")]
    [InlineData("int M(EditionInfo e) { switch (e.Year) { case 85: return 30; default: return 31; } }", "switch statement")]
    [InlineData("int M(EditionInfo e) { switch (e.Year) { case < 2002: return 30; default: return 31; } }", "switch statement")]
    [InlineData("int M(EditionInfo e) => e.Year.CompareTo(2002);", "call")]
    [InlineData("bool M(EditionInfo e) => e.Year.Equals(85);", "call")]
    public void AComparisonOfTheEditionsYear_IsRefused(string member, string kind) => Assert.Equal([$"1 {kind}"], Analyze(member));

    /// <summary>A year that a parameter or a local carries is recognized by its name, or by the edition it is compared with whatever its name.</summary>
    [Theory]
    [InlineData("bool M(int dialectLevel, int since) => dialectLevel >= since;")]
    [InlineData("bool M(int editionYear, int since) => since <= editionYear;")]
    [InlineData("bool M(int n) => n < 2002;")]
    [InlineData("bool M(EditionInfo e) { int y = e.Year; return y >= 2014; }")]
    [InlineData("bool M(int year) => year == 85;")]
    [InlineData("bool M(int level) => level == 85;")]
    public void AYearInAParameterOrALocal_IsRefused(string member) => Assert.Equal(["1 operator"], Analyze(member));

    /// <summary>A tuple's element is judged by the value matched against it.</summary>
    [Fact]
    public void AYearInATuplePattern_IsRefused() =>
        Assert.Equal(["1 switch expression"], Analyze("""int M(EditionInfo e, bool b) => (e.Year, b) switch { (85, true) => 1, _ => 2 };"""));

    /// <summary>What is no comparison of a year: a named question, an 85 that is a count, a year's text, a stored year, and a bool whose name says edition.</summary>
    [Theory]
    [InlineData("bool M(EditionInfo e) => e.HasClassNational;")]
    [InlineData("bool M(int columns) => columns == 85;")]
    [InlineData("string M(EditionInfo e) => $\"COBOL-{e.Year}\";")]
    [InlineData("int M(EditionInfo e) => e.Year;")]
    [InlineData("bool M(EditionInfo a, EditionInfo b) => a == b;")]
    [InlineData("bool M(string edition) => edition == \"2002\";")]
    [InlineData("sealed class Clause { public bool InEdition; } bool M(Clause c) => c is { InEdition: true };")]
    [InlineData("bool M(bool inEdition) => inEdition == true;")]
    public void WhatComparesNoYear_IsNotRefused(string member) => Assert.Empty(Analyze(member));

    /// <summary>The registers compare years: the editions assembly, the two deciders of the run time (a type inside one included) and generated code. The
    /// same names elsewhere, and another type of the run time, do not.</summary>
    [Fact]
    public void TheRegisters_CompareYears_AndNothingElseDoes()
    {
        const string member = "static bool M(int editionYear) => editionYear >= 2002;";
        Assert.Empty(Analyze(member, assembly: EditionComparisonAnalyzer.RegisterAssembly));
        Assert.Empty(Analyze(member, path: "/repo/obj/Site.g.cs"));
        Assert.Empty(Analyze(member, "WiseOwl.Cobol.Runtime", "public static class DialectBehaviors", "WiseOwl.Cobol.Runtime.Control"));
        Assert.Empty(Analyze($"static class Inner {{ {member} }}", "WiseOwl.Cobol.Runtime", "public static class DialectBehaviors", "WiseOwl.Cobol.Runtime.Control"));
        Assert.Empty(Analyze(member, "WiseOwl.Cobol.Runtime", "public static class IsoCitations", "WiseOwl.Cobol.Runtime.Exceptions"));
        Assert.Equal(["1 operator"], Analyze(member, "WiseOwl.Cobol.Runtime", "public static class CobolNames", "WiseOwl.Cobol.Runtime"));
        Assert.Equal(["1 operator"], Analyze(member, "WiseOwl.Cobol.Compiler", "public static class DialectBehaviors", "WiseOwl.Cobol.Compiler"));
    }

    /// <summary>The two deciders are types of the run time: a rename would leave the exemption naming nothing.</summary>
    [Fact]
    public void TheRunTimeDeciders_Exist() =>
        Assert.All(EditionComparisonAnalyzer.RunTimeDeciders, name => Assert.NotNull(typeof(WiseOwl.Cobol.Runtime.Control.DialectBehaviors).Assembly.GetType(name)));

    /// <summary>The rule is an error that no configuration lowers.</summary>
    [Fact]
    public void TheRule_IsAnUnconfigurableError() =>
        Assert.All(new EditionComparisonAnalyzer().SupportedDiagnostics, d =>
        {
            Assert.Equal(DiagnosticSeverity.Error, d.DefaultSeverity);
            Assert.Contains(WellKnownDiagnosticTags.NotConfigurable, d.CustomTags);
        });
}
