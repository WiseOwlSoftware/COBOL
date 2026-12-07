// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE EMIT TREE STATES .NET SEMANTICS AND NO PRESENTATION (kb/Work PB6838, PB6848; DESIGN-emit-tree.md §2.3, the plan's section 2.3). By reflection over every node, type and
/// reference of the tree:
/// <list type="number">
/// <item>no property's type (through <c>ImmutableArray</c> and <c>Nullable</c>) is declared in a back end, in <c>Microsoft.CodeAnalysis</c>, or in a type whose name says C#, a
/// style, syntax or IL;</item>
/// <item>no property of type <c>string</c> exists outside an allowlist: text is a name the compiler allocated, a constant, a comment, a type or member identity, or the migration
/// hatch's site, never a spelling a printer should have chosen;</item>
/// <item>every kind is a sealed record, and every abstract type of the hierarchy is a marked root (so the generator gives it its visitor);</item>
/// <item>the Lowering assembly references no code-generation package and no back end: <c>IlOp</c>, Roslyn, Cecil and the writers are the printers' (the edges file holds the
/// direction, <see cref="ArchitectureEdgesDriftTests"/>).</item>
/// </list>
/// Each rule is red on its planted counterexample.
/// </summary>
public sealed class EmitTreeShapeDriftTests
{
    /// <summary>The <c>string</c> properties allowed, as <c>Type.Property</c>. A name is one <c>CsNames.Allocate</c> gave at bind time; the rest are the tree's own text.</summary>
    private static readonly HashSet<string> AllowedText = new(StringComparer.Ordinal)
    {
        "Comment.Text",
        "ModuleType.QualifiedName", "TypeRef.Assembly", "TypeRef.Namespace", "TypeRef.Name",
        "MethodRef.Name", "MethodRef.MethodName", "MethodInstance.MethodName", "MethodTarget.MethodName", "FieldRef.Name", "PropertyRef.Name", "Local.Name", "LabelRef.Name",
        "ModuleDecl.Name", "TypeDecl.Name", "GenericParameterDecl.Name", "FieldDecl.Name", "MethodDecl.Name", "ParameterDecl.Name", "PropertyDecl.Name", "EventDecl.Name",
        "NamedArg.Name", "StringSwitchSection.Values",
        "UnconvertedStatements.Site", "UnconvertedExpr.Site",
    };

    private static readonly Regex PresentationName = new(@"CSharp|Style|Syntax|^Il[A-Z]|^Il$", RegexOptions.CultureInvariant);

    private static readonly Assembly Lowering = typeof(EmitNode).Assembly;

    private static IEnumerable<Type> TreeTypes() =>
        Lowering.GetTypes().Where(t => !t.IsNested && (t == typeof(EmitNode) || t == typeof(EmitValue) || t.IsSubclassOf(typeof(EmitNode)) || t.IsSubclassOf(typeof(EmitValue))));

    private static IEnumerable<PropertyInfo> Properties(Type type) =>
        type.GetProperties(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.DeclaredOnly).Where(p => p.Name != "EqualityContract");

    /// <summary>The types a property of <paramref name="type"/> holds: the element of an <c>ImmutableArray</c>, the underlying type of a <c>Nullable</c>, else itself.</summary>
    private static Type Held(Type type)
    {
        if (type.IsGenericType && type.GetGenericTypeDefinition() == typeof(ImmutableArray<>)) return Held(type.GetGenericArguments()[0]);
        return Nullable.GetUnderlyingType(type) ?? type;
    }

