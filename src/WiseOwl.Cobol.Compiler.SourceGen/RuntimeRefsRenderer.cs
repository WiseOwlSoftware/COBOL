// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using Microsoft.CodeAnalysis;

namespace WiseOwl.Cobol.Compiler.SourceGen;

/// <summary>
/// THE EMIT TREE'S VIEW OF THE RUNTIME CATALOGUE (kb/Work PB6870, plan P1a-2): the same members <see cref="RuntimeMembersGenerator"/> collects for the CIL catalogue, written as
/// the typed references the emit tree names a call by (<c>MethodRef</c>, <c>CtorRef</c>, <c>FieldRef</c>, <c>PropertyRef</c>, with parameter and return <c>EmitType</c>s), into the
/// compilation that declares <c>WiseOwl.Cobol.Lowering.Tree.MethodRef</c>. Generated from compiled symbols, so a runtime change moves the reference with it and a lowering that
/// names a member that no longer exists stops compiling. <c>RuntimeRefsDriftTests</c> holds every reference against the built runtime.
/// <para>Layout: <c>RuntimeRefs.Types.X</c> is each type a signature names; <c>RuntimeRefs.X.Name</c> is the member <c>Name</c> of type <c>X</c>, its overloads told apart by
/// the same naming rule as the catalogue's (<see cref="RuntimeMembersGenerator.Names"/>). A member of a generic type is held on the open definition (its declaring type the
/// definition, its parameters generic parameters): the lowering applies it with <c>.On(typeArguments)</c>.</para>
/// </summary>
internal static class RuntimeRefsRenderer
{
    private const string TreeAlias = "EmitTree";

    /// <summary>The types the signatures name, and how a generated expression spells one (pass 1 collects them before their field names are known).</summary>
    private sealed class Registry
    {
        public SortedDictionary<string, INamedTypeSymbol> Types { get; } = new(StringComparer.Ordinal);

        public Func<string, string> NameOf { get; set; } = _ => "_";
    }

