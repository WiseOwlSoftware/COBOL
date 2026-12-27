// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The form of an elementary item in a leaf vector is a function of its description alone, for both producers of a vector (<c>RecordStructEmitter.LeafMembers</c> for a
/// record struct, <c>PlaceTree.CellLeaves</c> for a group in a storage cell) and both consumers. The two sides of a crossing are of one strong type (§2023:14.8.2.2, §2023:14.8.3.2),
/// so they agree on every description, and on nothing else: whether a numeric field holds a native carrier or its storage image is each record's own storage decision
/// (<see cref="DataItem.StoreAsImage"/>), taken from how that record is used. So a numeric item's entry is its storage image, the one form each storage form converts to and from
/// without loss (§2023:14.9.25.4 GR4: no conversion from one internal representation to another), and every other item's entry is its field value, which has one form.</summary>
internal static class LeafEntry
{
    /// <summary>True for an item whose entry is its storage image: every numeric item with a byte form (<see cref="PicInfo.HasImageByteForm"/>).</summary>
    public static bool IsImage(DataItem leaf) => leaf.Pic is { HasImageByteForm: true };

    /// <summary>The type of the entry of the elementary item <paramref name="leaf"/>, and of an element of a fixed table's entry.</summary>
    public static EmitType TypeOf(DataItem leaf) => IsImage(leaf) ? SeedNodes.StringType : leaf.ElementTreeType();
}

internal sealed partial class RecordStructEmitter
{
    private static readonly PrimitiveType Obj = new(Primitive.Object);
    private static readonly EmitType NullableObject = new NullableType(Obj);
    private static readonly ArrayType LeafVector = new(NullableObject);

    /// <summary>The leaf-vector pair of one record struct: <c>AsLeaves()</c> gives each PHYSICAL field an entry
    /// in declaration order, then each stored implicit filler an entry (a string of boolean positions, §2023:8.5.1.6.3), an elementary field in the form <see cref="LeafEntry"/> states (an object reference as the reference, a number as its storage image), a fixed table of
    /// elementary items as an array of those, a nested group by its own vector, a table of groups as an array of their
    /// vectors, a dynamic-capacity table as an array of its CURRENT occurrences in the same element forms,
    /// and <c>WithLeaves</c> returns this struct with every field made from such a vector. Two record structs of one
    /// strong type have corresponding physical fields (§2023:8.5.3.1: the same elementary items at the same relative
    /// positions with the same clauses), so a vector made by one is read by the other field for field, the copy-in
    /// and copy-out of a BY REFERENCE crossing, the copy of a BY CONTENT one, a RETURNING delivery and a group MOVE.
    /// <para>An instance method, because a dynamic-capacity table is recreated in its receiver's description (ISO
    /// §2023:14.6.9.2: "The operation recreates or overwrites the receiving table with a copy of the sending table"):
    /// the receiving struct's own table states the FROM minimum, the expected capacity and the seed of every element it
    /// creates, which a vector cannot carry, so the store asks the receiver's table for a recreated copy
    /// (<c>CobolDynTable.Recreated</c>) and never shares a table, an array or an element with the sender.</para></summary>
    private IEnumerable<EmitMember> LeafMembers(StructScope s, DataItem item)
    {
        var b = s.B;
        // A stored implicit filler is no member (Physical.FillerBits) but it IS DATA OF THE GROUP (§2023:8.5.1.6.3:
        // "implicitly described as a filler elementary bit data item"), so it rides the vector AFTER the members, one string of
        // boolean positions per entry of BitLayout.FillersOf, in that list's order: the cell-backed twin builds the
        // same entries from BitLayout.WindowFillersOf, which enumerates the same positions.
        var fillers = BitLayout.FillersOf(item);
        var fs = phys.PhysicalChildrenOf(item).Where(f => f.FillerBits == 0).ToList();
        // A strongly-typed group holds no REDEFINES subject (§2023:13.18.44.3 SR14), so its physical fields are its
        // subordinate groups and elementary items one for one.
        var members = item.Children.Where(c => c.IsGroup || c.IsElementary).ToList();
        if (members.Count != fs.Count)
            throw new InvalidOperationException(
                $"the leaf vector of '{item.CobolName}' has {fs.Count} physical fields for {members.Count} members");
        using var family = b.Family(EmitFamily.GroupRecords);
        var self = s.Self;

        // AsLeaves
        var elements = fs.Select((f, i) => Out(s, f, members[i])).Concat(fillers.Select(f => ToObject(b, SeedNodes.StrStore(b, s.Read(s.StringPlace(f.ClrName)), f.Bits, '0')))).ToImmutableArray();
        var asLeaves = s.Returning(RecordStructMembers.AsLeavesName, LeafVector, b.ArrayInit(NullableObject, elements));
        yield return b.Stamp(asLeaves with { Comments = [b.Stamp(new Comment("", CommentPlacement.OwnLine))] });

        // WithLeaves
        var vector = s.Param("__l", LeafVector);
        var copy = b.NewLocal("__s", self);
        var statements = new List<EmitStmt> { b.LocalDecl(copy, s.This) };
        EmitExpr Leaf(int i) => b.Load(b.ElementAt(b.Load(b.ParamAt(0, "__l", LeafVector)), s.I(i)));
        for (int i = 0; i < fs.Count; i++) statements.AddRange(In(s, copy, fs[i], members[i], Leaf(i)));
        for (int j = 0; j < fillers.Count; j++)
            statements.Add(s.Assign(b.FieldAt(b.Load(b.LocalAt(copy)), new FieldRef(self, fillers[j].ClrName, SeedNodes.StringType, false)),
                b.Convert(Leaf(fs.Count + j), SeedNodes.StringType, ConversionKind.Reference)));
        statements.Add(b.Return(b.Load(b.LocalAt(copy))));
        yield return b.Stamp(new MethodDecl(RecordStructMembers.WithLeavesName, [vector], self, Nullability.Oblivious, false, Visibility.Public, b.Block([.. statements]), []) { IsReadOnly = true });
    }

