// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Text;

namespace WiseOwl.Cobol.Compiler.SourceGen;

/// <summary>
/// Emits <c>RuntimeMembers</c>, THE CATALOGUE of every runtime and base-library member a lowered CIL module may name
/// (kb/Work PB6850, plan W1-9), from compiled symbols and never from text:
/// <list type="bullet">
/// <item>every public member (and type) of <c>WiseOwl.Cobol.Runtime</c> marked <c>[GeneratedCodeCallable]</c>, read from the
/// referenced assembly's symbols (a property's mark covers its accessors);</item>
/// <item>every member and type the additional file <c>*.members.txt</c> names, one canonical signature a line (a line is a
/// <see cref="CatalogSignature"/> text; a <c>type </c> prefix names a type), each resolved against the compilation's references,
/// so a line naming a member no reference defines is a build error, never a lowering that fails when it runs.</item>
/// </list>
/// It writes into the compilation that declares <c>WiseOwl.Cobol.Backend.Cil.Catalog.MemberEntry</c> (and no other). Each entry
/// is the member's canonical signature plus its parameter names and defaults; <c>ReferenceImporter</c> reads the signature.
/// </summary>
[Generator(LanguageNames.CSharp)]
public sealed class RuntimeMembersGenerator : IIncrementalGenerator
{
    private const string CatalogueNamespace = "WiseOwl.Cobol.Backend.Cil.Catalog";
    private const string TreeNamespace = "WiseOwl.Cobol.Lowering.Tree";
    private const string RuntimeAssembly = "WiseOwl.Cobol.Runtime";
    private const string MarkName = "WiseOwl.Cobol.Runtime.GeneratedCodeCallableAttribute";
    private const string ManifestSuffix = ".members.txt";

    /// <inheritdoc />
    public void Initialize(IncrementalGeneratorInitializationContext context)
    {
        IncrementalValueProvider<ManifestSet> manifests = context.AdditionalTextsProvider
            .Where(t => t.Path.EndsWith(ManifestSuffix, StringComparison.OrdinalIgnoreCase))   // not a COBOL word: a file-name suffix
            .Select((t, ct) => new ManifestFile(t.Path, t.GetText(ct)?.ToString() ?? ""))
            .Collect()
            .Select((files, _) => new ManifestSet(files));
        context.RegisterSourceOutput(context.CompilationProvider.Combine(manifests), (output, input) =>
        {
            if (Generate(input.Left, input.Right.Files) is { } source)
                output.AddSource(input.Left.Assembly.GetTypeByMetadataName(TreeNamespace + ".MethodRef") is not null ? "RuntimeRefs.g.cs" : "RuntimeMembers.g.cs", SourceText.From(source, Encoding.UTF8));
        });
    }

    private sealed class ManifestFile(string path, string text)
    {
        public string Path { get; } = path;

        public string Text { get; } = text;

        public override bool Equals(object? obj) => obj is ManifestFile other && Path == other.Path && Text == other.Text;

        public override int GetHashCode() => Path.GetHashCode() * 31 + Text.GetHashCode();
    }

    private sealed class ManifestSet(IReadOnlyList<ManifestFile> files)
    {
        public IReadOnlyList<ManifestFile> Files { get; } = files;

        public override bool Equals(object? obj) =>
            obj is ManifestSet other && Files.Count == other.Files.Count && Files.Zip(other.Files, (a, b) => a.Equals(b)).All(x => x);

        public override int GetHashCode() => Files.Aggregate(17, (h, f) => h * 31 + f.GetHashCode());
    }

    /// <summary>One catalogue member: its canonical signature and the parameters' names and defaults.</summary>
    internal sealed class Member(string signature, IMethodSymbol? method, IFieldSymbol? field, INamedTypeSymbol declaring)
    {
        public string Signature { get; } = signature;

        public IMethodSymbol? Method { get; } = method;

        public IFieldSymbol? Field { get; } = field;

        public INamedTypeSymbol Declaring { get; } = declaring;
    }

