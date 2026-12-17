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

    /// <summary>The decimal engine's mode as its text spelling (<see cref="IntermediateModeNode"/>'s).</summary>
    internal string IntermediateMode => $"CobolRounding.{IntermediateRoundingOf(ctx.CurrentOptions)}";

    /// <summary>The arithmetic an intrinsic function's decimal body evaluates its equivalent arithmetic expression in: the standard
    /// intermediate data item under ARITHMETIC IS STANDARD (§2002:8.8.1.3; the returned value "shall equal the value of the
    /// equivalent arithmetic expression", §2002:15.3.1), else the SDIDI, each operation at <see cref="IntermediateMode"/>. The 2014
    /// rounding of an INTEGER argument inside those expressions (MOD's, INTEGER-PART's) is the one
    /// <see cref="IntrinsicCarrierRules.RoundsStandardArgument"/> gives a written INTEGER argument.</summary>
    internal string DecArithmetic => RuntimeApi.DecArithmeticOf(IntermediateMode, StandardIntermediate,
        StandardIntermediate && IntrinsicCarrierRules.RoundsStandardArgument("INTEGER", ctx.Data.DialectLevel) ? $"CobolRounding.{SidiRoundingOf}" : null);

    /// <summary><see cref="CheckedFlagNode"/> as the trailing argument text.</summary>
    internal string CheckedFlag
    {
        get
        {
            using var scope = Numeric();
            return _rcv.Receiverless && ecState.ComposeSizeChecking.Over(false) ? $", checkedLanding: {EmitHole.Text(CheckedFlagNode)}"
        : CheckedLanding ? ", checkedLanding: true" : "";
        }
    }

    /// <summary><see cref="SidiRoundedNode"/> over the text of an SDIDI value.</summary>
    internal string SidiRounded(NumX x, string dec)
    {
        using var scope = Numeric();
        return
        StandardIntermediate && x.Dec ? EmitHole.Text(K.DecToSidiRounded(Typed(dec, RuntimeRefs.Types.CobolDec), K.Mode(SidiRoundingOf))) : dec;
    }

    public string DecOperand(NumX x) => EmitHole.Text(DecOperandNode(x));
    internal string ExactOperand(NumX x) => EmitHole.Text(ExactOperandNode(x));
    public string? CompareWide(NumX l, NumX r) => CompareWideNode(l, r) is { } compare ? EmitHole.Text(compare) : null;
    internal static string WideAligned(NumX x, int scale) => EmitHole.Text(WideAlignedNode(x, scale));
    public static string Align(NumX x, int toScale, CobolRounding mode = CobolRounding.Truncation) => EmitHole.Text(AlignNode(x, toScale, mode));
    public static string AlignRoundedUp(NumX x) => EmitHole.Text(AlignRoundedUpNode(x));
    public string ExitStatus(TerminationStatus st) => EmitHole.Text(ExitStatusNode(st));
    internal static string ScaledSingle(NumX x) => EmitHole.Text(ScaledSingleNode(x));
    internal static string Real(NumX x) => EmitHole.Text(RealOf(x));
    public string? SdidiOf(NumX x) => SdidiOfNode(x) is { } dec ? EmitHole.Text(dec) : null;
    public static string EditedLanding(NumX value, int scale, CobolRounding mode, bool checkedLanding) => EmitHole.Text(EditedLandingNode(value, scale, mode, checkedLanding));
    public static string StoreExpr(NumX value, int recvScale, string profile, CobolRounding mode = CobolRounding.Truncation, bool raiseOnSizeError = false) =>
        EmitHole.Text(StoreNode(value, recvScale, NumericDoors.Profile(profile), mode, raiseOnSizeError));

    /// <summary>The value, scale and profile argument run of a store (<see cref="StoreNode"/>'s arguments), one hole each, for the arithmetic emitter's text store.</summary>
    public static string StoreArgs(NumX value, int recvScale, CobolRounding mode, string profile, bool checkedLanding)
    {
        using var scope = Numeric();
        return value.Dec ? $"{value.Expr}, {profile}"
            : value.Real ? $"{EmitHole.Text(K.FloatToScaled(value.Node, value.Approximate, recvScale, mode, checkedLanding))}, {recvScale}, {profile}"
            : $"{value.Expr}, {value.Scale}, {profile}";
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
        return EmitHole.Text(NumValue.CarrierOfImage(K.B, Typed(image, StringType), item, NumericDoors.Profile(item.ProfileName)));
    }

    /// <summary>The item's STORAGE image encoded from a native carrier value — the inverse of
    /// <see cref="CarrierOfImage"/> (the float lane on its own encoder, keyed on the ITEM's width).</summary>
    internal static string ImageOfCarrier(string value, DataItem item)
    {
        using var scope = K.B.Family(EmitFamily.BinaryPackedData);
        return EmitHole.Text(NumValue.ImageOfCarrier(K.B, Typed(value, CarrierTypes.Of(item.Pic!.Carrier)), item, NumericDoors.Profile(item.ProfileName)));
    }

    /// <summary>A native carrier value in the storage form of <paramref name="item"/> itself: its image when the item is stored as
    /// its image (<see cref="DataItem.StoreAsImage"/>), else the carrier, or <paramref name="native"/> when the native carrier
    /// spells the value differently (a field initializer's baseline). The item-level half of
    /// <c>PlaceRenderer.WriteCarrier</c>, for a conversion that answers a value for an ITEM rather than a store into a place
    /// (<c>ElementaryMoveConverter.ConvertSource</c>: a record, a print item, a formal); a store into a place asks the place.</summary>
    internal static string StorageFormOf(string carrier, DataItem item, string? native = null) =>
        item.StoreAsImage ? ImageOfCarrier(carrier, item) : native ?? carrier;

    /// <summary>⛔ A FLOAT ITEM'S CONTENT ON ITS OWN CARRIER — <c>float</c> for binary32, <c>double</c> for
    /// binary64 — for a COPY of that content, never for arithmetic. The arithmetic read
    /// (<see cref="FieldNumCore"/>'s float arms) widens to binary64 because D16 evaluates there, and an ISO/IEC
    /// 60559 widening QUIETS a signaling NaN; a transfer §2023:14.9.25.4 GR6c makes "without change" must not take
    /// it. A windowed (image-stored) item decodes through the one windowed reader, <see cref="WindowedNum"/>, as a
    /// <see cref="WindowedRead.Content"/> read (the binary32 carrier lane, <c>CobolNum.ParseImageSingle</c>). The
    /// §2023:14.6.13.2 GR3 read check is decided by the ONE reader of that rule's exemption list,
    /// <see cref="SendingRefRules.FloatChecked"/>, exactly as on the arithmetic read.</summary>
    internal static string FloatCarrierRead(Place p, SendingRef sending)
    {
        using var scope = Numeric();
        return p.Item.StoreAsImage
        ? WindowedNum(PlaceRenderer.Read(p), p.Item, p.Item.Pic!, sending, WindowedRead.Content).Expr
        : sending.FloatChecked(p.Item.Pic!) ? EmitHole.Text(K.FloatSending(Typed(PlaceRenderer.Read(p), CarrierTypes.Of(p.Item.Pic!.Carrier)))) : PlaceRenderer.Read(p);
    }

    internal static NumX WindowedNum(string image, DataItem item, PicInfo pic, SendingRef sending, WindowedRead read) =>
        WindowedNode(Typed(image, StringType), item, pic, sending, read);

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
        EmitHole.Text(NumValue.ImageOfNarrowed(K.B, Visit(n).Node, NumericDoors.Profile(n.Report.PageCounterRegister.ProfileName)));
    }
}
