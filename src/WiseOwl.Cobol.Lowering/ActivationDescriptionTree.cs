// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The one node form of an <see cref="ActivationDescription"/> and of a group's §2023:8.5.1.12 atoms: an object initializer naming every member that differs from its default, so the
/// generated code rebuilds exactly the description the compiler's <c>ActivationDescriptions</c> built. Every member is read by reflection over the init properties and a member the runtime adds is looked up in
/// <c>RuntimeRefs.ActivationDescription</c> by name, which fails loudly when there is none (a member added to the description cannot be dropped on its way to the run-time relations).
/// <see cref="GroupAtomTable"/> keys its fields on the atoms' node (<see cref="EmitTreeDump"/>), never on printed C#.
/// </summary>
internal static class ActivationDescriptionTree
{
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType StringType = new(Primitive.String);

    /// <summary>The node of <paramref name="d"/> (an OMITTED description is the runtime's one shared <c>ActivationDescription.Omitted</c>).</summary>
    public static EmitExpr Of(ActivationDescription d)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        if (d.Shape is ActivationShape.Omitted) return b.Call(RuntimeRefs.ActivationDescription.get_Omitted, null);
        var inits = ImmutableArray.CreateBuilder<MemberInit>();
        foreach (var prop in typeof(ActivationDescription).GetProperties(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance))
        {
            if (Value(b, prop, prop.GetValue(d)) is { } value) inits.Add(b.PropertyInit(Property(prop.Name), value));
        }
        return b.ObjectInit(b.New(RuntimeRefs.ActivationDescription.New), inits.ToImmutable());
    }

    /// <summary>The array of <paramref name="atoms"/> as a node, an element atom's own array included: the one construction of the layout the run-time compatibility walk and carrier reshaping read.</summary>
    public static EmitExpr Atoms(EmitBuilder b, GroupAtom[] atoms) =>
        b.ArrayInit(RuntimeRefs.Types.GroupAtom, [.. atoms.Select(a => Atom(b, a))]);

    /// <summary>The atoms as a node of the Group family, for <see cref="GroupAtomTable"/>.</summary>
    public static EmitExpr Atoms(GroupAtom[] atoms)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        return Atoms(b, atoms);
    }

    private static EmitExpr Atom(EmitBuilder b, GroupAtom a)
    {
        var stated = new List<MemberInit>();
        if (a.Occurs != 0) stated.Add(b.PropertyInit(RuntimeRefs.GroupAtom.Occurs, b.Constant(IntType, a.Occurs)));
        if (a.ElementBits != 0) stated.Add(b.PropertyInit(RuntimeRefs.GroupAtom.ElementBits, b.Constant(IntType, a.ElementBits)));
        if (a.National) stated.Add(b.PropertyInit(RuntimeRefs.GroupAtom.National, b.Constant(new PrimitiveType(Primitive.Boolean), true)));
        return stated.Count == 0 ? NewAtom(b, a) : b.ObjectInit(NewAtom(b, a), [.. stated]);
    }

    private static New NewAtom(EmitBuilder b, GroupAtom a) =>
        b.New(RuntimeRefs.GroupAtom.New, b.Constant(RuntimeRefs.Types.GroupAtomKind, (int)a.Kind), b.Constant(IntType, a.Bytes), b.Constant(IntType, a.Chars), b.Constant(IntType, a.ElementBytes),
            b.Constant(IntType, a.ElementChars), a.Element is { } e ? Atoms(b, e) : b.Constant(new ArrayType(RuntimeRefs.Types.GroupAtom), null));

    /// <summary>The value one property takes, or null when it is at its default (the member is then not written).</summary>
    private static EmitExpr? Value(EmitBuilder b, System.Reflection.PropertyInfo prop, object? v) => v switch
    {
        null => null,
        string s => s.Length == 0 ? null : b.Constant(StringType, s),
        bool flag => flag ? b.Constant(new PrimitiveType(Primitive.Boolean), true) : null,
        int n => n == 0 ? null : b.Constant(IntType, n),
        int[] a => b.ArrayInit(IntType, [.. a.Select(x => (EmitExpr)b.Constant(IntType, x))]),
        string[] names => b.ArrayInit(StringType, [.. names.Select(x => (EmitExpr)b.Constant(StringType, x))]),
        GroupAtom[] atoms => Atoms(b, atoms),
        Enum e => Convert.ToInt32(e, CultureInfo.InvariantCulture) == 0 ? null : b.Constant(Property(prop.Name).Type, Convert.ToInt32(e, CultureInfo.InvariantCulture)),
        // a partial function: a property of a type this form does not state is a runtime change that must extend it (the drift test spells every member)
        _ => throw new InvalidOperationException($"ActivationDescription.{prop.Name} is of a type ({v.GetType().Name}) the node form does not state"),
    };

    private static PropertyRef Property(string name) =>
        typeof(RuntimeRefs.ActivationDescription).GetField(name)?.GetValue(null) as PropertyRef
        ?? throw new InvalidOperationException($"RuntimeRefs.ActivationDescription names no property '{name}': a member the runtime added is not stated by its node form");
}
