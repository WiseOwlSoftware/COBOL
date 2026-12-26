// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Microsoft.CodeAnalysis;

namespace WiseOwl.Cobol.Compiler.SourceGen;

/// <summary>
/// The canonical signature text of a type or a member, written from a compiled symbol. One grammar serves
/// three readers: the generator's entries, <c>WiseOwl.Cobol.Backend.Cil.Catalog.SignatureReader</c> (which turns the text
/// into the CIL seam's references: the import "by signature"), and the drift test <c>CilCatalogueDriftTests</c>'s reading of a built assembly's metadata,
/// which writes the same text from a MemberRef. The grammar (the reader's class comment is its other statement):
/// <list type="bullet">
/// <item>primitives <c>void bool char i1 u1 i2 u2 i4 u4 i8 u8 r4 r8 string object i u</c> (<c>i</c> and <c>u</c> are the native integers);</item>
/// <item>a named type <c>[assembly]Namespace.Name`arity+Nested`arity</c>, prefixed <c>~</c> for a value type;
/// an instantiation appends <c>&lt;argument,argument&gt;</c>;</item>
/// <item><c>T[]</c>, <c>T&amp;</c>, <c>T*</c> (a pointer: written, refused at import), <c>!n</c> (a type's parameter), <c>!!n</c> (a method's), and <c>T modreq([assembly]Name)</c> / <c>modopt</c>;</item>
/// <item>a method <c>static|instance [assembly]Declaring::name`arity(parameter,parameter)return</c> (a constructor is <c>.ctor</c> returning <c>void</c>);</item>
/// <item>a field <c>field static|instance [assembly]Declaring::name:type</c>.</item>
/// </list>
/// </summary>
internal static class CatalogSignature
{
    /// <summary>A member whose shape the grammar cannot state (a multi-dimensional array, a function pointer, <c>dynamic</c>): the
    /// catalogue holds no entry for it. A pointer is stated (<c>T*</c>): its member gets an entry, so the census matches it, and
    /// <c>SignatureReader</c> refuses that entry at import, since the seam has no pointer type.</summary>
    public sealed class UnsupportedShapeException(string message) : InvalidOperationException(message);

    /// <summary>The text of <paramref name="type"/> as a signature element.</summary>
    public static string Type(ITypeSymbol type)
    {
        var text = new StringBuilder();
        AppendType(text, type);
        return text.ToString();
    }

    /// <summary>The text of the named type definition of <paramref name="type"/> with no arguments (the declaring part of a member).</summary>
    public static string Definition(INamedTypeSymbol type)
    {
        var text = new StringBuilder();
        AppendNamed(text, type.OriginalDefinition, withArguments: false);
        return text.ToString();
    }

    /// <summary>A key with the facts a member reference cannot state removed (the form the member reference census compares, and the
    /// form the generator finds a manifest line's member by before it holds the line to the member's canonical text): the declaring type's value-type marker and the enclosing types' (<c>Ns.~Outer+Inner</c>), and a
    /// field's <c>static</c> or <c>instance</c> word. The drift test's <c>CanonicalSignatures.Normalize</c> is its twin.</summary>
    public static string Normalize(string key)
    {
        int declaringEnd = key.IndexOf("::", StringComparison.Ordinal);
        if (declaringEnd < 0) return key.Replace("~", "");
        string head = key.Substring(0, declaringEnd), rest = key.Substring(declaringEnd);
        foreach (string word in new[] { "field static ", "field instance " })
            if (head.StartsWith(word, StringComparison.Ordinal)) head = "field " + head.Substring(word.Length);
        int space = head.LastIndexOf(' ');
        head = head.Substring(0, space + 1) + head.Substring(space + 1).Replace("~", "");
        // an enclosing type's marker follows a namespace dot or the assembly's bracket
        var text = new StringBuilder(head + rest);
        for (int i = text.Length - 1; i > 0; i--)
            if (text[i] == '~' && (text[i - 1] == '.' || text[i - 1] == ']')) text.Remove(i, 1);
        return text.ToString();
    }

    /// <summary>The text of <paramref name="method"/>, or null when the seam states no such shape.</summary>
    public static string? TryMethod(IMethodSymbol method)
    {
        try { return Method(method); }
        catch (UnsupportedShapeException) { return null; }
    }

    /// <summary>The text of <paramref name="field"/>, or null when the seam states no such shape.</summary>
    public static string? TryField(IFieldSymbol field)
    {
        try { return Field(field); }
        catch (UnsupportedShapeException) { return null; }
    }

    /// <summary>The canonical text of a method, constructor or accessor.</summary>
    public static string Method(IMethodSymbol method)
    {
        method = method.OriginalDefinition;
        var text = new StringBuilder();
        text.Append(method.IsStatic ? "static " : "instance ");
        AppendNamed(text, method.ContainingType.OriginalDefinition, withArguments: false);
        text.Append("::").Append(method.Name);
        if (method.Arity > 0) text.Append('`').Append(method.Arity);
        text.Append('(');
        for (int i = 0; i < method.Parameters.Length; i++)
        {
            if (i > 0) text.Append(',');
            AppendParameter(text, method.Parameters[i]);
        }
        text.Append(')');
        AppendReturn(text, method);
        return text.ToString();
    }

