// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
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
/// item DISPLAY's GR1 device form (<c>CobolNum.DisplayDecimal</c> under <c>--numeric-display decimal</c>, <c>CobolNum.FormatDisplay</c> under <c>digits</c>); a
/// floating-point item <c>CobolFloat.Display</c> of its read, checked for a standard floating-point usage (§2023:14.6.13.2 GR3); a group held as a record struct, its characters (an occurs-depending group's current extent, a variable-length group's current-extent image; kb/Work PB6895);
/// and the LINAGE-COUNTER register of a file keyed by its name and the LINE-COUNTER and PAGE-COUNTER registers of a report the program or a containing program declares, as an
/// unsigned integer item's characters (kb/Work PB6895).</para>
/// <para><b>What it refuses, and keeps as text.</b> The statement is built whole or not at all: one operand of another shape keeps the whole statement on
/// <see cref="AcceptDisplayEmitter"/>'s text. Refused, with the owner kb/Work PB6895 names: a numeric function's returned value under the digits form, an arithmetic or boolean expression, a variable-length group in a storage cell, the current record, a reference-modified
/// item, a REDEFINES view and an item stored as its image (window places, kb/Work PB6878), and a place
/// <see cref="PlaceTree"/> has no tree for.</para>
/// </summary>
internal static class DisplayNodes
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly CtorRef StringOfFill = new(Text, [Char, Int]);

    /// <summary>The DISPLAY statement <paramref name="d"/> as one node, or false when any operand is refused.</summary>
    /// <param name="form">The <c>--numeric-display</c> form, read by <see cref="AcceptDisplayEmitter"/> alone, which hands it to both paths.</param>
    /// <param name="comma">The unit's decimal separator mode (DECIMAL-POINT IS COMMA).</param>
    public static bool TryBuild(EmitContext ctx, NumericRenderer num, BoundDisplay d, NumericDisplayForm form, bool comma, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Display);
        var parts = ImmutableArray.CreateBuilder<EmitExpr>(d.Operands.Count);
        foreach (var operand in d.Operands)
        {
            if (Characters(b, num, tree.Places, operand, form, comma) is not { } part) return false;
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
    private static EmitExpr? Characters(EmitBuilder b, NumericRenderer num, PlaceTree places, BoundOperand operand, NumericDisplayForm form, bool comma) => operand switch
    {
        BoundStringLiteral s => b.Constant(Text, s.Value),
        // A function call the binder folded that GnuCOBOL leaves a call is a function's returned value under the decimal form, described by its value (FunctionDeviceText's
        // folded-literal arm); every other numeric literal is its image.
        BoundNumericLiteral n when form is NumericDisplayForm.Decimal && FunctionDeviceText.IsUnfoldedByGnuCobol(n) => FoldedFunction(b, n, comma),
        BoundNumericLiteral n => b.Constant(Text, n.Image),
        BoundAllLiteral all => b.Constant(Text, all.Literal),
        BoundFigurative f => b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, PicCategory.Alphanumeric)), b.Constant(Int, 1)),
        BoundFieldOperand { Place: MemberPlace or DynTablePlace or OdoGroupPlace, Place.Item.IsGroup: true } field => Group(places, field.Place),
        BoundFieldOperand { Place: MemberPlace or DynTablePlace } field => Item(b, places, field.Place, form, comma),
        BoundComputedOperand { Expr: BoundLinageCounterRef { File.InstanceKeyField: null } counter } =>
            CounterRegister(b, counter, b.Call(RuntimeRefs.CobolFile.LinageCounter, null, b.Constant(Text, counter.File.CobolName))),
        BoundComputedOperand { Expr: BoundReportCounterRef counter } =>
            CounterRegister(b, counter, b.Call(counter.IsPage ? RuntimeRefs.CobolReport.get_PageCounter : RuntimeRefs.CobolReport.get_LineCounter,
                places.ReportEngine(counter.ReportIndex, counter.Depth))),
        // A function's returned value: a character-class function's characters (<c>OperandText.AsString</c>'s string channel), and under the decimal form a numeric function's
        // temporary as its description shows it (DOC-A.1-92, FunctionDeviceText). The digits form keeps the text path's literal form.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } call } => num.Intrinsics.RenderStringNode(call),
        _ when form is NumericDisplayForm.Decimal => FunctionDeviceText.Node(operand, num),
        _ => null,
    };

    /// <summary>A counter register's characters, <c>OperandText.AsString</c>'s counter-register arm as nodes: each register is "a temporary unsigned integer data item"
    /// (LINAGE-COUNTER, §2023:8.4.3.14.4 GR1; LINE-COUNTER and PAGE-COUNTER, §2023:8.4.3.15.4 GR1), shown as an unsigned integer item of its implicit description's digits
    /// (<c>CobolNum.FormatUnsignedDisplay</c>, <c>OperandText.CounterRegisterDigits</c>), its <c>long</c> <paramref name="read"/> widened to the <c>Int128</c> parameter (B2).
    /// LINAGE-COUNTER is read from the file connector, <c>CobolFile.LinageCounter</c> of the file's key (a file whose key is an instance field,
    /// <c>FileModel.InstanceKeyField</c>, keeps the text); LINE-COUNTER and PAGE-COUNTER from the report's engine (<see cref="PlaceTree.ReportEngine"/>, a GLOBAL report's
    /// in the containing program that declares it).</summary>
    private static EmitExpr? CounterRegister(EmitBuilder b, BoundExpr register, EmitExpr read)
    {
        if (OperandText.CounterRegisterDigits(register) is not { } digits) return null;
        return NumValue.Widened(b, read) is { } value ? b.Call(RuntimeRefs.CobolNum.FormatUnsignedDisplay, null, value, b.Constant(Int, digits)) : null;
    }

    /// <summary>A group's characters as <c>OperandText.AsTransferString</c> reads them, in its order: a variable-length group is its current-extent image
    /// (<see cref="PlaceTree.CurrentImage"/>, DOC-A.1-57; <c>PlaceRenderer.IsVarGroupOperand</c>); a group with only the one-way transfer image (a class pointer or object leaf)
    /// is that image (<see cref="PlaceTree.SendingGroupImage"/>, DOC-A.1-56); and every other group its value (<see cref="PlaceTree.SendingGroupValue"/>): an alphanumeric group
    /// its storage image, a bit group its boolean positions, a national group its national positions (§2023:13.18.29.4 GR1b, GR2b and GR3). An occurs-depending group sends
    /// its current extent (§2023:13.18.38.4 GR8), a bit or national one in its value's positions. Null for a group the place tree refuses (a view, an alias, a variable-length
    /// group in a storage cell, a group with no image: the loud Tier-C island).</summary>
    internal static EmitExpr? Group(PlaceTree places, Place group)
    {
        if (PlaceRenderer.IsVarGroupOperand(group)) return PlaceTree.TryBuild(() => places.CurrentImage(group, transfer: true), out var current) ? current : null;
        bool transferOnly = group is { ImageCapable: false, TransferImageCapable: true };
        return PlaceTree.TryBuild(() => transferOnly ? places.SendingGroupImage(group, transfer: true) : places.SendingGroupValue(group), out var characters) ? characters : null;
    }

    /// <summary>A folded call's returned value under the decimal form: <c>CobolNum.DeviceFunctionText(unscaled, scale, comma)</c>, the temporary its value describes (DOC-A.1-92),
    /// its scaled value <see cref="NumericMove.Literal"/>'s (a <c>long</c> widened to <c>Int128</c> explicitly, B2); null for a literal past <c>Int128</c> (the
    /// unsigned-wide lane).</summary>
    private static EmitExpr? FoldedFunction(EmitBuilder b, BoundNumericLiteral literal, bool comma)
    {
        if (NumericMove.Literal(b, literal.Text) is not { } value) return null;
        var unscaled = NumValue.Widened(b, value.Unscaled) ?? value.Unscaled;
        return b.Call(RuntimeRefs.CobolNum.DeviceFunctionText_Int128_Int32_Boolean, null, unscaled, b.Constant(Int, value.Scale), b.Constant(Bool, comma));
    }

    /// <summary>An elementary data item's characters (<c>OperandText.FieldAsString</c>'s arms for an item held in its own carrier), or null.</summary>
    internal static EmitExpr? Item(EmitBuilder b, PlaceTree places, Place place, NumericDisplayForm form, bool comma)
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
        if (NumValue.Widened(b, read) is not { } unscaled) return null;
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
