// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using Assembly = System.Reflection.Assembly;
using AssemblyMetadataAttribute = System.Reflection.AssemblyMetadataAttribute;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>What the five rules of <see cref="NameTableOwnership"/> read from a compilation: which namespaces hold the
/// binder's symbol types, the one store's NAMESPACE (<see cref="Store"/>: every type of it is inside the store,
/// DESIGN-architecture-review section 8.3 (10), kb/Work PB6476), and the full names of the element's table
/// (<c>SymbolTable</c>, beside the top-level <c>Declarations</c> rule (4) reads), its name key (<c>CobolName</c>), the declaration answer
/// (<c>DeclarationFact</c>), the name-equality helper (<c>CobolNames</c>) and the binder types that carry no symbol
/// (<see cref="Opaque"/>: an entry's opaque number, a clause operand's written words, a data description entry's place in the
/// source). Every name must resolve in the compilation the rules read (<see cref="NameTableOwnership.UnresolvedNames"/>): a
/// name that no longer resolves would silently drop its check. The product's shape is <see cref="Product"/>; the planted
/// self-test names its own.</summary>
internal sealed record NameTableShape(
    IReadOnlyList<string> BinderNamespaces,
    string Store,
    string SymbolTable,
    string CobolName,
    string DeclarationFact,
    string CobolNames,
    IReadOnlyList<string> Opaque)
{
    /// <summary>The types only the store makes: the name key and the answer of each recording point (an element's
    /// <c>Identify</c> and the compilation group tier's <c>ObjectClassNames.Lookup</c>), so a symbol reached from a written name has
    /// come through one of them.</summary>
    public IReadOnlyList<string> MadeOnlyByTable { get; init; } = [CobolName];

    public static NameTableShape Product { get; } = new(
        ["WiseOwl.Cobol.Compiler.Binding", "WiseOwl.Cobol.Compiler.Oo"],
        "WiseOwl.Cobol.Compiler.Binding.NameTables",
        "WiseOwl.Cobol.Compiler.Binding.NameTables.SymbolTable",
        "WiseOwl.Cobol.Compiler.Binding.NameTables.CobolName",
        "WiseOwl.Cobol.Compiler.Binding.NameTables.DeclarationFact",
        "WiseOwl.Cobol.Runtime.CobolNames",
        ["WiseOwl.Cobol.Compiler.Binding.NameTables.SymbolId", "WiseOwl.Cobol.Compiler.Binding.Model.WrittenDataName", "WiseOwl.Cobol.Compiler.Binding.NameTables.DataEntryPlace",
            // a repository schema attribute's constructor (a CLR Type and its parameters), keyed by the attribute's CLR simple
            // name: it carries no symbol and its key is no COBOL name (kb/Work PB6295)
            "WiseOwl.Cobol.Compiler.Binding.Model.SchemaConstructor"])
    {
        MadeOnlyByTable = ["WiseOwl.Cobol.Compiler.Binding.NameTables.CobolName", "WiseOwl.Cobol.Compiler.Binding.NameTables.IdentifiedName`1",
            "WiseOwl.Cobol.Compiler.Binding.NameTables.ProcedureIdentification", "WiseOwl.Cobol.Compiler.Oo.OoNameResult"],
    };
}

/// <summary>One violation of a rule. <see cref="Key"/> is the line-independent identity the committed classifications
/// match (a member's signature for rule 3, a comparison site for rule 5); <see cref="Where"/> is the file and line for
/// the reader.</summary>
internal sealed record NameFinding(int Rule, string Key, string Where, string What)
{
    public override string ToString() => $"rule ({Rule}) {Where}: {What} [{Key}]";
}

