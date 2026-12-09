// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ THE EMIT TREE STATES .NET SEMANTICS AND NO PRESENTATION (kb/Work PB6838, PB6848; DESIGN-emit-tree.md §3, the plan's section 2.3). By reflection over every stored
/// member of every node, type and reference of the tree (and of <see cref="EmitModule"/> and <see cref="EmitUnit"/>), transitively:
/// <list type="number">
/// <item>a member holds (through <c>ImmutableArray</c>, <c>IReadOnlyList</c> and <c>Nullable</c>) a type of the tree, a primitive or an enum, a <c>string</c> on the text
/// allowlist, or a named exception; any other struct or record struct is looked into member by member, and any other class, <c>object</c> included, is refused;</item>
/// <item>no held type is declared in a back end, in <c>Microsoft.CodeAnalysis</c>, or in a type whose name says C#, a style, syntax or IL;</item>
/// <item>every kind is a sealed record, and every abstract type of the hierarchy is a marked root (so the generator gives it its visitor);</item>
/// <item>the Lowering assembly references no code-generation package and no back end: <c>IlOp</c>, Roslyn, Cecil and the writers are the printers' (the edges file holds the
/// direction, <see cref="ArchitectureEdgesDriftTests"/>).</item>
/// </list>
/// Text is a name the compiler allocated, a comment, a type or member identity, or the migration hatch's site and recording, never a spelling a printer should have chosen.
/// A <see cref="Constant"/>'s value is the one <c>object</c> the tree holds, and <see cref="EmitTreeChecker"/> refuses a value that is not of its constant's type.
/// Each rule is red on its planted counterexample.
/// </summary>
public sealed class EmitTreeShapeDriftTests
{
    /// <summary>The <c>string</c> members allowed, as <c>Type.Member</c>. A name is one <c>CsNames.Allocate</c> gave at bind time; the rest are the tree's own text.</summary>
    private static readonly HashSet<string> AllowedText = new(StringComparer.Ordinal)
    {
        "Comment.Text",
        "ModuleType.QualifiedName", "TypeRef.Assembly", "TypeRef.Namespace", "TypeRef.Name",
        "MethodRef.Name", "FieldRef.Name", "PropertyRef.Name", "Local.Name", "LabelRef.Name", "ParamPlace.Name",
        "ModuleDecl.Name", "ModuleDecl.Namespace", "ImportDecl.Namespace", "ImportDecl.Alias", "ImportDecl.Type", "TypeDecl.Name", "ConstDecl.Name", "FieldDecl.Name", "MethodDecl.Name", "ParameterDecl.Name", "PropertyDecl.Name", "AutoPropertyDecl.Name",
        "NamedArg.Name", "ParameterDefault.Name",
        "UnconvertedStatements.Site", "UnconvertedExpr.Site", "UnconvertedMembers.Site", "EmitUnit.Name", "EmitUnit.SelfType", "EmitUnit.Types",
        "EmitModule.OoTypes",   // the qualified names of the object types no TypeDecl states, which a ModuleType may name (kb/Work PB6912, PB6927)
        "EmitModule.TextRecords",   // the simple names of the record structs the data emitter declares as text, which a ModuleType may name (kb/Work PB6939)
    };

    /// <summary>The members that hold a type outside the rule, as <c>Type.Member</c>: a constant's value (typed by the checker), an optional parameter's default (the metadata's own value, matched against a constant) and the hatch's recording, which is the
    /// unconverted emitters' text by design and lives only on the three hatch nodes (a statement run, an expression, and a run of a class body's members, kb/Work PB6902).</summary>
    private static readonly HashSet<string> AllowedExceptions = new(StringComparer.Ordinal)
    {
        "Constant.Value", "ParameterDefault.Value", "UnconvertedStatements.Recording", "UnconvertedExpr.Recording", "UnconvertedMembers.Recording",
    };