    public static string Render(SortedDictionary<string, RuntimeMembersGenerator.Member> members, SortedDictionary<string, INamedTypeSymbol> declared,
        List<string> errors, List<string> skipped)
    {
        var registry = new Registry();
        foreach (KeyValuePair<string, INamedTypeSymbol> t in declared) registry.Types[t.Key] = t.Value;

        // pass 1: which members the tree can state (and every type their signatures name)
        var supported = new SortedDictionary<string, RuntimeMembersGenerator.Member>(StringComparer.Ordinal);
        foreach (KeyValuePair<string, RuntimeMembersGenerator.Member> m in members)
        {
            try { Describe(m.Value, registry); supported[m.Key] = m.Value; }
            catch (CatalogSignature.UnsupportedShapeException why) { skipped.Add($"{m.Key}: {why.Message}"); }
        }

        // the field name of each type: its simple name, qualified by the namespace when two types share it
        var fieldOf = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (IGrouping<string, KeyValuePair<string, INamedTypeSymbol>> group in registry.Types.GroupBy(t => RuntimeMembersGenerator.Identifier(RuntimeMembersGenerator.TypeName(t.Value))))
            foreach (KeyValuePair<string, INamedTypeSymbol> t in group)
                fieldOf[t.Key] = group.Count() == 1 ? group.Key : RuntimeMembersGenerator.Identifier(t.Value.ContainingNamespace.ToDisplayString() + "_" + RuntimeMembersGenerator.TypeName(t.Value));
        registry.NameOf = key => "Types." + fieldOf[key];

        var text = new StringBuilder();
        text.Append("namespace WiseOwl.Cobol.Lowering.Tree;\n\n");
        text.Append("/// <summary>THE EMIT TREE'S CATALOGUE of the runtime members a lowering may call (kb/Work PB6870), generated from the runtime's [GeneratedCodeCallable] members: ")
            .Append("typed references, never text. A member of a generic type is the open definition; apply it with <c>.On(arguments)</c>.</summary>\n");
        text.Append("[global::System.CodeDom.Compiler.GeneratedCode(\"" + typeof(RuntimeRefsRenderer).FullName + "\", \"1.0\")]\n");
        text.Append("internal static class RuntimeRefs\n{\n");
        text.Append("    /// <summary>The types a runtime member's signature names.</summary>\n    public static class Types\n    {\n");
        foreach (KeyValuePair<string, INamedTypeSymbol> t in registry.Types)
            text.Append("        public static readonly ").Append(TreeAlias).Append(".EmitType ").Append(fieldOf[t.Key]).Append(" = ").Append(TypeDefinition(t.Value)).Append(";\n");
        text.Append("    }\n");

        var all = new List<string>();
        foreach (IGrouping<string, KeyValuePair<string, RuntimeMembersGenerator.Member>> byType in supported.GroupBy(m => CatalogSignature.Definition(m.Value.Declaring)))
        {
            string container = fieldOf[byType.Key];
            var nameOfSignature = new Dictionary<string, string>(StringComparer.Ordinal);
            var body = new StringBuilder();
            var names = new HashSet<string>(StringComparer.Ordinal);
            foreach ((KeyValuePair<string, RuntimeMembersGenerator.Member> entry, string name) in RuntimeMembersGenerator.Names([.. byType], errors))
            {
                RuntimeMembersGenerator.Member member = entry.Value;
                (string kind, string value) = Describe(member, registry);
                body.Append("        public static readonly ").Append(TreeAlias).Append('.').Append(kind).Append(' ').Append(name).Append(" = ").Append(value).Append(";\n");
                nameOfSignature[entry.Key] = name;
                names.Add(name);
                all.Add(container + "." + name);
            }

            // a property is held after the accessors it names: a static field reads the one declared above it
            var properties = new Dictionary<IPropertySymbol, List<RuntimeMembersGenerator.Member>>(SymbolEqualityComparer.Default);
            foreach (KeyValuePair<string, RuntimeMembersGenerator.Member> entry in byType)
            {
                if (entry.Value.Method?.AssociatedSymbol is IPropertySymbol { IsIndexer: false } property)
                {
                    if (!properties.TryGetValue(property, out var accessors)) properties[property] = accessors = [];
                    accessors.Add(entry.Value);
                }
            }
            foreach (KeyValuePair<IPropertySymbol, List<RuntimeMembersGenerator.Member>> p in properties.OrderBy(p => p.Key.Name, StringComparer.Ordinal))
            {
                IPropertySymbol property = p.Key;
                string getter = Accessor(p.Value, MethodKind.PropertyGet, nameOfSignature), setter = Accessor(p.Value, MethodKind.PropertySet, nameOfSignature);
                string name = RuntimeMembersGenerator.ObjectSafe(RuntimeMembersGenerator.Identifier(property.Name));
                if (names.Contains(name)) name += "_Property";
                names.Add(name);
                string type;
                try { type = TypeExpression(property.Type, registry); }
                catch (CatalogSignature.UnsupportedShapeException why) { skipped.Add($"property {property}: {why.Message}"); continue; }
                body.Append("        public static readonly ").Append(TreeAlias).Append(".PropertyRef ").Append(name).Append(" = new(")
                    .Append(registry.NameOf(byType.Key)).Append(", ").Append(RuntimeMembersGenerator.Literal(property.Name)).Append(", ").Append(type).Append(", ")
                    .Append(getter).Append(", ").Append(setter).Append(", ").Append(property.SetMethod?.IsInitOnly == true ? "true" : "false").Append(");\n");
                all.Add(container + "." + name);
            }
            text.Append("\n    public static class ").Append(container).Append("\n    {\n").Append(body).Append("    }\n");
        }

        text.Append("\n    /// <summary>Every member reference, by <c>Container.Name</c>, in canonical-text order within a type.</summary>\n");
        text.Append("    public static global::System.Collections.Generic.IEnumerable<(string Name, ").Append(TreeAlias).Append(".EmitValue Reference)> All\n    {\n        get\n        {\n");
        foreach (string entry in all) text.Append("            yield return (\"").Append(entry).Append("\", ").Append(entry).Append(");\n");
        text.Append("            yield break;\n        }\n    }\n");
        text.Append("\n    /// <summary>Every type a signature names, by its <c>Types</c> name.</summary>\n");
        text.Append("    public static global::System.Collections.Generic.IEnumerable<(string Name, ").Append(TreeAlias).Append(".EmitType Type)> AllTypes\n    {\n        get\n        {\n");
        foreach (string field in registry.Types.Keys.Select(k => fieldOf[k])) text.Append("            yield return (\"").Append(field).Append("\", Types.").Append(field).Append(");\n");
        text.Append("            yield break;\n        }\n    }\n}\n");

        var header = new StringBuilder();
        header.Append("// <auto-generated/>\n#nullable enable\nusing ").Append(TreeAlias).Append(" = global::WiseOwl.Cobol.Lowering.Tree;\n");
        foreach (string error in errors) header.Append("#error RuntimeRefs: ").Append(error.Replace("\r", " ").Replace("\n", " ")).Append('\n');
        foreach (string note in skipped.OrderBy(n => n, StringComparer.Ordinal))
            header.Append("// no reference (the tree states no such shape): ").Append(note.Replace("\r", " ").Replace("\n", " ")).Append('\n');
        return header.Append(text).ToString();
    }