    /// <summary>The value of <paramref name="expr"/> as an element of the leaf vector: boxed when a value, itself when a reference.</summary>
    private static EmitExpr ToObject(EmitBuilder b, EmitExpr expr) =>
        b.Convert(expr, Obj, EmitDeclarationChecker.IsValueType(NoTypes, expr.Type) ? ConversionKind.Box : ConversionKind.Reference, isImplicit: true);

    private static readonly IReadOnlyDictionary<string, TypeDecl> NoTypes = new Dictionary<string, TypeDecl>();

    /// <summary>One member's entry of <c>AsLeaves()</c>.</summary>
    private static EmitExpr Out(StructScope s, PhysicalModel.Physical f, DataItem m)
    {
        var b = s.B;
        var field = s.Place(f);
        var element = StructScope.Declared(f.Type);
        if (m.IsDynamicTable)
        {
            // the occurrences at the table's current capacity, each as its vector (a group) or itself
            var type = StructScope.ElementTypeOf(f);
            var parameter = s.ElementParam("__e", type);
            EmitExpr read = b.Load(b.ParamAt(0, "__e", StructScope.Declared(type)));
            EmitExpr body = m.IsGroup ? b.Call(RecordStructMembers.AsLeaves(StructScope.StructOf(m)), b.AddressOf(b.ParamAt(0, "__e", StructScope.Declared(type)), EmitRefKind.In)) : Entry(s, m, read);
            var lambda = b.Lambda(null, [parameter], b.Block(b.Return(Nullable(b, body))), new GenericInstance(RuntimeRefs.Types.Func_2, [type, NullableObject]), isStatic: true);
            return ToObject(b, b.Call(new MethodInstance(RuntimeRefs.CobolDynTable_1.CurrentOccurrencesAs_Func_T_TOut.On(type), [NullableObject]), s.Read(field), lambda));
        }
        return (f.IsGroupStruct, f.Occurs > 0) switch
        {
            (false, false) => ToObject(b, f.NumLeaf is { } leaf ? Entry(s, leaf, s.Read(field)) : WholeLeaf(s, m, s.Read(field))),
            (false, true) when f.NumLeaf is { } leaf => ToObject(b, s.ConvertAll(s.Read(field), ((ArrayType)element).Element, SeedNodes.StringType, e => Entry(s, leaf, e))),
            (false, true) when FixedText(((ArrayType)element).Element, m) =>
                ToObject(b, s.ConvertAll(s.Read(field), SeedNodes.StringType, SeedNodes.StringType, e => WholeLeaf(s, m, e))),
            (false, true) => b.Call(RuntimeRefs.Array.Clone, s.Read(field)),
            (true, false) => ToObject(b, b.Call(RecordStructMembers.AsLeaves(StructScope.StructOf(f.Source!)), b.AddressOf(field, EmitRefKind.In))),
            (true, true) => ToObject(b, s.ConvertAll(s.Read(field), ((ArrayType)element).Element, NullableObject,
                e => Nullable(b, b.Call(RecordStructMembers.AsLeaves(StructScope.StructOf(f.Source!)), b.AddressOf(GroupImageCodec.ElementOf(e), EmitRefKind.In))))),
        };
    }