    private static string? Generate(Compilation compilation, IReadOnlyList<ManifestFile> manifests)
    {
        // each target declares its own marker type: the CIL catalogue's entry type, or the emit tree's MethodRef (a compilation that merely references them gets nothing)
        bool catalogue = compilation.Assembly.GetTypeByMetadataName(CatalogueNamespace + ".MemberEntry") is not null;
        bool treeRefs = compilation.Assembly.GetTypeByMetadataName(TreeNamespace + ".MethodRef") is not null;
        if (!catalogue && !treeRefs) return null;
        IAssemblySymbol? runtime = compilation.SourceModule.ReferencedAssemblySymbols.FirstOrDefault(a => a.Name == RuntimeAssembly);
        INamedTypeSymbol? mark = compilation.GetTypeByMetadataName(MarkName);
        if (runtime is null || mark is null) return null;

        var members = new SortedDictionary<string, Member>(StringComparer.Ordinal);
        var types = new SortedDictionary<string, INamedTypeSymbol>(StringComparer.Ordinal);
        var interfaceBases = new SortedDictionary<string, string[]>(StringComparer.Ordinal);
        var errors = new List<string>();
        var skipped = new List<string>();

        void AddType(INamedTypeSymbol type) => types[CatalogSignature.Definition(type)] = type.OriginalDefinition;
        void AddMethod(IMethodSymbol method)
        {
            string signature;
            try { signature = CatalogSignature.Method(method); }
            catch (CatalogSignature.UnsupportedShapeException why) { skipped.Add($"{method}: {why.Message}"); return; }
            members[signature] = new(signature, method.OriginalDefinition, null, method.ContainingType);
            AddType(method.ContainingType);
        }
        void AddField(IFieldSymbol field)
        {
            string signature;
            try { signature = CatalogSignature.Field(field); }
            catch (CatalogSignature.UnsupportedShapeException why) { skipped.Add($"{field}: {why.Message}"); return; }
            members[signature] = new(signature, null, field.OriginalDefinition, field.ContainingType);
            AddType(field.ContainingType);
        }

        // ⛔ AN INTERFACE A GENERATED CLASS IMPLEMENTS NAMES EVERY ONE OF ITS SLOTS (ECMA-334 clause 18.6.5, interface mapping; ECMA-335 II.12.2): a member the generated
        // code never calls (a default-implemented ICobolProgram.DescribeExternals, the inherited INonfatalSelector.NonfatalDispatch) is still a slot its implementation
        // must take, so a marked interface catalogues every public instance member of itself and of each interface it inherits, and states those base interfaces.
        void AddInterfaceSlots(INamedTypeSymbol face)
        {
            foreach (INamedTypeSymbol inherited in face.AllInterfaces.Prepend(face))
            {
                if (inherited.IsGenericType || inherited.DeclaredAccessibility != Accessibility.Public || !ChainIsPublic(inherited))
                {
                    errors.Add($"{face} is marked [GeneratedCodeCallable] and inherits {inherited}, which is generic or not public: a generated class cannot implement it");
                    continue;
                }
                AddType(inherited);
                interfaceBases[CatalogSignature.Definition(inherited)] = [.. inherited.AllInterfaces.Select(b => CatalogSignature.Definition(b))];
                foreach (ISymbol slot in inherited.GetMembers())
                {
                    if (slot.IsStatic || slot.DeclaredAccessibility != Accessibility.Public) continue;
                    if (slot is IMethodSymbol { MethodKind: MethodKind.Ordinary } method) AddMethod(method);
                    else if (slot is IPropertySymbol property)
                    {
                        if (property.GetMethod is { DeclaredAccessibility: Accessibility.Public } getter) AddMethod(getter);
                        if (property.SetMethod is { DeclaredAccessibility: Accessibility.Public } setter) AddMethod(setter);
                    }
                }
            }
        }

        foreach (INamedTypeSymbol type in AllTypes(runtime.GlobalNamespace))
        {
            if (IsMarked(type, mark))
            {
                if (type.DeclaredAccessibility != Accessibility.Public) errors.Add($"{type} is marked [GeneratedCodeCallable] but is not public");
                else if (type.TypeKind == TypeKind.Interface) AddInterfaceSlots(type);
                else
                {
                    AddType(type);
                    // a `with` expression over a marked record class calls its compiler-written copy method, which no attribute can mark (the CIL writers name it)
                    if (type is { IsRecord: true, IsReferenceType: true, IsAbstract: false })
                        foreach (IMethodSymbol copy in type.GetMembers("<Clone>$").OfType<IMethodSymbol>()) AddMethod(copy);
                }
            }
            foreach (ISymbol member in type.GetMembers())
            {
                if (member is IMethodSymbol { AssociatedSymbol: not null } || !IsMarked(member, mark)) continue;   // an accessor is its property's
                if (member.DeclaredAccessibility is not (Accessibility.Public or Accessibility.Protected or Accessibility.ProtectedOrInternal) || !ChainIsPublic(type))   // a protected (or protected internal) member is called or overridden by the generated subclass
                {
                    errors.Add($"{member.ToDisplayString()} is marked [GeneratedCodeCallable] but is neither public nor protected");
                    continue;
                }
                switch (member)
                {
                    case IMethodSymbol method: AddMethod(method); break;
                    case IFieldSymbol field: AddField(field); break;
                    case IPropertySymbol property:
                        // an accessor as accessible as its marked property: a protected (or protected internal) virtual property is one a generated subclass overrides
                        if (property.GetMethod is { DeclaredAccessibility: Accessibility.Public or Accessibility.Protected or Accessibility.ProtectedOrInternal } getter) AddMethod(getter);
                        if (property.SetMethod is { DeclaredAccessibility: Accessibility.Public or Accessibility.Protected or Accessibility.ProtectedOrInternal } setter) AddMethod(setter);
                        break;
                    case INamedTypeSymbol: break;
                    default: errors.Add($"{member.ToDisplayString()} is marked [GeneratedCodeCallable]; a {member.Kind} has no catalogue entry"); break;
                }
            }
        }

        foreach (ManifestFile file in manifests.OrderBy(f => f.Path, StringComparer.Ordinal))
            ReadManifest(compilation, file, members, types, errors);

        return catalogue ? Render(members, types, interfaceBases, errors, skipped) : RuntimeRefsRenderer.Render(members, types, errors, skipped);
    }

