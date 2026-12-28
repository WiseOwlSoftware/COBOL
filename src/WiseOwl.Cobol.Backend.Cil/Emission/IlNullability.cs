// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// The nullable metadata of the types a module declares, as the C# compiler writes it for source under <c>#nullable enable</c> (Roslyn's
/// <c>docs/features/nullable-metadata.md</c>), so a C# program that references the assembly sees each member's reference types annotated as the tree states them, whichever
/// back end wrote it.
/// <list type="bullet">
/// <item><b>Flags.</b> A type has one byte for each reference type in it, outermost first: 1 not annotated, 2 annotated. A generic value type has the byte 0 and then its
/// arguments' bytes, <c>Nullable&lt;T&gt;</c> its argument's alone, and any other value type none. A base type and an interface, which source cannot annotate, have 0 for
/// themselves, and a member C# synthesizes for a record struct has 0 throughout.</item>
/// <item><b>Context.</b> <c>NullableContextAttribute</c> on a type or a method states the byte most of what it holds has, where that differs from the enclosing context (0
/// outside every type): a method holds its return value and parameters, a type its base, interfaces, constants, fields and properties, and one vote for each method and nested
/// type. A type whose bytes are not all equal has no vote.</item>
/// <item><b>Member.</b> <c>NullableAttribute</c> on a field, property, parameter, return value or interface, or on a type for its base, states its bytes where they differ from the
/// context, one byte for all when they are equal.</item>
/// </list>
/// The attribute types are the base library's own. The closures an IL emitter makes carry none: nothing outside the module names one.
/// </summary>
internal sealed class IlNullability(IlReferences refs)
{
    private const byte Oblivious = 0;
    private const byte NotAnnotated = 1;
    private const byte Annotated = 2;

    /// <summary>One type a declaration holds: its flags, and where its <c>NullableAttribute</c> goes (null for a constant, which has no row in an IL image).</summary>
    private readonly record struct Slot(ImmutableArray<byte> Flags, Action<IlAttribute>? Attach)
    {
        /// <summary>The one byte all the flags are, or null when they differ or there is none.</summary>
        public byte? Common
        {
            get
            {
                byte? first = Flags.IsEmpty ? null : Flags[0];
                foreach (byte flag in Flags)
                    if (flag != first) return null;
                return first;
            }
        }
    }

    private readonly Dictionary<IlTypeDef, List<Slot>> _types = [];
    private readonly Dictionary<IlMethodDef, List<Slot>> _methods = [];
    private readonly Dictionary<IlTypeDef, byte?> _contexts = [];

    /// <summary>The type <paramref name="def"/> that <paramref name="decl"/> declares, whose base type and declared interfaces are defined.</summary>
    public void Type(TypeDecl decl, IlTypeDef def)
    {
        List<Slot> slots = _types[def] = [];
        if (def.BaseType is not null) slots.Add(new([Oblivious, .. decl.BaseType is { } stated ? Arguments(stated) : []], def.AddAttribute));
        for (int i = 0; i < def.Interfaces.Count; i++)
        {
            int at = i;
            slots.Add(new(i < decl.Interfaces.Length ? [Oblivious, .. Arguments(decl.Interfaces[i])] : Unannotated(def.Interfaces[i]), a => def.AddInterfaceAttribute(at, a)));
        }
    }

    /// <summary>The interface <paramref name="index"/> of <paramref name="def"/> that C# adds to a record struct.</summary>
    public void SynthesizedInterface(IlTypeDef def, int index) => _types[def].Add(new(Unannotated(def.Interfaces[index]), a => def.AddInterfaceAttribute(index, a)));

    /// <summary>A constant of <paramref name="def"/>.</summary>
    public void Constant(IlTypeDef def, ConstDecl constant) => _types[def].Add(new(Flags(constant.Value.ConstantType, Nullability.NotNull), null));

    /// <summary>A field.</summary>
    public void Field(IlFieldDef field, EmitType type, Nullability nullability) => _types[field.DeclaringType].Add(new(Flags(type, nullability), field.AddAttribute));

    /// <summary>A property.</summary>
    public void Property(IlPropertyDef property, EmitType type, Nullability nullability) => _types[property.DeclaringType].Add(new(Flags(type, nullability), property.AddAttribute));

    /// <summary>A method's return value.</summary>
    public void Return(IlMethodDef method, EmitType type, Nullability nullability) => Declared(method).Add(new(Flags(type, nullability), method.AddReturnAttribute));

    /// <summary>A method's parameter <paramref name="index"/>.</summary>
    public void Parameter(IlMethodDef method, int index, EmitType type, Nullability nullability) =>
        Declared(method).Add(new(Flags(type, nullability), a => method.AddParameterAttribute(index, a)));

    private List<Slot> Declared(IlMethodDef method) => _methods.TryGetValue(method, out List<Slot>? slots) ? slots : _methods[method] = [];

    /// <summary>Attach the attributes of the top-level type <paramref name="type"/> and of every type nested in it, once all their members are defined and before the bodies add
    /// closures.</summary>
    public void Annotate(IlTypeDef type) => Annotate(type, Oblivious);

