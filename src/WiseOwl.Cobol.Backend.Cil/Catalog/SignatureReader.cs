// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// THE READER OF A CANONICAL SIGNATURE TEXT (kb/Work PB6850): the text the catalogue's generator writes from a compiled symbol
/// (<c>CatalogSignature</c> in <c>WiseOwl.Cobol.Backend.Cil.SourceGen</c>; both state the grammar) becomes the seam's references.
/// <list type="bullet">
/// <item>a type: <c>i4</c> (a primitive: <c>void bool char i1 u1 i2 u2 i4 u4 i8 u8 r4 r8 string object i u</c>),
/// <c>~[System.Runtime]System.Int128</c> (<c>~</c> a value type), <c>[asm]Ns.Outer`1+Inner</c> (a value-type enclosing type is
/// written <c>Ns.~Outer</c>), <c>[asm]Ns.Type`1&lt;i4&gt;</c>, <c>T[]</c>, <c>T&amp;</c>, <c>!0</c>, <c>!!0</c>,
/// <c>T modreq([asm]Ns.Name)</c> and <c>modopt</c>; a pointer <c>T*</c> is in the grammar (the generator writes it, so the census
/// matches a member that takes one) and refused at import, since the seam has no pointer type;</item>
/// <item>a method: <c>static|instance DECLARING::name`arity(PARAMETERS)RETURN</c>; a field: <c>field static|instance DECLARING::name:TYPE</c>.</item>
/// </list>
/// </summary>
internal sealed class SignatureReader
{
    private readonly ReferenceImporter _imports;
    private readonly IlModule _module;
    private readonly string _text;
    private int _at;

    private SignatureReader(ReferenceImporter imports, IlModule module, string text)
    {
        _imports = imports;
        _module = module;
        _text = text;
    }

    /// <summary>The type <paramref name="text"/> names.</summary>
    public static IlType Type(ReferenceImporter imports, IlModule module, string text)
    {
        var reader = new SignatureReader(imports, module, text);
        IlType type = reader.ReadType();
        reader.End();
        return type;
    }

    /// <summary>The member <paramref name="text"/> states: its declaring definition and its signature.</summary>
    public static MemberShape Member(ReferenceImporter imports, IlModule module, string text) =>
        new SignatureReader(imports, module, text).ReadMember();

    /// <summary>A catalogued member as the seam states it.</summary>
    /// <param name="Declaring">The declaring type's definition (no arguments).</param>
    /// <param name="Name">The member's name (<c>.ctor</c> for a constructor).</param>
    /// <param name="Signature">The method's signature as its definition states it; null for a field.</param>
    /// <param name="FieldType">The field's type; null for a method.</param>
    internal sealed record MemberShape(IlType Declaring, string Name, IlMethodSignature? Signature, IlType? FieldType);

    private MemberShape ReadMember()
    {
        bool isField = TryEat("field ");
        bool isStatic = TryEat("static ");
        if (!isStatic) Expect("instance ");
        IlType declaring = ReadNamedType(TryEat("~"));
        Expect("::");
        string name = ReadWhile(c => c is not ('(' or ':' or '`'));
        if (isField)
        {
            Expect(":");
            IlType fieldType = ReadType();
            End();
            return new MemberShape(declaring, name, null, fieldType);
        }
        int arity = 0;
        if (TryEat("`")) arity = ReadNumber();
        Expect("(");
        var parameters = ImmutableArray.CreateBuilder<IlType>();
        if (!TryEat(")"))
        {
            do parameters.Add(ReadType()); while (TryEat(","));
            Expect(")");
        }
        IlType returns = ReadType();
        End();
        return new MemberShape(declaring, name, new IlMethodSignature(!isStatic, returns, parameters.ToImmutable(), arity), null);
    }

    private IlType ReadType()
    {
        IlType type = ReadBase();
        while (true)
        {
            if (TryEat("[]")) type = _module.ArrayOf(type);
            else if (TryEat("&")) type = _module.ByRef(type);
            else if (TryEat("*")) throw Fail("the seam has no pointer type: a catalogue entry that states one is never imported");
            else if (TryEat(" modreq(")) type = Modified(type, required: true);
            else if (TryEat(" modopt(")) type = Modified(type, required: false);
            else return type;
        }
    }

    private IlType Modified(IlType type, bool required)
    {
        IlNamedType modifier = (IlNamedType)ReadNamedType(TryEat("~"));
        Expect(")");
        return _module.Modified(type, modifier, required);
    }