    private static bool IsMarked(ISymbol symbol, INamedTypeSymbol mark) =>
        symbol.GetAttributes().Any(a => SymbolEqualityComparer.Default.Equals(a.AttributeClass, mark));

    private static bool ChainIsPublic(INamedTypeSymbol type)
    {
        for (INamedTypeSymbol? t = type; t is not null; t = t.ContainingType)
            if (t.DeclaredAccessibility != Accessibility.Public) return false;
        return true;
    }

    private static IEnumerable<INamedTypeSymbol> AllTypes(INamespaceSymbol ns)
    {
        foreach (INamedTypeSymbol type in ns.GetTypeMembers())
            foreach (INamedTypeSymbol t in WithNested(type)) yield return t;
        foreach (INamespaceSymbol child in ns.GetNamespaceMembers())
            foreach (INamedTypeSymbol t in AllTypes(child)) yield return t;
    }

    private static IEnumerable<INamedTypeSymbol> WithNested(INamedTypeSymbol type)
    {
        yield return type;
        foreach (INamedTypeSymbol nested in type.GetTypeMembers())
            foreach (INamedTypeSymbol t in WithNested(nested)) yield return t;
    }

    // ── the BCL manifest ─────────────────────────────────────────────────────────────────────────────────────────────

    private static readonly HashSet<string> ObjectMemberNames = new(StringComparer.Ordinal)
        { "Equals", "GetHashCode", "ToString", "GetType", "MemberwiseClone", "Finalize", "ReferenceEquals" };

    private static void ReadManifest(Compilation compilation, ManifestFile file, SortedDictionary<string, Member> members,
        SortedDictionary<string, INamedTypeSymbol> types, List<string> errors)
    {
        string[] lines = file.Text.Split('\n');
        for (int n = 0; n < lines.Length; n++)
        {
            string line = lines[n].Trim();
            if (line.Length == 0 || line[0] == '#') continue;
            string where = $"{System.IO.Path.GetFileName(file.Path)}({n + 1})";
            bool typeLine = line.StartsWith("type ", StringComparison.Ordinal);
            string key = typeLine ? line.Substring(5).Trim() : line;
            INamedTypeSymbol? declaring = ResolveDeclaring(compilation, typeLine ? key : DeclaringPart(key));
            if (declaring is null) { errors.Add($"{where}: no referenced assembly defines the type of '{line}'"); continue; }
            if (typeLine)
            {
                if (CatalogSignature.Definition(declaring) != StripArguments(key)) { errors.Add($"{where}: '{key}' is not the canonical text of {declaring} ('{CatalogSignature.Definition(declaring)}')"); continue; }
                types[CatalogSignature.Definition(declaring)] = declaring.OriginalDefinition;
                continue;
            }
            // the member whose canonical text the line is: matched on the facts a reference states, then held to the one spelling
            string wanted = CatalogSignature.Normalize(key);
            Member? match = null;
            foreach (ISymbol symbol in declaring.GetMembers())
            {
                match = symbol switch
                {
                    IMethodSymbol method when method.MethodKind is not (MethodKind.StaticConstructor or MethodKind.Destructor)
                        && CatalogSignature.TryMethod(method) is { } methodText && CatalogSignature.Normalize(methodText) == wanted
                        => new(methodText, method.OriginalDefinition, null, declaring.OriginalDefinition),
                    IFieldSymbol field when CatalogSignature.TryField(field) is { } fieldText && CatalogSignature.Normalize(fieldText) == wanted
                        => new(fieldText, null, field.OriginalDefinition, declaring.OriginalDefinition),
                    _ => null,
                };
                if (match is not null) break;
            }
            if (match is null) errors.Add($"{where}: {declaring} has no member whose canonical text is '{key}'");
            else if (match.Signature != key) errors.Add($"{where}: '{key}' is not the canonical text of {declaring}'s member; write it '{match.Signature}' (one spelling a member)");
            else
            {
                members[match.Signature] = match;
                types[CatalogSignature.Definition(declaring)] = declaring.OriginalDefinition;
            }
        }
    }