    /// <summary>The entry of the elementary item <paramref name="leaf"/>, whose field value is <paramref name="value"/> (<see cref="LeafEntry"/>): a native numeric carrier's storage
    /// image, by the group image's own encoder; a numeric item stored as its image, and every other item, as it is.</summary>
    private static EmitExpr Entry(StructScope s, DataItem leaf, EmitExpr value) =>
        LeafEntry.IsImage(leaf) && !leaf.StoreAsImage ? GroupImageCodec.ImageOfCarrier(s.Ctx, s.B, value, leaf) : WholeLeaf(s, leaf, value);

    /// <summary>The inverse of <see cref="Entry"/>: the field value of the elementary item <paramref name="leaf"/>, of type <paramref name="type"/>, from its entry
    /// <paramref name="entry"/>, an <c>object?</c> of the vector.</summary>
    private static EmitExpr FieldOf(StructScope s, DataItem leaf, EmitExpr entry, EmitType type)
    {
        var b = s.B;
        return LeafEntry.IsImage(leaf) && !leaf.StoreAsImage
            ? GroupImageCodec.CarrierFromChars(s.Ctx, b, leaf, b.Convert(entry, SeedNodes.StringType, ConversionKind.Reference))
            : b.Convert(entry, type, EmitDeclarationChecker.IsValueType(NoTypes, type) ? ConversionKind.Unbox : ConversionKind.Reference);
    }