    private static string Accessor(List<RuntimeMembersGenerator.Member> accessors, MethodKind kind, Dictionary<string, string> nameOfSignature)
    {
        RuntimeMembersGenerator.Member? found = accessors.FirstOrDefault(a => a.Method!.MethodKind == kind);
        return found is null ? "null" : nameOfSignature[found.Signature];
    }

    /// <summary>The reference type and its construction text for <paramref name="member"/>; throws when its signature states a shape the tree has no type for.</summary>
    private static (string Kind, string Value) Describe(RuntimeMembersGenerator.Member member, Registry registry)
    {
        // a member of a type the tree states as a primitive (string's indexer, int's ToString; kb/Work PB6906) is declared by that primitive, the one spelling of its type
        string declaring = Primitive(member.Declaring) is { } primitive
            ? $"new {TreeAlias}.PrimitiveType({TreeAlias}.Primitive.{primitive})"
            : registry.NameOf(CatalogSignature.Definition(member.Declaring));
        if (member.Field is { } field)
            return ("FieldRef", $"new({declaring}, {RuntimeMembersGenerator.Literal(field.Name)}, {TypeExpression(field.Type, registry)}, {Bool(field.IsStatic)})");
        IMethodSymbol method = member.Method!;
        string parameters = "[" + string.Join(", ", method.Parameters.Select(p => ByRef(TypeExpression(p.Type, registry), p.RefKind))) + "]";
        string defaults = Defaults(method), isParams = Bool(method.Parameters.Length > 0 && method.Parameters[method.Parameters.Length - 1].IsParams);
        if (method.MethodKind == MethodKind.Constructor) return ("CtorRef", $"new({declaring}, {parameters}, {defaults}, {isParams})");
        string returns = ByRef(TypeExpression(method.ReturnType, registry), method.RefKind);
        string role = method.MethodKind switch
        {
            MethodKind.PropertyGet => $"{TreeAlias}.MethodRole.Getter",
            MethodKind.PropertySet => $"{TreeAlias}.MethodRole.{(method.IsInitOnly ? "Initializer" : "Setter")}",
            MethodKind.UserDefinedOperator or MethodKind.Conversion => $"{TreeAlias}.MethodRole.Operator",
            _ => $"{TreeAlias}.MethodRole.Ordinary",
        };
        return ("MethodRef", $"new({declaring}, {RuntimeMembersGenerator.Literal(method.Name)}, {parameters}, {returns}, {Bool(method.IsStatic)}, {method.Arity.ToString(CultureInfo.InvariantCulture)}, {role}, {defaults}, {isParams})");
    }

    private static string Defaults(IMethodSymbol method) => "[" + string.Join(", ", method.Parameters.Where(p => p.HasExplicitDefaultValue).Select(p =>
        $"new {TreeAlias}.ParameterDefault({p.Ordinal.ToString(CultureInfo.InvariantCulture)}, {RuntimeMembersGenerator.Literal(p.Name)}, {RuntimeMembersGenerator.Value(p.ExplicitDefaultValue)})")) + "]";

    private static string Bool(bool value) => value ? "true" : "false";

    private static string ByRef(string type, RefKind kind) => kind switch
    {
        RefKind.None => type,
        RefKind.Out => $"new {TreeAlias}.ByRefType({type}, {TreeAlias}.EmitRefKind.Out)",
        RefKind.Ref => $"new {TreeAlias}.ByRefType({type}, {TreeAlias}.EmitRefKind.Ref)",
        _ => $"new {TreeAlias}.ByRefType({type}, {TreeAlias}.EmitRefKind.In)",   // in, ref readonly
    };