    /// <summary>The declaring-type part of a member's canonical text: after <c>static </c>, <c>instance </c> or <c>field ... </c>, up to <c>::</c>.</summary>
    private static string DeclaringPart(string key)
    {
        int colons = key.IndexOf("::", StringComparison.Ordinal);
        string head = colons < 0 ? key : key.Substring(0, colons);
        int space = head.LastIndexOf(' ');
        return space < 0 ? head : head.Substring(space + 1);
    }

    private static string StripArguments(string text)
    {
        int open = text.IndexOf('<');
        return open < 0 ? text : text.Substring(0, open);
    }

    /// <summary>The type a canonical definition text (<c>~[asm]Ns.Outer`1+Inner</c>) names, found in the references.</summary>
    private static INamedTypeSymbol? ResolveDeclaring(Compilation compilation, string text)
    {
        string t = text.TrimStart('~');
        int close = t.IndexOf(']');
        if (!t.StartsWith("[", StringComparison.Ordinal) || close < 0) return null;
        string assembly = t.Substring(1, close - 1), metadataName = t.Substring(close + 1).Replace("~", "");
        foreach (IAssemblySymbol candidate in compilation.SourceModule.ReferencedAssemblySymbols)
            if (candidate.Name == assembly && candidate.GetTypeByMetadataName(metadataName) is { } found) return found;
        return null;
    }

    // ── the emitted source ───────────────────────────────────────────────────────────────────────────────────────────

