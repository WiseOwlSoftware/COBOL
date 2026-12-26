// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ HOW AN ITEM CROSSES A METHOD BOUNDARY AS NODES (ISO §2023:14.2.3 GR8; §2023:14.9.23.4 GR8): the read of an item in the form its description crosses in
/// (<see cref="OoSignatureNodes.CrossingType"/>), the store of a value that arrived in that form, and the conversion between that form and the item's storage form. The activated
/// method and the activating statement use the one pair, so they cannot speak two forms.
/// </summary>
internal sealed class MethodBoundary(EmitContext ctx, CallEmitter activation)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary>⛔ THE ONE VALUE A METHOD'S ITEM HANDS ACROSS THE ACTIVATION BOUNDARY: the RETURNING delivery (§2023:14.9.23.4 GR8, "the result of the
    /// activated method"; §2023:14.6.5, "the content of the data item referenced by that RETURNING phrase"), the BY REFERENCE copy-out (§2023:14.2.3 GR8) and
    /// a PROPERTY GET (§2023:13.18.42.4 GR1). It reads <paramref name="place"/>, the item's place, in the form the item's DESCRIPTION crosses in
    /// (<see cref="OoSignatureNodes.CrossingType"/>), so a redefinition of the item, which changes its storage, changes nothing of what is delivered.
    /// <para>A variable-length group is its §2023:8.5.1.12 component carrier; a strong group with no character image its leaf vector; a number its image
    /// or its native carrier; every other item that crosses as characters the CALL boundary's ONE image, so the method ABI and the program ABI
    /// cannot speak two alphabets; a reference (object, pointer) itself.</para></summary>
    public EmitExpr Value(DataItem item, Place place, string what)
    {
        var places = ctx.Tree!.Places;
        if (OoSignatureNodes.VarGroupCarried(item)) return places.VarGroupBoundaryImage(place, what + " of");
        if (ActivationCrossing.LeafCarried(item)) return places.GroupLeaves(place);
        return CrossesAsCharacters(item) && !IsNumericLeaf(item) ? activation.BoundaryImage(place)
            : NumericAs(item, places.Read(place), OoSignatureNodes.CrossingType(item));
    }

    /// <summary>The inverse of <see cref="Value"/>, arm for arm: a formal's copy-in, so a boundary copy that records no receiving reference
    /// (<see cref="CallEmitter.BoundaryCopy"/>).</summary>
    public EmitStmt Store(DataItem item, Place place, EmitExpr value)
    {
        var places = ctx.Tree!.Places;
        if (OoSignatureNodes.VarGroupCarried(item)) return places.WriteVarGroupImage(place, value, "OO method LINKAGE formal copy-in of", formalStorage: true);
        if (ActivationCrossing.LeafCarried(item)) return places.WriteGroupLeaves(place, value);
        return CrossesAsCharacters(item) && !IsNumericLeaf(item) ? activation.BoundaryCopy(place, value)
            // An ACTIVE-CLASS formal crosses as the universal type and is viewed as the containing class: §2023:13.18.60.4 GR22 e) guarantees the invoker's class is that class
            // or a subclass.
            : places.Write(place, OoSignatureNodes.IsActiveClassFormal(item) ? ctx.Tree!.Builder.Convert(value, item.ElementTreeType(), ConversionKind.Reference) : NumericAs(item, value, StoredType(item)));
    }

    /// <summary>The value of the one argument of <paramref name="args"/>, which was landed in a record of <paramref name="item"/>'s description, in the form the item crosses a method
    /// boundary in (<see cref="OoSignatureNodes.FormalCrossingType"/>): read through the adapter a program's formal of that description reads it by
    /// (<see cref="ActivatedFormalEmitter"/>).</summary>
    public EmitExpr Landed(EmitBuilder b, DataItem item, EmitExpr args)
    {
        var first = b.Constant(Int, 0);
        EmitExpr Value(EmitType type, EmitExpr carrier) => b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(type), carrier);
        var crossing = OoSignatureNodes.FormalCrossingType(item);
        if (OoSignatureNodes.VarGroupCarried(item)) return Value(RuntimeRefs.Types.CobolVarGroup, b.Call(RuntimeRefs.CobolArgAdapt.VarGroupValue, null, args, first, ActivatedFormalEmitter.FormalAtoms(b, ctx.Atoms, item)));
        if (item is { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic })
        {
            var native = CarrierTypes.Of(pic.Carrier);
            EmitExpr Profile() => NumProfileTree.Of(pic, ctx.SignEncoding);
            return NumericAs(item, Value(native, b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.NumValue, [native]), null, args, first, Profile(), b.Constant(Int, pic.Scale))), crossing,
                () => b.AddressOf(b.ValueAt(Profile()), EmitRefKind.In));
        }
        if (!EmitTypeText.Is(crossing, Primitive.String)) return Value(crossing, b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.SlotValue, [crossing]), null, args, first));
        return Value(Str, item.IsDynamicLength ? b.Call(RuntimeRefs.CobolArgAdapt.DynText, null, args, first, b.Constant(Int, item.DynMaxSize))
            : b.Call(RuntimeRefs.CobolArgAdapt.Text, null, args, first,
                b.Constant(Int, item.IsAnyLength ? -1 : item.IsGroup ? Math.Max(1, CallEmitter.BoundaryImageWidth(item)) : CallEmitter.ElementaryFormalWindow(item)),
                ActivatedFormalEmitter.GroupFormalAtoms(b, ctx.Atoms, item),
                b.Lambda(null, [], b.Block(b.Return(b.Constant(Str, ""))), new GenericInstance(RuntimeRefs.Types.Func_1, [Str]), isStatic: true)));
    }

    /// <summary>A RETURNING receiver's length in character positions — the n of §2023:13.18.2.4 GR1b when the method's RETURNING item is ANY LENGTH: a varying receiver (ANY LENGTH,
    /// DYNAMIC LENGTH, a reference-modified window) is measured at run time; a group is its image width; any other elementary item its PICTURE's length.</summary>
    public static EmitExpr ReceiverLength(EmitBuilder b, TreeEmission tree, Place recv) =>
        recv is RefModPlace || recv.Item is { IsAnyLength: true } or { IsDynamicLength: true }
            ? b.Call(RuntimeRefs.String.get_Length, tree.Places.Read(recv))
            : b.Constant(Int, CallEmitter.FormalWindow(recv.Item));

    /// <summary>An elementary item of category numeric, whose storage form and crossing form may differ (<see cref="NumericAs"/>).</summary>
    private static bool IsNumericLeaf(DataItem item) => item is { IsGroup: false, Pic.Category: PicCategory.Numeric };

    /// <summary>⛔ THE ONE CONVERSION BETWEEN HOW A METHOD STORES A NUMERIC ITEM AND HOW THE ITEM CROSSES: <paramref name="value"/> as <paramref name="type"/>, the value itself
    /// unless one of the two is the item's image (<c>string</c>) and the other its native carrier. The storage form is the element's own decision (<c>StorageFormPass</c>) and the
    /// crossing type the description's (<see cref="OoSignatureNodes.CrossingType"/>), so every read and store of a boundary item passes here. <paramref name="profile"/> is
    /// the item's profile when the element at hand does not declare it (an argument formed for another class's formal, <see cref="InvokeArgumentEmitter.OwnerProfile"/>).</summary>
    public EmitExpr NumericAs(DataItem item, EmitExpr value, EmitType type, Func<EmitExpr>? profile = null)
    {
        bool characters = EmitTypeText.Is(type, Primitive.String);
        if (!IsNumericLeaf(item) || EmitTypeText.Is(value.Type, Primitive.String) == characters) return value;
        var tree = ctx.RequiredTree("MethodBoundary: a method's boundary item");
        var described = profile is null ? tree.Places.Profile(item) : profile();
        return characters ? NumValue.ImageOfCarrier(tree.Builder, value, item, described) : NumValue.CarrierOfImage(tree.Builder, value, item, described);
    }

    /// <summary>The type <paramref name="item"/>'s own storage reads and stores a numeric value as: characters when it is stored as its image, else its native carrier.</summary>
    public static EmitType StoredType(DataItem item) => item.ElementTreeType();

    /// <summary>Whether <paramref name="root"/> crosses the method boundary as characters (<see cref="OoSignatureNodes.CrossingType"/> <c>string</c>).</summary>
    private static bool CrossesAsCharacters(DataItem root) => EmitTypeText.Is(OoSignatureNodes.CrossingType(root), Primitive.String);
}