    private void Annotate(IlTypeDef type, byte enclosing)
    {
        byte context = Context(ContextOf(type), enclosing, type.AddAttribute);
        foreach (Slot slot in _types[type]) Attach(slot, context);
        foreach (IlMethodDef method in type.Methods)
        {
            List<Slot> slots = SlotsOf(method);
            byte own = Context(MostCommon(slots.Select(static s => s.Common)), context, method.AddAttribute);
            foreach (Slot slot in slots) Attach(slot, own);
        }
        foreach (IlTypeDef nested in type.NestedTypes) Annotate(nested, context);
    }

    /// <summary>The byte most of what <paramref name="type"/> holds has; null when it holds no reference type.</summary>
    private byte? ContextOf(IlTypeDef type)
    {
        if (_contexts.TryGetValue(type, out byte? known)) return known;
        return _contexts[type] = MostCommon([.. _types[type].Select(static s => s.Common),
            .. type.Methods.Select(m => MostCommon(SlotsOf(m).Select(static s => s.Common))), .. type.NestedTypes.Select(ContextOf)]);
    }

    /// <summary>The return value and parameters of <paramref name="method"/>: as its declaration states them, or, for a method no declaration states (a record struct's synthesized
    /// member), oblivious.</summary>
    private List<Slot> SlotsOf(IlMethodDef method)
    {
        if (_methods.TryGetValue(method, out List<Slot>? stated)) return stated;
        List<Slot> slots = [new(Unannotated(method.Signature.ReturnType), method.AddReturnAttribute)];
        for (int i = 0; i < method.Signature.Parameters.Length; i++)
        {
            int at = i;
            slots.Add(new(Unannotated(method.Signature.Parameters[i]), a => method.AddParameterAttribute(at, a)));
        }
        return _methods[method] = slots;
    }

    private byte Context(byte? stated, byte enclosing, Action<IlAttribute> attach)
    {
        if (stated is not { } context || context == enclosing) return enclosing;
        attach(new IlAttribute(refs.Imports.Method(RuntimeMembers.NullableContextAttribute.New), [Byte(context)], []));
        return context;
    }

    private void Attach(Slot slot, byte context)
    {
        if (slot.Attach is null || slot.Flags.IsEmpty) return;
        if (slot.Common is not { } one)
            slot.Attach(new IlAttribute(refs.Imports.Method(RuntimeMembers.NullableAttribute.New_ByteArray), [new IlAttributeArray(Byte(0), [.. slot.Flags.Select(Byte)])], []));
        else if (one != context)
            slot.Attach(new IlAttribute(refs.Imports.Method(RuntimeMembers.NullableAttribute.New_Byte), [Byte(one)], []));
    }

    private static IlAttributeValue Byte(byte value) => new IlAttributePrimitive(IlPrimitive.Byte, value);

    /// <summary>The most frequent of the votes, the least byte among equals; null when no one votes.</summary>
    private static byte? MostCommon(IEnumerable<byte?> votes)
    {
        Span<int> counts = stackalloc int[Annotated + 1];
        foreach (byte? vote in votes)
            if (vote is { } v) counts[v]++;
        byte best = Oblivious;
        for (byte b = NotAnnotated; b <= Annotated; b++)
            if (counts[b] > counts[best]) best = b;
        return counts[best] == 0 ? null : best;
    }

    /// <summary>The flags of <paramref name="type"/>, whose own reference is annotated as <paramref name="nullability"/> states.</summary>
    private ImmutableArray<byte> Flags(EmitType type, Nullability nullability) => type switch
    {
        ByRefType r => Flags(r.Element, nullability),
        NullableType n => Flags(n.Inner, Nullability.Nullable),
        PrimitiveType { Kind: Primitive.Void } => [],
        _ when EmitTypeRules.NullableValue(type) is { } value => Flags(value, Nullability.NotNull),
        _ when refs.Type(type).IsValueType => type is GenericInstance ? [Oblivious, .. Arguments(type)] : [],
        _ => [nullability == Nullability.Nullable ? Annotated : NotAnnotated, .. Arguments(type)],
    };

    /// <summary>The flags of the types <paramref name="type"/> is made of: its element or its type arguments, each not annotated but where the tree says so.</summary>
    private ImmutableArray<byte> Arguments(EmitType type) => type switch
    {
        ArrayType a => Flags(a.Element, Nullability.NotNull),
        GenericInstance g => [.. g.Args.SelectMany(a => Flags(a, Nullability.NotNull))],
        _ => [],
    };

    /// <summary>The flags of a type no source annotates: 0 for each reference type and generic value type in it.</summary>
    private static readonly ImmutableArray<byte> s_oblivious = [Oblivious];

    private static ImmutableArray<byte> Unannotated(IlType type) => type switch
    {
        IlByRefType r => Unannotated(r.Element),
        IlArrayType a => [Oblivious, .. Unannotated(a.Element)],
        IlGenericInstanceType g => [Oblivious, .. g.Arguments.SelectMany(static a => Unannotated(a))],
        _ when type.Equals(IlPrimitiveType.Of(IlPrimitive.Void)) || type.IsValueType => [],
        _ => s_oblivious,
    };
}