    private IlType ReadBase()
    {
        if (TryEat("!!")) return IlGenericParameterType.OfMethod(ReadNumber());
        if (TryEat("!")) return IlGenericParameterType.OfType(ReadNumber());
        bool value = TryEat("~");
        if (_at < _text.Length && _text[_at] == '[')
        {
            IlType named = ReadNamedType(value);
            if (!TryEat("<")) return named;
            var arguments = ImmutableArray.CreateBuilder<IlType>();
            do arguments.Add(ReadType()); while (TryEat(","));
            Expect(">");
            return _module.Generic((IlNamedType)named, arguments.ToImmutable());
        }
        if (value) throw Fail("a value type marker needs a named type");
        string word = ReadWhile(char.IsLetterOrDigit);
        return word switch
        {
            "void" => IlPrimitiveType.Of(IlPrimitive.Void),
            "bool" => IlPrimitiveType.Of(IlPrimitive.Boolean),
            "char" => IlPrimitiveType.Of(IlPrimitive.Char),
            "i1" => IlPrimitiveType.Of(IlPrimitive.SByte),
            "u1" => IlPrimitiveType.Of(IlPrimitive.Byte),
            "i2" => IlPrimitiveType.Of(IlPrimitive.Int16),
            "u2" => IlPrimitiveType.Of(IlPrimitive.UInt16),
            "i4" => IlPrimitiveType.Of(IlPrimitive.Int32),
            "u4" => IlPrimitiveType.Of(IlPrimitive.UInt32),
            "i8" => IlPrimitiveType.Of(IlPrimitive.Int64),
            "u8" => IlPrimitiveType.Of(IlPrimitive.UInt64),
            "r4" => IlPrimitiveType.Of(IlPrimitive.Single),
            "r8" => IlPrimitiveType.Of(IlPrimitive.Double),
            "string" => IlPrimitiveType.Of(IlPrimitive.String),
            "object" => IlPrimitiveType.Of(IlPrimitive.Object),
            "i" => IlPrimitiveType.Of(IlPrimitive.IntPtr),
            "u" => IlPrimitiveType.Of(IlPrimitive.UIntPtr),
            _ => throw Fail($"'{word}' names no type"),
        };
    }

    /// <summary><c>[assembly]Namespace.Outer`1+Inner</c>, with no generic arguments; <paramref name="isValueType"/> is the leaf's.
    /// A built-in type of the core library (<c>[System.Runtime]System.Object</c>) is the seam's primitive, never a TypeRef.</summary>
    private IlType ReadNamedType(bool isValueType)
    {
        Expect("[");
        string assembly = ReadWhile(c => c != ']');
        Expect("]");
        string name = ReadWhile(c => c is not ('<' or '>' or ',' or '(' or ')' or '[' or ']' or '&' or '*' or ' ' or ':'));
        if (name.Length == 0) throw Fail("a type has no name");
        if (assembly == "System.Runtime" && name.StartsWith(IlPrimitiveType.ClrNamespace + ".", StringComparison.Ordinal)
            && IlPrimitiveType.IsClrName(name[(IlPrimitiveType.ClrNamespace.Length + 1)..]))
            return IlPrimitiveType.Of(Enum.Parse<IlPrimitive>(name[(IlPrimitiveType.ClrNamespace.Length + 1)..]));
        string[] nesting = name.Split('+');
        int dot = nesting[0].LastIndexOf('.');
        string @namespace = dot < 0 ? "" : nesting[0][..dot];
        IlTypeRef type = _module.TypeRef(_imports.AssemblyOf(assembly), @namespace, Plain(dot < 0 ? nesting[0] : nesting[0][(dot + 1)..], out bool outerValue),
            nesting.Length == 1 ? isValueType : outerValue);
        for (int i = 1; i < nesting.Length; i++)
        {
            string segment = Plain(nesting[i], out bool segmentValue);
            type = _module.TypeRef(type, segment, i == nesting.Length - 1 ? isValueType : segmentValue);
        }
        return type;
    }

    private static string Plain(string segment, out bool isValueType)
    {
        isValueType = segment.StartsWith('~');
        return isValueType ? segment[1..] : segment;
    }

    private int ReadNumber() => int.Parse(ReadWhile(char.IsDigit), CultureInfo.InvariantCulture);

    private string ReadWhile(Func<char, bool> accept)
    {
        int start = _at;
        while (_at < _text.Length && accept(_text[_at])) _at++;
        return _text[start.._at];
    }

    private bool TryEat(string token)
    {
        if (string.CompareOrdinal(_text, _at, token, 0, token.Length) != 0) return false;
        _at += token.Length;
        return true;
    }

    private void Expect(string token)
    {
        if (!TryEat(token)) throw Fail($"expected '{token}'");
    }

    private void End()
    {
        if (_at != _text.Length) throw Fail("trailing text");
    }

    private IlModelException Fail(string why) => new($"the signature '{_text}' is malformed at {_at}: {why}");
}