    private static string Render(SortedDictionary<string, Member> members, SortedDictionary<string, INamedTypeSymbol> types, SortedDictionary<string, string[]> interfaceBases,
        List<string> errors, List<string> skipped)
    {
        var text = new StringBuilder();
        text.Append("namespace ").Append(CatalogueNamespace).Append(";\n\n");
        text.Append("/// <summary>THE CATALOGUE of the runtime and base-library members a lowered module names (kb/Work PB6850), generated from the runtime's [GeneratedCodeCallable] members and the *.members.txt manifest.</summary>\n");
        text.Append("[global::System.CodeDom.Compiler.GeneratedCode(\"" + typeof(RuntimeMembersGenerator).FullName + "\", \"1.0\")]\n");
        text.Append("internal static class RuntimeMembers\n{\n");

        // container names: the simple name, qualified by the namespace when two types share it
        var containerOf = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (IGrouping<string, KeyValuePair<string, INamedTypeSymbol>> group in types.GroupBy(t => Identifier(TypeName(t.Value))))
            foreach (KeyValuePair<string, INamedTypeSymbol> t in group)
                containerOf[t.Key] = group.Count() == 1 ? group.Key : Identifier(t.Value.ContainingNamespace.ToDisplayString() + "_" + TypeName(t.Value));

        text.Append("    /// <summary>The types a lowering names.</summary>\n    public static class Types\n    {\n");
        foreach (KeyValuePair<string, INamedTypeSymbol> t in types)
            text.Append("        public static TypeEntry ").Append(containerOf[t.Key]).Append(" => new(").Append(Literal(t.Key)).Append(");\n");
        text.Append("    }\n");

        var all = new List<string>();
        foreach (IGrouping<string, KeyValuePair<string, Member>> byType in members.GroupBy(m => CatalogSignature.Definition(m.Value.Declaring)))
        {
            string container = containerOf[byType.Key];
            text.Append("\n    public static class ").Append(container).Append("\n    {\n");
            foreach ((KeyValuePair<string, Member> entry, string name) in Names([.. byType], errors))
            {
                text.Append("        public static MemberEntry ").Append(name).Append(" => new(").Append(Literal(entry.Key)).Append(", [")
                    .Append(Parameters(entry.Value)).Append("]);\n");
                all.Add(container + "." + name);
            }
            text.Append("    }\n");
        }

        text.Append("\n    /// <summary>Every member entry, in canonical-text order.</summary>\n    public static global::System.Collections.Generic.IEnumerable<MemberEntry> AllMembers\n    {\n        get\n        {\n");
        foreach (string entry in all) text.Append("            yield return ").Append(entry).Append(";\n");
        text.Append("            yield break;\n        }\n    }\n");
        text.Append("\n    /// <summary>Every type entry, in canonical-text order.</summary>\n    public static global::System.Collections.Generic.IEnumerable<TypeEntry> AllTypes\n    {\n        get\n        {\n");
        foreach (string container in types.Keys.Select(k => containerOf[k])) text.Append("            yield return Types.").Append(container).Append(";\n");
        text.Append("            yield break;\n        }\n    }\n");
        text.Append("\n    /// <summary>Each catalogued interface a generated class implements, with every interface it inherits (ECMA-335 II.12.2), in canonical-text order.</summary>\n")
            .Append("    public static global::System.Collections.Generic.IEnumerable<(TypeEntry Interface, TypeEntry Base)> InterfaceBases\n    {\n        get\n        {\n");
        foreach (KeyValuePair<string, string[]> face in interfaceBases)
            foreach (string inherited in face.Value.OrderBy(b => b, StringComparer.Ordinal))
                text.Append("            yield return (Types.").Append(containerOf[face.Key]).Append(", Types.").Append(containerOf[inherited]).Append(");\n");
        text.Append("            yield break;\n        }\n    }\n}\n");

        var header = new StringBuilder();
        header.Append("// <auto-generated/>\n#nullable enable\n");
        foreach (string error in errors) header.Append("#error RuntimeMembers: ").Append(error.Replace("\r", " ").Replace("\n", " ")).Append('\n');
        foreach (string note in skipped.OrderBy(n => n, StringComparer.Ordinal))
            header.Append("// no entry (the seam states no such shape): ").Append(note.Replace("\r", " ").Replace("\n", " ")).Append('\n');
        return header.Append(text).ToString();
    }

    /// <summary>
    /// ⛔ THE NAME OF EACH MEMBER ENTRY OF ONE TYPE IS A FUNCTION OF ITS OWN SIGNATURE, NEVER OF THE ORDER OF ITS OVERLOADS (kb/Work PB6850). A lowering names an entry by its property, so a name that moved to another member would bind the wrong
    /// member and still compile. An overloaded member's name adds its parameter types' simple names (and its return type's, for
    /// overloads that share their parameters); when two entries still meet on a name, every one of them takes its parameter and
    /// return types' namespace-qualified names instead; a name that still meets another is a build error, never a number.
    /// Adding an overload can therefore only take a name away (the old name stops compiling), never move one to another member.
    /// <c>RuntimeMemberNamesDriftTests</c> pins every name the catalogue holds.
    /// </summary>
    internal static List<(KeyValuePair<string, Member> Entry, string Name)> Names(List<KeyValuePair<string, Member>> entries, List<string> errors)
    {
        var named = new List<(KeyValuePair<string, Member> Entry, string Name)>();
        foreach (IGrouping<string, KeyValuePair<string, Member>> group in entries.GroupBy(m => MemberIdentifier(m.Value)))
        {
            bool overloaded = group.Count() > 1;
            foreach (KeyValuePair<string, Member> m in group)
            {
                string name = group.Key;
                if (overloaded)
                {
                    // every overload that shares its parameter types with another is told apart by its return type
                    string byParameters = Disambiguator(m.Value, includeReturn: false, qualified: false);
                    bool shared = group.Count(o => Disambiguator(o.Value, includeReturn: false, qualified: false) == byParameters) > 1;
                    name += "_" + (shared ? Disambiguator(m.Value, includeReturn: true, qualified: false) : byParameters);
                }
                named.Add((m, ObjectSafe(name)));
            }
        }

        var meeting = new HashSet<string>(named.GroupBy(n => n.Name).Where(g => g.Count() > 1).Select(g => g.Key), StringComparer.Ordinal);
        if (meeting.Count != 0)
        {
            for (int i = 0; i < named.Count; i++)
            {
                if (meeting.Contains(named[i].Name))
                    named[i] = (named[i].Entry, ObjectSafe(MemberIdentifier(named[i].Entry.Value) + "_" + Disambiguator(named[i].Entry.Value, includeReturn: true, qualified: true)));
            }
            foreach (IGrouping<string, (KeyValuePair<string, Member> Entry, string Name)> still in named.GroupBy(n => n.Name).Where(g => g.Count() > 1))
                errors.Add($"the entries {string.Join(" and ", still.Select(n => n.Entry.Key))} meet on the name {still.Key} even by namespace-qualified types; state how they differ in the generator's naming rule");
        }
        return named;
    }

