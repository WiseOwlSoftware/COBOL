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

    /// <summary>⛔ THE ONE CROSSING TYPE of an OO boundary item — the dispatch every signature, property accessor, box lane and marshaling arm reads, so the forms cannot drift: the
    /// variable-length group's §2023:8.5.1.12 carrier, the strong group's leaf vector, a character image or the item's own element type.</summary>
    public static EmitType CrossingType(DataItem item) =>
        OoEmitter.OoVarGroupCarried(item) ? RuntimeRefs.Types.CobolVarGroup
        : ActivationCrossing.LeafCarried(item) ? new ArrayType(new NullableType(new PrimitiveType(Primitive.Object)))
        : ActivationCrossing.StringCarried(item) ? Str
        : item.ElementTreeType();

    /// <summary>⛔ THE CROSSING TYPE OF A METHOD FORMAL. An ACTIVE-CLASS formal names "the same class as the object that was used to invoke the method" (§2023:13.18.60.4 GR22e) —
    /// a property of the ACTIVATION, not of the description (§2023:9.3.8.2.3 GR2d compares only the phrase and the FACTORY presence) — so it crosses the method ABI as the
    /// universal object type, whatever class the method is written in: one wire type for the method, for every override of it and for the interface prototype that has no class
    /// at all. The body views the formal as its containing class through the checked cast of its copy-in (<c>OoEmitter.EmitMethod</c>). Every other formal crosses as
    /// <see cref="CrossingType"/>.</summary>
    public static EmitType FormalCrossingType(DataItem formal) =>
        OoEmitter.OoIsActiveClassFormal(formal) ? new NullableType(RuntimeRefs.Types.CobolObject) : CrossingType(formal);

    /// <summary>⛔ THE C# RETURN TYPE OF A METHOD and whether that type is a C# interface: <see cref="CrossingType"/> of its RETURNING item, except for the rule-5 pairs C# cannot
    /// override covariantly. §2023:9.3.8.2.3 GR5 admits in interface-1 a returning item that conforms to interface-2's, and an OVERRIDE is such an interface-1 (§2023:11.7.3 SR9): a
    /// method whose RETURNING item crosses as a C# INTERFACE overriding a method whose C# return type is a CLASS has no C# spelling of its own (CS0508), so that override keeps the
    /// overridden method's return type and converts at the <c>return</c>; the question is asked of the overridden method's PROJECTED type, so a chain of such overrides stays on
    /// one type. A method of the standard class BASE is the runtime's virtual member, typed the universal class (§2023:16.2), whatever its ACTIVE-CLASS returning item says. A
    /// method with no RETURNING item returns <c>void</c>.</summary>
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
