// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Backend.Cil.SourceGen;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ THE CATALOGUE GENERATOR NAMES AN ENTRY FROM ITS OWN SIGNATURE, NEVER FROM ITS PLACE AMONG ITS OVERLOADS (kb/Work PB6850 R1-2;
/// <see cref="RuntimeMembersGenerator"/>). The generator runs here over a planted runtime whose overloads meet on a name (two
/// parameter types of one simple name in two namespaces; a method whose own name is another overload's disambiguated one), then
/// over the same runtime with one more overload: every name the first run gave still names the same member.
/// </summary>
public sealed class RuntimeMembersGeneratorNamingTests
{
    private const string Mark = """
        namespace WiseOwl.Cobol.Runtime
        {
            [System.AttributeUsage(System.AttributeTargets.All)]
            public sealed class GeneratedCodeCallableAttribute : System.Attribute { }
        }
        namespace Ns1 { public struct Range { } }
        namespace Ns2 { public struct Range { } }
        namespace Ns15 { public struct Range { } }
        """;

    private const string Catalogue = """
        namespace WiseOwl.Cobol.Backend.Cil.Catalog
        {
            internal sealed record TypeEntry(string Signature);
            internal sealed record MemberEntry(string Signature, object[] Parameters);
        }
        """;

    private static readonly Regex Entry = new("""public static MemberEntry (\w+) => new\("([^"]*)""", RegexOptions.CultureInvariant);

    /// <summary>The member entries the generator writes for a runtime whose <c>Api</c> class holds <paramref name="members"/>:
    /// property name to canonical signature; the generator's <c>#error</c> lines fail the test.</summary>
    private static Dictionary<string, string> Generate(string members)
    {
        string runtimeSource = Mark + "\nnamespace WiseOwl.Cobol.Runtime { public static class Api {\n" + members + "\n} }";
        CSharpCompilation runtime = CSharpCompilation.Create("WiseOwl.Cobol.Runtime", [CSharpSyntaxTree.ParseText(runtimeSource)],
            EditionCiteAnalyzerTests.Framework, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        Assert.Empty(runtime.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error));

        CSharpCompilation consumer = CSharpCompilation.Create("Consumer", [CSharpSyntaxTree.ParseText(Catalogue)],
            [.. EditionCiteAnalyzerTests.Framework, runtime.ToMetadataReference()], new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        GeneratorDriverRunResult run = CSharpGeneratorDriver.Create(new RuntimeMembersGenerator()).RunGenerators(consumer).GetRunResult();
        string text = Assert.Single(Assert.Single(run.Results).GeneratedSources).SourceText.ToString();
        Assert.DoesNotContain("#error", text, StringComparison.Ordinal);

        var entries = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (Match m in Entry.Matches(text)) entries.Add(m.Groups[1].Value, m.Groups[2].Value);
        return entries;
    }

    private const string Overloads = """
        [GeneratedCodeCallable] public static void Foo(Ns1.Range r) { }
        [GeneratedCodeCallable] public static void Foo(Ns2.Range r) { }
        [GeneratedCodeCallable] public static void Bar(int i) { }
        [GeneratedCodeCallable] public static void Bar(string s) { }
        [GeneratedCodeCallable] public static void Bar_Int32() { }
        """;

    [Fact]
    public void OverloadsThatMeetOnAName_AreNamedByTheirQualifiedTypes_NeverByNumber()
    {
        Dictionary<string, string> names = Generate(Overloads);
        Assert.Equal(5, names.Count);
        Assert.DoesNotContain(names.Keys, n => Regex.IsMatch(n, "_[0-9]+$", RegexOptions.CultureInvariant));
        Assert.Contains("Foo_Ns1_Range_Returns_System_Void", names.Keys);
        Assert.Contains("Foo_Ns2_Range_Returns_System_Void", names.Keys);
        Assert.Contains("Bar_String", names.Keys);
        // Bar(int) and the method Bar_Int32 meet on Bar_Int32: both take their qualified names, neither keeps it by order
        Assert.DoesNotContain("Bar_Int32", names.Keys);
    }

    [Fact]
    public void AddingAnOverload_MovesNoExistingName()
    {
        Dictionary<string, string> before = Generate(Overloads);
        Dictionary<string, string> after = Generate(Overloads + "\n[GeneratedCodeCallable] public static void Foo(Ns15.Range r) { }");
        Assert.Equal(before.Count + 1, after.Count);
        foreach ((string name, string signature) in before)
            Assert.True(after.TryGetValue(name, out string? now) && now == signature, $"{name} named {signature}; after the new overload it names {now ?? "nothing"}");
    }
}