    internal static IEnumerable<string> ShapeOffences(IEnumerable<Type> types, ISet<string> allowedText)
    {
        foreach (var type in types)
            foreach (var property in Properties(type))
            {
                var held = Held(property.PropertyType);
                string where = $"{type.Name}.{property.Name}";
                string? assembly = held.Assembly.GetName().Name;
                string ns = held.Namespace ?? "";
                if (assembly!.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal) || ns.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal)
                    || ns.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal) || assembly.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal))
                    yield return $"{where} is a {held.FullName}, a type of a back end or of Roslyn";
                if (PresentationName.IsMatch(held.Name)) yield return $"{where} is a {held.Name}, whose name says presentation (C#, style, syntax or IL)";
                if (held == typeof(string) && !allowedText.Contains(where)) yield return $"{where} is a string outside the allowlist";
            }
    }

    [Fact]
    public void NoNodePropertyIsAPresentationTypeOrAFreeString()
    {
        var types = TreeTypes().ToList();
        Assert.True(types.Count > 80, $"the census found {types.Count} types of the tree");
        Assert.Contains(types, t => t == typeof(Call));
        Assert.Empty(ShapeOffences(types, AllowedText));
    }

    [Fact]
    public void EveryKindIsASealedRecord_AndEveryAbstractTypeIsAMarkedRoot()
    {
        var types = TreeTypes().ToList();
        var marker = Lowering.GetType("WiseOwl.Cobol.Lowering.Tree.EmitNodeAttribute")!;
        var problems = new List<string>();
        foreach (var type in types)
        {
            bool isRecord = type.GetMethod("<Clone>$", BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance) is not null;
            if (!isRecord) problems.Add($"{type.Name} is no record");
            if (type.IsAbstract && type.GetCustomAttribute(marker) is null) problems.Add($"{type.Name} is abstract and no [EmitNode] root: no visitor covers its kinds");
            if (!type.IsAbstract && !type.IsSealed) problems.Add($"{type.Name} is a kind of the tree but is not sealed");
        }
        Assert.Empty(problems);
    }

    [Fact]
    public void TheLoweringAssemblyReferencesNoCodeGenerationPackageAndNoBackEnd()
    {
        string path = Path.Combine(AppContext.BaseDirectory, "WiseOwl.Cobol.Lowering.dll");
        using var pe = new PEReader(File.OpenRead(path));
        var metadata = pe.GetMetadataReader();
        var references = metadata.AssemblyReferences.Select(h => metadata.GetString(metadata.GetAssemblyReference(h).Name)).ToList();
        Assert.Contains("System.Runtime", references);   // the read saw the references
        Assert.DoesNotContain(references, r => r.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal) || r.StartsWith("Mono.Cecil", StringComparison.Ordinal)
            || r.StartsWith("System.Reflection.Metadata", StringComparison.Ordinal) || r.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal));
        // IlOp is the IL printer's: no member of the Lowering assembly names a type of the Cil namespaces.
        var typeRefs = metadata.TypeReferences.Select(h => metadata.GetString(metadata.GetTypeReference(h).Namespace)).Where(n => n.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal));
        Assert.Empty(typeRefs);
    }

    // ── the rules are red on their counterexamples ───────────────────────────────────────────────────────────────────────────────────────────

    private sealed record PlantedSyntax(Microsoft.CodeAnalysis.SyntaxNode Node);

    private sealed record PlantedFreeText(string Spelling);

    private sealed record PlantedStyle(ImmutableArray<CastStyle> Styles);

    private sealed record CastStyle;

    private sealed record PlantedBackend(WiseOwl.Cobol.Backend.CSharp.RoslynBackend Backend);

    [Fact]
    public void TheRules_SeeACounterexample()
    {
        var offences = ShapeOffences([typeof(PlantedSyntax), typeof(PlantedFreeText), typeof(PlantedStyle), typeof(PlantedBackend)], new HashSet<string>()).ToList();
        Assert.Contains(offences, o => o.StartsWith("PlantedSyntax.Node", StringComparison.Ordinal) && o.Contains("Roslyn", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedFreeText.Spelling", StringComparison.Ordinal) && o.Contains("string outside the allowlist", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedStyle.Styles", StringComparison.Ordinal) && o.Contains("presentation", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedBackend.Backend", StringComparison.Ordinal) && o.Contains("back end", StringComparison.Ordinal));
        Assert.Empty(ShapeOffences([typeof(PlantedFreeText)], new HashSet<string> { "PlantedFreeText.Spelling" }));
    }
}