    /// <summary>The canonical text of a field.</summary>
    public static string Field(IFieldSymbol field)
    {
        field = field.OriginalDefinition;
        var text = new StringBuilder("field ");
        text.Append(field.IsStatic ? "static " : "instance ");
        AppendNamed(text, field.ContainingType.OriginalDefinition, withArguments: false);
        text.Append("::").Append(field.Name).Append(':');
        AppendType(text, field.Type);
        foreach (CustomModifier modifier in field.CustomModifiers) AppendModifier(text, modifier);
        return text.ToString();
    }

    private static void AppendReturn(StringBuilder text, IMethodSymbol method)
    {
        if (method.MethodKind == MethodKind.Constructor)
        {
            text.Append("void");
            return;
        }
        AppendType(text, method.ReturnType);
        foreach (CustomModifier modifier in method.ReturnTypeCustomModifiers) AppendModifier(text, modifier);
        if (method.RefKind != RefKind.None)
        {
            text.Append('&');
            foreach (CustomModifier modifier in method.RefCustomModifiers) AppendModifier(text, modifier);
        }
    }

    private static void AppendParameter(StringBuilder text, IParameterSymbol parameter)
    {
        AppendType(text, parameter.Type);
        foreach (CustomModifier modifier in parameter.CustomModifiers) AppendModifier(text, modifier);
        if (parameter.RefKind != RefKind.None)
        {
            text.Append('&');
            foreach (CustomModifier modifier in parameter.RefCustomModifiers) AppendModifier(text, modifier);
        }
    }

    private static void AppendModifier(StringBuilder text, CustomModifier modifier)
    {
        text.Append(modifier.IsOptional ? " modopt(" : " modreq(");
        AppendNamed(text, modifier.Modifier, withArguments: false);
        text.Append(')');
    }

    private static void AppendType(StringBuilder text, ITypeSymbol type)
    {
        switch (type)
        {
            case IArrayTypeSymbol { IsSZArray: true } array:
                AppendType(text, array.ElementType);
                foreach (CustomModifier modifier in array.CustomModifiers) AppendModifier(text, modifier);
                text.Append("[]");
                return;
            case IArrayTypeSymbol:
                throw new UnsupportedShapeException($"the catalogue states no multi-dimensional array: {type}");
            case IPointerTypeSymbol pointer:
                AppendType(text, pointer.PointedAtType);
                text.Append('*');
                return;
            case IFunctionPointerTypeSymbol or IDynamicTypeSymbol:
                throw new UnsupportedShapeException($"the catalogue states no {type.TypeKind} type: {type}");
            case ITypeParameterSymbol parameter:
                text.Append(parameter.TypeParameterKind == TypeParameterKind.Method ? "!!" : "!").Append(parameter.Ordinal);
                return;
            case INamedTypeSymbol named:
                if (Primitive(named.SpecialType) is { } primitive)
                {
                    text.Append(primitive);
                    return;
                }
                AppendNamed(text, named.TupleUnderlyingType ?? named, withArguments: true);
                return;
            default:
                throw new UnsupportedShapeException($"the catalogue states no {type.Kind} type: {type}");
        }
    }

    private static void AppendNamed(StringBuilder text, INamedTypeSymbol type, bool withArguments)
    {
        if (type.IsValueType) text.Append('~');
        text.Append('[').Append(type.ContainingAssembly.Name).Append(']');
        AppendName(text, type, leaf: true);
        if (withArguments && type.IsGenericType)
        {
            text.Append('<');
            for (int i = 0; i < type.TypeArguments.Length; i++)
            {
                if (i > 0) text.Append(',');
                AppendType(text, type.TypeArguments[i]);
            }
            text.Append('>');
        }
    }

    private static void AppendName(StringBuilder text, INamedTypeSymbol type, bool leaf)
    {
        if (type.ContainingType is { } outer)
        {
            if (outer.IsGenericType && !SymbolEqualityComparer.Default.Equals(outer, outer.OriginalDefinition))
                throw new UnsupportedShapeException($"the catalogue states no instantiated enclosing type: {type}");
            AppendName(text, outer, leaf: false);
            text.Append('+');
        }
        else if (!type.ContainingNamespace.IsGlobalNamespace)
        {
            text.Append(type.ContainingNamespace.ToDisplayString()).Append('.');
        }
        if (!leaf && type.IsValueType) text.Append('~');
        text.Append(type.MetadataName);
    }

    private static string? Primitive(SpecialType special) => special switch
    {
        SpecialType.System_Void => "void",
        SpecialType.System_Boolean => "bool",
        SpecialType.System_Char => "char",
        SpecialType.System_SByte => "i1",
        SpecialType.System_Byte => "u1",
        SpecialType.System_Int16 => "i2",
        SpecialType.System_UInt16 => "u2",
        SpecialType.System_Int32 => "i4",
        SpecialType.System_UInt32 => "u4",
        SpecialType.System_Int64 => "i8",
        SpecialType.System_UInt64 => "u8",
        SpecialType.System_Single => "r4",
        SpecialType.System_Double => "r8",
        SpecialType.System_String => "string",
        SpecialType.System_Object => "object",
        SpecialType.System_IntPtr => "i",
        SpecialType.System_UIntPtr => "u",
        _ => null,
    };

    /// <summary>The identifier-safe short name of <paramref name="type"/> for the member names of an overload set.</summary>
    public static string ShortName(ITypeSymbol type) => type switch
    {
        IArrayTypeSymbol array => ShortName(array.ElementType) + "Array",
        ITypeParameterSymbol parameter => parameter.Name,
        INamedTypeSymbol { IsGenericType: true } generic => generic.Name + string.Concat(generic.TypeArguments.Select(a => "_" + ShortName(a))),
        _ => type.Name,
    };
}