/// <summary>
/// The five rules of <c>NameTableOwnershipDriftTests</c> (docs/rearchitecture/DESIGN-listing.md section 6.7.1), applied by
/// symbol through Roslyn's semantic model to a compilation of the compiler's own sources. Nothing here lists a table, a
/// lookup or a comparison: each rule is a property of a type or a call that the semantic model sees, so a new table, a new
/// lookup or a new name comparison anywhere is caught by what it IS.
/// <list type="number">
/// <item>No field or property outside the store's namespace is a dictionary or lookup keyed by <c>CobolName</c> or
/// <c>string</c> whose value holds a binder type (or an open type parameter).</item>
/// <item>No code outside the store's namespace uses a member that takes a <c>CobolName</c> and returns, or gives through an
/// <c>out</c> parameter, a binder type (an invocation, an indexer access or a method-group conversion, wherever the member is
/// declared), and no such member that is not private is declared outside it: the store's recording points are the only door
/// from a written name to its symbol, whatever accessibility C# lets a table's lookup have (DESIGN-architecture-review section
/// 8.3 (10), "the lookup half becomes a CALL-SITE rule"). Inside the namespace such a member is admitted. And the key half: no
/// <c>CobolName</c> is made outside it (<see cref="CobolNameCreations"/>) and no member that takes a <c>string</c> and gives a
/// <c>CobolName</c> (<c>NameKeys.Key</c>) is used there.</item>
/// <item>No non-private member takes a <c>string</c> and returns a binder type, unless the committed classification names
/// it with the reason its string is no COBOL name.</item>
/// <item>Every non-private member of <c>Declarations</c> answers a <c>DeclarationFact</c>, a <c>bool</c> or a
/// collection of <c>DeclarationFact</c>, and has no <c>out</c> parameter of another type.</item>
/// <item>No <c>CobolNames.Same</c> call, no <c>CobolNames.Comparer</c> use and no <c>==</c>, <c>!=</c> or
/// <c>string.Equals</c> of a binder symbol's name property (or a <c>CobolNames.Fold</c> / <c>UpperFold</c> result)
/// outside the store's namespace, and no call there of one of the store's static <c>bool</c> equalities over a <c>string</c> that makes
/// the comparison the caller's (<see cref="TableCallKind"/>), unless the committed classification names the site with a
/// non-resolution class.</item>
/// </list>
/// "Inside the store" is a symbol of a type declared in the store's namespace (<see cref="NameTableShape.Store"/>,
/// <c>WiseOwl.Cobol.Compiler.Binding.NameTables</c>), nested types included: C# has no namespace-private access, so the rules
/// enforce it by symbol (kb/Work PB6476 decision 3). Rule (3) asks about every member whose EFFECTIVE accessibility is not
/// private, the store's own included: its one lookup is <c>Identify</c>, which takes the parser's context, so a second lookup
/// by string on the table is as red as one outside it.
/// </summary>
internal static class NameTableOwnership
{
    /// <summary>The compiler's own sources, its lowering's and its C# back end's (<paramref name="sources"/>: each file's path relative to its
    /// project and its text, read by the caller), as one compilation, compiled by Roslyn against the framework's reference set and every assembly the compiler
    /// references (resolved through the ones this host has loaded), with the implicit usings the SDK adds and the compiler's
    /// own source generator (<paramref name="generatorDll"/>) run over them with the projects' additional files the generator reads
    /// (<paramref name="additionalTexts"/>: the Lowering project's <c>*.members.txt</c>, kb/Work PB6872), as the build runs it. The caller lists the
    /// files, so the test class names the tree it sweeps (the tests tree's walk guard, <c>TrackedTreeScopeDriftTests</c>,
    /// and the <c>Sweep</c> trait's rule, <c>scripts/spec/drift_rules.py</c>, both read it there).</summary>
    public static CSharpCompilation CompileCompiler(IEnumerable<(string Path, string Text)> sources, IEnumerable<(string Path, string Text)> additionalTexts,
        string generatorDll)
    {
        var options = new CSharpParseOptions(LanguageVersion.Preview);
        var trees = new List<SyntaxTree>
        {
            CSharpSyntaxTree.ParseText("""
                global using System;
                global using System.Collections.Generic;
                global using System.IO;
                global using System.Linq;
                global using System.Net.Http;
                global using System.Threading;
                global using System.Threading.Tasks;
                """, options, path: "GlobalUsings.g.cs"),
        };
        trees.AddRange(sources.Select(s => CSharpSyntaxTree.ParseText(s.Text, options, path: s.Path)));

        var compilation = CSharpCompilation.Create("WiseOwl.Cobol.Compiler", trees,
            FrameworkReferences().Concat(CompilerReferences()),
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, nullableContextOptions: NullableContextOptions.Enable,
                allowUnsafe: true));