    /// <summary>The statements of <c>WithLeaves</c> that make field <paramref name="f"/> of the copy from the vector entry <paramref name="v"/>.</summary>
    private static IEnumerable<EmitStmt> In(StructScope s, Local copy, PhysicalModel.Physical f, DataItem m, EmitExpr v)
    {
        var b = s.B;
        var field = b.FieldAt(b.Load(b.LocalAt(copy)), new FieldRef(s.Self, f.Name, StructScope.Declared(f.Type), false));
        EmitExpr Leaves() => b.Convert(v, LeafVector, ConversionKind.Reference);
        if (m.IsDynamicTable)
        {
            // §2023:14.6.9.2's recreation in the receiver's description; the occurrences the sender carried are at least
            // the FROM minimum (the two tables are one type's), so the blank part is never asked for.
            var type = StructScope.ElementTypeOf(f);
            var element = s.ElementParam("__e", type);
            var part = b.Stamp(new ParameterDecl("__p", Obj, Nullability.Nullable, null));
            EmitExpr e = b.Load(b.ParamAt(0, "__e", StructScope.Declared(type))), p = b.Load(b.ParamAt(1, "__p", Obj));
            EmitExpr stored = m.IsGroup
                ? b.Call(RecordStructMembers.WithLeaves(StructScope.StructOf(m)), b.AddressOf(b.ParamAt(0, "__e", StructScope.Declared(type)), EmitRefKind.In), b.Convert(p, LeafVector, ConversionKind.Reference))
                : FieldOf(s, m, p, type);
            var store = b.Lambda(null, [element, part], b.Block(b.Return(b.Conditional(b.IsNull(p), e, stored))),
                new GenericInstance(RuntimeRefs.Types.Func_3, [type, NullableObject, type]), isStatic: true);
            // the table is a class: the receiver is the field's value, the reference
            yield return s.Assign(field, b.Call(new MethodInstance(RuntimeRefs.CobolDynTable_1.Recreated.On(type), [NullableObject]),
                b.Load(field), b.Convert(Leaves(), new GenericInstance(RuntimeRefs.Types.IReadOnlyList_1, [NullableObject]), ConversionKind.Reference), b.Constant(NullableObject, null), store));
            yield break;
        }
        var declared = StructScope.Declared(f.Type);
        switch (f.IsGroupStruct, f.Occurs > 0)
        {
            case (false, false):
                yield return s.Assign(field, FieldOf(s, m, v, declared));
                break;
            case (false, true) when f.NumLeaf is { } leaf:
                yield return s.Assign(field, s.ConvertAll(b.Convert(v, new ArrayType(SeedNodes.StringType), ConversionKind.Reference), SeedNodes.StringType, ((ArrayType)declared).Element,
                    e => GroupImageCodec.CarrierFromChars(s.Ctx, b, leaf, e)));
                break;
            case (false, true):
                yield return s.Assign(field, b.Convert(b.Call(RuntimeRefs.Array.Clone, b.Convert(v, declared, ConversionKind.Reference)), declared, ConversionKind.Reference));
                break;
            case (true, false):
                yield return s.Assign(field, b.Call(RecordStructMembers.WithLeaves(StructScope.StructOf(f.Source!)), b.AddressOf(field, EmitRefKind.In), Leaves()));
                break;
            default:
                // a copy of the receiver's array whose every occurrence takes its own vector, so no occurrence is shared with the array the struct was copied from
                var array = b.NewLocal("__a", declared);
                var vectors = b.NewLocal("__v", LeafVector);
                yield return b.Block(
                    b.LocalDecl(array, b.Convert(b.Call(RuntimeRefs.Array.Clone, s.Read(field)), declared, ConversionKind.Reference)),
                    b.LocalDecl(vectors, Leaves()),
                    s.ForEach(b.ArrayLength(b.Load(b.LocalAt(array))), i =>
                    [
                        s.Assign(b.ElementAt(b.Load(b.LocalAt(array)), s.Load(i)),
                            b.Call(RecordStructMembers.WithLeaves(StructScope.StructOf(f.Source!)), b.AddressOf(b.ElementAt(b.Load(b.LocalAt(array)), s.Load(i)), EmitRefKind.In),
                                b.Convert(b.Load(b.ElementAt(b.Load(b.LocalAt(vectors)), s.Load(i))), LeafVector, ConversionKind.Reference))),
                    ]),
                    s.Assign(field, b.Load(b.LocalAt(array))));
                break;
        }
    }

    /// <summary>Whether the elementary item <paramref name="m"/>, stored as <paramref name="type"/>, is held as characters of a fixed number.</summary>
    private static bool FixedText(EmitType type, DataItem m) => type is PrimitiveType { Kind: Primitive.String } && m is { IsDynamicLength: false, Pic: not null };

    /// <summary>The leaf <paramref name="value"/> of <paramref name="m"/> at the item's own number of positions, which it has unless the record struct is the empty one an
    /// occurrence out of range reads (docs/conformance D-FATAL-UNCHECKED). That one has no character, and a MOVE of no character fills the receiver: the vector carries the
    /// fill, so a receiver of either storage form stores the same content.</summary>
    private static EmitExpr WholeLeaf(StructScope s, DataItem m, EmitExpr value)
    {
        if (!FixedText(value.Type, m) || m.Pic is not { } pic) return value;
        return pic.Category switch
        {
            PicCategory.Numeric => s.B.Call(RuntimeRefs.NumericImage.SelectedImage, null, value, s.Ctx.RequiredTree("a leaf's profile").Places.Profile(m, s.B.Current)),
            PicCategory.Boolean => SeedNodes.StrStore(s.B, value, pic.Length, '0'),
            _ => SeedNodes.StrStore(s.B, value, m.ByteWidth / Math.Max(1, pic.BytesPerPosition)),
        };
    }

    /// <summary>The expression as <c>(object?)</c>, the cast the lambdas of the vector write.</summary>
    private static EmitExpr Nullable(EmitBuilder b, EmitExpr value) =>
        b.Convert(value, NullableObject, EmitDeclarationChecker.IsValueType(NoTypes, value.Type) ? ConversionKind.Box : ConversionKind.Reference);
}
