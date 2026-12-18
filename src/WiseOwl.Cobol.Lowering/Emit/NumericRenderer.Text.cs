// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE TEXT TWINS OF THE NUMERIC RENDERER (not a listed source of <c>ConvertedFamilySources.txt</c>): the members whose callers are renderers that still make C# text (the intrinsic functions,
/// the conditions, the verbs' arithmetic and the place and storage emitters) are the node-making members' answers as one hole each (<see cref="EmitHole.Text"/>), so the callers keep compiling and print the
/// C# the node prints; a twin whose text is no node (an argument list, a rounding-mode spelling) is spelled here from the same facts. Each twin dies with its last text caller, at the switchover.
/// </summary>
internal sealed partial class NumericRenderer
{
    private static EmitExpr Typed(string text, EmitType type) => NumericDoors.Text(text, type);
    private static readonly PrimitiveType StringType = new(Primitive.String);

    public string DecOperand(NumX x) => EmitHole.Text(DecOperandNode(x));
    public static string Align(NumX x, int toScale, CobolRounding mode = CobolRounding.Truncation) => EmitHole.Text(AlignNode(x, toScale, mode));
    public static string AlignRoundedUp(NumX x) => EmitHole.Text(AlignRoundedUpNode(x));
    public string ExitStatus(TerminationStatus st) => EmitHole.Text(ExitStatusNode(st));
    internal static string Real(NumX x) => EmitHole.Text(RealOf(x));

    /// <summary>The numeric profile of <paramref name="item"/> as the tree of the unit being emitted references it (<see cref="PlaceTree.Profile"/>), for a text caller that has
    /// no <see cref="EmitContext"/>, stamped with the family the shared numeric builder has open.</summary>
    internal static EmitExpr UnitProfile(DataItem item)
    {
        var tree = TreeEmission.Current ?? throw new InvalidOperationException($"the profile of '{item.CobolName}' is named where no unit's tree is open");
        using (tree.Builder.Family(K.B.Current))
            return tree.Places.Profile(item);
    }

    /// <summary>A NATIVE carrier's value decoded from its item's STORAGE image — the ONE crossing decode, a COPY of
    /// the content and never an arithmetic read, so a binary32 item takes the binary32 lane. Every
    /// boundary that meets a native side and an image-carried side of the same numeric description asks it: the
    /// INVOKE copy-out and RETURNING into native storage, the universal (object) crossing's box over
    /// an image-carried side, the numeric-image place's write arm and an overlapping MOVE's in-place
    /// store into a native receiver (MoveEmitter.EmitInPlaceStore). It is the inverse of
    /// <see cref="ImageOfCarrier"/>; the fixed-point half is <c>CobolNum.StoreImage</c>, the write half of
    /// <c>FormatImage</c>.</summary>
    internal static string CarrierOfImage(string image, DataItem item)
    {
        using var scope = K.B.Family(EmitFamily.BinaryPackedData);
        return EmitHole.Text(NumValue.CarrierOfImage(K.B, Typed(image, StringType), item, UnitProfile(item)));
    }

    /// <summary>The item's STORAGE image encoded from a native carrier value — the inverse of
    /// <see cref="CarrierOfImage"/> (the float lane on its own encoder, keyed on the ITEM's width).</summary>
    internal static string ImageOfCarrier(string value, DataItem item)
    {
        using var scope = K.B.Family(EmitFamily.BinaryPackedData);
        return EmitHole.Text(NumValue.ImageOfCarrier(K.B, Typed(value, CarrierTypes.Of(item.Pic!.Carrier)), item, UnitProfile(item)));
    }

    /// <summary>A value's intake carrier KIND — the exact scaled <c>Int128</c>, the SDIDI or binary64 — after the
    /// unsigned-wide lane has funnelled through <see cref="DeU"/>: the ONE mapping both value-on-its-own-carrier
    /// intakes key on, the §2023:15.3 type-6 integer argument (<c>IntrinsicRenderer.IntegerIntake</c>) and the
    /// subscript / reference-modifier position (<c>ArithmeticEmitter.EmitPositionValue</c>), so a new
    /// carrier is one arm here rather than a missed arm in one of them.</summary>
    internal static (RuntimeApi.IntegerArgCarrier Carrier, NumX Value) IntakeCarrier(NumX a)
    {
        a = DeU(a);
        return a.Carrier switch
        {
            NumXCarrier.Binary64 => (RuntimeApi.IntegerArgCarrier.Real, a),
            NumXCarrier.Sdidi => (RuntimeApi.IntegerArgCarrier.Dec, a),
            NumXCarrier.Scaled => (RuntimeApi.IntegerArgCarrier.Scaled, a),
            _ => throw new InvalidOperationException($"unsigned-wide operand survived the Widen funnel ({a.Carrier})"),
        };
    }

    /// <summary>A report counter's STORAGE image (CONVERT's ANY source, §2023:15.19.3 AR7): the bytes of its implicit description, the 32-bit
    /// unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, which the receiving place also reads) — the storage codec's one answer for any item of
    /// that description.</summary>
    public string CounterStorageImage(BoundReportCounterRef n)
    {
        using var scope = Numeric();
        return
        EmitHole.Text(NumValue.ImageOfNarrowed(K.B, Visit(n).Node, UnitProfile(n.Report.PageCounterRegister)));
    }
}