    /// <summary>The types a member may hold anywhere although they are not of the tree: the COBOL statement a node lies in.</summary>
    private static readonly HashSet<Type> AllowedTypes = [typeof(StatementSpan)];

    private static readonly Regex PresentationName = new(@"CSharp|Style|Syntax|^Il[A-Z]|^Il$", RegexOptions.CultureInvariant);

    private static readonly Assembly Lowering = typeof(EmitNode).Assembly;

    private static bool IsTreeType(Type t) =>
        t == typeof(EmitNode) || t == typeof(EmitValue) || t.IsSubclassOf(typeof(EmitNode)) || t.IsSubclassOf(typeof(EmitValue)) || t == typeof(EmitModule) || t == typeof(EmitUnit);

    private static IEnumerable<Type> TreeTypes() => Lowering.GetTypes().Where(t => !t.IsNested && IsTreeType(t));

    /// <summary>The members a type stores: its instance fields, a record's backing field named by its property.</summary>
    private static IEnumerable<(string Name, Type Type)> StoredMembers(Type type) =>
        type.GetFields(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.DeclaredOnly)
            .Select(f => (f.Name.StartsWith('<') && f.Name.Contains(">k__BackingField", StringComparison.Ordinal) ? f.Name[1..f.Name.IndexOf('>', StringComparison.Ordinal)] : f.Name, f.FieldType));

    /// <summary>The type a member holds: the element of an <c>ImmutableArray</c> or an <c>IReadOnlyList</c>, the underlying type of a <c>Nullable</c>, else itself.</summary>
    private static Type Held(Type type)
    {
        if (type.IsGenericType && (type.GetGenericTypeDefinition() == typeof(ImmutableArray<>) || type.GetGenericTypeDefinition() == typeof(IReadOnlyList<>)))
            return Held(type.GetGenericArguments()[0]);
        return Nullable.GetUnderlyingType(type) ?? type;
    }

    private static bool IsScalar(Type t) => t.IsPrimitive || t.IsEnum || t == typeof(decimal) || t == typeof(Int128) || t == typeof(UInt128);

    internal static IEnumerable<string> ShapeOffences(IEnumerable<Type> types, ISet<string> allowedText, Func<Type, bool>? isTree = null)
    {
        isTree ??= IsTreeType;
        foreach (var type in types)
            foreach (var (name, memberType) in StoredMembers(type))
                foreach (var offence in Offences($"{type.Name}.{name}", Held(memberType), allowedText, isTree, []))
                    yield return offence;
    }