        // The compiler's own source generator (the bound-tree visitors) runs as it does in the build, so the generated
        // members the sources call are bound too.
        ISourceGenerator[] own = [.. IncrementalGenerators(ScratchDirectory.LoadAssembly(generatorDll))];
        if (own.Length == 0)
            throw new InvalidOperationException($"{generatorDll} holds no incremental generator");
        CSharpGeneratorDriver.Create([.. own, RegexGenerator.Value], additionalTexts: [.. additionalTexts.Select(t => (AdditionalText)new ManifestText(t.Path, t.Text))], parseOptions: options)
            .RunGeneratorsAndUpdateCompilation(compilation, out Compilation generated, out _);
        return (CSharpCompilation)generated;
    }

    /// <summary>Every incremental generator <paramref name="assembly"/> declares, as a source generator a driver runs.</summary>
    private static IEnumerable<ISourceGenerator> IncrementalGenerators(Assembly assembly) =>
        assembly.GetTypes()
            .Where(t => !t.IsAbstract && typeof(IIncrementalGenerator).IsAssignableFrom(t))
            .Select(t => ((IIncrementalGenerator)Activator.CreateInstance(t)!).AsSourceGenerator());

    /// <summary>The framework's <c>[GeneratedRegex]</c> generator, the Microsoft.NETCore.App targeting pack's analyzer every
    /// build of the compiler runs (kb/Work PB6815: every regex of the product is one), so each such partial method has its
    /// implementation part here as in the build. This test assembly's build names its path in an
    /// <c>AssemblyMetadata("RegexSourceGenerator", path)</c> (WiseOwl.Cobol.Tests.Unit.csproj, target
    /// <c>_CobolRegexSourceGenerator</c>). The generator is taken by its type name, never by enumerating the assembly's types:
    /// the assembly also holds the regex code fixer, whose types need Microsoft.CodeAnalysis.Workspaces, which this host does
    /// not load. A missing path or type fails loudly.</summary>
    private static readonly Lazy<ISourceGenerator> RegexGenerator = new(() =>
    {
        string path = typeof(NameTableOwnership).Assembly.GetCustomAttributes(typeof(AssemblyMetadataAttribute), inherit: false)
            .Cast<AssemblyMetadataAttribute>().SingleOrDefault(a => a.Key == "RegexSourceGenerator")?.Value
            ?? throw new InvalidOperationException("the test assembly names no [GeneratedRegex] generator (WiseOwl.Cobol.Tests.Unit.csproj, "
                + "target _CobolRegexSourceGenerator)");
        Type generator = ScratchDirectory.LoadAssembly(path).GetType("System.Text.RegularExpressions.Generator.RegexGenerator", throwOnError: true)!;
        return ((IIncrementalGenerator)Activator.CreateInstance(generator)!).AsSourceGenerator();
    }, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>An additional file of a project, as the build hands it to a generator.</summary>
    private sealed class ManifestText(string path, string text) : AdditionalText
    {
        public override string Path { get; } = path;

        public override Microsoft.CodeAnalysis.Text.SourceText GetText(CancellationToken cancellationToken = default) =>
            Microsoft.CodeAnalysis.Text.SourceText.From(text);
    }

    /// <summary>The framework's reference set the compiler compiles against: the set the backend compiles a COBOL program
    /// against (<see cref="AssemblyPackager.ReferenceAssemblyPaths"/>).</summary>
    public static IEnumerable<MetadataReference> FrameworkReferences() =>
        AssemblyPackager.ReferenceAssemblyPaths.Order(StringComparer.Ordinal).Select(p => (MetadataReference)MetadataReference.CreateFromFile(p));

    /// <summary>Every assembly the compiler or its C# back end references, directly or through another, that is not the
    /// framework's and is not one of the three whose sources are compiled here: the product's own (front end, editions, listing,
    /// runtime), Roslyn (the back end's, kb/Work PB6832) and ANTLR, each as this host loaded it.</summary>
    private static IEnumerable<MetadataReference> CompilerReferences()
    {
        var seen = new HashSet<string>(StringComparer.Ordinal) { "WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp" };
        var pending = new Stack<System.Reflection.Assembly>([typeof(SymbolTable).Assembly, typeof(RoslynBackend).Assembly]);
        var found = new List<string>();
        while (pending.Count > 0)
        {
            foreach (var name in pending.Pop().GetReferencedAssemblies())
            {
                if (name.Name is null || IsFramework(name.Name) || !seen.Add(name.Name))
                    continue;
                var loaded = System.Reflection.Assembly.Load(name);
                found.Add(loaded.Location);
                pending.Push(loaded);
            }
        }
        return found.Order(StringComparer.Ordinal).Select(p => (MetadataReference)MetadataReference.CreateFromFile(p));

        static bool IsFramework(string name) =>
            name is "mscorlib" or "netstandard" or "Microsoft.CSharp" || name.StartsWith("System", StringComparison.Ordinal)
            || name.StartsWith("Microsoft.Win32", StringComparison.Ordinal) || name.StartsWith("Microsoft.VisualBasic", StringComparison.Ordinal);
    }

    /// <summary>Every rule's findings, in rule order and then source order.</summary>
    public static IReadOnlyList<NameFinding> Findings(Compilation compilation, NameTableShape shape)
    {
        var context = new Context(compilation, shape);
        return [.. Tables(context), .. Lookups(context), .. LookupCalls(context), .. CobolNameCreations(context), .. Declarations(context), .. Comparisons(context)];
    }

    private sealed class Context(Compilation compilation, NameTableShape shape)
    {
        public Compilation Compilation { get; } = compilation;
        public NameTableShape Shape { get; } = shape;
        public INamedTypeSymbol? SymbolTable { get; } = compilation.GetTypeByMetadataName(shape.SymbolTable);
        public INamedTypeSymbol? CobolName { get; } = compilation.GetTypeByMetadataName(shape.CobolName);
        public INamedTypeSymbol? DeclarationFact { get; } = compilation.GetTypeByMetadataName(shape.DeclarationFact);
        public INamedTypeSymbol? CobolNames { get; } = compilation.GetTypeByMetadataName(shape.CobolNames);
        public INamespaceSymbol? Store { get; } = NamespaceNamed(compilation, shape.Store);

        public IEnumerable<INamedTypeSymbol> SourceTypes()
        {
            var stack = new Stack<INamespaceOrTypeSymbol>();
            stack.Push(Compilation.Assembly.GlobalNamespace);
            var found = new List<INamedTypeSymbol>();
            while (stack.Count > 0)
            {
                foreach (ISymbol member in stack.Pop().GetMembers())
                {
                    if (member is INamespaceSymbol ns)
                        stack.Push(ns);
                    else if (member is INamedTypeSymbol type && type.Locations.Any(l => l.IsInSource))
                    {
                        found.Add(type);
                        stack.Push(type);
                    }
                }
            }
            return found.OrderBy(t => t.ToDisplayString(), StringComparer.Ordinal);
        }

        /// <summary>A type of the binder that can carry a symbol: declared in a binder namespace, and neither an enum
        /// (a value, never a symbol) nor the name key, the declaration fact or an opaque type of the shape.</summary>
        public bool IsBinderType(ITypeSymbol type) =>
            type is INamedTypeSymbol named && named.Locations.Any(l => l.IsInSource) && named.TypeKind != TypeKind.Enum
            && !SymbolEqualityComparer.Default.Equals(named, CobolName) && !SymbolEqualityComparer.Default.Equals(named, DeclarationFact)
            && !Shape.Opaque.Contains(named.WithNullableAnnotation(NullableAnnotation.None).ToDisplayString())
            && Shape.BinderNamespaces.Any(ns => NamespaceOf(named) == ns || NamespaceOf(named).StartsWith(ns + ".", StringComparison.Ordinal));

        /// <summary>The type is, or holds in a type argument, an array element or a tuple element, a binder type or an
        /// open type parameter.</summary>
        public bool HoldsBinderType(ITypeSymbol type, int depth = 0)
        {
            if (depth > 8)
                return false;
            return type switch
            {
                ITypeParameterSymbol => true,
                IArrayTypeSymbol array => HoldsBinderType(array.ElementType, depth + 1),
                INamedTypeSymbol named => IsBinderType(named)
                    || named.TypeArguments.Any(a => HoldsBinderType(a, depth + 1))
                    || (named.IsTupleType && named.TupleElements.Any(e => HoldsBinderType(e.Type, depth + 1))),
                _ => false,
            };
        }

        public bool IsNameKey(ITypeSymbol type) =>
            type.SpecialType == SpecialType.System_String || SymbolEqualityComparer.Default.Equals(type, CobolName);

        /// <summary>The symbol is, or is a member of, a type declared in the store's namespace (exactly that namespace: a
        /// namespace nested in it is another folder, DESIGN-architecture-review section 8.2 rule 1).</summary>
        public bool InsideStore(ISymbol? symbol) =>
            Store is not null && symbol is not null and not INamespaceSymbol
            && SymbolEqualityComparer.Default.Equals(symbol.ContainingNamespace, Store);

        /// <summary>The member takes a <c>CobolName</c> (not as an <c>out</c>) and returns, or gives through an <c>out</c>
        /// parameter, a binder type: a lookup by name.</summary>
        public bool IsNameLookup(ISymbol member)
        {
            (IReadOnlyList<IParameterSymbol> parameters, ITypeSymbol? returns) = Signature(member);
            return parameters.Any(p => p.RefKind != RefKind.Out && SymbolEqualityComparer.Default.Equals(p.Type, CobolName))
                && GivesSymbol(parameters, returns);
        }

        /// <summary>The member takes a <c>string</c> (not as an <c>out</c>) and returns a <c>CobolName</c> (or a nullable one):
        /// a maker of a name key from text, which only the store calls (rule (2)'s key half; <c>NameKeys.Key</c> is the one
        /// such member).</summary>
        public bool IsKeyMaker(ISymbol member)
        {
            (IReadOnlyList<IParameterSymbol> parameters, ITypeSymbol? returns) = Signature(member);
            ITypeSymbol? key = returns is INamedTypeSymbol { OriginalDefinition.SpecialType: SpecialType.System_Nullable_T } nullable
                ? nullable.TypeArguments[0] : returns;
            return CobolName is not null && SymbolEqualityComparer.Default.Equals(key, CobolName)
                && parameters.Any(p => p.RefKind != RefKind.Out && p.Type.SpecialType == SpecialType.System_String);
        }

        /// <summary>The answer, or an <c>out</c> parameter, holds a binder type.</summary>
        public bool GivesSymbol(IReadOnlyList<IParameterSymbol> parameters, ITypeSymbol? returns) =>
            (returns is not null && HoldsBinderType(returns)) || parameters.Any(p => p.RefKind == RefKind.Out && HoldsBinderType(p.Type));
    }

    /// <summary>The parameters and the answer of a method, operator, conversion or indexer (an extension method's as
    /// declared, its receiver included); none for any other member.</summary>
    private static (IReadOnlyList<IParameterSymbol> Parameters, ITypeSymbol? Returns) Signature(ISymbol member) => member switch
    {
        IMethodSymbol m when (m.ReducedFrom ?? m) is { MethodKind: MethodKind.Ordinary or MethodKind.UserDefinedOperator or MethodKind.Conversion } d
            => (d.Parameters, d.ReturnsVoid ? null : d.ReturnType),
        IPropertySymbol { IsIndexer: true } p => (p.Parameters, p.Type),
        _ => ([], null),
    };

    /// <summary>The namespace of the compilation named <paramref name="name"/> (dotted, from the global namespace), or null.</summary>
    private static INamespaceSymbol? NamespaceNamed(Compilation compilation, string name)
    {
        INamespaceSymbol? ns = compilation.GlobalNamespace;
        foreach (string segment in name.Split('.'))
            ns = ns?.GetNamespaceMembers().FirstOrDefault(n => n.Name == segment);
        return ns;
    }

    /// <summary>Every name of <paramref name="shape"/> that does not resolve in <paramref name="compilation"/>: the binder
    /// namespaces, the store's namespace, and each type name (the table, the name key, the declaration answer, the equality
    /// helper, each <see cref="NameTableShape.Opaque"/> and each <see cref="NameTableShape.MadeOnlyByTable"/> name). A rule that
    /// resolves a name drops it when it is missing (<see cref="CobolNameCreations"/> reads <c>MadeOnlyByTable</c> so), so a
    /// moved type would lose its check with nothing red; the drift test asserts this is empty (DESIGN-architecture-review
    /// section 8.3 (10) step 1, review finding 6 of kb/Work PB6476).</summary>
    public static IReadOnlyList<string> UnresolvedNames(Compilation compilation, NameTableShape shape)
    {
        string[] namespaces = [.. shape.BinderNamespaces, shape.Store];
        string[] types = [shape.SymbolTable, shape.CobolName, shape.DeclarationFact, shape.CobolNames, .. shape.Opaque, .. shape.MadeOnlyByTable];
        return [.. namespaces.Where(n => NamespaceNamed(compilation, n) is null).Select(n => $"namespace {n}"),
            .. types.Where(t => compilation.GetTypeByMetadataName(t) is null).Select(t => $"type {t}")];
    }

    private static string NamespaceOf(INamedTypeSymbol type) => type.ContainingNamespace?.ToDisplayString() ?? "";

    private static string Where(ISymbol symbol)
    {
        Location? at = symbol.Locations.FirstOrDefault(l => l.IsInSource);
        return at is null ? symbol.ToDisplayString() : Where(at);
    }

    private static string Where(Location at)
    {
        FileLinePositionSpan span = at.GetLineSpan();
        return $"{span.Path}:{span.StartLinePosition.Line + 1}";
    }

    private static bool IsEffectivelyPrivate(ISymbol symbol)
    {
        for (ISymbol? s = symbol; s is not null and not INamespaceSymbol; s = s.ContainingSymbol)
        {
            if (s.DeclaredAccessibility == Accessibility.Private)
                return true;
        }
        return false;
    }

    // ---- rule (1): no name table outside the store --------------------------------------------------------------------

    private static IEnumerable<NameFinding> Tables(Context c)
    {
        foreach (INamedTypeSymbol type in c.SourceTypes())
        {
            if (c.InsideStore(type))
                continue;
            foreach (ISymbol member in type.GetMembers())
            {
                if (member.IsImplicitlyDeclared)
                    continue;
                ITypeSymbol? memberType = member switch
                {
                    IFieldSymbol { AssociatedSymbol: null } f => f.Type,
                    IPropertySymbol p => p.Type,
                    _ => null,
                };
                if (memberType is not null && NameTableValue(c, memberType) is { } value)
                {
                    yield return new NameFinding(1, member.ToDisplayString(), Where(member),
                        $"{member.ToDisplayString()} is a table keyed by a name whose value holds {value.ToDisplayString()}: it belongs in the store's namespace ({c.Shape.Store})");
                }
            }
        }
    }

    /// <summary>The value type when <paramref name="type"/> is, or implements, a dictionary or lookup keyed by a name
    /// whose value holds a binder type; otherwise null.</summary>
    private static ITypeSymbol? NameTableValue(Context c, ITypeSymbol type)
    {
        IEnumerable<INamedTypeSymbol> shapes = type is INamedTypeSymbol self ? [self, .. type.AllInterfaces] : type.AllInterfaces;
        foreach (INamedTypeSymbol shape in shapes)
        {
            string name = shape.OriginalDefinition.ToDisplayString();
            if (name is "System.Collections.Generic.IReadOnlyDictionary<TKey, TValue>" or "System.Collections.Generic.IDictionary<TKey, TValue>"
                    or "System.Linq.ILookup<TKey, TElement>"
                && shape.TypeArguments.Length == 2 && c.IsNameKey(shape.TypeArguments[0]) && c.HoldsBinderType(shape.TypeArguments[1]))
            {
                return shape.TypeArguments[1];
            }
        }
        return null;
    }

    // ---- rules (2) and (3): no lookup by name but the store's -----------------------------------------------------

    private static IEnumerable<NameFinding> Lookups(Context c)
    {
        foreach (INamedTypeSymbol type in c.SourceTypes())
        {
            foreach (ISymbol member in type.GetMembers())
            {
                if (member.IsImplicitlyDeclared || IsEffectivelyPrivate(member))
                    continue;
                (IReadOnlyList<IParameterSymbol> parameters, ITypeSymbol? returns) = Signature(member);
                if (parameters.Count == 0 || !c.GivesSymbol(parameters, returns))
                    continue;
                string key = member.ToDisplayString(SymbolDisplayFormat.CSharpErrorMessageFormat);
                if (c.IsNameLookup(member))
                {
                    // A lookup by name is the store's: declared inside its namespace it is admitted, and the call-site half
                    // (LookupCalls) keeps every use of it inside too.
                    if (!c.InsideStore(member))
                    {
                        yield return new NameFinding(2, key, Where(member),
                            $"{key} takes a CobolName and gives a binder symbol: a lookup by name, which only the store ({c.Shape.Store}) declares");
                    }
                }
                else if (parameters.Any(p => p.RefKind != RefKind.Out && p.Type.SpecialType == SpecialType.System_String))
                {
                    yield return new NameFinding(3, key, Where(member),
                        $"{key} takes a string ({string.Join(", ", parameters.Where(p => p.Type.SpecialType == SpecialType.System_String).Select(p => p.Name))}) "
                        + "and gives a binder symbol: convert it to SymbolTable.Identify, or classify its string as no COBOL name");
                }
            }
        }
    }

    /// <summary>Rule (2)'s call-site half: outside the store's namespace, every use of a lookup by name
    /// (<see cref="Context.IsNameLookup"/>) as an invocation, an indexer access or a method-group conversion, wherever the
    /// member is declared. Outside code can hold a <c>CobolName</c> (<c>NameKeys.WordOf</c> answers one), so a declaration
    /// rule alone would let it call a table's <c>internal</c> lookup past the recording funnel, and the cross-reference listing
    /// would lose that reference with nothing red (kb/Work PB6476 decision 3). And the key half's call arm: every use there of a
    /// member that takes a <c>string</c> and gives a <c>CobolName</c> (<see cref="Context.IsKeyMaker"/>, KEY), so a name key is
    /// made from text only inside the store (kb/Work PB6291; a construction of one is <see cref="CobolNameCreations"/>'s).</summary>
    private static IEnumerable<NameFinding> LookupCalls(Context c)
    {
        if (c.CobolName is null)
            yield break;
        foreach (SyntaxTree tree in c.Compilation.SyntaxTrees)
        {
            SemanticModel model = c.Compilation.GetSemanticModel(tree);
            var seen = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (SyntaxNode node in tree.GetRoot().DescendantNodes())
            {
                // A method's use is its simple name (invoked or converted to a delegate), keyed by the member access that
                // holds it; an indexer's is the element access.
                SyntaxNode? use = node switch
                {
                    SimpleNameSyntax name when name.Parent is MemberAccessExpressionSyntax access && access.Name == name => access,
                    SimpleNameSyntax => node,
                    ElementAccessExpressionSyntax or ElementBindingExpressionSyntax => node,
                    _ => null,
                };
                if (use is null || model.GetSymbolInfo(node).Symbol is not { } member || member is not (IMethodSymbol or IPropertySymbol))
                    continue;
                string? kind = c.IsNameLookup(member) ? "CALL" : c.IsKeyMaker(member) ? "KEY" : null;
                if (kind is null)
                    continue;
                ISymbol? enclosing = Outermost(model.GetEnclosingSymbol(node.SpanStart));
                if (c.InsideStore(enclosing))
                    continue;
                string owner = enclosing is null ? "" : $"{enclosing.ContainingType?.ToDisplayString() ?? ""}.{enclosing.Name}";
                string baseKey = $"{kind} {tree.FilePath} {owner} {Normalize(use.ToString())}";
                int ordinal = seen[baseKey] = seen.GetValueOrDefault(baseKey) + 1;
                string key = ordinal == 1 ? baseKey : $"{baseKey} #{ordinal}";
                yield return new NameFinding(2, key, Where(node.GetLocation()), kind == "CALL"
                    ? $"a use of the lookup by name {member.ToDisplayString()} outside the store: a written name reaches its symbol only through a recording point"
                    : $"a use of {member.ToDisplayString()}, which makes a name key from a string, outside the store: only the store keys text (NameKeys.Key)");
            }
        }
    }

    /// <summary>A <c>CobolName</c> is made only by the store (section 6.7.1, "The name key is a type"), and so is each
    /// lookup's answer (<c>IdentifiedName</c>, <c>OoNameResult</c>): an object creation, an implicit <c>new(...)</c>, a
    /// <c>with</c> expression (a copy with members replaced is a new answer, step 6b OO lane review lead R2-1) anywhere else is a
    /// key or an answer made without the table, and so is a <c>default</c> of the name key (a key with no word). A <c>default</c>
    /// of an answer is the empty answer, which names no symbol (the "nothing identified" a caller returns), so it makes nothing.</summary>
    private static IEnumerable<NameFinding> CobolNameCreations(Context c)
    {
        if (c.CobolName is null)
        {
            yield return new NameFinding(2, c.Shape.CobolName, c.Shape.CobolName, $"the name key {c.Shape.CobolName} does not exist");
            yield break;
        }
        INamedTypeSymbol[] tableMade = [.. c.Shape.MadeOnlyByTable.Select(c.Compilation.GetTypeByMetadataName).OfType<INamedTypeSymbol>()];
        foreach (SyntaxTree tree in c.Compilation.SyntaxTrees)
        {
            SemanticModel model = c.Compilation.GetSemanticModel(tree);
            foreach (SyntaxNode node in tree.GetRoot().DescendantNodes().Where(n => n is BaseObjectCreationExpressionSyntax
                or WithExpressionSyntax or DefaultExpressionSyntax || n.IsKind(SyntaxKind.DefaultLiteralExpression)))
            {
                TypeInfo info = model.GetTypeInfo(node);
                bool isDefault = node is DefaultExpressionSyntax || node.IsKind(SyntaxKind.DefaultLiteralExpression);
                if ((info.Type ?? info.ConvertedType) is INamedTypeSymbol made && (!isDefault || SymbolEqualityComparer.Default.Equals(made, c.CobolName))
                    && tableMade.FirstOrDefault(t => IsOrDerives(made, t)) is { } kind
                    && !c.InsideStore(model.GetEnclosingSymbol(node.SpanStart)) && !InsideType(model, node, kind))
                {
                    yield return new NameFinding(2, Normalize(node.ToString()), Where(node.GetLocation()),
                        $"a {kind.Name} is made outside the store: only the store makes a name key or a lookup's answer");
                }
            }
        }
    }

    /// <summary><paramref name="made"/> is <paramref name="kind"/> (any construction of a generic answer, such as an
    /// <c>IdentifiedName&lt;T&gt;</c>), or derives from it (a case of a closed answer, such as <c>ProcedureIdentification</c>'s).</summary>
    private static bool IsOrDerives(INamedTypeSymbol made, INamedTypeSymbol kind)
    {
        for (INamedTypeSymbol? t = made; t is not null; t = t.BaseType)
        {
            if (SymbolEqualityComparer.Default.Equals(t.OriginalDefinition, kind))
                return true;
        }
        return false;
    }

    private static bool InsideType(SemanticModel model, SyntaxNode node, INamedTypeSymbol type)
    {
        for (INamedTypeSymbol? t = model.GetEnclosingSymbol(node.SpanStart)?.ContainingType; t is not null; t = t.ContainingType)
        {
            if (SymbolEqualityComparer.Default.Equals(t, type))
                return true;
        }
        return false;
    }

    // ---- rule (4): Declarations answers facts -----------------------------------------------------------------------

    private static IEnumerable<NameFinding> Declarations(Context c)
    {
        INamedTypeSymbol? declarations = c.Store?.GetTypeMembers("Declarations").FirstOrDefault();   // a top-level type of the store since kb/Work PB6485
        if (declarations is null || c.DeclarationFact is null)
        {
            yield return new NameFinding(4, c.Shape.Store + ".Declarations", c.Shape.Store,
                $"{c.Shape.Store}.Declarations or {c.Shape.DeclarationFact} does not exist: the data division's declaration questions have no fact-only home");
            yield break;
        }
        foreach (ISymbol member in declarations.GetMembers())
        {
            if (member.IsImplicitlyDeclared || IsEffectivelyPrivate(member) || member is IMethodSymbol { MethodKind: not MethodKind.Ordinary })
                continue;
            ITypeSymbol? answer = member switch
            {
                IMethodSymbol m => m.ReturnsVoid ? null : m.ReturnType,
                IPropertySymbol p => p.Type,
                IFieldSymbol f => f.Type,
                _ => null,
            };
            IEnumerable<IParameterSymbol> outs = member is IMethodSymbol method ? method.Parameters.Where(p => p.RefKind == RefKind.Out) : [];
            string key = member.ToDisplayString(SymbolDisplayFormat.CSharpErrorMessageFormat);
            if (answer is null || !IsFactAnswer(c, answer))
            {
                yield return new NameFinding(4, key, Where(member),
                    $"{key} answers {answer?.ToDisplayString() ?? "nothing"}: a declaration question answers only DeclarationFact, bool or a collection of DeclarationFact");
            }
            foreach (IParameterSymbol p in outs.Where(p => !IsFactAnswer(c, p.Type)))
                yield return new NameFinding(4, key, Where(member), $"{key} gives {p.Type.ToDisplayString()} through out {p.Name}");
        }
    }

    private static bool IsFactAnswer(Context c, ITypeSymbol type) =>
        type.SpecialType == SpecialType.System_Boolean
        || SymbolEqualityComparer.Default.Equals(type, c.DeclarationFact)
        || (type is INamedTypeSymbol { OriginalDefinition.SpecialType: SpecialType.System_Nullable_T } nullable
            && SymbolEqualityComparer.Default.Equals(nullable.TypeArguments[0], c.DeclarationFact))
        || type.AllInterfaces.Concat(type is INamedTypeSymbol n ? [n] : []).Any(i =>
            i.OriginalDefinition.SpecialType == SpecialType.System_Collections_Generic_IEnumerable_T
            && SymbolEqualityComparer.Default.Equals(i.TypeArguments[0], c.DeclarationFact));

    // ---- rule (5): name equality is the table's ---------------------------------------------------------------------

    private static IEnumerable<NameFinding> Comparisons(Context c)
    {
        if (c.CobolNames is null)
            yield break;
        foreach (SyntaxTree tree in c.Compilation.SyntaxTrees)
        {
            SemanticModel model = c.Compilation.GetSemanticModel(tree);
            var seen = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (SyntaxNode node in tree.GetRoot().DescendantNodes())
            {
                string? kind = ComparisonKind(c, model, node);
                if (kind is null)
                    continue;
                ISymbol? enclosing = Outermost(model.GetEnclosingSymbol(node.SpanStart));
                // The name key's own equality is the one definition of name equality the table's keys use.
                if (c.InsideStore(enclosing) || SymbolEqualityComparer.Default.Equals(enclosing?.ContainingType, c.CobolName))
                    continue;
                string owner = enclosing is null ? "" : $"{enclosing.ContainingType?.ToDisplayString() ?? ""}.{enclosing.Name}";
                string baseKey = $"{kind} {tree.FilePath} {owner} {Normalize(node.ToString())}";
                int ordinal = seen[baseKey] = seen.GetValueOrDefault(baseKey) + 1;
                string key = ordinal == 1 ? baseKey : $"{baseKey} #{ordinal}";
                yield return new NameFinding(5, key, Where(node.GetLocation()),
                    $"{kind}: a comparison of COBOL names outside the store (move it into Identify or Declarations, or classify it)");
            }
        }
    }

    /// <summary>SAME for a <c>CobolNames.Same</c> call, CMP for a use of <c>CobolNames.Comparer</c>, NAMEEQ for an
    /// equality of a name operand; null for anything else.</summary>
    private static string? ComparisonKind(Context c, SemanticModel model, SyntaxNode node)
    {
        switch (node)
        {
            case InvocationExpressionSyntax call when model.GetSymbolInfo(call).Symbol is IMethodSymbol m:
                if (IsCobolNamesMember(c, m, "Same"))
                    return "SAME";
                if (m.Name == "Equals" && m.ContainingType.SpecialType == SpecialType.System_String)
                {
                    IEnumerable<ExpressionSyntax> operands = call.ArgumentList.Arguments.Select(a => a.Expression);
                    if (!m.IsStatic && call.Expression is MemberAccessExpressionSyntax access)
                        operands = operands.Prepend(access.Expression);
                    if (operands.Any(o => IsNameOperand(c, model, o)))
                        return "NAMEEQ";
                }
                return c.InsideStore(m) ? TableCallKind(c, model, call, m) : null;
            case IdentifierNameSyntax id when id.Identifier.ValueText == "Comparer"
                    && model.GetSymbolInfo(id).Symbol is IPropertySymbol p && IsCobolNamesMember(c, p, "Comparer"):
                return "CMP";
            case BinaryExpressionSyntax binary when binary.Kind() is SyntaxKind.EqualsExpression or SyntaxKind.NotEqualsExpression:
                return IsNameOperand(c, model, binary.Left) || IsNameOperand(c, model, binary.Right) ? "NAMEEQ" : null;
            default:
                return null;
        }
    }

    /// <summary>A call, from outside the store (the caller skips the store's own), of one of the store's FREE-STANDING name
    /// equalities, a static member that answers <c>bool</c> and takes a <c>string</c>, used so that the comparison is the caller's:
    /// TABLEARG when a binder symbol's name property (<see cref="IsNameOperand"/>) is passed for a <c>string</c> parameter (the
    /// equality then compares two names the caller chose, as <c>CobolNames.Same</c> would); TABLESEARCH when a lambda's parameter or a
    /// <c>foreach</c> variable is passed for a binder-typed parameter (a per-symbol name equality applied to each symbol of a
    /// collection is a lookup without a table). Neither: null. An instance member is the table's own question over its own state
    /// (a declaration, a keyed lookup), never a bare equality, so it is neither. (kb/Work PB5932, listing step 6b-r5 review round 1,
    /// lead R1-2.)</summary>
    private static string? TableCallKind(Context c, SemanticModel model, InvocationExpressionSyntax call, IMethodSymbol m)
    {
        if (!m.IsStatic || m.ReturnType.SpecialType != SpecialType.System_Boolean
            || !m.Parameters.Any(p => p.Type.SpecialType == SpecialType.System_String))
            return null;
        bool search = false;
        for (int i = 0; i < call.ArgumentList.Arguments.Count; i++)
        {
            ArgumentSyntax argument = call.ArgumentList.Arguments[i];
            IParameterSymbol? parameter = argument.NameColon is { } named
                ? m.Parameters.FirstOrDefault(p => p.Name == named.Name.Identifier.ValueText)
                : i < m.Parameters.Length ? m.Parameters[i] : null;
            if (parameter is null)
                continue;
            if (parameter.Type.SpecialType == SpecialType.System_String && IsNameOperand(c, model, argument.Expression))
                return "TABLEARG";
            if (c.IsBinderType(parameter.Type) && IsEachElement(model, argument.Expression))
                search = true;
        }
        return search ? "TABLESEARCH" : null;
    }

    /// <summary>The expression names a lambda's parameter or a <c>foreach</c> iteration variable: one element of a collection.</summary>
    private static bool IsEachElement(SemanticModel model, ExpressionSyntax expression)
    {
        ExpressionSyntax e = expression is PostfixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.SuppressNullableWarningExpression } bang
            ? bang.Operand : expression;
        return model.GetSymbolInfo(e).Symbol switch
        {
            IParameterSymbol { ContainingSymbol: IMethodSymbol { MethodKind: MethodKind.AnonymousFunction or MethodKind.LambdaMethod } } => true,
            ILocalSymbol local => local.DeclaringSyntaxReferences.Any(r => r.GetSyntax() is ForEachStatementSyntax),
            _ => false,
        };
    }

    private static bool IsCobolNamesMember(Context c, ISymbol member, string name) =>
        member.Name == name && SymbolEqualityComparer.Default.Equals(member.ContainingType?.OriginalDefinition, c.CobolNames);

    /// <summary>A binder symbol's <c>string</c> name property or field (<c>Name</c>, or a name ending in <c>Name</c>), or
    /// a <c>CobolNames.Fold</c> / <c>UpperFold</c> result.</summary>
    private static bool IsNameOperand(Context c, SemanticModel model, ExpressionSyntax expression)
    {
        ExpressionSyntax e = expression is PostfixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.SuppressNullableWarningExpression } bang
            ? bang.Operand : expression;
        ISymbol? symbol = model.GetSymbolInfo(e).Symbol;
        if (symbol is IPropertySymbol or IFieldSymbol)
        {
            ITypeSymbol type = symbol is IPropertySymbol p ? p.Type : ((IFieldSymbol)symbol).Type;
            return type.SpecialType == SpecialType.System_String && symbol.Name.EndsWith("Name", StringComparison.Ordinal)
                && symbol.ContainingType is { } owner && c.IsBinderType(owner);
        }
        return symbol is IMethodSymbol m
            && ((IsCobolNamesMember(c, m, "Fold") && m.ReturnType.SpecialType == SpecialType.System_String) || IsCobolNamesMember(c, m, "UpperFold"));
    }

    private static ISymbol? Outermost(ISymbol? symbol)
    {
        while (symbol is IMethodSymbol { MethodKind: MethodKind.AnonymousFunction or MethodKind.LocalFunction or MethodKind.LambdaMethod })
            symbol = symbol.ContainingSymbol;
        return symbol is IMethodSymbol { AssociatedSymbol: { } property } ? property : symbol;
    }

    internal static string Normalize(string text) => Regex.Replace(text, @"\s+", " ").Trim();
}
