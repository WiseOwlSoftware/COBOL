// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE CONDITION RENDERERS (DESIGN-emit-tree.md section 7; not a listed source of <c>ConvertedFamilySources.txt</c>): the values a condition reads from emitters that are
/// not converted yet (an operand's character image, a pointer's address text, a formal's presence test, the unit's classification) enter its nodes here as text typed by what the value
/// is, and a place's read is the tree's own node wherever <c>PlaceTree</c> builds it (<see cref="PlaceRenderer.Read"/> answers a hole of it). Each door is one line over the owner's
/// text API and dies with it: the condition renderers' own members name none of this file's text, so the families are Converted and the door is the owner's to close.
/// </summary>
internal static class ConditionDoors
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    /// <summary><paramref name="text"/> as an expression of <paramref name="type"/>.</summary>
    public static EmitExpr Text(string text, EmitType type)
    {
        var b = NumXText.SharedBuilder;
        using (b.Family(EmitFamily.Conditions))
            return b.Text(text, type);
    }

    /// <summary>A boolean expression an unconverted producer wrote.</summary>
    public static EmitExpr BoolText(string text) => Text(text, Bool);

    /// <summary>An operand's character image (<see cref="OperandText.AsString"/>), a string.</summary>
    public static EmitExpr OperandString(BoundOperand op, NumericRenderer num, bool deSign = false, SendingRef sending = SendingRef.Normal) =>
        Text(OperandText.AsString(op, num, deSign, sending), Str);

    /// <summary>⛔ THE CHARACTER IMAGE OF AN OPERAND OF A CHARACTER COMPARISON (§1985:VI.6.3.1.1.2 GR1, §2023:8.8.4.2.5): the sending image, except at --std 85 where the numeric operand is the temporary
    /// <see cref="OperandText.AsComparisonTemporary1985"/> states. A numeric literal is its digits whatever <paramref name="deSign"/> says (§1985:IV.4.2.2.2.2 GR4).</summary>
    public static EmitExpr ComparisonString(BoundOperand op, NumericRenderer num, bool deSign, int dialectLevel)
    {
        deSign |= op is BoundNumericLiteral;
        return Text(dialectLevel < 2002 ? OperandText.AsComparisonTemporary1985(op, num, deSign) : OperandText.AsString(op, num, deSign), Str);
    }

    /// <summary>A place's read, typed <paramref name="type"/> (a reference, a pointer or a tag carrier; <c>object</c> for an identity comparison).</summary>
    public static EmitExpr PlaceRead(Place p, EmitType type) => Text(PlaceRenderer.Read(p), type);

    /// <summary>A place's read as the characters of a boolean item or an image (a string).</summary>
    public static EmitExpr PlaceImage(Place p) => Text(PlaceRenderer.Read(p), Str);

    /// <summary>A boolean (bit) group's boolean image or an elementary boolean item's read (<see cref="OperandText.FieldImage"/>, <see cref="PlaceRenderer.Read"/>).</summary>
    public static EmitExpr BooleanItemRead(Place p) => p.Item.IsAsIfElementary ? Text(OperandText.FieldImage(p), Str) : PlaceImage(p);

    /// <summary>The place's read in the type its item's carrier has (a float's own <c>float</c> or <c>double</c>, a numeric image's string).</summary>
    public static EmitExpr CarrierRead(Place p) => NumericDoors.PlaceRead(p);

    /// <summary>The numeric profile of <paramref name="item"/> (the tree's reference where the unit has one).</summary>
    public static EmitExpr Profile(EmitContext ctx, DataItem item) => NumericDoors.Profile(ctx, item);

    /// <summary>An address-identifier relation operand (<see cref="PtrEmitter.AddressOperandText"/>), typed <paramref name="type"/>.</summary>
    public static EmitExpr Address(PtrEmitter ptr, BoundAddressOperand a, EmitType type) => Text(ptr.AddressOperandText(a), type);

    /// <summary>A formal's omitted-argument test (<see cref="CallEmitter.OmittedTest"/>), a <c>bool</c>.</summary>
    public static EmitExpr Omitted(OmittedProbe probe) => BoolText(CallEmitter.OmittedTest(probe));

    /// <summary>The character classification that governs <paramref name="operand"/> (<see cref="ObjectComputerEmit.ClassificationExpr"/>: <c>__CLASSIFY.For(national)</c>), the program's field or the
    /// method's local.</summary>
    public static EmitExpr Classification(BoundOperand operand) => Text(ObjectComputerEmit.ClassificationExpr(operand), RuntimeRefs.Types.LocaleFacts);

    /// <summary>The §2023:8.5.1.12 carrier of a group operand that meets a variable-length group (<see cref="PlaceRenderer.VarGroupOperand"/>), a <c>CobolVarGroup</c>.</summary>
    public static (EmitExpr Carrier, GroupAtom[] Shape)? VarGroupOperand(Place group, string variableContext, string fixedContext) =>
        PlaceRenderer.VarGroupOperand(group, variableContext, fixedContext) is var (carrier, shape) ? (Text(carrier, RuntimeRefs.Types.CobolVarGroup), shape) : null;

    /// <summary>The level-88 VALUE of a LOCALE-edited conditional variable: its edited image composed at run time under the locale then current (§2023:13.18.40.5 GR11).</summary>
    public static EmitExpr LocaleEditCompose(PicInfo pic, Int128 unscaled, int scale, bool blankWhenZero) =>
        Text(RuntimeApi.LocaleEditCompose(pic, unscaled, scale, blankWhenZero), Str);

    /// <summary>The boolean item's checked sending read (<see cref="RuntimeApi.BoolSending"/>) over an image: <c>CobolBool.Sending(image)</c>.</summary>
    public static EmitExpr BooleanSending(EmitExpr image) => Text(RuntimeApi.BoolSending(EmitHole.Text(image)), Str);
}