    private static IEnumerable<string> Offences(string where, Type held, ISet<string> allowedText, Func<Type, bool> isTree, HashSet<Type> open)
    {
        string? assembly = held.Assembly.GetName().Name;
        string ns = held.Namespace ?? "";
        if (assembly!.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal) || ns.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal)
            || ns.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal) || assembly.StartsWith("WiseOwl.Cobol.Backend", StringComparison.Ordinal))
        {
            yield return $"{where} is a {held.FullName}, a type of a back end or of Roslyn";
            yield break;
        }
        if (PresentationName.IsMatch(held.Name)) yield return $"{where} is a {held.Name}, whose name says presentation (C#, style, syntax or IL)";
        if (held == typeof(string))
        {
            if (!allowedText.Contains(where)) yield return $"{where} is a string outside the allowlist";
            yield break;
        }
        // The allowed exceptions are named by the member that holds them at the top of the walk (a node's own member), never deeper.
        if (open.Count == 0 && AllowedExceptions.Contains(where)) yield break;
        if (IsScalar(held) || isTree(held) || AllowedTypes.Contains(held)) yield break;
        if (held.IsValueType && !open.Contains(held))
        {
            open.Add(held);
            foreach (var (name, memberType) in StoredMembers(held))
                foreach (var offence in Offences($"{where}.{name}", Held(memberType), allowedText, isTree, open))
                    yield return offence;
            open.Remove(held);
            yield break;
        }
        if (held.IsValueType) yield break;     // a struct already being looked into (a recursive shape is reported where it first appears)
        yield return $"{where} is a {held.Name}, which is no type of the tree, primitive, enum or allowed exception: a printer would have to spell it";
    }

    [Fact]
    public void NoNodeMemberIsAPresentationTypeOrAFreeString()
    {
        var types = TreeTypes().ToList();
        Assert.True(types.Count > 80, $"the census found {types.Count} types of the tree");
        Assert.Contains(types, t => t == typeof(Call));
        Assert.Contains(types, t => t == typeof(EmitUnit));
        Assert.Empty(ShapeOffences(types, AllowedText));
    }

    /// <summary>Every allowlist entry names a stored member that exists, so the lists are never wider than the tree.</summary>
    [Fact]
    public void EveryAllowlistEntry_NamesAStoredMember()
    {
        var members = TreeTypes().SelectMany(t => StoredMembers(t).Select(m => $"{t.Name}.{m.Name}")).ToHashSet(StringComparer.Ordinal);
        var stale = AllowedText.Concat(AllowedExceptions).Where(e => !members.Contains(e)).ToList();
        Assert.True(stale.Count == 0, "allowlist entries that name no stored member: " + string.Join(", ", stale));
    }

    [Fact]
    public void EveryKindIsASealedRecord_AndEveryAbstractTypeIsAMarkedRoot()
    {
        var types = TreeTypes().Where(t => t != typeof(EmitModule) && t != typeof(EmitUnit)).ToList();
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

    /// <summary>A string hidden in a struct whose name says nothing (finding R1-5 a).</summary>
    private readonly record struct Spelling(string Text);

    private sealed record PlantedHiddenText(Spelling Hint);

    /// <summary>An object the walk cannot see into (finding R1-5 b's carrier, outside <c>Constant.Value</c>).</summary>
    private sealed record PlantedObject(object Payload);

    private sealed record PlantedClass(System.Text.StringBuilder Text);

    /// <summary>The hatch's recording held by a node that is not one of the two hatch nodes.</summary>
    private sealed record PlantedRecording(ImmutableArray<RecordedOperation> Recording);

    [Fact]
    public void TheRules_SeeACounterexample()
    {
        Type[] planted = [typeof(PlantedSyntax), typeof(PlantedFreeText), typeof(PlantedStyle), typeof(PlantedBackend), typeof(PlantedHiddenText), typeof(PlantedObject),
            typeof(PlantedClass), typeof(PlantedRecording)];
        bool IsPlantedTree(Type t) => IsTreeType(t) || t == typeof(CastStyle);
        var offences = ShapeOffences(planted, new HashSet<string>(), IsPlantedTree).ToList();
        Assert.Contains(offences, o => o.StartsWith("PlantedSyntax.Node", StringComparison.Ordinal) && o.Contains("Roslyn", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedFreeText.Spelling", StringComparison.Ordinal) && o.Contains("string outside the allowlist", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedStyle.Styles", StringComparison.Ordinal) && o.Contains("presentation", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedBackend.Backend", StringComparison.Ordinal) && o.Contains("back end", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedHiddenText.Hint.Text", StringComparison.Ordinal) && o.Contains("string outside the allowlist", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedObject.Payload", StringComparison.Ordinal) && o.Contains("no type of the tree", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedClass.Text", StringComparison.Ordinal) && o.Contains("no type of the tree", StringComparison.Ordinal));
        Assert.Contains(offences, o => o.StartsWith("PlantedRecording.Recording.Text", StringComparison.Ordinal) && o.Contains("string outside the allowlist", StringComparison.Ordinal));
        Assert.Empty(ShapeOffences([typeof(PlantedFreeText)], new HashSet<string> { "PlantedFreeText.Spelling" }));
        Assert.Empty(ShapeOffences([typeof(PlantedHiddenText)], new HashSet<string> { "PlantedHiddenText.Hint.Text" }));
    }
}
