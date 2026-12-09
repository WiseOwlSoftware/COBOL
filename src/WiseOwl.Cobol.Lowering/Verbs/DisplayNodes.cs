// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE DISPLAY STATEMENT AS EMIT-TREE NODES (kb/Work PB6892; the plan's P1b; DESIGN-emit-tree.md section 4). The statement is one call of the display device's write:
/// <c>Console.Write</c> or <c>Console.WriteLine</c> (the standard display device, §2023:14.9.11.4 GR8; <c>Console.Error</c>'s for a mnemonic bound to SYSERR,
/// §2023:14.9.11.3 SR2) of the operands' characters concatenated in order (§2023:14.9.11.4 GR1 and GR6), WITH NO ADVANCING choosing <c>Write</c> (GR9 and GR10). Each operand's characters are <see cref="DisplayDeviceText.Of"/>'s,
/// built from <see cref="PlaceTree"/> for every place and <c>RuntimeRefs</c> for every member, with no hole and no text of its own.
/// <para><b>What it converts.</b> Every operand that is an alphanumeric or numeric literal, a call the binder folded to a literal (under the decimal form, the folded-literal arm of <see cref="FunctionDeviceText"/>), an <c>ALL literal</c> (its literal once), a figurative constant (a single occurrence, in its
/// alphanumeric representation, §2023:14.9.11.4 GR3), or an elementary data item held in its own carrier (not stored as its image, not a REDEFINES view, not reference-modified):
/// an alphanumeric, numeric-edited or national item is its characters; a boolean item its checked characters (<c>CobolBool.Sending</c>, §2023:14.6.13.2 GR1); a fixed-point numeric
/// item DISPLAY's GR1 device form (<c>CobolNum.DisplayDecimal</c> under <c>--numeric-display decimal</c>, <c>CobolNum.FormatDisplay</c> under <c>digits</c>; kb/Work PB3505); a
/// floating-point item <c>CobolFloat.Display</c> of its read, checked for a standard floating-point usage (§2023:14.6.13.2 GR3); and a fixed-length alphanumeric group held as a record struct, its storage image (kb/Work PB6895).</para>
/// <para><b>What it refuses, and keeps as text.</b> The statement is built whole or not at all: one operand of another shape keeps the whole statement on
/// <see cref="AcceptDisplayEmitter"/>'s text. Refused, with the owner kb/Work PB6895 names: a numeric function's returned value that is no folded literal (<see cref="FunctionDeviceText"/>: those arms read
/// their value from <see cref="NumericRenderer"/>'s text lanes), a counter register, an arithmetic or boolean expression, a bit, national or variable-length group, the current record, a reference-modified
/// item, a REDEFINES view and an item stored as its image (window places, kb/Work PB6878), a GLOBAL item of a containing program (its profile is the container's), and a place
/// <see cref="PlaceTree"/> has no tree for.</para>
/// </summary>
internal static class DisplayNodes
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly CtorRef StringOfFill = new(Text, [Char, Int]);

    /// <summary>The DISPLAY statement <paramref name="d"/> as one node, or false when any operand is refused.</summary>
    /// <param name="form">The <c>--numeric-display</c> form, read by <see cref="AcceptDisplayEmitter"/> alone (kb/Work PB3505), which hands it to both paths.</param>
    /// <param name="comma">The unit's decimal separator mode (DECIMAL-POINT IS COMMA).</param>
    public static bool TryBuild(EmitContext ctx, BoundDisplay d, NumericDisplayForm form, bool comma, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Display);
        var parts = ImmutableArray.CreateBuilder<EmitExpr>(d.Operands.Count);
        foreach (var operand in d.Operands)
        {
            if (Characters(b, tree.Places, operand, form, comma) is not { } part) return false;
            parts.Add(part);
        }
        EmitExpr image = parts.Count switch
        {
            0 => b.Constant(Text, ""),
            1 => parts[0],
            _ => b.Concat(parts.ToImmutable()),
        };
        var call = d.ToStdErr
            ? b.Call(d.NoAdvancing ? RuntimeRefs.TextWriter.Write : RuntimeRefs.TextWriter.WriteLine, b.Call(RuntimeRefs.Console.get_Error, null), image)
            : b.Call(d.NoAdvancing ? RuntimeRefs.Console.Write : RuntimeRefs.Console.WriteLine, null, image);
        statement = b.Do(call);
        return true;
    }

    /// <summary>One operand's characters as DISPLAY shows them (<see cref="DisplayDeviceText.Of"/>), or null for an operand the class refuses.</summary>
    private static EmitExpr? Characters(EmitBuilder b, PlaceTree places, BoundOperand operand, NumericDisplayForm form, bool comma) => operand switch
    {
        BoundStringLiteral s => b.Constant(Text, s.Value),
        // A function call the binder folded that GnuCOBOL leaves a call is a function's returned value under the decimal form, described by its value (FunctionDeviceText's
        // folded-literal arm); every other numeric literal is its image.
        BoundNumericLiteral n when form is NumericDisplayForm.Decimal && FunctionDeviceText.IsUnfoldedByGnuCobol(n) => FoldedFunction(b, n, comma),
        BoundNumericLiteral n => b.Constant(Text, n.Image),
        BoundAllLiteral all => b.Constant(Text, all.Literal),
        BoundFigurative f => b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, PicCategory.Alphanumeric)), b.Constant(Int, 1)),
        BoundFieldOperand { Place: MemberPlace or DynTablePlace, Place.Item.IsGroup: true } field => Group(places, field.Place),
        BoundFieldOperand { Place: MemberPlace or DynTablePlace } field => Item(b, places, field.Place, form, comma),
        _ => null,
    };

    /// <summary>An alphanumeric group's characters, its storage image (DOC-A.1-56: DISPLAY's GR1 device conversion of a group is its storage image), the record struct's
    /// <c>AsImage()</c> (<see cref="PlaceTree.GroupImage"/>), as <c>OperandText.AsTransferString</c> reads a fixed-length group: the one-way transfer image of a group with a
    /// class pointer or object leaf, the image otherwise. Null for a group with no tree here: a bit or national group, whose value is its boolean or national positions
    /// (§2023:13.18.29.4 GR1b and GR2b; <c>PlaceRenderer.SendingGroupValue</c>'s other channels); a variable-length group, whose current-extent image
    /// (<c>PlaceRenderer.VarGroupOperandImage</c>, DOC-A.1-57) has no node; and a group <see cref="PlaceTree.GroupImage"/> refuses (a group with no image, the loud Tier-C island).</summary>
    private static EmitExpr? Group(PlaceTree places, Place group)
    {
        if (group.Item.IsAsIfElementary || group is { ImageCapable: false, Item.CurrentExtentTransferImageCapable: true }) return null;
        return PlaceTree.TryBuild(() => places.GroupImage(group, transfer: !group.ImageCapable), out var image) ? image : null;
    }

    /// <summary>A folded call's returned value under the decimal form: <c>CobolNum.DeviceFunctionText(unscaled, scale, comma)</c>, the temporary its value describes (DOC-A.1-92,
    /// kb/Work PB3514), its scaled value <see cref="NumericMove.Literal"/>'s (a <c>long</c> widened to <c>Int128</c> explicitly, B2); null for a literal past <c>Int128</c> (the
    /// unsigned-wide lane, kb/Work PB6895).</summary>
    private static EmitExpr? FoldedFunction(EmitBuilder b, BoundNumericLiteral literal, bool comma)
    {
        if (NumericMove.Literal(b, literal.Text) is not { } value) return null;
        var unscaled = value.Unscaled.Type is PrimitiveType { Kind: Primitive.Int64 }
            ? b.Convert(value.Unscaled, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64)
            : value.Unscaled;
        return b.Call(RuntimeRefs.CobolNum.DeviceFunctionText_Int128_Int32_Boolean, null, unscaled, b.Constant(Int, value.Scale), b.Constant(Bool, comma));
    }

    /// <summary>An elementary data item's characters (<c>OperandText.FieldAsString</c>'s arms for an item held in its own carrier), or null.</summary>
    private static EmitExpr? Item(EmitBuilder b, PlaceTree places, Place place, NumericDisplayForm form, bool comma)
    {
        var item = place.Item;
        if (item is not { IsGroup: false, StoreAsImage: false, FunctionValueSeparator: null, Pic: { } pic } || !places.TryRead(place, out var read)) return null;
        switch (pic.Category)
        {
            case PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National:
                return IsText(read) ? read : null;
            case PicCategory.Boolean:
                return IsText(read) ? b.Call(RuntimeRefs.CobolBool.Sending, null, read) : null;
            case PicCategory.Numeric when pic.IsFloat:
                return Float(b, read, pic);
            case PicCategory.Numeric:
                return places.TryProfile(item, out var profile) ? Number(b, read, profile, pic, form, comma) : null;
            default:
                return null;
        }
    }

    private static bool IsText(EmitExpr read) => read.Type is PrimitiveType { Kind: Primitive.String };

    /// <summary>A fixed-point item's GR1 device form: the decimal form (<c>DisplayDecimal</c>) or the digit image (<c>FormatDisplay</c>), the unsigned 16-byte binary item through the
    /// <c>U</c>-named lane. A <c>long</c> or <c>ulong</c> carrier enters the <c>Int128</c> parameter through <c>Int128</c>'s implicit operator, written explicit as an argument (B2).</summary>
    private static EmitExpr? Number(EmitBuilder b, EmitExpr read, EmitExpr profile, PicInfo pic, NumericDisplayForm form, bool comma)
    {
        bool decimalForm = form is NumericDisplayForm.Decimal;
        if (pic.IsUnsignedWideBinary)
        {
            if (read.Type is not PrimitiveType { Kind: Primitive.UInt128 }) return null;
            return decimalForm
                ? b.Call(RuntimeRefs.CobolNum.DisplayDecimalU, null, read, profile, b.Constant(Bool, comma))
                : b.Call(RuntimeRefs.CobolNum.FormatDisplayU, null, read, profile);
        }
        EmitExpr? unscaled = read.Type switch
        {
            PrimitiveType { Kind: Primitive.Int128 } => read,
            PrimitiveType { Kind: Primitive.Int64 } => b.Convert(read, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64),
            PrimitiveType { Kind: Primitive.UInt64 } => b.Convert(read, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_UInt64),
            _ => null,
        };
        if (unscaled is null) return null;
        return decimalForm
            ? b.Call(RuntimeRefs.CobolNum.DisplayDecimal_Int128_RefNumProfile_Boolean, null, unscaled, profile, b.Constant(Bool, comma))
            : b.Call(RuntimeRefs.CobolNum.FormatDisplay_Int128_RefNumProfile, null, unscaled, profile);
    }

    /// <summary>A floating-point item's image, <c>CobolFloat.Display</c> of its read, the read checked by <c>CobolFloat.Sending</c> for a standard floating-point usage
    /// (<see cref="SendingRefRules.FloatChecked"/> of DISPLAY's normal sending context).</summary>
    private static EmitExpr? Float(EmitBuilder b, EmitExpr read, PicInfo pic)
    {
        bool single = read.Type is PrimitiveType { Kind: Primitive.Single };
        if (!single && read.Type is not PrimitiveType { Kind: Primitive.Double }) return null;
        var value = SendingRef.Normal.FloatChecked(pic)
            ? b.Call(single ? RuntimeRefs.CobolFloat.Sending_Single : RuntimeRefs.CobolFloat.Sending_Double, null, read)
            : read;
        return b.Call(single ? RuntimeRefs.CobolFloat.Display_Single : RuntimeRefs.CobolFloat.Display_Double, null, value);
    }
}
