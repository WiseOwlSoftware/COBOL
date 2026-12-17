// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE METHOD ABI AS NODES (kb/Work PB7251 wave C1; ISO §2023:9.3.8.2.1, §2023:13.18.2.4 GR1b): the one place the signature of an object-oriented method is stated as
/// <see cref="EmitType"/>s and <see cref="ParameterDecl"/>s, for the class method, the interface prototype, the class interface member, the SUPER entry and the covariant adapter alike,
/// so none of them can drift from another. Each formal crosses as the triple <c>ManagedPointer&lt;T&gt; carrier, CellPointer? area, bool omitted</c> (OO_DESIGN D6; §2023:14.9.23.4 GR9: a
/// by-reference value has no omitted state, so the pair is the state), and an ANY LENGTH RETURNING item adds the activator's receiver length as one trailing <c>int</c>.
/// </summary>
internal static class OoSignatureNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);
    public static readonly EmitType Void = new PrimitiveType(Primitive.Void);

    /// <summary>The crossing type of an OO boundary item: the variable-length group's carrier, the strong group's leaf vector, a character image or the item's own element type
    /// (§2023:8.5.1.12; the three forms of <c>OoEmitter.OoCrossingType</c>).</summary>
    public static EmitType CrossingType(DataItem item) =>
        OoEmitter.OoVarGroupCarried(item) ? RuntimeRefs.Types.CobolVarGroup
        : ActivationCrossing.LeafCarried(item) ? new ArrayType(new NullableType(new PrimitiveType(Primitive.Object)))
        : ActivationCrossing.StringCarried(item) ? Str
        : item.ElementTreeType();

    /// <summary>The crossing type of a method formal: an ACTIVE-CLASS formal crosses as the universal object type (§2023:13.18.60.4 GR22e), every other as <see cref="CrossingType"/>.</summary>
    public static EmitType FormalCrossingType(DataItem formal) =>
        OoEmitter.OoIsActiveClassFormal(formal) ? new NullableType(RuntimeRefs.Types.CobolObject) : CrossingType(formal);

    /// <summary>The projected return type of <paramref name="m"/> and whether that type is a C# interface (the node twin of <c>OoEmitter.OoReturnProjection</c>): the standard class
    /// BASE's methods return the universal object type (§2023:16.2); a method with no RETURNING item returns <c>void</c>; an interface-typed item overriding a method that returns a
    /// class keeps the overridden method's spelling.</summary>
    public static (EmitType Type, bool IsInterface) ReturnProjection(OoMethodSymbol m)
    {
        if (m.Standard is not StandardMethod.None) return (new NullableType(RuntimeRefs.Types.CobolObject), false);
        if (m.Binding!.Returning is not { } ret) return (Void, false);
        bool isInterface = ret.Pic is { ObjectRef: { IsClrInterface: true } };
        if (isInterface && m.OverrideOf is { } baseM && ReturnProjection(baseM) is { IsInterface: false } kept && !EmitTypeText.Is(kept.Type, Primitive.Void))
            return kept;
        return (CrossingType(ret), isInterface);
    }

    /// <summary>The return type of <paramref name="m"/> and its nullability: a possibly null return is the annotation of the declaration, never part of the type (rule D10).</summary>
    public static (EmitType Type, Nullability Nullability) Return(OoMethodSymbol m) =>
        ReturnProjection(m).Type is NullableType nullable ? (nullable.Inner, Nullability.Nullable) : (ReturnProjection(m).Type, Nullability.Oblivious);

    /// <summary>The abstract slot of <paramref name="m"/> an interface states: the signature of <paramref name="typed"/> (the method itself, or the root of its override chain whose
    /// return type the interface member takes), public, no body.</summary>
    public static MethodDecl Abstract(EmitBuilder b, OoMethodSymbol m, OoMethodSymbol typed, MethodRecord? record, bool hides)
    {
        var (type, nullability) = Return(typed);
        return WithRecord(b, b.Stamp(new MethodDecl(m.ClrName, Parameters(b, m, record), type, nullability, IsStatic: false, Visibility.Public, b.Block(), [])
            { Slot = MethodSlot.Abstract, HidesInherited = hides }), record);
    }

    /// <summary>The formals of <paramref name="m"/> as parameters: the carrier, the area and the omitted flag of each, then the receiver length. With the method's repository
    /// <paramref name="record"/> each formal's attributes sit on its carrier, the one that names the formal (DESIGN-external-repository §6.2 "Anchoring").</summary>
    public static ImmutableArray<ParameterDecl> Parameters(EmitBuilder b, OoMethodSymbol m, MethodRecord? record)
    {
        var formals = m.Binding!.Formals;
        if (record is not null && (record.Formals.Count != formals.Count || record.Formals.Where((r, i) => r.Position != formals[i].Position).Any()))
            throw new InvalidOperationException($"OoEmitter: the record of '{m.SourceName}' does not state its formals by position");
        var parameters = ImmutableArray.CreateBuilder<ParameterDecl>();
        for (int i = 0; i < formals.Count; i++)
        {
            var f = formals[i];
            var carrier = b.Stamp(new ParameterDecl(f.ParamName, new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [FormalCrossingType(f.Item)]), Nullability.Oblivious, null));
            if (record is not null) carrier = carrier with { Attributes = [.. RepositoryAttributes.FormalAttributes(record.Formals[i]).Select(a => RepositoryAttributeNodes.Node(b, a))] };
            parameters.Add(carrier);
            parameters.Add(b.Stamp(new ParameterDecl(f.AreaParam, RuntimeRefs.Types.CellPointer, Nullability.Nullable, null)));
            parameters.Add(b.Stamp(new ParameterDecl(f.OmittedFlag, Flag, Nullability.Oblivious, null)));
        }
        if (OoEmitter.OoReturnsAnyLength(m)) parameters.Add(b.Stamp(new ParameterDecl(OoEmitter.RetLenParam, Int, Nullability.Oblivious, null)));
        return parameters.ToImmutable();
    }

    /// <summary>The attributes of a method's record: <c>[CobolMethod]</c> on the method, and its RETURNING item's <c>[return: CobolReturning, CobolDescription…]</c>. Nothing without
    /// a record (a module built with <c>--repository-update off</c>).</summary>
    public static MethodDecl WithRecord(EmitBuilder b, MethodDecl method, MethodRecord? record)
    {
        if (record is null) return method;
        return method with
        {
            Attributes = [RepositoryAttributeNodes.Node(b, RepositoryAttributes.MethodAttribute(record))],
            ReturnAttributes = record.Returning is { } returning ? [.. RepositoryAttributes.ReturningAttributes(returning).Select(a => RepositoryAttributeNodes.Node(b, a))] : [],
        };
    }
}
