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
/// by-reference value has no omitted state, so the pair is the state), an ANY LENGTH RETURNING item adds the activator's receiver length as one trailing <c>int</c>, a result of which only a part can be in use adds the activator's question how much
/// (<see cref="ResultLengthParam"/>), and a method whose name can stand for several
/// signatures takes the invocation last (<see cref="InvocationParam"/>).
/// </summary>
internal static class OoSignatureNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Str = new(Primitive.String);
    public static readonly EmitType Void = new PrimitiveType(Primitive.Void);

    /// <summary>⛔ THE ONE CROSSING TYPE of an OO boundary item — the dispatch every signature, property accessor, box lane and marshaling arm reads, so the forms cannot drift: the
    /// variable-length group's §2023:8.5.1.12 carrier, the strong group's leaf vector, characters (<see cref="ActivationCrossing.MethodCrossesAsCharacters"/>) or the native carrier
    /// of the item's description. ⛔ A function of the DESCRIPTION alone, never of how an element stores the item: separately compiled classes, interfaces and invoking elements each
    /// build this type from the description they hold, their own or the external repository's (§2023:8.13), and the CLR binds them by it.</summary>
    public static EmitType CrossingType(DataItem item) =>
        OoEmitter.OoVarGroupCarried(item) ? RuntimeRefs.Types.CobolVarGroup
        : ActivationCrossing.LeafCarried(item) ? new ArrayType(new NullableType(new PrimitiveType(Primitive.Object)))
        : ActivationCrossing.MethodCrossesAsCharacters(item) ? Str
        : item.Pic is { Category: PicCategory.Numeric } numeric ? CarrierTypes.Of(numeric.Carrier)
        : item.ElementTreeType();

    /// <summary>⛔ THE CROSSING TYPE OF A METHOD FORMAL. An ACTIVE-CLASS formal names "the same class as the object that was used to invoke the method" (§2023:13.18.60.4 GR22e) —
    /// a property of the ACTIVATION, not of the description (§2023:9.3.8.2.3 GR2d compares only the phrase and the FACTORY presence) — so it crosses the method ABI as the
    /// universal object type, whatever class the method is written in: one wire type for the method, for every override of it and for the interface prototype that has no class
    /// at all. The body views the formal as its containing class through the checked cast of its copy-in (<c>OoEmitter.EmitMethod</c>). Every other formal crosses as
    /// <see cref="CrossingType"/>.</summary>
    public static EmitType FormalCrossingType(DataItem formal) =>
        OoEmitter.OoIsActiveClassFormal(formal) ? new NullableType(RuntimeRefs.Types.CobolObject) : CrossingType(formal);

    /// <summary>⛔ THE C# RETURN TYPE OF A METHOD: <see cref="CrossingType"/> of its RETURNING item, except that a method whose returning item is an object reference returns
    /// the type of the method at the root of its override chain (<see cref="OoMethodSymbol.OverriddenRoot"/>). §2023:9.3.8.2.3 GR5 admits in it a returning item that conforms to the
    /// overridden method's (§2023:11.7.3 SR9), and the CLR member the two share answers with either: a class whose method and an inherited one differ in their returning items
    /// presents both under that member (<see cref="MethodInvocation"/>), so the member's type is the one every method of the chain conforms to, and the activating
    /// element narrows the object it receives. A method whose member is the runtime's of the standard class BASE (<see cref="OoMethodSymbol.HasRuntimeMember"/>) is typed the
    /// universal class (§2023:16.2), whatever its ACTIVE-CLASS returning item says. A method with no RETURNING item returns <c>void</c>.</summary>
    public static EmitType ReturnProjection(OoMethodSymbol m)
    {
        if (m.HasRuntimeMember) return new NullableType(RuntimeRefs.Types.CobolObject);
        if (m.Binding!.Returning is not { } ret) return Void;
        return m is { ReturnsVaryingObject: true, OverrideOf: not null } ? ReturnProjection(m.OverriddenRoot) : CrossingType(ret);
    }

    /// <summary>The return type of <paramref name="m"/> and its nullability: a possibly null return is the annotation of the declaration, never part of the type (rule D10).</summary>
    public static (EmitType Type, Nullability Nullability) Return(OoMethodSymbol m) =>
        ReturnProjection(m) is var type && type is NullableType nullable ? (nullable.Inner, Nullability.Nullable) : (type, Nullability.Oblivious);

    /// <summary>⛔ THE SLOT OF <paramref name="m"/> THAT THE INTERFACE <paramref name="face"/> STATES: the signature of <paramref name="typed"/> (the method itself, or the root of its override chain whose
    /// return type the interface member takes), public. Every class that lists the interface implements it (rule D22), and its body answers when the module of the class or of a superclass has been
    /// recompiled without the method, or is not deployed: EC-OO-METHOD at the invocation (ISO §2023:14.9.23.4 GR7b), where a slot with no body would leave a class the CLR refuses to load.</summary>
    /// <param name="b">The builder.</param>
    /// <param name="face">The interface.</param>
    /// <param name="stated">The class or interface whose interface it is, as a user reads it.</param>
    /// <param name="m">The method.</param>
    /// <param name="typed">The method whose return type the slot has.</param>
    /// <param name="record">The method's repository record, or null.</param>
    /// <param name="hides">Whether the slot hides one of an interface it extends.</param>
    public static MethodDecl Slot(EmitBuilder b, ModuleType face, string stated, OoMethodSymbol m, OoMethodSymbol typed, MethodRecord? record, bool hides)
    {
        var (type, nullability) = Return(typed);
        var body = b.Block(b.Throw(b.Call(RuntimeRefs.MethodLinks.NotInClass, null,
            b.Convert(b.Load(b.ThisAt(face)), new PrimitiveType(Primitive.Object), ConversionKind.Reference), b.Constant(Str, stated), b.Constant(Str, m.DisplayName))));
        return WithRecord(b, b.Stamp(new MethodDecl(m.ClrName, Parameters(b, m, record), type, nullability, IsStatic: false, Visibility.Public, body, [])
            { Slot = MethodSlot.Abstract, HidesInherited = hides }), record);
    }

    /// <summary>The trailing parameter in which an invocation states how it meets every method of the name the object's class can have (§2023:9.3.6;
    /// <see cref="OoMethodSymbol.TakesInvocation"/>). Optional: a call that states nothing is met by the method it names, as at COBOL-2002.</summary>
    public const string InvocationParam = "__invocation";

    /// <summary>The trailing parameter in which an invocation asks how much of the result is in use (<c>ResultLength</c>; ISO §2023:14.6.5, §2023:13.18.38.4 GR8 a). Optional: an
    /// invocation whose result carries its own count, or has one length, asks nothing.</summary>
    public const string ResultLengthParam = "__resultLength";

    /// <summary>⛔ WHICH METHODS CAN BE ASKED THE LENGTH OF THEIR RESULT: every one whose result crosses in a form a group can cross in (<see cref="CrossingType"/>), whether its own
    /// RETURNING item is an occurs-depending group or not. A method and the prototype, interface method or overridden method it is reached through share one CLR signature, and
    /// the conformance between them compares neither the OCCURS clause nor, for an alphanumeric group, whether the item is a group at all (§2023:9.3.8.2.3), so the
    /// parameter depends on the CLR return type the two share and on nothing else.</summary>
    public static bool TakesResultLength(OoMethodSymbol m) => !m.HasRuntimeMember && m.Binding!.Returning is { } returning
        && (OoEmitter.OoVarGroupCarried(returning) || ActivationCrossing.LeafCarried(returning) || ActivationCrossing.MethodCrossesAsCharacters(returning));

    /// <summary>The position in <paramref name="parameters"/> of the trailing parameter <paramref name="name"/>, which the method has.</summary>
    public static int TrailingIndex(ImmutableArray<ParameterDecl> parameters, string name)
    {
        for (int i = parameters.Length - 1; i >= 0; i--)
            if (parameters[i].Name == name) return i;
        throw new InvalidOperationException($"OoEmitter: a method of {parameters.Length} parameters has no '{name}'");
    }

    /// <summary>The formals of <paramref name="m"/> as parameters: the carrier, the area and the omitted flag of each, then the receiver length, the question of the result's length and
    /// the invocation. With the method's repository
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
        if (TakesResultLength(m))
            parameters.Add(b.Stamp(new ParameterDecl(ResultLengthParam, RuntimeRefs.Types.ResultLength, Nullability.Nullable, b.Constant(RuntimeRefs.Types.ResultLength, null))));
        if (m.TakesInvocation)
            parameters.Add(b.Stamp(new ParameterDecl(InvocationParam, RuntimeRefs.Types.MethodInvocation, Nullability.Nullable, b.Constant(RuntimeRefs.Types.MethodInvocation, null))));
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