    /// <summary>The construction text of <paramref name="type"/>, registering every named type it mentions.</summary>
    private static string TypeExpression(ITypeSymbol type, Registry registry)
    {
        switch (type)
        {
            case IArrayTypeSymbol { IsSZArray: true } array:
                return $"new {TreeAlias}.ArrayType({TypeExpression(array.ElementType, registry)})";
            case ITypeParameterSymbol parameter:
                return $"new {TreeAlias}.GenericParameter({parameter.Ordinal.ToString(CultureInfo.InvariantCulture)}, {TreeAlias}.GenericOwner.{(parameter.TypeParameterKind == TypeParameterKind.Method ? "Method" : "Type")})";
            case INamedTypeSymbol named:
                named = named.TupleUnderlyingType ?? named;
                if (Primitive(named) is { } primitive) return $"new {TreeAlias}.PrimitiveType({TreeAlias}.Primitive.{primitive})";
                for (INamedTypeSymbol? outer = named.ContainingType; outer is not null; outer = outer.ContainingType)
                    if (outer.IsGenericType && !SymbolEqualityComparer.Default.Equals(outer, outer.OriginalDefinition))
                        throw new CatalogSignature.UnsupportedShapeException($"the tree states no instantiated enclosing type: {named}");
                string key = CatalogSignature.Definition(named);
                registry.Types[key] = named.OriginalDefinition;
                string definition = registry.NameOf(key);
                // A generic type in a signature is always an instance, its own definition's included: inside ManagedPointer<T>, Cell's return type
                // ManagedPointer<T> IS the definition symbol, whose arguments are its own parameters, so it is the instance over them, which a call's
                // substitution applies (kb/Work PB6912: the open definition stood there, and ManagedPointer<string>.Cell(…) typed as ManagedPointer`1).
                return named.IsGenericType
                    ? $"new {TreeAlias}.GenericInstance({definition}, [{string.Join(", ", named.TypeArguments.Select(a => TypeExpression(a, registry)))}])"
                    : definition;
            default:
                throw new CatalogSignature.UnsupportedShapeException($"the tree states no {type.Kind} type: {type}");
        }
    }

    /// <summary>The runtime type identity of a type definition: assembly, namespace of the outermost type, the metadata names of the nesting chain joined by <c>+</c>, and arity.</summary>
    private static string TypeDefinition(INamedTypeSymbol type)
    {
        var chain = new List<string>();
        INamedTypeSymbol outermost = type;
        for (INamedTypeSymbol? t = type; t is not null; t = t.ContainingType)
        {
            chain.Insert(0, t.MetadataName);
            outermost = t;
        }
        string ns = outermost.ContainingNamespace.IsGlobalNamespace ? "" : outermost.ContainingNamespace.ToDisplayString();
        return $"new {TreeAlias}.RuntimeType(new {TreeAlias}.TypeRef({RuntimeMembersGenerator.Literal(type.ContainingAssembly.Name)}, {RuntimeMembersGenerator.Literal(ns)}, "
            + $"{RuntimeMembersGenerator.Literal(string.Join("+", chain))}, {type.Arity.ToString(CultureInfo.InvariantCulture)}))";
    }

    private static string? Primitive(INamedTypeSymbol type) => type.SpecialType switch
    {
        SpecialType.System_Void => "Void",
        SpecialType.System_Boolean => "Boolean",
        SpecialType.System_Char => "Char",
        SpecialType.System_SByte => "SByte",
        SpecialType.System_Byte => "Byte",
        SpecialType.System_Int16 => "Int16",
        SpecialType.System_UInt16 => "UInt16",
        SpecialType.System_Int32 => "Int32",
        SpecialType.System_UInt32 => "UInt32",
        SpecialType.System_Int64 => "Int64",
        SpecialType.System_UInt64 => "UInt64",
        SpecialType.System_Single => "Single",
        SpecialType.System_Double => "Double",
        SpecialType.System_Decimal => "Decimal",
        SpecialType.System_String => "String",
        SpecialType.System_Object => "Object",
        _ when type.ContainingNamespace.ToDisplayString() == "System" && type.ContainingType is null && type.Arity == 0 && type.Name is "Int128" or "UInt128" => type.Name,
        _ => null,
    };
}