    /// <summary>A name of System.Object's would hide it (CS0108), so it takes a trailing underscore.</summary>
    internal static string ObjectSafe(string name) => ObjectMemberNames.Contains(name) ? name + "_" : name;

    internal static string TypeName(INamedTypeSymbol type) =>
        (type.ContainingType is { } outer ? TypeName(outer) + "_" : "") + type.Name + (type.Arity > 0 ? "_" + type.Arity : "");

    private static string MemberIdentifier(Member member) =>
        member.Method is { MethodKind: MethodKind.Constructor } ? "New" : Identifier((member.Method?.Name ?? member.Field!.Name));

    private static string Disambiguator(Member member, bool includeReturn, bool qualified)
    {
        if (member.Method is not { } method) return "Field";
        string parameters = method.Parameters.Length == 0 ? "None" : string.Join("_", method.Parameters.Select(p =>
            (p.RefKind != RefKind.None ? "Ref" : "") + TypeWord(p.Type, qualified)));
        return Identifier(includeReturn ? parameters + "_Returns_" + TypeWord(method.ReturnType, qualified) : parameters);
    }

    private static readonly SymbolDisplayFormat QualifiedFormat = SymbolDisplayFormat.FullyQualifiedFormat
        .WithGlobalNamespaceStyle(SymbolDisplayGlobalNamespaceStyle.Omitted)
        .WithMiscellaneousOptions(SymbolDisplayMiscellaneousOptions.None);

    /// <summary>A type's word in a disambiguated name: its simple name, or its namespace-qualified one.</summary>
    private static string TypeWord(ITypeSymbol type, bool qualified) =>
        qualified ? type.ToDisplayString(QualifiedFormat) : CatalogSignature.ShortName(type);

    internal static string Identifier(string name)
    {
        var text = new StringBuilder();
        foreach (char c in name) text.Append(char.IsLetterOrDigit(c) || c == '_' ? c : '_');
        string id = text.ToString();
        if (id.Length == 0 || char.IsDigit(id[0])) id = "_" + id;
        return SyntaxFacts.GetKeywordKind(id) != SyntaxKind.None || SyntaxFacts.GetContextualKeywordKind(id) != SyntaxKind.None ? "@" + id : id;
    }

    private static string Parameters(Member member)
    {
        if (member.Method is not { } method) return "";
        return string.Join(", ", method.Parameters.Select(p => p.HasExplicitDefaultValue
            ? $"new({Literal(p.Name)}, true, {Value(p.ExplicitDefaultValue)})"
            : $"new({Literal(p.Name)})"));
    }

    internal static string Value(object? value) => value switch
    {
        null => "null",
        string s => Literal(s),
        bool b => b ? "true" : "false",
        int i => i.ToString(CultureInfo.InvariantCulture),
        long l => "(long)" + l.ToString(CultureInfo.InvariantCulture),
        uint u => "(uint)" + u.ToString(CultureInfo.InvariantCulture),
        ulong u => "(ulong)" + u.ToString(CultureInfo.InvariantCulture),
        short s => "(short)" + s.ToString(CultureInfo.InvariantCulture),
        ushort s => "(ushort)" + s.ToString(CultureInfo.InvariantCulture),
        byte b => "(byte)" + b.ToString(CultureInfo.InvariantCulture),
        sbyte b => "(sbyte)" + b.ToString(CultureInfo.InvariantCulture),
        char c => "(char)" + ((int)c).ToString(CultureInfo.InvariantCulture),
        double d => "(double)" + d.ToString("R", CultureInfo.InvariantCulture),
        float f => "(float)" + f.ToString("R", CultureInfo.InvariantCulture),
        _ => throw new InvalidOperationException($"the catalogue states no default of type {value.GetType()}"),
    };

    internal static string Literal(string text) => SymbolDisplay.FormatLiteral(text, quote: true);
}
