// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ HOW THE C# PRINTER SPELLS A TYPE (kb/Work PB6838, PB6863; DESIGN-emit-tree.md section 2.3: the tree states identity, the printer states spelling). A primitive is its C# keyword
/// (or <c>Int128</c> / <c>UInt128</c>, which the generated file's <c>using System;</c> brings in); a runtime type of the namespace the generated file imports
/// (<c>WiseOwl.Cobol.Runtime</c>) is its simple name, every other runtime or base-library type is <c>global::</c>-qualified; a type the module declares is its qualified name, one another module declares its full name from <c>global::</c>; a generic
/// instance is its definition's name over the arguments. These are the spellings the emitters wrote as text before the conversion, so a converted site prints as it did.
/// </summary>
internal static class CSharpTypeText
{
    /// <summary>The namespace whose types the generated file names unqualified (its <c>using</c>).</summary>
    private const string ImportedNamespace = "WiseOwl.Cobol.Runtime";

    /// <summary>The C# spelling of <paramref name="type"/>.</summary>
    public static string Of(EmitType type) => type switch
    {
        PrimitiveType p => EmitTypeText.PrimitiveName(p.Kind),
        RuntimeType r => Runtime(r.Type),
        ModuleType { OfAnotherModule: true } m => $"global::{Namespace(m.QualifiedName)}",
        ModuleType m => m.QualifiedName,
        ArrayType a => Of(a.Element) + "[]",
        ByRefType b => Of(b.Element),   // the keyword (ref, in, out) is the parameter's or the argument's, never the type's
        // a nullable value type is T? (C#: Nullable<T>), the spelling the emitters wrote as text
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System", Name: "Nullable`1" } }, Args: [var value] } => Of(value) + "?",
        GenericInstance g => Generic(g),
        NullableType n => Of(n.Inner) + "?",
        GenericParameter gp => throw new NotSupportedException($"a generic parameter ({gp.Owner} {gp.Position}) is spelled by its declaration, which no converted family builds yet (kb/Work PB6863)"),
        _ => throw new InvalidOperationException($"the C# printer has no spelling for a {type.GetType().Name}"),
    };

    /// <summary>The spelling of <paramref name="type"/> where no import is in force (the module's assembly attributes, which C# requires before the namespace that
    /// holds the imports): a runtime or base-library type in full.</summary>
    public static string BeforeImports(EmitType type) => type is RuntimeType r ? Runtime(r.Type, imported: false) : Of(type);

    /// <summary>The C# spelling of a namespace, or of a type's full name, that metadata names <paramref name="clrName"/>: every segment that is a C# reserved keyword is written
    /// <c>@</c>-escaped (the module <c>Cobol.class</c> is declared <c>namespace Cobol.@class;</c>). A module's namespace is the one emitted name not allocated in a scope that refuses a
    /// keyword (<see cref="CsNames.ModuleNamespaceOf"/>), so its spelling is formed here, once, for the declaration, for an import and for a reference to a type of another module
    /// (kb/Work PB6338).</summary>
    public static string Namespace(string clrName) =>
        string.Join('.', clrName.Split('.').Select(static s => CsNames.CSharpReservedKeywords.Contains(s) ? "@" + s : s));

    private static string Runtime(TypeRef type, bool imported = true)
    {
        string name = type.Name;
        int tick = name.IndexOf('`', StringComparison.Ordinal);
        if (tick >= 0) name = name[..tick];
        name = name.Replace('+', '.');
        return imported && type.Namespace == ImportedNamespace ? name : $"global::{(type.Namespace.Length == 0 ? "" : type.Namespace + ".")}{name}";
    }

    private static string Generic(GenericInstance g)
    {
        var text = new StringBuilder(Of(g.Definition)).Append('<');
        for (int i = 0; i < g.Args.Length; i++) text.Append(i == 0 ? "" : ", ").Append(Of(g.Args[i]));
        return text.Append('>').ToString();
    }
}
