// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// THE SURFACE READER (kb/Work PB6861; the Cecil parity plan's section 4.5 item 5): <see cref="CilSurface.Of"/> meets every kind of public type, and it compares what item 5
/// names, the public members (properties and events among them) and their nullability DECODED PER MEMBER, never as attribute rows.
/// </summary>
public sealed class CilSurfaceTests
{
    /// <summary>An assembly with a public interface (ILVerify's <c>IResolver</c>) reads, and the interface is listed with no base: an interface's base-type handle is nil,
    /// which reads as a type definition of row 0 and threw <c>BadImageFormatException</c> before (the census met it on an object-oriented program of the population).</summary>
    [Fact]
    public void AnInterface_IsListedWithNoBase()
    {
        IReadOnlyList<string> surface = CilSurface.Of(typeof(ILVerify.IResolver).Assembly.Location);
        string line = Assert.Single(surface, l => l.StartsWith("type ILVerify.IResolver ", StringComparison.Ordinal));
        Assert.EndsWith(" : ", line, StringComparison.Ordinal);
        Assert.Contains(surface, l => l.Contains("ILVerify.IResolver::ResolveAssembly", StringComparison.Ordinal));
    }

    private const string Annotated = """
        #nullable enable
        public class C
        {
            public string? Name { get; set; }
            public event System.EventHandler? Changed;
            public string? Field;
            public string? Find(string key, string? fallback) => fallback;
        }
        """;

    /// <summary>A member whose annotation is dropped reads different: a method's return and a parameter, a field, a property and an event, each from its own line. One
    /// annotation stated through a different attribute placement (Roslyn moves the common byte to a <c>NullableContextAttribute</c> when most members share it) reads equal.</summary>
    [Fact]
    public void Nullability_IsComparedPerMember_NotAsAttributeRows()
    {
        IReadOnlyList<string> annotated = Surface(Annotated);
        // The method's return and its second parameter are annotated (2), its first is not (1); the property, the field and the event are annotated.
        Assert.Contains(annotated, l => l.Contains("C::Find [", StringComparison.Ordinal) && l.EndsWith("nullable return [2] (1:[1], 2:[2])", StringComparison.Ordinal));
        Assert.Contains(annotated, l => l.Contains("C::Name property", StringComparison.Ordinal) && l.EndsWith("nullable [2]", StringComparison.Ordinal));
        Assert.Contains(annotated, l => l.Contains("C::Field field", StringComparison.Ordinal) && l.EndsWith("nullable [2]", StringComparison.Ordinal));
        Assert.Contains(annotated, l => l.Contains("C::Changed event System.EventHandler", StringComparison.Ordinal) && l.EndsWith("nullable [2]", StringComparison.Ordinal));

        foreach (string dropped in (string[])["public string? Name", "public event System.EventHandler? Changed", "public string? Field", "public string? Find", "string? fallback"])
        {
            IReadOnlyList<string> other = Surface(Annotated.Replace(dropped, dropped.Replace("?", "", StringComparison.Ordinal), StringComparison.Ordinal));
            Assert.False(annotated.SequenceEqual(other), $"dropping the annotation of '{dropped}' left the surface equal");
        }

        // The same annotations with the context stated the other way round (oblivious context, every member annotated by its own attribute) read the same lines.
        string perMember = """
            #nullable enable
            public class C
            {
                public string? Name { get; set; }
                public event System.EventHandler? Changed;
                public string? Field;
                public string? Find(string key, string? fallback) => fallback;
                public string? A() => null;
                public string? B() => null;
                public string? D() => null;
            }
            """;
        IReadOnlyList<string> manyAnnotated = Surface(perMember);
        foreach (string member in (string[])["C::Find [", "C::Name property", "C::Field field", "C::Changed event"])
            Assert.Equal(annotated.Single(l => l.Contains(member, StringComparison.Ordinal)), manyAnnotated.Single(l => l.Contains(member, StringComparison.Ordinal)));
    }

    /// <summary>The surface of the C# library <paramref name="source"/>, compiled in memory and written to a scratch file.</summary>
    private static IReadOnlyList<string> Surface(string source)
    {
        CSharpCompilation compilation = CSharpCompilation.Create("Surface", [CSharpSyntaxTree.ParseText(source)], EditionCiteAnalyzerTests.Framework,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        string directory = ScratchDirectory.Create("surface-");
        try
        {
            string path = Path.Combine(directory, "Surface.dll");
            var emitted = compilation.Emit(path);
            Assert.True(emitted.Success, string.Join("\n", emitted.Diagnostics));
            return CilSurface.Of(path);
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}
